#ifndef __RG_RISKFREE_MQH__
#define __RG_RISKFREE_MQH__

#include <RG_Settings.mqh>
#include <Trade/RG_SlWatch.mqh>

// Runtime switch controlled only by the panel. Auto RF starts OFF.
bool g_RG_AutoRiskFreeEnabled=false;

string RG_AutoRiskFreeStateKey()
{
   return("RG_AUTO_RF_STATE_"+IntegerToString(AccountNumber())+"_"+IntegerToString((int)ChartID()));
}

bool RG_AutoRiskFreeEnabled()
{
   string key=RG_AutoRiskFreeStateKey();
   if(GlobalVariableCheck(key))
      g_RG_AutoRiskFreeEnabled=(GlobalVariableGet(key)>0.5);
   return(g_RG_AutoRiskFreeEnabled);
}

void RG_SetAutoRiskFreeEnabled(bool enabled)
{
   g_RG_AutoRiskFreeEnabled=enabled;
   GlobalVariableSet(RG_AutoRiskFreeStateKey(),enabled?1.0:0.0);
}

//====================================================
// RiskGuard MT4 - RISK FREE
//
// BE and RF are intentionally different:
//   BE = SL at Entry.
//   RF = SL where the position closes at ZERO after
//        commission + swap (the spread is already in the
//        entry price, so it is NOT added again).
//
// RF is never applied unless the live market price is
// already farther from Entry than that cost distance.
//====================================================

string RG_RF_StateKey(int ticket)
{
   return("RG_RF_DONE_"+IntegerToString(ticket));
}

bool RG_IsRiskFreeDone(int ticket)
{
   if(ticket<=0)
      return(false);

   string key=RG_RF_StateKey(ticket);
   return(GlobalVariableCheck(key) && GlobalVariableGet(key)>0.5);
}

void RG_MarkRiskFreeDone(int ticket)
{
   if(ticket>0)
      GlobalVariableSet(RG_RF_StateKey(ticket),1.0);
}

double RG_RiskFreePipSize(string symbol)
{
   double point=MarketInfo(symbol,MODE_POINT);
   int digits=(int)MarketInfo(symbol,MODE_DIGITS);
   if(point<=0.0)
      return(0.0);
   return(point*((digits==3 || digits==5)?10.0:1.0));
}

bool RG_RiskFree_IsMarketOrder()
{
   return(OrderType()==OP_BUY || OrderType()==OP_SELL);
}

// Price distance equivalent to the commission for this ticket.
double RG_RiskFreeCommissionDistance(int ticket)
{
   if(ticket<=0 || !OrderSelect(ticket,SELECT_BY_TICKET))
      return(0.0);

   double lots=OrderLots();
   double commission=MathAbs(OrderCommission());
   double tickValue=MarketInfo(OrderSymbol(),MODE_TICKVALUE);
   double tickSize=MarketInfo(OrderSymbol(),MODE_TICKSIZE);

   if(lots<=0.0 || commission<=0.0 || tickValue<=0.0 || tickSize<=0.0)
      return(0.0);

   return(commission*tickSize/(tickValue*lots));
}

// Price distance equivalent to the swap booked so far (only a COST counts).
double RG_RiskFreeSwapDistance(int ticket)
{
   if(ticket<=0 || !OrderSelect(ticket,SELECT_BY_TICKET))
      return(0.0);

   double lots=OrderLots();
   double swap=OrderSwap();
   double tickValue=MarketInfo(OrderSymbol(),MODE_TICKVALUE);
   double tickSize=MarketInfo(OrderSymbol(),MODE_TICKSIZE);

   if(lots<=0.0 || swap>=0.0 || tickValue<=0.0 || tickSize<=0.0)
      return(0.0);

   return((-swap)*tickSize/(tickValue*lots));
}

