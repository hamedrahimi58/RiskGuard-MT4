#ifndef __RG_POS_OVERLAY_MQH__
#define __RG_POS_OVERLAY_MQH__

#include <RG_Settings.mqh>
#include <RG_Runtime.mqh>
#include <Trade/RG_MultiTP.mqh>
#include <GUI/RG_TradeVisualization.mqh>

//====================================================
// RiskGuard MT4
// LIVE POSITION OVERLAY
//
// After SET the Preview does not disappear. The same TradingView-style
// drawing stays on the chart for every RiskGuard position / pending order
// of this symbol until it is closed, and it is the control surface:
//
//   * drag the SL edge        -> modifies the broker Stop Loss
//   * drag a TP edge          -> edits the TP plan (broker TP follows TP3)
//   * type in a price box     -> same, with exact prices (Enter)
//   * close % / SL action / TR / x buttons next to every TP
//   * pending order           -> Entry can be dragged / typed as well
//
// ONE TRADE AT A TIME IS EDITED
// Several overlays on top of each other would overlap and steal each
// other's mouse events (typically the Preview of a new trade drawn over
// an open position). Therefore only one group is drawn in full:
//   - while a Preview exists  -> the Preview
//   - otherwise               -> the focused position (default: newest)
// Every other position collapses into a small button (compact mode). A
// click on that button moves the focus to that position.
//
// Objects are named "RGPO_<ticket>_<kind>".  They are rebuilt from the
// live orders + TP plan, so they survive timeframe changes and restarts.
//====================================================

#define RG_PO_PREFIX "RGPO_"

int    g_RG_PO_Now[64];          // tickets found by the last RG_PO_Update()
int    g_RG_PO_Known[64];
int    g_RG_PO_KnownCount=0;
int    g_RG_PO_Focus=0;          // 0 = newest position
string g_RG_PO_Message="";

string RG_PO_NS(int ticket)
{
   return(RG_PO_PREFIX+IntegerToString(ticket)+"_");
}

bool RG_PO_ParseName(string name,int &ticket,string &kind)
{
   ticket=0;
   kind="";

   if(StringFind(name,RG_PO_PREFIX,0)!=0)
      return(false);

   string rest=StringSubstr(name,StringLen(RG_PO_PREFIX));
   int us=StringFind(rest,"_",0);

   if(us<=0)
      return(false);

   ticket=(int)StringToInteger(StringSubstr(rest,0,us));
   kind=StringSubstr(rest,us+1);

   return(ticket>0 && kind!="");
}

string RG_PO_TakeMessage()
{
   string m=g_RG_PO_Message;
   g_RG_PO_Message="";
   return(m);
}

int RG_PO_SideOf(int type)
{
   if(type==OP_BUY || type==OP_BUYLIMIT || type==OP_BUYSTOP)
      return(OP_BUY);

   return(OP_SELL);
}

string RG_PO_TypeText(int type)
{
   if(type==OP_BUY) return("BUY");
   if(type==OP_SELL) return("SELL");
   if(type==OP_BUYLIMIT) return("BUY LIMIT");
   if(type==OP_BUYSTOP) return("BUY STOP");
   if(type==OP_SELLLIMIT) return("SELL LIMIT");
   if(type==OP_SELLSTOP) return("SELL STOP");
   return("");
}

bool RG_PO_IsManagedSelected()
{
   if(OrderSymbol()!=Symbol())
      return(false);

   if(OrderMagicNumber()!=RG_RuntimeMagicNumber())
      return(false);

   int t=OrderType();

   return(t>=OP_BUY && t<=OP_SELLSTOP);
}

