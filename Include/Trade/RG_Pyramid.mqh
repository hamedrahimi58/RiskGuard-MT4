#ifndef __RG_PYRAMID_MQH__
#define __RG_PYRAMID_MQH__

#include <RG_Settings.mqh>
#include <RG_Runtime.mqh>

//====================================================
// RiskGuard MT4
// PYRAMID POSITION SIZING
//
// In % risk mode the allowed volume is calculated from the balance risk
// (as always) and then adjusted by a share of the net result of the last N
// closed trades of this EA:
//
//   Example (balance 1000$, Gold, SL 15 pips, Risk 1%):
//     last 4 trades +30, +6, -15, +13 = +34$   pyramid 20%  ->  +6.8$
//     balance risk 10$ -> 0.06 lot       risk 10 + 6.8 = 16.8$ -> 0.11 lot
//   A negative net result lowers the volume in the same proportion. If the
//   result is below the minimum lot the position is NOT ALLOWED.
//
// Partial closes (TP1/TP2) belong to ONE trade: the chain of closed orders
// "from #ticket" is summed and counted as a single trade. A trade that is
// still open (partially closed) is not counted yet.
//====================================================

#define RG_PYR_MAX_ROWS 300

// Last calculation (shown by the panel)
bool   g_RG_PyrNotAllowed=false;
double g_RG_PyrAdd=0.0;        // money added to (or removed from) the risk
double g_RG_PyrNet=0.0;        // net result of the counted trades
int    g_RG_PyrUsed=0;         // how many trades were counted
double g_RG_PyrBaseLot=0.0;    // volume without the pyramid

double g_RG_PyrCacheNet=0.0;
int    g_RG_PyrCacheUsed=0;
int    g_RG_PyrCacheN=-1;
uint   g_RG_PyrCacheTick=0;

//====================================================
// Settings (persist per account, inputs are the defaults)
//====================================================

string RG_PyrKey(string name)
{
   return("RG_PYR_"+name+"_"+IntegerToString(AccountNumber()));
}

bool RG_PyramidEnabled()
{
   string k=RG_PyrKey("ON");

   if(GlobalVariableCheck(k))
      return(GlobalVariableGet(k)>0.5);

   return(UsePyramid);
}

void RG_PyramidSetEnabled(bool on)
{
   GlobalVariableSet(RG_PyrKey("ON"),(on ? 1.0 : 0.0));
}

double RG_PyramidPercentValue()
{
   double v=PyramidPercent;
   string k=RG_PyrKey("PCT");

   if(GlobalVariableCheck(k))
      v=GlobalVariableGet(k);

   if(v<0.0) v=0.0;
   if(v>500.0) v=500.0;

   return(v);
}

void RG_PyramidSetPercent(double v)
{
   if(v<0.0) v=0.0;
   if(v>500.0) v=500.0;

   GlobalVariableSet(RG_PyrKey("PCT"),v);
   g_RG_PyrCacheTick=0;
}

int RG_PyramidTradesValue()
{
   int v=PyramidTrades;
   string k=RG_PyrKey("N");

   if(GlobalVariableCheck(k))
      v=(int)MathRound(GlobalVariableGet(k));

   if(v<1) v=1;
   if(v>20) v=20;

   return(v);
}

void RG_PyramidSetTrades(int v)
{
   if(v<1) v=1;
   if(v>20) v=20;

   GlobalVariableSet(RG_PyrKey("N"),(double)v);
   g_RG_PyrCacheTick=0;
}

//====================================================
// Net result of the last N closed trades
//====================================================

int RG_PyrParent(string comment)
{
   int pos=StringFind(comment,"from #",0);

   if(pos<0)
      return(0);

   return((int)StringToInteger(StringSubstr(comment,pos+6)));
}

// Closed rows of the last scan (global arrays: no array parameters needed)
int      g_RG_PyrTickets[RG_PYR_MAX_ROWS];
int      g_RG_PyrParents[RG_PYR_MAX_ROWS];
datetime g_RG_PyrCloses[RG_PYR_MAX_ROWS];
double   g_RG_PyrProfits[RG_PYR_MAX_ROWS];
int      g_RG_PyrRows=0;

int RG_PyrFindRow(int ticket)
{
   for(int i=0;i<g_RG_PyrRows;i++)
      if(g_RG_PyrTickets[i]==ticket)
         return(i);

   return(-1);
}

