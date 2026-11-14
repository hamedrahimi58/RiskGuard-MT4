#ifndef __RG_TPCARD_MQH__
#define __RG_TPCARD_MQH__

#include <RG_Settings.mqh>
#include <RG_Runtime.mqh>
#include <Trade/RG_MultiTP.mqh>
#include <GUI/RG_TradeVisualization.mqh>

//====================================================
// RiskGuard MT4
// TP PLAN CARD (panel, TRADE tab)
//
// MT4 draws only ONE take profit per order, so after SET the chart shows
// Entry / SL / final TP with the native MT4 lines. The complete TP1-TP3 plan
// is edited here:
//
//   Preview active      -> the card edits the Preview (before SET)
//   otherwise           -> the card edits the selected open position /
//                          pending order (default: the newest one; the
//                          < > buttons cycle through the others)
//
// Per level: price, close % of the INITIAL volume, delete (x).
// Typing a price in an empty row adds that level.
// The last TP always closes whatever volume is still open; a volume that
// cannot be split goes to the farthest TP (see RG_MultiTP.mqh).
//====================================================

int    g_RG_TPC_Focus=0;
string g_RG_TPC_Sig="";
string g_RG_TPC_Message="";

int    g_RG_TPC_List[32];
int    g_RG_TPC_ListCount=0;

string RG_TPC_N(string part)
{
   string n="TPC_"+part;

   return(RG_PREFIX+n);
}

string RG_TPC_TakeMessage()
{
   string m=g_RG_TPC_Message;
   g_RG_TPC_Message="";
   return(m);
}

//====================================================
// Positions that can be shown
//====================================================

void RG_TPC_BuildList()
{
   g_RG_TPC_ListCount=0;

   for(int i=0;i<OrdersTotal() && g_RG_TPC_ListCount<32;i++)
   {
      if(!OrderSelect(i,SELECT_BY_POS,MODE_TRADES))
         continue;

      if(OrderSymbol()!=Symbol())
         continue;

      if(OrderMagicNumber()!=RG_RuntimeMagicNumber())
         continue;

      int t=OrderType();

      if(t<OP_BUY || t>OP_SELLSTOP)
         continue;

      g_RG_TPC_List[g_RG_TPC_ListCount]=OrderTicket();
      g_RG_TPC_ListCount++;
   }

   // ascending ticket order
   for(int a=1;a<g_RG_TPC_ListCount;a++)
   {
      int v=g_RG_TPC_List[a];
      int b=a-1;

      while(b>=0 && g_RG_TPC_List[b]>v)
      {
         g_RG_TPC_List[b+1]=g_RG_TPC_List[b];
         b--;
      }

      g_RG_TPC_List[b+1]=v;
   }
}

// Ticket shown by the card (0 = none).
int RG_TPC_Ticket()
{
   RG_TPC_BuildList();

   if(g_RG_TPC_ListCount<=0)
      return(0);

   if(g_RG_TPC_Focus>0)
   {
      for(int i=0;i<g_RG_TPC_ListCount;i++)
         if(g_RG_TPC_List[i]==g_RG_TPC_Focus)
            return(g_RG_TPC_Focus);

      // The shown position was partially closed: follow its continuation.
      for(int j=0;j<g_RG_TPC_ListCount;j++)
      {
         if(!OrderSelect(g_RG_TPC_List[j],SELECT_BY_TICKET))
            continue;

         if(RG_MTP_ParentTicket(OrderComment())==g_RG_TPC_Focus)
         {
            g_RG_TPC_Focus=g_RG_TPC_List[j];
            return(g_RG_TPC_Focus);
         }
      }
   }

   // default: newest
   return(g_RG_TPC_List[g_RG_TPC_ListCount-1]);
}

//====================================================
// Creation (called by RG_CreatePanel, Trade tab)
//====================================================

