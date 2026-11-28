#ifndef __RG_TRADE_MQH__
#define __RG_TRADE_MQH__

#include <RG_Settings.mqh>
#include <RG_Runtime.mqh>
#include <Trade/RG_PositionSizer.mqh>
#include <Trade/RG_Broker.mqh>
#include <Trade/RG_PositionManager.mqh>
#include <Trade/RG_MultiTP.mqh>

//====================================================
// HAMI10zL: SET timing + short wait instead of blind Sleep()
//
// MT4 freezes the whole terminal while the EA is inside a trade call. A SET
// with 3 parts used to do 3 x (OrderSend + Sleep(300) + OrderModify). The blind
// sleeps are replaced by a wait that ends as soon as the new order can be
// selected, and the time of every phase is measured (HAMI PERF SET ...).
//====================================================
uint g_RG_PerfSendMs=0;
uint g_RG_PerfWaitMs=0;
uint g_RG_PerfProtectMs=0;

void RG_PerfResetSet()
{
   g_RG_PerfSendMs=0;
   g_RG_PerfWaitMs=0;
   g_RG_PerfProtectMs=0;
}

void RG_WaitOrderVisible(int ticket)
{
   uint t0=GetTickCount();

   for(int w=0;w<25;w++)
   {
      if(OrderSelect(ticket,SELECT_BY_TICKET))
         break;

      Sleep(20);
   }

   g_RG_PerfWaitMs+=GetTickCount()-t0;
}

//====================================================
// Modify Order
//====================================================

bool RG_ModifyOrder(
   const int ticket,
   const double sl,
   const double tp)
{
   if(ticket<=0)
      return(false);

   if(!OrderSelect(ticket,SELECT_BY_TICKET))
      return(false);

   ResetLastError();

   bool result=
      OrderModify(
         OrderTicket(),
         OrderOpenPrice(),
         sl,
         tp,
         0,
         clrNONE
      );

   if(!result)
   {
      Print(
         "HAMI Modify Error : ",
         GetLastError()
      );

      return(false);
   }

   return(true);
}

//====================================================
// Apply Initial Protection
//====================================================

// tpPointsOverride >= 0 : Take Profit distance (broker points) of THIS order
//                          (0 = no TP). Used when SET opens one order per TP.
// tpPointsOverride  < 0 : the Preview's farthest TP (single order).
bool RG_ApplyInitialProtectionEx(int ticket,int tpPointsOverride)
{
   if(ticket<=0)
      return(false);

   if(!OrderSelect(ticket,SELECT_BY_TICKET))
      return(false);

   int runtimeSL=
      RG_RuntimeStopLoss();

   int runtimeTP=
      (tpPointsOverride>=0 ?
       tpPointsOverride :
       RG_RuntimeTakeProfit());

   double sl=0;
   double tp=0;

   //-------------------------------------------------
   // BUY
   //-------------------------------------------------

   if(OrderType()==OP_BUY)
   {
      if(RG_RuntimeUseStopLoss() && runtimeSL>0)
      {
         sl=
            OrderOpenPrice()-
            runtimeSL*RG_Point();

         sl=
            RG_CorrectBuySL(
               sl,
               OrderOpenPrice()
            );
      }

      if(RG_RuntimeUseTakeProfit() && runtimeTP>0)
      {
         tp=
            OrderOpenPrice()+
            runtimeTP*RG_Point();

         tp=
            RG_NormalizePrice(tp);
      }
   }

   //-------------------------------------------------
   // SELL
   //-------------------------------------------------

   else if(OrderType()==OP_SELL)
   {
      if(RG_RuntimeUseStopLoss() && runtimeSL>0)
      {
         sl=
            OrderOpenPrice()+
            runtimeSL*RG_Point();

         sl=
            RG_CorrectSellSL(
               sl,
               OrderOpenPrice()
            );
      }

      if(RG_RuntimeUseTakeProfit() && runtimeTP>0)
      {
         tp=
            OrderOpenPrice()-
            runtimeTP*RG_Point();

         tp=
            RG_NormalizePrice(tp);
      }
   }
   else
   {
      return(false);
   }

   //-------------------------------------------------
   // Nothing to modify
   //-------------------------------------------------

   bool ok=true;

   if(sl>0 || tp>0)
      ok=RG_ModifyOrder(ticket,sl,tp);

   return(ok);
}

bool RG_ApplyInitialProtection(int ticket)
{
   return(RG_ApplyInitialProtectionEx(ticket,-1));
}

// SL / TP of a new order, timed, with ONE retry (a transient busy / requote
// error must not leave the position without its stop).
bool RG_ProtectNewOrder(int ticket,int tpPointsOverride)
{
   uint t0=GetTickCount();

   bool ok=RG_ApplyInitialProtectionEx(ticket,tpPointsOverride);

   if(!ok)
   {
      Sleep(150);
      RefreshRates();
      ok=RG_ApplyInitialProtectionEx(ticket,tpPointsOverride);
   }

   g_RG_PerfProtectMs+=GetTickCount()-t0;

   return(ok);
}

