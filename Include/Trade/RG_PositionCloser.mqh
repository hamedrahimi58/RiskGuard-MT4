#ifndef __RG_POSITION_CLOSER_MQH__
#define __RG_POSITION_CLOSER_MQH__

#include <RG_Settings.mqh>
#include <Core/RG_Defines.mqh>
#include <Trade/RG_SplitCore.mqh>

//====================================================
// Position Closer
// RG-028-004
//====================================================

//----------------------------------------------------
// Close One Position
//----------------------------------------------------

bool RG_ClosePosition(int ticket)
{
   if(ticket <= 0)
      return(false);

   if(!OrderSelect(ticket,SELECT_BY_TICKET))
   {
      Print(
         "ClosePosition : OrderSelect Failed. Ticket = ",
         ticket);

      return(false);
   }

   if(OrderType()!=OP_BUY &&
      OrderType()!=OP_SELL)
      return(false);

   RefreshRates();

   double closePrice = 0;

   if(OrderType()==OP_BUY)
      closePrice = Bid;
   else
      closePrice = Ask;

   bool result = OrderClose(
      OrderTicket(),
      OrderLots(),
      NormalizeDouble(closePrice,Digits),
      10,
      clrNONE);

   if(!result)
   {
      Print(
         "ClosePosition Error : ",
         GetLastError());

      return(false);
   }

   Print(
      "Position Closed. Ticket : ",
      ticket);

   return(true);
}


//----------------------------------------------------
// Cancel Pending Order
//
// Deletes a pending order (BUY/SELL LIMIT or STOP) by ticket. It refuses
// anything that is not pending, so a live position can never be touched.
//----------------------------------------------------

// Result of the last RG_CancelPendingOrder() call (for the status line).
int g_RG_LastCancelTotal=0;
int g_RG_LastCancelDone=0;

bool RG_IsPendingOrderType(int type)
{
   return(type==OP_BUYLIMIT  ||
          type==OP_SELLLIMIT ||
          type==OP_BUYSTOP   ||
          type==OP_SELLSTOP);
}

// Deletes ONE pending order. Transient trade-server errors (busy trade context,
// too frequent requests, ...) are retried a few times.
bool RG_DeletePendingTicket(int ticket)
{
   for(int attempt=0;attempt<3;attempt++)
   {
      if(!OrderSelect(ticket,SELECT_BY_TICKET))
         return(false);

      // Already deleted / expired: nothing left to cancel.
      if(OrderCloseTime()>0)
         return(true);

      // It has been triggered meanwhile: it is a live position now.
      if(!RG_IsPendingOrderType(OrderType()))
         return(false);

      ResetLastError();

      if(OrderDelete(ticket,clrNONE))
         return(true);

      int err=GetLastError();

      Print(
         "CancelPending Error : ",
         err,
         " Ticket = ",
         ticket,
         " attempt ",
         attempt+1);

      bool transient=
         (err==4   || err==8   || err==128 || err==136 ||
          err==137 || err==138 || err==141 || err==146);

      if(!transient)
         break;

      Sleep(400);
      RefreshRates();
   }

   return(false);
}

// Cancels the clicked pending order. A split SET (one pending order per TP)
// is ONE trade for the user, so all pending parts of the same group are
// cancelled together. Returns true when every part was cancelled.
bool RG_CancelPendingOrder(int ticket)
{
   g_RG_LastCancelTotal=0;
   g_RG_LastCancelDone=0;

   if(ticket <= 0)
      return(false);

   if(!OrderSelect(ticket,SELECT_BY_TICKET))
   {
      Print(
         "CancelPending : OrderSelect Failed. Ticket = ",
         ticket);

      return(false);
   }

   if(!RG_IsPendingOrderType(OrderType()))
      return(false);

   string sym=OrderSymbol();
   int magic=OrderMagicNumber();
   int gid=0;
   int lvl=0;
   bool grouped=RG_SplitParse(OrderComment(),gid,lvl);

   // Collect first, delete afterwards (deleting shifts the order list).
   int members[];
   int n=0;
   ArrayResize(members,1);
   members[0]=ticket;
   n=1;

   if(grouped)
   {
      for(int i=OrdersTotal()-1;i>=0;i--)
      {
         if(!OrderSelect(i,SELECT_BY_POS,MODE_TRADES))
            continue;

         if(OrderTicket()==ticket)
            continue;

         if(!RG_IsPendingOrderType(OrderType()))
            continue;

         if(OrderSymbol()!=sym || OrderMagicNumber()!=magic)
            continue;

         int g2=0;
         int l2=0;

         if(!RG_SplitParse(OrderComment(),g2,l2) || g2!=gid)
            continue;

         ArrayResize(members,n+1);
         members[n]=OrderTicket();
         n++;
      }
   }

   g_RG_LastCancelTotal=n;

   for(int k=0;k<n;k++)
   {
      if(RG_DeletePendingTicket(members[k]))
      {
         g_RG_LastCancelDone++;
         Print("Pending order cancelled. Ticket : ",members[k]);
      }
   }

   return(g_RG_LastCancelDone==g_RG_LastCancelTotal);
}


//----------------------------------------------------
// Close Partial Position
//----------------------------------------------------