// Total RF cost distance = current spread + commission distance.
double RG_RiskFreeCostDistance(int ticket)
{
   if(ticket<=0 || !OrderSelect(ticket,SELECT_BY_TICKET))
      return(0.0);

   string sym=OrderSymbol();
   double bid=MarketInfo(sym,MODE_BID);
   double ask=MarketInfo(sym,MODE_ASK);

   if(bid<=0.0 || ask<=0.0)
      return(0.0);

   return((ask-bid)+RG_RiskFreeCommissionDistance(ticket));
}

bool RG_RiskFreeGetTarget(int ticket,double &newSL,double &requiredDistance)
{
   newSL=0.0;
   requiredDistance=0.0;

   if(ticket<=0 || !OrderSelect(ticket,SELECT_BY_TICKET))
      return(false);

   if(!RG_RiskFree_IsMarketOrder())
      return(false);

   string sym=OrderSymbol();
   int digits=(int)MarketInfo(sym,MODE_DIGITS);
   double bid=MarketInfo(sym,MODE_BID);
   double ask=MarketInfo(sym,MODE_ASK);
   double entry=OrderOpenPrice();
   double pip=RG_RiskFreePipSize(sym);

   if(entry<=0.0 || bid<=0.0 || ask<=0.0 || pip<=0.0)
      return(false);

   double spreadDistance=(ask-bid);
   double commissionDistance=RG_RiskFreeCommissionDistance(ticket);
   double swapDistance=RG_RiskFreeSwapDistance(ticket);

   // HAMI10w: the SPREAD is already paid in the entry price (a BUY opens at Ask
   // but its stop closes at Bid, a SELL opens at Bid and closes at Ask), so the
   // zero-result stop is Entry +/- (commission + swap) only. The old code added
   // the current spread once more, so an RF stop closed in profit by ~spread.
   double zeroDistance=commissionDistance+swapDistance;
   if(zeroDistance<0.0) zeroDistance=0.0;

   // Gate: the live price must already be beyond Entry by the zero distance PLUS
   // the spread, i.e. the stop is not right on top of the current price.
   requiredDistance=zeroDistance+spreadDistance;

   double tick=MarketInfo(sym,MODE_TICKSIZE);
   if(tick<=0.0) tick=MarketInfo(sym,MODE_POINT);

   if(OrderType()==OP_BUY)
   {
      // Round UP to the tick so the result is never below zero.
      double raw=entry+zeroDistance;
      if(tick>0.0) raw=MathCeil(raw/tick-0.000001)*tick;
      newSL=NormalizeDouble(raw,digits);

      if((bid-entry)<=requiredDistance)
         return(false);

      return(true);
   }

   // SELL: round DOWN to the tick.
   double rawSell=entry-zeroDistance;
   if(tick>0.0) rawSell=MathFloor(rawSell/tick+0.000001)*tick;
   newSL=NormalizeDouble(rawSell,digits);

   if((entry-ask)<=requiredDistance)
      return(false);

   return(true);
}

bool RG_RiskFreeBrokerAllows(int ticket,double sl)
{
   if(ticket<=0 || !OrderSelect(ticket,SELECT_BY_TICKET))
      return(false);

   string sym=OrderSymbol();
   double point=MarketInfo(sym,MODE_POINT);
   double bid=MarketInfo(sym,MODE_BID);
   double ask=MarketInfo(sym,MODE_ASK);
   int minLevel=MathMax((int)MarketInfo(sym,MODE_STOPLEVEL),(int)MarketInfo(sym,MODE_FREEZELEVEL));

   if(point<=0.0 || bid<=0.0 || ask<=0.0)
      return(false);

   if(OrderType()==OP_BUY)
      return(sl<bid && (minLevel<=0 || bid-sl>=minLevel*point));

   if(OrderType()==OP_SELL)
      return(sl>ask && (minLevel<=0 || sl-ask>=minLevel*point));

   return(false);
}

//====================================================
// Manual RF
//====================================================

