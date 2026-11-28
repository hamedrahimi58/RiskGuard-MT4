#property strict
#property copyright   "HAMI"
#property version     "1.00"
#property description "HAMI - risk management and trade panel"
#property description "Version 1.00 - Beta (final)"

// Header logo (24-bit BMP, drawn on the header colour). Embedded in the EX4,
// so no external file is needed. Source BMPs live in MQL4\\Include\\HAMI.
#resource "\\Include\\HAMI\\HAMI_logo_36.bmp"
#resource "\\Include\\HAMI\\HAMI_logo_44.bmp"
#resource "\\Include\\HAMI\\HAMI_logo_52.bmp"
#resource "\\Include\\HAMI\\HAMI_logo_64.bmp"

// Temporarily suppress MT4 chart shortcuts for a Backspace key press only.
bool g_RG_BackspaceKeyboardRestorePending=false;

// Candle timer display: set false to hide the countdown from the chart.
input bool RG_EnableCandleTimer = true;
input color RG_CandleTimerColor = clrWhite;

//====================================================
// RiskGuard MT4
// Main Expert Advisor
// Stage 3: Multi-Symbol Positions
// News: Today Only / Server Time
//
// PRE-TRADE FLOW
//
// 1) EA starts with NO synthetic preview.
// 2) BUY / SELL creates one frozen preview.
// 3) Entry / SL / TP can be edited before SET.
// 4) SET sends the selected market order.
// 5) Preview is deleted after successful SET.
// 6) CANCEL removes preview without trading.
// 7) Native MT4 Entry / SL / TP remain the live controls.
//====================================================

#include <RG_Settings.mqh>
#include <RG_Runtime.mqh>

#include <Trade/RG_Broker.mqh>
#include <Trade/RG_PositionSizer.mqh>
#include <Trade/RG_PositionManager.mqh>
#include <Trade/RG_PositionCloser.mqh>
#include <Trade/RG_Trade.mqh>

#include <Trade/RG_RiskFree.mqh>
#include <Trade/RG_Trailing.mqh>
#include <Trade/RG_SplitManager.mqh>
#include <Trade/RG_TakeProfit.mqh>
#include <Trade/RG_MultiTP.mqh>

#include <RG_Journal.mqh>
#include <RG_GUI.mqh>
#include <RG_License.mqh>
#include <GUI/RG_TrailingSetup.mqh>
#include <GUI/RG_TradeVisualization.mqh>

//====================================================
// Chart state owned by the EA while it is attached
//====================================================

bool   g_RG_OriginalChartShift=false;
double g_RG_OriginalShiftSize=0.0;
bool   g_RG_ChartStateCaptured=false;

//====================================================
// Stage 4A pending UI state
//====================================================

bool g_RG_PendingPreview=false;

string RG_MainPreviewGVPrefix()
{
   return("RiskGuard.MainPreview."+IntegerToString((int)ChartID())+"."+Symbol()+".");
}

void RG_SaveMainPreviewState()
{
   if(!RG_RuntimePreviewActive())
      return;

   string p=RG_MainPreviewGVPrefix();
   GlobalVariableSet(p+"pending",g_RG_PendingPreview?1.0:0.0);
   GlobalVariableSet(p+"bid",RG_TV_PendingBidSnapshot());
   GlobalVariableSet(p+"ask",RG_TV_PendingAskSnapshot());
}

void RG_RestoreMainPreviewState()
{
   string p=RG_MainPreviewGVPrefix();
   if(!GlobalVariableCheck(p+"pending"))
      return;

   g_RG_PendingPreview=(GlobalVariableGet(p+"pending")>0.5);

   if(GlobalVariableCheck(p+"bid") && GlobalVariableCheck(p+"ask"))
      RG_TV_SetPendingMarketSnapshot(GlobalVariableGet(p+"bid"),GlobalVariableGet(p+"ask"));

   RG_TV_SetPendingPreview(g_RG_PendingPreview);
}

void RG_ClearMainPreviewState()
{
   string p=RG_MainPreviewGVPrefix();
   GlobalVariableDel(p+"pending");
   GlobalVariableDel(p+"bid");
   GlobalVariableDel(p+"ask");
}
int  g_RG_PendingDirection=-1;

//====================================================
// STAGE 4A - PENDING ORDER ENGINE
//
// This layer is intentionally independent from GUI/Preview.
// Pending order identity is determined by order type + symbol.
// All broker constraints are read from the target symbol.
// Stage 4A does NOT alter the existing market-order flow.
//====================================================

bool RG_PendingTypeValid(int pendingType)
{
   return(
      pendingType==OP_BUYSTOP  ||
      pendingType==OP_BUYLIMIT ||
      pendingType==OP_SELLSTOP ||
      pendingType==OP_SELLLIMIT
   );
}

// Validate the requested pending entry against the target symbol.
bool RG_ValidatePendingEntry(
   string symbol,
   int pendingType,
   double entryPrice)
{
   if(symbol=="")
      return(false);

   if(!RG_PendingTypeValid(pendingType))
      return(false);

   double bid=MarketInfo(symbol,MODE_BID);
   double ask=MarketInfo(symbol,MODE_ASK);

   int digits=(int)MarketInfo(symbol,MODE_DIGITS);
   double point=MarketInfo(symbol,MODE_POINT);

   int stopLevelPoints=(int)MarketInfo(symbol,MODE_STOPLEVEL);
   int freezeLevelPoints=(int)MarketInfo(symbol,MODE_FREEZELEVEL);

   if(bid<=0.0 || ask<=0.0 || point<=0.0)
      return(false);

   entryPrice=NormalizeDouble(entryPrice,digits);

   double minimumDistance=
      MathMax(stopLevelPoints,freezeLevelPoints)*
      point;

   if(pendingType==OP_BUYSTOP)
   {
      if(entryPrice<=ask)
         return(false);

      if((entryPrice-ask)<minimumDistance)
         return(false);
   }

   if(pendingType==OP_BUYLIMIT)
   {
      if(entryPrice>=ask)
         return(false);

      if((ask-entryPrice)<minimumDistance)
         return(false);
   }

   if(pendingType==OP_SELLSTOP)
   {
      if(entryPrice>=bid)
         return(false);

      if((bid-entryPrice)<minimumDistance)
         return(false);
   }

   if(pendingType==OP_SELLLIMIT)
   {
      if(entryPrice<=bid)
         return(false);

      if((entryPrice-bid)<minimumDistance)
         return(false);
   }

   return(true);
}

// Validate SL/TP against the pending entry and target symbol.
// Zero means "not set".
bool RG_ValidatePendingStops(
   string symbol,
   int pendingType,
   double entryPrice,
   double sl,
   double tp)
{
   if(symbol=="")
      return(false);

   if(!RG_PendingTypeValid(pendingType))
      return(false);

   int digits=(int)MarketInfo(symbol,MODE_DIGITS);
   double point=MarketInfo(symbol,MODE_POINT);

   if(point<=0.0)
      return(false);

   entryPrice=NormalizeDouble(entryPrice,digits);
   sl=NormalizeDouble(sl,digits);
   tp=NormalizeDouble(tp,digits);

   bool isBuy=
      (pendingType==OP_BUYSTOP ||
       pendingType==OP_BUYLIMIT);

   if(isBuy)
   {
      if(sl>0.0 && sl>=entryPrice)
         return(false);

      if(tp>0.0 && tp<=entryPrice)
         return(false);
   }
   else
   {
      if(sl>0.0 && sl<=entryPrice)
         return(false);

      if(tp>0.0 && tp>=entryPrice)
         return(false);
   }

   return(true);
}

// Validate the complete Stage 4A pending request.
bool RG_ValidatePendingRequest(
   string symbol,
   int pendingType,
   double lots,
   double entryPrice,
   double sl,
   double tp)
{
   if(!RG_PendingTypeValid(pendingType))
      return(false);

   if(symbol=="")
      return(false);

   if(lots<=0.0)
      return(false);

   double minLot=
      MarketInfo(symbol,MODE_MINLOT);

   double maxLot=
      MarketInfo(symbol,MODE_MAXLOT);

   double lotStep=
      MarketInfo(symbol,MODE_LOTSTEP);

   if(minLot<=0.0 ||
      maxLot<=0.0 ||
      lotStep<=0.0)
      return(false);

   if(lots<minLot-0.00000001 ||
      lots>maxLot+0.00000001)
      return(false);

   double lotUnits=
      lots/lotStep;

   if(MathAbs(lotUnits-MathRound(lotUnits))>0.000001)
      return(false);

   if(!RG_ValidatePendingEntry(
      symbol,
      pendingType,
      entryPrice))
      return(false);

   if(!RG_ValidatePendingStops(
      symbol,
      pendingType,
      entryPrice,
      sl,
      tp))
      return(false);

   return(true);
}

// Stage 4A native pending sender.
// GUI/Preview/Risk calculations will call this in later sub-stages.
int RG_SendPendingOrder(
   string symbol,
   int pendingType,
   double lots,
   double entryPrice,
   double sl,
   double tp,
   string comment)
{
   if(!RG_ValidatePendingRequest(
      symbol,
      pendingType,
      lots,
      entryPrice,
      sl,
      tp))
   {
      Print(
         "HAMI Pending validation failed. Symbol=",
         symbol,
         " Type=",
         pendingType
      );

      return(-1);
   }

   int digits=(int)MarketInfo(symbol,MODE_DIGITS);

   double price=
      NormalizeDouble(entryPrice,digits);

   double stopLoss=
      (sl>0.0 ?
       NormalizeDouble(sl,digits) :
       0.0);

   double takeProfit=
      (tp>0.0 ?
       NormalizeDouble(tp,digits) :
       0.0);

   ResetLastError();

   int ticket=OrderSend(
      symbol,
      pendingType,
      lots,
      price,
      0,
      stopLoss,
      takeProfit,
      comment,
      MagicNumber,
      0,
      clrNONE
   );

   if(ticket<0)
   {
      int error=GetLastError();

      Print(
         "HAMI Pending OrderSend failed. ",
         "Symbol=",symbol,
         " Type=",pendingType,
         " Lots=",DoubleToString(lots,2),
         " Entry=",DoubleToString(price,digits),
         " SL=",DoubleToString(stopLoss,digits),
         " TP=",DoubleToString(takeProfit,digits),
         " Error=",error
      );

      return(-1);
   }

   Print(
      "HAMI Pending order opened. ",
      "Ticket=",ticket,
      " Symbol=",symbol,
      " Type=",pendingType
   );

   return(ticket);
}

// SET of a pending order with TP1 / TP2 / TP3: one pending order per TP
// (see RG_SplitCore.mqh). Returns the first ticket, or -1.
int RG_SendPendingSplit(int pendingType,double lot,double entry,double sl)
{
   g_RG_SplitLastTotal=0.0;

   int n=RG_SplitAllocate(lot,Symbol());

   if(n<=0)
      return(RG_SendPendingOrder(Symbol(),pendingType,lot,entry,sl,0.0,"HAMI Pending"));

   if(n==1)
      return(RG_SendPendingOrder(Symbol(),pendingType,lot,entry,sl,g_RG_SplitTP[0],"HAMI Pending"));

   int gid=RG_SplitNewGroupId();

   int    count=n;
   int    levels[3];
   double lots[3];
   double tps[3];

   for(int c=0;c<count;c++)
   {
      levels[c]=g_RG_SplitLevel[c];
      lots[c]=g_RG_SplitLots[c];
      tps[c]=g_RG_SplitTP[c];
   }

   int first=-1;

   for(int i=0;i<count;i++)
   {
      int t=RG_SendPendingOrder(
               Symbol(),
               pendingType,
               lots[i],
               entry,
               sl,
               tps[i],
               RG_SplitComment(gid,levels[i])
            );

      if(t>0 && first<0)
         first=t;

      if(t>0)
      {
         g_RG_SplitLastTotal+=lots[i];

         // HAMI10zF: remember the group of this ticket (survives a partial close).
         RG_SplitRegSet(t,gid,levels[i]);
      }
   }

   return(first);
}

//====================================================
// Stage 4A Pending UI helpers
//====================================================

void RG_ClearPendingMode()
{
   g_RG_PendingPreview=false;
   g_RG_PendingDirection=-1;
}

int RG_DetectPendingType(int direction,double entry)
{
   if(direction!=OP_BUY && direction!=OP_SELL)
      return(-1);

   double bid=MarketInfo(Symbol(),MODE_BID);
   double ask=MarketInfo(Symbol(),MODE_ASK);

   if(bid<=0.0 || ask<=0.0 || entry<=0.0)
      return(-1);

   if(direction==OP_BUY)
   {
      if(entry>ask) return(OP_BUYSTOP);
      if(entry<ask) return(OP_BUYLIMIT);
   }
   else
   {
      if(entry<bid) return(OP_SELLSTOP);
      if(entry>bid) return(OP_SELLLIMIT);
   }

   return(-1);
}

string RG_PendingTypeName(int pendingType)
{
   if(pendingType==OP_BUYSTOP) return("BUY STOP");
   if(pendingType==OP_BUYLIMIT) return("BUY LIMIT");
   if(pendingType==OP_SELLSTOP) return("SELL STOP");
   if(pendingType==OP_SELLLIMIT) return("SELL LIMIT");
   return("PENDING");
}

bool RG_CreatePendingPreview(int direction)
{
   if(direction!=OP_BUY && direction!=OP_SELL)
      return(false);

   // Capture the tradable market price ONCE when the button is pressed.
   // After this point ticks must not reposition the preview.
   RG_TV_CapturePendingMarketSnapshot();

   if(!RG_GUI_CreateRiskPreview(direction))
      return(false);

   g_RG_PendingPreview=true;
   g_RG_PendingDirection=direction;

   RG_TV_ShowPreview(direction);
   RG_GUI_UpdateRiskInfo();

   return(true);
}

//====================================================
// Status
//====================================================

void RG_PanelStatus(string text)
{
   RG_GUI_SetText(
      RG_GUI_STATUS,
      "●  "+text,
      RG_GUI_TEXT
   );
}

void RG_MainStatus(string text)
{
   RG_PanelStatus(text);
}

//====================================================
// Manual Break Even
//====================================================