// Build the drawing model of one live order. Order must exist.
bool RG_PO_BuildModel(int ticket,RGTVModel &m)
{
   if(!OrderSelect(ticket,SELECT_BY_TICKET))
      return(false);

   if(OrderCloseTime()!=0 || !RG_PO_IsManagedSelected())
      return(false);

   int type=OrderType();
   string sym=OrderSymbol();
   double lots=OrderLots();
   double entry=OrderOpenPrice();
   double sl=OrderStopLoss();
   datetime openTime=OrderOpenTime();
   double pnl=OrderProfit()+OrderSwap()+OrderCommission();

   RG_TV_ModelReset(m);

   m.side=RG_PO_SideOf(type);
   m.entry=entry;
   m.sl=sl;
   m.tpSystem=RG_RuntimeUseTakeProfit();

   RGTPPlan plan;
   RG_MTP_Reset(plan);

   if(RG_MTP_Load(ticket,plan) && m.tpSystem)
   {
      double lots0=plan.lots0;

      if(lots0<=0.0)
         lots0=lots;

      // Real split of what is still open (lot step / minimum lot aware).
      RG_MTP_ComputeEffective(plan,lots0,lots,sym);

      for(int i=0;i<3;i++)
      {
         m.tp[i]=plan.price[i];
         m.tpHit[i]=plan.hit[i];
         m.tpPct[i]=plan.closePct[i];
         m.tpAct[i]=plan.action[i];
         m.tpTrail[i]=plan.trail[i];
         m.tpEff[i]=plan.eff[i];
      }

      m.lots0=lots0;

      // Initial R:R: Stop Loss and TP1 as they were at entry.
      m.rr=plan.rr0;

      if(m.rr<=0.0)
         m.rr=RG_MTP_RiskReward(entry,sl,m.tp[0]);
   }
   else
   {
      m.lots0=lots;
   }

   m.lots=lots;
   m.title=RG_PO_TypeText(type)+"  #"+IntegerToString(ticket);

   bool pending=(type>OP_SELL);

   m.movableEntry=pending;
   m.movableSL=true;

   if(!pending)
   {
      m.hasPnl=true;
      m.pnl=pnl;
   }

   m.t1=openTime;
   m.calm=true;

   // Text of the compact button
   string cb="#"+IntegerToString(ticket)+" "+RG_PO_TypeText(type)+" "+DoubleToString(lots,2);

   if(!pending)
      cb+="  "+RG_TV_Signed(pnl,2,"$");

   m.cbText=cb;

   return(true);
}

//====================================================
// Cleanup
//====================================================

void RG_PO_DeleteAll()
{
   for(int i=ObjectsTotal()-1;i>=0;i--)
   {
      string name=ObjectName(i);

      if(StringFind(name,RG_PO_PREFIX,0)==0)
         ObjectDelete(0,name);
   }

   for(int k=0;k<g_RG_PO_KnownCount;k++)
      RG_TV_SigClear(RG_PO_NS(g_RG_PO_Known[k]));

   g_RG_PO_KnownCount=0;

   RG_TV_DeleteToggle();
}

// Forget the plan of a ticket that was closed for good.
void RG_PO_ForgetClosed(int ticket)
{
   if(RG_MTP_IsOpenTicket(ticket))
      return;

   if(!OrderSelect(ticket,SELECT_BY_TICKET,MODE_HISTORY))
      return;

   if(OrderCloseTime()<=0)
      return;

   // A partially closed original keeps its plan until the continuation
   // ticket has migrated it.
   if(StringFind(OrderComment(),"to #",0)>=0)
      return;

   RG_MTP_Delete(ticket);
   RG_TrailingDeleteConfig(ticket);
}

//====================================================
// Focus
//====================================================

// Ticket that is drawn in full (editable). 0 when none / Preview active.
int RG_PO_ResolveFocus(int count)
{
   if(count<=0)
      return(0);

   if(g_RG_PO_Focus>0)
   {
      for(int i=0;i<count;i++)
         if(g_RG_PO_Now[i]==g_RG_PO_Focus)
            return(g_RG_PO_Focus);

      // The focused position was partially closed: follow its continuation.
      for(int j=0;j<count;j++)
      {
         if(!OrderSelect(g_RG_PO_Now[j],SELECT_BY_TICKET))
            continue;

         if(RG_MTP_ParentTicket(OrderComment())==g_RG_PO_Focus)
         {
            g_RG_PO_Focus=g_RG_PO_Now[j];
            return(g_RG_PO_Focus);
         }
      }
   }

   // Default: the newest ticket.
   int newest=g_RG_PO_Now[0];

   for(int k=1;k<count;k++)
      if(g_RG_PO_Now[k]>newest)
         newest=g_RG_PO_Now[k];

   return(newest);
}

void RG_PO_SetFocus(int ticket)
{
   g_RG_PO_Focus=ticket;
}

//====================================================
// Update
//====================================================

