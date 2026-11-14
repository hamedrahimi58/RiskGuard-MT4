#ifndef __RG_TP_PLAN_WINDOW_MQH__
#define __RG_TP_PLAN_WINDOW_MQH__

#include <RG_Settings.mqh>
#include <RG_Runtime.mqh>
#include <Trade/RG_MultiTP.mqh>
#include <GUI/RG_TradeVisualization.mqh>
#include <GUI/RG_PosOverlay.mqh>

//====================================================
// RiskGuard MT4
// TAKE PROFIT PLAN WINDOW
//
// Opened from the [ TP PLAN ] chip of the Preview or of a live position.
// Per level (TP1 nearest ... TP3 farthest):
//   ON/OFF      add / remove the level
//   PRICE       type an exact price (the chart line can also be dragged)
//   CLOSE %     share of the INITIAL volume closed when price reaches it
//   SL ACTION   what happens to the Stop Loss at that moment
//   TRAIL       arm the Trailing engine at that moment
//
// ticket = 0 edits the PREVIEW, ticket > 0 edits a live position.
// Levels that were already reached are locked.
//====================================================

#define RG_PW_PREFIX "RGPW_"
#define RG_PW_FONT   "Segoe UI"

#define RG_PW_W 770
#define RG_PW_H 330

#define RG_PW_BG     C'30,34,45'
#define RG_PW_BORDER C'60,66,80'
#define RG_PW_TEXT   C'220,224,232'
#define RG_PW_MUTED  C'130,136,150'
#define RG_PW_BTN    C'45,52,66'
#define RG_PW_GREEN  C'8,153,129'
#define RG_PW_RED    C'242,54,69'
#define RG_PW_BLUE   C'41,98,255'

bool   g_RG_PW_Open=false;
int    g_RG_PW_Ticket=0;
int    g_RG_PW_Side=OP_BUY;
double g_RG_PW_Entry=0.0;
double g_RG_PW_SL=0.0;

double g_RG_PW_Price[3];
int    g_RG_PW_Pct[3];
int    g_RG_PW_Act[3];
bool   g_RG_PW_Trail[3];
bool   g_RG_PW_Hit[3];

int    g_RG_PW_X=0;
int    g_RG_PW_Y=0;

bool RG_PW_IsOpen()
{
   return(g_RG_PW_Open);
}

string RG_PW_Name(string suffix)
{
   return(RG_PW_PREFIX+suffix);
}

string RG_PW_RowName(int row,string suffix)
{
   string r="R"+IntegerToString(row)+"_"+suffix;

   return(RG_PW_PREFIX+r);
}

//====================================================
// Object helpers
//====================================================

void RG_PW_Rect(string name,int x,int y,int w,int h,color bg,color border)
{
   if(ObjectFind(0,name)<0)
      ObjectCreate(0,name,OBJ_RECTANGLE_LABEL,0,0,0);

   ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,name,OBJPROP_XSIZE,w);
   ObjectSetInteger(0,name,OBJPROP_YSIZE,h);
   ObjectSetInteger(0,name,OBJPROP_BGCOLOR,bg);
   ObjectSetInteger(0,name,OBJPROP_BORDER_TYPE,BORDER_FLAT);
   ObjectSetInteger(0,name,OBJPROP_COLOR,border);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,name,OBJPROP_BACK,false);
   ObjectSetInteger(0,name,OBJPROP_ZORDER,100);
}

void RG_PW_Label(string name,int x,int y,string text,color c,int size)
{
   if(ObjectFind(0,name)<0)
      ObjectCreate(0,name,OBJ_LABEL,0,0,0);

   ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,name,OBJPROP_ANCHOR,ANCHOR_LEFT_UPPER);
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y);
   ObjectSetString(0,name,OBJPROP_TEXT,text);
   ObjectSetString(0,name,OBJPROP_FONT,RG_PW_FONT);
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,size);
   ObjectSetInteger(0,name,OBJPROP_COLOR,c);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,name,OBJPROP_ZORDER,101);
}