bool RG_PanelBreakEvenTicket(int ticket)
{
   if(ticket<=0)
      return(false);

   if(!OrderSelect(ticket,SELECT_BY_TICKET))
      return(false);

   // Stage 3: positions are NOT restricted to the chart symbol.
   // Ticket is the identity; OrderSymbol() supplies the position symbol.
   int orderType=OrderType();

   if(orderType!=OP_BUY &&
      orderType!=OP_SELL)
      return(false);

   string orderSymbol=OrderSymbol();

   double orderBid=
      MarketInfo(orderSymbol,MODE_BID);

   double orderAsk=
      MarketInfo(orderSymbol,MODE_ASK);

   int orderDigits=
      (int)MarketInfo(orderSymbol,MODE_DIGITS);

   double orderPoint=
      MarketInfo(orderSymbol,MODE_POINT);

   double stopLevel=
      MarketInfo(orderSymbol,MODE_STOPLEVEL)*
      orderPoint;

   if(orderBid<=0.0 || orderAsk<=0.0)
      return(false);

   double openPrice=
      NormalizeDouble(
         OrderOpenPrice(),
         orderDigits
      );

   double newSL=openPrice;

   if(orderType==OP_BUY)
   {
      if(newSL>=orderBid-stopLevel)
         return(false);

      if(OrderStopLoss()>0 &&
         OrderStopLoss()>=newSL)
         return(true);
   }
   else
   {
      if(newSL<=orderAsk+stopLevel)
         return(false);

      if(OrderStopLoss()>0 &&
         OrderStopLoss()<=newSL)
         return(true);
   }

   ResetLastError();

   if(!OrderModify(
      ticket,
      OrderOpenPrice(),
      newSL,
      OrderTakeProfit(),
      0,
      clrNONE))
   {
      Print(
         "HAMI BE failed. Ticket=",
         ticket,
         " Error=",
         GetLastError()
      );

      return(false);
   }

   RG_SplitLinkNoteSL(ticket,newSL);

   return(true);
}

//====================================================
// Manual RiskFree
//
// RF is deliberately different from BE. The dedicated RF engine
// requires live price room beyond Entry equal to current Spread +
// Commission before it will place an RF stop.
//====================================================
bool RG_PanelRiskFreeTicket(int ticket)
{
   return(RG_ApplyManualRiskFree(ticket));
}

// HAMI10zC: BE / RF on a split position. With LINK ON every open part of the
// same SET gets the move; `total` = parts, `done` = parts that accepted it.
bool RG_PanelMoveLinked(int ticket,bool riskFree,int &done,int &total)
{
   int tk[];
   int n=1;

   ArrayResize(tk,1);
   tk[0]=ticket;

   if(RG_SplitLinkEnabled())
      n=RG_SplitGroupOpenTickets(ticket,tk);

   done=0;
   total=n;

   for(int i=0;i<n;i++)
   {
      bool ok=(riskFree ? RG_PanelRiskFreeTicket(tk[i]) : RG_PanelBreakEvenTicket(tk[i]));

      if(ok)
         done++;
   }

   return(done>0);
}

string RG_PanelPartsText(int done,int total)
{
   if(total<=1)
      return("");

   return(" ("+IntegerToString(done)+"/"+IntegerToString(total)+" parts)");
}

//====================================================
// STAGE 3 - MULTI-SYMBOL POSITIONS
//
// Position identity is the MT4 ticket.
// OrderSymbol() is used for all position-specific market data.
// The chart symbol must never restrict management of another
// open position belonging to this EA/MagicNumber.
//====================================================

//====================================================
// Native MT4 levels
//====================================================

void RG_EnableNativeTradeLevels()
{
   // The native MT4 Entry / SL / TP lines of the open positions are always
   // shown, exactly as if no EA were attached. (After SET the RiskGuard
   // Preview disappears and these lines show the position.)
   ChartSetInteger(
      0,
      CHART_SHOW_TRADE_LEVELS,
      true
   );
}

//====================================================
// EDIT BOXES (PYR, PARTS / VOLUME %, Special Times)
//
// In this EA an OBJ_EDIT only receives the keyboard after it has been
// SELECTED by code when it is clicked (the same recipe the Journal date
// fields use). Without this the boxes look editable but ignore typing.
//====================================================

string g_RG_FocusEditName="";
uint   g_RG_FocusEditTick=0;
string g_RG_FocusBuf="";
string g_RG_FocusOrig="";
bool   g_RG_FocusFresh=false;

bool RG_IsFocusableEdit(string name)
{
   int idx=0;

   if(StringFind(name,"RG_SPL_",0)==0 &&
      (StringFind(name,"RG_SPL_PARTS",0)==0 ||
       StringFind(name,"RG_SPL_P1",0)==0 ||
       StringFind(name,"RG_SPL_P2",0)==0))
      return(true);

   if(name==RG_PREFIX+"PYR_PCT" || name==RG_PREFIX+"PYR_N")
      return(true);

   if(name==RG_GUI_KELLY_CAP)
      return(true);

   if(name==RG_GUI_RISK_VALUE)
      return(true);

   if(RG_ST_IsTimeObject(name,idx) || RG_ST_IsLabelObject(name,idx))
      return(true);

   return(false);
}

// 1 = number, 2 = time HH:MM, 3 = free text (Special Times label)
int RG_FocusKind(string name)
{
   int idx=0;

   if(RG_ST_IsTimeObject(name,idx))
      return(2);

   if(RG_ST_IsLabelObject(name,idx))
      return(3);

   return(1);
}

// Special Times Time / Label box finished (Enter, click away or native ENDEDIT).
bool RG_ST_PanelEndEdit(string sparam)
{
   int idx=-1;
   bool isTime=RG_ST_IsTimeObject(sparam,idx);
   bool isLabel=RG_ST_IsLabelObject(sparam,idx);

   if(!((isTime || isLabel) && idx>=0 && idx<10))
      return(false);

   string tn=RG_GUI_ST_TimeName(idx);
   string ln=RG_GUI_ST_LabelName(idx);
   string tm=ObjectGetString(0,tn,OBJPROP_TEXT);
   string lb=ObjectGetString(0,ln,OBJPROP_TEXT);

   // An empty label box means "no label" (NONE).
   if(StringLen(lb)==0)
      lb="NONE";

   if(isTime)
   {
      int mins=-1;

      if(RG_ST_ParseTime(tm,mins))
         RG_SpecialTimesSetEvent(idx,RG_SpecialTimesGetEnabled(idx),tm,lb,RG_SpecialTimesGetColor(idx));
      else
         ObjectSetString(0,tn,OBJPROP_TEXT,RG_SpecialTimesGetTime(idx));
   }
   else
   {
      RG_SpecialTimesSetEvent(idx,RG_SpecialTimesGetEnabled(idx),tm,lb,RG_SpecialTimesGetColor(idx));
      ObjectSetString(0,ln,OBJPROP_TEXT,RG_GUI_ST_DisplayLabel(idx,lb));
   }

   ObjectSetInteger(0,sparam,OBJPROP_SELECTED,false);
   RG_GUI_UpdateToolsPanel();
   RG_SpecialTimesUpdate();
   ChartRedraw();
   return(true);
}

// Panel edit box finished: apply the value.
bool RG_PanelEditEnded(string name)
{
   if(RG_GUI_RiskValueHandleEndEdit(name))
   {
      if(RG_RuntimePreviewActive())
         RG_TV_ShowPreview(RG_RuntimePreviewDirection());

      RG_MainStatus("Risk set");
      return(true);
   }

   if(RG_GUI_KellyCapHandleEndEdit(name))
      return(true);

   if(RG_PYRUI_HandleEndEdit(name))
      return(true);

   if(RG_SPLITUI_HandleEndEdit(name))
      return(true);

   return(RG_ST_PanelEndEdit(name));
}

void RG_FocusEditRelease(string name)
{
   if(ObjectFind(0,name)>=0 && RG_IsFocusableEdit(name))
   {
      ObjectSetInteger(0,name,OBJPROP_SELECTED,false);
      ObjectSetInteger(0,name,OBJPROP_BORDER_COLOR,clrDimGray);
   }

   if(g_RG_FocusEditName==name)
      g_RG_FocusEditName="";
}

// Finish the edit of the focused box: cancel=true restores the old text.
void RG_FocusEditCommit(string name,bool cancel)
{
   if(name=="")
      return;

   if(ObjectFind(0,name)<0)
   {
      if(g_RG_FocusEditName==name)
         g_RG_FocusEditName="";

      return;
   }

   if(cancel)
      ObjectSetString(0,name,OBJPROP_TEXT,g_RG_FocusOrig);
   else
      ObjectSetString(0,name,OBJPROP_TEXT,g_RG_FocusBuf);

   RG_FocusEditRelease(name);

   Print("RG edit commit: ",name," cancel=",cancel," value='",ObjectGetString(0,name,OBJPROP_TEXT),"'");

   if(!cancel)
      RG_PanelEditEnded(name);

   Print("RG edit done: ",name);
   ChartRedraw();
}

// NOTE: in this EA native OBJ_EDIT typing does not reach the box (the
// Journal fields work only because CHARTEVENT_KEYDOWN feeds them). The
// panel boxes use the same method: after a click the box owns the keyboard
// and RG_FocusEditKey builds its text.
void RG_FocusEdit(string name)
{
   if(ObjectFind(0,name)<0)
      return;

   // Locked boxes (dimmed) stay locked.
   if(RG_SPLITUI_IsLocked(name))
      return;

   // The risk box is typeable in % and $ mode only (lot mode has no step either).
   if(name==RG_GUI_RISK_VALUE && RG_RuntimeRiskMode()==RG_RISK_LOT)
      return;

   if(g_RG_FocusEditName==name)
   {
      g_RG_FocusEditTick=GetTickCount();
      return;
   }

   // Another box was being edited: keep what was typed there.
   if(g_RG_FocusEditName!="")
      RG_FocusEditCommit(g_RG_FocusEditName,false);

   g_RG_FocusEditName=name;
   g_RG_FocusEditTick=GetTickCount();
   g_RG_FocusOrig=ObjectGetString(0,name,OBJPROP_TEXT);
   g_RG_FocusBuf=g_RG_FocusOrig;
   g_RG_FocusFresh=true;

   ObjectSetInteger(0,name,OBJPROP_READONLY,true);
   ObjectSetInteger(0,name,OBJPROP_SELECTED,false);
   ObjectSetInteger(0,name,OBJPROP_BORDER_COLOR,clrDodgerBlue);

   ChartSetInteger(0,CHART_KEYBOARD_CONTROL,true);
   ChartRedraw();

   Print("RG edit focus: ",name," text='",g_RG_FocusOrig,"'");
}

// Keyboard of the focused panel box. Returns true when the key was used.
bool RG_FocusEditKey(int key,string flags)
{
   string name=g_RG_FocusEditName;

   if(name=="")
      return(false);

   if(ObjectFind(0,name)<0)
   {
      g_RG_FocusEditName="";
      return(false);
   }

   g_RG_FocusEditTick=GetTickCount();

   if(key==13)
   {
      RG_FocusEditCommit(name,false);
      return(true);
   }

   if(key==27)
   {
      RG_FocusEditCommit(name,true);
      return(true);
   }

   int kind=RG_FocusKind(name);
   string cur=g_RG_FocusBuf;

   if(key==8)
   {
      if(g_RG_FocusFresh)
         cur="";
      else if(StringLen(cur)>1)
         cur=StringSubstr(cur,0,StringLen(cur)-1);
      else
         cur="";

      g_RG_FocusFresh=false;
   }
   else if(key==46)
   {
      cur="";
      g_RG_FocusFresh=false;
   }
   else
   {
      string ch="";

      if(kind==3)
      {
         // Label: plain ASCII path first (no DLL call). Letters are upper
         // case, Shift gives lower case. Other layouts fall back to the
         // Windows translation only for keys outside the ASCII map.
         ch=RG_GUI_JournalKeyChar(key);

         if(ch!="" && key>=65 && key<=90 && GetAsyncKeyState(16)<0)
            StringToLower(ch);

         if(ch=="" && key>=186 && key<=222)
            ch=RG_GUI_JournalDescriptionKeyText(key,flags);

         Print("RG label key=",key," ch='",ch,"' buf='",g_RG_FocusBuf,"'");
      }
      else
      {
         if(key>=48 && key<=57)
            ch=CharToString((uchar)key);
         else if(key>=96 && key<=105)
            ch=CharToString((uchar)(key-96+48));
         else if(key==190 || key==110 || key==188)
            ch=".";
         else if(kind==2 && (key==186 || key==58))
            ch=":";

         if(ch=="")
            return(true);

         if(kind==1 && StringFind("0123456789.",ch,0)<0)
            return(true);

         if(kind==2 && StringFind("0123456789:",ch,0)<0)
            return(true);
      }

      if(ch=="")
         return(true);

      int maxLen=(kind==3 ? 24 : (kind==2 ? 5 : 6));

      if(g_RG_FocusFresh)
      {
         cur="";
         g_RG_FocusFresh=false;
      }

      if(StringLen(cur)<maxLen)
         cur+=ch;

      // Time: the colon is added after the hour digits.
      if(kind==2 && StringLen(cur)==2 && StringFind(cur,":",0)<0)
         cur+=":";
   }

   g_RG_FocusBuf=cur;
   ObjectSetString(0,name,OBJPROP_TEXT,cur+"|");
   ChartRedraw();

   return(true);
}

// Click coordinates -> editable box under the mouse.
bool RG_FocusEditAt(int x,int y)
{
   for(int i=ObjectsTotal()-1;i>=0;i--)
   {
      string name=ObjectName(i);

      if(!RG_IsFocusableEdit(name))
         continue;

      if(ObjectGetInteger(0,name,OBJPROP_TYPE)!=OBJ_EDIT)
         continue;

      int ox=(int)ObjectGetInteger(0,name,OBJPROP_XDISTANCE);
      int oy=(int)ObjectGetInteger(0,name,OBJPROP_YDISTANCE);
      int ow=(int)ObjectGetInteger(0,name,OBJPROP_XSIZE);
      int oh=(int)ObjectGetInteger(0,name,OBJPROP_YSIZE);

      if(x>=ox && x<=ox+ow && y>=oy && y<=oy+oh)
      {
         if(RG_SPLITUI_IsLocked(name))
            return(false);

         RG_FocusEdit(name);
         return(true);
      }
   }

   return(false);
}

//====================================================
// BACKSPACE SELF-HEALING GUARD
//
// MT4's Backspace deletes the most recently created chart objects, which
// are the panel items. Disabling chart keyboard control (above) is not
// enough when Backspace is pressed several times in a row. This guard
// remembers the static panel objects after every panel rebuild; if some
// of them disappear right after a Backspace, the panel (and the chart
// drawings) are rebuilt immediately. Nothing is touched otherwise.
//====================================================

string g_RG_GuardNames[700];
int    g_RG_GuardCount=0;
int    g_RG_GuardEpochSeen=-1;
uint   g_RG_LastBackspaceTick=0;
uint   g_RG_GuardLastRun=0;

