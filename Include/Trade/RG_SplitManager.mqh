#ifndef __RG_SPLITMANAGER_MQH__
#define __RG_SPLITMANAGER_MQH__

#include <RG_Settings.mqh>
#include <RG_Runtime.mqh>
#include <Trade/RG_SplitCore.mqh>
#include <Trade/RG_RiskFree.mqh>
#include <Trade/RG_Trailing.mqh>

//====================================================
// RiskGuard MT4
// SPLIT GROUP MANAGER
//
// When the order of TPn of a group is closed by its take profit, the OTHER
// orders of the same group get the configured management:
//
//   TPn_SLAction : keep SL / move SL to Break-Even / to Risk-Free /
//                  to the previous TP (TP1 -> Break-Even)
//   TPn_ArmTrailing : arm the per-order Trailing engine
//
// Example (defaults): TP1 reached -> the TP2 and TP3 orders move to Break-Even;
// TP2 reached -> the TP3 order moves to the TP1 price.
//
// Everything else (SL / TP lines, BE, RF, TR, X buttons, dragging the native
// TP line of any order) is plain MT4 + the existing panel.
//====================================================

int g_RG_SM_Known[64];
int g_RG_SM_KnownCount=0;
uint g_RG_SM_LastRun=0;

string RG_SM_Key(int gid)
{
   return("RG_SPLITM_"+IntegerToString(gid));
}

double RG_SM_MinStopDistance(string symbol)
{
   double point=MarketInfo(symbol,MODE_POINT);
   double stopLevel=MarketInfo(symbol,MODE_STOPLEVEL);
   double freeze=MarketInfo(symbol,MODE_FREEZELEVEL);

   return(MathMax(stopLevel,freeze)*point);
}

// Move SL only in the protective direction.
// true = SL is now at (or beyond) newSL, false = retry later.
bool RG_SM_MoveSL(int ticket,double newSL)
{
   if(ticket<=0 || newSL<=0.0)
      return(false);

   if(!OrderSelect(ticket,SELECT_BY_TICKET))
      return(false);

   int type=OrderType();
   string sym=OrderSymbol();
   int digits=(int)MarketInfo(sym,MODE_DIGITS);
   double point=MarketInfo(sym,MODE_POINT);
   double bid=MarketInfo(sym,MODE_BID);
   double ask=MarketInfo(sym,MODE_ASK);
   double minDist=RG_SM_MinStopDistance(sym);
   double cur=OrderStopLoss();

   newSL=NormalizeDouble(newSL,digits);

   if(point<=0.0 || bid<=0.0 || ask<=0.0)
      return(false);

   if(type==OP_BUY)
   {
      if(cur>0.0 && newSL<=cur+point/2.0)
         return(true);

      if(newSL>bid-minDist)
         return(false);
   }
   else if(type==OP_SELL)
   {
      if(cur>0.0 && newSL>=cur-point/2.0)
         return(true);

      if(newSL<ask+minDist)
         return(false);
   }
   else
      return(false);

   ResetLastError();

   if(!OrderModify(ticket,OrderOpenPrice(),newSL,OrderTakeProfit(),0,clrNONE))
   {
      Print("RG Split: SL move failed. Ticket=",ticket," Error=",GetLastError());
      return(false);
   }

   return(true);
}

// Apply the management of TP 'level' to one order. prevTP = price of the
// previous TP level (0 = unknown).
bool RG_SM_ApplyToOrder(int ticket,int level,double prevTP)
{
   int action=RG_RuntimeDefaultTPAction(level);

   bool ok=true;

   if(action!=(int)RG_TPSL_NONE)
   {
      if(!OrderSelect(ticket,SELECT_BY_TICKET))
         return(false);

      double entry=OrderOpenPrice();

      if(action==(int)RG_TPSL_BE)
      {
         ok=RG_SM_MoveSL(ticket,entry);
      }
      else if(action==(int)RG_TPSL_RF)
      {
         if(!RG_ApplyManualRiskFree(ticket))
            ok=RG_SM_MoveSL(ticket,entry);
      }
      else if(action==(int)RG_TPSL_PREV)
      {
         ok=RG_SM_MoveSL(ticket,(prevTP>0.0 ? prevTP : entry));
      }
   }

   if(ok && RG_RuntimeDefaultTPTrail(level))
      RG_SetTrailingEnabled(ticket,true);

   return(ok);
}

// A closed order reached its take profit?
bool RG_SM_ClosedByTP()
{
   double tp=OrderTakeProfit();

   if(tp<=0.0)
      return(false);

   if(StringFind(OrderComment(),"[tp]",0)>=0)
      return(true);

   double point=MarketInfo(OrderSymbol(),MODE_POINT);

   return(MathAbs(OrderClosePrice()-tp)<=point*30.0);
}

