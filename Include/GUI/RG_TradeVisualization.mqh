#ifndef __RG_TRADE_VISUALIZATION_MQH__
#define __RG_TRADE_VISUALIZATION_MQH__

#include <RG_Settings.mqh>
#include <RG_Runtime.mqh>
#include <GUI/RG_Edit.mqh>
#include <Trade/RG_PositionSizer.mqh>
#include <Trade/RG_MultiTP.mqh>
#include <Trade/RG_SplitCore.mqh>

//====================================================
// RiskGuard MT4
// PRE-TRADE PREVIEW (TP1 / TP2 / TP3)
//
// The Preview exists ONLY until SET. SET then opens one order per TP and
// MT4 shows them with its native Entry / SL / TP lines.
//
// Objects (all start with "RGTV_PV_"):
//   ZR / Z1 Z2 Z3    risk zone / reward bands (light -> dark towards TP3)
//   TE TS T1 T2 T3   text labels placed inside the zones
//
// NO lines are drawn: the coloured zones are the only visible objects.
// A click on a zone selects it (MT4 then shows the small anchor squares at
// its corners); dragging a corner moves that price. Delete on a TP zone
// removes the TP.
//
// TP1 is always the nearest TP, TP3 the farthest.
//====================================================

// Forward declarations (defined in RG_GUI.mqh)
double RG_GUI_CalculateRiskLot(int direction,double entry,double sl);
void   RG_GUI_UpdateRiskInfo();

#define RG_TV_PREFIX        "RGTV_"
#define RG_TV_PV_NS         "RGTV_PV_"
#define RG_TV_LV_NS         "RGTV_LV_"
#define RG_TV_FONT          "Times New Roman"
#define RG_TV_FONT_SIZE     9
#define RG_TV_MIN_GAP_POINTS 5

// Preview zone width: the free space right of the last bar, at most this
// many bars (the Preview is temporary, so it stays compact).
#define RG_TV_PREVIEW_MIN_BARS 18
#define RG_TV_PREVIEW_MAX_BARS 45

// TradingView palette
#define RG_TV_COLOR_TP      C'50,205,50'
#define RG_TV_COLOR_SL      C'242,54,69'
#define RG_TV_COLOR_ENTRY   C'120,123,134'
#define RG_TV_ZONE_ALPHA    0.30     // risk zone
// Reward bands: light -> dark from TP1 (nearest) to TP3 (farthest)
#define RG_TV_TP1_ALPHA     0.16
#define RG_TV_TP2_ALPHA     0.30
#define RG_TV_TP3_ALPHA     0.46
#define RG_TV_EDGE_BOOST    0.28     // extra opacity of the draggable zone edge

//====================================================
// Preview state / Pending snapshot
//====================================================

int    g_RG_TV_LastDirection=-1;
bool   g_RG_TV_PendingPreview=false;
double g_RG_TV_LastEntry=0.0;
double g_RG_TV_LastSL=0.0;
double g_RG_TV_LastTP=0.0;

// Zone model of the last draw: index 0 = risk zone, 1..3 = TP1..TP3 zone.
// P1 / P2 = prices of the two rectangle corners, C1 / C2 = what each corner
// stands for (0 = Entry, -1 = SL, 1..3 = TP level). Used to read a drag.
double g_RG_TV_ZP1[4];
double g_RG_TV_ZP2[4];
int    g_RG_TV_ZC1[4];
int    g_RG_TV_ZC2[4];

// Pending Preview V2 snapshot: captured once when the Pending action is
// pressed. These values are never refreshed by ticks.
double g_RG_TV_PendingBidSnapshot=0.0;
double g_RG_TV_PendingAskSnapshot=0.0;

int RG_TV_GetPendingTypeFromSnapshot(int direction,double entry)
{
   if(direction==OP_BUY)
   {
      if(g_RG_TV_PendingAskSnapshot>0.0)
      {
         if(entry>g_RG_TV_PendingAskSnapshot) return(OP_BUYSTOP);
         if(entry<g_RG_TV_PendingAskSnapshot) return(OP_BUYLIMIT);
      }
   }
   else if(direction==OP_SELL)
   {
      if(g_RG_TV_PendingBidSnapshot>0.0)
      {
         if(entry<g_RG_TV_PendingBidSnapshot) return(OP_SELLSTOP);
         if(entry>g_RG_TV_PendingBidSnapshot) return(OP_SELLLIMIT);
      }
   }

   return(-1);
}

void RG_TV_CapturePendingMarketSnapshot()
{
   g_RG_TV_PendingBidSnapshot=MarketInfo(Symbol(),MODE_BID);
   g_RG_TV_PendingAskSnapshot=MarketInfo(Symbol(),MODE_ASK);
}


void RG_TV_SetPendingMarketSnapshot(double bid,double ask)
{
   g_RG_TV_PendingBidSnapshot=bid;
   g_RG_TV_PendingAskSnapshot=ask;
}

double RG_TV_PendingBidSnapshot()
{
   return(g_RG_TV_PendingBidSnapshot);
}

double RG_TV_PendingAskSnapshot()
{
   return(g_RG_TV_PendingAskSnapshot);
}

//====================================================
// Pending preview mode
//====================================================

void RG_TV_SetPendingPreview(bool enabled)
{
   g_RG_TV_PendingPreview=enabled;
}

//====================================================
// Display helpers
//====================================================

double RG_TV_DollarPerPoint(double lot)
{
   double point=
      MarketInfo(Symbol(),MODE_POINT);

   double tickSize=
      MarketInfo(Symbol(),MODE_TICKSIZE);

   double tickValue=
      MarketInfo(Symbol(),MODE_TICKVALUE);

   if(point<=0 ||
      tickSize<=0 ||
      tickValue<=0 ||
      lot<=0)
      return(0);

   return(
      lot*
      tickValue*
      (point/tickSize)
   );
}

bool RG_TV_IsCryptoSymbol(string sym)
{
   string u=sym;
   StringToUpper(u);

   string cryptoKeys[14]=
   {
      "BTC","ETH","XRP","LTC",
      "BCH","ADA","SOL","DOGE",
      "DOT","BNB","AVAX","LINK",
      "TRX","MATIC"
   };

   for(int i=0;i<14;i++)
   {
      if(StringFind(u,cryptoKeys[i],0)>=0)
         return(true);
   }

   return(false);
}

double RG_TV_PipsFromPriceDistance_V2(double priceDistance)
{
   if(priceDistance<=0.0)
      return(0.0);

   string sym=Symbol();
   string u=sym;
   StringToUpper(u);

   /*
      RiskGuard display definition:

      Crypto:
         1.00 price movement = 1 pip.

      Crypto is checked FIRST and is deliberately independent
      of MODE_POINT.

      Example BTCUSD:
         81284.471 - 80685.500 = 598.971
         => 598.971 pips
   */

   if(RG_TV_IsCryptoSymbol(sym))
      return(priceDistance);

   double point=MarketInfo(sym,MODE_POINT);
   int digits=(int)MarketInfo(sym,MODE_DIGITS);

   if(point<=0.0)
      return(0.0);

   string currencies[8]=
   {
      "USD","EUR","GBP","JPY",
      "CHF","AUD","NZD","CAD"
   };

   int currencyCount=0;

   for(int i=0;i<8;i++)
   {
      if(StringFind(u,currencies[i],0)>=0)
         currencyCount++;
   }

   bool isForex=(currencyCount>=2);

   double pipSize=point;

   if(isForex)
   {
      if(digits==3 || digits==5)
         pipSize=point*10.0;
      else
         pipSize=point;
   }
   else
   {
      /*
         Existing RiskGuard definition for other CFDs:
         10 broker points = 1 pip.
      */
      pipSize=point*10.0;
   }

   if(pipSize<=0.0)
      return(0.0);

   return(priceDistance/pipSize);
}


//====================================================
// Redraw signatures (skip work when nothing changed)
//====================================================

string g_RG_TV_SigNs[160];
string g_RG_TV_SigVal[160];

string RG_TV_SigGet(string ns)
{
   for(int i=0;i<160;i++)
      if(g_RG_TV_SigNs[i]==ns)
         return(g_RG_TV_SigVal[i]);

   return("");
}