bool RG_GuardIsPanelObject(string name)
{
   if(StringFind(name,RG_PREFIX,0)!=0)
      return(false);

   // Objects with their own lifecycle are not part of the static panel.
   if(StringFind(name,"RG_ST_",0)==0)
      return(false);

   if(StringFind(name,RG_NEWS_OBJ_PREFIX,0)==0)
      return(false);

   if(StringFind(name,RG_GUI_JV_PREFIX,0)==0)
      return(false);

   if(StringFind(name,RG_TS_PREFIX,0)==0)
      return(false);

   // Position rows are rebuilt dynamically.
   if(StringFind(name,RG_GUI_POS_PREFIX,0)==0)
      return(false);

   return(true);
}

void RG_PanelGuard()
{
   // Learn the panel objects once after every rebuild.
   if(g_RG_GuardEpochSeen!=g_RG_GUI_PanelEpoch)
   {
      g_RG_GuardCount=0;

      for(int i=0;i<ObjectsTotal() && g_RG_GuardCount<700;i++)
      {
         string name=ObjectName(i);

         if(RG_GuardIsPanelObject(name))
         {
            g_RG_GuardNames[g_RG_GuardCount]=name;
            g_RG_GuardCount++;
         }
      }

      g_RG_GuardEpochSeen=g_RG_GUI_PanelEpoch;
      return;
   }

   // Only react shortly after a Backspace press.
   if(g_RG_LastBackspaceTick==0)
      return;

   uint now=GetTickCount();

   if(now-g_RG_LastBackspaceTick>8000)
   {
      g_RG_LastBackspaceTick=0;
      return;
   }

   if(now-g_RG_GuardLastRun<300)
      return;

   g_RG_GuardLastRun=now;

   bool missing=false;

   for(int k=0;k<g_RG_GuardCount;k++)
   {
      if(ObjectFind(0,g_RG_GuardNames[k])<0)
      {
         missing=true;
         break;
      }
   }

   if(!missing)
      return;

   // Rebuild the panel and the chart drawings.
   RG_CreatePanel();
   RG_UpdateGUI();
   RG_UpdateFooter();

   RG_TV_SigClearAll();
   RG_TV_RedrawPreview();

   ChartRedraw();
}

//====================================================
// MULTI-TP: chart events for the TP PLAN card (panel) and the Preview.
// Returns true when the event was consumed.
//====================================================

bool RG_OverlayEvent(
   const int id,
   const long &lparam,
   const double &dparam,
   const string &sparam)
{
   bool handled=false;

   // Keyboard of the focused panel box (PARTS, VOLUME %, PYR, Special Times).
   if(id==CHARTEVENT_KEYDOWN && g_RG_FocusEditName!="")
   {
      if(RG_FocusEditKey((int)lparam,sparam))
         return(true);
   }

   // Click anywhere else finishes the edit and keeps the typed value.
   if(g_RG_FocusEditName!="")
   {
      if(id==CHARTEVENT_OBJECT_CLICK &&
         sparam!=g_RG_FocusEditName && !RG_IsFocusableEdit(sparam))
         RG_FocusEditCommit(g_RG_FocusEditName,false);
   }

   if(id==CHARTEVENT_OBJECT_ENDEDIT)
   {
      // The edit box is released (it was selected to receive the keyboard).
      RG_FocusEditRelease(sparam);

      handled=RG_PYRUI_HandleEndEdit(sparam);

      // PARTS / VOLUME % of the split (panel)
      if(!handled)
         handled=RG_SPLITUI_HandleEndEdit(sparam);
   }
   else if(id==CHARTEVENT_MOUSE_MOVE)
   {
      // Entry checklist: opens under the mouse, hides again when it leaves.
      RG_GUI_JournalChecklistMouse((int)lparam,(int)dparam);

      // Preview zones may only move up / down: keep their time (x) fixed
      // while the left mouse button is held.
      if((StringToInteger(sparam)&1)!=0)
         RG_TV_PinPreviewZones();

      return(false);
   }
   else if(id==CHARTEVENT_CLICK)
   {
      // Some MT4 builds deliver a click on an edit box as a plain chart click.
      if(RG_FocusEditAt((int)lparam,(int)dparam))
      {
         ChartRedraw();
         return(true);
      }

      if(g_RG_FocusEditName!="")
         RG_FocusEditCommit(g_RG_FocusEditName,false);

      return(false);
   }
   else if(id==CHARTEVENT_OBJECT_CLICK)
   {
      // Click on an editable box: give it the keyboard.
      if(RG_IsFocusableEdit(sparam))
      {
         RG_FocusEdit(sparam);
         ChartRedraw();
         return(true);
      }

      handled=RG_PYRUI_HandleClick(sparam);
   }
   else if(id==CHARTEVENT_OBJECT_CHANGE)
   {
      // Price typed into the MT4 object properties dialog of a Preview edge.
      handled=RG_TV_HandlePreviewDrag(sparam);
   }
   else if(id==CHARTEVENT_OBJECT_DELETE)
   {
      // Delete events are enabled for the Preview edges only. Every other
      // object (panel rows are rebuilt all the time) keeps its previous
      // behaviour: no reaction at all.
      if(StringFind(sparam,RG_TV_PREFIX,0)!=0)
      {
         // Special Times line / label deleted by the trader: remember it.
         if(RG_ST_HandleObjectDelete(sparam))
            return(true);

         // A panel object vanished right after Backspace: heal immediately.
         if(g_RG_LastBackspaceTick!=0 &&
            StringFind(sparam,RG_PREFIX,0)==0)
            RG_PanelGuard();

         return(true);
      }

      // Backspace (not Delete) was pressed a moment ago: Preview objects
      // vanished by accident. Restore them instead of reading the event as
      // "the trader deleted this TP".
      if(g_RG_LastBackspaceTick!=0 &&
         GetTickCount()-g_RG_LastBackspaceTick<8000)
      {
         RG_TV_RedrawPreview();
         ChartRedraw();
         return(true);
      }

      handled=RG_TV_HandlePreviewDelete(sparam);

      // Our own redraws also raise delete events: keep this path light.
      if(handled)
      {
         if(RG_RuntimePreviewActive())
            RG_GUI_UpdateRiskInfo();

         ChartRedraw();
      }

      return(handled);
   }
   else if(id==CHARTEVENT_CHART_CHANGE)
   {
      RG_TV_RedrawPreview();
      return(false);
   }

   if(!handled)
      return(false);

   RG_UpdateFooter();
   ChartRedraw();

   return(true);
}

void RG_CaptureChartState()
{
   if(g_RG_ChartStateCaptured)
      return;

   g_RG_OriginalChartShift=
      (bool)ChartGetInteger(
         0,
         CHART_SHIFT,
         0
      );

   g_RG_OriginalShiftSize=
      ChartGetDouble(
         0,
         CHART_SHIFT_SIZE,
         0
      );

   g_RG_ChartStateCaptured=true;
}

void RG_RestoreChartState()
{
   if(!g_RG_ChartStateCaptured)
      return;

   ChartSetInteger(
      0,
      CHART_SHIFT,
      g_RG_OriginalChartShift
   );

   ChartSetDouble(
      0,
      CHART_SHIFT_SIZE,
      g_RG_OriginalShiftSize
   );

   ChartRedraw();

   g_RG_ChartStateCaptured=false;
}


//====================================================
// CANDLE TIMER
//====================================================

#define RG_CANDLE_TIMER_OBJECT "RG_CANDLE_TIMER"

void RG_CandleTimerDelete()
{
   if(ObjectFind(0,RG_CANDLE_TIMER_OBJECT)>=0)
      ObjectDelete(0,RG_CANDLE_TIMER_OBJECT);
}

void RG_CandleTimerUpdate()
{
   if(!RG_EnableCandleTimer)
   {
      RG_CandleTimerDelete();
      return;
   }

   int periodSeconds=PeriodSeconds();
   if(periodSeconds<=0)
      periodSeconds=Period()*60;
   if(periodSeconds<=0)
      return;

   datetime barOpen=iTime(Symbol(),Period(),0);
   if(barOpen<=0)
      return;

   RefreshRates();
   double livePrice=Bid;
   if(livePrice<=0.0)
      livePrice=iClose(Symbol(),Period(),0);
   if(livePrice<=0.0)
      return;

   int remaining=(int)(barOpen+periodSeconds-TimeCurrent());
   if(remaining<0)
      remaining=0;

   int hours=remaining/3600;
   int minutes=(remaining%3600)/60;
   int seconds=remaining%60;
   string countdown;
   if(hours>0)
      countdown=StringFormat("%02d:%02d:%02d",hours,minutes,seconds);
   else
      countdown=StringFormat("%02d:%02d",minutes,seconds);

   string caption=countdown;
   if(ObjectFind(0,RG_CANDLE_TIMER_OBJECT)<0)
   {
      datetime initialTime=barOpen+periodSeconds+(periodSeconds/4);
      if(!ObjectCreate(0,RG_CANDLE_TIMER_OBJECT,OBJ_TEXT,0,initialTime,livePrice))
         return;
      ObjectSetInteger(0,RG_CANDLE_TIMER_OBJECT,OBJPROP_ANCHOR,ANCHOR_LEFT);
      ObjectSetInteger(0,RG_CANDLE_TIMER_OBJECT,OBJPROP_FONTSIZE,10);
      ObjectSetString(0,RG_CANDLE_TIMER_OBJECT,OBJPROP_FONT,"Times New Roman");
      ObjectSetInteger(0,RG_CANDLE_TIMER_OBJECT,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,RG_CANDLE_TIMER_OBJECT,OBJPROP_HIDDEN,true);
      ObjectSetInteger(0,RG_CANDLE_TIMER_OBJECT,OBJPROP_BACK,false);
   }

   // Place the label just to the right of the active candle, following its live price.
   // A quarter-bar time offset creates a visible gap instead of overlapping the candle.
   datetime labelTime=barOpen+periodSeconds+(periodSeconds/4);
   ObjectMove(0,RG_CANDLE_TIMER_OBJECT,0,labelTime,livePrice);
   ObjectSetInteger(0,RG_CANDLE_TIMER_OBJECT,OBJPROP_COLOR,RG_CandleTimerColor);
   ObjectSetString(0,RG_CANDLE_TIMER_OBJECT,OBJPROP_TEXT,caption);
}

//====================================================
// INIT
//====================================================

int    g_RG_PerfCycles=0;   // timer cycles since OnInit (startup diagnosis)
uint   g_RG_InitT0=0;
uint   g_RG_InitMark=0;
string g_RG_InitReport="";

void RG_InitStage(string stage)
{
   uint nowTick=GetTickCount();
   uint spent=nowTick-g_RG_InitMark;
   g_RG_InitMark=nowTick;

   if(spent>=30)
      g_RG_InitReport+=" "+stage+"="+IntegerToString((int)spent)+"ms";
}

int OnInit()
{
   g_RG_InitT0=GetTickCount();
   g_RG_InitMark=g_RG_InitT0;
   g_RG_InitReport="";
   g_RG_PerfCycles=0;

   Print("HAMI version 1.00 (Beta final) started");
   // Recover user chart objects stranded non-selectable by an earlier build.
   RG_GUI_JournalRecoverUserChartObjects();
   RG_CaptureChartState();
   RG_CandleTimerUpdate();

   // Force a fresh read of current EA Inputs on every MT4 reinitialization.
   RG_InitStage("chartstate");
   RG_RuntimeResetForInputs();
   RG_RuntimeInit();
   RG_InitStage("runtime");

   // Auto Risk Free is panel-controlled. Preserve the user's ON/OFF choice
   // across chart/EA reinitialization; default to OFF only on first use.
   string rgAutoRFKey="RG_AUTO_RF_STATE_"+IntegerToString(AccountNumber())+"_"+IntegerToString((int)ChartID());
   if(GlobalVariableCheck(rgAutoRFKey))
      RG_SetAutoRiskFreeEnabled(GlobalVariableGet(rgAutoRFKey)>0.5);
   else
      RG_SetAutoRiskFreeEnabled(false);
   RG_RuntimeClearPreview();
   RG_TrailingSetupClose();
   RG_TV_DeleteTradeVisualization();

   // Restore a frozen Preview after a timeframe/chart reinitialization.
   // The snapshot contains the exact Entry/SL/TP values from before the change.
   bool rgPreviewRestored=RG_RuntimeRestorePreviewSnapshot();
   RG_RestoreMainPreviewState();

   if(rgPreviewRestored)
   {
      // Pending state is restored by the persistence block below if present.
      // The visualization itself is redrawn after the panel is initialized.
   }

   // After SET the position is shown by the native MT4 trade levels.
   RG_EnableNativeTradeLevels();

   // Needed so deleting a TP line of the Preview removes that TP.
   ChartSetInteger(0,CHART_EVENT_OBJECT_DELETE,true);

   // Native MT4 trade levels remain enabled.
   // Closed-trade history markers are not controlled through
   // an MQL4 ChartSetInteger property.

   RG_InitStage("preview-restore");
   RG_SpecialTimesInit();
   RG_InitStage("specialtimes");
   RG_GUI_LoadToolsPreferences();
   RG_InitStage("toolsprefs");
   RG_JournalInit();
   RG_InitStage("journalinit");

   // Clear chart objects left by an older News/Session EA instance before
   // rebuilding the current panel and timeline visualization.
   RG_NewsDeleteObjects();
   RG_GUI_DeleteSessionObjects();

   EventSetTimer(1);
   ChartSetInteger(0,CHART_EVENT_MOUSE_MOVE,true);
   ChartSetInteger(0,CHART_EVENT_MOUSE_WHEEL,true);

   if(!RG_CreatePanel())
   {
      EventKillTimer();
      RG_RestoreChartState();
      return(INIT_FAILED);
   }

   RG_InitStage("createpanel");
   RG_StatusReady();

   // Simple private-license guard. The panel remains visible when locked,
   // but all trading and position-management operations are disabled.
   if(!RG_LicenseIsValid())
   {
      RG_RuntimeClearPreview();
      RG_RuntimeClearPreviewSnapshot();
      RG_ClearMainPreviewState();
      RG_TrailingSetupClose();
   RG_TV_DeleteTradeVisualization();
   }

   RG_ProcessPositionManager();
   RG_UpdateGUI();
   RG_UpdateFooter();
   RG_LicenseApplyStatus();

   if(rgPreviewRestored && RG_LicenseIsValid())
      RG_ProcessTradeVisualization();

   ChartRedraw();
   RG_InitStage("finalupdate");

   // Startup timing is logged only when the start is slow (>= 1.5 s).
   if(GetTickCount()-g_RG_InitT0>=1500)
      Print("HAMI PERF init total ",IntegerToString((int)(GetTickCount()-g_RG_InitT0))," ms (stages >= 30 ms):",g_RG_InitReport,
            " | history orders=",IntegerToString(OrdersHistoryTotal()));

   return(INIT_SUCCEEDED);
}

//====================================================
// DEINIT
//====================================================

