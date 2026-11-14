#ifndef __RG_MULTITP_MQH__
#define __RG_MULTITP_MQH__

#include <RG_Settings.mqh>
#include <RG_Runtime.mqh>

//====================================================
// RiskGuard MT4
// MULTI TAKE PROFIT - volume split helpers
//
// One SET opens ONE ORDER PER TAKE PROFIT (TP1 nearest ... TP3 farthest), all
// with the same Stop Loss. Every order is a normal MT4 position with its own
// native SL / TP lines, so the chart shows them exactly as if no EA existed.
//
// This file holds the pure helpers shared by the Preview and the sender:
// how the total volume is divided between the TP orders, the initial R:R and
// the text of the SL actions. See RG_SplitCore.mqh / RG_Trade.mqh.
//
// A volume that cannot be divided (percentage below the minimum lot, or the
// remainder would be below the minimum lot) is given to the next TP and finally
// to the farthest TP - e.g. 0.01 lot with 30/30/40 -> one order on TP3.
//====================================================

#define RG_MTP_LEVELS 3

struct RGTPPlan
{
   double price[3];      // 0.0 = level does not exist
   int    closePct[3];   // % of the TOTAL volume for this TP order
   int    action[3];     // ENUM_RG_TP_SL_ACTION (applied to the other orders)
   bool   trail[3];      // arm Trailing on the other orders
   bool   hit[3];        // (unused by the Preview)
   bool   slDone[3];
   double eff[3];        // real % of the total volume (display)
   double lots0;
   double entry0;
   double sl0;
   double rr0;
};

//====================================================
// Text helpers
//====================================================

string RG_MTP_ActionText(int action)
{
   if(action==(int)RG_TPSL_BE)   return("SL -> BE");
   if(action==(int)RG_TPSL_RF)   return("SL -> RF");
   if(action==(int)RG_TPSL_PREV) return("SL -> prev TP");
   return("SL keep");
}

// Short text used on chart labels.
string RG_MTP_ActionShort(int action)
{
   if(action==(int)RG_TPSL_BE)   return("BE");
   if(action==(int)RG_TPSL_RF)   return("RF");
   if(action==(int)RG_TPSL_PREV) return("prevTP");
   return("");
}

int RG_MTP_NextAction(int action)
{
   int a=action+1;

   if(a>3)
      a=0;

   return(a);
}

//====================================================
// Plan container helpers
//====================================================

void RG_MTP_Reset(RGTPPlan &plan)
{
   for(int i=0;i<3;i++)
   {
      plan.price[i]=0.0;
      plan.closePct[i]=RG_RuntimeDefaultTPClose(i+1);
      plan.action[i]=RG_RuntimeDefaultTPAction(i+1);
      plan.trail[i]=RG_RuntimeDefaultTPTrail(i+1);
      plan.hit[i]=false;
      plan.slDone[i]=true;
      plan.eff[i]=0.0;
   }

   plan.lots0=0.0;
   plan.entry0=0.0;
   plan.sl0=0.0;
   plan.rr0=0.0;
}

int RG_MTP_ActiveCount(RGTPPlan &plan)
{
   int c=0;

   for(int i=0;i<3;i++)
      if(plan.price[i]>0.0 && !plan.hit[i])
         c++;

   return(c);
}

int RG_MTP_LevelCount(RGTPPlan &plan)
{
   int c=0;

   for(int i=0;i<3;i++)
      if(plan.price[i]>0.0)
         c++;

   return(c);
}

int RG_MTP_HitCount(RGTPPlan &plan)
{
   int c=0;

   for(int i=0;i<3;i++)
      if(plan.price[i]>0.0 && plan.hit[i])
         c++;

   return(c);
}

// Index (0..2) of the last active level, or -1.
int RG_MTP_LastActiveIndex(RGTPPlan &plan)
{
   for(int i=2;i>=0;i--)
      if(plan.price[i]>0.0 && !plan.hit[i])
         return(i);

   return(-1);
}

// Farthest not-yet-reached level (this is the broker TP). 0 if none.
double RG_MTP_FarthestActivePrice(RGTPPlan &plan)
{
   int i=RG_MTP_LastActiveIndex(plan);

   if(i<0)
      return(0.0);

   return(plan.price[i]);
}