void RG_TV_SigSet(string ns,string value)
{
   int free=-1;

   for(int i=0;i<160;i++)
   {
      if(g_RG_TV_SigNs[i]==ns)
      {
         g_RG_TV_SigVal[i]=value;
         return;
      }

      if(free<0 && g_RG_TV_SigNs[i]=="")
         free=i;
   }

   if(free<0)
      free=0;

   g_RG_TV_SigNs[free]=ns;
   g_RG_TV_SigVal[free]=value;
}

void RG_TV_SigClear(string ns)
{
   string companion=ns+"#";

   for(int i=0;i<160;i++)
      if(g_RG_TV_SigNs[i]==ns || g_RG_TV_SigNs[i]==companion)
      {
         g_RG_TV_SigNs[i]="";
         g_RG_TV_SigVal[i]="";
      }
}

void RG_TV_SigClearAll()
{
   for(int i=0;i<160;i++)
   {
      g_RG_TV_SigNs[i]="";
      g_RG_TV_SigVal[i]="";
   }
}

//====================================================
// Colors
//====================================================

// Blend 'fg' over 'bg' with opacity a (0..1). MT4 objects cannot be
// semi-transparent, so the TradingView translucency is pre-blended with
// the actual chart background colour.
color RG_TV_Mix(color bg,color fg,double a)
{
   int b=(int)bg;
   int f=(int)fg;

   int br=b&0xFF;
   int bgc=(b>>8)&0xFF;
   int bb=(b>>16)&0xFF;

   int fr=f&0xFF;
   int fgc=(f>>8)&0xFF;
   int fb=(f>>16)&0xFF;

   int r=(int)MathRound(br+(fr-br)*a);
   int g=(int)MathRound(bgc+(fgc-bgc)*a);
   int bl=(int)MathRound(bb+(fb-bb)*a);

   return((color)(r|(g<<8)|(bl<<16)));
}

color RG_TV_ContrastColor(color bg)
{
   int b=(int)bg;

   double lum=0.299*(b&0xFF)+0.587*((b>>8)&0xFF)+0.114*((b>>16)&0xFF);

   if(lum>140.0)
      return(C'30,34,45');

   return(C'235,237,242');
}

//====================================================
// Object helpers
//====================================================

void RG_TV_DeleteObject(string name)
{
   if(ObjectFind(0,name)>=0)
      ObjectDelete(0,name);
}

void RG_TV_DeleteNamespace(string ns)
{
   for(int i=ObjectsTotal()-1;i>=0;i--)
   {
      string name=ObjectName(i);

      if(StringFind(name,ns,0)==0)
         ObjectDelete(0,name);
   }

   RG_TV_SigClear(ns);
}

void RG_TV_Common(string name,bool selectable,bool selected,bool back,int z)
{
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,selectable);
   ObjectSetInteger(0,name,OBJPROP_SELECTED,selected);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,name,OBJPROP_BACK,back);
   ObjectSetInteger(0,name,OBJPROP_ZORDER,z);
}

void RG_TV_EnsureRect(string name,datetime t1,double p1,datetime t2,double p2,color c)
{
   bool fresh=(ObjectFind(0,name)<0);

   if(fresh)
   {
      if(!ObjectCreate(0,name,OBJ_RECTANGLE,0,t1,p1,t2,p2))
         return;
   }

   ObjectMove(0,name,0,t1,p1);
   ObjectMove(0,name,1,t2,p2);

   ObjectSetInteger(0,name,OBJPROP_COLOR,c);
   ObjectSetInteger(0,name,OBJPROP_FILL,true);
   ObjectSetString(0,name,OBJPROP_TOOLTIP,"\n");

   // The zone is its own handle: selectable, in the background. The SELECTED
   // state belongs to the trader and is never touched on redraws.
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,true);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,name,OBJPROP_BACK,true);
   ObjectSetInteger(0,name,OBJPROP_ZORDER,0);

   if(fresh)
      ObjectSetInteger(0,name,OBJPROP_SELECTED,false);
}

void RG_TV_EnsureText(
   string name,
   datetime t,
   double price,
   string text,
   color c,
   int anchor,
   bool clickable)
{
   bool fresh=(ObjectFind(0,name)<0);

   if(fresh)
   {
      if(!ObjectCreate(0,name,OBJ_TEXT,0,t,price))
         return;
   }

   if(ObjectGetInteger(0,name,OBJPROP_TIME)!=(long)t ||
      MathAbs(ObjectGetDouble(0,name,OBJPROP_PRICE)-price)>Point/4.0)
   {
      ObjectMove(0,name,0,t,price);
   }

   ObjectSetString(0,name,OBJPROP_TEXT,text);
   ObjectSetString(0,name,OBJPROP_FONT,RG_TV_FONT);
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,RG_TV_FONT_SIZE);
   ObjectSetInteger(0,name,OBJPROP_COLOR,c);
   ObjectSetInteger(0,name,OBJPROP_ANCHOR,anchor);
   ObjectSetString(0,name,OBJPROP_TOOLTIP,"\n");

   // Chips are selectable text so MT4 delivers the click.
   RG_TV_Common(name,clickable,false,false,30);
}

//====================================================
// Text helpers
//====================================================

string RG_TV_Signed(double value,int decimals,string prefix)
{
   string sign=(value>=0.0 ? "+" : "-");

   return(sign+prefix+DoubleToString(MathAbs(value),decimals));
}

// Anchor that puts the text on the entry side of a level line.
int RG_TV_AnchorToward(double levelPrice,double entry)
{
   if(levelPrice>entry)
      return(ANCHOR_LEFT_UPPER);

   return(ANCHOR_LEFT_LOWER);
}

string RG_TV_ActionTagText(int action)
{
   if(action==(int)RG_TPSL_BE)   return("SL>BE");
   if(action==(int)RG_TPSL_RF)   return("SL>RF");
   if(action==(int)RG_TPSL_PREV) return("SL>TP-1");
   return("Keep SL");
}

//====================================================
// Pixel helpers (volume share boxes follow the TP lines)
//====================================================

// Pixel sizes scale with the chart width (HiDPI / large screens).
int RG_TV_Sc(int v)
{
   double f=((double)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS))/2048.0;

   if(f<0.85) f=0.85;
   if(f>1.6)  f=1.6;

   return((int)MathRound(v*f));
}

// Chart price -> pixel Y of sub-window 0.
int RG_TV_PriceToY(double price)
{
   double pMax=ChartGetDouble(0,CHART_PRICE_MAX,0);
   double pMin=ChartGetDouble(0,CHART_PRICE_MIN,0);
   int h=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,0);

   if(pMax<=pMin || h<=0)
      return(0);

   return((int)MathRound((pMax-price)/(pMax-pMin)*h));
}

void RG_TV_PxEdit(string name,int x,int y,int w,int h,string text,color c,bool readOnly)
{
   if(ObjectFind(0,name)<0)
      if(!ObjectCreate(0,name,OBJ_EDIT,0,0,0))
         return;

   ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,name,OBJPROP_XSIZE,w);
   ObjectSetInteger(0,name,OBJPROP_YSIZE,h);
   ObjectSetInteger(0,name,OBJPROP_ALIGN,ALIGN_CENTER);
   ObjectSetInteger(0,name,OBJPROP_COLOR,c);
   ObjectSetInteger(0,name,OBJPROP_BGCOLOR,C'20,24,32');
   ObjectSetInteger(0,name,OBJPROP_BORDER_COLOR,C'70,76,92');
   ObjectSetInteger(0,name,OBJPROP_READONLY,readOnly);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,true);
   ObjectSetInteger(0,name,OBJPROP_SELECTED,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,name,OBJPROP_BACK,false);
   ObjectSetInteger(0,name,OBJPROP_ZORDER,60000);
   ObjectSetString(0,name,OBJPROP_FONT,RG_TV_FONT);
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,RG_TV_Sc(9));
   ObjectSetString(0,name,OBJPROP_TOOLTIP,"\n");

   if(ObjectGetString(0,name,OBJPROP_TEXT)!=text)
      ObjectSetString(0,name,OBJPROP_TEXT,text);
}

//====================================================
// Label fitting: a label must never stick out of the coloured zone.
//====================================================

// Pixels of one bar at the current chart scale (0..5 -> 1,2,4,8,16,32).
// Time (x) of the Preview zones of the last draw: zones move only up / down.
datetime g_RG_TV_PvT1=0;
datetime g_RG_TV_PvT2=0;