bool RG_ClosePartial(
   int ticket,
   double lots)
{
   if(ticket <= 0)
      return(false);

   if(lots <= 0)
      return(false);

   if(!OrderSelect(ticket,SELECT_BY_TICKET))
   {
      Print(
         "ClosePartial : OrderSelect Failed. Ticket = ",
         ticket);

      return(false);
   }

   if(OrderType()!=OP_BUY &&
      OrderType()!=OP_SELL)
      return(false);

   double currentLots = OrderLots();

   if(currentLots <= 0)
      return(false);

   //--------------------------------------------------
   // Never close more than current volume
   //--------------------------------------------------

   if(lots > currentLots)
      lots = currentLots;

   double minLot =
      MarketInfo(
         OrderSymbol(),
         MODE_MINLOT);

   double lotStep =
      MarketInfo(
         OrderSymbol(),
         MODE_LOTSTEP);

   if(lotStep <= 0)
      lotStep = 0.01;

   if(minLot <= 0)
      minLot = lotStep;

   //--------------------------------------------------
   // Normalize to broker lot step
   //--------------------------------------------------

   lots =
      MathFloor(
         lots/lotStep + 0.0000001)
      *lotStep;

   lots =
      NormalizeDouble(
         lots,
         2);

   if(lots <= 0)
      return(false);

   //--------------------------------------------------
   // Full close if requested volume equals position
   //--------------------------------------------------

   if(lots >= currentLots)
      return(RG_ClosePosition(ticket));

   //--------------------------------------------------
   // Remaining volume must be valid
   //--------------------------------------------------

   double remainingLots =
      currentLots - lots;

   if(remainingLots < minLot)
   {
      Print(
         "ClosePartial : Invalid remaining volume. Ticket = ",
         ticket);

      return(false);
   }

   RefreshRates();

   double closePrice = 0;

   if(OrderType()==OP_BUY)
      closePrice = Bid;
   else
      closePrice = Ask;

   //--------------------------------------------------
   // Execute Partial Close
   //--------------------------------------------------

   ResetLastError();

   bool result = OrderClose(
      OrderTicket(),
      lots,
      NormalizeDouble(closePrice,Digits),
      10,
      clrNONE);

   if(!result)
   {
      Print(
         "ClosePartial Error : ",
         GetLastError(),
         " Ticket : ",
         ticket,
         " Lots : ",
         DoubleToString(lots,2));

      return(false);
   }

   Print(
      "Partial Position Closed. Ticket : ",
      ticket,
      " Lots : ",
      DoubleToString(lots,2));

   return(true);
}


//----------------------------------------------------
// Fast Partial Close Helpers
//----------------------------------------------------

bool RG_CloseOneThird(int ticket)
{
   if(ticket<=0)
      return(false);

   if(!OrderSelect(ticket,SELECT_BY_TICKET))
      return(false);

   if(OrderType()!=OP_BUY && OrderType()!=OP_SELL)
      return(false);

   double currentLots=OrderLots();
   if(currentLots<=0)
      return(false);

   return(RG_ClosePartial(ticket,currentLots/3.0));
}

bool RG_CloseHalf(int ticket)
{
   if(ticket<=0)
      return(false);

   if(!OrderSelect(ticket,SELECT_BY_TICKET))
      return(false);

   if(OrderType()!=OP_BUY && OrderType()!=OP_SELL)
      return(false);

   double currentLots=OrderLots();
   if(currentLots<=0)
      return(false);

   return(RG_ClosePartial(ticket,currentLots/2.0));
}


//----------------------------------------------------
// Close All Positions
//----------------------------------------------------

bool RG_CloseAll()
{
   bool result = false;

   for(int i = OrdersTotal()-1; i >= 0; i--)
   {
      if(!OrderSelect(i,SELECT_BY_POS,MODE_TRADES))
         continue;

      if(OrderType()!=OP_BUY &&
         OrderType()!=OP_SELL)
         continue;

      if(RG_ClosePosition(OrderTicket()))
         result = true;
   }

   if(result)
      Print("Close All Completed.");
   else
      Print("Close All : No Position Closed.");

   return(result);
}


//----------------------------------------------------
// Close Buy Positions
//----------------------------------------------------

bool RG_CloseBuy()
{
   bool result = false;

   for(int i = OrdersTotal()-1; i >= 0; i--)
   {
      if(!OrderSelect(i,SELECT_BY_POS,MODE_TRADES))
         continue;

      if(OrderSymbol()!=Symbol())
         continue;

      if(OrderType()!=OP_BUY)
         continue;

      if(RG_ClosePosition(OrderTicket()))
         result = true;
   }

   return(result);
}


//----------------------------------------------------
// Close Sell Positions
//----------------------------------------------------

bool RG_CloseSell()
{
   bool result = false;

   for(int i = OrdersTotal()-1; i >= 0; i--)
   {
      if(!OrderSelect(i,SELECT_BY_POS,MODE_TRADES))
         continue;

      if(OrderSymbol()!=Symbol())
         continue;

      if(OrderType()!=OP_SELL)
         continue;

      if(RG_ClosePosition(OrderTicket()))
         result = true;
   }

   return(result);
}

#endif