void RG_PW_Button(string name,int x,int y,int w,int h,string text,color bg,color fg)
{
   if(ObjectFind(0,name)<0)
      ObjectCreate(0,name,OBJ_BUTTON,0,0,0);

   ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,name,OBJPROP_XSIZE,w);
   ObjectSetInteger(0,name,OBJPROP_YSIZE,h);
   ObjectSetString(0,name,OBJPROP_TEXT,text);
   ObjectSetString(0,name,OBJPROP_FONT,RG_PW_FONT);
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,9);
   ObjectSetInteger(0,name,OBJPROP_COLOR,fg);
   ObjectSetInteger(0,name,OBJPROP_BGCOLOR,bg);
   ObjectSetInteger(0,name,OBJPROP_BORDER_COLOR,RG_PW_BORDER);
   ObjectSetInteger(0,name,OBJPROP_STATE,false);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,name,OBJPROP_ZORDER,102);
}

void RG_PW_Edit(string name,int x,int y,int w,int h,string text,bool readOnly)
{
   if(ObjectFind(0,name)<0)
      ObjectCreate(0,name,OBJ_EDIT,0,0,0);

   ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,name,OBJPROP_XSIZE,w);
   ObjectSetInteger(0,name,OBJPROP_YSIZE,h);
   ObjectSetString(0,name,OBJPROP_TEXT,text);
   ObjectSetString(0,name,OBJPROP_FONT,RG_PW_FONT);
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,10);
   ObjectSetInteger(0,name,OBJPROP_ALIGN,ALIGN_CENTER);
   ObjectSetInteger(0,name,OBJPROP_COLOR,RG_PW_TEXT);
   ObjectSetInteger(0,name,OBJPROP_BGCOLOR,(readOnly ? C'36,40,52' : C'20,24,32'));
   ObjectSetInteger(0,name,OBJPROP_BORDER_COLOR,RG_PW_BORDER);
   ObjectSetInteger(0,name,OBJPROP_READONLY,readOnly);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,name,OBJPROP_ZORDER,102);
}

void RG_PW_DeleteAll()
{
   for(int i=ObjectsTotal()-1;i>=0;i--)
   {
      string name=ObjectName(i);

      if(StringFind(name,RG_PW_PREFIX,0)==0)
         ObjectDelete(0,name);
   }
}

//====================================================
// Helpers
//====================================================

int RG_PW_Digits()
{
   return((int)MarketInfo(Symbol(),MODE_DIGITS));
}

// Price that makes sense for a level that is switched ON.
double RG_PW_DefaultPrice(int i)
{
   double sign=(g_RG_PW_Side==OP_BUY ? 1.0 : -1.0);
   double risk=0.0;

   if(g_RG_PW_SL>0.0)
      risk=MathAbs(g_RG_PW_Entry-g_RG_PW_SL);

   if(risk<=0.0)
      risk=Point*200.0;

   double prev=g_RG_PW_Entry;
   double mult=InitialRR;

   if(i>0)
   {
      for(int k=i-1;k>=0;k--)
         if(g_RG_PW_Price[k]>0.0)
         {
            prev=g_RG_PW_Price[k];
            break;
         }

      mult=(i==1 ? TP2_ExtraR : TP3_ExtraR);
   }

   if(mult<=0.0)
      mult=1.0;

   double price=prev+sign*risk*mult;

   // Live position: never place a new level behind the market.
   if(g_RG_PW_Ticket>0)
   {
      double mkt=(g_RG_PW_Side==OP_BUY ? MarketInfo(Symbol(),MODE_BID) : MarketInfo(Symbol(),MODE_ASK));

      if(g_RG_PW_Side==OP_BUY && price<=mkt)
         price=mkt+risk*mult;

      if(g_RG_PW_Side==OP_SELL && price>=mkt)
         price=mkt-risk*mult;
   }

   return(NormalizeDouble(price,RG_PW_Digits()));
}

string RG_PW_DistText(int i)
{
   if(g_RG_PW_Price[i]<=0.0)
      return("--");

   double pips=RG_TV_PipsFromPriceDistance_V2(MathAbs(g_RG_PW_Price[i]-g_RG_PW_Entry));

   return("+"+DoubleToString(pips,1)+" pips");
}

string RG_PW_InfoText()
{
   double tp1=0.0;

   for(int i=0;i<3;i++)
      if(g_RG_PW_Price[i]>0.0)
      {
         tp1=g_RG_PW_Price[i];
         break;
      }

   double rr=RG_MTP_RiskReward(g_RG_PW_Entry,g_RG_PW_SL,tp1);

   string text="Initial R:R (Stop Loss to TP1): ";

   if(rr>0.0)
      text+="1:"+DoubleToString(rr,2);
   else
      text+="--";

   int sum=0;

   for(int k=0;k<3;k++)
      if(g_RG_PW_Price[k]>0.0)
         sum+=g_RG_PW_Pct[k];

   text+="     Close % total: "+IntegerToString(sum)+"%  (the last TP closes the remainder)";

   return(text);
}