// While a Preview zone is dragged, keep its time coordinates fixed. Called
// on mouse moves with the left button down.
void RG_TV_PinPreviewZones()
{
   if(g_RG_TV_PvT1<=0 || g_RG_TV_PvT2<=0)
      return;

   string names[4];
   names[0]=RG_TV_PV_NS+"ZR";
   names[1]=RG_TV_PV_NS+"Z1";
   names[2]=RG_TV_PV_NS+"Z2";
   names[3]=RG_TV_PV_NS+"Z3";

   for(int i=0;i<4;i++)
   {
      if(ObjectFind(0,names[i])<0)
         continue;

      if(!(bool)ObjectGetInteger(0,names[i],OBJPROP_SELECTED))
         continue;

      if((datetime)ObjectGetInteger(0,names[i],OBJPROP_TIME,0)!=g_RG_TV_PvT1)
         ObjectSetInteger(0,names[i],OBJPROP_TIME,0,(long)g_RG_TV_PvT1);

      if((datetime)ObjectGetInteger(0,names[i],OBJPROP_TIME,1)!=g_RG_TV_PvT2)
         ObjectSetInteger(0,names[i],OBJPROP_TIME,1,(long)g_RG_TV_PvT2);
   }
}

int RG_TV_BarPx()
{
   int scale=(int)ChartGetInteger(0,CHART_SCALE);

   if(scale<0) scale=0;
   if(scale>5) scale=5;

   int px=1;

   for(int i=0;i<scale;i++)
      px*=2;

   return(px);
}

// Width available for a label inside the zone (the label starts one bar in).
int RG_TV_LabelMaxPx(int bars)
{
   int bp=RG_TV_BarPx();

   return(bars*bp-bp-8);
}

// Generous estimate of the width of a text (Times New Roman, label font).
int RG_TV_TextPx(string t)
{
   return((int)MathCeil(StringLen(t)*RG_TV_FONT_SIZE*0.8));
}

// First candidate that fits (candidates go from the most to the least
// detailed); the last one is used when nothing fits.
string RG_TV_Fit(int maxPx,string a,string b,string c,string d,string e)
{
   if(RG_TV_TextPx(a)<=maxPx) return(a);
   if(RG_TV_TextPx(b)<=maxPx) return(b);
   if(RG_TV_TextPx(c)<=maxPx) return(c);
   if(RG_TV_TextPx(d)<=maxPx) return(d);

   return(e);
}

// Label of a zone: two lines (details / volume share) centred in the zone.
// A zone too thin for two lines gets one centred line.
// mid = middle price of the zone, ppp = price per pixel.
void RG_TV_ZoneLabel(
   string ns,
   string key,
   datetime xc,
   double mid,
   double ppp,
   int zoneHeightPx,
   int maxPx,
   string l1a,string l1b,string l1c,string l1d,
   string l2a,string l2b,
   color c)
{
   string a=RG_TV_Fit(maxPx,l1a,l1b,l1c,l1d,l1d);
   string b="";

   if(l2a!="")
      b=RG_TV_Fit(maxPx,l2a,l2b,l2b,l2b,l2b);

   if(b!="" && zoneHeightPx>=44)
   {
      // Line centres 26 px apart so the two lines never touch.
      double off=13.0*ppp;

      RG_TV_EnsureText(ns+key,xc,mid+off,a,c,ANCHOR_CENTER,false);
      RG_TV_EnsureText(ns+key+"b",xc,mid-off,b,c,ANCHOR_CENTER,false);
      return;
   }

   string one=a;

   if(b!="")
   {
      string both=a+"  "+b;

      if(RG_TV_TextPx(both)<=maxPx)
         one=both;
      else
         one=b;
   }

   RG_TV_EnsureText(ns+key,xc,mid,one,c,ANCHOR_CENTER,false);
   RG_TV_DeleteObject(ns+key+"b");
}

//====================================================
// Preview width
//====================================================

// Bars that fit between the last bar and the right edge of the chart,
// limited to a compact Preview width.
int RG_TV_ZoneBars()
{
   if(!(bool)ChartGetInteger(0,CHART_SHIFT))
      return(RG_TV_PREVIEW_MIN_BARS);

   int chartW=(int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS);
   double shiftPct=ChartGetDouble(0,CHART_SHIFT_SIZE,0);
   int scale=(int)ChartGetInteger(0,CHART_SCALE);

   if(scale<0) scale=0;
   if(scale>5) scale=5;

   int spacing=1;

   for(int i=0;i<scale;i++)
      spacing*=2;

   int bars=((int)(chartW*shiftPct/100.0)-24)/spacing;

   if(bars<RG_TV_PREVIEW_MIN_BARS) bars=RG_TV_PREVIEW_MIN_BARS;
   if(bars>RG_TV_PREVIEW_MAX_BARS) bars=RG_TV_PREVIEW_MAX_BARS;

   return(bars);
}

//====================================================
// Geometry helpers
//====================================================

// Clamp a dragged TP (n = 1..3) between its neighbours so that
// BUY: Entry < TP1 < TP2 < TP3, SELL: Entry > TP1 > TP2 > TP3.
double RG_TV_ClampLevel(
   int side,
   double entry,
   double tp1,
   double tp2,
   double tp3,
   int n,
   double price)
{
   double t[3];
   t[0]=tp1;
   t[1]=tp2;
   t[2]=tp3;

   double gap=Point*RG_TV_MIN_GAP_POINTS;
   double prev=entry;
   double next=0.0;

   for(int i=0;i<n-1;i++)
      if(t[i]>0.0)
         prev=t[i];

   for(int j=n;j<3;j++)
      if(t[j]>0.0)
      {
         next=t[j];
         break;
      }

   if(side==OP_BUY)
   {
      if(next>0.0 && price>next-gap)
         price=next-gap;

      if(price<prev+gap)
         price=prev+gap;
   }
   else
   {
      if(next>0.0 && price<next+gap)
         price=next+gap;

      if(price>prev-gap)
         price=prev-gap;
   }

   return(NormalizeDouble(price,Digits));
}

double RG_TV_ClampSL(int side,double entry,double price)
{
   double gap=Point*RG_TV_MIN_GAP_POINTS;

   if(side==OP_BUY && price>entry-gap)
      price=entry-gap;

   if(side==OP_SELL && price<entry+gap)
      price=entry+gap;

   return(NormalizeDouble(price,Digits));
}

// Read the price of a dragged / edited HLINE handle.
bool RG_TV_ReadDraggedPrice(string objectName,double &price)
{
   price=0.0;

   if(ObjectFind(0,objectName)<0)
      return(false);

   price=ObjectGetDouble(0,objectName,OBJPROP_PRICE);

   if(price<=0.0)
      return(false);

   int digits=(int)MarketInfo(Symbol(),MODE_DIGITS);

   price=NormalizeDouble(price,digits);

   return(price>0.0);
}

// "HE","HS","H1".."H3","XC1".."XC3","CFG" ... after the namespace.
// Returns "" when the object does not belong to ns.
string RG_TV_KindOf(string objectName,string ns)
{
   if(StringFind(objectName,ns,0)!=0)
      return("");

   return(StringSubstr(objectName,StringLen(ns)));
}

// 1..3 for "H1".."H3" / "XC1".."XC3" / "L1".. / "T1"..; 0 otherwise.
int RG_TV_LevelOfKind(string kind,string head)
{
   int hl=StringLen(head);

   if(StringLen(kind)!=hl+1)
      return(0);

   if(StringSubstr(kind,0,hl)!=head)
      return(0);

   int n=(int)StringToInteger(StringSubstr(kind,hl,1));

   if(n<1 || n>3)
      return(0);

   return(n);
}


//====================================================
// PRE-TRADE PREVIEW
//
// Preview prices come exclusively from the Runtime snapshot
// (no live Ask/Bid, no RefreshRates). BUY / SELL creates one
// frozen preview; SET turns it into a live position (shown by the
// native MT4 trade levels); CANCEL removes it. This module never
// talks to the broker.
//====================================================

// Removes the Preview (the zones of open positions are not touched).
void RG_TV_DeleteTradeVisualization()
{
   RG_TV_DeleteNamespace(RG_TV_PV_NS);

   g_RG_TV_LastDirection=-1;
   g_RG_TV_PendingPreview=false;
   g_RG_TV_LastEntry=0.0;
   g_RG_TV_LastSL=0.0;
   g_RG_TV_LastTP=0.0;

   ChartRedraw();
}