void RG_PO_Update()
{
   int count=0;
   bool changed=false;

   for(int i=OrdersTotal()-1;i>=0 && count<64;i--)
   {
      if(!OrderSelect(i,SELECT_BY_POS,MODE_TRADES))
         continue;

      if(!RG_PO_IsManagedSelected())
         continue;

      g_RG_PO_Now[count]=OrderTicket();
      count++;
   }

   for(int e=0;e<count;e++)
      RG_MTP_EnsurePlan(g_RG_PO_Now[e]);

   bool previewActive=RG_RuntimePreviewActive();
   int focus=0;

   if(!previewActive)
      focus=RG_PO_ResolveFocus(count);

   // Compact buttons are stacked so that they never overlap each other.
   int cTicket[64];
   int cY[64];
   int cCount=0;
   int chartH=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,0);

   for(int c=0;c<count;c++)
   {
      if(g_RG_PO_Now[c]==focus)
         continue;

      if(!OrderSelect(g_RG_PO_Now[c],SELECT_BY_TICKET))
         continue;

      int y=RG_TV_PriceToY(OrderOpenPrice())-RG_TV_TAG_EDIT_H/2;

      if(y<0)
         y=0;

      if(y>chartH-RG_TV_TAG_EDIT_H)
         y=chartH-RG_TV_TAG_EDIT_H;

      cTicket[cCount]=g_RG_PO_Now[c];
      cY[cCount]=y;
      cCount++;
   }

   for(int a1=1;a1<cCount;a1++)
   {
      int tt=cTicket[a1];
      int yy=cY[a1];
      int b1=a1-1;

      while(b1>=0 && cY[b1]>yy)
      {
         cTicket[b1+1]=cTicket[b1];
         cY[b1+1]=cY[b1];
         b1--;
      }

      cTicket[b1+1]=tt;
      cY[b1+1]=yy;
   }

   for(int s1=1;s1<cCount;s1++)
      if(cY[s1]<cY[s1-1]+RG_TV_TAG_ROW_H)
         cY[s1]=cY[s1-1]+RG_TV_TAG_ROW_H;

   for(int k=0;k<count;k++)
   {
      int ticket=g_RG_PO_Now[k];

      RGTVModel m;

      if(!RG_PO_BuildModel(ticket,m))
         continue;

      m.compact=(ticket!=focus);

      if(m.compact)
      {
         for(int q=0;q<cCount;q++)
            if(cTicket[q]==ticket)
               m.compactY=cY[q];
      }

      string ns=RG_PO_NS(ticket);
      string before=RG_TV_SigGet(ns);

      RG_TV_DrawModel(ns,m);

      if(RG_TV_SigGet(ns)!=before)
         changed=true;
   }

   // Tickets that disappeared since the last update.
   for(int j=0;j<g_RG_PO_KnownCount;j++)
   {
      int old=g_RG_PO_Known[j];
      bool still=false;

      for(int p=0;p<count;p++)
         if(g_RG_PO_Now[p]==old)
            still=true;

      if(still)
         continue;

      RG_TV_DeleteNamespace(RG_PO_NS(old));
      RG_TV_ZoneClear(RG_PO_NS(old));
      RG_PO_ForgetClosed(old);
      changed=true;
   }

   g_RG_PO_KnownCount=count;

   for(int n=0;n<count;n++)
      g_RG_PO_Known[n]=g_RG_PO_Now[n];

   // LEVELS: HIDE / SHOW button while there is something to hide.
   RG_TV_UpdateToggle(previewActive || count>0);

   if(changed)
      ChartRedraw();
}

void RG_PO_Redraw(int ticket)
{
   RG_TV_SigClear(RG_PO_NS(ticket));
   RG_PO_Update();
}

void RG_PO_Init()
{
   RG_PO_DeleteAll();
   RG_TV_SigClearAll();
   RG_PO_Update();
}

//====================================================
// Editing the plan / broker levels
//====================================================

void RG_PO_DeleteLevel(int ticket,int n)
{
   if(n<1 || n>3)
      return;

   RGTPPlan plan;

   if(!RG_MTP_EnsurePlan(ticket) || !RG_MTP_Load(ticket,plan))
      return;

   if(plan.price[n-1]<=0.0 || plan.hit[n-1])
      return;

   plan.price[n-1]=0.0;
   RG_MTP_Compact(plan);
   plan.rr0=RG_MTP_RiskReward(plan.entry0,plan.sl0,plan.price[0]);
   RG_MTP_Save(ticket,plan);
   RG_MTP_SyncBrokerTP(ticket);

   g_RG_PO_Message="TP"+IntegerToString(n)+" removed";

   RG_PO_Redraw(ticket);
}