//====================================================
// Refresh controls from the local edit state
//====================================================

void RG_PW_Refresh()
{
   int digits=RG_PW_Digits();

   RG_PW_Label(RG_PW_Name("INFO"),g_RG_PW_X+16,g_RG_PW_Y+40,RG_PW_InfoText(),RG_PW_MUTED,9);

   for(int i=0;i<3;i++)
   {
      bool on=(g_RG_PW_Price[i]>0.0);
      bool locked=g_RG_PW_Hit[i];

      string onText=(locked ? "HIT" : (on ? "ON" : "OFF"));
      color onBg=(locked ? RG_PW_BTN : (on ? RG_PW_GREEN : RG_PW_BTN));

      ObjectSetString(0,RG_PW_RowName(i,"ON"),OBJPROP_TEXT,onText);
      ObjectSetInteger(0,RG_PW_RowName(i,"ON"),OBJPROP_BGCOLOR,onBg);
      ObjectSetInteger(0,RG_PW_RowName(i,"ON"),OBJPROP_STATE,false);

      ObjectSetString(0,RG_PW_RowName(i,"PRICE"),OBJPROP_TEXT,(on ? DoubleToString(g_RG_PW_Price[i],digits) : "--"));
      ObjectSetInteger(0,RG_PW_RowName(i,"PRICE"),OBJPROP_READONLY,(!on || locked));
      ObjectSetInteger(0,RG_PW_RowName(i,"PRICE"),OBJPROP_BGCOLOR,((!on || locked) ? C'36,40,52' : C'20,24,32'));

      ObjectSetString(0,RG_PW_RowName(i,"DIST"),OBJPROP_TEXT,RG_PW_DistText(i));

      ObjectSetString(0,RG_PW_RowName(i,"PCT"),OBJPROP_TEXT,(on ? IntegerToString(g_RG_PW_Pct[i])+"%" : "--"));

      ObjectSetString(0,RG_PW_RowName(i,"ACT"),OBJPROP_TEXT,(on ? RG_MTP_ActionText(g_RG_PW_Act[i]) : "--"));

      ObjectSetString(0,RG_PW_RowName(i,"TR"),OBJPROP_TEXT,(g_RG_PW_Trail[i] ? "TRAIL ON" : "TRAIL OFF"));
      ObjectSetInteger(0,RG_PW_RowName(i,"TR"),OBJPROP_BGCOLOR,(g_RG_PW_Trail[i] && on ? RG_PW_BLUE : RG_PW_BTN));
      ObjectSetInteger(0,RG_PW_RowName(i,"TR"),OBJPROP_STATE,false);

      ObjectSetInteger(0,RG_PW_RowName(i,"MINUS"),OBJPROP_STATE,false);
      ObjectSetInteger(0,RG_PW_RowName(i,"PLUS"),OBJPROP_STATE,false);
      ObjectSetInteger(0,RG_PW_RowName(i,"ACT"),OBJPROP_STATE,false);
   }

   ChartRedraw();
}

void RG_PW_Message(string text,color c)
{
   RG_PW_Label(RG_PW_Name("MSG"),g_RG_PW_X+16,g_RG_PW_Y+RG_PW_H-76,text,c,9);
}

//====================================================
// Open / Close
//====================================================

void RG_PW_Close()
{
   g_RG_PW_Open=false;
   g_RG_PW_Ticket=0;
   RG_PW_DeleteAll();
   ChartRedraw();
}