// Removes the zones of open positions (EA removal).
void RG_TV_DeleteLiveZones()
{
   for(int i=ObjectsTotal()-1;i>=0;i--)
   {
      string name=ObjectName(i);

      if(StringFind(name,RG_TV_LV_NS,0)==0)
         ObjectDelete(0,name);
   }
}

string RG_TV_PreviewTitle(int direction,double entry,int digits)
{
   string side=(direction==OP_BUY ? "BUY" : "SELL");

   if(!g_RG_TV_PendingPreview)
      return(side);

   // Pending Preview: type is derived from the market price captured when
   // the Pending button was pressed (never from live ticks).
   int pendingType=RG_TV_GetPendingTypeFromSnapshot(direction,entry);

   if(pendingType==OP_BUYSTOP) return("BUY STOP");
   if(pendingType==OP_BUYLIMIT) return("BUY LIMIT");
   if(pendingType==OP_SELLSTOP) return("SELL STOP");
   if(pendingType==OP_SELLLIMIT) return("SELL LIMIT");

   return("PENDING");
}

void RG_TV_DrawPreview(int direction)
{
   double entry=RG_RuntimePreviewEntry();
   double sl=RG_RuntimePreviewSL();

   if(entry<=0.0)
      return;

   int digits=(int)MarketInfo(Symbol(),MODE_DIGITS);
   int per=PeriodSeconds();

   if(per<=0)
      per=60;

   datetime t0=iTime(Symbol(),0,0);

   if(t0<=0)
      return;

   bool tpSystem=RG_RuntimeUseTakeProfit();
   bool isBuy=(direction==OP_BUY);

   double tp[3];

   for(int i=0;i<3;i++)
      tp[i]=(tpSystem ? RG_RuntimePreviewTPn(i+1) : 0.0);

   // Money values use the ALLOWED LOT shown in the panel.
   double lots=0.0;

   if(sl>0.0)
      lots=RG_GUI_CalculateRiskLot(direction,entry,sl);

   if(lots<=0.0)
      lots=RG_RuntimeFixedLot();

   // Real split of the volume (lot step / minimum lot aware).
   RGTPPlan plan;
   RG_MTP_Reset(plan);

   for(int k=0;k<3;k++)
   {
      plan.price[k]=tp[k];
      plan.closePct[k]=RG_RuntimePreviewTPClose(k+1);
      plan.action[k]=RG_RuntimePreviewTPAction(k+1);
      plan.trail[k]=RG_RuntimePreviewTPTrail(k+1);
   }

   RG_MTP_ComputeEffective(plan,lots,lots,Symbol());

   // Initial R:R is always based on Stop Loss and TP1 (nearest TP).
   double rr=RG_MTP_RiskReward(entry,sl,tp[0]);

   color bg=(color)ChartGetInteger(0,CHART_COLOR_BACKGROUND);
   int bars=RG_TV_ZoneBars();

   datetime t1=t0;
   datetime t2=t0+per*bars;
   datetime xLabel=t1+per;

   g_RG_TV_PvT1=t1;
   g_RG_TV_PvT2=t2;

   string title=RG_TV_PreviewTitle(direction,entry,digits);

   int chartW=(int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS);
   int chartH=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,0);

   string sig=IntegerToString(direction)+"|"+DoubleToString(entry,8)+"|"+DoubleToString(sl,8)+"|"+
              IntegerToString((int)t0)+"|"+IntegerToString((int)bg)+"|"+IntegerToString(bars)+"|"+
              DoubleToString(lots,2)+"|"+title+"|"+IntegerToString(chartW)+"|"+IntegerToString(chartH)+"|"+
              DoubleToString(ChartGetDouble(0,CHART_PRICE_MAX,0),digits)+"|"+
              DoubleToString(ChartGetDouble(0,CHART_PRICE_MIN,0),digits);

   for(int s=0;s<3;s++)
      sig+="|"+DoubleToString(tp[s],8)+","+DoubleToString(plan.eff[s],1)+","+
           IntegerToString(plan.closePct[s]);

   string ns=RG_TV_PV_NS;

   if(RG_TV_SigGet(ns)==sig && ObjectFind(0,ns+"TE")>=0)
      return;

   color cTP=RG_TV_COLOR_TP;
   color cSL=RG_TV_COLOR_SL;
   color cEn=RG_TV_COLOR_ENTRY;
   color cText=RG_TV_ContrastColor(bg);

   double alphaTP[3];
   alphaTP[0]=RG_TV_TP1_ALPHA;
   alphaTP[1]=RG_TV_TP2_ALPHA;
   alphaTP[2]=RG_TV_TP3_ALPHA;

   //------------------------------------------------
   // Zones (the only visible objects: no lines)
   //------------------------------------------------
   for(int zi=0;zi<4;zi++)
   {
      g_RG_TV_ZP1[zi]=0.0;
      g_RG_TV_ZP2[zi]=0.0;
      g_RG_TV_ZC1[zi]=0;
      g_RG_TV_ZC2[zi]=0;
   }

   if(sl>0.0)
   {
      RG_TV_EnsureRect(ns+"ZR",t1,entry,t2,sl,RG_TV_Mix(bg,cSL,RG_TV_ZONE_ALPHA));
      g_RG_TV_ZP1[0]=entry;
      g_RG_TV_ZP2[0]=sl;
      g_RG_TV_ZC1[0]=0;
      g_RG_TV_ZC2[0]=-1;
   }
   else
      RG_TV_DeleteObject(ns+"ZR");

   double prev=entry;
   int prevCode=0;

   for(int z=0;z<3;z++)
   {
      string zk=IntegerToString(z+1);

      if(tp[z]<=0.0)
      {
         RG_TV_DeleteObject(ns+"Z"+zk);
         continue;
      }

      RG_TV_EnsureRect(ns+"Z"+zk,t1,prev,t2,tp[z],RG_TV_Mix(bg,cTP,alphaTP[z]));

      g_RG_TV_ZP1[z+1]=prev;
      g_RG_TV_ZP2[z+1]=tp[z];
      g_RG_TV_ZC1[z+1]=prevCode;
      g_RG_TV_ZC2[z+1]=z+1;

      prev=tp[z];
      prevCode=z+1;
   }

   // Lines of older builds are removed.
   RG_TV_DeleteObject(ns+"HE");
   RG_TV_DeleteObject(ns+"HS");
   RG_TV_DeleteObject(ns+"H1");
   RG_TV_DeleteObject(ns+"H2");
   RG_TV_DeleteObject(ns+"H3");

   //------------------------------------------------
   // Labels
   //   Entry: on the entry edge (left).
   //   SL / TP: two lines, centred in their coloured zone.
   //------------------------------------------------
   double pMaxC=ChartGetDouble(0,CHART_PRICE_MAX,0);
   double pMinC=ChartGetDouble(0,CHART_PRICE_MIN,0);
   double ppp=(chartH>0 ? (pMaxC-pMinC)/(double)chartH : 0.0);

   if(ppp<=0.0)
      ppp=Point;

   datetime xc=t1+(datetime)(per*bars/2);
   int zoneMaxPx=bars*RG_TV_BarPx()-8;

   int maxPx=RG_TV_LabelMaxPx(bars);
   string rrTxt=(tpSystem && rr>0.0 ? DoubleToString(rr,2) : "");

   string e1=title+"  "+DoubleToString(entry,digits);
   string e2=title+" "+DoubleToString(entry,digits);
   string e3=title;

   if(lots>0.0)
   {
      e1+="   Lot "+DoubleToString(lots,2);
      e2+="  "+DoubleToString(lots,2)+" lot";
      e3+=" "+DoubleToString(lots,2)+" lot";
   }

   if(rrTxt!="")
   {
      e1+="   R:R 1:"+rrTxt;
      e2+="  1:"+DoubleToString(rr,1);
   }

   string entryText=RG_TV_Fit(maxPx,e1,e2,e3,title,title);

   RG_TV_EnsureText(ns+"TE",xLabel,entry,entryText,cText,(isBuy ? ANCHOR_LEFT_LOWER : ANCHOR_LEFT_UPPER),false);

   if(sl>0.0)
   {
      double signedDist=(isBuy ? sl-entry : entry-sl);
      double slPips=RG_TV_PipsFromPriceDistance_V2(MathAbs(signedDist));
      double dppNow=RG_TV_DollarPerPoint(lots);

      string money="";

      if(dppNow>0.0 && Point>0.0)
         money="-$"+DoubleToString(MathAbs(signedDist)/Point*dppNow,2);

      string sa="SL  "+DoubleToString(sl,digits)+"   -"+DoubleToString(slPips,1)+" pips";
      string sb="SL "+DoubleToString(sl,digits)+" -"+DoubleToString(slPips,1)+"p";
      string sc="SL -"+DoubleToString(slPips,1)+"p";
      string sd="SL";
      string l2a=money;

      if(lots>0.0 && money!="")
         l2a=money+"   "+DoubleToString(lots,2)+" lot";

      int slH=(int)MathRound(MathAbs(sl-entry)/ppp);

      RG_TV_ZoneLabel(ns,"TS",xc,(entry+sl)/2.0,ppp,slH,zoneMaxPx,sa,sb,sc,sd,l2a,money,cSL);
   }
   else
   {
      RG_TV_DeleteObject(ns+"TS");
      RG_TV_DeleteObject(ns+"TSb");
   }

   double prevP=entry;

   for(int n=0;n<3;n++)
   {
      string k2=IntegerToString(n+1);

      if(tp[n]<=0.0)
      {
         RG_TV_DeleteObject(ns+"T"+k2);
         RG_TV_DeleteObject(ns+"T"+k2+"b");
         continue;
      }

      double dist=MathAbs(tp[n]-entry);
      double pips=RG_TV_PipsFromPriceDistance_V2(dist);
      double orderLots=NormalizeDouble(lots*plan.eff[n]/100.0,2);
      double dpp=RG_TV_DollarPerPoint(orderLots);

      string pipsTxt=DoubleToString(pips,1);
      string pr=DoubleToString(tp[n],digits);
      string moneyTp="";

      if(orderLots>0.0 && dpp>0.0 && Point>0.0)
         moneyTp="+$"+DoubleToString(dist/Point*dpp,2);

      string t1x="TP"+k2+"  "+pr+"   +"+pipsTxt+" pips";
      string t2x="TP"+k2+" "+pr+" +"+pipsTxt+"p";
      string t3x="TP"+k2+" +"+pipsTxt+"p";
      string t4x="TP"+k2+" +"+pipsTxt+"p";

      if(moneyTp!="")
      {
         t1x+="   "+moneyTp;
         t2x+=" "+moneyTp;
         t3x+=" "+moneyTp;
      }

      string v1="";
      string v2="";

      if(orderLots>0.0)
      {
         string shr="("+IntegerToString((int)MathRound(plan.eff[n]))+"%)";

         v1=DoubleToString(orderLots,2)+" lot "+shr;
         v2=DoubleToString(orderLots,2)+" "+shr;
      }
      else
      {
         // Too small to divide: its volume goes to a farther TP.
         v1="no order (volume too small)";
         v2="no order";
      }

      int zh=(int)MathRound(MathAbs(tp[n]-prevP)/ppp);

      RG_TV_ZoneLabel(ns,"T"+k2,xc,(prevP+tp[n])/2.0,ppp,zh,zoneMaxPx,t1x,t2x,t3x,t4x,v1,v2,cTP);

      prevP=tp[n];
   }

   RG_TV_SigSet(RG_TV_PV_NS,sig);
}