bool RG_TPC_Edit(string name,int x,int y,int w,int h,string text)
{
   if(ObjectFind(0,name)<0)
      if(!ObjectCreate(0,name,OBJ_EDIT,0,0,0))
         return(false);

   ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,name,OBJPROP_XSIZE,w);
   ObjectSetInteger(0,name,OBJPROP_YSIZE,h);
   ObjectSetInteger(0,name,OBJPROP_BGCOLOR,clrBlack);
   ObjectSetInteger(0,name,OBJPROP_COLOR,clrWhite);
   ObjectSetInteger(0,name,OBJPROP_BORDER_COLOR,clrDimGray);
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,RG_GUI_FS(9));
   ObjectSetString(0,name,OBJPROP_FONT,RG_GUI_FONT);
   ObjectSetInteger(0,name,OBJPROP_ALIGN,ALIGN_CENTER);
   ObjectSetInteger(0,name,OBJPROP_READONLY,true);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_SELECTED,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,name,OBJPROP_BACK,false);
   ObjectSetInteger(0,name,OBJPROP_ZORDER,RG_GUI_Z_BUTTON);
   ObjectSetString(0,name,OBJPROP_TEXT,text);

   return(true);
}

void RG_GUI_CreateTPCard(int x,int y,int w,int h)
{
   int pad=RG_GUI_PAD;
   int cx=x+pad;
   int cw=w-(2*pad);
   int rowH=RG_GUI_S(22);

   RG_GUI_CreateRect(RG_TPC_N("BG"),cx,y,cw,h,RG_GUI_HEADER_BG,RG_GUI_BORDER,RG_GUI_Z_PANEL+1);

   RG_GUI_CreateText(RG_TPC_N("HEAD"),"TP PLAN",cx+RG_GUI_S(8),y+RG_GUI_S(6),RG_GUI_YELLOW,RG_GUI_FS(9),RG_GUI_Z_TEXT);

   int navW=RG_GUI_S(28);

   RG_GUI_CreateButton(RG_TPC_N("NEXT"),">",cx+cw-navW-RG_GUI_S(6),y+RG_GUI_S(4),navW,RG_GUI_S(20),RG_GUI_HEADER_BG,RG_GUI_TEXT,RG_GUI_Z_BUTTON);
   RG_GUI_CreateButton(RG_TPC_N("PREV"),"<",cx+cw-(2*navW)-RG_GUI_S(10),y+RG_GUI_S(4),navW,RG_GUI_S(20),RG_GUI_HEADER_BG,RG_GUI_TEXT,RG_GUI_Z_BUTTON);

   int labelX=cx+RG_GUI_S(8);
   int priceX=cx+RG_GUI_S(48);
   int priceW=RG_GUI_S(118);
   int pctX=priceX+priceW+RG_GUI_S(6);
   int pctW=RG_GUI_S(54);
   int delX=pctX+pctW+RG_GUI_S(6);
   int delW=RG_GUI_S(28);
   int infoX=delX+delW+RG_GUI_S(10);

   for(int i=0;i<3;i++)
   {
      string k=IntegerToString(i+1);
      int ry=y+RG_GUI_S(32)+i*(rowH+RG_GUI_S(6));

      RG_GUI_CreateText(RG_TPC_N("L"+k),"TP"+k,labelX,ry+RG_GUI_S(3),RG_GUI_TEXT,RG_GUI_FS(9),RG_GUI_Z_TEXT);
      RG_TPC_Edit(RG_TPC_N("P"+k),priceX,ry,priceW,rowH,"--");
      RG_TPC_Edit(RG_TPC_N("C"+k),pctX,ry,pctW,rowH,"--");
      RG_GUI_CreateButton(RG_TPC_N("X"+k),"x",delX,ry,delW,rowH,RG_GUI_HEADER_BG,RG_GUI_TEXT,RG_GUI_Z_BUTTON);
      RG_GUI_CreateText(RG_TPC_N("I"+k),"",infoX,ry+RG_GUI_S(3),RG_GUI_MUTED,RG_GUI_FS(8),RG_GUI_Z_TEXT);
   }

   g_RG_TPC_Sig="";
   RG_GUI_UpdateTPCard();
}

//====================================================
// Content
//====================================================