// Take profit price of the order of TP 'level' of a group (open or closed).
double RG_SM_LevelTP(int gid,int level)
{
   if(level<1)
      return(0.0);

   for(int i=OrdersTotal()-1;i>=0;i--)
   {
      if(!OrderSelect(i,SELECT_BY_POS,MODE_TRADES))
         continue;

      int g=0;
      int l=0;

      if(RG_SplitParse(OrderComment(),g,l) && g==gid && l==level)
         return(OrderTakeProfit());
   }

   int scanned=0;

   for(int j=OrdersHistoryTotal()-1;j>=0 && scanned<120;j--,scanned++)
   {
      if(!OrderSelect(j,SELECT_BY_POS,MODE_HISTORY))
         continue;

      int g2=0;
      int l2=0;

      if(RG_SplitParse(OrderComment(),g2,l2) && g2==gid && l2==level)
         return(OrderTakeProfit());
   }

   return(0.0);
}

void RG_ProcessSplitGroups()
{
   // Throttle: the history scan is only needed about twice a second.
   uint now=GetTickCount();

   if(now-g_RG_SM_LastRun<500)
      return;

   g_RG_SM_LastRun=now;

   // Open members of this symbol, grouped
   int gids[64];
   int lvls[64];
   int tks[64];
   int count=0;

   for(int i=OrdersTotal()-1;i>=0 && count<64;i--)
   {
      if(!OrderSelect(i,SELECT_BY_POS,MODE_TRADES))
         continue;

      if(OrderSymbol()!=Symbol())
         continue;

      if(OrderMagicNumber()!=RG_RuntimeMagicNumber())
         continue;

      if(OrderType()!=OP_BUY && OrderType()!=OP_SELL)
         continue;

      int g=0;
      int l=0;

      if(!RG_SplitParse(OrderComment(),g,l))
         continue;

      gids[count]=g;
      lvls[count]=l;
      tks[count]=OrderTicket();
      count++;
   }

   // Distinct groups
   int groups[32];
   int groupCount=0;

   for(int a=0;a<count;a++)
   {
      bool known=false;

      for(int b=0;b<groupCount;b++)
         if(groups[b]==gids[a])
            known=true;

      if(!known && groupCount<32)
      {
         groups[groupCount]=gids[a];
         groupCount++;
      }
   }

   for(int gi=0;gi<groupCount;gi++)
   {
      int gid=groups[gi];

      double maskValue=0.0;
      string key=RG_SM_Key(gid);

      if(GlobalVariableCheck(key))
         maskValue=GlobalVariableGet(key);

      int mask=(int)MathRound(maskValue);

      // Recently closed orders of this group
      int scanned=0;

      for(int h=OrdersHistoryTotal()-1;h>=0 && scanned<120;h--,scanned++)
      {
         if(!OrderSelect(h,SELECT_BY_POS,MODE_HISTORY))
            continue;

         if(OrderSymbol()!=Symbol() || OrderMagicNumber()!=RG_RuntimeMagicNumber())
            continue;

         int hg=0;
         int hl=0;

         if(!RG_SplitParse(OrderComment(),hg,hl) || hg!=gid)
            continue;

         int bit=(1<<hl);

         if((mask&bit)!=0)
            continue;

         if(!RG_SM_ClosedByTP())
            continue;

         // TP 'hl' was reached: manage the other orders of the group.
         double prevTP=RG_SM_LevelTP(gid,hl-1);

         bool allOk=true;

         for(int m=0;m<count;m++)
         {
            if(gids[m]!=gid)
               continue;

            if(!RG_SM_ApplyToOrder(tks[m],hl,prevTP))
               allOk=false;
         }

         if(allOk)
         {
            mask|=bit;
            GlobalVariableSet(key,(double)mask);
         }
      }
   }

   // Groups that are gone: forget their state.
   for(int k=0;k<g_RG_SM_KnownCount;k++)
   {
      bool still=false;

      for(int q=0;q<groupCount;q++)
         if(groups[q]==g_RG_SM_Known[k])
            still=true;

      if(!still && GlobalVariableCheck(RG_SM_Key(g_RG_SM_Known[k])))
         GlobalVariableDel(RG_SM_Key(g_RG_SM_Known[k]));
   }

   g_RG_SM_KnownCount=groupCount;

   for(int n=0;n<groupCount;n++)
      g_RG_SM_Known[n]=groups[n];
}

#endif