// Move one TP of the plan (drag or typed price).
bool RG_PO_SetTP(int ticket,int n,double price)
{
   if(n<1 || n>3)
      return(false);

   RGTPPlan plan;

   if(!RG_MTP_EnsurePlan(ticket) || !RG_MTP_Load(ticket,plan))
      return(false);

   if(!OrderSelect(ticket,SELECT_BY_TICKET))
      return(false);

   if(plan.hit[n-1] || plan.price[n-1]<=0.0)
      return(false);

   int type=OrderType();
   int side=RG_PO_SideOf(type);

   // A level behind the market would be executed immediately.
   if(type==OP_BUY && price<=MarketInfo(Symbol(),MODE_BID))
   {
      g_RG_PO_Message="TP"+IntegerToString(n)+" is already behind the market price";
      return(false);
   }

   if(type==OP_SELL && price>=MarketInfo(Symbol(),MODE_ASK))
   {
      g_RG_PO_Message="TP"+IntegerToString(n)+" is already behind the market price";
      return(false);
   }

   price=RG_TV_ClampLevel(
      side,
      OrderOpenPrice(),
      plan.price[0],
      plan.price[1],
      plan.price[2],
      n,
      price
   );

   plan.price[n-1]=price;

   if(n==1)
      plan.rr0=RG_MTP_RiskReward(plan.entry0,plan.sl0,plan.price[0]);

   RG_MTP_Save(ticket,plan);
   RG_MTP_SyncBrokerTP(ticket);

   g_RG_PO_Message="TP"+IntegerToString(n)+" set to "+DoubleToString(price,Digits);

   return(true);
}

// Apply a new SL (drag or typed). Clamped to what the broker accepts.
bool RG_PO_ApplySL(int ticket,double price)
{
   if(!OrderSelect(ticket,SELECT_BY_TICKET))
      return(false);

   int type=OrderType();
   int side=RG_PO_SideOf(type);
   string sym=OrderSymbol();
   int digits=(int)MarketInfo(sym,MODE_DIGITS);
   double point=MarketInfo(sym,MODE_POINT);
   double minDist=RG_MTP_MinStopDistance(sym);
   double bid=MarketInfo(sym,MODE_BID);
   double ask=MarketInfo(sym,MODE_ASK);
   double gap=point*RG_TV_MIN_GAP_POINTS;

   price=NormalizeDouble(price,digits);

   if(type==OP_BUY)
   {
      if(price>bid-minDist-gap)
         price=bid-minDist-gap;
   }
   else if(type==OP_SELL)
   {
      if(price<ask+minDist+gap)
         price=ask+minDist+gap;
   }
   else
   {
      price=RG_TV_ClampSL(side,OrderOpenPrice(),price);
   }

   price=NormalizeDouble(price,digits);

   if(price<=0.0)
      return(false);

   if(MathAbs(price-OrderStopLoss())<point/2.0)
      return(true);

   ResetLastError();

   if(!OrderModify(ticket,OrderOpenPrice(),price,OrderTakeProfit(),OrderExpiration(),clrNONE))
   {
      g_RG_PO_Message="SL move rejected by broker. Error "+IntegerToString(GetLastError());
      return(false);
   }

   // A pending order has not started yet: its initial SL follows.
   if(type>OP_SELL && RG_MTP_Exists(ticket))
   {
      RGTPPlan plan;

      if(RG_MTP_Load(ticket,plan))
      {
         plan.sl0=price;
         plan.rr0=RG_MTP_RiskReward(plan.entry0,plan.sl0,plan.price[0]);
         RG_MTP_Save(ticket,plan);
      }
   }

   g_RG_PO_Message="SL moved to "+DoubleToString(price,digits);

   return(true);
}