void RG_PW_Build()
{
   int chartW=(int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS);

   g_RG_PW_X=(chartW-RG_PW_W)/2;

   if(g_RG_PW_X<10)
      g_RG_PW_X=10;

   g_RG_PW_Y=70;

   int x=g_RG_PW_X;
   int y=g_RG_PW_Y;

   RG_PW_Rect(RG_PW_Name("BG"),x,y,RG_PW_W,RG_PW_H,RG_PW_BG,RG_PW_BORDER);

   string title="TAKE PROFIT PLAN  -  ";

   string sideText=(g_RG_PW_Side==OP_BUY ? "BUY" : "SELL");

   if(g_RG_PW_Ticket==0)
      title+="PREVIEW "+sideText;
   else
      title+="#"+IntegerToString(g_RG_PW_Ticket)+" "+sideText;

   RG_PW_Label(RG_PW_Name("TITLE"),x+16,y+12,title,RG_PW_TEXT,12);

   // Column headers
   int hy=y+68;

   RG_PW_Label(RG_PW_Name("H1"),x+16,hy,"LEVEL",RG_PW_MUTED,8);
   RG_PW_Label(RG_PW_Name("H2"),x+72,hy,"STATE",RG_PW_MUTED,8);
   RG_PW_Label(RG_PW_Name("H3"),x+160,hy,"PRICE",RG_PW_MUTED,8);
   RG_PW_Label(RG_PW_Name("H4"),x+282,hy,"FROM ENTRY",RG_PW_MUTED,8);
   RG_PW_Label(RG_PW_Name("H5"),x+398,hy,"CLOSE % OF INITIAL",RG_PW_MUTED,8);
   RG_PW_Label(RG_PW_Name("H6"),x+548,hy,"STOP LOSS WHEN REACHED",RG_PW_MUTED,8);
   RG_PW_Label(RG_PW_Name("H7"),x+700,hy,"",RG_PW_MUTED,8);

   for(int i=0;i<3;i++)
   {
      int ry=y+90+i*50;

      RG_PW_Label(RG_PW_RowName(i,"LBL"),x+16,ry+6,"TP"+IntegerToString(i+1),RG_PW_TEXT,11);
      RG_PW_Button(RG_PW_RowName(i,"ON"),x+70,ry,62,30,"OFF",RG_PW_BTN,RG_PW_TEXT);
      RG_PW_Edit(RG_PW_RowName(i,"PRICE"),x+142,ry,128,30,"--",true);
      RG_PW_Label(RG_PW_RowName(i,"DIST"),x+282,ry+7,"--",RG_PW_TEXT,10);
      RG_PW_Button(RG_PW_RowName(i,"MINUS"),x+398,ry,30,30,"-",RG_PW_BTN,RG_PW_TEXT);
      RG_PW_Label(RG_PW_RowName(i,"PCT"),x+436,ry+7,"--",RG_PW_TEXT,10);
      RG_PW_Button(RG_PW_RowName(i,"PLUS"),x+492,ry,30,30,"+",RG_PW_BTN,RG_PW_TEXT);
      RG_PW_Button(RG_PW_RowName(i,"ACT"),x+548,ry,140,30,"--",RG_PW_BTN,RG_PW_TEXT);
      RG_PW_Button(RG_PW_RowName(i,"TR"),x+696,ry,60,30,"TRAIL OFF",RG_PW_BTN,RG_PW_TEXT);
   }

   RG_PW_Label(
      RG_PW_Name("HINT"),
      x+16,
      y+RG_PW_H-52,
      "Trailing starts only after the position is Risk-Free. Chart: drag a TP line, or select it and press Delete.",
      RG_PW_MUTED,
      8
   );

   RG_PW_Button(RG_PW_Name("CANCEL"),x+RG_PW_W-262,y+RG_PW_H-44,118,30,"CANCEL",RG_PW_BTN,RG_PW_TEXT);
   RG_PW_Button(RG_PW_Name("APPLY"),x+RG_PW_W-134,y+RG_PW_H-44,118,30,"APPLY",RG_PW_BLUE,clrWhite);

   RG_PW_Message("",RG_PW_MUTED);
   RG_PW_Refresh();
}