bool RG_ApplyManualRiskFree(int ticket)
{
   if(ticket<=0 || !OrderSelect(ticket,SELECT_BY_TICKET))
      return(false);

   if(!RG_RiskFree_IsMarketOrder())
      return(false);

   double target=0.0;
   double requiredDistance=0.0;

   if(!RG_RiskFreeGetTarget(ticket,target,requiredDistance))
   {
      Print("RG Manual RF refused: live price has not covered spread + commission. Ticket=",ticket);
      return(false);
   }

   int digits=(int)MarketInfo(OrderSymbol(),MODE_DIGITS);
   target=NormalizeDouble(target,digits);

   // Already at or beyond the valid RF level.
   if(OrderType()==OP_BUY && OrderStopLoss()>0.0 && OrderStopLoss()>=target)
   {
      RG_MarkRiskFreeDone(ticket);
      return(true);
   }

   if(OrderType()==OP_SELL && OrderStopLoss()>0.0 && OrderStopLoss()<=target)
   {
      RG_MarkRiskFreeDone(ticket);
      return(true);
   }

   if(!RG_RiskFreeBrokerAllows(ticket,target))
      return(false);

   ResetLastError();
   if(!OrderModify(ticket,OrderOpenPrice(),target,OrderTakeProfit(),0,clrNONE))
   {
      Print("RG Manual RF failed. Ticket=",ticket," Error=",GetLastError());
      return(false);
   }

   RG_SplitLinkNoteSL(ticket,target);
   RG_MarkRiskFreeDone(ticket);
   return(true);
}

//====================================================
// Automatic RF
//====================================================

bool RG_ProcessRiskFreeTicket(int ticket)
{
   if(ticket<=0 || !RG_AutoRiskFreeEnabled())
      return(false);

   if(!OrderSelect(ticket,SELECT_BY_TICKET))
      return(false);

   if(!RG_RiskFree_IsMarketOrder() || RG_IsRiskFreeDone(ticket))
      return(false);

   string sym=OrderSymbol();
   double bid=MarketInfo(sym,MODE_BID);
   double ask=MarketInfo(sym,MODE_ASK);
   double pip=RG_RiskFreePipSize(sym);
   double entry=OrderOpenPrice();
   double trigger=RG_RuntimeRiskFreeTriggerPipsFor(sym)*pip;

   if(bid<=0.0 || ask<=0.0 || pip<=0.0 || entry<=0.0)
      return(false);

   // Auto RF first waits for the user-defined trigger from Entry.
   if(OrderType()==OP_BUY && bid-entry<trigger)
      return(false);

   if(OrderType()==OP_SELL && entry-ask<trigger)
      return(false);

   double target=0.0;
   double requiredDistance=0.0;

   // This second check enforces the real RF rule:
   // live price must be beyond Entry by more than spread + commission.
   if(!RG_RiskFreeGetTarget(ticket,target,requiredDistance))
      return(false);

   if(OrderType()==OP_BUY && OrderStopLoss()>0.0 && OrderStopLoss()>=target)
   {
      RG_MarkRiskFreeDone(ticket);
      return(false);
   }

   if(OrderType()==OP_SELL && OrderStopLoss()>0.0 && OrderStopLoss()<=target)
   {
      RG_MarkRiskFreeDone(ticket);
      return(false);
   }

   if(!RG_RiskFreeBrokerAllows(ticket,target))
      return(false);

   ResetLastError();
   if(!OrderModify(ticket,OrderOpenPrice(),target,OrderTakeProfit(),0,clrNONE))
   {
      Print("RG Auto RF failed. Ticket=",ticket," Error=",GetLastError());
      return(false);
   }

   RG_SplitLinkNoteSL(ticket,target);
   RG_MarkRiskFreeDone(ticket);
   return(true);
}

void RG_ProcessRiskFree()
{
   if(!RG_AutoRiskFreeEnabled())
      return;

   for(int i=OrdersTotal()-1;i>=0;i--)
   {
      if(!OrderSelect(i,SELECT_BY_POS,MODE_TRADES))
         continue;

      if(!RG_RiskFree_IsMarketOrder())
         continue;

      RG_ProcessRiskFreeTicket(OrderTicket());
   }
}

#endif