// Apply a new entry price to a PENDING order.
bool RG_PO_ApplyEntry(int ticket,double price)
{
   if(!OrderSelect(ticket,SELECT_BY_TICKET))
      return(false);

   int type=OrderType();

   if(type<=OP_SELL)
      return(false);

   string sym=OrderSymbol();
   int digits=(int)MarketInfo(sym,MODE_DIGITS);
   double point=MarketInfo(sym,MODE_POINT);
   double minDist=RG_MTP_MinStopDistance(sym)+point*RG_TV_MIN_GAP_POINTS;
   double bid=MarketInfo(sym,MODE_BID);
   double ask=MarketInfo(sym,MODE_ASK);
   double sl=OrderStopLoss();
   double tp=OrderTakeProfit();
   int side=RG_PO_SideOf(type);
   double gap=point*RG_TV_MIN_GAP_POINTS;

   // Pending type stays the same: keep the price on the correct side.
   if(type==OP_BUYLIMIT && price>ask-minDist) price=ask-minDist;
   if(type==OP_BUYSTOP && price<ask+minDist) price=ask+minDist;
   if(type==OP_SELLLIMIT && price<bid+minDist) price=bid+minDist;
   if(type==OP_SELLSTOP && price>bid-minDist) price=bid-minDist;

   // SL / TP must stay on their side of the new entry.
   RGTPPlan plan;
   RG_MTP_Load(ticket,plan);

   double firstTP=0.0;

   for(int i=0;i<3;i++)
      if(plan.price[i]>0.0)
      {
         firstTP=plan.price[i];
         break;
      }

   if(side==OP_BUY)
   {
      if(sl>0.0 && price<sl+gap) price=sl+gap;
      if(firstTP>0.0 && price>firstTP-gap) price=firstTP-gap;
   }
   else
   {
      if(sl>0.0 && price>sl-gap) price=sl-gap;
      if(firstTP>0.0 && price<firstTP+gap) price=firstTP+gap;
   }

   price=NormalizeDouble(price,digits);

   if(MathAbs(price-OrderOpenPrice())<point/2.0)
      return(true);

   ResetLastError();

   if(!OrderModify(ticket,price,sl,tp,OrderExpiration(),clrNONE))
   {
      g_RG_PO_Message="Pending price rejected by broker. Error "+IntegerToString(GetLastError());
      return(false);
   }

   if(RG_MTP_Exists(ticket))
   {
      plan.entry0=price;
      plan.rr0=RG_MTP_RiskReward(price,plan.sl0,plan.price[0]);
      RG_MTP_Save(ticket,plan);
   }

   g_RG_PO_Message="Pending price set to "+DoubleToString(price,digits);

   return(true);
}

//====================================================
// Events
//====================================================

// Click on a compact position button: move the focus to that position.
bool RG_PO_HandleClick(string objectName)
{
   int ticket=0;
   string kind="";

   if(!RG_PO_ParseName(objectName,ticket,kind))
      return(false);

   if(kind!="CB")
      return(false);

   if(ObjectFind(0,objectName)>=0)
      ObjectSetInteger(0,objectName,OBJPROP_STATE,false);

   if(!RG_MTP_IsOpenTicket(ticket))
      return(false);

   if(RG_RuntimePreviewActive())
   {
      g_RG_PO_Message="SET or CANCEL the Preview first, then select a position";
      return(true);
   }

   g_RG_PO_Focus=ticket;
   g_RG_PO_Message="Editing #"+IntegerToString(ticket);

   for(int i=0;i<g_RG_PO_KnownCount;i++)
      RG_TV_SigClear(RG_PO_NS(g_RG_PO_Known[i]));

   RG_PO_Update();

   return(true);
}

// Drag of a zone edge of a live position, or a price typed in the MT4
// Properties dialog.
bool RG_PO_HandleDrag(string objectName)
{
   int ticket=0;
   string kind="";

   if(!RG_PO_ParseName(objectName,ticket,kind))
      return(false);

   if(!RG_MTP_IsOpenTicket(ticket))
   {
      RG_PO_Update();
      return(true);
   }

   bool isEntry=(kind=="HE");
   bool isSL=(kind=="HS");
   int lvl=RG_TV_LevelOfKind(kind,"H");

   if(!isEntry && !isSL && lvl==0)
      return(false);

   double dragged=0.0;

   if(!RG_TV_ReadDraggedPrice(objectName,dragged))
   {
      RG_PO_Redraw(ticket);
      return(true);
   }

   if(isSL)
      RG_PO_ApplySL(ticket,dragged);
   else if(isEntry)
      RG_PO_ApplyEntry(ticket,dragged);
   else
      RG_PO_SetTP(ticket,lvl,dragged);

   RG_TV_SetSelection(RG_PO_NS(ticket),RG_TV_CodeOfHandleKind(kind));
   RG_PO_Redraw(ticket);

   return(true);
}

// User pressed Delete on an overlay object.
bool RG_PO_HandleDelete(string objectName)
{
   int ticket=0;
   string kind="";

   if(!RG_PO_ParseName(objectName,ticket,kind))
      return(false);

   // Position is gone: the overlay was removed by us.
   if(!RG_MTP_IsOpenTicket(ticket))
      return(false);

   // Object exists again: our own delete + redraw.
   if(ObjectFind(0,objectName)>=0)
      return(true);

   int n=RG_TV_LevelOfKind(kind,"H");

   if(n>0)
   {
      RGTPPlan plan;

      if(RG_MTP_Load(ticket,plan) && plan.price[n-1]>0.0 && !plan.hit[n-1])
      {
         RG_PO_DeleteLevel(ticket,n);
         return(true);
      }
   }

   // Entry / SL / anything else: put it back.
   RG_PO_Redraw(ticket);

   return(true);
}

#endif