void RG_PW_Open(int ticket)
{
   RG_PW_DeleteAll();

   for(int i=0;i<3;i++)
   {
      g_RG_PW_Price[i]=0.0;
      g_RG_PW_Pct[i]=RG_RuntimeDefaultTPClose(i+1);
      g_RG_PW_Act[i]=RG_RuntimeDefaultTPAction(i+1);
      g_RG_PW_Trail[i]=RG_RuntimeDefaultTPTrail(i+1);
      g_RG_PW_Hit[i]=false;
   }

   if(ticket<=0)
   {
      if(!RG_RuntimePreviewActive())
         return;

      g_RG_PW_Ticket=0;
      g_RG_PW_Side=RG_RuntimePreviewDirection();
      g_RG_PW_Entry=RG_RuntimePreviewEntry();
      g_RG_PW_SL=RG_RuntimePreviewSL();

      for(int p=0;p<3;p++)
      {
         g_RG_PW_Price[p]=RG_RuntimePreviewTPn(p+1);
         g_RG_PW_Pct[p]=RG_RuntimePreviewTPClose(p+1);
         g_RG_PW_Act[p]=RG_RuntimePreviewTPAction(p+1);
         g_RG_PW_Trail[p]=RG_RuntimePreviewTPTrail(p+1);
      }
   }
   else
   {
      RGTPPlan plan;

      if(!RG_MTP_EnsurePlan(ticket) || !RG_MTP_Load(ticket,plan))
         return;

      if(!OrderSelect(ticket,SELECT_BY_TICKET) || OrderCloseTime()!=0)
         return;

      g_RG_PW_Ticket=ticket;
      g_RG_PW_Side=RG_PO_SideOf(OrderType());
      g_RG_PW_Entry=OrderOpenPrice();
      g_RG_PW_SL=OrderStopLoss();

      for(int q=0;q<3;q++)
      {
         g_RG_PW_Price[q]=plan.price[q];
         g_RG_PW_Pct[q]=plan.closePct[q];
         g_RG_PW_Act[q]=plan.action[q];
         g_RG_PW_Trail[q]=plan.trail[q];
         g_RG_PW_Hit[q]=plan.hit[q];
      }
   }

   g_RG_PW_Open=true;

   RG_PW_Build();
}

// Close the window when what it edits no longer exists.
void RG_PW_Tick()
{
   if(!g_RG_PW_Open)
      return;

   if(g_RG_PW_Ticket==0 && !RG_RuntimePreviewActive())
      RG_PW_Close();
   else if(g_RG_PW_Ticket>0 && !RG_MTP_IsOpenTicket(g_RG_PW_Ticket))
      RG_PW_Close();
}

//====================================================
// Apply
//====================================================

bool RG_PW_Apply()
{
   int digits=RG_PW_Digits();

   // Validate geometry: Entry < TP1 < TP2 < TP3 (BUY), mirrored for SELL.
   if(!RG_RuntimeTPSetValid(
         g_RG_PW_Side,
         g_RG_PW_Entry,
         g_RG_PW_Price[0],
         g_RG_PW_Price[1],
         g_RG_PW_Price[2]))
   {
      if(g_RG_PW_Side==OP_BUY)
         RG_PW_Message("Invalid prices: Entry < TP1 < TP2 < TP3 is required.",RG_PW_RED);
      else
         RG_PW_Message("Invalid prices: Entry > TP1 > TP2 > TP3 is required.",RG_PW_RED);

      return(false);
   }

   if(g_RG_PW_Ticket==0)
   {
      if(!RG_RuntimePreviewActive())
      {
         RG_PW_Close();
         return(false);
      }

      for(int i=0;i<3;i++)
      {
         RG_RuntimeSetPreviewTPn(i+1,g_RG_PW_Price[i]);
         RG_RuntimeSetPreviewTPClose(i+1,g_RG_PW_Pct[i]);
         RG_RuntimeSetPreviewTPAction(i+1,g_RG_PW_Act[i]);
         RG_RuntimeSetPreviewTPTrail(i+1,g_RG_PW_Trail[i]);
      }

      RG_RuntimePreviewCompactTPs();
      RG_TV_RedrawPreview();

      return(true);
   }

   //------------------------------------------------
   // Live position
   //------------------------------------------------
   int ticket=g_RG_PW_Ticket;

   if(!RG_MTP_IsOpenTicket(ticket))
   {
      RG_PW_Message("This position is no longer open.",RG_PW_RED);
      return(false);
   }

   RGTPPlan plan;

   if(!RG_MTP_Load(ticket,plan))
      return(false);

   if(!OrderSelect(ticket,SELECT_BY_TICKET))
      return(false);

   int type=OrderType();
   double bid=MarketInfo(Symbol(),MODE_BID);
   double ask=MarketInfo(Symbol(),MODE_ASK);

   // A level behind the market would be executed immediately.
   for(int k=0;k<3;k++)
   {
      if(plan.hit[k] || g_RG_PW_Price[k]<=0.0)
         continue;

      if(type==OP_BUY && g_RG_PW_Price[k]<=bid)
      {
         RG_PW_Message("TP"+IntegerToString(k+1)+" is already behind the market price.",RG_PW_RED);
         return(false);
      }

      if(type==OP_SELL && g_RG_PW_Price[k]>=ask)
      {
         RG_PW_Message("TP"+IntegerToString(k+1)+" is already behind the market price.",RG_PW_RED);
         return(false);
      }
   }

   for(int i=0;i<3;i++)
   {
      if(plan.hit[i])
         continue;

      plan.price[i]=g_RG_PW_Price[i];
      plan.closePct[i]=g_RG_PW_Pct[i];
      plan.action[i]=g_RG_PW_Act[i];
      plan.trail[i]=g_RG_PW_Trail[i];
      plan.slDone[i]=true;
   }

   RG_MTP_Compact(plan);
   plan.rr0=RG_MTP_RiskReward(plan.entry0,plan.sl0,plan.price[0]);

   RG_MTP_Save(ticket,plan);
   RG_MTP_SyncBrokerTP(ticket);
   RG_PO_Redraw(ticket);

   g_RG_PO_Message="TP plan updated";

   return(true);
}