void OnDeinit(const int reason)
{
   // Timeframe/symbol chart changes reinitialize the EA. Preserve the
   // frozen Preview only for that lifecycle event.
   if(reason==REASON_CHARTCHANGE && RG_RuntimePreviewActive())
   {
      RG_RuntimeSavePreviewSnapshot();
      RG_SaveMainPreviewState();
   }
   else if(reason!=REASON_CHARTCHANGE)
   {
      RG_RuntimeClearPreviewSnapshot();
      RG_ClearMainPreviewState();
   }

   EventKillTimer();
   RG_GUI_JournalRestoreChartObjects();
   ChartSetInteger(0,CHART_KEYBOARD_CONTROL,true);
   g_RG_BackspaceKeyboardRestorePending=false;
   // Preserve the candle timer object across timeframe/symbol chart changes.
   // OnInit/OnTimer will reposition and refresh it immediately.
   if(reason!=REASON_CHARTCHANGE)
      RG_CandleTimerDelete();
   ChartSetInteger(0,CHART_EVENT_MOUSE_MOVE,false);
   ChartSetInteger(0,CHART_EVENT_MOUSE_WHEEL,false);

   RG_TrailingSetupClose();
   RG_TV_DeleteTradeVisualization();
   RG_TV_DeleteLiveZones();
   RG_SpecialTimesDelete();

   ChartSetInteger(0,CHART_EVENT_OBJECT_DELETE,false);

   // Give the user the native MT4 trade levels back when RiskGuard leaves.
   if(reason!=REASON_CHARTCHANGE)
      ChartSetInteger(0,CHART_SHOW_TRADE_LEVELS,true);

   // News and Sessions are chart objects, so remove them explicitly on EA
   // deinitialization. They will be recreated cleanly after reinitialization.
   RG_NewsDeleteObjects();
   RG_GUI_DeleteSessionObjects();

   RG_DeletePanel();

   RG_RestoreChartState();
}

//====================================================
// TIMER
//====================================================

//====================================================
// PERFORMANCE DIAGNOSTICS
// Logs a timer cycle that took >= 500 ms to the Experts tab together with the
// stages that took >= 150 ms ("HAMI PERF ..."), at most once every 5 seconds.
//====================================================

uint   g_RG_PerfCycleStart=0;
uint   g_RG_PerfMark=0;
uint   g_RG_PerfLastPrint=0;
string g_RG_PerfReport="";

void RG_PerfBegin()
{
   g_RG_PerfCycles++;
   g_RG_PerfCycleStart=GetTickCount();
   g_RG_PerfMark=g_RG_PerfCycleStart;
   g_RG_PerfReport="";
}

void RG_PerfStage(string stage)
{
   uint nowTick=GetTickCount();
   uint spent=nowTick-g_RG_PerfMark;
   g_RG_PerfMark=nowTick;

   if(spent>=150)
      g_RG_PerfReport+=" "+stage+"="+IntegerToString((int)spent)+"ms";
}

void RG_PerfEnd(string where)
{
   uint total=GetTickCount()-g_RG_PerfCycleStart;

   if(total<500)
      return;

   if(g_RG_PerfLastPrint!=0 && GetTickCount()-g_RG_PerfLastPrint<5000)
      return;

   g_RG_PerfLastPrint=GetTickCount();
   Print("HAMI PERF ",where," slow cycle ",IntegerToString((int)total)," ms:",g_RG_PerfReport);
}

void OnTimer()
{
   RG_PerfBegin();

   // Do not restore chart keyboard control from the timer immediately after
   // Backspace. MT4 may process its native chart shortcut after CHARTEVENT_KEYDOWN.
   // Keyboard control is restored on the next mouse interaction instead.
   RG_CandleTimerUpdate();
   RG_SpecialTimesUpdateThrottled();
   RG_PerfStage("candle+specialtimes");

   if(!RG_LicenseIsValid())
   {
      RG_UpdateGUI();
      RG_UpdateFooter();
      RG_LicenseApplyStatus();
      return;
   }

   RG_RuntimeSyncInputDefaults();
   RG_PerfStage("runtimesync");
   RG_NewsEngineUpdate();
   RG_PerfStage("news");
   RG_GUI_UpdateSessionVisualization();
   RG_PerfStage("sessions");
   RG_JournalUpdate();
   RG_PerfStage("journal");
   RG_ProcessPositionManager();
   RG_PerfStage("positionmanager");

   // Multi-TP engine + live position overlay.
   RG_ProcessSplitGroups();
   RG_PerfStage("splitgroups");
   RG_GUI_JournalChecklistTimer();
   RG_PerfStage("journalchecklist");

   // Safety: forget an edit focus that was never released.
   if(g_RG_FocusEditName!="" &&
      (ObjectFind(0,g_RG_FocusEditName)<0 ||
       GetTickCount()-g_RG_FocusEditTick>180000))
      g_RG_FocusEditName="";

   // Native Entry / SL / TP lines must stay visible (checked every few seconds).
   static uint rgLastLevelsCheck=0;

   if(GetTickCount()-rgLastLevelsCheck>5000)
   {
      rgLastLevelsCheck=GetTickCount();

      if(ChartGetInteger(0,CHART_SHOW_TRADE_LEVELS)==0)
         RG_EnableNativeTradeLevels();
   }
   RG_PanelGuard();
   RG_PerfStage("panelguard");

   RG_UpdateGUI();
   RG_PerfStage("updategui");
   RG_UpdateFooter();
   RG_PerfStage("footer");
   RG_LicenseApplyStatus();
   RG_PerfStage("license");

   // Only the selected frozen preview is drawn.
   RG_ProcessTradeVisualization();
   RG_PerfStage("tradevisualization");
   RG_PerfEnd("OnTimer");
}

//====================================================
// TICK
//====================================================

void OnTick()
{
   RefreshRates();
   RG_SpecialTimesUpdateThrottled();

   if(!RG_LicenseIsValid())
   {
      RG_UpdateGUI();
      RG_UpdateFooter();
      RG_LicenseApplyStatus();
      return;
   }

   RG_RuntimeSyncInputDefaults();
   RG_GUI_UpdateSessionVisualization();
   RG_ProcessPositionManager();

   // Manual RF is controlled by the position-row RF button.
   // Automatic RF is controlled by the panel AUTO RF toggle.
   RG_ProcessRiskFree();

   // Trailing is controlled independently per position by its TR button.
   RG_ProcessTrailing();

   // Split orders: when a TP order is closed by its TP the other orders of
   // the same trade get the configured SL management.
   RG_ProcessSplitGroups();

   RG_UpdateGUI();
   RG_UpdateFooter();
   RG_LicenseApplyStatus();

   // Preview values are not recalculated from Ask/Bid.
   RG_ProcessTradeVisualization();
}

void RG_SaveSpecialTimeFromGUI(int i)
{
   string tn=RG_GUI_ST_TimeName(i);
   string ln=RG_GUI_ST_LabelName(i);
   if(ObjectFind(0,tn)<0 || ObjectFind(0,ln)<0) return;
   string tm=ObjectGetString(0,tn,OBJPROP_TEXT);
   string lb=ObjectGetString(0,ln,OBJPROP_TEXT);
   RG_SpecialTimesSetEvent(i,RG_SpecialTimesGetEnabled(i),tm,lb,RG_SpecialTimesGetColor(i));
}

//====================================================
// CHART EVENT
//====================================================

//====================================================
// J-03 EXCEL EXPORT - shared UI action
//====================================================
bool RG_DoJournalExcelExport()
{
   if(ObjectFind(0,RG_GUI_JV_REPORT_SUM)>=0)
      ObjectSetString(0,RG_GUI_JV_REPORT_SUM,OBJPROP_TEXT,"EXPORTING...");
   ChartRedraw();

   string fs=g_RG_GUI_JournalReportFrom;
   string ts=g_RG_GUI_JournalReportTo;
   if(ObjectFind(0,RG_GUI_JV_REPORT_FROM)>=0)
   {
      string v=ObjectGetString(0,RG_GUI_JV_REPORT_FROM,OBJPROP_TEXT);
      if(StringLen(v)>0) fs=v;
   }
   if(ObjectFind(0,RG_GUI_JV_REPORT_TO)>=0)
   {
      string v=ObjectGetString(0,RG_GUI_JV_REPORT_TO,OBJPROP_TEXT);
      if(StringLen(v)>0) ts=v;
   }

   datetime fd=StrToTime(fs);
   datetime td=StrToTime(ts);
   if(fd<=0 || td<=0 || td<fd)
   {
      if(ObjectFind(0,RG_GUI_JV_REPORT_SUM)>=0)
         ObjectSetString(0,RG_GUI_JV_REPORT_SUM,OBJPROP_TEXT,"Invalid date range. Use YYYY.MM.DD");
      ChartRedraw();
      return(false);
   }

   g_RG_GUI_JournalReportFrom=fs;
   g_RG_GUI_JournalReportTo=ts;
   string outFile="";
   g_RG_JournalLogDescriptionLookup=true;
   bool exported=RG_JournalExportRaw(fd,td,outFile);
   g_RG_JournalLogDescriptionLookup=false;
   Print("HAMI export done: rows=",g_RG_JournalExportRows," withDescription=",g_RG_JournalExportWithDescription," file=",outFile," ok=",exported);
   if(ObjectFind(0,RG_GUI_JV_REPORT_SUM)>=0)
   {
      if(exported)
         ObjectSetString(0,RG_GUI_JV_REPORT_SUM,OBJPROP_TEXT,"Excel Journal exported: "+outFile);
      else
         ObjectSetString(0,RG_GUI_JV_REPORT_SUM,OBJPROP_TEXT,"Export failed. MT4 error: "+IntegerToString(g_RG_JournalLastExportError)+" | DataPath: "+TerminalInfoString(TERMINAL_DATA_PATH));
   }
   ChartRedraw();
   return(exported);
}

bool RG_JournalReportDateFieldHit(int mx,int my,int &field)
{
   field=0;
   if(!g_RG_GUI_JournalReportOpen) return(false);

   int cw=(int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS,0);
   int ch=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,0);
   int w=RG_GUI_S(560), h=RG_GUI_S(270);
   if(w>cw-RG_GUI_S(20)) w=cw-RG_GUI_S(20);
   if(h>ch-RG_GUI_S(20)) h=ch-RG_GUI_S(20);
   int x=(cw-w)/2, y=(ch-h)/2;

   int fx=x+RG_GUI_S(12), fy=y+RG_GUI_S(52);
   int tx=x+RG_GUI_S(250), ty=y+RG_GUI_S(52);
   int fw=RG_GUI_S(210), fh=RG_GUI_S(24);

   if(mx>=fx && mx<=fx+fw && my>=fy && my<=fy+fh)
   {
      field=1;
      return(true);
   }
   if(mx>=tx && mx<=tx+fw && my>=ty && my<=ty+fh)
   {
      field=2;
      return(true);
   }
   return(false);
}

void RG_JournalReportFocusField(int field)
{
   if(field<1 || field>2) return;
   g_RG_GUI_JournalReportEditField=field;
   g_RG_GUI_JournalReportEditFocused=true;

   // The report date is entered as a complete YYYY.MM.DD value.
   // Clearing here makes the first typed digit deterministic and avoids
   // fighting the native OBJ_EDIT selection state.
   if(field==1)
   {
      g_RG_GUI_JournalReportFrom="";
      if(ObjectFind(0,RG_GUI_JV_REPORT_FROM)>=0)
      {
         ObjectSetInteger(0,RG_GUI_JV_REPORT_FROM,OBJPROP_READONLY,false);
         ObjectSetInteger(0,RG_GUI_JV_REPORT_FROM,OBJPROP_SELECTABLE,true);
         ObjectSetInteger(0,RG_GUI_JV_REPORT_FROM,OBJPROP_SELECTED,true);
         ObjectSetString(0,RG_GUI_JV_REPORT_FROM,OBJPROP_TEXT,"");
         ObjectSetInteger(0,RG_GUI_JV_REPORT_FROM,OBJPROP_ZORDER,65000);
      }
   }
   else
   {
      g_RG_GUI_JournalReportTo="";
      if(ObjectFind(0,RG_GUI_JV_REPORT_TO)>=0)
      {
         ObjectSetInteger(0,RG_GUI_JV_REPORT_TO,OBJPROP_READONLY,false);
         ObjectSetInteger(0,RG_GUI_JV_REPORT_TO,OBJPROP_SELECTABLE,true);
         ObjectSetInteger(0,RG_GUI_JV_REPORT_TO,OBJPROP_SELECTED,true);
         ObjectSetString(0,RG_GUI_JV_REPORT_TO,OBJPROP_TEXT,"");
         ObjectSetInteger(0,RG_GUI_JV_REPORT_TO,OBJPROP_ZORDER,65000);
      }
   }
   ChartSetInteger(0,CHART_KEYBOARD_CONTROL,true);
   ChartRedraw();
}

bool RG_JournalReportExportHit(int mx,int my)
{
   if(!g_RG_GUI_JournalReportOpen) return(false);
   int cw=(int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS,0);
   int ch=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,0);
   int w=RG_GUI_S(560), h=RG_GUI_S(270);
   if(w>cw-RG_GUI_S(20)) w=cw-RG_GUI_S(20);
   if(h>ch-RG_GUI_S(20)) h=ch-RG_GUI_S(20);
   int x=(cw-w)/2, y=(ch-h)/2;
   int bx=x+RG_GUI_S(188), by=y+RG_GUI_S(86);
   int bw=RG_GUI_S(118), bh=RG_GUI_S(24);
   return(mx>=bx && mx<=bx+bw && my>=by && my<=by+bh);
}