void RG_TPC_SetEdit(string name,string text,bool editable)
{
   if(ObjectFind(0,name)<0)
      return;

   if(ObjectGetString(0,name,OBJPROP_TEXT)!=text)
      ObjectSetString(0,name,OBJPROP_TEXT,text);

   ObjectSetInteger(0,name,OBJPROP_READONLY,!editable);
   ObjectSetInteger(0,name,OBJPROP_BGCOLOR,(editable ? clrBlack : C'28,28,28'));
}

void RG_GUI_UpdateTPCard()
{
   if(ObjectFind(0,RG_TPC_N("BG"))<0)
      return;

   int digits=(int)MarketInfo(Symbol(),MODE_DIGITS);
   bool preview=RG_RuntimePreviewActive();
   int ticket=0;

   if(!preview)
      ticket=RG_TPC_Ticket();

   RGTPPlan plan;
   RG_MTP_Reset(plan);

   string head="TP PLAN  -  no Preview / position";
   double entry=0.0;
   double sl=0.0;
   double lots=0.0;
   double lots0=0.0;
   bool active=false;

   if(preview)
   {
      active=true;
      entry=RG_RuntimePreviewEntry();
      sl=RG_RuntimePreviewSL();

      for(int i=0;i<3;i++)
      {
         plan.price[i]=(RG_RuntimeUseTakeProfit() ? RG_RuntimePreviewTPn(i+1) : 0.0);
         plan.closePct[i]=RG_RuntimePreviewTPClose(i+1);
         plan.action[i]=RG_RuntimePreviewTPAction(i+1);
         plan.trail[i]=RG_RuntimePreviewTPTrail(i+1);
      }

      if(sl>0.0)
         lots=RG_GUI_CalculateRiskLot(RG_RuntimePreviewDirection(),entry,sl);

      lots0=lots;

      string pvSide=(RG_RuntimePreviewDirection()==OP_BUY ? "BUY" : "SELL");

      head="TP PLAN  -  PREVIEW "+pvSide;
   }
   else if(ticket>0 && RG_MTP_EnsurePlan(ticket) && RG_MTP_Load(ticket,plan) && OrderSelect(ticket,SELECT_BY_TICKET))
   {
      active=true;
      entry=OrderOpenPrice();
      sl=OrderStopLoss();
      lots=OrderLots();
      lots0=(plan.lots0>0.0 ? plan.lots0 : lots);

      string side="BUY";

      if(OrderType()==OP_SELL || OrderType()==OP_SELLLIMIT || OrderType()==OP_SELLSTOP)
         side="SELL";

      head="TP PLAN  -  #"+IntegerToString(ticket)+" "+side+" "+DoubleToString(lots,2);
   }

   if(active)
      RG_MTP_ComputeEffective(plan,lots0,lots,Symbol());

   double rr=0.0;

   if(active)
   {
      if(preview)
         rr=RG_MTP_RiskReward(entry,sl,plan.price[0]);
      else
         rr=(plan.rr0>0.0 ? plan.rr0 : RG_MTP_RiskReward(entry,sl,plan.price[0]));

      if(rr>0.0)
         head+="   |   R:R 1:"+DoubleToString(rr,2);
   }

   string sig=head+"|"+IntegerToString(preview?1:0)+"|"+IntegerToString(ticket)+"|"+IntegerToString(g_RG_TPC_ListCount);

   for(int s=0;s<3;s++)
      sig+="|"+DoubleToString(plan.price[s],8)+","+IntegerToString(plan.closePct[s])+","+(plan.hit[s]?"1":"0")+","+DoubleToString(plan.eff[s],1);

   if(sig==g_RG_TPC_Sig)
      return;

   g_RG_TPC_Sig=sig;

   ObjectSetString(0,RG_TPC_N("HEAD"),OBJPROP_TEXT,head);

   bool multi=(!preview && g_RG_TPC_ListCount>1);

   ObjectSetInteger(0,RG_TPC_N("PREV"),OBJPROP_COLOR,(multi ? RG_GUI_TEXT : clrDimGray));
   ObjectSetInteger(0,RG_TPC_N("NEXT"),OBJPROP_COLOR,(multi ? RG_GUI_TEXT : clrDimGray));

   for(int n=0;n<3;n++)
   {
      string k=IntegerToString(n+1);
      bool has=(active && plan.price[n]>0.0);
      bool locked=(has && plan.hit[n]);

      RG_TPC_SetEdit(RG_TPC_N("P"+k),(has ? DoubleToString(plan.price[n],digits) : (active ? "add price" : "--")),(active && !locked));
      RG_TPC_SetEdit(RG_TPC_N("C"+k),(has ? IntegerToString(plan.closePct[n])+"%" : "--"),(has && !locked));

      string info="";

      if(locked)
         info="HIT";
      else if(has)
         info="closes "+IntegerToString((int)MathRound(plan.eff[n]))+"%";

      ObjectSetString(0,RG_TPC_N("I"+k),OBJPROP_TEXT,info);
      ObjectSetInteger(0,RG_TPC_N("X"+k),OBJPROP_COLOR,((has && !locked) ? RG_GUI_TEXT : clrDimGray));
   }
}