void RG_TV_ShowPreview(int direction)
{
   if(!RG_RuntimePreviewActive())
   {
      RG_TV_DeleteTradeVisualization();
      return;
   }

   if(direction!=OP_BUY &&
      direction!=OP_SELL)
   {
      RG_TV_DeleteTradeVisualization();
      return;
   }

   if(RG_RuntimePreviewEntry()<=0.0)
      return;

   string before=RG_TV_SigGet(RG_TV_PV_NS);

   RG_TV_DrawPreview(direction);

   g_RG_TV_LastDirection=direction;
   g_RG_TV_LastEntry=RG_RuntimePreviewEntry();
   g_RG_TV_LastSL=RG_RuntimePreviewSL();
   g_RG_TV_LastTP=RG_RuntimePreviewTP();

   if(RG_TV_SigGet(RG_TV_PV_NS)!=before)
      ChartRedraw();
}

//====================================================
// LIVE ZONES (open positions)
//
// After SET the Preview zones stay on the chart: one set of zones per open
// trade (a split group = one trade), built from the real orders (entry, SL,
// TP of each order). No entry tag; the floating profit / loss is written at
// the current price (updated all the time) and the outer corner of the SL / TP
// zones shows the profit / loss in $ and pips at that level.
// The zones are not selectable (the orders are changed with the MT4 lines).
//====================================================

#define RG_TV_LV_MAX 6

int      g_RG_TV_LvKey[RG_TV_LV_MAX];
int      g_RG_TV_LvDir[RG_TV_LV_MAX];
double   g_RG_TV_LvEntry[RG_TV_LV_MAX];
datetime g_RG_TV_LvOpen[RG_TV_LV_MAX];
double   g_RG_TV_LvSL[RG_TV_LV_MAX];
double   g_RG_TV_LvTP1[RG_TV_LV_MAX];
double   g_RG_TV_LvTP2[RG_TV_LV_MAX];
double   g_RG_TV_LvTP3[RG_TV_LV_MAX];
double   g_RG_TV_LvLots[RG_TV_LV_MAX];
double   g_RG_TV_LvLot1[RG_TV_LV_MAX];
double   g_RG_TV_LvLot2[RG_TV_LV_MAX];
double   g_RG_TV_LvLot3[RG_TV_LV_MAX];
double   g_RG_TV_LvProfit[RG_TV_LV_MAX];
int      g_RG_TV_LvOpenCnt[RG_TV_LV_MAX];
int      g_RG_TV_LvCount=0;

// TP levels / lots of parts that already closed (kept so their zones stay
// until the last part of the position is gone). One entry per group.
#define  RG_TV_CK_MAX 16
int      g_RG_TV_CkKey[RG_TV_CK_MAX];
int      g_RG_TV_CkCnt[RG_TV_CK_MAX];
double   g_RG_TV_CkTP[RG_TV_CK_MAX*3];
double   g_RG_TV_CkLot[RG_TV_CK_MAX*3];
int      g_RG_TV_CkN=0;

string   g_RG_TV_LvSig="";
uint     g_RG_TV_LvRedrawTick=0;

int RG_TV_LvSlot(int key)
{
   for(int i=0;i<g_RG_TV_LvCount;i++)
      if(g_RG_TV_LvKey[i]==key)
         return(i);

   if(g_RG_TV_LvCount>=RG_TV_LV_MAX)
      return(-1);

   int n=g_RG_TV_LvCount;

   g_RG_TV_LvCount++;

   g_RG_TV_LvKey[n]=key;
   g_RG_TV_LvDir[n]=-1;
   g_RG_TV_LvEntry[n]=0.0;
   g_RG_TV_LvOpen[n]=0;
   g_RG_TV_LvSL[n]=0.0;
   g_RG_TV_LvTP1[n]=0.0;
   g_RG_TV_LvTP2[n]=0.0;
   g_RG_TV_LvTP3[n]=0.0;
   g_RG_TV_LvLots[n]=0.0;
   g_RG_TV_LvLot1[n]=0.0;
   g_RG_TV_LvLot2[n]=0.0;
   g_RG_TV_LvLot3[n]=0.0;
   g_RG_TV_LvProfit[n]=0.0;
   g_RG_TV_LvOpenCnt[n]=0;

   return(n);
}

int RG_TV_CkFind(int key)
{
   for(int i=0;i<g_RG_TV_CkN;i++)
      if(g_RG_TV_CkKey[i]==key)
         return(i);

   return(-1);
}

// Reads the closed parts of group <key> from the account history.
void RG_TV_CkScanHistory(int key,int c)
{
   for(int k=0;k<3;k++)
   {
      g_RG_TV_CkTP[c*3+k]=0.0;
      g_RG_TV_CkLot[c*3+k]=0.0;
   }

   int total=OrdersHistoryTotal();
   int from=total-400;

   if(from<0)
      from=0;

   for(int i=total-1;i>=from;i--)
   {
      if(!OrderSelect(i,SELECT_BY_POS,MODE_HISTORY))
         continue;

      if(OrderSymbol()!=Symbol() || OrderMagicNumber()!=MagicNumber)
         continue;

      int type=OrderType();

      if(type!=OP_BUY && type!=OP_SELL)
         continue;

      int g=0;
      int lv=0;

      if(!RG_SplitParse(OrderComment(),g,lv) || g!=key)
         continue;

      double tpP=OrderTakeProfit();

      if(tpP<=0.0)
         continue;

      g_RG_TV_CkTP[c*3+(lv-1)]=tpP;
      g_RG_TV_CkLot[c*3+(lv-1)]+=OrderLots();
   }
}