// Remove gaps so TP1 is always the nearest existing level.
// Every field of a level moves together with its price.
void RG_MTP_Compact(RGTPPlan &plan)
{
   double pr[3];
   int    cl[3];
   int    ac[3];
   bool   tr[3];
   bool   ht[3];
   bool   sd[3];

   int k=0;

   for(int i=0;i<3;i++)
   {
      if(plan.price[i]<=0.0)
         continue;

      pr[k]=plan.price[i];
      cl[k]=plan.closePct[i];
      ac[k]=plan.action[i];
      tr[k]=plan.trail[i];
      ht[k]=plan.hit[i];
      sd[k]=plan.slDone[i];
      k++;
   }

   for(int j=k;j<3;j++)
   {
      pr[j]=0.0;
      cl[j]=RG_RuntimeDefaultTPClose(j+1);
      ac[j]=RG_RuntimeDefaultTPAction(j+1);
      tr[j]=RG_RuntimeDefaultTPTrail(j+1);
      ht[j]=false;
      sd[j]=true;
   }

   for(int m=0;m<3;m++)
   {
      plan.price[m]=pr[m];
      plan.closePct[m]=cl[m];
      plan.action[m]=ac[m];
      plan.trail[m]=tr[m];
      plan.hit[m]=ht[m];
      plan.slDone[m]=sd[m];
   }
}

bool RG_MTP_PlanValid(int type,double entry,RGTPPlan &plan)
{
   int direction=type;

   if(type==OP_BUYLIMIT || type==OP_BUYSTOP)
      direction=OP_BUY;

   if(type==OP_SELLLIMIT || type==OP_SELLSTOP)
      direction=OP_SELL;

   return(
      RG_RuntimeTPSetValid(
         direction,
         entry,
         plan.price[0],
         plan.price[1],
         plan.price[2]
      )
   );
}

// Initial R:R based on Stop Loss and TP1 (the nearest target).
double RG_MTP_RiskReward(double entry,double sl,double tp1)
{
   if(entry<=0.0 || sl<=0.0 || tp1<=0.0)
      return(0.0);

   double risk=MathAbs(entry-sl);

   if(risk<=0.0)
      return(0.0);

   return(MathAbs(tp1-entry)/risk);
}

// Volume to close at a level (see RG_MTP_ExecuteLevel):
//   > 0 and < lotsNow : partial close of that volume
//   >= lotsNow        : the level closes everything that is still open
//   0                 : the volume cannot be split at this level (percentage
//                       below the minimum lot, or the remainder would be below
//                       the minimum lot) -> the volume stays open and goes to
//                       the next level, finally to the farthest TP
double RG_MTP_PartialVolume(string sym,double lots0,double lotsNow,int pct)
{
   double step=MarketInfo(sym,MODE_LOTSTEP);
   double minLot=MarketInfo(sym,MODE_MINLOT);

   if(step<=0.0)
      step=0.01;

   if(minLot<=0.0)
      minLot=step;

   if(pct<=0)
      return(0.0);

   double vol=lots0*((double)pct)/100.0;

   vol=MathFloor(vol/step+0.0000001)*step;

   if(vol<minLot-0.0000001)
      return(0.0);

   // Explicit "close everything at this level" (e.g. 100%).
   if(vol>=lotsNow-0.0000001)
      return(lotsNow);

   // The part that stays open must still be a tradable volume.
   if(lotsNow-vol<minLot-0.0000001)
      return(0.0);

   return(NormalizeDouble(vol,2));
}

// Fill plan.eff[]: the share of the INITIAL volume that each active level
// will really close, simulating lot step / minimum lot. Example: 0.01 lot with
// 30% / 30% / 40% -> TP1 0%, TP2 0%, TP3 100%.
void RG_MTP_ComputeEffective(RGTPPlan &plan,double lots0,double lotsNow,string sym)
{
   int last=RG_MTP_LastActiveIndex(plan);

   double remaining=lotsNow;

   if(remaining<0.0)
      remaining=0.0;

   for(int i=0;i<3;i++)
   {
      plan.eff[i]=0.0;

      if(plan.price[i]<=0.0)
         continue;

      if(plan.hit[i])
      {
         plan.eff[i]=plan.closePct[i];
         continue;
      }

      double vol=0.0;

      if(i==last)
         vol=remaining;
      else
         vol=RG_MTP_PartialVolume(sym,lots0,remaining,plan.closePct[i]);

      if(vol>remaining)
         vol=remaining;

      if(lots0>0.0)
         plan.eff[i]=vol/lots0*100.0;

      remaining-=vol;

      if(remaining<0.0)
         remaining=0.0;
   }
}


#endif