void OnChartEvent(
   const int id,
   const long &lparam,
   const double &dparam,
   const string &sparam)
{
   // HAMI: a clicked panel button must not stay in the dark "pressed" look.
   if(id==CHARTEVENT_OBJECT_CLICK && StringFind(sparam,RG_PREFIX)==0 &&
      ObjectFind(0,sparam)>=0 && ObjectGetInteger(0,sparam,OBJPROP_TYPE)==OBJ_BUTTON)
      ObjectSetInteger(0,sparam,OBJPROP_STATE,false);

   // Restore keyboard control only after a subsequent mouse interaction.
   // Restoring it on the next timer tick was too early on some MT4 builds,
   // allowing the terminal's native Backspace shortcut to delete chart objects.
   if(g_RG_BackspaceKeyboardRestorePending &&
      (id==CHARTEVENT_MOUSE_MOVE ||
       id==CHARTEVENT_CLICK ||
       id==CHARTEVENT_OBJECT_CLICK ||
       id==CHARTEVENT_OBJECT_DRAG ||
       id==CHARTEVENT_OBJECT_CHANGE))
   {
      ChartSetInteger(0,CHART_KEYBOARD_CONTROL,true);
      g_RG_BackspaceKeyboardRestorePending=false;
   }

   // Suppress MT4's native Backspace chart command outside Journal editors.
   // Keep keyboard control disabled until the next mouse interaction so MT4
   // cannot immediately run its native chart shortcut after this handler.
   if(id==CHARTEVENT_KEYDOWN && (int)lparam==8 &&
      g_RG_FocusEditName=="" &&
      !(g_RG_GUI_JournalDescriptionOpen && g_RG_GUI_JournalDescriptionEditFocused) &&
      !(g_RG_GUI_JournalReportOpen && g_RG_GUI_JournalReportEditFocused) &&
      !(g_RG_GUI_JournalEditType>=0 && g_RG_GUI_JournalEditFocused))
   {
      ChartSetInteger(0,CHART_KEYBOARD_CONTROL,false);
      g_RG_BackspaceKeyboardRestorePending=true;
      g_RG_LastBackspaceTick=GetTickCount();
      return;
   }
   // Locked builds keep the panel visible but ignore all chart controls.
   if(!RG_LicenseIsValid())
   {
      RG_LicenseApplyStatus();
      return;
   }

   //=================================================
   // MULTI-TP: TP PLAN WINDOW, PREVIEW CHIPS, POSITION OVERLAY
   //=================================================
   if(RG_OverlayEvent(id,lparam,dparam,sparam))
      return;

   //=================================================
   // JOURNAL CHECKLIST FOLLOWS MAIN CHART / INDICATOR RESIZE
   //=================================================
   if(id==CHARTEVENT_CHART_CHANGE && RG_JournalPreviewIsOpen())
   {
      RG_GUI_DeleteJournalRev2Objects();
      RG_GUI_CreateJournalPreviewPopup();
      ChartRedraw();
      return;
   }

   //=================================================
   // HELD RISK +/- BUTTON
   //=================================================
   if(id==CHARTEVENT_MOUSE_MOVE)
   {
      int mouseX=(int)lparam;
      int mouseY=(int)dparam;

      // Panel drag is handled first. It only activates from the header.
      // RG_GUI temporarily disables CHART_MOUSE_SCROLL during an active drag,
      // then restores the chart's previous scroll state on mouse release.
      // Risk +/- hold continues to work everywhere else.
      bool panelDragHandled=
         RG_GUI_HandlePanelMouseMove(
            mouseX,
            mouseY,
            sparam
         );

      RG_GUI_HandleRiskMouseHold(
         mouseX,
         mouseY,
         sparam
      );

      if(panelDragHandled)
         return;

      return;
   }

   //=================================================
   // JOURNAL DESCRIPTION CLICK-TO-FOCUS FALLBACK
   //=================================================
   // Some MT4 builds do not send CHARTEVENT_OBJECT_CLICK for OBJ_EDIT.
   // Detect clicks by chart coordinates so the custom editor always gains focus.
   if(id==CHARTEVENT_CLICK && g_RG_GUI_JournalDescriptionOpen &&
      ObjectFind(0,RG_GUI_JV_DESC_EDIT)>=0)
   {
      int dx=(int)ObjectGetInteger(0,RG_GUI_JV_DESC_EDIT,OBJPROP_XDISTANCE);
      int dy=(int)ObjectGetInteger(0,RG_GUI_JV_DESC_EDIT,OBJPROP_YDISTANCE);
      int dw=(int)ObjectGetInteger(0,RG_GUI_JV_DESC_EDIT,OBJPROP_XSIZE);
      int dh=(int)ObjectGetInteger(0,RG_GUI_JV_DESC_EDIT,OBJPROP_YSIZE);
      int mx=(int)lparam;
      int my=(int)dparam;
      if(mx>=dx && mx<=dx+dw && my>=dy && my<=dy+dh)
      {
         g_RG_GUI_JournalDescriptionEditFocused=true;
         ObjectSetInteger(0,RG_GUI_JV_DESC_EDIT,OBJPROP_SELECTED,false);
         ObjectSetInteger(0,RG_GUI_JV_DESC_EDIT,OBJPROP_SELECTABLE,false);
         ChartSetInteger(0,CHART_KEYBOARD_CONTROL,false);
         RG_GUI_JournalDescriptionRender();
         ChartRedraw();
         return;
      }
   }

   //=================================================
   // JOURNAL TRADE DESCRIPTION KEYBOARD INPUT - FIX12
   //=================================================
   // Description uses a protected editor. Once the field is clicked, this
   // handler owns Backspace/Delete/Enter and printable characters, so those
   // keys never reach the old chart-object deletion path.
   if(id==CHARTEVENT_KEYDOWN && g_RG_GUI_JournalDescriptionOpen && g_RG_GUI_JournalDescriptionEditFocused)
   {
      int k=(int)lparam;

      // Space (and other keys) would open MT4's quick symbol search bar. Keep the
      // chart's own keyboard shortcuts off while this editor owns the keyboard;
      // the previous setting is restored when the popup closes.
      ChartSetInteger(0,CHART_KEYBOARD_CONTROL,false);

      if(k==27) // ESC = cancel description edit
      {
         RG_GUI_DeleteJournalDescriptionPanel();
         RG_CreatePanel();
         RG_UpdateGUI();
         ChartRedraw();
         return;
      }

      if(k==13) // ENTER = newline; SAVE button commits the text
      {
         if(StringLen(g_RG_GUI_JournalDescriptionBuffer)<RG_GUI_DESCRIPTION_MAX)
            g_RG_GUI_JournalDescriptionBuffer += "\n";
         RG_GUI_JournalDescriptionRender();
         ChartRedraw();
         return;
      }

      if(k==8) // BACKSPACE
      {
         int n=StringLen(g_RG_GUI_JournalDescriptionBuffer);
         // StringSubstr(text,0,0) returns the WHOLE text in MQL4 (length 0 = "to the
         // end"), so the last remaining character was never removed.
         if(n<=1)
            g_RG_GUI_JournalDescriptionBuffer="";
         else
            g_RG_GUI_JournalDescriptionBuffer=StringSubstr(g_RG_GUI_JournalDescriptionBuffer,0,n-1);
         RG_GUI_JournalDescriptionRender();
         ChartRedraw();
         return;
      }

      if(k==46) // DELETE = delete the current description text
      {
         g_RG_GUI_JournalDescriptionBuffer="";
         RG_GUI_JournalDescriptionRender();
         ChartRedraw();
         return;
      }

      string ch=RG_GUI_JournalDescriptionKeyText(k,sparam);
      if(ch!="" && StringLen(g_RG_GUI_JournalDescriptionBuffer)<RG_GUI_DESCRIPTION_MAX)
      {
         g_RG_GUI_JournalDescriptionBuffer+=ch;
         RG_GUI_JournalDescriptionRender();
         ChartRedraw();
         return;
      }

      // Consume all other keyboard events while the Description editor has
      // focus. This is what prevents Backspace from deleting chart objects.
      return;
   }

   //=================================================
   // JOURNAL RENAME DIALOG KEYBOARD INPUT
   //=================================================
   if(id==CHARTEVENT_KEYDOWN)
   {
      if(RG_GUI_HandleJournalReportKeyDown(lparam)) return;
      if(RG_GUI_HandleJournalKeyDown(lparam,sparam))
      {
         if(lparam==13 && g_RG_GUI_JournalEditType>=0)
         {
            // Reuse the normal OK path below by committing directly here.
            string kn=RG_JournalClean(ObjectGetString(0,RG_GUI_JV_NAMEEDIT,OBJPROP_TEXT));
            if(kn!="")
            {
               if(g_RG_GUI_JournalEditIndex<0)
               {
                  if(g_RG_GUI_JournalEditType==0) RG_JournalAddCondition(kn);
                  else if(g_RG_GUI_JournalEditType==1) RG_JournalAddPattern(kn);
                  else if(g_RG_GUI_JournalEditType==2) RG_JournalAddTrigger(kn);
               }
               else
               {
                  if(g_RG_GUI_JournalEditType==0) RG_JournalRenameItem(g_RG_JournalConditions,g_RG_JournalConditionCount,g_RG_GUI_JournalEditIndex,kn);
                  else if(g_RG_GUI_JournalEditType==1) RG_JournalRenameItem(g_RG_JournalPatterns,g_RG_JournalPatternCount,g_RG_GUI_JournalEditIndex,kn);
                  else if(g_RG_GUI_JournalEditType==2) RG_JournalRenameItem(g_RG_JournalTriggers,g_RG_JournalTriggerCount,g_RG_GUI_JournalEditIndex,kn);
               }
            }
            RG_GUI_JournalRestoreChartObjects();
            ObjectDelete(0,RG_GUI_JV_CFG); ObjectDelete(0,RG_GUI_JV_CFG+"_T"); ObjectDelete(0,RG_GUI_JV_NAMEEDIT); ObjectDelete(0,RG_GUI_JV_OK); ObjectDelete(0,RG_GUI_JV_CANCEL); ObjectDelete(0,RG_GUI_JV_CLEAR);
            g_RG_GUI_JournalEditIndex=-1; g_RG_GUI_JournalEditType=-1; g_RG_GUI_JournalEditFocused=false;
            RG_CreatePanel();
            ChartRedraw();
         }
         return;
      }
   }

   //=================================================
   // OPEN POSITIONS SCROLLBAR
   //=================================================
   if(id==CHARTEVENT_OBJECT_CLICK)
   {
      // Restore Special Times cleanup action. Keep the current checklist
      // resize handling and all newer UI code intact.
      if(sparam==RG_GUI_TOOLS_PREFIX+"CLEAR_PAST_SPECIAL_TIMES")
      {
         RG_SpecialTimesClearPast();
         RG_SpecialTimesUpdate();
         ChartRedraw();
         return;
      }
      if(sparam==RG_GUI_POS_SCROLL_TRACK)
      {
         RG_GUI_HandlePositionScrollbarClick((int)dparam);
         return;
      }
   }

   if(id==CHARTEVENT_OBJECT_DRAG)
   {
      if(RG_GUI_HandlePositionScrollbarDrag(sparam))
         return;
   }

   //=================================================
   // PREVIEW LINE DRAG
   //=================================================
   // Entry / SL / TP preview lines are native MT4 chart
   // objects. Their final dragged price is delivered here.
   // Commit it to Runtime, then rebuild the preview and risk UI.
   if(id==CHARTEVENT_OBJECT_DRAG)
   {
      if(RG_TV_HandlePreviewDrag(sparam))
      {
         if(RG_RuntimePreviewActive())
         {
            RG_GUI_UpdateRiskInfo();
            RG_MainStatus(
               "Preview updated - drag Entry / SL / TP then SET"
            );
         }

         if(RG_JournalPreviewIsOpen())
         {
            RG_GUI_RefreshJournalPreviewState();
         }
         RG_UpdateGUI();
         RG_UpdateFooter();
         ChartRedraw();
         return;
      }
   }

   //=================================================
   // JOURNAL TRADE DESCRIPTION FINISH EDIT
   //=================================================
   if(id==CHARTEVENT_OBJECT_ENDEDIT && sparam==RG_GUI_JV_DESC_EDIT)
   {
      // HAMI10i: the box only SHOWS the end of the text; the buffer is the
      // single source of truth. Never read the box text back.
      return;
   }

   //=================================================
   // J-02 JOURNAL SETTINGS EDITS
   //=================================================
   if(id==CHARTEVENT_OBJECT_ENDEDIT)
   {
      for(int jsi=0;jsi<100;jsi++)
      {
         if(sparam==RG_GUI_JV_SCond(jsi) && jsi<g_RG_JournalConditionCount)
         { RG_JournalRenameItem(g_RG_JournalConditions,g_RG_JournalConditionCount,jsi,ObjectGetString(0,sparam,OBJPROP_TEXT)); return; }
         if(sparam==RG_GUI_JV_SPat(jsi) && jsi<g_RG_JournalPatternCount)
         { RG_JournalRenameItem(g_RG_JournalPatterns,g_RG_JournalPatternCount,jsi,ObjectGetString(0,sparam,OBJPROP_TEXT)); return; }
         if(sparam==RG_GUI_JV_STrg(jsi) && jsi<g_RG_JournalTriggerCount)
         { RG_JournalRenameItem(g_RG_JournalTriggers,g_RG_JournalTriggerCount,jsi,ObjectGetString(0,sparam,OBJPROP_TEXT)); return; }
      }
   }

   //=================================================
   // Special Times are saved by the custom KEYDOWN editor.
   //=================================================

   //=================================================
   // STANDARD MT4 OBJ_EDIT FINISH
   //=================================================
   if(id==CHARTEVENT_OBJECT_ENDEDIT)
   {
      if(RG_ST_PanelEndEdit(sparam))
         return;
   }

   //=================================================
   // J-03.1 JOURNAL REPORTING
   //=================================================
   if(id==CHARTEVENT_OBJECT_ENDEDIT)
   {
      if(sparam==RG_GUI_JV_REPORT_FROM)
      {
         g_RG_GUI_JournalReportFrom=ObjectGetString(0,sparam,OBJPROP_TEXT);
         g_RG_GUI_JournalDataPage=0;
         RG_GUI_UpdateJournalRangeSummary();
         if(g_RG_GUI_JournalReportOpen) RG_GUI_CreateJournalReportPanel();
         ChartRedraw();
         return;
      }
      if(sparam==RG_GUI_JV_REPORT_TO)
      {
         g_RG_GUI_JournalReportTo=ObjectGetString(0,sparam,OBJPROP_TEXT);
         g_RG_GUI_JournalDataPage=0;
         RG_GUI_UpdateJournalRangeSummary();
         if(g_RG_GUI_JournalReportOpen) RG_GUI_CreateJournalReportPanel();
         ChartRedraw();
         return;
      }
   }

   //=================================================
   // CLICK
   //=================================================

   // Some MT4 builds deliver the click on an OBJ_BUTTON as a chart click
   // when the overlay contains native OBJ_EDIT controls.  Keep a coordinate
   // fallback so EXPORT EXCEL cannot become a dead button.
   if(id==CHARTEVENT_CLICK && g_RG_GUI_JournalReportOpen)
   {
      int reportField=0;
      if(RG_JournalReportDateFieldHit((int)lparam,(int)dparam,reportField))
      {
         RG_JournalReportFocusField(reportField);
         return;
      }

      if(RG_JournalReportExportHit((int)lparam,(int)dparam))
      {
         RG_DoJournalExcelExport();
         return;
      }
   }

   if(id==CHARTEVENT_OBJECT_CLICK)
   {
      // HAMI10n: a click on one of the text lines counts as a click on the box.
      bool descBoxClick=(sparam==RG_GUI_JV_DESC_EDIT ||
                         (g_RG_GUI_JournalDescriptionOpen && StringFind(sparam,RG_GUI_JV_DESC_EDIT+"_L")==0));

      if(descBoxClick)
      {
         // FIX12: clicking the Description field gives it logical keyboard
         // focus. The object itself stays read-only; OnChartEvent owns the
         // actual text changes.
         g_RG_GUI_JournalDescriptionEditFocused=true;
         RG_GUI_JournalDescriptionRender();
         ChartRedraw();
         // Keep native OBJ_EDIT from stealing keyboard focus; our custom
         // CHARTEVENT_KEYDOWN handler owns the text buffer.
         ObjectSetInteger(0,RG_GUI_JV_DESC_EDIT,OBJPROP_SELECTABLE,false);
         ObjectSetInteger(0,RG_GUI_JV_DESC_EDIT,OBJPROP_SELECTED,false);
         ChartSetInteger(0,CHART_KEYBOARD_CONTROL,false);
         return;
      }

      // Journal report date fields use the native MT4 OBJ_EDIT editor.
      // Keep the object selectable/selected so MT4 itself receives keyboard
      // input. The previous version disabled SELECTABLE on click, which
      // prevented normal editing.
      if(sparam==RG_GUI_JV_REPORT_FROM || sparam==RG_GUI_JV_REPORT_TO)
      {
         RG_JournalReportFocusField(sparam==RG_GUI_JV_REPORT_FROM ? 1 : 2);
         return;
      }
      if(sparam==RG_GUI_JV_REPORT && !g_RG_GUI_JournalReportOpen)
      {
         // Open the report as an overlay on the existing Journal tab.
         // Do NOT rebuild the whole panel here: RG_CreatePanel() deletes the
         // object that generated this click and can delay the report until
         // the next chart/tab event.
         g_RG_GUI_JournalSettingsOpen=false;
         g_RG_GUI_JournalReportOpen=true;
         if(g_RG_GUI_JournalReportFrom=="") g_RG_GUI_JournalReportFrom=TimeToString(RG_JournalGetEarliestHistoryDate()>0?RG_JournalGetEarliestHistoryDate():TimeCurrent(),TIME_DATE);
         if(g_RG_GUI_JournalReportTo=="") g_RG_GUI_JournalReportTo=TimeToString(TimeCurrent(),TIME_DATE);
         g_RG_GUI_JournalReportEditField=0;
         g_RG_GUI_JournalReportEditFocused=false;
         g_RG_GUI_JournalDataPage=0;
         ChartSetInteger(0,CHART_KEYBOARD_CONTROL,true);
         RG_GUI_CreateJournalReportPanel();
         ChartRedraw();
         return;
      }
      if(sparam==RG_GUI_JV_REPORT_CLOSE)
      {
         g_RG_GUI_JournalReportOpen=false;
         g_RG_GUI_JournalReportEditField=0;
         g_RG_GUI_JournalReportEditFocused=false;
         RG_GUI_DeleteJournalReportObjects();
         ChartRedraw();
         return;
      }
      if(sparam==RG_GUI_JV_REPORT_TODAY)
      {
         g_RG_GUI_JournalReportFrom=TimeToString(TimeCurrent(),TIME_DATE);
         g_RG_GUI_JournalReportTo=g_RG_GUI_JournalReportFrom;
         g_RG_GUI_JournalDataPage=0;
         if(ObjectFind(0,RG_GUI_JV_REPORT_FROM)>=0) ObjectSetString(0,RG_GUI_JV_REPORT_FROM,OBJPROP_TEXT,g_RG_GUI_JournalReportFrom);
         if(ObjectFind(0,RG_GUI_JV_REPORT_TO)>=0) ObjectSetString(0,RG_GUI_JV_REPORT_TO,OBJPROP_TEXT,g_RG_GUI_JournalReportTo);
         RG_GUI_UpdateJournalRangeSummary();
         if(g_RG_GUI_JournalReportOpen) RG_GUI_CreateJournalReportPanel();
         ChartRedraw();
         return;
      }
      if(sparam==RG_GUI_JV_REPORT_WEEK || sparam==RG_GUI_JV_REPORT_MONTH || sparam==RG_GUI_JV_REPORT_ALL)
      {
         datetime now=TimeCurrent();
         if(sparam==RG_GUI_JV_REPORT_WEEK)
         {
            int dow=TimeDayOfWeek(now);
            int back=(dow==0 ? 6 : dow-1);
            datetime monday=now-back*86400;
            g_RG_GUI_JournalReportFrom=TimeToString(monday,TIME_DATE);
            g_RG_GUI_JournalReportTo=TimeToString(now,TIME_DATE);
         }
         else if(sparam==RG_GUI_JV_REPORT_MONTH)
         {
            string monthStart=StringFormat("%04d.%02d.01",TimeYear(now),TimeMonth(now));
            g_RG_GUI_JournalReportFrom=monthStart;
            g_RG_GUI_JournalReportTo=TimeToString(now,TIME_DATE);
         }
         else
         {
            datetime firstHistory=RG_JournalGetEarliestHistoryDate();
            g_RG_GUI_JournalReportFrom=TimeToString(firstHistory>0?firstHistory:now,TIME_DATE);
            g_RG_GUI_JournalReportTo=TimeToString(now,TIME_DATE);
         }
         g_RG_GUI_JournalDataPage=0;
         if(ObjectFind(0,RG_GUI_JV_REPORT_FROM)>=0) ObjectSetString(0,RG_GUI_JV_REPORT_FROM,OBJPROP_TEXT,g_RG_GUI_JournalReportFrom);
         if(ObjectFind(0,RG_GUI_JV_REPORT_TO)>=0) ObjectSetString(0,RG_GUI_JV_REPORT_TO,OBJPROP_TEXT,g_RG_GUI_JournalReportTo);
         RG_GUI_UpdateJournalRangeSummary();
         if(g_RG_GUI_JournalReportOpen) RG_GUI_CreateJournalReportPanel();
         ChartRedraw();
         return;
      }
      if(sparam==RG_GUI_JV_REPORT_PREV)
      {
         if(g_RG_GUI_JournalDataPage>0) g_RG_GUI_JournalDataPage--;
         RG_GUI_CreateJournalReportPanel();
         ChartRedraw();
         return;
      }
      if(sparam==RG_GUI_JV_REPORT_NEXT)
      {
         datetime fd=StrToTime(g_RG_GUI_JournalReportFrom), td=StrToTime(g_RG_GUI_JournalReportTo);
         if(fd<=0) fd=TimeCurrent()-30*86400; if(td<=0) td=TimeCurrent();
         RG_JournalRecord rrRows[]; int rrCount=RG_JournalLoadClosedRecords(rrRows,fd,td);
         int rrMax=(rrCount<=0?0:(rrCount-1)/20);
         if(g_RG_GUI_JournalDataPage<rrMax) g_RG_GUI_JournalDataPage++;
         RG_GUI_CreateJournalReportPanel();
         ChartRedraw();
         return;
      }
      if(sparam==RG_GUI_JV_REPORT_GEN)
      {
         RG_DoJournalExcelExport();
         return;
      }

      if(sparam==RG_GUI_JV_DESC_SAVE)
      {
         string d=g_RG_GUI_JournalDescriptionBuffer;
         RG_JournalSetDescription(g_RG_GUI_JournalDescriptionTicket,d);
         RG_GUI_DeleteJournalDescriptionPanel();
         RG_CreatePanel();
         RG_UpdateGUI();
         ChartRedraw();
         return;
      }
      if(sparam==RG_GUI_JV_DESC_SKIP)
      {
         RG_GUI_DeleteJournalDescriptionPanel();
         RG_CreatePanel();
         RG_UpdateGUI();
         ChartRedraw();
         return;
      }

      if(sparam==RG_GUI_TRADE_TAB)
      {
         g_RG_GUI_ToolsOpen=false;
         g_RG_GUI_JournalTabOpen=false;
         // Persist the selected main tab so a timeframe/symbol chart
         // reinitialization restores TRADE instead of the previous tab.
         RG_GUI_SaveToolsPreferences();
         RG_CreatePanel();
         return;
      }
      if(sparam==RG_GUI_TOOLS_TAB)
      {
         g_RG_GUI_ToolsOpen=true;
         g_RG_GUI_JournalTabOpen=false;
         // Persist the selected main tab so a timeframe/symbol chart
         // reinitialization restores TOOLS when that is the user's choice.
         RG_GUI_SaveToolsPreferences();
         RG_CreatePanel();
         return;
      }
       if(sparam==RG_GUI_JOURNAL_TAB)
       {
          RG_GUI_ToggleJournalTab();
          return;
       }
      //=================================================
      // J-02 REV2 JOURNAL CONTROLS
      //=================================================
      if(sparam==RG_GUI_JV_ADD)
      {
         g_RG_GUI_JournalEditIndex=-1;
         g_RG_GUI_JournalEditType=g_RG_GUI_JournalConfigMode;
         RG_GUI_CreateJournalRenameDialog();
         ChartRedraw();
         return;
      }
      if(sparam==RG_GUI_JV_NAMEEDIT)
      {
         g_RG_GUI_JournalEditFocused=true;
         g_RG_GUI_JournalEditBuffer=ObjectGetString(0,RG_GUI_JV_NAMEEDIT,OBJPROP_TEXT);
         return;
      }
      if(sparam==RG_GUI_JV_CLEAR)
      {
         g_RG_GUI_JournalEditFocused=true;
         g_RG_GUI_JournalEditReplaceFirst=false;
         RG_GUI_JournalSetEditText("");
         return;
      }
      if(sparam==RG_GUI_JV_OK)
      {
         string nm=RG_JournalClean(ObjectGetString(0,RG_GUI_JV_NAMEEDIT,OBJPROP_TEXT));
         if(nm!="")
         {
            if(g_RG_GUI_JournalEditIndex<0)
            {
               if(g_RG_GUI_JournalEditType==0) RG_JournalAddCondition(nm);
               else if(g_RG_GUI_JournalEditType==1) RG_JournalAddPattern(nm);
               else if(g_RG_GUI_JournalEditType==2) RG_JournalAddTrigger(nm);
            }
            else
            {
               if(g_RG_GUI_JournalEditType==0) RG_JournalRenameItem(g_RG_JournalConditions,g_RG_JournalConditionCount,g_RG_GUI_JournalEditIndex,nm);
               else if(g_RG_GUI_JournalEditType==1) RG_JournalRenameItem(g_RG_JournalPatterns,g_RG_JournalPatternCount,g_RG_GUI_JournalEditIndex,nm);
               else if(g_RG_GUI_JournalEditType==2) RG_JournalRenameItem(g_RG_JournalTriggers,g_RG_JournalTriggerCount,g_RG_GUI_JournalEditIndex,nm);
            }
         }
         RG_GUI_JournalRestoreChartObjects();
         ObjectDelete(0,RG_GUI_JV_CFG); ObjectDelete(0,RG_GUI_JV_CFG+"_T"); ObjectDelete(0,RG_GUI_JV_NAMEEDIT); ObjectDelete(0,RG_GUI_JV_OK); ObjectDelete(0,RG_GUI_JV_CANCEL); ObjectDelete(0,RG_GUI_JV_CLEAR);
         g_RG_GUI_JournalEditIndex=-1; g_RG_GUI_JournalEditType=-1; g_RG_GUI_JournalEditFocused=false;
         RG_CreatePanel();
         ChartRedraw();
         return;
      }
      if(sparam==RG_GUI_JV_CANCEL)
      {
         RG_GUI_JournalRestoreChartObjects();
         ObjectDelete(0,RG_GUI_JV_CFG); ObjectDelete(0,RG_GUI_JV_CFG+"_T"); ObjectDelete(0,RG_GUI_JV_NAMEEDIT); ObjectDelete(0,RG_GUI_JV_OK); ObjectDelete(0,RG_GUI_JV_CANCEL); ObjectDelete(0,RG_GUI_JV_CLEAR);
         g_RG_GUI_JournalEditIndex=-1; g_RG_GUI_JournalEditType=-1; g_RG_GUI_JournalEditFocused=false;
         ChartRedraw();
         return;
      }
      if(sparam==RG_GUI_JV_ON)
      {
         RG_JournalToggleEnabled();
         RG_CreatePanel();
         return;
      }
      if(sparam==RG_GUI_JV_ENTRY_MODE)
      {
         RG_JournalToggleEntryMode();
         RG_CreatePanel();
         return;
      }
      if(sparam==RG_GUI_JV_AFTER_SAVE || sparam==RG_GUI_JV_AFTER_SKIP)
      {
         bool saveAfter=(sparam==RG_GUI_JV_AFTER_SAVE);
         int afterTicket=RG_JournalFinishAfterEntry(saveAfter);
         RG_GUI_DeleteJournalRev2Objects();
         if(afterTicket>0) RG_GUI_OpenJournalDescription(afterTicket);
         RG_CreatePanel();
         ChartRedraw();
         return;
      }
      if(sparam==RG_GUI_JV_CFG)
      {
         g_RG_GUI_JournalSettingsOpen=!g_RG_GUI_JournalSettingsOpen;
         RG_UpdateGUI();
         ChartRedraw();
         return;
      }
      if(sparam==RG_GUI_JV_CLOSE)
      {
         g_RG_GUI_JournalSettingsOpen=false;
         RG_UpdateGUI();
         ChartRedraw();
         return;
      }
      // Settings category tabs.
      if(sparam==RG_GUI_JV_MODE+"0" || sparam==RG_GUI_JV_MODE+"1" || sparam==RG_GUI_JV_MODE+"2")
      {
         g_RG_GUI_JournalConfigMode=(int)StringToInteger(StringSubstr(sparam,StringLen(RG_GUI_JV_MODE)));
         g_RG_GUI_JournalConfigPage=0;
         RG_CreatePanel();
         return;
      }
      for(int jei=0;jei<100;jei++)
      {
         if(sparam==RG_GUI_JV_Edit(jei))
         {
            g_RG_GUI_JournalEditIndex=jei;
            g_RG_GUI_JournalEditType=g_RG_GUI_JournalConfigMode;
            RG_GUI_CreateJournalRenameDialog();
            ChartRedraw();
            return;
         }
         if(sparam==RG_GUI_JV_Del(jei))
         {
            if(g_RG_GUI_JournalConfigMode==0 && jei<g_RG_JournalConditionCount) RG_JournalDeleteItem(g_RG_JournalConditions,g_RG_JournalConditionCount,jei);
            else if(g_RG_GUI_JournalConfigMode==1 && jei<g_RG_JournalPatternCount) RG_JournalDeleteItem(g_RG_JournalPatterns,g_RG_JournalPatternCount,jei);
            else if(g_RG_GUI_JournalConfigMode==2 && jei<g_RG_JournalTriggerCount) RG_JournalDeleteItem(g_RG_JournalTriggers,g_RG_JournalTriggerCount,jei);
            RG_CreatePanel();
            return;
         }
      }
      if(sparam==RG_GUI_JV_PREV || sparam==RG_GUI_JV_NEXT)
      {
         int count=(g_RG_GUI_JournalConfigMode==0?g_RG_JournalConditionCount:(g_RG_GUI_JournalConfigMode==1?g_RG_JournalPatternCount:g_RG_JournalTriggerCount));
         int maxPage=(count<=0?0:(count-1)/6);
         if(sparam==RG_GUI_JV_PREV && g_RG_GUI_JournalConfigPage>0) g_RG_GUI_JournalConfigPage--;
         if(sparam==RG_GUI_JV_NEXT && g_RG_GUI_JournalConfigPage<maxPage) g_RG_GUI_JournalConfigPage++;
         RG_CreatePanel();
         return;
      }
      // Collapse / expand the entry checklist.
      if(sparam==RG_GUI_JV_PREFIX+"COLL")
      {
         RG_GUI_JournalChecklistToggle();
         RG_GUI_DeleteJournalRev2Objects();
         RG_GUI_CreateJournalPreviewPopup();
         ChartRedraw();
         return;
      }
      // Small page controls in the preview drawer.
      if(sparam==RG_GUI_JV_PREFIX+"PP" || sparam==RG_GUI_JV_PREFIX+"PN")
      {
         int maxp=(g_RG_JournalPatternCount<=0?0:(g_RG_JournalPatternCount-1)/3);
         if(sparam==RG_GUI_JV_PREFIX+"PP" && g_RG_GUI_JournalPreviewPatPage>0) g_RG_GUI_JournalPreviewPatPage--;
         if(sparam==RG_GUI_JV_PREFIX+"PN" && g_RG_GUI_JournalPreviewPatPage<maxp) g_RG_GUI_JournalPreviewPatPage++;
         RG_GUI_DeleteJournalRev2Objects(); RG_GUI_CreateJournalPreviewPopup(); return;
      }
      if(sparam==RG_GUI_JV_PREFIX+"TPP" || sparam==RG_GUI_JV_PREFIX+"TPN")
      {
         int maxp=(g_RG_JournalTriggerCount<=0?0:(g_RG_JournalTriggerCount-1)/3);
         if(sparam==RG_GUI_JV_PREFIX+"TPP" && g_RG_GUI_JournalPreviewTrgPage>0) g_RG_GUI_JournalPreviewTrgPage--;
         if(sparam==RG_GUI_JV_PREFIX+"TPN" && g_RG_GUI_JournalPreviewTrgPage<maxp) g_RG_GUI_JournalPreviewTrgPage++;
         RG_GUI_DeleteJournalRev2Objects(); RG_GUI_CreateJournalPreviewPopup(); return;
      }
      if(sparam==RG_GUI_JV_PREFIX+"CPP" || sparam==RG_GUI_JV_PREFIX+"CPN")
      {
         int maxp=(g_RG_JournalConditionCount<=0?0:(g_RG_JournalConditionCount-1)/3);
         if(sparam==RG_GUI_JV_PREFIX+"CPP" && g_RG_GUI_JournalPreviewCondPage>0) g_RG_GUI_JournalPreviewCondPage--;
         if(sparam==RG_GUI_JV_PREFIX+"CPN" && g_RG_GUI_JournalPreviewCondPage<maxp) g_RG_GUI_JournalPreviewCondPage++;
         RG_GUI_DeleteJournalRev2Objects(); RG_GUI_CreateJournalPreviewPopup(); return;
      }
      for(int jpi=0;jpi<100;jpi++)
      {
         if(sparam==RG_GUI_JV_Pat(jpi) && jpi<g_RG_JournalPatternCount)
         { RG_JournalTogglePattern(jpi); RG_GUI_RefreshJournalPreviewState(); ChartRedraw(); return; }
         if(sparam==RG_GUI_JV_Trg(jpi) && jpi<g_RG_JournalTriggerCount)
         { RG_JournalToggleTrigger(jpi); RG_GUI_RefreshJournalPreviewState(); ChartRedraw(); return; }
      }
      for(int jti=0;jti<9;jti++)
      {
         if(sparam==RG_GUI_JV_TFItem(jti))
         { RG_JournalToggleTF(jti); RG_GUI_RefreshJournalPreviewState(); ChartRedraw(); return; }
      }
      for(int jci=0;jci<100;jci++)
      {
         if(sparam==RG_GUI_JV_Cond(jci))
         { RG_JournalToggleCondition(jci); RG_GUI_RefreshJournalPreviewState(); ChartRedraw(); return; }
      }
      //=================================================
      // MARKET SESSIONS CONTROLS
      //=================================================
      if(sparam==RG_GUI_SessionControlName("SECTION"))
      {
         RG_GUI_ToggleSessionsSection();
         return;
      }
      if(sparam==RG_GUI_SessionControlName("ON_VALUE"))
      {
         RG_GUI_ToggleSessionsEnabled();
         return;
      }
      if(sparam==RG_GUI_SessionControlName("CURRENT_VALUE"))
      {
         RG_GUI_ToggleSessionsCurrent();
         return;
      }
      if(sparam==RG_GUI_SessionControlName("PAST_VALUE"))
      {
         RG_GUI_ToggleSessionsPast();
         return;
      }
      if(sparam==RG_GUI_SessionControlName("FUTURE_ON_VALUE"))
      {
         RG_GUI_ToggleSessionsFutureEnabled();
         return;
      }
      if(sparam==RG_GUI_SessionControlName("FUTURE_VALUE"))
      {
         RG_GUI_CycleSessionsFuture();
         return;
      }
      if(sparam==RG_GUI_SessionControlName("LABELS_VALUE"))
      {
         RG_GUI_ToggleSessionsLabels();
         return;
      }

      if(sparam==RG_GUI_ST_SpecialTimesSectionName())
      {
         RG_GUI_ToggleSpecialTimes();
         return;
      }
      // ALL ON / ALL OFF = master switch of every Special Times line
      if(sparam==RG_GUI_ST_MasterName())
      {
         RG_SpecialTimesSetMaster(!RG_SpecialTimesMasterOn());
         RG_GUI_UpdateToolsPanel();
         ChartRedraw();
         return;
      }
      //=================================================
      // NEWS CONTROLS
      //=================================================
      if(sparam==RG_GUI_NewsSectionName())
      {
         RG_GUI_ToggleNewsPanel();
         return;
      }
      if(sparam==RG_GUI_JournalSectionName())
      {
         RG_GUI_ToggleJournal();
         return;
      }
      if(sparam==RG_GUI_NewsEnableName())
      {
         RG_GUI_ToggleNews();
         return;
      }
      if(sparam==RG_GUI_NewsCurrencyName())
      {
         RG_GUI_CycleNewsCurrency();
         return;
      }
      if(sparam==RG_GUI_NewsImpactName())
      {
         RG_GUI_CycleNewsImpact();
         return;
      }
      if(sparam==RG_GUI_NewsDoneName())
      {
         RG_GUI_FinishNewsSelector();
         return;
      }
      for(int nci=0;nci<9;nci++)
      {
         if(sparam==RG_GUI_NewsCurrencyItemName(nci))
         {
            RG_GUI_ToggleNewsCurrency(nci);
            return;
         }
      }
      for(int nii=0;nii<4;nii++)
      {
         if(sparam==RG_GUI_NewsImpactItemName(nii))
         {
            RG_GUI_SelectNewsImpact(nii);
            return;
         }
      }
      if(sparam==RG_GUI_ST_DisplayWindowName())
      {
         RG_ST_DisplayWindowMode mode=RG_SpecialTimesGetDisplayWindow();
         mode=(mode==RG_ST_DISPLAY_MAIN_CHART ? RG_ST_DISPLAY_FIRST_INDICATOR : RG_ST_DISPLAY_MAIN_CHART);
         RG_SpecialTimesSetDisplayWindow(mode);
         RG_GUI_UpdateToolsPanel();
         return;
      }
      if(sparam==RG_GUI_ST_LabelModeName())
      {
         RG_ST_LabelDisplayMode mode=RG_SpecialTimesGetLabelMode();
         mode=(mode==RG_ST_LABEL_TIME_AND_LABEL ? RG_ST_LABEL_TIME_ONLY : RG_ST_LABEL_TIME_AND_LABEL);
         RG_SpecialTimesSetLabelMode(mode);
         RG_GUI_UpdateToolsPanel();
         return;
      }

      for(int sti2=0;sti2<10;sti2++)
      {
         if(sparam==RG_GUI_ST_EnableName(sti2))
         {
            RG_SpecialTimesToggleEvent(sti2);
            RG_GUI_UpdateToolsPanel();
            return;
         }
      }
      // Time / Label fields are standard MT4 OBJ_EDIT controls.
      // MT4 handles focus and typing natively; saving occurs on ENDEDIT.
      // PANEL TITLE = collapse / expand the complete panel
      if(sparam==RG_GUI_PANEL_TOGGLE || sparam==RG_GUI_HEADER_LOGO ||
         StringFind(sparam,RG_PREFIX+"FX_HDR")==0)
      {
         if(RG_GUI_ConsumePanelToggleClick())
            return;

         RG_GUI_TogglePanel();
         return;
      }

      // LINK = stop-loss moves of a split position apply to all its parts
      if(sparam==RG_GUI_LINK_BTN)
      {
         RG_SplitSetLinkEnabled(!RG_SplitLinkEnabled());
         RG_GUI_UpdateLinkButton();
         RG_MainStatus(RG_SplitLinkEnabled() ? "LINK ON - SL moves apply to all parts" : "LINK OFF - each part alone");
         ChartRedraw();
         return;
      }

      // RULES card (TOOLS tab): profiles, auto RF distance, TP1 / TP2 actions
      if(RG_GUI_HandleRulesClick(sparam))
         return;

      // ZONES = live zones of open positions on / off
      if(sparam==RG_GUI_LVZ_BTN)
      {
         RG_TV_SetLiveZonesEnabled(!RG_TV_LiveZonesEnabled());
         RG_GUI_UpdateLiveZonesButton();
         RG_ProcessLiveZones();
         ChartRedraw();
         return;
      }

      // OPEN POSITIONS = collapse / expand section
      if(sparam==RG_GUI_SECTION_TOGGLE)
      {
         RG_GUI_TogglePositions();
         RG_UpdateGUI();
         RG_UpdateFooter();
         return;
      }

      // BUY = MARKET PREVIEW ONLY
      if(sparam==RG_GUI_BUY)
      {
         RG_ClearPendingMode();

         if(!RG_GUI_CreateRiskPreview(OP_BUY))
         {
            RG_MainStatus("BUY Preview failed - ATR/risk unavailable");
            return;
         }

         RG_MainStatus("BUY Preview - drag Entry / SL / TP then SET");
         RG_JournalBeginPreview(OP_BUY);
         RG_TV_ShowPreview(OP_BUY);
         RG_GUI_UpdateRiskInfo();
         return;
      }

      // SELL = MARKET PREVIEW ONLY
      if(sparam==RG_GUI_SELL)
      {
         RG_ClearPendingMode();

         if(!RG_GUI_CreateRiskPreview(OP_SELL))
         {
            RG_MainStatus("SELL Preview failed - ATR/risk unavailable");
            return;
         }

         RG_MainStatus("SELL Preview - drag Entry / SL / TP then SET");
         RG_JournalBeginPreview(OP_SELL);
         RG_TV_ShowPreview(OP_SELL);
         RG_GUI_UpdateRiskInfo();
         return;
      }

      // PENDING BUY: direction only; STOP/LIMIT is automatic.
      // V2: initial preview is captured from the current Ask exactly once.
      if(sparam==RG_GUI_PENDING_BUY)
      {
         if(!RG_CreatePendingPreview(OP_BUY))
         {
            RG_MainStatus("Pending BUY Preview failed - ATR/risk unavailable");
            return;
         }

         RG_MainStatus("Pending BUY Preview - drag Entry / SL / TP then SET");
         RG_JournalBeginPreview(OP_BUY);
         return;
      }

      // PENDING SELL: direction only; STOP/LIMIT is automatic.
      // V2: initial preview is captured from the current Bid exactly once.
      if(sparam==RG_GUI_PENDING_SELL)
      {
         if(!RG_CreatePendingPreview(OP_SELL))
         {
            RG_MainStatus("Pending SELL Preview failed - ATR/risk unavailable");
            return;
         }

         RG_MainStatus("Pending SELL Preview - drag Entry / SL / TP then SET");
         RG_JournalBeginPreview(OP_SELL);
         return;
      }

      // PRICE / PIPS toggle
      if(sparam==RG_GUI_MODE)
      {
         RG_GUI_ToggleProtectionMode();

         if(RG_RuntimePreviewActive())
         {
            RG_TV_ShowPreview(
               RG_RuntimePreviewDirection()
            );

            RG_MainStatus(
               "Preview mode changed - review then SET"
            );
         }

         return;
      }

      // Risk value minus / plus
      if(sparam==RG_GUI_RISK_MINUS)
      {
         RG_GUI_AdjustRisk(-1);
         if(RG_RuntimePreviewActive())
            RG_TV_ShowPreview(RG_RuntimePreviewDirection());
         RG_MainStatus("Risk decreased");
         return;
      }

      if(sparam==RG_GUI_RISK_PLUS)
      {
         RG_GUI_AdjustRisk(1);
         if(RG_RuntimePreviewActive())
            RG_TV_ShowPreview(RG_RuntimePreviewDirection());
         RG_MainStatus("Risk increased");
         return;
      }

      if(sparam==RG_GUI_RISK_PERCENT)
      {
         RG_GUI_SetRiskMode(RG_RISK_PERCENT);
         if(RG_RuntimePreviewActive())
            RG_TV_ShowPreview(RG_RuntimePreviewDirection());
         RG_MainStatus("Risk mode: %");
         return;
      }

      if(sparam==RG_GUI_RISK_DOLLAR)
      {
         RG_GUI_SetRiskMode(RG_RISK_DOLLAR);
         if(RG_RuntimePreviewActive())
            RG_TV_ShowPreview(RG_RuntimePreviewDirection());
         RG_MainStatus("Risk mode: $");
         return;
      }

      if(sparam==RG_GUI_RISK_LOT)
      {
         RG_GUI_SetRiskMode(RG_RISK_LOT);
         if(RG_RuntimePreviewActive())
            RG_TV_ShowPreview(RG_RuntimePreviewDirection());
         RG_MainStatus("Risk mode: Lot");
         return;
      }

      // CANCEL = clear preview, no order
      if(sparam==RG_GUI_CANCEL)
      {
         RG_JournalEndPreview();
         RG_ClearPendingMode();
         RG_RuntimeClearPreview();
         RG_RuntimeClearPreviewSnapshot();
         RG_ClearMainPreviewState();
         RG_TrailingSetupClose();
         RG_TV_DeleteTradeVisualization();
         RG_GUI_DeleteJournalRev2Objects();
         RG_CreatePanel();

         RG_SetEditText(
            RG_GUI_ENTRY_INPUT,
            ""
         );

         RG_SetEditText(
            RG_GUI_SL_INPUT,
            ""
         );

         RG_SetEditText(
            RG_GUI_TP_INPUT,
            ""
         );

         RG_GUI_UpdateRiskInfo();

         RG_MainStatus(
            "Preview cancelled"
         );

         RG_UpdateGUI();
         RG_UpdateFooter();

         return;
      }

      // SET = EXECUTE SELECTED PREVIEW
      if(sparam==RG_GUI_SET)
      {
         int direction=RG_RuntimePreviewDirection();

         if(direction!=OP_BUY && direction!=OP_SELL)
         {
            RG_MainStatus("SET: select BUY / SELL or PENDING first");
            return;
         }

         // HAMI10zM: Journal ON + BEFORE entry = no trade until the Entry
         // Journal Checklist is filled in; the checklist is opened to show it.
         string jMissing=RG_JournalChecklistMissing();

         if(jMissing!="")
         {
            g_RG_JournalForceOpen=true;
            RG_GUI_JournalChecklistRebuild();
            RG_MainStatus("SET blocked: fill the Entry Journal Checklist ("+jMissing+")");
            return;
         }

         RG_MainStatus("SET: validating...");

         // HAMI10zL: SET timing (logged only when the SET is slow).
         uint setT0=GetTickCount();
         uint setSendMs=0;
         RG_PerfResetSet();

         if(!RG_GUI_ApplySettings())
         {
            if(g_RG_MinLotNotAllowed)
               RG_MainStatus("SET blocked: NOT ALLOWED - "+RG_GUI_NotAllowedReason());
            else
               RG_MainStatus("SET failed: check Preview / Risk / ATR");
            return;
         }

         int ticket=-1;
         uint setValMs=GetTickCount()-setT0;

         if(g_RG_PendingPreview &&
            g_RG_PendingDirection==direction)
         {
            double entry=RG_RuntimePreviewEntry();
            double sl=RG_RuntimePreviewSL();

            double lot=RG_GUI_CalculateRiskLot(
               direction,entry,sl
            );

            int pendingType=RG_DetectPendingType(
               direction,entry
            );

            if(pendingType<0)
            {
               RG_MainStatus(
                  "Pending SET failed: Entry must be above/below market"
               );
               RG_TV_ShowPreview(direction);
               return;
            }

            if(lot<=0.0)
            {
               if(g_RG_MinLotNotAllowed)
                  RG_MainStatus("SET blocked: NOT ALLOWED - "+RG_GUI_NotAllowedReason());
               else
                  RG_MainStatus("Pending SET failed: invalid allowed lot");
               RG_TV_ShowPreview(direction);
               return;
            }

            RG_MainStatus(
               "SET: Sending "+
               RG_PendingTypeName(pendingType)+
               "..."
            );

            // One pending order per TP (a single one when the volume cannot
            // be divided or only one TP exists).
            uint pendT0=GetTickCount();

            ticket=RG_SendPendingSplit(
               pendingType,
               lot,
               entry,
               sl
            );

            setSendMs=GetTickCount()-pendT0;

            if(ticket>0)
            {
               if(RG_JournalEnabled() && RG_JournalEntryMode()==0)
               {
                  if(OrderSelect(ticket,SELECT_BY_TICKET,MODE_TRADES))
                     RG_JournalAttachEntryMeta(ticket,OrderOpenPrice(),OrderStopLoss(),OrderTakeProfit(),(g_RG_SplitLastTotal>0.0 ? g_RG_SplitLastTotal : OrderLots()));
               }
               RG_JournalEndPreview();
               if(RG_JournalEnabled() && RG_JournalEntryMode()==1)
                  RG_JournalBeginAfterEntry(ticket,direction);
               RG_RuntimeClearPreview();
               RG_RuntimeClearPreviewSnapshot();
               RG_ClearMainPreviewState();
               RG_TrailingSetupClose();
   RG_TV_DeleteTradeVisualization();
               // The Preview ends here: native MT4 levels show the orders.
               RG_ClearPendingMode();
               RG_GUI_DeleteJournalRev2Objects();
               RG_CreatePanel();
               if(!RG_JournalEnabled() || RG_JournalEntryMode()==0) RG_GUI_OpenJournalDescription(ticket);

               RG_MainStatus(
                  RG_PendingTypeName(pendingType)+
                  " #"+
                  IntegerToString(ticket)
               );
            }
            else
            {
               RG_MainStatus(
                  "Pending order failed - SET retry available"
               );
               RG_TV_ShowPreview(direction);
            }
         }
         else
         {
            // One order per TP (a single order when the volume cannot be
            // divided or only one TP exists).
            if(direction==OP_BUY)
               RG_MainStatus("SET: Sending BUY...");
            else
               RG_MainStatus("SET: Sending SELL...");

            uint mktT0=GetTickCount();

            ticket=RG_SendMarketSplit(direction);

            setSendMs=GetTickCount()-mktT0;

            if(ticket>0)
            {
               if(RG_JournalEnabled() && RG_JournalEntryMode()==0)
               {
                  if(OrderSelect(ticket,SELECT_BY_TICKET,MODE_TRADES))
                     RG_JournalAttachEntryMeta(ticket,OrderOpenPrice(),OrderStopLoss(),OrderTakeProfit(),(g_RG_SplitLastTotal>0.0 ? g_RG_SplitLastTotal : OrderLots()));
               }
               RG_JournalEndPreview();
               if(RG_JournalEnabled() && RG_JournalEntryMode()==1)
                  RG_JournalBeginAfterEntry(ticket,direction);
               RG_RuntimeClearPreview();
               RG_RuntimeClearPreviewSnapshot();
               RG_ClearMainPreviewState();
               RG_TrailingSetupClose();
   RG_TV_DeleteTradeVisualization();
               RG_EnableNativeTradeLevels();
               // The Preview ends here: native MT4 levels show the positions.
               RG_ClearPendingMode();
               RG_GUI_DeleteJournalRev2Objects();
               RG_CreatePanel();
               if(!RG_JournalEnabled() || RG_JournalEntryMode()==0) RG_GUI_OpenJournalDescription(ticket);

               RG_MainStatus(
                  (direction==OP_BUY ? "BUY Opened #" : "SELL Opened #")+
                  IntegerToString(ticket)
               );
            }
            else
            {
               RG_MainStatus("Order failed - SET retry available");
               RG_TV_ShowPreview(direction);
            }
         }

         RG_ProcessPositionManager();

         if(ticket>0)
            RG_CreatePanel();
         else
         {
            RG_UpdateGUI();
            RG_UpdateFooter();
         }

         if(ticket>0)
            g_RG_JournalForceOpen=false;

         uint setTotalMs=GetTickCount()-setT0;

         if(setTotalMs>=700)
            Print("HAMI PERF SET total ",IntegerToString((int)setTotalMs)," ms: validate=",IntegerToString((int)setValMs),
                  " send+protect=",IntegerToString((int)setSendMs),
                  " (orderSend=",IntegerToString((int)g_RG_PerfSendMs),
                  " wait=",IntegerToString((int)g_RG_PerfWaitMs),
                  " protect=",IntegerToString((int)g_RG_PerfProtectMs),
                  ") panel+journal=",IntegerToString((int)(setTotalMs-setValMs-setSendMs)));

         return;
      }

      // Position P/L display: toggle dollars <-> percent of account balance.
      if(RG_GUI_IsPositionObject(
         sparam,RG_GUI_POS_PL))
      {
         RG_GUI_TogglePositionPL();
         RG_UpdateGUI();
         RG_UpdateFooter();
         return;
      }

      // Position BE
      if(RG_GUI_IsPositionObject(
         sparam,RG_GUI_POS_BE))
      {
         int ticket=
            RG_GUI_TicketFromPositionObject(
               sparam,RG_GUI_POS_BE
            );

         if(ticket>0)
         {
            int beDone=0,beTotal=0;

            if(RG_PanelMoveLinked(ticket,false,beDone,beTotal))
               RG_MainStatus(
                  "BE applied"+RG_PanelPartsText(beDone,beTotal)
               );
            else
               RG_MainStatus(
                  "BE failed - check position state"
               );
         }

         RG_UpdateGUI();
         RG_UpdateFooter();

         return;
      }

      // Position RiskFree
      if(RG_GUI_IsPositionObject(
         sparam,RG_GUI_POS_RF))
      {
         int ticket=
            RG_GUI_TicketFromPositionObject(
               sparam,RG_GUI_POS_RF
            );

         if(ticket>0)
         {
            int rfDone=0,rfTotal=0;

            if(RG_PanelMoveLinked(ticket,true,rfDone,rfTotal))
               RG_MainStatus(
                  "RF applied"+RG_PanelPartsText(rfDone,rfTotal)
               );
            else
               RG_MainStatus(
                  "RF failed - position/broker distance not valid"
               );
         }

         RG_ProcessPositionManager();
         RG_UpdateGUI();
         RG_UpdateFooter();

         return;
      }

      // Fast partial close: one third of CURRENT lots
      if(RG_GUI_IsPositionObject(
         sparam,RG_GUI_POS_THIRD))
      {
         int ticket=
            RG_GUI_TicketFromPositionObject(
               sparam,RG_GUI_POS_THIRD
            );

         if(ticket>0)
         {
            if(RG_CloseOneThird(ticket))
               RG_MainStatus("1/3 closed");
            else
               RG_MainStatus("1/3 close failed - lot step/min lot");
         }

         RG_ProcessPositionManager();
         RG_UpdateGUI();
         RG_UpdateFooter();
         return;
      }

      // Fast partial close: one half of CURRENT lots
      if(RG_GUI_IsPositionObject(
         sparam,RG_GUI_POS_HALF))
      {
         int ticket=
            RG_GUI_TicketFromPositionObject(
               sparam,RG_GUI_POS_HALF
            );

         if(ticket>0)
         {
            if(RG_CloseHalf(ticket))
               RG_MainStatus("1/2 closed");
            else
               RG_MainStatus("1/2 close failed - lot step/min lot");
         }

         RG_ProcessPositionManager();
         RG_UpdateGUI();
         RG_UpdateFooter();
         return;
      }

      // Position close
      if(RG_GUI_IsPositionObject(
         sparam,RG_GUI_POS_CLOSE))
      {
         int ticket=
            RG_GUI_TicketFromPositionObject(
               sparam,RG_GUI_POS_CLOSE
            );

         if(ticket>0)
         {
            // The X button of a PENDING row is "CANCEL ORDER".
            bool isPending=
               (OrderSelect(ticket,SELECT_BY_TICKET) &&
                RG_GUI_IsPendingType(OrderType()));

            if(isPending)
            {
               if(RG_CancelPendingOrder(ticket))
                  RG_MainStatus(
                     (g_RG_LastCancelTotal>1 ?
                      "Pending order cancelled ("+IntegerToString(g_RG_LastCancelTotal)+" parts)" :
                      "Pending order cancelled")
                  );
               else
                  RG_MainStatus(
                     (g_RG_LastCancelTotal>1 ?
                      "Cancelled "+IntegerToString(g_RG_LastCancelDone)+" of "+
                      IntegerToString(g_RG_LastCancelTotal)+" parts - click again for the rest" :
                      "Cancel failed")
                  );
            }
            else
            if(RG_ClosePosition(ticket))
               RG_MainStatus(
                  "Position closed"
               );
            else
               RG_MainStatus(
                  "Close failed"
               );
         }

         RG_ProcessPositionManager();
         RG_UpdateGUI();
         RG_UpdateFooter();

         return;
      }

      // Per-position live zones on / off
      if(RG_GUI_IsPositionObject(
         sparam,RG_GUI_POS_ZONE))
      {
         int zTicket=
            RG_GUI_TicketFromPositionObject(
               sparam,RG_GUI_POS_ZONE
            );

         if(zTicket>0)
         {
            int zKey=RG_TV_LvKeyForTicket(zTicket);
            bool zOn=RG_TV_LvPosEnabled(zKey);

            RG_TV_LvSetPosEnabled(zKey,!zOn);
            RG_MainStatus(
               zOn ?
               "Zones OFF for this position" :
               (RG_TV_LiveZonesEnabled() ?
                "Zones ON for this position" :
                "Zones ON for this position (master ZONES is OFF)")
            );
         }

         RG_ProcessLiveZones();
         RG_UpdateGUI();
         RG_UpdateFooter();
         ChartRedraw();
         return;
      }

      // Per-position trailing control:
      // If trailing is already ON, clicking TR turns it OFF immediately.
      // If it is OFF, open the setup window so the user can configure
      // and enable trailing for this position.
      if(RG_GUI_IsPositionObject(
         sparam,RG_GUI_POS_TRAILING))
      {
         int ticket=
            RG_GUI_TicketFromPositionObject(
               sparam,RG_GUI_POS_TRAILING
            );

         if(ticket>0)
         {
            if(RG_TrailingIsEnabled(ticket))
            {
               int trOff[];
               int trN=1;
               ArrayResize(trOff,1);
               trOff[0]=ticket;

               if(RG_SplitLinkEnabled())
                  trN=RG_SplitGroupOpenTickets(ticket,trOff);

               for(int tri=0;tri<trN;tri++)
                  RG_SetTrailingEnabled(trOff[tri],false);

               RG_MainStatus("Trailing OFF"+RG_PanelPartsText(trN,trN));
            }
            else
            {
               RG_TrailingSetupOpen(ticket);
               RG_MainStatus("Trailing setup");
            }
         }

         RG_UpdateGUI();
         RG_UpdateFooter();
         ChartRedraw();
         return;
      }

      // Trailing setup window controls
      if(RG_TrailingSetupHandleClick(sparam))
      {
         RG_UpdateGUI();
         RG_UpdateFooter();
         ChartRedraw();
         return;
      }

      // Close all
      if(sparam==RG_GUI_CLOSE)
      {
         RG_MainStatus("Closing all...");

         RG_CloseAll();

         RG_ProcessPositionManager();
         RG_UpdateGUI();
         RG_UpdateFooter();

         RG_MainStatus("Close All complete");

         return;
      }

      // AUTO RISK FREE toggle
      if(sparam==RG_GUI_AUTO_RF)
      {
         RG_GUI_ToggleAutoRiskFree();
         RG_MainStatus(
            RG_AutoRiskFreeEnabled() ?
            "Auto Risk Free ON" :
            "Auto Risk Free OFF"
         );
         RG_UpdateGUI();
         RG_UpdateFooter();
         return;
      }
   }

   if(id==CHARTEVENT_OBJECT_DELETE)
   {
      RG_UpdateGUI();
      RG_UpdateFooter();

      return;
   }
}