// Parts that closed (TP reached) keep their zone and corner text until the
// last part of the position is closed.
void RG_TV_LvPersistTPs()
{
   for(int c=g_RG_TV_CkN-1;c>=0;c--)
   {
      bool alive=false;

      for(int s=0;s<g_RG_TV_LvCount;s++)
         if(g_RG_TV_LvKey[s]==g_RG_TV_CkKey[c])
            alive=true;

      if(alive)
         continue;

      int last=g_RG_TV_CkN-1;

      if(c!=last)
      {
         g_RG_TV_CkKey[c]=g_RG_TV_CkKey[last];
         g_RG_TV_CkCnt[c]=g_RG_TV_CkCnt[last];

         for(int k=0;k<3;k++)
         {
            g_RG_TV_CkTP[c*3+k]=g_RG_TV_CkTP[last*3+k];
            g_RG_TV_CkLot[c*3+k]=g_RG_TV_CkLot[last*3+k];
         }
      }

      g_RG_TV_CkN--;
   }

   for(int s=0;s<g_RG_TV_LvCount;s++)
   {
      int key=g_RG_TV_LvKey[s];

      if(key<=0)
         continue;

      int c=RG_TV_CkFind(key);
      bool scan=false;

      if(c<0)
      {
         if(g_RG_TV_CkN>=RG_TV_CK_MAX)
            continue;

         c=g_RG_TV_CkN;
         g_RG_TV_CkN++;
         g_RG_TV_CkKey[c]=key;
         scan=true;
      }
      else if(g_RG_TV_CkCnt[c]!=g_RG_TV_LvOpenCnt[s])
         scan=true;

      if(scan)
      {
         RG_TV_CkScanHistory(key,c);
         g_RG_TV_CkCnt[c]=g_RG_TV_LvOpenCnt[s];
      }

      if(g_RG_TV_LvTP1[s]<=0.0 && g_RG_TV_CkTP[c*3]>0.0)
      {
         g_RG_TV_LvTP1[s]=g_RG_TV_CkTP[c*3];
         g_RG_TV_LvLot1[s]=g_RG_TV_CkLot[c*3];
      }

      if(g_RG_TV_LvTP2[s]<=0.0 && g_RG_TV_CkTP[c*3+1]>0.0)
      {
         g_RG_TV_LvTP2[s]=g_RG_TV_CkTP[c*3+1];
         g_RG_TV_LvLot2[s]=g_RG_TV_CkLot[c*3+1];
      }

      if(g_RG_TV_LvTP3[s]<=0.0 && g_RG_TV_CkTP[c*3+2]>0.0)
      {
         g_RG_TV_LvTP3[s]=g_RG_TV_CkTP[c*3+2];
         g_RG_TV_LvLot3[s]=g_RG_TV_CkLot[c*3+2];
      }
   }
}

void RG_TV_LvCollect()
{
   g_RG_TV_LvCount=0;

   for(int i=0;i<OrdersTotal();i++)
   {
      if(!OrderSelect(i,SELECT_BY_POS,MODE_TRADES))
         continue;

      if(OrderSymbol()!=Symbol() || OrderMagicNumber()!=MagicNumber)
         continue;

      int type=OrderType();

      if(type!=OP_BUY && type!=OP_SELL)
         continue;

      int gid=0;
      int level=0;
      bool grouped=RG_SplitParse(OrderComment(),gid,level);
      int key=(grouped ? gid : -OrderTicket());
      int slot=RG_TV_LvSlot(key);

      if(slot<0)
         continue;

      // The nearest TP order is the first one seen as "level 1"; orders
      // without a group have a single TP -> level 1.
      if(!grouped)
         level=1;

      // The first (oldest) order defines entry / open time.
      if(g_RG_TV_LvEntry[slot]<=0.0 || OrderOpenTime()<g_RG_TV_LvOpen[slot])
      {
         g_RG_TV_LvEntry[slot]=OrderOpenPrice();
         g_RG_TV_LvOpen[slot]=OrderOpenTime();
         g_RG_TV_LvDir[slot]=type;
      }

      if(OrderStopLoss()>0.0)
         g_RG_TV_LvSL[slot]=OrderStopLoss();

      double tpP=OrderTakeProfit();

      if(tpP>0.0)
      {
         if(level==1) g_RG_TV_LvTP1[slot]=tpP;
         else if(level==2) g_RG_TV_LvTP2[slot]=tpP;
         else g_RG_TV_LvTP3[slot]=tpP;
      }

      g_RG_TV_LvLots[slot]+=OrderLots();
      g_RG_TV_LvOpenCnt[slot]++;

      if(level==1) g_RG_TV_LvLot1[slot]+=OrderLots();
      else if(level==2) g_RG_TV_LvLot2[slot]+=OrderLots();
      else g_RG_TV_LvLot3[slot]+=OrderLots();
      g_RG_TV_LvProfit[slot]+=OrderProfit()+OrderSwap()+OrderCommission();
   }

   RG_TV_LvPersistTPs();
}

void RG_TV_LvZone(string name,datetime t1,double p1,datetime t2,double p2,color c)
{
   RG_TV_EnsureRect(name,t1,p1,t2,p2,c);

   // Information only: not selectable, never in the way of the chart.
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_SELECTED,false);
}

// Profit / loss text in the outer corner of a zone (same style as the
// floating P/L): "+$25.00   +50.0 pips" (SL: "-$10.00   -20.0 pips").
void RG_TV_LvCorner(
   string name,
   datetime xr,
   double entry,
   double level,
   double lots,
   bool isBuy,
   bool isTP,
   int maxPx)
{
   double dist=(isBuy ? level-entry : entry-level);
   double pips=RG_TV_PipsFromPriceDistance_V2(MathAbs(dist));
   double money=RG_TV_DollarPerPoint(lots)*(MathAbs(dist)/Point);

   if(dist<0.0)
   {
      pips=-pips;
      money=-money;
   }

   string sign=(money>=0.0 ? "+" : "-");
   string m=sign+"$"+DoubleToString(MathAbs(money),2);
   string a=m+"   "+(pips>=0.0 ? "+" : "")+DoubleToString(pips,1)+" pips";
   string b=m+" "+(pips>=0.0 ? "+" : "")+DoubleToString(pips,1)+"p";

   string text=RG_TV_Fit(maxPx,a,b,m,m,m);

   // Text sits INSIDE the zone, against its outer edge. A stop moved into
   // profit (BE / trailing) shows the locked profit in the TP colour, on the
   // entry side of its level.
   int anchor=(((dist>=0.0)==isBuy) ? ANCHOR_RIGHT_UPPER : ANCHOR_RIGHT_LOWER);

   RG_TV_EnsureText(name,xr,level,text,(dist<0.0 ? RG_TV_COLOR_SL : RG_TV_COLOR_TP),anchor,false);
}