//====================================================
// Events
//====================================================

bool RG_PW_HandleClick(string name)
{
   if(!g_RG_PW_Open)
      return(false);

   if(StringFind(name,RG_PW_PREFIX,0)!=0)
      return(false);

   if(name==RG_PW_Name("CANCEL"))
   {
      RG_PW_Close();
      return(true);
   }

   if(name==RG_PW_Name("APPLY"))
   {
      if(RG_PW_Apply())
         RG_PW_Close();
      else
         ObjectSetInteger(0,name,OBJPROP_STATE,false);

      return(true);
   }

   for(int i=0;i<3;i++)
   {
      if(name==RG_PW_RowName(i,"ON"))
      {
         if(!g_RG_PW_Hit[i])
         {
            if(g_RG_PW_Price[i]>0.0)
            {
               g_RG_PW_Price[i]=0.0;
            }
            else
            {
               // Levels above must exist first so ordering stays valid.
               double prevPrice=0.0;

               if(i>0)
                  prevPrice=g_RG_PW_Price[i-1];

               if(i>0 && prevPrice<=0.0)
                  RG_PW_Message("Enable TP"+IntegerToString(i)+" first.",RG_PW_RED);
               else
               {
                  g_RG_PW_Price[i]=RG_PW_DefaultPrice(i);
                  RG_PW_Message("",RG_PW_MUTED);
               }
            }
         }

         RG_PW_Refresh();
         return(true);
      }

      if(name==RG_PW_RowName(i,"MINUS") || name==RG_PW_RowName(i,"PLUS"))
      {
         if(g_RG_PW_Price[i]>0.0 && !g_RG_PW_Hit[i])
         {
            int step=(name==RG_PW_RowName(i,"PLUS") ? 5 : -5);
            int v=g_RG_PW_Pct[i]+step;

            if(v<0) v=0;
            if(v>100) v=100;

            g_RG_PW_Pct[i]=v;
         }

         RG_PW_Refresh();
         return(true);
      }

      if(name==RG_PW_RowName(i,"ACT"))
      {
         if(g_RG_PW_Price[i]>0.0 && !g_RG_PW_Hit[i])
            g_RG_PW_Act[i]=RG_MTP_NextAction(g_RG_PW_Act[i]);

         RG_PW_Refresh();
         return(true);
      }

      if(name==RG_PW_RowName(i,"TR"))
      {
         if(g_RG_PW_Price[i]>0.0 && !g_RG_PW_Hit[i])
            g_RG_PW_Trail[i]=!g_RG_PW_Trail[i];

         RG_PW_Refresh();
         return(true);
      }
   }

   // Click on the background / labels: swallow it.
   return(true);
}

bool RG_PW_HandleEndEdit(string name)
{
   if(!g_RG_PW_Open)
      return(false);

   for(int i=0;i<3;i++)
   {
      if(name!=RG_PW_RowName(i,"PRICE"))
         continue;

      if(g_RG_PW_Hit[i] || g_RG_PW_Price[i]<=0.0)
      {
         RG_PW_Refresh();
         return(true);
      }

      string text=ObjectGetString(0,name,OBJPROP_TEXT);
      StringReplace(text,",",".");

      double v=StringToDouble(text);

      if(v>0.0)
      {
         g_RG_PW_Price[i]=NormalizeDouble(v,RG_PW_Digits());
         RG_PW_Message("",RG_PW_MUTED);
      }
      else
      {
         RG_PW_Message("Price is not valid.",RG_PW_RED);
      }

      RG_PW_Refresh();
      return(true);
   }

   return(false);
}

#endif