// Oldest ancestor of a position (the ticket of the original order).
int RG_PyrRootOf(int ticket,int parent)
{
   int id=ticket;
   int par=parent;

   for(int g=0;g<8 && par>0;g++)
   {
      id=par;

      int j=RG_PyrFindRow(par);

      if(j<0)
         break;

      par=g_RG_PyrParents[j];
   }

   return(id);
}

double RG_PyramidNetResult(int count,int &used)
{
   used=0;

   // History is scanned at most every 3 seconds.
   if(g_RG_PyrCacheN==count && GetTickCount()-g_RG_PyrCacheTick<3000 && g_RG_PyrCacheTick!=0)
   {
      used=g_RG_PyrCacheUsed;
      return(g_RG_PyrCacheNet);
   }

   g_RG_PyrRows=0;

   int total=OrdersHistoryTotal();

   for(int i=total-1;i>=0 && g_RG_PyrRows<RG_PYR_MAX_ROWS;i--)
   {
      if(!OrderSelect(i,SELECT_BY_POS,MODE_HISTORY))
         continue;

      int type=OrderType();

      if(type!=OP_BUY && type!=OP_SELL)
         continue;

      if(OrderMagicNumber()!=RG_RuntimeMagicNumber())
         continue;

      if(OrderCloseTime()<=0)
         continue;

      g_RG_PyrTickets[g_RG_PyrRows]=OrderTicket();
      g_RG_PyrParents[g_RG_PyrRows]=RG_PyrParent(OrderComment());
      g_RG_PyrCloses[g_RG_PyrRows]=OrderCloseTime();
      g_RG_PyrProfits[g_RG_PyrRows]=OrderProfit()+OrderSwap()+OrderCommission();
      g_RG_PyrRows++;
   }

   // Group the rows by original position.
   int    gRoot[RG_PYR_MAX_ROWS];
   double gProfit[RG_PYR_MAX_ROWS];
   datetime gClose[RG_PYR_MAX_ROWS];
   bool   gOpen[RG_PYR_MAX_ROWS];
   int    groups=0;

   for(int r=0;r<g_RG_PyrRows;r++)
   {
      int root=RG_PyrRootOf(g_RG_PyrTickets[r],g_RG_PyrParents[r]);
      int gi=-1;

      for(int q=0;q<groups;q++)
         if(gRoot[q]==root)
         {
            gi=q;
            break;
         }

      if(gi<0)
      {
         gi=groups;
         gRoot[gi]=root;
         gProfit[gi]=0.0;
         gClose[gi]=0;
         gOpen[gi]=false;
         groups++;
      }

      gProfit[gi]+=g_RG_PyrProfits[r];

      if(g_RG_PyrCloses[r]>gClose[gi])
         gClose[gi]=g_RG_PyrCloses[r];
   }

   // A position that is still open (partially closed) is not a closed trade.
   for(int o=OrdersTotal()-1;o>=0;o--)
   {
      if(!OrderSelect(o,SELECT_BY_POS,MODE_TRADES))
         continue;

      int ot=OrderType();

      if(ot!=OP_BUY && ot!=OP_SELL)
         continue;

      if(OrderMagicNumber()!=RG_RuntimeMagicNumber())
         continue;

      int oroot=RG_PyrRootOf(OrderTicket(),RG_PyrParent(OrderComment()));

      for(int p=0;p<groups;p++)
         if(gRoot[p]==oroot)
            gOpen[p]=true;
   }

   // The N most recently closed positions.
   double net=0.0;
   int taken=0;

   bool used_[RG_PYR_MAX_ROWS];

   for(int u=0;u<groups;u++)
      used_[u]=false;

   while(taken<count)
   {
      int best=-1;

      for(int b=0;b<groups;b++)
      {
         if(used_[b] || gOpen[b])
            continue;

         if(best<0 || gClose[b]>gClose[best])
            best=b;
      }

      if(best<0)
         break;

      used_[best]=true;
      net+=gProfit[best];
      taken++;
   }

   used=taken;

   g_RG_PyrCacheNet=net;
   g_RG_PyrCacheUsed=taken;
   g_RG_PyrCacheN=count;
   g_RG_PyrCacheTick=GetTickCount();

   if(g_RG_PyrCacheTick==0)
      g_RG_PyrCacheTick=1;

   return(net);
}

#endif