void RG_TV_LvDrawOne(int slot,string ns,datetime t0,int per,int bars,color bg,int chartPxW)
{
   int digits=(int)MarketInfo(Symbol(),MODE_DIGITS);
   bool isBuy=(g_RG_TV_LvDir[slot]==OP_BUY);
   double entry=g_RG_TV_LvEntry[slot];
   double sl=g_RG_TV_LvSL[slot];

   double tp[3];
   tp[0]=g_RG_TV_LvTP1[slot];
   tp[1]=g_RG_TV_LvTP2[slot];
   tp[2]=g_RG_TV_LvTP3[slot];

   datetime t1=g_RG_TV_LvOpen[slot];
   datetime t2=t0+per*bars;

   if(t1>=t2)
      t1=t0;

   color cTP=RG_TV_COLOR_TP;
   color cSL=RG_TV_COLOR_SL;

   double alphaTP[3];
   alphaTP[0]=RG_TV_TP1_ALPHA;
   alphaTP[1]=RG_TV_TP2_ALPHA;
   alphaTP[2]=RG_TV_TP3_ALPHA;

   // Risk zone only while the stop is still on the losing side.
   bool slLoss=(sl>0.0 && (isBuy ? sl<entry : sl>entry));

   if(slLoss)
      RG_TV_LvZone(ns+"ZR",t1,entry,t2,sl,RG_TV_Mix(bg,cSL,RG_TV_ZONE_ALPHA));
   else
      RG_TV_DeleteObject(ns+"ZR");

   double prev=entry;

   for(int z=0;z<3;z++)
   {
      string zk=IntegerToString(z+1);

      if(tp[z]<=0.0)
      {
         RG_TV_DeleteObject(ns+"Z"+zk);
         continue;
      }

      RG_TV_LvZone(ns+"Z"+zk,t1,prev,t2,tp[z],RG_TV_Mix(bg,cTP,alphaTP[z]));
      prev=tp[z];
   }

   // No entry tag (type / lot are not shown). In the outer corner of the
   // SL zone and of every TP zone: profit / loss in $ and pips if that
   // level is reached (lots of the order(s) that close there).
   RG_TV_DeleteObject(ns+"TE");

   datetime xr=t0+(datetime)(per*(bars-1));
   int cornerPx=(bars*RG_TV_BarPx())/2-8;

   // SL text: risk while the stop is on the losing side, locked profit once
   // BE / trailing moved it beyond the entry.
   if(sl>0.0)
      RG_TV_LvCorner(ns+"CS",xr,entry,sl,g_RG_TV_LvLots[slot],isBuy,false,cornerPx);
   else
      RG_TV_DeleteObject(ns+"CS");

   double tl[3];
   tl[0]=g_RG_TV_LvLot1[slot];
   tl[1]=g_RG_TV_LvLot2[slot];
   tl[2]=g_RG_TV_LvLot3[slot];

   for(int c=0;c<3;c++)
   {
      string ck=IntegerToString(c+1);

      if(tp[c]>0.0 && tl[c]>0.0)
         RG_TV_LvCorner(ns+"C"+ck,xr,entry,tp[c],tl[c],isBuy,true,cornerPx);
      else
         RG_TV_DeleteObject(ns+"C"+ck);
   }
}

// Floating profit / loss at the current price (updated on every call).
void RG_TV_LvDrawProfit(int slot,string ns,datetime t0,int per,int bars,color bg)
{
   bool isBuy=(g_RG_TV_LvDir[slot]==OP_BUY);
   double entry=g_RG_TV_LvEntry[slot];
   double price=(isBuy ? MarketInfo(Symbol(),MODE_BID) : MarketInfo(Symbol(),MODE_ASK));
   double profit=g_RG_TV_LvProfit[slot];

   if(price<=0.0)
      return;

   double dist=(isBuy ? price-entry : entry-price);
   double pips=RG_TV_PipsFromPriceDistance_V2(MathAbs(dist));

   if(dist<0.0)
      pips=-pips;

   string sign=(profit>=0.0 ? "+" : "-");
   string money=sign+"$"+DoubleToString(MathAbs(profit),2);

   string a=money+"   "+(pips>=0.0 ? "+" : "")+DoubleToString(pips,1)+" pips";
   string b=money+" "+(pips>=0.0 ? "+" : "")+DoubleToString(pips,1)+"p";

   int maxPx=(bars*RG_TV_BarPx())/2-8;
   string text=RG_TV_Fit(maxPx,a,b,money,money,money);

   color c=(profit>=0.0 ? RG_TV_COLOR_TP : RG_TV_COLOR_SL);
   datetime xr=t0+(datetime)(per*(bars-1));

   RG_TV_EnsureText(ns+"PL",xr,price,text,c,ANCHOR_RIGHT,false);
}

// True when a zone that should exist was removed from the chart.
bool RG_TV_LvZonesMissing(int slot,string ns)
{
   bool isBuy=(g_RG_TV_LvDir[slot]==OP_BUY);
   double entry=g_RG_TV_LvEntry[slot];
   double sl=g_RG_TV_LvSL[slot];

   if(sl>0.0 && (isBuy ? sl<entry : sl>entry) && ObjectFind(0,ns+"ZR")<0)
      return(true);

   if(g_RG_TV_LvTP1[slot]>0.0 && ObjectFind(0,ns+"Z1")<0) return(true);
   if(g_RG_TV_LvTP2[slot]>0.0 && ObjectFind(0,ns+"Z2")<0) return(true);
   if(g_RG_TV_LvTP3[slot]>0.0 && ObjectFind(0,ns+"Z3")<0) return(true);

   return(false);
}

void RG_TV_RemoveStaleLive()
{
   for(int i=ObjectsTotal()-1;i>=0;i--)
   {
      string name=ObjectName(i);

      if(StringFind(name,RG_TV_LV_NS,0)!=0)
         continue;

      string rest=StringSubstr(name,StringLen(RG_TV_LV_NS));
      int u=StringFind(rest,"_",0);

      if(u<=0)
      {
         ObjectDelete(0,name);
         continue;
      }

      int key=(int)StringToInteger(StringSubstr(rest,0,u));
      bool alive=false;

      for(int k=0;k<g_RG_TV_LvCount;k++)
         if(MathAbs(g_RG_TV_LvKey[k])==key)
            alive=true;

      if(!alive)
         ObjectDelete(0,name);
   }
}

// Live zones on/off (panel button). Stored per account; default ON.
bool g_RG_TV_LvWasShown=true;

string RG_TV_LiveZonesKey()
{
   return("RG_LVZONES_"+IntegerToString(AccountNumber()));
}

bool RG_TV_LiveZonesEnabled()
{
   string k=RG_TV_LiveZonesKey();

   if(!GlobalVariableCheck(k))
      return(true);

   return(GlobalVariableGet(k)>0.5);
}

void RG_TV_SetLiveZonesEnabled(bool on)
{
   GlobalVariableSet(RG_TV_LiveZonesKey(),(on ? 1.0 : 0.0));
}

// Per-position zones on/off. Key = group id, or -ticket for a single order.
int RG_TV_LvKeyForTicket(int ticket)
{
   if(!OrderSelect(ticket,SELECT_BY_TICKET))
      return(0);

   int gid=0;
   int level=0;

   if(RG_SplitParse(OrderComment(),gid,level))
      return(gid);

   return(-ticket);
}

string RG_TV_LvPosKey(int key)
{
   return("RG_LVZOFF_"+IntegerToString(AccountNumber())+"_"+IntegerToString(key));
}

bool RG_TV_LvPosEnabled(int key)
{
   if(key==0)
      return(true);

   return(!GlobalVariableCheck(RG_TV_LvPosKey(key)));
}

void RG_TV_LvSetPosEnabled(int key,bool on)
{
   if(key==0)
      return;

   if(on)
      GlobalVariableDel(RG_TV_LvPosKey(key));
   else
      GlobalVariableSet(RG_TV_LvPosKey(key),1.0);
}

void RG_TV_LvHideOne(string ns)
{
   RG_TV_DeleteObject(ns+"ZR");
   RG_TV_DeleteObject(ns+"Z1");
   RG_TV_DeleteObject(ns+"Z2");
   RG_TV_DeleteObject(ns+"Z3");
   RG_TV_DeleteObject(ns+"CS");
   RG_TV_DeleteObject(ns+"C1");
   RG_TV_DeleteObject(ns+"C2");
   RG_TV_DeleteObject(ns+"C3");
   RG_TV_DeleteObject(ns+"TE");
   RG_TV_DeleteObject(ns+"PL");
}