//====================================================
// BUY
//====================================================

int RG_SendBuyOrder()
{
   if(!RG_CheckPositionLimit())
      return(-1);

   RefreshRates();

   double lot=
      RG_GetVolume();

   if(!RG_CheckVolumeLimit(lot))
      return(-1);

   ResetLastError();

   uint sendT0=GetTickCount();

   int ticket=
      OrderSend(
         Symbol(),
         OP_BUY,
         lot,
         Ask,
         10,
         0,
         0,
         "HAMI BUY",
         RG_RuntimeMagicNumber(),
         0,
         clrNONE
      );

   if(ticket<0)
   {
      Print(
         "HAMI BUY OrderSend Error : ",
         GetLastError()
      );

      return(-1);
   }

   g_RG_PerfSendMs+=GetTickCount()-sendT0;
   RG_WaitOrderVisible(ticket);

   if(!RG_ProtectNewOrder(ticket,-1))
   {
      Print(
         "HAMI BUY protection failed. Ticket=",
         ticket
      );
   }

   return(ticket);
}

//====================================================
// SELL
//====================================================

int RG_SendSellOrder()
{
   if(!RG_CheckPositionLimit())
      return(-1);

   RefreshRates();

   double lot=
      RG_GetVolume();

   if(!RG_CheckVolumeLimit(lot))
      return(-1);

   ResetLastError();

   uint sendT0=GetTickCount();

   int ticket=
      OrderSend(
         Symbol(),
         OP_SELL,
         lot,
         Bid,
         10,
         0,
         0,
         "HAMI SELL",
         RG_RuntimeMagicNumber(),
         0,
         clrNONE
      );

   if(ticket<0)
   {
      Print(
         "HAMI SELL OrderSend Error : ",
         GetLastError()
      );

      return(-1);
   }

   g_RG_PerfSendMs+=GetTickCount()-sendT0;
   RG_WaitOrderVisible(ticket);

   if(!RG_ProtectNewOrder(ticket,-1))
   {
      Print(
         "HAMI SELL protection failed. Ticket=",
         ticket
      );
   }

   return(ticket);
}

//====================================================
// SET with TP1 / TP2 / TP3: one order per take profit
//
// Returns the ticket of the first (nearest TP) order, or -1.
// With a single order (no TP, one TP, or a volume that cannot be divided)
// this is exactly the classic BUY / SELL order.
//====================================================

int RG_SendMarketSplit(int direction)
{
   g_RG_SplitLastTotal=0.0;

   double total=RG_GetVolume();

   int n=RG_SplitAllocate(total,Symbol());

   if(n<=1)
   {
      if(direction==OP_BUY)
         return(RG_SendBuyOrder());

      return(RG_SendSellOrder());
   }

   // One limit check for the whole trade.
   if(!RG_CheckPositionLimit())
      return(-1);

   RefreshRates();

   if(!RG_CheckVolumeLimit(total))
      return(-1);

   int type=(direction==OP_BUY ? OP_BUY : OP_SELL);
   int gid=RG_SplitNewGroupId();

   // The allocation is a global: keep a copy, the next calls reuse it.
   int    count=g_RG_SplitCount;
   int    levels[3];
   double lots[3];

   for(int c=0;c<count;c++)
   {
      levels[c]=g_RG_SplitLevel[c];
      lots[c]=g_RG_SplitLots[c];
   }

   int first=-1;
   int opened=0;

   for(int i=0;i<count;i++)
   {
      RefreshRates();

      double price=(type==OP_BUY ? Ask : Bid);

      ResetLastError();

      uint sendT0=GetTickCount();

      int ticket=
         OrderSend(
            Symbol(),
            type,
            lots[i],
            price,
            10,
            0,
            0,
            RG_SplitComment(gid,levels[i]),
            RG_RuntimeMagicNumber(),
            0,
            clrNONE
         );

      if(ticket<0)
      {
         Print(
            "HAMI split order TP",levels[i],
            " failed. Lots=",DoubleToString(lots[i],2),
            " Error=",GetLastError()
         );

         continue;
      }

      g_RG_PerfSendMs+=GetTickCount()-sendT0;

      // HAMI10zF: remember the group of this ticket (survives a partial close).
      RG_SplitRegSet(ticket,gid,levels[i]);

      RG_WaitOrderVisible(ticket);

      if(!RG_ProtectNewOrder(ticket,RG_RuntimeTPPoints(levels[i])))
      {
         Print(
            "HAMI split protection failed. Ticket=",
            ticket
         );
      }

      if(first<0)
         first=ticket;

      opened++;
      g_RG_SplitLastTotal+=lots[i];
   }

   if(opened<count)
      Print("HAMI: only ",opened," of ",count," TP orders were opened.");

   return(first);
}

//====================================================
// Shortcuts
//====================================================

bool RG_Buy()
{
   return(RG_SendBuyOrder()>0);
}

bool RG_Sell()
{
   return(RG_SendSellOrder()>0);
}

#endif