//====================================================
// Editing
//====================================================

void RG_TPC_Refresh()
{
   g_RG_TPC_Sig="";
   RG_GUI_UpdateTPCard();
   RG_TV_RedrawPreview();

   if(RG_RuntimePreviewActive())
      RG_GUI_UpdateRiskInfo();
}

// slot n = 1..3. value is a price (kind 'P') or a percentage (kind 'C').
void RG_TPC_SetPrice(int n,double value)
{
   if(RG_RuntimePreviewActive())
   {
      int dir=RG_RuntimePreviewDirection();
      double entry=RG_RuntimePreviewEntry();
      double old=RG_RuntimePreviewTPn(n);

      RG_RuntimeSetPreviewTPn(n,NormalizeDouble(value,Digits));

      if(!RG_RuntimePreviewTPsValid(dir,entry))
      {
         RG_RuntimeSetPreviewTPn(n,old);
         g_RG_TPC_Message=(dir==OP_BUY ? "TP order must be Entry < TP1 < TP2 < TP3" : "TP order must be Entry > TP1 > TP2 > TP3");
         return;
      }

      RG_RuntimePreviewCompactTPs();
      RG_RuntimeSetPreviewPrices(entry,RG_RuntimePreviewSL(),RG_RuntimePreviewTPn(1));
      g_RG_TPC_Message="TP"+IntegerToString(n)+" set";
      return;
   }

   int ticket=RG_TPC_Ticket();
   RGTPPlan plan;

   if(ticket<=0 || !RG_MTP_EnsurePlan(ticket) || !RG_MTP_Load(ticket,plan) || !OrderSelect(ticket,SELECT_BY_TICKET))
      return;

   if(plan.hit[n-1])
   {
      g_RG_TPC_Message="TP"+IntegerToString(n)+" was already reached";
      return;
   }

   int type=OrderType();
   double entry=OrderOpenPrice();

   // A level behind the market would be executed immediately.
   if(type==OP_BUY && value<=MarketInfo(Symbol(),MODE_BID))
   {
      g_RG_TPC_Message="TP"+IntegerToString(n)+" is already behind the market price";
      return;
   }

   if(type==OP_SELL && value>=MarketInfo(Symbol(),MODE_ASK))
   {
      g_RG_TPC_Message="TP"+IntegerToString(n)+" is already behind the market price";
      return;
   }

   double old=plan.price[n-1];

   plan.price[n-1]=NormalizeDouble(value,Digits);

   if(!RG_MTP_PlanValid(type,entry,plan))
   {
      plan.price[n-1]=old;
      g_RG_TPC_Message="TP levels must be ordered from the entry: TP1 nearest, TP3 farthest";
      return;
   }

   // A new level gets the default settings of its slot.
   RG_MTP_Compact(plan);
   plan.rr0=RG_MTP_RiskReward(plan.entry0,plan.sl0,plan.price[0]);

   RG_MTP_Save(ticket,plan);
   RG_MTP_SyncBrokerTP(ticket);

   g_RG_TPC_Message="TP"+IntegerToString(n)+" set";
}