void RG_ProcessLiveZones()
{
   // OFF: remove the zones once, then do nothing until it is turned ON again.
   if(!RG_TV_LiveZonesEnabled())
   {
      if(g_RG_TV_LvWasShown)
      {
         RG_TV_DeleteLiveZones();
         g_RG_TV_LvSig="";
         g_RG_TV_LvWasShown=false;
         ChartRedraw();
      }

      return;
   }

   g_RG_TV_LvWasShown=true;

   RG_TV_LvCollect();
   RG_TV_RemoveStaleLive();

   if(g_RG_TV_LvCount<=0)
   {
      g_RG_TV_LvSig="";
      return;
   }

   int per=PeriodSeconds();

   if(per<=0)
      per=60;

   datetime t0=iTime(Symbol(),0,0);

   if(t0<=0)
      return;

   int bars=RG_TV_ZoneBars();
   color bg=(color)ChartGetInteger(0,CHART_COLOR_BACKGROUND);
   int chartW=(int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS);

   string sig=IntegerToString((int)t0)+"|"+IntegerToString((int)bg)+"|"+IntegerToString(bars)+"|"+
              IntegerToString(chartW)+"|"+IntegerToString((int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,0))+"|"+
              DoubleToString(ChartGetDouble(0,CHART_PRICE_MAX,0),8)+"|"+
              DoubleToString(ChartGetDouble(0,CHART_PRICE_MIN,0),8);

   for(int i=0;i<g_RG_TV_LvCount;i++)
      sig+="#"+IntegerToString(g_RG_TV_LvKey[i])+","+DoubleToString(g_RG_TV_LvEntry[i],8)+","+
           DoubleToString(g_RG_TV_LvSL[i],8)+","+DoubleToString(g_RG_TV_LvTP1[i],8)+","+
           DoubleToString(g_RG_TV_LvTP2[i],8)+","+DoubleToString(g_RG_TV_LvTP3[i],8)+","+
           DoubleToString(g_RG_TV_LvLots[i],2)+","+DoubleToString(g_RG_TV_LvLot1[i],2)+","+
           DoubleToString(g_RG_TV_LvLot2[i],2)+","+DoubleToString(g_RG_TV_LvLot3[i],2);

   bool zonesChanged=(sig!=g_RG_TV_LvSig);
   bool changed=zonesChanged;

   for(int s=0;s<g_RG_TV_LvCount;s++)
   {
      string ns=RG_TV_LV_NS+IntegerToString(MathAbs(g_RG_TV_LvKey[s]))+"_";

      // This position's zones are switched off (Z button of its row).
      if(!RG_TV_LvPosEnabled(g_RG_TV_LvKey[s]))
      {
         RG_TV_LvHideOne(ns);
         continue;
      }

      // Zones are rebuilt when their data changed or an object vanished.
      if(zonesChanged || RG_TV_LvZonesMissing(s,ns))
      {
         RG_TV_LvDrawOne(s,ns,t0,per,bars,bg,chartW);
         changed=true;
      }

      RG_TV_LvDrawProfit(s,ns,t0,per,bars,bg);
   }

   g_RG_TV_LvSig=sig;

   // Redraw at most 4x per second (profit text follows every tick).
   uint nowTick=GetTickCount();

   if(changed || nowTick-g_RG_TV_LvRedrawTick>=250)
   {
      g_RG_TV_LvRedrawTick=nowTick;
      ChartRedraw();
   }
}

// Tick / timer compatibility
void RG_ProcessTradeVisualization()
{
   RG_ProcessLiveZones();

   if(!RG_RuntimePreviewActive())
   {
      if(g_RG_TV_LastDirection!=-1)
         RG_TV_DeleteTradeVisualization();

      return;
   }

   int direction=RG_RuntimePreviewDirection();

   if(direction!=OP_BUY &&
      direction!=OP_SELL)
   {
      RG_TV_DeleteTradeVisualization();
      return;
   }

   RG_TV_ShowPreview(direction);
}

void RG_TV_RedrawPreview()
{
   RG_TV_SigClear(RG_TV_PV_NS);

   if(RG_RuntimePreviewActive())
      RG_TV_ShowPreview(RG_RuntimePreviewDirection());
}

//====================================================
// PREVIEW: set prices (drag, typing in a tag, Properties dialog)
//
//  * Entry, SL and every TP are independent.
//  * TP levels are clamped between their neighbours
//    (Entry < TP1 < TP2 < TP3 for BUY, mirrored for SELL).
//  * No broker order is touched.
//====================================================

void RG_TV_PreviewSetEntry(int direction,double price)
{
   double sl=RG_RuntimePreviewSL();
   double tp1=RG_RuntimePreviewTPn(1);
   double tp2=RG_RuntimePreviewTPn(2);
   double tp3=RG_RuntimePreviewTPn(3);

   double gap=Point*RG_TV_MIN_GAP_POINTS;
   double firstTP=0.0;

   if(tp1>0.0) firstTP=tp1;
   else if(tp2>0.0) firstTP=tp2;
   else if(tp3>0.0) firstTP=tp3;

   if(direction==OP_BUY)
   {
      if(sl>0.0 && price<sl+gap)
         price=sl+gap;

      if(firstTP>0.0 && price>firstTP-gap)
         price=firstTP-gap;
   }
   else
   {
      if(sl>0.0 && price>sl-gap)
         price=sl-gap;

      if(firstTP>0.0 && price<firstTP+gap)
         price=firstTP+gap;
   }

   RG_RuntimeSetPreviewPrices(NormalizeDouble(price,Digits),sl,tp1);
}

void RG_TV_PreviewSetSL(int direction,double price)
{
   double entry=RG_RuntimePreviewEntry();

   price=RG_TV_ClampSL(direction,entry,price);

   RG_RuntimeSetPreviewPrices(entry,price,RG_RuntimePreviewTPn(1));
}

void RG_TV_PreviewSetTP(int direction,int n,double price)
{
   double entry=RG_RuntimePreviewEntry();

   price=RG_TV_ClampLevel(
      direction,
      entry,
      RG_RuntimePreviewTPn(1),
      RG_RuntimePreviewTPn(2),
      RG_RuntimePreviewTPn(3),
      n,
      price
   );

   RG_RuntimeSetPreviewTPn(n,price);

   RG_RuntimeSetPreviewPrices(
      entry,
      RG_RuntimePreviewSL(),
      RG_RuntimePreviewTPn(1)
   );
}

// Drag of a zone corner. The zone rectangles carry the prices; the corner
// that moved tells which price changed (see g_RG_TV_ZC1/ZC2).
bool RG_TV_HandlePreviewDrag(string objectName)
{
   if(!RG_RuntimePreviewActive())
      return(false);

   int direction=RG_RuntimePreviewDirection();

   if(direction!=OP_BUY &&
      direction!=OP_SELL)
      return(false);

   string kind=RG_TV_KindOf(objectName,RG_TV_PV_NS);

   if(kind=="")
      return(false);

   int zi=-1;

   if(kind=="ZR")
      zi=0;
   else
      zi=RG_TV_LevelOfKind(kind,"Z");

   if(zi<0)
      return(false);

   if(ObjectFind(0,objectName)<0 || g_RG_TV_ZP1[zi]<=0.0)
   {
      RG_TV_RedrawPreview();
      return(true);
   }

   double n1=ObjectGetDouble(0,objectName,OBJPROP_PRICE,0);
   double n2=ObjectGetDouble(0,objectName,OBJPROP_PRICE,1);

   double eps=Point/2.0;
   double d1=MathAbs(n1-g_RG_TV_ZP1[zi]);
   double d2=MathAbs(n2-g_RG_TV_ZP2[zi]);

   int code=0;
   double price=0.0;
   bool changed=false;

   if(d1>eps && d2>eps && MathAbs(d1-d2)<=eps*2.0)
   {
      // Whole zone dragged sideways / up / down: not allowed, snap back.
      changed=false;
   }
   else if(d1>eps || d2>eps)
   {
      if(d1>=d2)
      {
         code=g_RG_TV_ZC1[zi];
         price=NormalizeDouble(n1,Digits);
      }
      else
      {
         code=g_RG_TV_ZC2[zi];
         price=NormalizeDouble(n2,Digits);
      }

      changed=true;
   }

   if(changed)
   {
      if(code==0)
         RG_TV_PreviewSetEntry(direction,price);
      else if(code<0)
         RG_TV_PreviewSetSL(direction,price);
      else
         RG_TV_PreviewSetTP(direction,code,price);
   }

   RG_TV_RedrawPreview();

   return(true);
}

// User pressed Delete on a preview object.
//   TP zone -> that TP is removed (remaining levels renumber).
//   Entry / SL zone / other objects -> restored.
bool RG_TV_HandlePreviewDelete(string objectName)
{
   if(!RG_RuntimePreviewActive())
      return(false);

   string kind=RG_TV_KindOf(objectName,RG_TV_PV_NS);

   if(kind=="")
      return(false);

   // Object exists again: this was our own delete + redraw.
   if(ObjectFind(0,objectName)>=0)
      return(true);

   int n=RG_TV_LevelOfKind(kind,"Z");

   if(n>0 && RG_RuntimePreviewTPn(n)>0.0)
   {
      RG_RuntimeSetPreviewTPn(n,0.0);
      RG_RuntimePreviewCompactTPs();
   }

   RG_TV_RedrawPreview();

   return(true);
}


#endif