void RG_TPC_SetPercent(int n,int pct)
{
   if(pct<0) pct=0;
   if(pct>100) pct=100;

   if(RG_RuntimePreviewActive())
   {
      RG_RuntimeSetPreviewTPClose(n,pct);
      return;
   }

   int ticket=RG_TPC_Ticket();
   RGTPPlan plan;

   if(ticket<=0 || !RG_MTP_Load(ticket,plan))
      return;

   if(plan.hit[n-1] || plan.price[n-1]<=0.0)
      return;

   plan.closePct[n-1]=pct;
   RG_MTP_Save(ticket,plan);
}

void RG_TPC_Delete(int n)
{
   if(RG_RuntimePreviewActive())
   {
      RG_RuntimeSetPreviewTPn(n,0.0);
      RG_RuntimePreviewCompactTPs();

      RG_RuntimeSetPreviewPrices(
         RG_RuntimePreviewEntry(),
         RG_RuntimePreviewSL(),
         RG_RuntimePreviewTPn(1)
      );

      g_RG_TPC_Message="TP"+IntegerToString(n)+" removed";
      return;
   }

   int ticket=RG_TPC_Ticket();
   RGTPPlan plan;

   if(ticket<=0 || !RG_MTP_Load(ticket,plan))
      return;

   if(plan.hit[n-1] || plan.price[n-1]<=0.0)
      return;

   plan.price[n-1]=0.0;
   RG_MTP_Compact(plan);
   plan.rr0=RG_MTP_RiskReward(plan.entry0,plan.sl0,plan.price[0]);
   RG_MTP_Save(ticket,plan);
   RG_MTP_SyncBrokerTP(ticket);

   g_RG_TPC_Message="TP"+IntegerToString(n)+" removed";
}

//====================================================
// Events
//====================================================

// Edit boxes: price (P1..P3) and close % (C1..C3).
bool RG_TPC_HandleEndEdit(string name)
{
   for(int n=1;n<=3;n++)
   {
      string k=IntegerToString(n);

      if(name==RG_TPC_N("P"+k))
      {
         string t=ObjectGetString(0,name,OBJPROP_TEXT);
         StringReplace(t,",",".");

         double v=StringToDouble(t);

         if(v>0.0)
            RG_TPC_SetPrice(n,v);

         RG_TPC_Refresh();
         return(true);
      }

      if(name==RG_TPC_N("C"+k))
      {
         string t2=ObjectGetString(0,name,OBJPROP_TEXT);
         StringReplace(t2,"%","");

         RG_TPC_SetPercent(n,(int)MathRound(StringToDouble(t2)));
         RG_TPC_Refresh();
         return(true);
      }
   }

   return(false);
}

// Buttons: x1..x3 delete a level, < > choose the position.
bool RG_TPC_HandleClick(string name)
{
   for(int n=1;n<=3;n++)
   {
      if(name==RG_TPC_N("X"+IntegerToString(n)))
      {
         ObjectSetInteger(0,name,OBJPROP_STATE,false);
         RG_TPC_Delete(n);
         RG_TPC_Refresh();
         return(true);
      }
   }

   bool next=(name==RG_TPC_N("NEXT"));
   bool prev=(name==RG_TPC_N("PREV"));

   if(next || prev)
   {
      ObjectSetInteger(0,name,OBJPROP_STATE,false);

      if(RG_RuntimePreviewActive())
         return(true);

      int cur=RG_TPC_Ticket();

      if(g_RG_TPC_ListCount>1)
      {
         int idx=0;

         for(int i=0;i<g_RG_TPC_ListCount;i++)
            if(g_RG_TPC_List[i]==cur)
               idx=i;

         idx+=(next ? 1 : -1);

         if(idx<0) idx=g_RG_TPC_ListCount-1;
         if(idx>=g_RG_TPC_ListCount) idx=0;

         g_RG_TPC_Focus=g_RG_TPC_List[idx];
         g_RG_TPC_Message="Showing #"+IntegerToString(g_RG_TPC_Focus);
      }

      g_RG_TPC_Sig="";
      RG_GUI_UpdateTPCard();
      return(true);
   }

   return(false);
}

#endif
