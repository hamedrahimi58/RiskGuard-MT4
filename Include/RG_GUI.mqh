#ifndef __RG_GUI_MQH__
#define __RG_GUI_MQH__

#include <RG_Settings.mqh>
#include <RG_Runtime.mqh>
#include <GUI/RG_Label.mqh>
#include <GUI/RG_Edit.mqh>
#include <Trade/RG_PositionCloser.mqh>
#include <Trade/RG_RiskFree.mqh>
#include <Trade/RG_MultiTP.mqh>
#include <Trade/RG_Pyramid.mqh>
#include <RG_SpecialTimes.mqh>

// Pyramid controls (defined in GUI/RG_PyramidUI.mqh, included at the end)
void RG_GUI_CreatePyramidControls(int x,int y,int w);
void RG_GUI_UpdatePyramidControls();
void RG_GUI_CreateSplitControls(int x,int y,int w);
void RG_GUI_UpdateSplitControls();

// Windows keyboard translation for Persian/Arabic layouts in Description.
// The chart event supplies virtual-key codes, not Unicode text.
#import "user32.dll"
short GetAsyncKeyState(int vKey);
int   GetKeyboardState(uchar &lpKeyState[]);
uint  MapVirtualKeyW(uint uCode,uint uMapType);
int   ToUnicode(uint wVirtKey,uint wScanCode,uchar &lpKeyState[],ushort &pwszBuff[],int cchBuff,uint wFlags);
// HAMI10zE: keyboard layout of the window the trader is typing in. Handles are
// declared `int` (an HKL / HWND only uses 32 significant bits), so the call is
// correct in 32- and 64-bit MT4 (the 64-bit `long` version broke 32-bit MT4 in 10j).
int   GetForegroundWindow();
uint  GetWindowThreadProcessId(int hWnd,uint &lpdwProcessId);
int   GetKeyboardLayout(uint idThread);
int   ToUnicodeEx(uint wVirtKey,uint wScanCode,uchar &lpKeyState[],ushort &pwszBuff[],int cchBuff,uint wFlags,int dwhkl);
#import

//====================================================
// RiskGuard MT4
// GUI / PRE-TRADE CONFIRMATION
//
// BUY / SELL = preview only
// SET        = execute selected market order
// CANCEL     = remove preview without trading
//
// Preview values are frozen in Runtime.
// Live ticks do not rewrite Entry / SL / TP.
//====================================================

#define RG_GUI_PANEL           RG_PREFIX+"PANEL"
#define RG_GUI_HEADER          RG_PREFIX+"HEADER"
#define RG_GUI_PANEL_TOGGLE    RG_PREFIX+"PANEL_TOGGLE"
#define RG_GUI_HEADER_LOGO     RG_PREFIX+"HEADER_LOGO"
#define RG_GUI_TITLE           RG_PREFIX+"TITLE"
#define RG_GUI_STATUS          RG_PREFIX+"STATUS"

#define RG_GUI_ENTRY_LABEL     RG_PREFIX+"ENTRY_LABEL"
#define RG_GUI_ENTRY_INPUT     RG_PREFIX+"ENTRY_INPUT"
#define RG_GUI_LOT_LABEL       RG_PREFIX+"LOT_LABEL"
#define RG_GUI_LOT_INPUT       RG_PREFIX+"LOT_INPUT"
#define RG_GUI_SL_LABEL        RG_PREFIX+"SL_LABEL"
#define RG_GUI_SL_INPUT        RG_PREFIX+"SL_INPUT"
#define RG_GUI_TP_LABEL        RG_PREFIX+"TP_LABEL"
#define RG_GUI_TP_INPUT        RG_PREFIX+"TP_INPUT"
#define RG_GUI_MODE_LABEL      RG_PREFIX+"MODE_LABEL"
#define RG_GUI_MODE            RG_PREFIX+"MODE"

#define RG_GUI_BUY             RG_PREFIX+"BUY"
#define RG_GUI_SELL            RG_PREFIX+"SELL"
#define RG_GUI_PENDING_BUY     RG_PREFIX+"PENDING_BUY"
#define RG_GUI_PENDING_SELL    RG_PREFIX+"PENDING_SELL"
#define RG_GUI_SET             RG_PREFIX+"SET"
#define RG_GUI_CANCEL          RG_PREFIX+"CANCEL"
#define RG_GUI_CLOSE           RG_PREFIX+"CLOSE_ALL"
#define RG_GUI_TRAILING        RG_PREFIX+"TRAILING"
#define RG_GUI_AUTO_RF         RG_PREFIX+"AUTO_RF"
#define RG_GUI_LVZ_BTN         RG_PREFIX+"LVZ_BTN"
#define RG_GUI_LVZ_W           RG_GUI_S(86)
#define RG_GUI_LINK_BTN        RG_GUI_TOOLS_PREFIX+"LINK_BTN"
#define RG_GUI_LINK_LABEL      RG_GUI_TOOLS_PREFIX+"SPLIT_LABEL"

// HAMI10zM: RULES card of the TOOLS tab (per symbol)
#define RG_GUI_RULE_PREFIX     RG_GUI_TOOLS_PREFIX+"RULE_"
#define RG_GUI_RULE_TITLE      RG_GUI_RULE_PREFIX+"TITLE"
#define RG_GUI_RULE_PROF1      RG_GUI_RULE_PREFIX+"PROF1"
#define RG_GUI_RULE_PROF2      RG_GUI_RULE_PREFIX+"PROF2"
#define RG_GUI_RULE_PROF3      RG_GUI_RULE_PREFIX+"PROF3"
#define RG_GUI_RULE_RF_L       RG_GUI_RULE_PREFIX+"RF_L"
#define RG_GUI_RULE_RF_M       RG_GUI_RULE_PREFIX+"RF_M"
#define RG_GUI_RULE_RF_V       RG_GUI_RULE_PREFIX+"RF_V"
#define RG_GUI_RULE_RF_P       RG_GUI_RULE_PREFIX+"RF_P"
#define RG_GUI_RULE_A1_L       RG_GUI_RULE_PREFIX+"A1_L"
#define RG_GUI_RULE_A1         RG_GUI_RULE_PREFIX+"A1"
#define RG_GUI_RULE_T1         RG_GUI_RULE_PREFIX+"T1"
#define RG_GUI_RULE_A2_L       RG_GUI_RULE_PREFIX+"A2_L"
#define RG_GUI_RULE_A2         RG_GUI_RULE_PREFIX+"A2"
#define RG_GUI_RULE_T2         RG_GUI_RULE_PREFIX+"T2"
#define RG_GUI_KELLY_CAP       RG_PREFIX+"JKELLY_CAP"
#define RG_GUI_KELLY_LBL       RG_PREFIX+"JKELLY_LBL"
#define RG_GUI_TRADE_TAB       RG_PREFIX+"TRADE_TAB"
#define RG_GUI_TOOLS_TAB       RG_PREFIX+"TOOLS_TAB"
#define RG_GUI_JOURNAL_TAB     RG_PREFIX+"JOURNAL_TAB"
#define RG_GUI_TOOLS_PREFIX    RG_PREFIX+"TOOLS_ST_"
#define RG_GUI_NEWS_PREFIX     RG_PREFIX+"TOOLS_NEWS_"

//====================================================
// JOURNAL REPORT OBJECT NAMES
// Must be declared before any Report event/UI code.
//====================================================
#define RG_GUI_JV_PREFIX            RG_PREFIX+"JREV2_"
#define RG_GUI_JV_REPORT            RG_GUI_JV_PREFIX+"REPORT"
#define RG_GUI_JV_REPORT_PANEL      RG_GUI_JV_PREFIX+"REPORT_PANEL"
#define RG_GUI_JV_REPORT_CLOSE      RG_GUI_JV_PREFIX+"REPORT_CLOSE"
#define RG_GUI_JV_REPORT_GEN        RG_GUI_JV_PREFIX+"REPORT_GEN"
#define RG_GUI_JV_REPORT_FROM       RG_GUI_JV_PREFIX+"REPORT_FROM"
#define RG_GUI_JV_REPORT_TO         RG_GUI_JV_PREFIX+"REPORT_TO"
#define RG_GUI_JV_REPORT_TODAY      RG_GUI_JV_PREFIX+"REPORT_TODAY"
#define RG_GUI_JV_REPORT_WEEK       RG_GUI_JV_PREFIX+"REPORT_WEEK"
#define RG_GUI_JV_REPORT_ALL        RG_GUI_JV_PREFIX+"REPORT_ALL"
#define RG_GUI_JV_REPORT_MONTH      RG_GUI_JV_PREFIX+"REPORT_MONTH"
#define RG_GUI_JV_REPORT_SUM        RG_GUI_JV_PREFIX+"REPORT_SUM"
#define RG_GUI_JV_RANGE_SUM         RG_GUI_JV_PREFIX+"RANGE_SUM"
#define RG_GUI_JV_FILTER_FROM_LABEL RG_GUI_JV_PREFIX+"FILTER_FROM_LABEL"
#define RG_GUI_JV_FILTER_TO_LABEL   RG_GUI_JV_PREFIX+"FILTER_TO_LABEL"
#define RG_GUI_JV_REPORT_PREV       RG_GUI_JV_PREFIX+"REPORT_PREV"
#define RG_GUI_JV_REPORT_NEXT       RG_GUI_JV_PREFIX+"REPORT_NEXT"
#define RG_GUI_JV_REPORT_ROW(i)     (RG_GUI_JV_PREFIX+"RROW_"+IntegerToString(i))
#define RG_GUI_JV_REPORT_CELL(i,c)  (RG_GUI_JV_PREFIX+"RC_"+IntegerToString(i)+"_"+IntegerToString(c))
#define RG_GUI_JV_DESC              RG_GUI_JV_PREFIX+"DESCRIPTION"
#define RG_GUI_JV_DESC_T            RG_GUI_JV_PREFIX+"DESCRIPTION_T"
#define RG_GUI_JV_DESC_EDIT         RG_GUI_JV_PREFIX+"DESCRIPTION_EDIT"
#define RG_GUI_JV_DESC_SAVE         RG_GUI_JV_PREFIX+"DESCRIPTION_SAVE"
#define RG_GUI_JV_DESC_SKIP         RG_GUI_JV_PREFIX+"DESCRIPTION_SKIP"

//====================================================
// NEWS ENGINE - ForexFactory JSON / TODAY ONLY
//====================================================
#define RG_NEWS_FF_URL "https://nfs.faireconomy.media/ff_calendar_thisweek.json"
#define RG_NEWS_MAX_EVENTS 128
#define RG_NEWS_MAX_DISPLAY 12
#define RG_NEWS_MAX_ROWS 2
#define RG_NEWS_REFRESH_SEC 300
#define RG_GUI_FONT_NEWS "Times New Roman"
#define RG_GUI_FONT "Times New Roman"
#define RG_NEWS_OBJ_PREFIX RG_GUI_NEWS_PREFIX+"EV_"

struct RG_NewsEvent
{
   datetime brokerTime;
   string   currency;
   string   impact;
};

RG_NewsEvent g_RG_NewsEvents[RG_NEWS_MAX_EVENTS];
int g_RG_NewsEventCount=0;
datetime g_RG_NewsLastFetch=0;
datetime g_RG_NewsLastAttempt=0;

// The news feed is shared by every chart/EA of this terminal: one chart
// downloads it, the others read the cached copy (common Files folder).
#define RG_NEWS_CACHE_FILE "HAMI_news_cache.json"
#define RG_NEWS_CACHE_TMP  "HAMI_news_cache.tmp"
#define RG_NEWS_GV_STAMP   "RG_NEWS_CACHE_STAMP"   // PC time of the last good download
#define RG_NEWS_GV_LOCK    "RG_NEWS_FETCH_LOCK"    // PC time of the last attempt (any chart)
#define RG_NEWS_GV_FAILS   "RG_NEWS_FETCH_FAILS"   // consecutive failed downloads (back-off)
#define RG_NEWS_FETCH_GAP  45                      // seconds between attempts, all charts together
datetime g_RG_NewsCacheStamp=0;                    // stamp of the data this chart holds
string g_RG_NewsRawJson="";
int g_RG_NewsAppliedCurrency=-1;
int g_RG_NewsAppliedImpact=-1;
int g_RG_NewsAppliedTimeframe=-1;
int g_RG_NewsLastPeriod=-1;
int g_RG_NewsLastDrawMinute=-1;
datetime g_RG_NewsNextEventTime=0;
int g_RG_NewsLastFirstBar=-1;
int g_RG_NewsLastWidth=-1;
bool g_RG_NewsDrawDirty=true;
int g_RG_NewsLastChartHeight=-1;
double g_RG_NewsLastPriceMax=0.0;
double g_RG_NewsLastPriceMin=0.0;
int g_RG_NewsLastDayKey=-1;

//====================================================
// MARKET SESSIONS - RG-067-054
//====================================================
#define RG_GUI_SESSION_OBJECT_PREFIX "RGSESSION_"

bool g_RG_GUI_SessionsEnabled=true;
bool g_RG_GUI_SessionsCurrent=true;
bool g_RG_GUI_SessionsPast=true;
bool g_RG_GUI_SessionsFutureEnabled=true;
int  g_RG_GUI_SessionsFuture=3;
bool g_RG_GUI_SessionsLabels=true;
bool g_RG_GUI_SessionsOpen=true;
bool g_RG_GUI_RulesOpen=true;      // HAMI10zN: RULES card can be folded (saves height)
int  g_RG_GUI_SessionsLastMinute=-1;

//====================================================
// TOOLS / SPLIT MANAGEMENT block height (one row, top of the TOOLS tab)
// Height of the SPLIT MANAGEMENT area: LINK row + RULES card (HAMI10zM).
int RG_GUI_ToolsRulesH()
{
   return(g_RG_GUI_RulesOpen ? RG_GUI_S(176) : RG_GUI_S(36));
}

// HAMI10zQ: height of the MARKET SESSIONS block. The grey info line under the
// 3 button rows used to sit at +142 px while the next section (SPECIAL TIMES)
// starts at +130 px, so its tail showed between SPECIAL TIMES and ALL ON.
// Open block is now 160 px: rows end at +134, info line at +138..+148.
int RG_GUI_SessionsBodyH()
{
   return(g_RG_GUI_SessionsOpen ? RG_GUI_S(160) : RG_GUI_S(44));
}

int RG_GUI_ToolsSplitH()
{
   return(RG_GUI_S(50)+RG_GUI_ToolsRulesH());
}

// TOOLS UI PERSISTENCE
// User selections in Tools are terminal/account preferences,
// not temporary runtime values.
//====================================================
string RG_GUI_PrefPrefix()
{
   return("RG_GUI_PREF_"+IntegerToString(AccountNumber())+"_"+Symbol()+"_");
}

string RG_GUI_PrefKey(string name)
{
   return(RG_GUI_PrefPrefix()+name);
}

void RG_GUI_SaveToolsPreferences()
{
   GlobalVariableSet(RG_GUI_PrefKey("TOOLS_OPEN"),g_RG_GUI_ToolsOpen?1.0:0.0);
   GlobalVariableSet(RG_GUI_PrefKey("SPECIAL_OPEN"),g_RG_GUI_SpecialTimesOpen?1.0:0.0);
   GlobalVariableSet(RG_GUI_PrefKey("NEWS_OPEN"),g_RG_GUI_NewsOpen?1.0:0.0);
   GlobalVariableSet(RG_GUI_PrefKey("NEWS_ENABLED"),g_RG_GUI_NewsEnabled?1.0:0.0);
   GlobalVariableSet(RG_GUI_PrefKey("NEWS_CURRENCY"),(double)g_RG_GUI_NewsCurrencyMode);
   GlobalVariableSet(RG_GUI_PrefKey("NEWS_IMPACT"),(double)g_RG_GUI_NewsImpactMode);

   GlobalVariableSet(RG_GUI_PrefKey("SESS_ENABLED"),g_RG_GUI_SessionsEnabled?1.0:0.0);
   GlobalVariableSet(RG_GUI_PrefKey("SESS_CURRENT"),g_RG_GUI_SessionsCurrent?1.0:0.0);
   GlobalVariableSet(RG_GUI_PrefKey("SESS_PAST"),g_RG_GUI_SessionsPast?1.0:0.0);
   GlobalVariableSet(RG_GUI_PrefKey("SESS_FUTURE_ENABLED"),g_RG_GUI_SessionsFutureEnabled?1.0:0.0);
   GlobalVariableSet(RG_GUI_PrefKey("SESS_FUTURE"),(double)g_RG_GUI_SessionsFuture);
   GlobalVariableSet(RG_GUI_PrefKey("SESS_LABELS"),g_RG_GUI_SessionsLabels?1.0:0.0);
   GlobalVariableSet(RG_GUI_PrefKey("SESS_OPEN"),g_RG_GUI_SessionsOpen?1.0:0.0);
   GlobalVariableSet(RG_GUI_PrefKey("RULES_OPEN"),g_RG_GUI_RulesOpen?1.0:0.0);
}

void RG_GUI_LoadToolsPreferences()
{
   string k;

   k=RG_GUI_PrefKey("TOOLS_OPEN");
   if(GlobalVariableCheck(k)) g_RG_GUI_ToolsOpen=(GlobalVariableGet(k)>0.5);
   k=RG_GUI_PrefKey("SPECIAL_OPEN");
   if(GlobalVariableCheck(k)) g_RG_GUI_SpecialTimesOpen=(GlobalVariableGet(k)>0.5);
   k=RG_GUI_PrefKey("NEWS_OPEN");
   if(GlobalVariableCheck(k)) g_RG_GUI_NewsOpen=(GlobalVariableGet(k)>0.5);
   k=RG_GUI_PrefKey("NEWS_ENABLED");
   if(GlobalVariableCheck(k)) g_RG_GUI_NewsEnabled=(GlobalVariableGet(k)>0.5);
   k=RG_GUI_PrefKey("NEWS_CURRENCY");
   if(GlobalVariableCheck(k)) g_RG_GUI_NewsCurrencyMode=(int)MathRound(GlobalVariableGet(k));
   k=RG_GUI_PrefKey("NEWS_IMPACT");
   if(GlobalVariableCheck(k)) g_RG_GUI_NewsImpactMode=(int)MathRound(GlobalVariableGet(k));

   k=RG_GUI_PrefKey("SESS_ENABLED");
   if(GlobalVariableCheck(k)) g_RG_GUI_SessionsEnabled=(GlobalVariableGet(k)>0.5);
   k=RG_GUI_PrefKey("SESS_CURRENT");
   if(GlobalVariableCheck(k)) g_RG_GUI_SessionsCurrent=(GlobalVariableGet(k)>0.5);
   k=RG_GUI_PrefKey("SESS_PAST");
   if(GlobalVariableCheck(k)) g_RG_GUI_SessionsPast=(GlobalVariableGet(k)>0.5);
   k=RG_GUI_PrefKey("SESS_FUTURE_ENABLED");
   if(GlobalVariableCheck(k)) g_RG_GUI_SessionsFutureEnabled=(GlobalVariableGet(k)>0.5);
   k=RG_GUI_PrefKey("SESS_FUTURE");
   if(GlobalVariableCheck(k)) g_RG_GUI_SessionsFuture=(int)MathRound(GlobalVariableGet(k));
   if(g_RG_GUI_SessionsFuture<0) g_RG_GUI_SessionsFuture=0;
   if(g_RG_GUI_SessionsFuture>5) g_RG_GUI_SessionsFuture=5;
   k=RG_GUI_PrefKey("SESS_LABELS");
   if(GlobalVariableCheck(k)) g_RG_GUI_SessionsLabels=(GlobalVariableGet(k)>0.5);
   k=RG_GUI_PrefKey("SESS_OPEN");
   if(GlobalVariableCheck(k)) g_RG_GUI_SessionsOpen=(GlobalVariableGet(k)>0.5);
   k=RG_GUI_PrefKey("RULES_OPEN");
   if(GlobalVariableCheck(k)) g_RG_GUI_RulesOpen=(GlobalVariableGet(k)>0.5);
}

struct RGSessionOccurrence
{
   string name;
   datetime startTime;
   datetime endTime;
   color lineColor;
   bool current;
};

void RG_GUI_DeleteSessionObjects()
{
   for(int i=ObjectsTotal()-1;i>=0;i--)
   {
      string name=ObjectName(i);
      if(StringFind(name,RG_GUI_SESSION_OBJECT_PREFIX,0)==0)
         ObjectDelete(0,name);
   }
}

string RG_GUI_SessionName(int index)
{
   if(index==0) return("Sydney");
   if(index==1) return("Tokyo");
   if(index==2) return("London");
   return("New York");
}

color RG_GUI_SessionColor(int index)
{
   if(index==0) return(C'0,120,210');
   if(index==1) return(C'50,170,70');
   if(index==2) return(C'220,150,0');
   return(C'175,75,190');
}

datetime RG_GUI_ServerMidnight(datetime serverTime)
{
   MqlDateTime dt; ZeroMemory(dt);
   if(!TimeToStruct(serverTime,dt)) return(0);
   dt.hour=0; dt.min=0; dt.sec=0;
   return(StructToTime(dt));
}

datetime RG_GUI_NthSunday(int year,int month,int nth)
{
   MqlDateTime dt; ZeroMemory(dt);
   dt.year=year; dt.mon=month; dt.day=1;
   datetime first=StructToTime(dt);
   int dow=TimeDayOfWeek(first);
   dt.day=1+(7-dow)%7+(nth-1)*7;
   return(StructToTime(dt));
}

datetime RG_GUI_LastSunday(int year,int month)
{
   MqlDateTime dt; ZeroMemory(dt);
   dt.year=year; dt.mon=month+1; dt.day=1;
   datetime firstNext=StructToTime(dt);
   datetime lastDay=firstNext-86400;
   return(lastDay-TimeDayOfWeek(lastDay)*86400);
}

bool RG_GUI_LondonDST(datetime utcDate)
{
   MqlDateTime dt; ZeroMemory(dt); TimeToStruct(utcDate,dt);
   datetime a=RG_GUI_LastSunday(dt.year,3);
   datetime b=RG_GUI_LastSunday(dt.year,10);
   return(utcDate>=a && utcDate<b);
}

bool RG_GUI_NewYorkDST(datetime utcDate)
{
   MqlDateTime dt; ZeroMemory(dt); TimeToStruct(utcDate,dt);
   datetime a=RG_GUI_NthSunday(dt.year,3,2);
   datetime b=RG_GUI_NthSunday(dt.year,11,1);
   return(utcDate>=a && utcDate<b);
}

bool RG_GUI_SydneyDST(datetime utcDate)
{
   MqlDateTime dt; ZeroMemory(dt); TimeToStruct(utcDate,dt);
   datetime currentStart=RG_GUI_NthSunday(dt.year,10,1);
   datetime currentFinish=RG_GUI_NthSunday(dt.year,4,1);
   datetime previousStart=RG_GUI_NthSunday(dt.year-1,10,1);
   if(utcDate>=currentStart) return(true);
   return(utcDate>=previousStart && utcDate<currentFinish);
}

int RG_GUI_SessionStartUTC(int index,datetime utcDate)
{
   if(index==0) return(RG_GUI_SydneyDST(utcDate)?22:21);
   if(index==1) return(0);
   if(index==2) return(RG_GUI_LondonDST(utcDate)?7:8);
   return(RG_GUI_NewYorkDST(utcDate)?12:13);
}

#define RG_GUI_SESSION_BROKER_OFFSET_GV "RG_GUI_SESSION_BROKER_UTC_OFFSET"

int RG_GUI_GetSessionBrokerOffset()
{
   // TimeCurrent() stops at the last broker tick during Saturday/Sunday.
   // Therefore TimeCurrent()-TimeGMT() is NOT valid on the weekend.
   // Store the real broker offset on a weekday and reuse it while the market
   // is closed.  A GMT+3 fallback is used only on the very first weekend run.
   int serverDow=TimeDayOfWeek(TimeCurrent());
   if(serverDow>=1 && serverDow<=5)
   {
      int off=(int)MathRound((TimeCurrent()-TimeGMT())/3600.0);
      if(off>=-14 && off<=14)
      {
         GlobalVariableSet(RG_GUI_SESSION_BROKER_OFFSET_GV,(double)off);
         return(off);
      }
   }

   if(GlobalVariableCheck(RG_GUI_SESSION_BROKER_OFFSET_GV))
   {
      int saved=(int)MathRound(GlobalVariableGet(RG_GUI_SESSION_BROKER_OFFSET_GV));
      if(saved>=-14 && saved<=14) return(saved);
   }

   return(3);
}

datetime RG_GUI_GetSessionReferenceNow()
{
   // AUTHORITATIVE SESSION CLOCK:
   // During the trading week the value shown by MT4 as Server Time is
   // TimeCurrent().  Never replace it with PC/local time while the market
   // is open.  Doing so can move the session engine into another hour/day
   // and make an actually CURRENT session disappear.
   datetime serverNow=TimeCurrent();
   int dow=TimeDayOfWeek(serverNow);

   if(dow>=1 && dow<=5)
   {
      // Refresh the stored broker UTC offset from the same authoritative
      // server clock. This offset is used only to determine DST dates.
      RG_GUI_GetSessionBrokerOffset();
      return(serverNow);
   }

   // Weekend: TimeCurrent() can remain frozen at Friday's last tick.
   // Here, and only here, advance the broker wall clock using PC time and
   // the last known broker UTC offset.
   datetime localNow=TimeLocal();
   int localOffset=TimeGMTOffset();
   int brokerOffset=RG_GUI_GetSessionBrokerOffset();
   return(localNow-localOffset+brokerOffset*3600);
}

datetime RG_GUI_SessionStartForDate(datetime serverMidnight,int sessionIndex,int dayShift)
{
   // Build the Session start directly on the BROKER calendar clock.
   // The previous implementation converted broker-midnight -> UTC-midnight
   // and then converted back. That is fragile in MT4 because datetime values
   // are timezone-neutral while TimeCurrent/TimeToStruct are presented in the
   // terminal's server clock. At the London/New York boundary this could make
   // a valid current session look like a future occurrence.
   //
   // We therefore keep the requested broker date as the anchor, determine the
   // UTC calendar date only for DST evaluation, and then add the broker offset
   // to the UTC session hour. The resulting datetime is guaranteed to use the
   // requested broker calendar date (or the adjacent date for Sydney when its
   // UTC start converts past midnight).
   int brokerOffset=RG_GUI_GetSessionBrokerOffset();
   datetime wantedServerMidnight=serverMidnight+dayShift*86400;

   // Sydney is anchored to 00:00 broker/server time in RiskGuard. This keeps
   // the NY -> next Sydney boundary continuous across the Sydney DST change.
   if(sessionIndex==0)
      return(wantedServerMidnight);

   // Calendar date used to evaluate DST. Offset conversion is only used to
   // select the correct UTC date; no UTC-midnight reconstruction is required.
   datetime utcProbe=wantedServerMidnight-brokerOffset*3600;
   int utcSessionHour=RG_GUI_SessionStartUTC(sessionIndex,utcProbe);

   int serverHour=utcSessionHour+brokerOffset;
   int dateShift=0;

   while(serverHour>=24)
   {
      serverHour-=24;
      dateShift++;
   }
   while(serverHour<0)
   {
      serverHour+=24;
      dateShift--;
   }

   return(wantedServerMidnight+dateShift*86400+serverHour*3600);
}

int RG_GUI_SessionDurationHours(int index) { return(9); }

void RG_GUI_AddSessionOccurrence(RGSessionOccurrence &items[],int &count,string name,datetime startTime,datetime endTime,color lineColor,bool current)
{
   if(count>=64) return;
   items[count].name=name; items[count].startTime=startTime; items[count].endTime=endTime;
   items[count].lineColor=lineColor; items[count].current=current; count++;
}

void RG_GUI_SortSessionOccurrences(RGSessionOccurrence &items[],int count)
{
   for(int i=1;i<count;i++)
   {
      RGSessionOccurrence key=items[i];
      int j=i-1;
      while(j>=0 && items[j].startTime>key.startTime)
      {
         items[j+1]=items[j];
         j--;
      }
      items[j+1]=key;
   }
}

int RG_GUI_CurrentTFSeconds()
{
   int tf=Period();
   if(tf==PERIOD_M1)  return(60);
   if(tf==PERIOD_M5)  return(300);
   if(tf==PERIOD_M15) return(900);
   if(tf==PERIOD_M30) return(1800);
   if(tf==PERIOD_H1)  return(3600);
   if(tf==PERIOD_H4)  return(14400);
   return(0);
}

bool RG_GUI_GetSessionCandleRange(datetime startTime,datetime endTime,double &sessionHigh,double &sessionLow)
{
   sessionHigh=0.0; sessionLow=0.0;
   int tf=Period();
   int tfSec=RG_GUI_CurrentTFSeconds();
   if(tfSec<=0) return(false);

   int firstVisible=WindowFirstVisibleBar();
   int visibleBars=WindowBarsPerChart();
   if(firstVisible<0 || visibleBars<=0) return(false);

   int lastVisible=firstVisible-visibleBars+1;
   if(lastVisible<0) lastVisible=0;

   bool found=false;
   int bars=iBars(Symbol(),tf);
   if(bars<=0) return(false);

   int from=firstVisible;
   if(from>=bars) from=bars-1;
   int to=lastVisible;
   if(to<0) to=0;

   for(int shift=from;shift>=to;shift--)
   {
      datetime bt=iTime(Symbol(),tf,shift);
      if(bt<=0) continue;
      datetime be=bt+tfSec;

      // Include a chart candle when it overlaps the session interval.
      if(be<=startTime || bt>=endTime) continue;

      double hi=iHigh(Symbol(),tf,shift);
      double lo=iLow(Symbol(),tf,shift);
      if(hi<=0.0 || lo<=0.0) continue;

      if(!found)
      {
         sessionHigh=hi;
         sessionLow=lo;
         found=true;
      }
      else
      {
         if(hi>sessionHigh) sessionHigh=hi;
         if(lo<sessionLow) sessionLow=lo;
      }
   }
   return(found && sessionHigh>=sessionLow);
}

bool RG_GUI_GetPreviousSessionRange(datetime serverMidnight,int sessionIndex,double &sessionHigh,double &sessionLow)
{
   sessionHigh=0.0;
   sessionLow=0.0;

   // Use the latest completed occurrence of the same session that is
   // actually represented by the currently visible chart.
   for(int dayShift=-1;dayShift>=-14;dayShift--)
   {
      datetime st=RG_GUI_SessionStartForDate(serverMidnight,sessionIndex,dayShift);
      datetime en=st+RG_GUI_SessionDurationHours(sessionIndex)*3600;
      if(RG_GUI_GetSessionCandleRange(st,en,sessionHigh,sessionLow))
         return(true);
   }
   return(false);
}

void RG_GUI_CreateSessionLine(string name,datetime t1,double p1,datetime t2,double p2,color lineColor)
{
   if(ObjectFind(0,name)>=0) ObjectDelete(0,name);
   if(!ObjectCreate(0,name,OBJ_TREND,0,t1,p1,t2,p2)) return;
   ObjectSetInteger(0,name,OBJPROP_COLOR,lineColor);
   ObjectSetInteger(0,name,OBJPROP_STYLE,STYLE_DOT);
   ObjectSetInteger(0,name,OBJPROP_WIDTH,1);
   ObjectSetInteger(0,name,OBJPROP_RAY,false);
   ObjectSetInteger(0,name,OBJPROP_BACK,true);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_SELECTED,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,name,OBJPROP_ZORDER,0);
}

void RG_GUI_CreateSessionFrame(string base,datetime t1,double top,datetime t2,double bottom,color lineColor)
{
   // Four independent dotted lines are used instead of OBJ_RECTANGLE.
   // This guarantees that the session has NO filled background.
   RG_GUI_CreateSessionLine(base+"TOP",   t1,top,   t2,top,   lineColor);
   RG_GUI_CreateSessionLine(base+"RIGHT", t2,top,   t2,bottom,lineColor);
   RG_GUI_CreateSessionLine(base+"BOTTOM",t2,bottom,t1,bottom,lineColor);
   RG_GUI_CreateSessionLine(base+"LEFT",  t1,bottom,t1,top,   lineColor);
}

void RG_GUI_CreateSessionLabel(string name,string text,datetime when,double price,color textColor)
{
   if(ObjectFind(0,name)>=0) ObjectDelete(0,name);
   if(!ObjectCreate(0,name,OBJ_TEXT,0,when,price)) return;
   ObjectSetText(name,text,8,RG_GUI_FONT_NEWS,textColor);
   ObjectSetInteger(0,name,OBJPROP_ANCHOR,ANCHOR_LEFT_UPPER);
   ObjectSetInteger(0,name,OBJPROP_BACK,true);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_SELECTED,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
}


bool RG_GUI_GetLast120H4Range(double &rangeHigh,double &rangeLow)
{
   rangeHigh=0.0;
   rangeLow=0.0;

   const int count=120;
   const int startShift=1; // completed H4 candles only
   int bars=iBars(Symbol(),PERIOD_H4);
   if(bars<=startShift) return(false);

   int available=bars-startShift;
   int useCount=available;
   if(useCount>count) useCount=count;
   if(useCount<=0) return(false);

   int hiShift=iHighest(Symbol(),PERIOD_H4,MODE_HIGH,useCount,startShift);
   int loShift=iLowest(Symbol(),PERIOD_H4,MODE_LOW,useCount,startShift);
   if(hiShift<0 || loShift<0) return(false);

   double hi=iHigh(Symbol(),PERIOD_H4,hiShift);
   double lo=iLow(Symbol(),PERIOD_H4,loShift);
   if(hi<=0.0 || lo<=0.0 || hi<lo) return(false);

   rangeHigh=hi;
   rangeLow=lo;
   return(true);
}

void RG_GUI_DrawMarketSessions()
{
   RG_GUI_DeleteSessionObjects();
   if(!g_RG_GUI_SessionsEnabled) return;

   int tf=Period();
   // Project rule: market-session frames are visible only on M1 and M5.
   // DeleteSessionObjects() runs before this check, so stale frames are removed
   // immediately when the chart timeframe changes to M15 or higher.
   if(tf!=PERIOD_M1 && tf!=PERIOD_M5) return;

   datetime now=RG_GUI_GetSessionReferenceNow();
   int nowDow=TimeDayOfWeek(now);

   // Saturday/Sunday are a chart gap, not trading-session days. Do not place
   // Sydney/Tokyo/London/New York frames into the empty weekend area. On
   // Monday the broker wall clock above automatically advances even if the
   // first Monday tick has not arrived yet.
   if(nowDow==0 || nowDow==6) return;

   datetime midnight=RG_GUI_ServerMidnight(now);
   RGSessionOccurrence all[64]; int allCount=0;

   // Build occurrences around the current BROKER date, then sort by their
   // actual server time.  This guarantees Sydney -> Tokyo -> London -> New York
   // order instead of allowing a cross-midnight session to jump to the front.
   for(int day=-7;day<=3;day++)
      for(int si=0;si<4;si++)
      {
         datetime st=RG_GUI_SessionStartForDate(midnight,si,day);
         if(st<=0) continue;

         // Never render an occurrence whose server-calendar start is on the
         // weekend. This is the key difference from a normal 7-day calendar:
         // the visible chart has a Friday->Monday gap, so the session engine
         // must not manufacture boxes inside that gap.
         int stDow=TimeDayOfWeek(st);
         if(stDow==0 || stDow==6) continue;

         datetime en=st+RG_GUI_SessionDurationHours(si)*3600;
         bool current=(st<=now && now<en);
         bool future=(st>now);
         bool history=(st<now && st>=now-5*86400);
         if(!history && !current && !future) continue;
         RG_GUI_AddSessionOccurrence(all,allCount,RG_GUI_SessionName(si),st,en,RG_GUI_SessionColor(si),current);
      }
   RG_GUI_SortSessionOccurrences(all,allCount);

   RGSessionOccurrence selected[32]; int selectedCount=0, futureCount=0;

   // Historical sessions have their own independent ON/OFF control.
   if(g_RG_GUI_SessionsPast)
   {
      for(int i=0;i<allCount && selectedCount<32;i++)
      {
         if(all[i].current) continue;
         if(all[i].startTime>=now) continue;
         if(all[i].startTime<now-5*86400) continue;
         selected[selectedCount++]=all[i];
      }
   }

   // CURRENT is independent for every session. London and New York can overlap.
   if(g_RG_GUI_SessionsCurrent)
   {
      for(int i=0;i<allCount && selectedCount<32;i++)
      {
         if(!all[i].current) continue;

         bool duplicate=false;
         for(int j=0;j<selectedCount;j++)
         {
            if(selected[j].name==all[i].name &&
               selected[j].startTime==all[i].startTime)
            {
               duplicate=true;
               break;
            }
         }
         if(!duplicate)
            selected[selectedCount++]=all[i];
      }
   }

   for(int i=0;i<allCount && selectedCount<32;i++)
   {
      if(!g_RG_GUI_SessionsFutureEnabled) break;
      if(all[i].startTime<=now) continue;
      if(futureCount>=g_RG_GUI_SessionsFuture) continue;

      bool duplicate=false;
      for(int j=0;j<selectedCount;j++)
      {
         if(selected[j].name==all[i].name &&
            selected[j].startTime==all[i].startTime)
         {
            duplicate=true;
            break;
         }
      }
      if(duplicate) continue;

      selected[selectedCount++]=all[i];
      futureCount++;
   }

   // Session height is based on the high-low range of the latest 120
   // COMPLETED M15 candles of the current symbol.  The same height is used
   // for every session so the boxes remain visually comparable.
   double rangeHigh=0.0;
   double rangeLow=0.0;
   if(!RG_GUI_GetLast120H4Range(rangeHigh,rangeLow)) return;

   double sessionRange=rangeHigh-rangeLow;
   if(sessionRange<=0.0) return;

   // Keep the same centered presentation used by the previous stable version,
   // but derive the height from the requested M15/120-candle market range.
   double chartTop=WindowPriceMax();
   double chartBottom=WindowPriceMin();
   if(chartTop<=chartBottom) return;

   double chartRange=chartTop-chartBottom;
   double margin=chartRange*0.06;
   double usableRange=chartRange-(2.0*margin);
   if(usableRange<=0.0) return;

   // Keep the H4/120 range as the requested height.  If the current chart
   // viewport is too short to contain it, cap only the drawing height so the
   // frame and its label remain visible instead of disappearing off-screen.
   if(sessionRange>usableRange)
      sessionRange=usableRange;

   double halfHeight=sessionRange/2.0;
   double center=(chartTop+chartBottom)/2.0;

   // Labels are placed just inside the upper border of the session frame.
   for(int i=0;i<selectedCount;i++)
   {
      RGSessionOccurrence q=selected[i];
      int si=3;
      if(q.name=="Sydney") si=0;
      else if(q.name=="Tokyo") si=1;
      else if(q.name=="London") si=2;

      // All four sessions use exactly the same height.
      double top=center+halfHeight;
      double bottom=center-halfHeight;

      string base=RG_GUI_SESSION_OBJECT_PREFIX+IntegerToString(i)+"_";
      RG_GUI_CreateSessionFrame(base+"FRAME",q.startTime,top,q.endTime,bottom,q.lineColor);

      if(g_RG_GUI_SessionsLabels)
      {
         string cap=q.name;
         if(q.current) cap+="  NOW";
         else if(q.startTime>now) cap+="  NEXT";
         else cap+="  HISTORY";
         RG_GUI_CreateSessionLabel(base+"LABEL",cap,q.startTime,top-(chartRange*0.006),q.lineColor);
      }
   }
   ChartRedraw();
}

void RG_GUI_UpdateSessionVisualization()
{
   static int lastPeriod=-1;
   datetime now=RG_GUI_GetSessionReferenceNow();
   int minute=(int)(now/60);
   if(minute==g_RG_GUI_SessionsLastMinute && lastPeriod==Period()) return;
   g_RG_GUI_SessionsLastMinute=minute;
   lastPeriod=Period();
   RG_GUI_DrawMarketSessions();
}

string RG_GUI_SessionControlName(string key) { return(RG_PREFIX+"SESSION_"+key); }

string RG_NewsObjName(int i)
{
   return(RG_NEWS_OBJ_PREFIX+"TXT_"+IntegerToString(i));
}

string RG_NewsPinName(int i)
{
   return(RG_NEWS_OBJ_PREFIX+"PIN_"+IntegerToString(i));
}

string RG_NewsLineName(int i)
{
   return(RG_NEWS_OBJ_PREFIX+"LINE_"+IntegerToString(i));
}

void RG_NewsDeleteObjects()
{
   // Delete every News chart object by prefix, not only the currently
   // allocated display indexes. This also clears stale objects left by
   // a previous EA instance/reinitialization.
   for(int i=ObjectsTotal()-1;i>=0;i--)
   {
      string name=ObjectName(i);
      if(StringFind(name,RG_NEWS_OBJ_PREFIX,0)==0)
         ObjectDelete(0,name);
   }
}
bool RG_NewsCurrencyAllowed(string cur)
{
   if(g_RG_GUI_NewsCurrencyMode==255) return(true);
   string names[8]={"USD","EUR","GBP","JPY","AUD","CAD","CHF","NZD"};
   for(int i=0;i<8;i++)
   {
      if(cur==names[i])
         return((g_RG_GUI_NewsCurrencyMode & (1<<i))!=0);
   }
   return(false);
}

bool RG_NewsImpactAllowed(string impact)
{
   int bit=0;
   if(impact=="High") bit=1;
   else if(impact=="Medium") bit=2;
   else if(impact=="Low") bit=4;
   if(bit==0) return(false);
   return((g_RG_GUI_NewsImpactMode & bit)!=0);
}

bool RG_NewsTimeframeAllowed()
{
   // News is always CURRENT timeframe. It is displayed only on
   // intraday charts up to H1; H4/D1 and higher are intentionally excluded.
   int tf=Period();
   if(tf==PERIOD_M1 || tf==PERIOD_M5 || tf==PERIOD_M15 ||
      tf==PERIOD_M30 || tf==PERIOD_H1)
      return(true);
   return(false);
}

datetime RG_NewsParseISO(string iso)
{
   // ForexFactory returns an ISO-8601 timestamp with an explicit UTC
   // offset. Convert that timestamp to MT4 broker/server time.
   // The broker offset is measured directly from the terminal server clock
   // versus UTC, so the PC local timezone is not used for the conversion.
   if(StringLen(iso)<19) return(0);

   MqlDateTime dt;
   ZeroMemory(dt);
   dt.year=(int)StringToInteger(StringSubstr(iso,0,4));
   dt.mon =(int)StringToInteger(StringSubstr(iso,5,2));
   dt.day =(int)StringToInteger(StringSubstr(iso,8,2));
   dt.hour=(int)StringToInteger(StringSubstr(iso,11,2));
   dt.min =(int)StringToInteger(StringSubstr(iso,14,2));
   dt.sec =(int)StringToInteger(StringSubstr(iso,17,2));

   if(dt.year<2000 || dt.mon<1 || dt.mon>12 || dt.day<1 || dt.day>31 ||
      dt.hour<0 || dt.hour>23 || dt.min<0 || dt.min>59 || dt.sec<0 || dt.sec>59)
      return(0);

   datetime wall=StructToTime(dt);
   if(wall<=0) return(0);

   int sign=0;
   if(StringLen(iso)>19 && StringGetChar(iso,19)=='-') sign=-1;
   else if(StringLen(iso)>19 && StringGetChar(iso,19)=='+') sign=1;

   int sourceOffset=0;
   if(sign!=0 && StringLen(iso)>=25)
   {
      int oh=(int)StringToInteger(StringSubstr(iso,20,2));
      int om=(int)StringToInteger(StringSubstr(iso,23,2));
      if(oh>23 || om>59) return(0);
      sourceOffset=sign*(oh*3600+om*60);
   }

   // Broker server UTC offset in WHOLE hours (shared with the session code and
   // safe on weekends). The raw TimeCurrent()-TimeGMT() difference carries
   // seconds of tick / PC-clock skew that is different on every symbol chart;
   // it shifted the same event by one minute between charts (18:59 vs 19:00).
   int brokerOffset=RG_GUI_GetSessionBrokerOffset()*3600;

   // source local -> UTC -> broker server time
   return(wall-sourceOffset+brokerOffset);
}


string RG_NewsJsonField(string obj,string key)
{
   string tag="\""+key+"\":\"";
   int p=StringFind(obj,tag);
   if(p<0) return("");
   p+=StringLen(tag);
   int e=StringFind(obj,"\"",p);
   if(e<0) return("");
   return(StringSubstr(obj,p,e-p));
}

int RG_NewsDayKey(datetime t)
{
   MqlDateTime d;
   ZeroMemory(d);
   if(!TimeToStruct(t,d)) return(-1);
   return(d.year*10000+d.mon*100+d.day);
}

bool RG_NewsIsToday(datetime t,datetime now)
{
   return(RG_NewsDayKey(t)==RG_NewsDayKey(now));
}

void RG_NewsApplyFilters()
{
   g_RG_NewsEventCount=0;
   if(g_RG_NewsRawJson=="") return;

   int pos=0;
   int len=StringLen(g_RG_NewsRawJson);
   datetime now=TimeCurrent();

   while(pos<len && g_RG_NewsEventCount<RG_NEWS_MAX_EVENTS)
   {
      int a=StringFind(g_RG_NewsRawJson,"{",pos);
      if(a<0) break;
      int b=StringFind(g_RG_NewsRawJson,"}",a+1);
      if(b<0) break;

      string obj=StringSubstr(g_RG_NewsRawJson,a,b-a+1);
      string cur=RG_NewsJsonField(obj,"country");
      string date=RG_NewsJsonField(obj,"date");
      string impact=RG_NewsJsonField(obj,"impact");

      if(cur!="" && date!="" && impact!="")
      {
         datetime bt=RG_NewsParseISO(date);
         if(bt>now && RG_NewsIsToday(bt,now) && RG_NewsCurrencyAllowed(cur) && RG_NewsImpactAllowed(impact))
         {
            // Ignore exact duplicates that can occur in the feed.
            bool duplicate=false;
            for(int k=0;k<g_RG_NewsEventCount;k++)
            {
               if(g_RG_NewsEvents[k].brokerTime==bt &&
                  g_RG_NewsEvents[k].currency==cur &&
                  g_RG_NewsEvents[k].impact==impact)
               {
                  duplicate=true;
                  break;
               }
            }
            if(!duplicate)
            {
               g_RG_NewsEvents[g_RG_NewsEventCount].brokerTime=bt;
               g_RG_NewsEvents[g_RG_NewsEventCount].currency=cur;
               g_RG_NewsEvents[g_RG_NewsEventCount].impact=impact;
               g_RG_NewsEventCount++;
            }
         }
      }
      pos=b+1;
   }

   // Sort nearest future event first.
   for(int i=0;i<g_RG_NewsEventCount-1;i++)
   {
      int best=i;
      for(int j=i+1;j<g_RG_NewsEventCount;j++)
      {
         if(g_RG_NewsEvents[j].brokerTime < g_RG_NewsEvents[best].brokerTime)
            best=j;
      }
      if(best!=i)
      {
         RG_NewsEvent tmp=g_RG_NewsEvents[i];
         g_RG_NewsEvents[i]=g_RG_NewsEvents[best];
         g_RG_NewsEvents[best]=tmp;
      }
   }

   g_RG_NewsNextEventTime=0;
   if(g_RG_NewsEventCount>0)
      g_RG_NewsNextEventTime=g_RG_NewsEvents[0].brokerTime;

   g_RG_NewsLastDayKey=RG_NewsDayKey(now);
}

// Writes the raw feed to the shared cache (temp file + move, so a reader never
// sees a half-written file).
void RG_NewsSaveCache(char &raw[])
{
   int h=FileOpen(RG_NEWS_CACHE_TMP,FILE_WRITE|FILE_BIN|FILE_COMMON);
   if(h==INVALID_HANDLE) return;
   FileWriteArray(h,raw);
   FileClose(h);
   FileMove(RG_NEWS_CACHE_TMP,FILE_COMMON,RG_NEWS_CACHE_FILE,FILE_COMMON|FILE_REWRITE);
}

// Loads the shared cache into this chart. Returns true when news was applied.
bool RG_NewsLoadCache()
{
   if(!FileIsExist(RG_NEWS_CACHE_FILE,FILE_COMMON)) return(false);

   int h=FileOpen(RG_NEWS_CACHE_FILE,FILE_READ|FILE_BIN|FILE_COMMON|FILE_SHARE_READ);
   if(h==INVALID_HANDLE) return(false);

   int sz=(int)FileSize(h);
   if(sz<20) { FileClose(h); return(false); }

   char buf[];
   ArrayResize(buf,sz);
   int got=(int)FileReadArray(h,buf,0,sz);
   FileClose(h);
   if(got<20) return(false);

   string json=CharArrayToString(buf,0,got,CP_UTF8);

   // A complete feed ends with ']' (ignore trailing white space).
   int len=StringLen(json);
   while(len>0)
   {
      int lastCh=StringGetChar(json,len-1);
      if(lastCh==' ' || lastCh==9 || lastCh==10 || lastCh==13) len--;
      else break;
   }
   if(len<20 || StringGetChar(json,len-1)!=']') return(false);

   g_RG_NewsRawJson=json;
   RG_NewsApplyFilters();
   g_RG_NewsAppliedCurrency=g_RG_GUI_NewsCurrencyMode;
   g_RG_NewsAppliedImpact=g_RG_GUI_NewsImpactMode;
   return(true);
}

bool RG_NewsFetch()
{
   // Only one chart at a time may download, and not more often than
   // RG_NEWS_FETCH_GAP seconds in total (the feed rejects bursts of requests,
   // which is what happens when several charts start together).
   datetime nowLocal=TimeLocal();

   // WebRequest() blocks the whole terminal until it finishes. While an order is
   // open, keep using the cached feed as long as it is younger than a day.
   if(OrdersTotal()>0 && GlobalVariableCheck(RG_NEWS_GV_STAMP))
   {
      double lastGood=GlobalVariableGet(RG_NEWS_GV_STAMP);
      if(lastGood>0.0 && (double)nowLocal-lastGood<86400.0) return(false);
   }

   // Back-off after failures: 45 s, 90 s, 3 min ... up to 30 min between tries.
   double gap=RG_NEWS_FETCH_GAP;
   int fails=(GlobalVariableCheck(RG_NEWS_GV_FAILS) ? (int)GlobalVariableGet(RG_NEWS_GV_FAILS) : 0);
   for(int f=0;f<fails && f<6;f++) gap*=2.0;
   if(gap>1800.0) gap=1800.0;

   if(GlobalVariableCheck(RG_NEWS_GV_LOCK))
   {
      double lk=GlobalVariableGet(RG_NEWS_GV_LOCK);
      if((double)nowLocal-lk<gap) return(false);
      if(!GlobalVariableSetOnCondition(RG_NEWS_GV_LOCK,(double)nowLocal,lk)) return(false);
   }
   else
      GlobalVariableSet(RG_NEWS_GV_LOCK,(double)nowLocal);

   char data[];
   char result[];
   string headers="";
   string resultHeaders="";
   ResetLastError();
   g_RG_NewsLastAttempt=TimeCurrent();

   uint reqStart=GetTickCount();
   int code=WebRequest("GET",RG_NEWS_FF_URL,headers,2000,data,result,resultHeaders);
   uint reqMs=GetTickCount()-reqStart;
   if(code!=200 || reqMs>1500)
      Print("HAMI news: WebRequest code=",code," error=",GetLastError()," time=",IntegerToString((int)reqMs)," ms");

   if(code!=200)
   {
      GlobalVariableSet(RG_NEWS_GV_FAILS,(double)(fails+1));
      // Rate limited: make every chart wait about two minutes.
      if(code==429)
         GlobalVariableSet(RG_NEWS_GV_LOCK,(double)TimeLocal()+90.0);
      return(false);
   }

   string json=CharArrayToString(result,0,-1,CP_UTF8);
   if(StringLen(json)<20)
   {
      GlobalVariableSet(RG_NEWS_GV_FAILS,(double)(fails+1));
      return(false);
   }

   GlobalVariableSet(RG_NEWS_GV_FAILS,0.0);

   g_RG_NewsRawJson=json;
   g_RG_NewsLastFetch=TimeCurrent();
   RG_NewsSaveCache(result);
   g_RG_NewsCacheStamp=TimeLocal();
   GlobalVariableSet(RG_NEWS_GV_STAMP,(double)g_RG_NewsCacheStamp);
   RG_NewsApplyFilters();
   g_RG_NewsAppliedCurrency=g_RG_GUI_NewsCurrencyMode;
   g_RG_NewsAppliedImpact=g_RG_GUI_NewsImpactMode;
   return(true);
}

string RG_NewsImpactLetter(string impact)
{
   if(impact=="High") return("H");
   if(impact=="Medium") return("M");
   return("L");
}

color RG_NewsImpactColor(string impact)
{
   if(impact=="High") return(clrRed);
   if(impact=="Medium") return(clrOrange);
   return(clrSilver);
}

void RG_NewsDraw()
{
   RG_NewsDeleteObjects();
   g_RG_NewsNextEventTime=0;

   if(!g_RG_GUI_NewsEnabled || !RG_NewsTimeframeAllowed())
   {
      g_RG_NewsDrawDirty=false;
      g_RG_NewsLastDrawMinute=-1;
      return;
   }

   int chartWidth=(int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS,0);
   int chartHeight=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,0);
   if(chartWidth<=0 || chartHeight<=0)
   {
      g_RG_NewsDrawDirty=false;
      return;
   }

   // News markers are screen-positioned vertically: they stay attached to
   // the bottom of the chart and therefore never follow the live price.
   // Their X coordinate is recalculated from the real event datetime, so
   // scrolling/zooming the chart keeps them aligned with the news time.
   #define RG_NEWS_LANES 12
   #define RG_NEWS_LABEL_W 62
   #define RG_NEWS_LANE_H 15
   #define RG_NEWS_BOTTOM_GAP 24
   #define RG_NEWS_PIN_GAP 12

   // Use CORNER_LEFT_LOWER for the actual objects.  This makes their
   // vertical position independent of price, chart scale and chart height.
   int bottomY=RG_NEWS_BOTTOM_GAP;
   int pinY=bottomY+RG_NEWS_PIN_GAP;

   int laneRight[RG_NEWS_LANES];
   for(int l=0;l<RG_NEWS_LANES;l++)
      laneRight[l]=-1000000;

   datetime now=TimeCurrent();
   int row=0;

   for(int i=0;i<g_RG_NewsEventCount && row<RG_NEWS_MAX_DISPLAY;i++)
   {
      datetime t=g_RG_NewsEvents[i].brokerTime;
      if(t<=now) continue;

      // Price is used only as a neutral mapping point to obtain the exact
      // screen X for the event time. The created objects themselves are
      // OBJ_LABEL objects and are therefore independent of chart price.
      double mapPrice=(WindowPriceMax(0)+WindowPriceMin(0))/2.0;
      int x=0,py=0;
      if(!ChartTimePriceToXY(0,0,t,mapPrice,x,py))
         continue;
      if(x<2 || x>chartWidth-2)
         continue;

      if(g_RG_NewsNextEventTime==0)
         g_RG_NewsNextEventTime=t;

      int halfW=RG_NEWS_LABEL_W/2;
      int chosen=-1;
      for(int lane=0;lane<RG_NEWS_LANES;lane++)
      {
         if(x-halfW > laneRight[lane]+3)
         {
            chosen=lane;
            break;
         }
      }
      if(chosen<0)
      {
         chosen=0;
         for(int lane=1;lane<RG_NEWS_LANES;lane++)
            if(laneRight[lane]<laneRight[chosen])
               chosen=lane;
      }

      int labelY=bottomY-(chosen*RG_NEWS_LANE_H);
      if(labelY<2) labelY=2;

      string txt=TimeToString(t,TIME_MINUTES)+" "+g_RG_NewsEvents[i].currency;
      color eventColor=RG_NewsImpactColor(g_RG_NewsEvents[i].impact);

      // Pin is also screen-anchored. It marks the same event X and stays
      // in the bottom chart zone regardless of price movement.
      string pinName=RG_NewsPinName(row);
      if(ObjectCreate(0,pinName,OBJ_LABEL,0,0,0))
      {
         ObjectSetInteger(0,pinName,OBJPROP_CORNER,CORNER_LEFT_LOWER);
         ObjectSetInteger(0,pinName,OBJPROP_XDISTANCE,x);
         ObjectSetInteger(0,pinName,OBJPROP_YDISTANCE,pinY);
         ObjectSetString(0,pinName,OBJPROP_TEXT,"^");
         ObjectSetString(0,pinName,OBJPROP_FONT,"Arial");
         ObjectSetInteger(0,pinName,OBJPROP_FONTSIZE,RG_GUI_FS(9));
         ObjectSetInteger(0,pinName,OBJPROP_COLOR,eventColor);
         ObjectSetInteger(0,pinName,OBJPROP_ANCHOR,ANCHOR_CENTER);
         ObjectSetInteger(0,pinName,OBJPROP_SELECTABLE,false);
         ObjectSetInteger(0,pinName,OBJPROP_SELECTED,false);
         ObjectSetInteger(0,pinName,OBJPROP_HIDDEN,true);
         ObjectSetInteger(0,pinName,OBJPROP_BACK,false);
      }

      string name=RG_NewsObjName(row);
      if(ObjectCreate(0,name,OBJ_LABEL,0,0,0))
      {
         ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_LOWER);
         ObjectSetInteger(0,name,OBJPROP_XDISTANCE,x);
         ObjectSetInteger(0,name,OBJPROP_YDISTANCE,labelY);
         ObjectSetString(0,name,OBJPROP_TEXT,txt);
         ObjectSetString(0,name,OBJPROP_FONT,RG_GUI_FONT_NEWS);
         ObjectSetInteger(0,name,OBJPROP_FONTSIZE,RG_GUI_FS(8));
         ObjectSetInteger(0,name,OBJPROP_COLOR,eventColor);
         ObjectSetInteger(0,name,OBJPROP_ANCHOR,ANCHOR_CENTER);
         ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
         ObjectSetInteger(0,name,OBJPROP_SELECTED,false);
         ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
         ObjectSetInteger(0,name,OBJPROP_BACK,false);
      }

      laneRight[chosen]=x+halfW;
      row++;
   }

   g_RG_NewsLastDrawMinute=(int)(now/60);
   g_RG_NewsLastPeriod=Period();
   g_RG_NewsAppliedTimeframe=1;
   g_RG_NewsLastFirstBar=(int)ChartGetInteger(0,CHART_FIRST_VISIBLE_BAR,0);
   g_RG_NewsLastWidth=chartWidth;
   g_RG_NewsLastChartHeight=chartHeight;
   g_RG_NewsDrawDirty=false;
   ChartRedraw();
}

void RG_NewsEngineUpdate()
{
   if(!g_RG_GUI_NewsEnabled)
   {
      if(g_RG_NewsLastDrawMinute>=0)
      {
         RG_NewsDeleteObjects();
         g_RG_NewsLastDrawMinute=-1;
      }
      g_RG_NewsDrawDirty=false;
      return;
   }

   if(!RG_NewsTimeframeAllowed())
   {
      if(g_RG_NewsLastDrawMinute>=0)
      {
         RG_NewsDeleteObjects();
         g_RG_NewsLastDrawMinute=-1;
      }
      g_RG_NewsDrawDirty=false;
      return;
   }

   if(g_RG_NewsLastPeriod!=Period())
      g_RG_NewsDrawDirty=true;

   // Rebuild the filtered list when the broker trading day changes.
   // News is intentionally limited to the current broker/server date.
   datetime now=TimeCurrent();
   int dayKey=RG_NewsDayKey(now);
   if(g_RG_NewsLastDayKey!=dayKey)
   {
      if(g_RG_NewsRawJson!="")
         RG_NewsApplyFilters();
      g_RG_NewsDrawDirty=true;
   }

   int firstBar=(int)ChartGetInteger(0,CHART_FIRST_VISIBLE_BAR,0);
   if(g_RG_NewsLastFirstBar!=firstBar)
      g_RG_NewsDrawDirty=true;

   int chartWidth=(int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS,0);
   int chartHeight=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,0);
   if(g_RG_NewsLastWidth!=chartWidth || g_RG_NewsLastChartHeight!=chartHeight)
      g_RG_NewsDrawDirty=true;

   // Redraw only when the nearest displayed event has expired.
   if(g_RG_NewsNextEventTime>0 && TimeCurrent()>=g_RG_NewsNextEventTime)
      g_RG_NewsDrawDirty=true;

   if(g_RG_NewsAppliedCurrency!=g_RG_GUI_NewsCurrencyMode ||
      g_RG_NewsAppliedImpact!=g_RG_GUI_NewsImpactMode)
   {
      RG_NewsApplyFilters();
      g_RG_NewsAppliedCurrency=g_RG_GUI_NewsCurrencyMode;
      g_RG_NewsAppliedImpact=g_RG_GUI_NewsImpactMode;
      g_RG_NewsDrawDirty=true;
   }

   // Network access is deliberately performed only from the 1-second timer,
   // never from RG_UpdateGUI/OnTick. A short timeout prevents MT4 from
   // becoming unresponsive when the feed is unreachable.
   // (1) Another chart (or an earlier session) already has newer data: use it
   //    at once instead of downloading again.
   double cacheStamp=(GlobalVariableCheck(RG_NEWS_GV_STAMP) ? GlobalVariableGet(RG_NEWS_GV_STAMP) : 0.0);
   if(cacheStamp>0.0 && (double)g_RG_NewsCacheStamp<cacheStamp)
   {
      if(RG_NewsLoadCache())
         g_RG_NewsDrawDirty=true;
      g_RG_NewsCacheStamp=(datetime)cacheStamp;
   }

   // (2) Refresh when the shared data is older than RG_NEWS_REFRESH_SEC. The
   //    download itself is serialized across charts inside RG_NewsFetch().
   if(cacheStamp<=0.0 || (double)TimeLocal()-cacheStamp>=RG_NEWS_REFRESH_SEC)
   {
      if(RG_NewsFetch())
         g_RG_NewsDrawDirty=true;
   }

   if(g_RG_NewsDrawDirty)
      RG_NewsDraw();
}

// Called immediately after a News selector/toggle action. It never performs
// network access; this keeps the panel responsive. Existing cached data is
// applied/drawn immediately and a fresh feed is picked up by the timer.
void RG_NewsUiChanged()
{
   g_RG_NewsDrawDirty=true;
   if(g_RG_GUI_NewsEnabled && g_RG_NewsRawJson!="")
   {
      RG_NewsApplyFilters();
      g_RG_NewsAppliedCurrency=g_RG_GUI_NewsCurrencyMode;
      g_RG_NewsAppliedImpact=g_RG_GUI_NewsImpactMode;
      if(RG_NewsTimeframeAllowed())
         RG_NewsDraw();
   }
   else if(!g_RG_GUI_NewsEnabled)
   {
      RG_NewsDeleteObjects();
      g_RG_NewsLastDrawMinute=-1;
   }
}

#define RG_GUI_RISK_INFO       RG_PREFIX+"RISK_INFO"
#define RG_GUI_ALLOWED_LOT_BG  RG_PREFIX+"ALLOWED_LOT_BG"
#define RG_GUI_PREVIEW_LOT_BG  RG_GUI_ALLOWED_LOT_BG

#define RG_GUI_RISK_MINUS      RG_PREFIX+"RISK_MINUS"
#define RG_GUI_RISK_VALUE      RG_PREFIX+"RISK_VALUE"
#define RG_GUI_RISK_PLUS       RG_PREFIX+"RISK_PLUS"
#define RG_GUI_RISK_PERCENT    RG_PREFIX+"RISK_PERCENT"
#define RG_GUI_RISK_DOLLAR     RG_PREFIX+"RISK_DOLLAR"
#define RG_GUI_RISK_LOT        RG_PREFIX+"RISK_LOT"

#define RG_GUI_SECTION         RG_PREFIX+"OPEN_POSITIONS"
#define RG_GUI_SECTION_TOGGLE  RG_PREFIX+"OPEN_POSITIONS_TOGGLE"
#define RG_GUI_POS_SCROLL_TRACK RG_PREFIX+"OPEN_POSITIONS_SCROLL_TRACK"
#define RG_GUI_POS_SCROLL_THUMB RG_PREFIX+"OPEN_POSITIONS_SCROLL_THUMB"
#define RG_GUI_POS_SCROLL_W 12
#define RG_GUI_SYMBOL          RG_PREFIX+"SYMBOL"
#define RG_GUI_SPREAD          RG_PREFIX+"SPREAD"
#define RG_GUI_PROFIT          RG_PREFIX+"PROFIT"

#define RG_GUI_FOOTER          RG_PREFIX+"FOOTER"
#define RG_GUI_FOOTER_TEXT     RG_PREFIX+"FOOTER_TEXT"
#define RG_GUI_BALANCE_TEXT    RG_PREFIX+"BALANCE_TEXT"
#define RG_GUI_PL_TEXT         RG_PREFIX+"PL_TEXT"
#define RG_GUI_MARKET_BG       RG_PREFIX+"MARKET_BG"
#define RG_GUI_MARKET_MAXLOT   RG_PREFIX+"MARKET_MAXLOT"
#define RG_GUI_MARKET_ACTIVE   RG_PREFIX+"MARKET_ACTIVE"
#define RG_GUI_MARKET_SERVER   RG_PREFIX+"MARKET_SERVER"

#define RG_GUI_POS_PREFIX      RG_PREFIX+"POS_"
#define RG_GUI_POS_ROW         "ROW_"
#define RG_GUI_POS_TEXT        "TEXT_"
#define RG_GUI_POS_INFO        "INFO_"
#define RG_GUI_POS_LOT         "LOT_"
#define RG_GUI_POS_PL_TEXT     "PLTEXT_"
#define RG_GUI_POS_BE          "BE_"
#define RG_GUI_POS_RF          "RF_"
#define RG_GUI_POS_THIRD       "THIRD_"
#define RG_GUI_POS_HALF        "HALF_"
#define RG_GUI_POS_CLOSE       "X_"
#define RG_GUI_POS_TRAILING    "TR_"
#define RG_GUI_POS_ZONE        "ZN_"
#define RG_GUI_POS_PL          "PL_"
#define RG_GUI_POS_PL_DOLLAR   "PL_D_"
#define RG_GUI_POS_PL_PERCENT  "PL_P_"

#define RG_GUI_BG              RG_PAL_BG
#define RG_GUI_HEADER_BG       RG_PAL_HEADER
#define RG_GUI_FOOTER_BG       RG_PAL_HEADER
#define RG_GUI_REFERENCE_PANEL_W 425
#define RG_GUI_ROW_BG          RG_PAL_CARD
#define RG_GUI_ROW_ALT_BG      RG_PAL_CARD_ALT

#define RG_GUI_BORDER          RG_PAL_BORDER
#define RG_GUI_TEXT            RG_PAL_TEXT
#define RG_GUI_MUTED           RG_PAL_MUTED
#define RG_GUI_GREEN           RG_PAL_GREEN
#define RG_GUI_RED             RG_PAL_RED
#define RG_GUI_BLUE            RG_PAL_ACCENT
#define RG_GUI_ORANGE          RG_PAL_GOLD
#define RG_GUI_CYAN            RG_PAL_ACCENT_LIGHT
#define RG_GUI_YELLOW          RG_PAL_ACCENT_LIGHT

#define RG_GUI_EDIT_BG         RG_PAL_EDIT_BG
#define RG_GUI_EDIT_TEXT       RG_PAL_TEXT

//====================================================
// Responsive UI scale
// Reference chart width = 2048 px
// Reference panel width = PanelWidth (normally 640 px)
//====================================================
double g_RG_GUI_UIScale=1.0;
double g_RG_GUI_DisplayScale=1.0;

int RG_GUI_S(int base);
int RG_GUI_FS(int base);
void RG_LicenseApplyStatus();

#define RG_GUI_TITLE_SIZE      RG_GUI_FS(16)
#define RG_GUI_BALANCE_SIZE    RG_GUI_FS(15)
#define RG_GUI_MARKET_TEXT_SIZE RG_GUI_FS(12)
#define RG_GUI_TEXT_SIZE       RG_GUI_FS(11)
#define RG_GUI_POSITION_TEXT_SIZE RG_GUI_FS(10)
#define RG_GUI_STATUS_SIZE     RG_GUI_FS(11)
#define RG_GUI_STATUS_ROW_H    RG_GUI_S(34)
#define RG_GUI_BUTTON_SIZE     RG_GUI_FS(10)

#define RG_GUI_PAD             RG_GUI_S(16)
#define RG_GUI_HEADER_H        RG_GUI_S(50)
#define RG_GUI_TAB_H           RG_GUI_S(42)
#define RG_GUI_JOURNAL_TAB_H   RG_GUI_S(372)

#define RG_GUI_INPUT_W         RG_GUI_S(270)
#define RG_GUI_INPUT_H         RG_GUI_S(42)

#define RG_GUI_BUTTON_W        RG_GUI_S(169)
#define RG_GUI_BUTTON_H        RG_GUI_S(39)
#define RG_GUI_SMALL_BUTTON_W  RG_GUI_S(149)
#define RG_GUI_SMALL_BUTTON_H  RG_GUI_S(40)

#define RG_GUI_ROW_H           RG_GUI_S(105)
#define RG_GUI_SECTION_H       RG_GUI_S(38)
#define RG_GUI_FOOTER_H        RG_GUI_S(46)
#define RG_GUI_MARKET_H        RG_GUI_S(110)

#define RG_GUI_RISK_H          RG_GUI_S(71)
#define RG_GUI_RISK_Y          0
#define RG_GUI_POSITION_TOP    0
#define RG_GUI_ROWS_START      0
#define RG_GUI_PRIMARY_Y       0
#define RG_GUI_FIELDS_Y        0
#define RG_GUI_FIELD_STEP      RG_GUI_S(52)
#define RG_GUI_MODE_Y          0

#define RG_GUI_Z_PANEL         50000
#define RG_GUI_Z_HEADER        50011
#define RG_GUI_Z_TEXT          50019
#define RG_GUI_Z_BUTTON        50029

int  g_RG_GUI_LastChartWidth=0;
int  g_RG_GUI_LastPositionCount=-1;
int  g_RG_GUI_LastPositionTickets[8];
int  g_RG_GUI_LastPositionTypes[8];
int  g_RG_GUI_PositionScroll=0;
#define RG_GUI_VISIBLE_POSITION_ROWS 3

//====================================================
// Runtime panel position / drag state
//====================================================
// g_RG_GUI_PanelX is the LEFT margin when PanelRightAlign=false.
// g_RG_GUI_PanelX is the RIGHT margin when PanelRightAlign=true.
// g_RG_GUI_PanelY is always the TOP margin.
int  g_RG_GUI_PanelX=0;
int  g_RG_GUI_PanelY=0;
bool g_RG_GUI_PanelPositionReady=false;

bool g_RG_GUI_ToolsOpen=false;
bool g_RG_GUI_JournalTabOpen=false;
int  g_RG_GUI_JournalChecklistPage=0;
bool g_RG_GUI_SpecialTimesOpen=true;
bool g_RG_GUI_NewsOpen=true;
bool g_RG_GUI_JournalOpen=false;
bool g_RG_GUI_NewsEnabled=false;
int  g_RG_GUI_NewsTimeframe=1;
int  g_RG_GUI_NewsCurrencyMode=255;
int  g_RG_GUI_NewsImpactMode=1;
int  g_RG_GUI_NewsSelector=0;
bool g_RG_GUI_PanelDragging=false;
bool g_RG_GUI_PanelDragMoved=false;
bool g_RG_GUI_PanelMouseScrollWasEnabled=true;
bool g_RG_GUI_PanelMouseScrollStateCaptured=false;
int  g_RG_GUI_PanelDragStartMouseX=0;
int  g_RG_GUI_PanelDragStartMouseY=0;
int  g_RG_GUI_PanelDragStartX=0;
int  g_RG_GUI_PanelDragStartY=0;

bool g_RG_GUI_PositionsExpanded=true;
bool g_RG_GUI_PanelExpanded=true;
bool g_RG_GUI_PositionPLPercent=false;
int  g_RG_GUI_PositionPLClickMode=0;

//====================================================
// Position object names
//====================================================

string RG_GUI_PosName(string kind,int ticket)
{
   return(RG_GUI_POS_PREFIX+kind+IntegerToString(ticket));
}

string RG_GUI_PosRow(int ticket)
{
   return(RG_GUI_PosName(RG_GUI_POS_ROW,ticket));
}

string RG_GUI_PosText(int ticket)
{
   return(RG_GUI_PosName(RG_GUI_POS_TEXT,ticket));
}

string RG_GUI_PosInfo(int ticket)
{
   return(RG_GUI_PosName(RG_GUI_POS_INFO,ticket));
}

string RG_GUI_PosLot(int ticket)
{
   return(RG_GUI_PosName(RG_GUI_POS_LOT,ticket));
}

string RG_GUI_PosPLText(int ticket)
{
   return(RG_GUI_PosName(RG_GUI_POS_PL_TEXT,ticket));
}

string RG_GUI_PosBE(int ticket)
{
   return(RG_GUI_PosName(RG_GUI_POS_BE,ticket));
}

string RG_GUI_PosRF(int ticket)
{
   return(RG_GUI_PosName(RG_GUI_POS_RF,ticket));
}

string RG_GUI_PosThird(int ticket)
{
   return(RG_GUI_PosName(RG_GUI_POS_THIRD,ticket));
}

string RG_GUI_PosHalf(int ticket)
{
   return(RG_GUI_PosName(RG_GUI_POS_HALF,ticket));
}

string RG_GUI_PosClose(int ticket)
{
   return(RG_GUI_PosName(RG_GUI_POS_CLOSE,ticket));
}

void RG_GUI_UpdatePosZoneButton(int ticket);

string RG_GUI_PosZone(int ticket)
{
   return(RG_GUI_PosName(RG_GUI_POS_ZONE,ticket));
}

string RG_GUI_PosTrailing(int ticket)
{
   return(RG_GUI_PosName(RG_GUI_POS_TRAILING,ticket));
}

string RG_GUI_PosPL(int ticket)
{
   return(RG_GUI_PosName(RG_GUI_POS_PL,ticket));
}

string RG_GUI_PosPLDollar(int ticket)
{
   return(RG_GUI_PosName(RG_GUI_POS_PL_DOLLAR,ticket));
}

string RG_GUI_PosPLPercent(int ticket)
{
   return(RG_GUI_PosName(RG_GUI_POS_PL_PERCENT,ticket));
}

bool RG_GUI_IsPositionObject(string name,string kind)
{
   if(kind==RG_GUI_POS_PL)
   {
      if(StringFind(
         name,
         RG_GUI_POS_PREFIX+RG_GUI_POS_PL_DOLLAR,
         0)==0)
      {
         g_RG_GUI_PositionPLClickMode=1;
         return(true);
      }

      if(StringFind(
         name,
         RG_GUI_POS_PREFIX+RG_GUI_POS_PL_PERCENT,
         0)==0)
      {
         g_RG_GUI_PositionPLClickMode=2;
         return(true);
      }

      if(StringFind(
         name,
         RG_GUI_POS_PREFIX+RG_GUI_POS_PL,
         0)==0)
      {
         g_RG_GUI_PositionPLClickMode=0;
         return(true);
      }
   }

   return(
      StringFind(
         name,
         RG_GUI_POS_PREFIX+kind,
         0)==0
   );
}

int RG_GUI_TicketFromPositionObject(
   string name,
   string kind)
{
   string prefix=
      RG_GUI_POS_PREFIX+kind;

   if(kind==RG_GUI_POS_PL)
   {
      if(StringFind(
         name,
         RG_GUI_POS_PREFIX+RG_GUI_POS_PL_DOLLAR,
         0)==0)
      {
         prefix=
            RG_GUI_POS_PREFIX+RG_GUI_POS_PL_DOLLAR;
      }
      else
      if(StringFind(
         name,
         RG_GUI_POS_PREFIX+RG_GUI_POS_PL_PERCENT,
         0)==0)
      {
         prefix=
            RG_GUI_POS_PREFIX+RG_GUI_POS_PL_PERCENT;
      }
   }

   if(StringFind(name,prefix,0)!=0)
      return(-1);

   return(
      (int)StringToInteger(
         StringSubstr(
            name,
            StringLen(prefix)
         )
      )
   );
}

//====================================================
// Runtime panel position
//====================================================

void RG_GUI_InitPanelPosition()
{
   if(g_RG_GUI_PanelPositionReady)
      return;

   g_RG_GUI_PanelX=PanelX;
   g_RG_GUI_PanelY=PanelY;

   if(g_RG_GUI_PanelX<5)
      g_RG_GUI_PanelX=5;

   if(g_RG_GUI_PanelY<5)
      g_RG_GUI_PanelY=5;

   g_RG_GUI_PanelPositionReady=true;
}

int RG_GUI_GetPanelY()
{
   RG_GUI_InitPanelPosition();
   return(g_RG_GUI_PanelY);
}

//====================================================
// Layout engine
//====================================================

struct RGGuiLayout
{
   int statusY;
   int primaryY;
   int pendingY;
   int fieldsY;
   int utilityY;
   int fieldStep;
   int modeY;
   int riskY;
   int previewLotY;
   int positionY;
   int rowsY;
   int rowsHeight;
   int marketY;
   int footerY;
   int panelH;
   int actionGap;
   int actionX;
   int actionW;
   int setW;
   int labelX;
   int inputX;
   int rightX;
   int contentW;
};

void RG_GUI_CalculateLayout(
   int x,
   int y,
   int w,
   int rowCount,
   bool positionsExpanded,
   RGGuiLayout &L)
{
   if(rowCount<1)
      rowCount=1;

   if(rowCount>RG_GUI_VISIBLE_POSITION_ROWS)
      rowCount=RG_GUI_VISIBLE_POSITION_ROWS;

   L.contentW=
      w-(2*RG_GUI_PAD);

   if(L.contentW<100)
      L.contentW=100;

   L.statusY=0;

   L.riskY=
      y+RG_GUI_HEADER_H+RG_GUI_TAB_H+RG_GUI_S(8);

   L.previewLotY=
      L.riskY+
      RG_GUI_RISK_H+
      RG_GUI_S(8);

   // Allowed Lot card (3 lines: lot, pyramid, split) is RG_GUI_S(92) high.
   // Start BUY/SELL below the full card so the buttons cannot overlap it.
   L.primaryY=
      L.previewLotY+
      RG_GUI_S(92)+
      RG_GUI_S(10);

   L.pendingY=
      L.primaryY+
      RG_GUI_BUTTON_H+
      RG_GUI_S(8);

   L.utilityY=
      L.pendingY+
      RG_GUI_BUTTON_H+
      RG_GUI_S(8);

   L.fieldsY=
      L.utilityY;

   L.fieldStep=0;
   L.modeY=0;

   L.positionY=
      L.utilityY+
      RG_GUI_BUTTON_H+
      RG_GUI_S(10);

   L.rowsY=
      L.positionY+
      RG_GUI_SECTION_H+
      RG_GUI_S(8);

   L.rowsHeight=
      positionsExpanded ?
      rowCount*RG_GUI_ROW_H :
      0;

   L.marketY=
      L.rowsY+
      L.rowsHeight+
      8;

   L.footerY=
      L.marketY+
      RG_GUI_MARKET_H;

   L.panelH=
      (L.footerY+
       RG_GUI_FOOTER_H)-y;

   L.actionGap=RG_GUI_S(10);

   L.actionX=
      x+RG_GUI_PAD;

   // Two wider left columns for BUY/PENDING BUY and
   // SELL/PENDING SELL. SET keeps the right column width.
   L.setW=
      (L.contentW-
       (2*L.actionGap))/3;

   L.actionW=
      (L.contentW-
       L.setW-
       (2*L.actionGap))/2;

   L.labelX=
      x+RG_GUI_PAD;

   L.inputX=0;
   L.rightX=0;
}

//====================================================
// Object helpers
//====================================================

void RG_GUI_DeleteObject(string name)
{
   if(ObjectFind(0,name)>=0)
      ObjectDelete(0,name);
}

//====================================================
// Enable editable preview fields
//====================================================

void RG_GUI_EnablePreviewEdit(string name)
{
   if(ObjectFind(0,name)<0)
      return;

   ObjectSetInteger(
      0,name,
      OBJPROP_READONLY,
      false
   );

   ObjectSetInteger(
      0,name,
      OBJPROP_SELECTABLE,
      true
   );

   ObjectSetInteger(
      0,name,
      OBJPROP_SELECTED,
      false
   );

   ObjectSetInteger(
      0,name,
      OBJPROP_HIDDEN,
      true
   );

   ObjectSetInteger(
      0,name,
      OBJPROP_ZORDER,
      60000
   );
}

void RG_GUI_DeletePositionObjects()
{
   for(int i=ObjectsTotal()-1;i>=0;i--)
   {
      string name=ObjectName(i);

      if(StringFind(
         name,
         RG_GUI_POS_PREFIX,
         0)==0)
      {
         ObjectDelete(0,name);
      }
   }
}

void RG_DeletePanel()
{
   RG_GUI_DeletePositionObjects();

   // Tools objects are part of the panel lifecycle. Remove them explicitly
   // so Trade and Tools surfaces can never remain visible behind each other.
   for(int ti=ObjectsTotal()-1;ti>=0;ti--)
   {
      string tn=ObjectName(ti);
      if(StringFind(tn,RG_GUI_TOOLS_PREFIX,0)==0 ||
         tn==RG_PREFIX+"TOOLS_BG" ||
         tn==RG_PREFIX+"TOOLS_TITLE" ||
         tn==RG_PREFIX+"TOOLS_CLOCK" ||
         tn==RG_PREFIX+"TOOLS_HINT")
         ObjectDelete(0,tn);
   }

   for(int i=ObjectsTotal()-1;i>=0;i--)
   {
      string stale=ObjectName(i);

      if(StringFind(
         stale,
         RG_PREFIX,
         0)==0)
      {
         // Special Times and News belong to the chart timeline, not to
         // the draggable panel. Never delete them during panel rebuilds.
         if(StringFind(stale,"RG_ST_",0)==0 ||
            StringFind(stale,RG_NEWS_OBJ_PREFIX,0)==0)
            continue;

         ObjectDelete(0,stale);
      }
   }

   g_RG_GUI_LastChartWidth=0;
   g_RG_GUI_LastPositionCount=-1;
   for(int k=0;k<8;k++)
      g_RG_GUI_LastPositionTickets[k]=-1;
   g_RG_GUI_PositionPLClickMode=0;

   ChartRedraw();
}

//====================================================
// Rectangle
//====================================================

bool RG_GUI_CreateRect(
   string name,
   int x,
   int y,
   int width,
   int height,
   color background,
   color border,
   int zorder)
{
   RG_GUI_DeleteObject(name);

   if(!ObjectCreate(
      0,
      name,
      OBJ_RECTANGLE_LABEL,
      0,
      0,
      0))
   {
      return(false);
   }

   ObjectSetInteger(
      0,name,
      OBJPROP_CORNER,
      CORNER_LEFT_UPPER
   );

   ObjectSetInteger(
      0,name,
      OBJPROP_XDISTANCE,x
   );

   ObjectSetInteger(
      0,name,
      OBJPROP_YDISTANCE,y
   );

   ObjectSetInteger(
      0,name,
      OBJPROP_XSIZE,width
   );

   ObjectSetInteger(
      0,name,
      OBJPROP_YSIZE,height
   );

   ObjectSetInteger(
      0,name,
      OBJPROP_BGCOLOR,
      background
   );

   ObjectSetInteger(
      0,name,
      OBJPROP_BORDER_COLOR,
      border
   );

   ObjectSetInteger(
      0,name,
      OBJPROP_COLOR,
      border
   );

   // Flat border: with the default bevel MT4 ignores BORDER_COLOR and
   // draws grey/light 3D edges (seen on the panel frame and the cards).
   ObjectSetInteger(
      0,name,
      OBJPROP_BORDER_TYPE,
      BORDER_FLAT
   );

   ObjectSetInteger(
      0,name,
      OBJPROP_FILL,
      true
   );

   ObjectSetInteger(
      0,name,
      OBJPROP_BACK,
      false
   );

   ObjectSetInteger(
      0,name,
      OBJPROP_SELECTABLE,
      false
   );

   ObjectSetInteger(
      0,name,
      OBJPROP_SELECTED,
      false
   );

   ObjectSetInteger(
      0,name,
      OBJPROP_HIDDEN,
      true
   );

   ObjectSetInteger(
      0,name,
      OBJPROP_ZORDER,
      zorder
   );

   return(true);
}

//====================================================
// HAMI header logo (OBJ_BITMAP_LABEL from an embedded BMP resource)
//====================================================
int RG_GUI_HeaderLogoSize()
{
   int room=RG_GUI_HEADER_H-RG_GUI_S(4);
   if(room>=64) return(64);
   if(room>=52) return(52);
   if(room>=44) return(44);
   return(36);
}

void RG_GUI_CreateHeaderLogo(int x,int y)
{
   int size=RG_GUI_HeaderLogoSize();
   string res="::Include\\HAMI\\HAMI_logo_"+IntegerToString(size)+".bmp";

   if(ObjectFind(0,RG_GUI_HEADER_LOGO)<0)
      ObjectCreate(0,RG_GUI_HEADER_LOGO,OBJ_BITMAP_LABEL,0,0,0);

   ObjectSetInteger(0,RG_GUI_HEADER_LOGO,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,RG_GUI_HEADER_LOGO,OBJPROP_ANCHOR,ANCHOR_LEFT_UPPER);
   ObjectSetInteger(0,RG_GUI_HEADER_LOGO,OBJPROP_XDISTANCE,x+RG_GUI_S(8));
   ObjectSetInteger(0,RG_GUI_HEADER_LOGO,OBJPROP_YDISTANCE,y+1+((RG_GUI_HEADER_H-1-size)/2));
   ObjectSetString(0,RG_GUI_HEADER_LOGO,OBJPROP_BMPFILE,0,res);
   ObjectSetString(0,RG_GUI_HEADER_LOGO,OBJPROP_BMPFILE,1,res);
   ObjectSetInteger(0,RG_GUI_HEADER_LOGO,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,RG_GUI_HEADER_LOGO,OBJPROP_SELECTED,false);
   ObjectSetInteger(0,RG_GUI_HEADER_LOGO,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,RG_GUI_HEADER_LOGO,OBJPROP_BACK,false);
   ObjectSetInteger(0,RG_GUI_HEADER_LOGO,OBJPROP_ZORDER,RG_GUI_Z_BUTTON+5);
}

//====================================================
// Button
//====================================================

// HAMI: border of a button = lighter shade of its own fill, so coloured
// buttons (BUY/SELL/SET/CLOSE ALL...) get a thin glow-like edge and the
// dark secondary buttons keep the navy card border.
color RG_GUI_ButtonBorder(color fill)
{
   if(fill==RG_GUI_HEADER_BG || fill==RG_GUI_BG || fill==RG_GUI_ROW_BG)
      return(RG_GUI_BORDER);

   int r=(int)(fill&0xFF);
   int g=(int)((fill>>8)&0xFF);
   int b=(int)((fill>>16)&0xFF);
   r=r+((255-r)*35)/100;
   g=g+((255-g)*35)/100;
   b=b+((255-b)*35)/100;
   return((color)(r|(g<<8)|(b<<16)));
}


bool RG_GUI_CreateButton(
   string name,
   string text,
   int x,
   int y,
   int width,
   int height,
   color background,
   color textColor,
   int zorder)
{
   RG_GUI_DeleteObject(name);

   if(!ObjectCreate(
      0,
      name,
      OBJ_BUTTON,
      0,
      0,
      0))
   {
      return(false);
   }

   ObjectSetInteger(
      0,name,
      OBJPROP_CORNER,
      CORNER_LEFT_UPPER
   );

   ObjectSetInteger(
      0,name,
      OBJPROP_XDISTANCE,x
   );

   ObjectSetInteger(
      0,name,
      OBJPROP_YDISTANCE,y
   );

   ObjectSetInteger(
      0,name,
      OBJPROP_XSIZE,width
   );

   ObjectSetInteger(
      0,name,
      OBJPROP_YSIZE,height
   );

   ObjectSetString(
      0,name,
      OBJPROP_TEXT,
      text
   );

   ObjectSetString(
      0,name,
      OBJPROP_FONT,
      RG_GUI_FONT
   );

   ObjectSetInteger(
      0,name,
      OBJPROP_FONTSIZE,
      RG_GUI_BUTTON_SIZE
   );

   ObjectSetInteger(
      0,name,
      OBJPROP_BGCOLOR,
      background
   );

   ObjectSetInteger(
      0,name,
      OBJPROP_COLOR,
      textColor
   );

   // MT4 compatibility: explicitly apply button text color through
   // the legacy API as well, preventing terminal/theme defaults from
   // leaving OBJ_BUTTON text black on some MT4 builds.
   ObjectSetText(
      name,
      text,
      RG_GUI_BUTTON_SIZE,
      RG_GUI_FONT,
      textColor
   );

   // Re-assert the modern property after ObjectSetText().
   ObjectSetInteger(
      0,name,
      OBJPROP_COLOR,
      textColor
   );

   ObjectSetInteger(
      0,name,
      OBJPROP_BORDER_COLOR,
      RG_GUI_ButtonBorder(background)
   );

   ObjectSetInteger(
      0,name,
      OBJPROP_SELECTABLE,
      false
   );

   ObjectSetInteger(
      0,name,
      OBJPROP_SELECTED,
      false
   );

   ObjectSetInteger(
      0,name,
      OBJPROP_HIDDEN,
      true
   );

   ObjectSetInteger(
      0,name,
      OBJPROP_BACK,
      false
   );

   ObjectSetInteger(
      0,name,
      OBJPROP_ZORDER,
      zorder
   );

   ObjectSetString(
      0,name,
      OBJPROP_TOOLTIP,
      ""
   );

   return(true);
}

//====================================================
// Text
//====================================================

bool RG_GUI_CreateText(
   string name,
   string text,
   int x,
   int y,
   color textColor,
   int fontSize,
   int zorder)
{
   RG_GUI_DeleteObject(name);

   if(!ObjectCreate(
      0,
      name,
      OBJ_LABEL,
      0,
      0,
      0))
   {
      return(false);
   }

   ObjectSetInteger(
      0,name,
      OBJPROP_CORNER,
      CORNER_LEFT_UPPER
   );

   ObjectSetInteger(
      0,name,
      OBJPROP_XDISTANCE,x
   );

   ObjectSetInteger(
      0,name,
      OBJPROP_YDISTANCE,y
   );

   ObjectSetString(
      0,name,
      OBJPROP_TEXT,
      text
   );

   ObjectSetString(
      0,name,
      OBJPROP_FONT,
      RG_GUI_FONT
   );

   ObjectSetInteger(
      0,name,
      OBJPROP_FONTSIZE,
      fontSize
   );

   ObjectSetInteger(
      0,name,
      OBJPROP_COLOR,
      textColor
   );

   ObjectSetInteger(
      0,name,
      OBJPROP_SELECTABLE,
      false
   );

   ObjectSetInteger(
      0,name,
      OBJPROP_SELECTED,
      false
   );

   ObjectSetInteger(
      0,name,
      OBJPROP_HIDDEN,
      true
   );

   ObjectSetInteger(
      0,name,
      OBJPROP_BACK,
      false
   );

   ObjectSetInteger(
      0,name,
      OBJPROP_ZORDER,
      zorder
   );

   return(true);
}

void RG_GUI_SetText(
   string name,
   string text,
   color textColor)
{
   if(ObjectFind(0,name)<0)
      return;

   ObjectSetString(
      0,name,
      OBJPROP_TEXT,
      text
   );

   ObjectSetInteger(
      0,name,
      OBJPROP_COLOR,
      textColor
   );
}

void RG_StatusReady()
{
   RG_GUI_SetText(
      RG_GUI_STATUS,
      "Status : BUY/SELL = Preview | SET = Send",
      RG_GUI_YELLOW
   );
}

//====================================================
// Chart / panel layout
//====================================================

int RG_GUI_GetPanelWidth()
{
   int chartWidth=(int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS,0);

   if(chartWidth<=0)
      chartWidth=2048;

   long dpi=(long)TerminalInfoInteger(TERMINAL_SCREEN_DPI);
   if(dpi<=0)
      dpi=96;

   g_RG_GUI_DisplayScale=((double)dpi)/96.0;

   // Reference geometry: 2048px chart -> 370px panel.
   // The panel follows the chart proportion instead of being fixed to 640px.
   double scale=((double)chartWidth)/2048.0;

   if(scale<0.75)
      scale=0.75;

   if(scale>1.75)
      scale=1.75;

   g_RG_GUI_UIScale=scale;

   int w=(int)MathRound(((double)RG_GUI_REFERENCE_PANEL_W)*scale);

   // Keep a functional minimum width for the fixed Trade-tab controls.
   // The panel remains proportional on normal/larger charts, but the
   // minimum prevents the Risk row from overflowing its own panel.
   if(w<360)
      w=360;

   return(w);
}

int RG_GUI_S(int base)
{
   double scale=g_RG_GUI_UIScale;
   if(scale<=0.0)
      scale=1.0;

   int v=(int)MathRound(((double)base)*scale);
   if(v<1)
      v=1;

   return(v);
}

int RG_GUI_FS(int base)
{
   double uiScale=g_RG_GUI_UIScale;
   if(uiScale<=0.0)
      uiScale=1.0;

   double dpiScale=g_RG_GUI_DisplayScale;
   if(dpiScale<=0.0)
      dpiScale=1.0;

   // Geometry follows chart width. Font size is additionally normalized
   // against Windows/terminal DPI so the visual size remains consistent
   // across 100%, 125% and 150% display scaling.
   int v=(int)MathRound(((double)base)*uiScale/dpiScale);
   if(v<8)
      v=8;
   return(v);
}

int RG_GUI_GetPanelX(int width)
{
   RG_GUI_InitPanelPosition();

   int chartWidth=
      (int)ChartGetInteger(
         0,
         CHART_WIDTH_IN_PIXELS,
         0
      );

   if(PanelRightAlign)
   {
      int x=
         chartWidth-
         width-
         g_RG_GUI_PanelX;

      if(x<5)
         x=5;

      return(x);
   }

   return(g_RG_GUI_PanelX);
}

void RG_GUI_ReserveChartSpace(int width)
{
   RG_GUI_InitPanelPosition();

   if(!PanelRightAlign)
      return;

   int chartWidth=
      (int)ChartGetInteger(
         0,
         CHART_WIDTH_IN_PIXELS,
         0
      );

   if(chartWidth<=0)
      return;

   double percent=
      100.0*
      (width+PanelX+5)/
      chartWidth;

   if(percent<10.0)
      percent=10.0;

   if(percent>50.0)
      percent=50.0;

   ChartSetInteger(
      0,
      CHART_SHIFT,
      true
   );

   ChartSetDouble(
      0,
      CHART_SHIFT_SIZE,
      percent
   );
}

//====================================================
// Managed/account-wide active positions
//====================================================

bool RG_GUI_IsPendingType(int type)
{
   return(
      type==OP_BUYLIMIT  ||
      type==OP_SELLLIMIT ||
      type==OP_BUYSTOP   ||
      type==OP_SELLSTOP
   );
}

string RG_GUI_PendingTypeName(int type)
{
   if(type==OP_BUYLIMIT)  return("BUY LIMIT");
   if(type==OP_SELLLIMIT) return("SELL LIMIT");
   if(type==OP_BUYSTOP)   return("BUY STOP");
   if(type==OP_SELLSTOP)  return("SELL STOP");
   return("");
}

// Open positions AND pending orders are listed in OPEN POSITIONS
// (a pending order has a CANCEL ORDER button instead of the BE/RF/TP row).
bool RG_GUI_IsManagedOrder()
{
   return(
      OrderType()==OP_BUY ||
      OrderType()==OP_SELL ||
      RG_GUI_IsPendingType(OrderType())
   );
}

int RG_GUI_PendingOrderCount()
{
   int count=0;

   for(int i=OrdersTotal()-1;i>=0;i--)
   {
      if(!OrderSelect(i,SELECT_BY_POS,MODE_TRADES))
         continue;

      if(RG_GUI_IsPendingType(OrderType()))
         count++;
   }

   return(count);
}

string RG_GUI_PositionCaptionCounts(int total)
{
   int pending=RG_GUI_PendingOrderCount();
   int live=total-pending;
   if(live<0)
      live=0;

   string text="OPEN POSITIONS ("+IntegerToString(live)+")";

   if(pending>0)
      text+="  PENDING ("+IntegerToString(pending)+")";

   return(text);
}

// Counts TRADES, not tickets: all parts of one split SET share the group id
// in their comment ("RG G<group> T<level>") and count as ONE position.
// Live orders without that tag count one each, as before.
int RG_GUI_ActivePositionCount()
{
   int count=0;
   int seenGroups[];
   int seenN=0;

   for(int i=OrdersTotal()-1;i>=0;i--)
   {
      if(!OrderSelect(
         i,
         SELECT_BY_POS,
         MODE_TRADES))
      {
         continue;
      }

      if(OrderType()!=OP_BUY &&
         OrderType()!=OP_SELL)
      {
         continue;
      }

      int gid=0;
      int lvl=0;

      if(RG_SplitParse(OrderComment(),gid,lvl))
      {
         bool seen=false;

         for(int k=0;k<seenN;k++)
         {
            if(seenGroups[k]==gid)
            {
               seen=true;
               break;
            }
         }

         if(seen)
            continue;

         ArrayResize(seenGroups,seenN+1);
         seenGroups[seenN]=gid;
         seenN++;
      }

      count++;
   }

   return(count);
}

//====================================================
// Position row
//
// IMPORTANT:
// Lot / P&L information is now separated into dedicated
// labels. The P/L $/% buttons have their own area and
// cannot overlap the information text.
//====================================================

// Body of a PENDING order row: type, lot, entry (+SL/TP) and one wide red
// CANCEL ORDER button (named like the X button, so the normal click path
// finds the ticket; the click handler deletes the order instead of closing).
// Maximum characters of the TRADE DESCRIPTION text (the stored file has no limit).
#define RG_GUI_DESCRIPTION_MAX 1500

// " | TP1" / " | TP3": which take-profit a part of a split trade belongs to
// (TP1 = nearest). Empty for ordinary single orders. The order must be selected.
string RG_GUI_SplitTagText()
{
   int gid=0;
   int lvl=0;

   if(!RG_SplitParse(OrderComment(),gid,lvl))
      return("");

   return("  |  TP"+IntegerToString(lvl));
}

// Estimated pixel width of a row text. No GDI calls: pure arithmetic, safe to
// run on every refresh.
int RG_GUI_RowTextWidth(string text,int fs)
{
   double disp=g_RG_GUI_DisplayScale;
   if(disp<=0.0)
      disp=1.0;

   // Points -> pixels depends on the Windows display scale. Calibrated on the
   // user's screenshots (about 8.3 px per character at the normal row font).
   return((int)(StringLen(text)*fs*disp*0.74));
}

// Left X of a row title so the text is centred in the row and never leaves it.
int RG_GUI_RowTitleX(string text,int x,int width)
{
   int tx=x+((width-RG_GUI_RowTextWidth(text,RG_GUI_POSITION_TEXT_SIZE))/2);
   if(tx<x+RG_GUI_S(10))
      tx=x+RG_GUI_S(10);
   return(tx);
}

void RG_GUI_DrawPendingRowBody(int ticket,int x,int y,int width)
{
   if(!OrderSelect(ticket,SELECT_BY_TICKET))
      return;

   string symbol=OrderSymbol();
   int digits=(int)MarketInfo(symbol,MODE_DIGITS);
   int type=OrderType();
   double lots=OrderLots();
   double entry=OrderOpenPrice();
   double sl=OrderStopLoss();
   double tp=OrderTakeProfit();

   string pendingTitle=symbol+"  |  "+RG_GUI_PendingTypeName(type)+RG_GUI_SplitTagText();

   RG_GUI_CreateText(
      RG_GUI_PosText(ticket),
      pendingTitle,
      RG_GUI_RowTitleX(pendingTitle,x,width),
      y+8,
      RG_GUI_TEXT,
      RG_GUI_POSITION_TEXT_SIZE,
      RG_GUI_Z_TEXT
   );

   RG_GUI_CreateText(
      RG_GUI_PosLot(ticket),
      "Lot : "+DoubleToString(lots,2),
      x+RG_GUI_S(12),
      y+RG_GUI_S(40),
      RG_GUI_TEXT,
      RG_GUI_POSITION_TEXT_SIZE,
      RG_GUI_Z_TEXT
   );

   string info="@ "+DoubleToString(entry,digits);
   if(sl>0.0)
      info+="  SL "+DoubleToString(sl,digits);
   if(tp>0.0)
      info+="  TP "+DoubleToString(tp,digits);

   // The entry / SL / TP line used to start at a fixed X and ran over the right
   // frame and the scrollbar. Keep it between the Lot text and the row's right
   // edge: right-aligned, and a smaller font only when it still does not fit.
   int infoFs=RG_GUI_POSITION_TEXT_SIZE;
   int infoLeftLimit=x+RG_GUI_S(12)+RG_GUI_RowTextWidth("Lot : 0.00",RG_GUI_POSITION_TEXT_SIZE)+RG_GUI_S(10);
   int infoRight=x+width-RG_GUI_S(10);
   int infoAvail=infoRight-infoLeftLimit;
   int infoW=RG_GUI_RowTextWidth(info,infoFs);
   while(infoW>infoAvail && infoFs>7)
   {
      infoFs--;
      infoW=RG_GUI_RowTextWidth(info,infoFs);
   }
   int infoX=infoRight-infoW;
   if(infoX<infoLeftLimit)
      infoX=infoLeftLimit;

   RG_GUI_CreateText(
      RG_GUI_PosInfo(ticket),
      info,
      infoX,
      y+RG_GUI_S(40),
      RG_GUI_YELLOW,
      infoFs,
      RG_GUI_Z_TEXT
   );

   RG_GUI_CreateButton(
      RG_GUI_PosClose(ticket),
      "CANCEL ORDER",
      x+RG_GUI_S(10),
      y+RG_GUI_S(70),
      width-RG_GUI_S(20),
      RG_GUI_S(32),
      RG_GUI_RED,
      RG_GUI_TEXT,
      RG_GUI_Z_BUTTON
   );

   ObjectSetString(0,RG_GUI_PosClose(ticket),OBJPROP_TOOLTIP,"Delete this pending order");
}

void RG_GUI_DrawPositionRow(
   int ticket,
   int rowIndex,
   int x,
   int y,
   int width)
{
   if(!OrderSelect(
      ticket,
      SELECT_BY_TICKET))
   {
      return;
   }

   if(!RG_GUI_IsManagedOrder())
      return;

   color rowColor=
      (
         rowIndex%2==0 ?
         RG_GUI_ROW_BG :
         RG_GUI_ROW_ALT_BG
      );

   RG_GUI_CreateRect(
      RG_GUI_PosRow(ticket),
      x,
      y,
      width,
      RG_GUI_ROW_H,
      rowColor,
      RG_GUI_BORDER,
      RG_GUI_Z_PANEL+1
   );

   if(RG_GUI_IsPendingType(OrderType()))
   {
      RG_GUI_DrawPendingRowBody(ticket,x,y,width);
      return;
   }

   string side=
      (
         OrderType()==OP_BUY ?
         "BUY" :
         "SELL"
      );

   string symbol=
      OrderSymbol();

   double profit=
      OrderProfit()+
      OrderSwap()+
      OrderCommission();

   color pColor=
      (
         profit>=0 ?
         RG_GUI_GREEN :
         RG_GUI_RED
      );

   string state=
      (
         RG_IsRiskFreeDone(ticket) ?
         "  RF" :
         ""
      );

   //=================================================
   // Position title
   //=================================================

   string title=
      symbol+
      "  |  "+
      side+
      RG_GUI_SplitTagText();

   RG_GUI_CreateText(
      RG_GUI_PosText(ticket),
      title,
      x+(width/2),
      y+8,
      RG_GUI_TEXT,
      RG_GUI_POSITION_TEXT_SIZE,
      RG_GUI_Z_TEXT
   );

   ObjectSetInteger(
      0,
      RG_GUI_PosText(ticket),
      OBJPROP_XDISTANCE,
      x+(width/2)-RG_GUI_S(70)
   );

   //=================================================
   // Information row
   //
   // OLD:
   // One long text + $/% buttons on top of it.
   //
   // NEW:
   // Lot and P/L are separate labels.
   //=================================================

   double balance=
      AccountBalance();

   double pct=
      (
         balance>0.0 ?
         (profit/balance)*100.0 :
         0.0
      );

   string plText="";

   if(g_RG_GUI_PositionPLPercent)
   {
      plText=
         "P/L : "+
         (
            pct>=0.0 ?
            "+" :
            ""
         )+
         DoubleToString(pct,2)+
         "%"+
         state;
   }
   else
   {
      plText=
         "P/L : "+
         (
            profit>=0.0 ?
            "+$" :
            "-$"
         )+
         DoubleToString(
            MathAbs(profit),
            2
         )+
         state;
   }

   // Dedicated Lot label.
   RG_GUI_CreateText(
      RG_GUI_PosLot(ticket),
      "Lot : "+
      DoubleToString(
         OrderLots(),
         2
      ),
      x+RG_GUI_S(12),
      y+RG_GUI_S(40),
      RG_GUI_TEXT,
      RG_GUI_POSITION_TEXT_SIZE,
      RG_GUI_Z_TEXT
   );

   // Dedicated P/L label.
   // It is positioned before the $/% selector area.
   RG_GUI_CreateText(
      RG_GUI_PosPLText(ticket),
      plText,
      x+RG_GUI_S(150),
      y+RG_GUI_S(40),
      pColor,
      RG_GUI_POSITION_TEXT_SIZE,
      RG_GUI_Z_TEXT
   );

   //=================================================
   // P/L display selector
   //=================================================

   int plButtonW=RG_GUI_S(34);
   int plGap=RG_GUI_S(4);

   int plX=
      x+
      width-
      (
         (plButtonW*2)+
         plGap+
         12
      );

   RG_GUI_CreateButton(
      RG_GUI_PosPLDollar(ticket),
      "$",
      plX,
      y+RG_GUI_S(32),
      plButtonW,
      28,
      (
         g_RG_GUI_PositionPLPercent ?
         RG_GUI_HEADER_BG :
         RG_GUI_BLUE
      ),
      RG_GUI_TEXT,
      RG_GUI_Z_BUTTON
   );

   RG_GUI_CreateButton(
      RG_GUI_PosPLPercent(ticket),
      "%",
      plX+
      plButtonW+
      plGap,
      y+RG_GUI_S(32),
      plButtonW,
      28,
      (
         g_RG_GUI_PositionPLPercent ?
         RG_GUI_BLUE :
         RG_GUI_HEADER_BG
      ),
      RG_GUI_TEXT,
      RG_GUI_Z_BUTTON
   );

   //=================================================
   // Position management controls
   //=================================================

   int buttonW=RG_GUI_S(52);
   int zoneW=RG_GUI_S(34);
   int buttonH=RG_GUI_S(32);
   int gap=RG_GUI_S(5);

   // Seven controls: BE RF 1/3 1/2 TR X + Z (zones of this position).
   int maxBtn=(width-RG_GUI_S(12)-zoneW-(gap*6))/6;

   if(buttonW>maxBtn)
      buttonW=maxBtn;

   int total=
      (buttonW*6)+
      zoneW+
      (gap*6);

   int bx=
      x+
      (width-total)/2;

   int by=
      y+RG_GUI_S(70);

   RG_GUI_CreateButton(
      RG_GUI_PosBE(ticket),
      "BE",
      bx,
      by,
      buttonW,
      buttonH,
      RG_GUI_BLUE,
      RG_GUI_TEXT,
      RG_GUI_Z_BUTTON
   );

   RG_GUI_CreateButton(
      RG_GUI_PosRF(ticket),
      "RF",
      bx+
      ((buttonW+gap)*1),
      by,
      buttonW,
      buttonH,
      RG_GUI_BLUE,
      RG_GUI_TEXT,
      RG_GUI_Z_BUTTON
   );

   RG_GUI_CreateButton(
      RG_GUI_PosThird(ticket),
      "1/3",
      bx+
      ((buttonW+gap)*2),
      by,
      buttonW,
      buttonH,
      RG_GUI_BLUE,
      RG_GUI_TEXT,
      RG_GUI_Z_BUTTON
   );

   RG_GUI_CreateButton(
      RG_GUI_PosHalf(ticket),
      "1/2",
      bx+
      ((buttonW+gap)*3),
      by,
      buttonW,
      buttonH,
      RG_GUI_BLUE,
      RG_GUI_TEXT,
      RG_GUI_Z_BUTTON
   );

   RG_GUI_CreateButton(
      RG_GUI_PosTrailing(ticket),
      "TR",
      bx+
      ((buttonW+gap)*4),
      by,
      buttonW,
      buttonH,
      RG_GUI_BLUE,
      RG_GUI_TEXT,
      RG_GUI_Z_BUTTON
   );

   RG_GUI_CreateButton(
      RG_GUI_PosClose(ticket),
      "X",
      bx+
      ((buttonW+gap)*5),
      by,
      buttonW,
      buttonH,
      RG_GUI_RED,
      RG_GUI_TEXT,
      RG_GUI_Z_BUTTON
   );

   // Live zones of THIS position on / off.
   RG_GUI_CreateButton(
      RG_GUI_PosZone(ticket),
      "Z",
      bx+
      ((buttonW+gap)*6),
      by,
      zoneW,
      buttonH,
      RG_GUI_GREEN,
      RG_GUI_TEXT,
      RG_GUI_Z_BUTTON
   );
   ObjectSetString(0,RG_GUI_PosZone(ticket),OBJPROP_TOOLTIP,"Show / hide the live zones of this position");
   RG_GUI_UpdatePosZoneButton(ticket);
}

void RG_GUI_RebuildPositionRows(
   int x,
   int y,
   int width,
   int maxRows)
{
   RG_GUI_DeletePositionObjects();

   if(maxRows<1)
      maxRows=1;
   if(maxRows>RG_GUI_VISIBLE_POSITION_ROWS)
      maxRows=RG_GUI_VISIBLE_POSITION_ROWS;

   int total=RG_GUI_GetPositionCount();
   int maxScroll=total-RG_GUI_VISIBLE_POSITION_ROWS;
   if(maxScroll<0)
      maxScroll=0;

   if(g_RG_GUI_PositionScroll<0)
      g_RG_GUI_PositionScroll=0;
   if(g_RG_GUI_PositionScroll>maxScroll)
      g_RG_GUI_PositionScroll=maxScroll;

   int skipped=0;
   int row=0;

   for(int i=OrdersTotal()-1;
       i>=0 && row<maxRows;
       i--)
   {
      if(!OrderSelect(i,SELECT_BY_POS,MODE_TRADES))
         continue;

      if(!RG_GUI_IsManagedOrder())
         continue;

      if(skipped<g_RG_GUI_PositionScroll)
      {
         skipped++;
         continue;
      }

      RG_GUI_DrawPositionRow(
         OrderTicket(),
         row,
         x,
         y+(row*RG_GUI_ROW_H),
         width
      );

      row++;
   }
}

bool RG_GUI_PositionStructureChanged(int maxRows)
{
   int tickets[8];
   int types[8];
   int count=0;

   ArrayInitialize(tickets,-1);
   ArrayInitialize(types,-1);

   if(maxRows<1)
      maxRows=1;
   if(maxRows>RG_GUI_VISIBLE_POSITION_ROWS)
      maxRows=RG_GUI_VISIBLE_POSITION_ROWS;

   int total=RG_GUI_GetPositionCount();
   int maxScroll=total-RG_GUI_VISIBLE_POSITION_ROWS;
   if(maxScroll<0)
      maxScroll=0;

   if(g_RG_GUI_PositionScroll>maxScroll)
      g_RG_GUI_PositionScroll=maxScroll;
   if(g_RG_GUI_PositionScroll<0)
      g_RG_GUI_PositionScroll=0;

   int skipped=0;

   for(int i=OrdersTotal()-1;
       i>=0 && count<maxRows;
       i--)
   {
      if(!OrderSelect(i,SELECT_BY_POS,MODE_TRADES))
         continue;

      if(!RG_GUI_IsManagedOrder())
         continue;

      if(skipped<g_RG_GUI_PositionScroll)
      {
         skipped++;
         continue;
      }

      tickets[count]=OrderTicket();
      types[count]=OrderType();
      count++;
   }

   if(count!=g_RG_GUI_LastPositionCount)
      return(true);

   for(int j=0;j<count;j++)
   {
      if(tickets[j]!=g_RG_GUI_LastPositionTickets[j])
         return(true);

      if(types[j]!=g_RG_GUI_LastPositionTypes[j])
         return(true);
   }

   return(false);
}

void RG_GUI_CachePositionStructure(int maxRows)
{
   g_RG_GUI_LastPositionCount=0;
   for(int k=0;k<8;k++)
   {
      g_RG_GUI_LastPositionTickets[k]=-1;
      g_RG_GUI_LastPositionTypes[k]=-1;
   }

   if(maxRows<1)
      maxRows=1;
   if(maxRows>RG_GUI_VISIBLE_POSITION_ROWS)
      maxRows=RG_GUI_VISIBLE_POSITION_ROWS;

   int total=RG_GUI_GetPositionCount();
   int maxScroll=total-RG_GUI_VISIBLE_POSITION_ROWS;
   if(maxScroll<0)
      maxScroll=0;

   if(g_RG_GUI_PositionScroll>maxScroll)
      g_RG_GUI_PositionScroll=maxScroll;
   if(g_RG_GUI_PositionScroll<0)
      g_RG_GUI_PositionScroll=0;

   int skipped=0;

   for(int i=OrdersTotal()-1;
       i>=0 && g_RG_GUI_LastPositionCount<maxRows;
       i--)
   {
      if(!OrderSelect(i,SELECT_BY_POS,MODE_TRADES))
         continue;

      if(!RG_GUI_IsManagedOrder())
         continue;

      if(skipped<g_RG_GUI_PositionScroll)
      {
         skipped++;
         continue;
      }

      g_RG_GUI_LastPositionTickets[g_RG_GUI_LastPositionCount]=OrderTicket();
      g_RG_GUI_LastPositionTypes[g_RG_GUI_LastPositionCount]=OrderType();
      g_RG_GUI_LastPositionCount++;
   }
}

void RG_GUI_UpdatePositionRowValues(
   int ticket,
   int rowIndex,
   int x,
   int y,
   int width)
{
   if(!OrderSelect(ticket,SELECT_BY_TICKET))
      return;

   if(!RG_GUI_IsManagedOrder())
      return;

   if(RG_GUI_IsPendingType(OrderType()))
      return;

   double profit=OrderProfit()+OrderSwap()+OrderCommission();
   double balance=AccountBalance();
   double pct=(balance>0.0 ? (profit/balance)*100.0 : 0.0);
   string state=(RG_IsRiskFreeDone(ticket) ? "  RF" : "");

   string plText;
   if(g_RG_GUI_PositionPLPercent)
      plText="P/L : "+(pct>=0.0?"+":"")+DoubleToString(pct,2)+"%"+state;
   else
      plText="P/L : "+(profit>=0.0?"+$":"-$")+DoubleToString(MathAbs(profit),2)+state;

   if(ObjectFind(0,RG_GUI_PosLot(ticket))>=0)
      ObjectSetString(0,RG_GUI_PosLot(ticket),OBJPROP_TEXT,"Lot : "+DoubleToString(OrderLots(),2));

   if(ObjectFind(0,RG_GUI_PosPLText(ticket))>=0)
   {
      ObjectSetString(0,RG_GUI_PosPLText(ticket),OBJPROP_TEXT,plText);
      ObjectSetInteger(0,RG_GUI_PosPLText(ticket),OBJPROP_COLOR,(profit>=0.0?RG_GUI_GREEN:RG_GUI_RED));
   }

   if(ObjectFind(0,RG_GUI_PosPLDollar(ticket))>=0)
      ObjectSetInteger(0,RG_GUI_PosPLDollar(ticket),OBJPROP_BGCOLOR,(g_RG_GUI_PositionPLPercent?RG_GUI_HEADER_BG:RG_GUI_BLUE));

   if(ObjectFind(0,RG_GUI_PosPLPercent(ticket))>=0)
      ObjectSetInteger(0,RG_GUI_PosPLPercent(ticket),OBJPROP_BGCOLOR,(g_RG_GUI_PositionPLPercent?RG_GUI_BLUE:RG_GUI_HEADER_BG));

   if(ObjectFind(0,RG_GUI_PosRF(ticket))>=0)
   {
      ObjectSetInteger(0,RG_GUI_PosRF(ticket),OBJPROP_BGCOLOR,RG_GUI_BLUE);
      ObjectSetString(0,RG_GUI_PosRF(ticket),OBJPROP_TEXT,"RF");
   }

   if(ObjectFind(0,RG_GUI_PosTrailing(ticket))>=0)
   {
      bool trailingOn=RG_TrailingIsEnabled(ticket);

      ObjectSetInteger(0,RG_GUI_PosTrailing(ticket),OBJPROP_BGCOLOR,(trailingOn ? RG_GUI_GREEN : RG_GUI_BLUE));
      ObjectSetInteger(0,RG_GUI_PosTrailing(ticket),OBJPROP_COLOR,RG_GUI_TEXT);
      ObjectSetString(0,RG_GUI_PosTrailing(ticket),OBJPROP_TEXT,(trailingOn ? "TR ON" : "TR"));
   }

   RG_GUI_UpdatePosZoneButton(ticket);
}

void RG_GUI_UpdatePositionRows(
   int x,
   int y,
   int width,
   int maxRows)
{
   if(maxRows<1)
      maxRows=1;
   if(maxRows>RG_GUI_VISIBLE_POSITION_ROWS)
      maxRows=RG_GUI_VISIBLE_POSITION_ROWS;

   if(RG_GUI_PositionStructureChanged(maxRows))
   {
      RG_GUI_RebuildPositionRows(x,y,width,maxRows);
      RG_GUI_CachePositionStructure(maxRows);
      ChartRedraw();
      return;
   }

   for(int row=0;row<g_RG_GUI_LastPositionCount && row<maxRows;row++)
   {
      int ticket=g_RG_GUI_LastPositionTickets[row];
      if(ticket>0)
         RG_GUI_UpdatePositionRowValues(
            ticket,row,x,y+(row*RG_GUI_ROW_H),width
         );
   }
}

// Scroll the fixed-height OPEN POSITIONS viewport.
void RG_GUI_ScrollPositions(int direction)
{
   if(!g_RG_GUI_PanelExpanded || !g_RG_GUI_PositionsExpanded)
      return;

   int total=RG_GUI_GetPositionCount();
   int maxScroll=total-RG_GUI_VISIBLE_POSITION_ROWS;
   if(maxScroll<0)
      maxScroll=0;

   if(direction>0)
      g_RG_GUI_PositionScroll++;
   else
   if(direction<0)
      g_RG_GUI_PositionScroll--;

   if(g_RG_GUI_PositionScroll<0)
      g_RG_GUI_PositionScroll=0;
   if(g_RG_GUI_PositionScroll>maxScroll)
      g_RG_GUI_PositionScroll=maxScroll;

   RG_GUI_UpdatePositionSectionLayout();
   ChartRedraw();
}

bool RG_GUI_HandlePositionMouseWheel(int mouseX,int mouseY,int delta)
{
   return(false);
}


void RG_GUI_DeletePositionScrollbar()
{
   if(ObjectFind(0,RG_GUI_POS_SCROLL_TRACK)>=0)
      ObjectDelete(0,RG_GUI_POS_SCROLL_TRACK);
   if(ObjectFind(0,RG_GUI_POS_SCROLL_THUMB)>=0)
      ObjectDelete(0,RG_GUI_POS_SCROLL_THUMB);
}

void RG_GUI_UpdatePositionScrollbar(int x,int y,int height,int count)
{
   if(count<=RG_GUI_VISIBLE_POSITION_ROWS || !g_RG_GUI_PositionsExpanded || height<=0)
   {
      RG_GUI_DeletePositionScrollbar();
      return;
   }

   int sw=RG_GUI_S(RG_GUI_POS_SCROLL_W);
   if(sw<8) sw=8;

   int trackX=x-sw;
   int trackY=y;
   int trackH=height;

   RG_GUI_CreateRect(
      RG_GUI_POS_SCROLL_TRACK,
      trackX,
      trackY,
      sw,
      trackH,
      RG_GUI_HEADER_BG,
      RG_GUI_BORDER,
      RG_GUI_Z_BUTTON+4
   );

   int minThumb=RG_GUI_S(24);
   if(minThumb<18) minThumb=18;

   int thumbH=(trackH*RG_GUI_VISIBLE_POSITION_ROWS)/count;
   if(thumbH<minThumb) thumbH=minThumb;
   if(thumbH>trackH) thumbH=trackH;

   int maxTravel=trackH-thumbH;
   int maxScroll=count-RG_GUI_VISIBLE_POSITION_ROWS;
   if(maxScroll<1) maxScroll=1;

   int thumbY=trackY+(maxTravel*g_RG_GUI_PositionScroll)/maxScroll;

   RG_GUI_CreateRect(
      RG_GUI_POS_SCROLL_THUMB,
      trackX,
      thumbY,
      sw,
      thumbH,
      RG_GUI_BLUE,
      RG_GUI_BLUE,
      RG_GUI_Z_BUTTON+6
   );

   ObjectSetInteger(0,RG_GUI_POS_SCROLL_TRACK,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,RG_GUI_POS_SCROLL_TRACK,OBJPROP_SELECTED,false);
   ObjectSetInteger(0,RG_GUI_POS_SCROLL_TRACK,OBJPROP_HIDDEN,true);

   ObjectSetInteger(0,RG_GUI_POS_SCROLL_THUMB,OBJPROP_SELECTABLE,true);
   ObjectSetInteger(0,RG_GUI_POS_SCROLL_THUMB,OBJPROP_SELECTED,false);
   ObjectSetInteger(0,RG_GUI_POS_SCROLL_THUMB,OBJPROP_HIDDEN,false);
}

bool RG_GUI_HandlePositionScrollbarDrag(string objectName)
{
   if(objectName!=RG_GUI_POS_SCROLL_THUMB)
      return(false);

   if(ObjectFind(0,RG_GUI_POS_SCROLL_THUMB)<0)
      return(false);

   int count=RG_GUI_GetPositionCount();
   if(count<=RG_GUI_VISIBLE_POSITION_ROWS)
      return(false);

   int w=RG_GUI_GetPanelWidth();
   int x=RG_GUI_GetPanelX(w);
   int y=RG_GUI_GetPanelY();
   int rows=count;
   if(rows<1) rows=1;
   if(rows>RG_GUI_VISIBLE_POSITION_ROWS) rows=RG_GUI_VISIBLE_POSITION_ROWS;

   RGGuiLayout L;
   RG_GUI_CalculateLayout(x,y,w,rows,g_RG_GUI_PositionsExpanded,L);

   int sw=RG_GUI_S(RG_GUI_POS_SCROLL_W);
   if(sw<8) sw=8;
   int trackH=L.rowsHeight;
   if(trackH<=0) return(false);

   int thumbH=(trackH*RG_GUI_VISIBLE_POSITION_ROWS)/count;
   int minThumb=RG_GUI_S(24);
   if(minThumb<18) minThumb=18;
   if(thumbH<minThumb) thumbH=minThumb;
   if(thumbH>trackH) thumbH=trackH;

   int maxTravel=trackH-thumbH;
   int maxScroll=count-RG_GUI_VISIBLE_POSITION_ROWS;
   if(maxScroll<1) maxScroll=1;

   int thumbY=(int)ObjectGetInteger(0,RG_GUI_POS_SCROLL_THUMB,OBJPROP_YDISTANCE);
   int minY=L.rowsY;
   int maxY=minY+maxTravel;

   if(thumbY<minY) thumbY=minY;
   if(thumbY>maxY) thumbY=maxY;

   int scroll=0;
   if(maxTravel>0)
      scroll=(int)MathRound((double)(thumbY-minY)*maxScroll/(double)maxTravel);

   if(scroll<0) scroll=0;
   if(scroll>maxScroll) scroll=maxScroll;

   g_RG_GUI_PositionScroll=scroll;
   RG_GUI_UpdatePositionSectionLayout();
   ChartRedraw();
   return(true);
}

bool RG_GUI_HandlePositionScrollbarClick(int mouseY)
{
   if(ObjectFind(0,RG_GUI_POS_SCROLL_TRACK)<0)
      return(false);

   int count=RG_GUI_GetPositionCount();
   if(count<=RG_GUI_VISIBLE_POSITION_ROWS)
      return(false);

   int trackY=(int)ObjectGetInteger(0,RG_GUI_POS_SCROLL_TRACK,OBJPROP_YDISTANCE);
   int trackH=(int)ObjectGetInteger(0,RG_GUI_POS_SCROLL_TRACK,OBJPROP_YSIZE);
   int thumbY=(int)ObjectGetInteger(0,RG_GUI_POS_SCROLL_THUMB,OBJPROP_YDISTANCE);
   int thumbH=(int)ObjectGetInteger(0,RG_GUI_POS_SCROLL_THUMB,OBJPROP_YSIZE);

   if(mouseY>=thumbY && mouseY<thumbY+thumbH)
      return(true);

   int maxScroll=count-RG_GUI_VISIBLE_POSITION_ROWS;
   int page=RG_GUI_VISIBLE_POSITION_ROWS;

   if(mouseY<thumbY)
      g_RG_GUI_PositionScroll-=page;
   else
   if(mouseY>thumbY+thumbH)
      g_RG_GUI_PositionScroll+=page;

   if(g_RG_GUI_PositionScroll<0) g_RG_GUI_PositionScroll=0;
   if(g_RG_GUI_PositionScroll>maxScroll) g_RG_GUI_PositionScroll=maxScroll;

   RG_GUI_UpdatePositionSectionLayout();
   ChartRedraw();
   return(true);
}

//====================================================
// Price / Pip helpers
//====================================================

double RG_GUI_PipSize()
{
   double point=
      MarketInfo(
         Symbol(),
         MODE_POINT
      );

   int digits=
      (int)MarketInfo(
         Symbol(),
         MODE_DIGITS
      );

   if(point<=0)
      return(0);

   if(digits==3 || digits==5)
      return(point*10.0);

   return(point);
}

double RG_GUI_PointsToPips(int points)
{
   double pip=
      RG_GUI_PipSize();

   double point=
      MarketInfo(
         Symbol(),
         MODE_POINT
      );

   if(pip<=0 || point<=0)
      return(0);

   return(
      points*
      point/
      pip
   );
}

double RG_GUI_PipsToPrice(double pips)
{
   double pip=
      RG_GUI_PipSize();

   if(pip<=0)
      return(0);

   return(
      pips*pip
   );
}

//====================================================
// Preview field display
//====================================================

void RG_GUI_SetPreviewPriceFields(int direction)
{
   if(direction!=OP_BUY &&
      direction!=OP_SELL)
   {
      return;
   }

   if(!RG_RuntimePreviewActive() ||
      RG_RuntimePreviewDirection()!=direction)
   {
      RG_GUI_CreateRiskPreview(direction);
   }
   else
   {
      RG_GUI_UpdateRiskInfo();
   }
}

//====================================================
// Parse preview
//====================================================

bool RG_GUI_ParsePreviewFields(
   int direction,
   double &lot,
   double &entry,
   double &sl,
   double &tp)
{
   if(!RG_RuntimePreviewActive())
      return(false);

   if(direction!=OP_BUY &&
      direction!=OP_SELL)
   {
      return(false);
   }

   if(RG_RuntimePreviewDirection()!=direction)
      return(false);

   entry=
      RG_RuntimePreviewEntry();

   sl=
      RG_RuntimePreviewSL();

   tp=
      RG_RuntimePreviewTP();

   lot=
      RG_GUI_CalculateRiskLot(
         direction,
         entry,
         sl
      );

   if(entry<=0 || lot<=0)
      return(false);

   if(RG_RuntimeUseStopLoss())
   {
      if(sl<=0)
         return(false);

      if(direction==OP_BUY &&
         sl>=entry)
      {
         return(false);
      }

      if(direction==OP_SELL &&
         sl<=entry)
      {
         return(false);
      }
   }

   if(RG_RuntimeUseTakeProfit())
   {
      // Multi-TP: levels are optional (the trader may delete them) but every
      // level that exists must be valid and ordered: Entry < TP1 < TP2 < TP3.
      if(!RG_RuntimeTPSetValid(
            direction,
            entry,
            tp,
            RG_RuntimePreviewTPn(2),
            RG_RuntimePreviewTPn(3)))
      {
         return(false);
      }
   }

   if(RG_RuntimeMaxLot()>0 &&
      lot>RG_RuntimeMaxLot())
   {
      lot=RG_RuntimeMaxLot();
   }

   return(true);
}

//====================================================
// Sync runtime preview
//====================================================

bool RG_GUI_SyncPreviewFromFields()
{
   if(!RG_RuntimePreviewActive())
      return(false);

   double lot,entry,sl,tp;

   return(
      RG_GUI_ParsePreviewFields(
         RG_RuntimePreviewDirection(),
         lot,
         entry,
         sl,
         tp
      )
   );
}

//====================================================
// Toggle PRICE / PIPS mode
//====================================================

void RG_GUI_ToggleProtectionMode()
{
   bool usePips=
      !RG_RuntimePreviewUsePips();

   RG_RuntimeSetPreviewUsePips(
      usePips
   );

   RG_GUI_UpdateRiskInfo();
   ChartRedraw();
}

//====================================================
// Calculate Risk Lot
//====================================================

// Risk limit check result of the last RG_GUI_CalculateRiskLot() call:
// true = even the broker minimum lot risks MORE than the allowed risk, so the
// position is NOT ALLOWED (the volume is never rounded UP to the minimum lot).
bool   g_RG_MinLotNotAllowed=false;
double g_RG_MinLotRisk=0.0;     // money risked by the minimum lot at this stop
double g_RG_MinLotAllowed=0.0;  // money risk allowed by the selected risk mode
double g_RG_MinLotValue=0.0;    // the broker minimum lot

string RG_GUI_NotAllowedReason()
{
   if(!g_RG_MinLotNotAllowed)
      return("");

   return("min lot "+DoubleToString(g_RG_MinLotValue,2)+" risks $"+
          DoubleToString(g_RG_MinLotRisk,2)+" > allowed $"+
          DoubleToString(g_RG_MinLotAllowed,2));
}

double RG_GUI_CalculateRiskLot(
   int direction,
   double entry,
   double sl)
{
   g_RG_MinLotNotAllowed=false;

   if(direction!=OP_BUY &&
      direction!=OP_SELL)
   {
      return(0);
   }

   if(entry<=0 ||
      sl<=0)
   {
      return(0);
   }

   double stopDistance=
      MathAbs(entry-sl);

   if(stopDistance<=0)
      return(0);

   ENUM_RG_RISK_MODE mode=
      RG_RuntimeRiskMode();

   //================================================
   // FIXED LOT
   //================================================

   if(mode==RG_RISK_LOT)
   {
      double fixedLot=
         RG_RuntimeFixedLot();

      if(fixedLot<=0)
      {
         fixedLot=
            RG_RuntimeRiskValue();
      }

      if(fixedLot<=0)
      {
         fixedLot=
            MarketInfo(
               Symbol(),
               MODE_MINLOT
            );
      }

      double lotStep=
         MarketInfo(
            Symbol(),
            MODE_LOTSTEP
         );

      if(lotStep<=0)
         lotStep=0.01;

      fixedLot=
         MathFloor(
            fixedLot/
            lotStep
         )*
         lotStep;

      return(
         NormalizeDouble(
            fixedLot,
            2
         )
      );
   }

   //================================================
   // Allowed money risk
   //================================================

   double riskValue=
      RG_RuntimeRiskValue();

   if(riskValue<=0)
      return(0);

   double riskMoney=0.0;

   if(mode==RG_RISK_PERCENT)
   {
      riskMoney=
         AccountBalance()*
         riskValue/
         100.0;
   }
   else
   if(mode==RG_RISK_DOLLAR)
   {
      riskMoney=
         riskValue;
   }

   //================================================
   // PYRAMID position sizing (% risk mode only)
   //================================================

   g_RG_PyrNotAllowed=false;
   g_RG_PyrAdd=0.0;

   double pyrBaseRisk=riskMoney;

   if(mode==RG_RISK_PERCENT &&
      RG_PyramidEnabled())
   {
      int pyrUsed=0;

      g_RG_PyrNet=
         RG_PyramidNetResult(
            RG_PyramidTradesValue(),
            pyrUsed
         );

      g_RG_PyrUsed=pyrUsed;

      g_RG_PyrAdd=
         g_RG_PyrNet*
         RG_PyramidPercentValue()/
         100.0;

      riskMoney+=g_RG_PyrAdd;
   }

   if(riskMoney<=0)
   {
      // Losing streak removed the whole risk budget.
      if(g_RG_PyrAdd<0.0)
         g_RG_PyrNotAllowed=true;

      return(0);
   }

   //================================================
   // Broker economics
   //================================================

   double tickSize=
      MarketInfo(
         Symbol(),
         MODE_TICKSIZE
      );

   double tickValue=
      MarketInfo(
         Symbol(),
         MODE_TICKVALUE
      );

   if(tickSize<=0 ||
      tickValue<=0)
   {
      return(0);
   }

   double lossPerLot=
      (stopDistance/tickSize)*
      tickValue;

   if(lossPerLot<=0)
      return(0);

   double lot=
      riskMoney/
      lossPerLot;

   //================================================
   // Broker limits
   //================================================

   double minLot=
      MarketInfo(
         Symbol(),
         MODE_MINLOT
      );

   double brokerMaxLot=
      MarketInfo(
         Symbol(),
         MODE_MAXLOT
      );

   double lotStep=
      MarketInfo(
         Symbol(),
         MODE_LOTSTEP
      );

   if(minLot<=0)
      minLot=0.01;

   if(brokerMaxLot<=0)
      brokerMaxLot=100.0;

   if(lotStep<=0)
      lotStep=0.01;

   // Volume without the pyramid (shown in the ALLOWED LOT card).
   g_RG_PyrBaseLot=
      NormalizeDouble(
         MathMax(
            minLot,
            MathFloor(
               pyrBaseRisk/
               lossPerLot/
               lotStep+
               0.0000001
            )*lotStep
         ),
         2
      );

   if(RG_RuntimeMaxLot()>0 &&
      brokerMaxLot>RG_RuntimeMaxLot())
   {
      brokerMaxLot=RG_RuntimeMaxLot();
   }

   if(lot>brokerMaxLot)
      lot=brokerMaxLot;

   // Round DOWN to the lot step (the tiny epsilon only absorbs floating point
   // noise when the risk fits the step exactly). Never round up: the risk of
   // the position must not exceed the allowed risk.
   lot=
      MathFloor(
         lot/lotStep+
         0.0000001
      )*
      lotStep;

   if(lot<minLot)
   {
      // A pyramid that lowered the volume below the broker minimum.
      if(g_RG_PyrAdd<0.0)
      {
         g_RG_PyrNotAllowed=true;
         return(0);
      }

      // Percent / dollar risk: the broker minimum lot already risks more than
      // the allowed risk -> NOT ALLOWED (the old code opened the minimum lot).
      g_RG_MinLotNotAllowed=true;
      g_RG_MinLotValue=minLot;
      g_RG_MinLotRisk=minLot*lossPerLot;
      g_RG_MinLotAllowed=riskMoney;
      return(0);
   }

   if(lot>brokerMaxLot)
      lot=brokerMaxLot;

   return(
      NormalizeDouble(
         lot,
         2
      )
   );
}

//====================================================
// Dollar Risk / Reward
//====================================================

double RG_GUI_DollarPerPoint(double lot)
{
   double point=
      MarketInfo(
         Symbol(),
         MODE_POINT
      );

   double tickSize=
      MarketInfo(
         Symbol(),
         MODE_TICKSIZE
      );

   double tickValue=
      MarketInfo(
         Symbol(),
         MODE_TICKVALUE
      );

   if(point<=0 ||
      tickSize<=0 ||
      tickValue<=0 ||
      lot<=0)
   {
      return(0);
   }

   return(
      lot*
      tickValue*
      (point/tickSize)
   );
}

//====================================================
// ALLOWED LOT
//====================================================

void RG_GUI_UpdateRiskInfo()
{
   if(ObjectFind(
      0,
      RG_GUI_RISK_INFO)<0)
   {
      return;
   }

   string text=
      "ALLOWED LOT : --";

   if(RG_RuntimePreviewActive())
   {
      double lot=
         RG_GUI_CalculateRiskLot(
            RG_RuntimePreviewDirection(),
            RG_RuntimePreviewEntry(),
            RG_RuntimePreviewSL()
         );

      if(lot>0)
      {
         text=
            "ALLOWED LOT : "+
            DoubleToString(
               lot,
               2
            );

         // Pyramid sizing: show the volume it started from.
         if(RG_RuntimeRiskMode()==RG_RISK_PERCENT &&
            RG_PyramidEnabled() &&
            g_RG_PyrBaseLot>0.0 &&
            MathAbs(lot-g_RG_PyrBaseLot)>0.0000001)
         {
            text+=" (base "+DoubleToString(g_RG_PyrBaseLot,2)+")";

         // The card is narrow: a long text uses a smaller font.
         ObjectSetInteger(0,RG_GUI_RISK_INFO,OBJPROP_FONTSIZE,(StringLen(text)>40 ? RG_GUI_FS(9) : RG_GUI_TEXT_SIZE));
         }

         // Initial R:R is always based on Stop Loss and TP1.
         if(RG_RuntimeUseTakeProfit())
         {
            double rrInfo=
               RG_MTP_RiskReward(
                  RG_RuntimePreviewEntry(),
                  RG_RuntimePreviewSL(),
                  RG_RuntimePreviewTP()
               );

            if(rrInfo>0.0)
               text+=" | R:R 1:"+DoubleToString(rrInfo,2);
         }
      }
   }

   color infoColor=RG_GUI_YELLOW;

   if(RG_RuntimePreviewActive() &&
      g_RG_PyrNotAllowed)
   {
      text="NOT ALLOWED - pyramid: last "+IntegerToString(g_RG_PyrUsed)+" trades "+
           (g_RG_PyrNet>=0.0 ? "+$" : "-$")+DoubleToString(MathAbs(g_RG_PyrNet),2);
      infoColor=clrTomato;
   }
   else if(RG_RuntimePreviewActive() &&
           g_RG_MinLotNotAllowed)
   {
      text="NOT ALLOWED - "+RG_GUI_NotAllowedReason();
      infoColor=clrTomato;
      ObjectSetInteger(0,RG_GUI_RISK_INFO,OBJPROP_FONTSIZE,RG_GUI_FS(8));
   }

   RG_GUI_SetText(
      RG_GUI_RISK_INFO,
      text,
      infoColor
   );

   int panelW=
      RG_GUI_GetPanelWidth();

   int panelX=
      RG_GUI_GetPanelX(panelW);

   ObjectSetInteger(
      0,
      RG_GUI_RISK_INFO,
      OBJPROP_XDISTANCE,
      panelX+
      (panelW/2)
   );

   ObjectSetInteger(
      0,
      RG_GUI_RISK_INFO,
      OBJPROP_YDISTANCE,
      RG_GUI_GetPanelY()+
      RG_GUI_HEADER_H+
      RG_GUI_TAB_H+
      8+
      RG_GUI_RISK_H+
      RG_GUI_S(8)+
      RG_GUI_S(14)
   );

   ObjectSetInteger(
      0,
      RG_GUI_RISK_INFO,
      OBJPROP_ANCHOR,
      ANCHOR_CENTER
   );
}

//====================================================
// SET validation / apply
//====================================================

bool RG_GUI_ApplySettings()
{
   if(!RG_RuntimePreviewActive())
      return(false);

   int direction=
      RG_RuntimePreviewDirection();

   double entry=
      RG_RuntimePreviewEntry();

   double sl=
      RG_RuntimePreviewSL();

   double tp=
      RG_RuntimePreviewTP();

   if(direction!=OP_BUY &&
      direction!=OP_SELL)
   {
      return(false);
   }

   if(entry<=0)
      return(false);

   if(RG_RuntimeUseStopLoss())
   {
      if(sl<=0)
         return(false);

      if(direction==OP_BUY &&
         sl>=entry)
      {
         return(false);
      }

      if(direction==OP_SELL &&
         sl<=entry)
      {
         return(false);
      }
   }

   if(RG_RuntimeUseTakeProfit())
   {
      // Multi-TP: levels are optional (the trader may delete them) but every
      // level that exists must be valid and ordered: Entry < TP1 < TP2 < TP3.
      if(!RG_RuntimeTPSetValid(
            direction,
            entry,
            tp,
            RG_RuntimePreviewTPn(2),
            RG_RuntimePreviewTPn(3)))
      {
         return(false);
      }
   }

   double lot=
      RG_GUI_CalculateRiskLot(
         direction,
         entry,
         sl
      );

   if(lot<=0)
      return(false);

   if(RG_RuntimeMaxLot()>0 &&
      lot>RG_RuntimeMaxLot())
   {
      lot=RG_RuntimeMaxLot();
   }

   return(
      RG_RuntimeApplyPreview(
         lot,
         entry,
         sl,
         tp
      )
   );
}

//====================================================
// Risk controls
//====================================================

void RG_GUI_UpdateRiskControls()
{
   if(ObjectFind(
      0,
      RG_GUI_RISK_VALUE)<0)
   {
      return;
   }

   ENUM_RG_RISK_MODE mode=
      RG_RuntimeRiskMode();

   double value=
      RG_RuntimeRiskValue();

   int digits=2;

   if(mode==RG_RISK_PERCENT)
      digits=1;

   if(mode==RG_RISK_DOLLAR)
      digits=2;

   if(mode==RG_RISK_LOT)
      digits=2;

   // While the trader is typing (blue border) the box is left alone.
   if((color)ObjectGetInteger(0,RG_GUI_RISK_VALUE,OBJPROP_BORDER_COLOR)!=clrDodgerBlue)
      RG_GUI_SetText(
         RG_GUI_RISK_VALUE,
         DoubleToString(
            value,
            digits
         ),
         RG_GUI_TEXT
      );

   if(ObjectFind(
      0,
      RG_GUI_RISK_PERCENT)>=0)
   {
      ObjectSetInteger(
         0,
         RG_GUI_RISK_PERCENT,
         OBJPROP_BGCOLOR,
         mode==RG_RISK_PERCENT ?
         RG_GUI_BLUE :
         RG_GUI_HEADER_BG
      );
   }

   if(ObjectFind(
      0,
      RG_GUI_RISK_DOLLAR)>=0)
   {
      ObjectSetInteger(
         0,
         RG_GUI_RISK_DOLLAR,
         OBJPROP_BGCOLOR,
         mode==RG_RISK_DOLLAR ?
         RG_GUI_BLUE :
         RG_GUI_HEADER_BG
      );
   }

   if(ObjectFind(
      0,
      RG_GUI_RISK_LOT)>=0)
   {
      ObjectSetInteger(
         0,
         RG_GUI_RISK_LOT,
         OBJPROP_BGCOLOR,
         mode==RG_RISK_LOT ?
         RG_GUI_BLUE :
         RG_GUI_HEADER_BG
      );
   }
}

//====================================================
// Adjust Risk
//====================================================

void RG_GUI_AdjustRisk(int direction)
{
   ENUM_RG_RISK_MODE mode=
      RG_RuntimeRiskMode();

   if(mode==RG_RISK_LOT)
   {
      RG_GUI_UpdateRiskControls();
      return;
   }

   double value=
      RG_RuntimeRiskValue();

   double step=0.5;
   double minimum=0.5;

   if(mode==RG_RISK_DOLLAR)
   {
      step=5.0;
      minimum=5.0;
   }

   value+=
      direction*
      step;

   if(value<minimum)
      value=minimum;

   int digits=
      (
         mode==RG_RISK_PERCENT ?
         1 :
         2
      );

   value=
      NormalizeDouble(
         value,
         digits
      );

   if(mode==RG_RISK_PERCENT)
   {
      if(value>100.0)
         value=100.0;
   }

   RG_RuntimeSetRiskValue(
      value
   );

   RG_GUI_UpdateRiskControls();
}

//====================================================
// Set Risk Mode
//====================================================

void RG_GUI_SetRiskMode(
   ENUM_RG_RISK_MODE mode)
{
   RG_RuntimeSetRiskMode(mode);

   // Each risk mode has its own independent value.
   // Switching mode must restore that mode's last/default value.
   double value=
      RG_RuntimeRiskValue();

   if(mode==RG_RISK_PERCENT)
   {
      if(value<=0.0 || value>100.0)
         value=1.0;
   }
   else
   if(mode==RG_RISK_DOLLAR)
   {
      if(value<=0.0)
         value=5.0;
   }
   else
   {
      value=RG_RuntimeFixedLot();

      if(value<=0.0)
      {
         value=MarketInfo(Symbol(),MODE_MINLOT);
         if(value<=0.0)
            value=0.01;
      }
   }

   RG_RuntimeSetRiskValue(value);
   RG_GUI_UpdateRiskControls();
}

//====================================================
// Create initial Preview
//====================================================

bool RG_GUI_CreateRiskPreview(int direction)
{
   if(direction!=OP_BUY &&
      direction!=OP_SELL)
   {
      return(false);
   }

   RefreshRates();

   double entry=
      (
         direction==OP_BUY ?
         Ask :
         Bid
      );

   if(entry<=0)
      return(false);

   double atr=
      iATR(
         Symbol(),
         Period(),
         RG_RuntimeATRPeriod(),
         0
      );

   if(atr<=0)
      return(false);

   double distance=
      atr*
      RG_RuntimeATRMultiplier();

   if(distance<=0)
      return(false);

   int digits=
      (int)MarketInfo(
         Symbol(),
         MODE_DIGITS
      );

   entry=
      NormalizeDouble(
         entry,
         digits
      );

   double sl=
      (
         direction==OP_BUY ?
         entry-distance :
         entry+distance
      );

   double tp=
      (
         direction==OP_BUY ?
         entry+
         distance*
         RG_RuntimeInitialRR() :
         entry-
         distance*
         RG_RuntimeInitialRR()
      );

   sl=
      NormalizeDouble(
         sl,
         digits
      );

   tp=
      NormalizeDouble(
         tp,
         digits
      );

   RG_RuntimeSetPreviewDirection(
      direction
   );

   RG_RuntimeSetPreviewUsePips(
      false
   );

   RG_RuntimeSetPreviewPrices(
      entry,
      sl,
      tp
   );

   // Multi-TP defaults. TP1 above is InitialRR * R; TP2 / TP3 extend it by
   // TP2_ExtraR / TP3_ExtraR so TP1 < TP2 < TP3 holds by construction.
   RG_RuntimeLoadTPDefaults();
   RG_RuntimeSetPreviewTPn(2,0.0);
   RG_RuntimeSetPreviewTPn(3,0.0);

   if(RG_RuntimeUseTakeProfit())
   {
      double rUnit=distance;
      double dirSign=(direction==OP_BUY ? 1.0 : -1.0);
      double tp2=0.0;
      double tp3=0.0;

      if(TP2_ExtraR>0.0)
      {
         tp2=NormalizeDouble(tp+dirSign*rUnit*TP2_ExtraR,digits);
         RG_RuntimeSetPreviewTPn(2,tp2);

         if(TP3_ExtraR>0.0)
         {
            tp3=NormalizeDouble(tp2+dirSign*rUnit*TP3_ExtraR,digits);
            RG_RuntimeSetPreviewTPn(3,tp3);
         }
      }
   }

   // Split settings: number of TP orders and their volume shares
   RG_SplitApplyToPreviewEx(direction);

   double lot=
      RG_GUI_CalculateRiskLot(
         direction,
         entry,
         sl
      );

   if(lot<=0)
      return(false);

   if(RG_RuntimeMaxLot()>0 &&
      lot>RG_RuntimeMaxLot())
   {
      lot=RG_RuntimeMaxLot();
   }

   // Calculated Allowed Lot is display/trade-preview data only.
   // Configured Fixed Lot is never overwritten.

   RG_GUI_UpdateRiskInfo();

   return(true);
}

//====================================================
// Position section
//====================================================

int RG_GUI_GetPositionCount()
{
   int count=0;

   for(int i=OrdersTotal()-1;i>=0;i--)
   {
      if(!OrderSelect(
         i,
         SELECT_BY_POS,
         MODE_TRADES))
      {
         continue;
      }

      if(!RG_GUI_IsManagedOrder())
         continue;

      count++;
   }

   return(count);
}

void RG_GUI_SetPanelHeight(int height)
{
   if(ObjectFind(
      0,
      RG_GUI_PANEL)>=0)
   {
      ObjectSetInteger(
         0,
         RG_GUI_PANEL,
         OBJPROP_YSIZE,
         height
      );
   }
}

void RG_GUI_UpdatePositionSectionLayout()
{
   if(!g_RG_GUI_PanelExpanded)
      return;

   // Trade layout must not resize or rewrite the panel while the Tools tab
   // is active. Tools owns the complete content area in that state.
   if(g_RG_GUI_ToolsOpen)
      return;

   int w=
      RG_GUI_GetPanelWidth();

   int x=
      RG_GUI_GetPanelX(w);

   int y=RG_GUI_GetPanelY();

   if(y<5)
      y=5;

   // Layout is based on ACTUAL open managed positions.
   // RG_RuntimeMaxOpenPositions() is a trading limit, not a UI row reservation.
   int count=
      RG_GUI_GetPositionCount();

   int rows=count;
   if(rows<1) rows=1;
   if(rows>RG_GUI_VISIBLE_POSITION_ROWS) rows=RG_GUI_VISIBLE_POSITION_ROWS;

   RGGuiLayout L;

   RG_GUI_CalculateLayout(
      x,
      y,
      w,
      rows,
      g_RG_GUI_PositionsExpanded,
      L
   );

   RG_GUI_SetPanelHeight(
      L.panelH
   );

   if(ObjectFind(
      0,
      RG_GUI_MARKET_BG)>=0)
   {
      ObjectSetInteger(
         0,
         RG_GUI_MARKET_BG,
         OBJPROP_YDISTANCE,
         L.marketY
      );

      ObjectSetInteger(
         0,
         RG_GUI_MARKET_BG,
         OBJPROP_XDISTANCE,
         x+RG_GUI_PAD
      );

      ObjectSetInteger(
         0,
         RG_GUI_MARKET_BG,
         OBJPROP_XSIZE,
         w-(2*RG_GUI_PAD)
      );

      ObjectSetInteger(
         0,
         RG_GUI_MARKET_BG,
         OBJPROP_YSIZE,
         RG_GUI_MARKET_H
      );
   }

   if(ObjectFind(
      0,
      RG_GUI_SYMBOL)>=0)
   {
      ObjectSetInteger(
         0,
         RG_GUI_SYMBOL,
         OBJPROP_YDISTANCE,
         L.marketY+RG_GUI_S(8)
      );

      ObjectSetInteger(
         0,
         RG_GUI_SYMBOL,
         OBJPROP_XDISTANCE,
         x+RG_GUI_PAD+RG_GUI_S(14)
      );
   }

   if(ObjectFind(
      0,
      RG_GUI_SPREAD)>=0)
   {
      ObjectSetInteger(
         0,
         RG_GUI_SPREAD,
         OBJPROP_YDISTANCE,
         L.marketY+RG_GUI_S(8)
      );

      ObjectSetInteger(
         0,
         RG_GUI_SPREAD,
         OBJPROP_XDISTANCE,
         x+RG_GUI_PAD+((w-(2*RG_GUI_PAD))/2)
      );
   }

   if(ObjectFind(
      0,
      RG_GUI_PROFIT)>=0)
   {
      ObjectSetInteger(
         0,
         RG_GUI_PROFIT,
         OBJPROP_YDISTANCE,
         L.marketY+RG_GUI_S(78)
      );

      ObjectSetInteger(
         0,
         RG_GUI_PROFIT,
         OBJPROP_XDISTANCE,
         x+RG_GUI_PAD+RG_GUI_S(14)
      );
   }

   if(ObjectFind(
      0,
      RG_GUI_MARKET_MAXLOT)>=0)
   {
      ObjectSetInteger(
         0,
         RG_GUI_MARKET_MAXLOT,
         OBJPROP_YDISTANCE,
         L.marketY+RG_GUI_S(43)
      );

      ObjectSetInteger(
         0,
         RG_GUI_MARKET_MAXLOT,
         OBJPROP_XDISTANCE,
         x+RG_GUI_PAD+((w-(2*RG_GUI_PAD))/2)
      );
   }

   if(ObjectFind(
      0,
      RG_GUI_MARKET_ACTIVE)>=0)
   {
      ObjectSetInteger(
         0,
         RG_GUI_MARKET_ACTIVE,
         OBJPROP_YDISTANCE,
         L.marketY+RG_GUI_S(43)
      );

      ObjectSetInteger(
         0,
         RG_GUI_MARKET_ACTIVE,
         OBJPROP_XDISTANCE,
         x+RG_GUI_PAD+RG_GUI_S(14)
      );
   }

   if(ObjectFind(
      0,
      RG_GUI_MARKET_SERVER)>=0)
   {
      ObjectSetInteger(
         0,
         RG_GUI_MARKET_SERVER,
         OBJPROP_YDISTANCE,
         L.marketY+RG_GUI_S(78)
      );

      ObjectSetInteger(
         0,
         RG_GUI_MARKET_SERVER,
         OBJPROP_XDISTANCE,
         x+RG_GUI_PAD+((w-(2*RG_GUI_PAD))/2)
      );
   }

   if(ObjectFind(
      0,
      RG_GUI_FOOTER)>=0)
   {
      ObjectSetInteger(
         0,
         RG_GUI_FOOTER,
         OBJPROP_YDISTANCE,
         L.footerY
      );
   }

   if(ObjectFind(0,RG_GUI_FOOTER_TEXT)>=0)
      ObjectSetInteger(0,RG_GUI_FOOTER_TEXT,OBJPROP_XDISTANCE,x+(w/2));

   if(ObjectFind(0,RG_GUI_BALANCE_TEXT)>=0)
   {
      ObjectSetInteger(0,RG_GUI_BALANCE_TEXT,OBJPROP_XDISTANCE,x+(w/4));
      ObjectSetInteger(0,RG_GUI_BALANCE_TEXT,OBJPROP_YDISTANCE,L.footerY+RG_GUI_S(27));
      ObjectSetInteger(0,RG_GUI_BALANCE_TEXT,OBJPROP_ANCHOR,ANCHOR_CENTER);
   }

   if(ObjectFind(0,RG_GUI_PL_TEXT)>=0)
   {
      ObjectSetInteger(0,RG_GUI_PL_TEXT,OBJPROP_XDISTANCE,x+((w*3)/4));
      ObjectSetInteger(0,RG_GUI_PL_TEXT,OBJPROP_YDISTANCE,L.footerY+RG_GUI_S(27));
      ObjectSetInteger(0,RG_GUI_PL_TEXT,OBJPROP_ANCHOR,ANCHOR_CENTER);
   }

   if(ObjectFind(
      0,
      RG_GUI_SECTION_TOGGLE)>=0)
   {
      string caption=
         RG_GUI_PositionCaptionCounts(count)+
         "  "+
         (
            g_RG_GUI_PositionsExpanded ?
            "[ - ]" :
            "[ + ]"
         );

      ObjectSetString(
         0,
         RG_GUI_SECTION_TOGGLE,
         OBJPROP_TEXT,
         caption
      );

      ObjectSetInteger(
         0,
         RG_GUI_SECTION_TOGGLE,
         OBJPROP_XDISTANCE,
         x+RG_GUI_PAD
      );

      ObjectSetInteger(
         0,
         RG_GUI_SECTION_TOGGLE,
         OBJPROP_YDISTANCE,
         L.positionY
      );

      ObjectSetInteger(0,RG_GUI_SECTION_TOGGLE,OBJPROP_XSIZE,w-(2*RG_GUI_PAD)-RG_GUI_LVZ_W-RG_GUI_S(4));

      if(ObjectFind(0,RG_GUI_LVZ_BTN)>=0)
      {
         ObjectSetInteger(0,RG_GUI_LVZ_BTN,OBJPROP_XDISTANCE,x+w-RG_GUI_PAD-RG_GUI_LVZ_W);
         ObjectSetInteger(0,RG_GUI_LVZ_BTN,OBJPROP_YDISTANCE,L.positionY);
         ObjectSetInteger(0,RG_GUI_LVZ_BTN,OBJPROP_XSIZE,RG_GUI_LVZ_W);
         ObjectSetInteger(0,RG_GUI_LVZ_BTN,OBJPROP_YSIZE,RG_GUI_SECTION_H);
         RG_GUI_UpdateLiveZonesButton();
      }

      ObjectSetInteger(
         0,
         RG_GUI_SECTION_TOGGLE,
         OBJPROP_YSIZE,
         RG_GUI_SECTION_H
      );
   }

   if(g_RG_GUI_PositionsExpanded)
   {
      int rowWidth=w-(2*RG_GUI_PAD);
      if(count>RG_GUI_VISIBLE_POSITION_ROWS)
      {
         int sbw=RG_GUI_S(RG_GUI_POS_SCROLL_W);
         if(sbw<8) sbw=8;
         rowWidth-=sbw+RG_GUI_S(4);
      }
      if(rowWidth<100) rowWidth=100;

      RG_GUI_UpdatePositionRows(
         x+RG_GUI_PAD,
         L.rowsY,
         rowWidth,
         rows
      );

      RG_GUI_UpdatePositionScrollbar(
         x+RG_GUI_PAD+(w-(2*RG_GUI_PAD)),
         L.rowsY,
         L.rowsHeight,
         count
      );
   }
   else if(g_RG_GUI_LastPositionCount!=-1)
   {
      RG_GUI_DeletePositionObjects();
      RG_GUI_DeletePositionScrollbar();
      g_RG_GUI_LastPositionCount=0;
   }
}

void RG_GUI_TogglePositionPL()
{
   if(g_RG_GUI_PositionPLClickMode==1)
   {
      g_RG_GUI_PositionPLPercent=false;
   }
   else
   if(g_RG_GUI_PositionPLClickMode==2)
   {
      g_RG_GUI_PositionPLPercent=true;
   }
   else
   {
      g_RG_GUI_PositionPLPercent=
         !g_RG_GUI_PositionPLPercent;
   }

   g_RG_GUI_PositionPLClickMode=0;

   RG_GUI_UpdatePositionSectionLayout();
   RG_UpdateFooter();
}

void RG_GUI_ToggleAutoRiskFree()
{
   RG_SetAutoRiskFreeEnabled(!RG_AutoRiskFreeEnabled());

   if(ObjectFind(0,RG_GUI_AUTO_RF)>=0)
   {
      bool autoRF=RG_AutoRiskFreeEnabled();

      ObjectSetInteger(
         0,
         RG_GUI_AUTO_RF,
         OBJPROP_BGCOLOR,
         (autoRF ? RG_GUI_GREEN : RG_GUI_HEADER_BG)
      );

      ObjectSetInteger(
         0,
         RG_GUI_AUTO_RF,
         OBJPROP_COLOR,
         (autoRF ? RG_GUI_TEXT : RG_GUI_TEXT)
      );

      ObjectSetString(
         0,
         RG_GUI_AUTO_RF,
         OBJPROP_TEXT,
         (autoRF ? "AUTO RF: ON" : "AUTO RF: OFF")
      );
   }
}

void RG_GUI_TogglePanel()
{
   g_RG_GUI_PanelExpanded=
      !g_RG_GUI_PanelExpanded;

   RG_CreatePanel();
}

void RG_GUI_TogglePositions()
{
   g_RG_GUI_PositionsExpanded=
      !g_RG_GUI_PositionsExpanded;

   if(!g_RG_GUI_PositionsExpanded)
      g_RG_GUI_PositionScroll=0;

   RG_GUI_UpdatePositionSectionLayout();
   RG_UpdateFooter();
}

//====================================================
// TOOLS / MARKET SESSIONS
//====================================================

void RG_GUI_CreateToolsSessionsPanel(int x,int y,int w)
{
   int cx=x+RG_GUI_S(10);
   int cw=w-RG_GUI_S(20);
   int headerH=RG_GUI_S(32);

   string header=RG_GUI_SessionControlName("SECTION");
   RG_GUI_CreateButton(
      header,
      g_RG_GUI_SessionsOpen ? "MARKET SESSIONS   [ - ]" : "MARKET SESSIONS   [ + ]",
      x+RG_GUI_S(8),y,
      w-RG_GUI_S(16),headerH,
      RG_GUI_HEADER_BG,RG_GUI_TEXT,RG_GUI_Z_BUTTON+820
   );
   ObjectSetInteger(0,header,OBJPROP_FONTSIZE,RG_GUI_FS(9));

   if(!g_RG_GUI_SessionsOpen)
      return;

   int yy=y+RG_GUI_S(38);
   int gap=RG_GUI_S(6);
   int colGap=RG_GUI_S(8);
   int colW=(cw-colGap)/2;
   int rowH=RG_GUI_S(28);

   // Six separate controls: master, current, past, future ON/OFF,
   // future-session count, and labels. Keep the two-column Tools layout.
   string names[6]={"Sessions","Current","Past Sessions","Next Sessions","Next Count","Labels"};
   string keys[6]={"ON_VALUE","CURRENT_VALUE","PAST_VALUE","FUTURE_ON_VALUE","FUTURE_VALUE","LABELS_VALUE"};
   string vals[6];
   vals[0]=g_RG_GUI_SessionsEnabled ? "ON" : "OFF";
   vals[1]=g_RG_GUI_SessionsCurrent ? "ON" : "OFF";
   vals[2]=g_RG_GUI_SessionsPast ? "ON" : "OFF";
   vals[3]=g_RG_GUI_SessionsFutureEnabled ? "ON" : "OFF";
   vals[4]=IntegerToString(g_RG_GUI_SessionsFuture);
   vals[5]=g_RG_GUI_SessionsLabels ? "ON" : "OFF";

   for(int i=0;i<6;i++)
   {
      int col=i%2;
      int row=i/2;
      int cx2=cx+col*(colW+colGap);
      int ry=yy+row*(rowH+gap);

      RG_GUI_CreateText(
         RG_GUI_SessionControlName(keys[i])+"_LABEL",
         names[i],
         cx2,ry+RG_GUI_S(8),
         RG_GUI_MUTED,RG_GUI_FS(8),RG_GUI_Z_TEXT
      );

      bool active=(i==0 && g_RG_GUI_SessionsEnabled) ||
                  (i==1 && g_RG_GUI_SessionsCurrent) ||
                  (i==2 && g_RG_GUI_SessionsPast) ||
                  (i==3 && g_RG_GUI_SessionsFutureEnabled) ||
                  (i==5 && g_RG_GUI_SessionsLabels);
      color bg=active ? RG_GUI_GREEN : RG_GUI_HEADER_BG;
      color fg=active ? RG_GUI_TEXT : RG_GUI_TEXT;
      RG_GUI_CreateButton(
         RG_GUI_SessionControlName(keys[i]),vals[i],
         cx2+colW-RG_GUI_S(60),ry,
         RG_GUI_S(60),rowH,
         bg,fg,RG_GUI_Z_BUTTON+830
      );
      ObjectSetInteger(0,RG_GUI_SessionControlName(keys[i]),OBJPROP_FONTSIZE,RG_GUI_FS(8));
   }

   RG_GUI_CreateText(
      RG_GUI_SessionControlName("INFO"),
      "Sydney | Tokyo | London | New York  |  Broker Server Time",
      cx,yy+2*(rowH+gap)+rowH+RG_GUI_S(4),
      RG_GUI_MUTED,RG_GUI_FS(6),RG_GUI_Z_TEXT
   );
}

void RG_GUI_ToggleSessionsSection()
{
   g_RG_GUI_SessionsOpen=!g_RG_GUI_SessionsOpen;
   RG_GUI_SaveToolsPreferences();
   RG_CreatePanel();
}

void RG_GUI_ToggleSessionsEnabled()
{
   g_RG_GUI_SessionsEnabled=!g_RG_GUI_SessionsEnabled;
   RG_GUI_SaveToolsPreferences();
   if(!g_RG_GUI_SessionsEnabled)
      RG_GUI_DeleteSessionObjects();
   else
      RG_GUI_DrawMarketSessions();
   RG_GUI_UpdateToolsPanel();
   ChartRedraw();
}

void RG_GUI_ToggleSessionsCurrent()
{
   g_RG_GUI_SessionsCurrent=!g_RG_GUI_SessionsCurrent;
   RG_GUI_SaveToolsPreferences();
   RG_GUI_DrawMarketSessions();
   RG_GUI_UpdateToolsPanel();
   ChartRedraw();
}

void RG_GUI_ToggleSessionsPast()
{
   g_RG_GUI_SessionsPast=!g_RG_GUI_SessionsPast;
   RG_GUI_SaveToolsPreferences();
   RG_GUI_DrawMarketSessions();
   RG_GUI_UpdateToolsPanel();
   ChartRedraw();
}

void RG_GUI_ToggleSessionsFutureEnabled()
{
   g_RG_GUI_SessionsFutureEnabled=!g_RG_GUI_SessionsFutureEnabled;
   RG_GUI_SaveToolsPreferences();
   RG_GUI_DrawMarketSessions();
   RG_GUI_UpdateToolsPanel();
   ChartRedraw();
}

void RG_GUI_CycleSessionsFuture()
{
   g_RG_GUI_SessionsFuture++;
   if(g_RG_GUI_SessionsFuture>5)
      g_RG_GUI_SessionsFuture=0;
   RG_GUI_SaveToolsPreferences();
   RG_GUI_DrawMarketSessions();
   RG_GUI_UpdateToolsPanel();
   ChartRedraw();
}

void RG_GUI_ToggleSessionsLabels()
{
   g_RG_GUI_SessionsLabels=!g_RG_GUI_SessionsLabels;
   RG_GUI_SaveToolsPreferences();
   RG_GUI_DrawMarketSessions();
   RG_GUI_UpdateToolsPanel();
   ChartRedraw();
}


//====================================================
// TOOLS / SPECIAL TIMES
//====================================================

string RG_GUI_ST_TimeName(int i)
{
   return(RG_GUI_TOOLS_PREFIX+"TIME_"+IntegerToString(i+1));
}

string RG_GUI_ST_LabelName(int i)
{
   return(RG_GUI_TOOLS_PREFIX+"LABEL_"+IntegerToString(i+1));
}

string RG_GUI_ST_EnableName(int i)
{
   return(RG_GUI_TOOLS_PREFIX+"ENABLE_"+IntegerToString(i+1));
}

string RG_GUI_ST_ColorName(int i)
{
   return(RG_GUI_TOOLS_PREFIX+"COLOR_"+IntegerToString(i+1));
}

string RG_GUI_ST_DisplayWindowName()
{
   return(RG_GUI_TOOLS_PREFIX+"ST_DISPLAY_WINDOW");
}

string RG_GUI_ST_LabelModeName()
{
   return(RG_GUI_TOOLS_PREFIX+"ST_LABEL_MODE");
}

string RG_GUI_ST_SpecialTimesSectionName()
{
   return(RG_GUI_TOOLS_PREFIX+"SECTION_SPECIAL_TIMES");
}

// Master ON/OFF of ALL Special Times (button on the right of the section title).
string RG_GUI_ST_MasterName()
{
   return(RG_GUI_TOOLS_PREFIX+"ST_MASTER");
}

//====================================================
// TOOLS / NEWS FOUNDATION
//====================================================

string RG_GUI_NewsSectionName()
{
   return(RG_GUI_NEWS_PREFIX+"SECTION");
}

string RG_GUI_NewsEnableName()
{
   return(RG_GUI_NEWS_PREFIX+"ENABLE");
}

string RG_GUI_NewsTimeframeName()
{
   return(RG_GUI_NEWS_PREFIX+"TIMEFRAME");
}

string RG_GUI_NewsCurrencyName()
{
   return(RG_GUI_NEWS_PREFIX+"CURRENCY");
}

string RG_GUI_NewsImpactName()
{
   return(RG_GUI_NEWS_PREFIX+"IMPACT");
}

string RG_GUI_NewsSourceName()
{
   return(RG_GUI_NEWS_PREFIX+"SOURCE");
}

string RG_GUI_NewsStatusName()
{
   return(RG_GUI_NEWS_PREFIX+"STATUS");
}

string RG_GUI_NewsTFItemName(int i)
{ return(RG_GUI_NEWS_PREFIX+"TF_ITEM_"+IntegerToString(i)); }
string RG_GUI_NewsCurrencyItemName(int i)
{ return(RG_GUI_NEWS_PREFIX+"CUR_ITEM_"+IntegerToString(i)); }
string RG_GUI_NewsImpactItemName(int i)
{ return(RG_GUI_NEWS_PREFIX+"IMP_ITEM_"+IntegerToString(i)); }
string RG_GUI_NewsDoneName()
{ return(RG_GUI_NEWS_PREFIX+"SELECT_DONE"); }

string RG_GUI_NewsTimeframeText()
{
   return("TF: CURRENT");
}

string RG_GUI_NewsCurrencyText()
{
   if(g_RG_GUI_NewsCurrencyMode==255) return("CUR: ALL");
   if(g_RG_GUI_NewsCurrencyMode==0) return("CUR: NONE");
   string result="CUR: ";
   string names[8]={"USD","EUR","GBP","JPY","AUD","CAD","CHF","NZD"};
   bool first=true;
   for(int i=0;i<8;i++)
   {
      if((g_RG_GUI_NewsCurrencyMode & (1<<i))!=0)
      {
         if(!first) result+="+";
         result+=names[i];
         first=false;
      }
   }
   return(result);
}

string RG_GUI_NewsImpactText()
{
   if(g_RG_GUI_NewsImpactMode==7) return("IMP: ALL");
   if(g_RG_GUI_NewsImpactMode==3) return("IMP: HIGH+MED");
   if(g_RG_GUI_NewsImpactMode==5) return("IMP: HIGH+LOW");
   if(g_RG_GUI_NewsImpactMode==6) return("IMP: MED+LOW");
   if(g_RG_GUI_NewsImpactMode==4) return("IMP: LOW");
   if(g_RG_GUI_NewsImpactMode==2) return("IMP: MED");
   return("IMP: HIGH");
}

void RG_GUI_DeleteNewsSelectorObjects()
{
   for(int i=0;i<8;i++)
      ObjectDelete(0,RG_GUI_NewsTFItemName(i));
   for(int i=0;i<9;i++)
      ObjectDelete(0,RG_GUI_NewsCurrencyItemName(i));
   for(int i=0;i<4;i++)
      ObjectDelete(0,RG_GUI_NewsImpactItemName(i));
   ObjectDelete(0,RG_GUI_NewsDoneName());
   ObjectDelete(0,RG_GUI_NEWS_PREFIX+"CURRENT");
}

void RG_GUI_DeleteNewsFooter()
{
   ObjectDelete(0,RG_GUI_NewsSourceName());
   ObjectDelete(0,RG_GUI_NewsStatusName());
   ObjectDelete(0,RG_GUI_NEWS_PREFIX+"FUTURE");
}

void RG_GUI_RefreshNewsPanel()
{
   if(!g_RG_GUI_ToolsOpen || !g_RG_GUI_PanelExpanded)
      return;

   int w=RG_GUI_GetPanelWidth();
   int x=RG_GUI_GetPanelX(w);
   int y=RG_GUI_GetPanelY();
   int pw=w;
   int sessionH=RG_GUI_ToolsSplitH()+RG_GUI_SessionsBodyH();
   int specialH=(g_RG_GUI_SpecialTimesOpen ? RG_GUI_S(396) : RG_GUI_S(48));
   int newsH=RG_GUI_S(176);
   if(!g_RG_GUI_NewsOpen)
      newsH=RG_GUI_S(42);
   else if(g_RG_GUI_NewsSelector==2)
      newsH=RG_GUI_S(286);
   else if(g_RG_GUI_NewsSelector==3)
      newsH=RG_GUI_S(226);

   int journalH=RG_GUI_JournalHeight();
   int ph=sessionH+specialH+newsH+journalH+RG_GUI_S(20);
   int top=y+RG_GUI_HEADER_H+RG_GUI_TAB_H+RG_GUI_S(10);

   // Keep the outer panel synchronized with the expanded selector.
   // Previously only TOOLS_BG was resized, so Currency/Impact/Time
   // option boxes could extend outside the main RiskGuard panel.
   string panelName=RG_GUI_PANEL;
   if(ObjectFind(0,panelName)>=0)
   {
      int outerH=RG_GUI_HEADER_H+RG_GUI_TAB_H+RG_GUI_S(12)+ph;
      ObjectSetInteger(0,panelName,OBJPROP_YSIZE,outerH);
   }
   string bg=RG_PREFIX+"TOOLS_BG";
   if(ObjectFind(0,bg)>=0)
   {
      ObjectSetInteger(0,bg,OBJPROP_XDISTANCE,x);
      ObjectSetInteger(0,bg,OBJPROP_YDISTANCE,top);
      ObjectSetInteger(0,bg,OBJPROP_XSIZE,pw);
      ObjectSetInteger(0,bg,OBJPROP_YSIZE,ph);
   }

   int newsTop=top+sessionH+specialH+RG_GUI_S(8);
   string ns=RG_GUI_NewsSectionName();
   if(ObjectFind(0,ns)<0)
      RG_GUI_CreateButton(ns,g_RG_GUI_NewsOpen ? "NEWS   [ - ]" : "NEWS   [ + ]",x+RG_GUI_S(8),newsTop,pw-RG_GUI_S(16),RG_GUI_S(32),RG_GUI_HEADER_BG,RG_GUI_CYAN,RG_GUI_Z_BUTTON+800);
   else
   {
      ObjectSetInteger(0,ns,OBJPROP_XDISTANCE,x+RG_GUI_S(8));
      ObjectSetInteger(0,ns,OBJPROP_YDISTANCE,newsTop);
      ObjectSetInteger(0,ns,OBJPROP_XSIZE,pw-RG_GUI_S(16));
      ObjectSetInteger(0,ns,OBJPROP_YSIZE,RG_GUI_S(32));
      ObjectSetString(0,ns,OBJPROP_TEXT,g_RG_GUI_NewsOpen ? "NEWS   [ - ]" : "NEWS   [ + ]");
   }
   ObjectSetInteger(0,ns,OBJPROP_FONTSIZE,RG_GUI_FS(10));

   if(!g_RG_GUI_NewsOpen)
   {
      ObjectDelete(0,RG_GUI_NewsEnableName());
      ObjectDelete(0,RG_GUI_NewsTimeframeName());
      ObjectDelete(0,RG_GUI_NewsCurrencyName());
      ObjectDelete(0,RG_GUI_NewsImpactName());
      RG_GUI_DeleteNewsSelectorObjects();
      RG_GUI_DeleteNewsFooter();
      ChartRedraw();
      return;
   }

   int ny=newsTop+RG_GUI_S(42);
   int gap=RG_GUI_S(6);
   int bw=(pw-RG_GUI_S(20)-gap)/2;
   if(bw<100) bw=100;
   string ne=RG_GUI_NewsEnableName();
   string nc=RG_GUI_NewsCurrencyName();
   string ni=RG_GUI_NewsImpactName();

   // News timeframe is fixed to CURRENT. It is not configurable.
   // News is automatically suppressed on H4/D1/W1/MN1.
   RG_GUI_CreateButton(ne,g_RG_GUI_NewsEnabled?"NEWS: ON":"NEWS: OFF",x+RG_GUI_S(10),ny,bw,RG_GUI_S(30),g_RG_GUI_NewsEnabled?RG_GUI_GREEN:RG_GUI_HEADER_BG,g_RG_GUI_NewsEnabled?RG_GUI_TEXT:RG_GUI_TEXT,RG_GUI_Z_BUTTON+810);
   // Timeframe is intentionally not configurable. News always uses CURRENT
   // and is automatically disabled on H4 and higher.  Use plain text rather
   // than a button so no hidden Timeframe selector can open or overflow.
   RG_GUI_CreateButton(RG_GUI_NewsTimeframeName(), "TF: CURRENT", x+RG_GUI_S(10)+bw+gap, ny, bw, RG_GUI_S(30), RG_GUI_HEADER_BG, clrWhite, RG_GUI_Z_BUTTON+810);
   ObjectSetInteger(0,RG_GUI_NewsTimeframeName(),OBJPROP_FONTSIZE,RG_GUI_FS(9));
   ny+=RG_GUI_S(36);
   RG_GUI_CreateButton(nc,RG_GUI_NewsCurrencyText(),x+RG_GUI_S(10),ny,bw,RG_GUI_S(30),RG_PAL_GREEN,clrWhite,RG_GUI_Z_BUTTON+810);
   RG_GUI_CreateButton(ni,RG_GUI_NewsImpactText(),x+RG_GUI_S(10)+bw+gap,ny,bw,RG_GUI_S(30),RG_PAL_RED,clrWhite,RG_GUI_Z_BUTTON+810);
   ny+=RG_GUI_S(42);

   RG_GUI_DeleteNewsSelectorObjects();
   RG_GUI_DeleteNewsFooter();

   if(g_RG_GUI_NewsSelector==2)
   {
      int sg=RG_GUI_S(5);
      int sw=(pw-RG_GUI_S(20)-2*sg)/3;
      string curNames[9]={"USD","EUR","GBP","JPY","AUD","CAD","CHF","NZD","ALL"};
      for(int i=0;i<9;i++)
      {
         int col=i%3; int row=i/3;
         int sx=x+RG_GUI_S(10)+col*(sw+sg);
         int sy=ny+row*RG_GUI_S(30);
         bool sel=(i==8 ? g_RG_GUI_NewsCurrencyMode==255 : g_RG_GUI_NewsCurrencyMode!=255 && (g_RG_GUI_NewsCurrencyMode&(1<<i))!=0);
         RG_GUI_CreateButton(RG_GUI_NewsCurrencyItemName(i),curNames[i],sx,sy,sw,RG_GUI_S(26),sel?RG_GUI_GREEN:RG_GUI_HEADER_BG,sel?RG_GUI_TEXT:RG_GUI_TEXT,RG_GUI_Z_BUTTON+850);
      }
      RG_GUI_CreateButton(RG_GUI_NewsDoneName(),"DONE",x+RG_GUI_S(10),ny+2*RG_GUI_S(30),pw-RG_GUI_S(20),RG_GUI_S(26),RG_GUI_HEADER_BG,RG_GUI_CYAN,RG_GUI_Z_BUTTON+850);
   }
   else if(g_RG_GUI_NewsSelector==3)
   {
      int sg=RG_GUI_S(5);
      int sw=(pw-RG_GUI_S(20)-2*sg)/3;
      string impNames[4]={"HIGH","MED","LOW","ALL"};
      for(int i=0;i<4;i++)
      {
         int col=i%3; int row=i/3;
         int sx=x+RG_GUI_S(10)+col*(sw+sg);
         int sy=ny+row*RG_GUI_S(30);
         bool sel=(i==0?((g_RG_GUI_NewsImpactMode&1)!=0):i==1?((g_RG_GUI_NewsImpactMode&2)!=0):i==2?((g_RG_GUI_NewsImpactMode&4)!=0):g_RG_GUI_NewsImpactMode==7);
         RG_GUI_CreateButton(RG_GUI_NewsImpactItemName(i),impNames[i],sx,sy,sw,RG_GUI_S(26),sel?RG_GUI_RED:RG_GUI_HEADER_BG,RG_GUI_TEXT,RG_GUI_Z_BUTTON+850);
      }
      RG_GUI_CreateButton(RG_GUI_NewsDoneName(),"DONE",x+RG_GUI_S(10),ny+2*RG_GUI_S(30),pw-RG_GUI_S(20),RG_GUI_S(26),RG_GUI_HEADER_BG,RG_GUI_CYAN,RG_GUI_Z_BUTTON+850);
   }
   else
   {
      int infoY=newsTop+RG_GUI_S(116);
      RG_GUI_CreateText(RG_GUI_NewsSourceName(),"SOURCE: FOREXFACTORY",x+RG_GUI_S(12),infoY,RG_GUI_MUTED,RG_GUI_FS(7),RG_GUI_Z_TEXT+20);
      RG_GUI_CreateText(RG_GUI_NewsStatusName(),"TIME + CURRENCY + IMPACT | SERVER TIME",x+RG_GUI_S(12),infoY+RG_GUI_S(14),RG_GUI_MUTED,RG_GUI_FS(6),RG_GUI_Z_TEXT+20);
      RG_GUI_CreateText(RG_GUI_NEWS_PREFIX+"FUTURE","TODAY NEWS ONLY",x+RG_GUI_S(12),infoY+RG_GUI_S(28),RG_GUI_MUTED,RG_GUI_FS(6),RG_GUI_Z_TEXT+20);
   }

   ChartRedraw();
}

#define RG_GUI_JOURNAL_FILE "RiskGuard\\Journal\\Journal.csv"

string RG_GUI_JournalSectionName()
{
   return(RG_PREFIX+"JOURNAL_SECTION");
}

string RG_GUI_JournalSummaryName()
{
   return(RG_PREFIX+"JOURNAL_SUMMARY");
}

string RG_GUI_JournalRowName(int row)
{
   return(RG_PREFIX+"JOURNAL_ROW_"+IntegerToString(row));
}

int RG_GUI_JournalHeight()
{
   if(!g_RG_GUI_JournalOpen) return(RG_GUI_S(42));
   return(RG_GUI_S(335));
}

void RG_GUI_JournalStats(int &trades,int &wins,int &losses,double &net)
{
   // O(1) UI read. Account History is scanned only by RG_JournalUpdate()
   // when OrdersHistoryTotal() changes.
   double P,A,f;
   RG_JournalGetAccountStats(trades,wins,losses,net,P,A,f);
}

string RG_GUI_JournalLastRows(int maxRows)
{
   string rows="";
   int h=FileOpen(RG_GUI_JOURNAL_FILE,FILE_CSV|FILE_READ|FILE_SHARE_READ|FILE_SHARE_WRITE,';');
   if(h==INVALID_HANDLE) return(rows);
   string buf[20]; int n=0;
   while(!FileIsEnding(h))
   {
      string ev=FileReadString(h);
      if(FileIsEnding(h) && StringLen(ev)==0) break;
      string ticket=FileReadString(h); string symbol=FileReadString(h); string type=FileReadString(h);
      string sd=FileReadString(h); string st=FileReadString(h);
      string bo=FileReadString(h); string bc=FileReadString(h);
      string entry=FileReadString(h); string exitp=FileReadString(h);
      string sl=FileReadString(h); string tp=FileReadString(h);
      string lots=FileReadString(h); string risk=FileReadString(h); string rr=FileReadString(h);
      string session=FileReadString(h); string news=FileReadString(h);
      string profit=FileReadString(h); string swap=FileReadString(h); string comm=FileReadString(h);
      string dur=FileReadString(h); string magic=FileReadString(h); string comment=FileReadString(h);
      if(ev!="CLOSE") continue;
      if(n<20) buf[n++]=symbol+" "+type+"  "+sd+" "+st+"  P/L "+profit;
   }
   FileClose(h);
   int start=n-maxRows; if(start<0) start=0;
   for(int i=start;i<n;i++)
   {
      if(StringLen(rows)>0) rows+="\n";
      rows+=buf[i];
   }
   return(rows);
}


//====================================================
//====================================================
// J-02 REV2 JOURNAL SETTINGS + PREVIEW CHECKLIST UI
//====================================================
#define RG_GUI_JV_POPUP  RG_GUI_JV_PREFIX+"POPUP"
#define RG_GUI_JV_CFG    RG_GUI_JV_PREFIX+"CONFIG"
#define RG_GUI_JV_ON     RG_GUI_JV_PREFIX+"ON"
#define RG_GUI_JV_ENTRY_MODE RG_GUI_JV_PREFIX+"ENTRY_MODE"
#define RG_GUI_JV_AFTER_SAVE RG_GUI_JV_PREFIX+"AFTER_SAVE"
#define RG_GUI_JV_AFTER_SKIP RG_GUI_JV_PREFIX+"AFTER_SKIP"
#define RG_GUI_JV_CLOSE  RG_GUI_JV_PREFIX+"CLOSE"
#define RG_GUI_JV_MODE   RG_GUI_JV_PREFIX+"SET_MODE_"
#define RG_GUI_JV_ADD    RG_GUI_JV_PREFIX+"ADD"
#define RG_GUI_JV_EDIT   RG_GUI_JV_PREFIX+"EDIT_"
#define RG_GUI_JV_DEL    RG_GUI_JV_PREFIX+"DEL_"
#define RG_GUI_JV_OK     RG_GUI_JV_PREFIX+"EDIT_OK"
#define RG_GUI_JV_CANCEL RG_GUI_JV_PREFIX+"EDIT_CANCEL"
#define RG_GUI_JV_CLEAR  RG_GUI_JV_PREFIX+"EDIT_CLEAR"
#define RG_GUI_JV_NAMEEDIT RG_GUI_JV_PREFIX+"NAMEEDIT"
#define RG_GUI_JV_PREV   RG_GUI_JV_PREFIX+"PREV"
#define RG_GUI_JV_NEXT   RG_GUI_JV_PREFIX+"NEXT"
#define RG_GUI_JV_PFX    RG_GUI_JV_PREFIX+"P_"
#define RG_GUI_JV_TFX    RG_GUI_JV_PREFIX+"T_"
#define RG_GUI_JV_CFX    RG_GUI_JV_PREFIX+"C_"
#define RG_GUI_JV_TFITEM RG_GUI_JV_PREFIX+"TF_"
#define RG_GUI_JV_PPREV  RG_GUI_JV_PREFIX+"PP"
#define RG_GUI_JV_PNEXT  RG_GUI_JV_PREFIX+"PN"
#define RG_GUI_JV_TPREV  RG_GUI_JV_PREFIX+"TPP"
#define RG_GUI_JV_TNEXT  RG_GUI_JV_PREFIX+"TPN"
#define RG_GUI_JV_CPREV  RG_GUI_JV_PREFIX+"CPP"
#define RG_GUI_JV_CNEXT  RG_GUI_JV_PREFIX+"CPN"
#define RG_GUI_JV_RR     RG_GUI_JV_PREFIX+"RR"
#define RG_GUI_JV_VOL    RG_GUI_JV_PREFIX+"VOL"
#define RG_GUI_JV_SL     RG_GUI_JV_PREFIX+"SL"
#define RG_GUI_JV_TP     RG_GUI_JV_PREFIX+"TP"
#define RG_GUI_JV_CONADD RG_GUI_JV_ADD
#define RG_GUI_JV_Pat(i) (RG_GUI_JV_PFX+IntegerToString(i))
#define RG_GUI_JV_Trg(i) (RG_GUI_JV_TFX+IntegerToString(i))
#define RG_GUI_JV_Cond(i) (RG_GUI_JV_CFX+IntegerToString(i))
#define RG_GUI_JV_TFItem(i) (RG_GUI_JV_TFITEM+IntegerToString(i))
#define RG_GUI_JV_SCond(i) (RG_GUI_JV_EDIT+IntegerToString(i))
#define RG_GUI_JV_SPat(i)  (RG_GUI_JV_EDIT+IntegerToString(i))
#define RG_GUI_JV_STrg(i)  (RG_GUI_JV_EDIT+IntegerToString(i))
#define RG_GUI_JV_SDel(i)  (RG_GUI_JV_DEL+IntegerToString(i))

bool g_RG_GUI_JournalSettingsOpen=false;
bool g_RG_GUI_JournalReportOpen=false;
string g_RG_GUI_JournalReportFrom="";
string g_RG_GUI_JournalReportTo="";
int g_RG_GUI_JournalReportEditField=0;
int g_RG_GUI_JournalDataPage=0;
bool g_RG_GUI_JournalReportEditFocused=false;
int g_RG_GUI_JournalConfigMode=0;
int g_RG_GUI_JournalConfigPage=0;
int g_RG_GUI_JournalPreviewPatPage=0;
int g_RG_GUI_JournalPreviewTrgPage=0;
int g_RG_GUI_JournalPreviewCondPage=0;
int g_RG_GUI_JournalEditIndex=-1;
int g_RG_GUI_JournalEditType=-1;
string g_RG_GUI_JournalEditBuffer="";
bool g_RG_GUI_JournalEditFocused=false;
bool g_RG_GUI_JournalEditReplaceFirst=false;
bool g_RG_GUI_JournalDescriptionOpen=false;
bool g_RG_GUI_JournalDescriptionPrevKeyboardControl=true;
bool g_RG_GUI_JournalDescriptionEditFocused=false;
int g_RG_GUI_JournalDescriptionTicket=-1;
string g_RG_GUI_JournalDescriptionBuffer="";

// MAX RISK (Kelly cap) edit box, JOURNAL tab. Same recipe as the PYR boxes:
// READONLY, a click gives the box the keyboard (RG_FocusEdit, main file).
void RG_GUI_UpdateLiveZonesButton()
{
   if(ObjectFind(0,RG_GUI_LVZ_BTN)<0)
      return;

   bool on=RG_TV_LiveZonesEnabled();

   ObjectSetString(0,RG_GUI_LVZ_BTN,OBJPROP_TEXT,(on ? "ZONES: ON" : "ZONES: OFF"));
   ObjectSetInteger(0,RG_GUI_LVZ_BTN,OBJPROP_BGCOLOR,(on ? RG_GUI_GREEN : RG_GUI_HEADER_BG));
   ObjectSetInteger(0,RG_GUI_LVZ_BTN,OBJPROP_COLOR,(on ? RG_GUI_TEXT : RG_GUI_TEXT));
   ObjectSetInteger(0,RG_GUI_LVZ_BTN,OBJPROP_STATE,false);
   ObjectSetString(0,RG_GUI_LVZ_BTN,OBJPROP_TOOLTIP,"Show / hide the live SL-TP zones of open positions on the chart");
}

//====================================================
// HAMI10zM: RULES card (TOOLS tab) - per symbol
//====================================================
string RG_GUI_RuleActionText(int level,int action)
{
   if(action==(int)RG_TPSL_BE) return("SL -> BE");
   if(action==(int)RG_TPSL_RF) return("SL -> RF");
   if(action==(int)RG_TPSL_PREV) return(level<=1 ? "SL -> ENTRY" : "SL -> TP1");

   return("KEEP SL");
}

// Next action in the cycle (TP1 has no "previous TP": it equals Break-Even).
int RG_GUI_RuleNextAction(int level,int action)
{
   int a=action+1;

   if(a>3) a=0;
   if(level<=1 && a==(int)RG_TPSL_PREV) a=0;

   return(a);
}

void RG_GUI_UpdateRulesCard()
{
   if(ObjectFind(0,RG_GUI_RULE_TITLE)<0)
      return;

   int prof=RG_RuntimeRuleProfile();

   ObjectSetString(0,RG_GUI_RULE_TITLE,OBJPROP_TEXT,
      "RULES  "+Symbol()+(prof==0 ? "  (custom)" : "")+(g_RG_GUI_RulesOpen ? "   [ - ]" : "   [ + ]"));
   ObjectSetInteger(0,RG_GUI_RULE_TITLE,OBJPROP_STATE,false);
   ObjectSetString(0,RG_GUI_RULE_TITLE,OBJPROP_TOOLTIP,"Click to fold / unfold the RULES card");

   string pn[3]={"SAFE","BALANCED","RUNNER"};
   string pt[3]={
      "TP1: SL to Risk-Free. TP2: SL to TP1.",
      "TP1: SL to Break-Even. TP2: SL to TP1.",
      "Like BALANCED + Trailing armed when TP2 is hit."};

   for(int i=0;i<3;i++)
   {
      string nm=RG_GUI_RULE_PROF1;
      if(i==1) nm=RG_GUI_RULE_PROF2;
      if(i==2) nm=RG_GUI_RULE_PROF3;

      if(ObjectFind(0,nm)<0) continue;

      ObjectSetString(0,nm,OBJPROP_TEXT,pn[i]);
      ObjectSetInteger(0,nm,OBJPROP_BGCOLOR,(prof==i+1 ? RG_GUI_GREEN : RG_GUI_HEADER_BG));
      ObjectSetInteger(0,nm,OBJPROP_COLOR,RG_GUI_TEXT);
      ObjectSetInteger(0,nm,OBJPROP_STATE,false);
      ObjectSetString(0,nm,OBJPROP_TOOLTIP,pt[i]+" (this symbol only; the Risk-Free distance is not part of a profile)");
   }

   if(ObjectFind(0,RG_GUI_RULE_RF_V)>=0)
   {
      ObjectSetString(0,RG_GUI_RULE_RF_V,OBJPROP_TEXT,IntegerToString(RG_RuntimeRiskFreeTriggerPips())+" pips");
      ObjectSetInteger(0,RG_GUI_RULE_RF_V,OBJPROP_STATE,false);
   }

   for(int lv=1;lv<=2;lv++)
   {
      string an=(lv==1 ? RG_GUI_RULE_A1 : RG_GUI_RULE_A2);
      string tn=(lv==1 ? RG_GUI_RULE_T1 : RG_GUI_RULE_T2);

      if(ObjectFind(0,an)>=0)
      {
         int act=RG_RuntimeDefaultTPAction(lv);
         ObjectSetString(0,an,OBJPROP_TEXT,RG_GUI_RuleActionText(lv,act));
         ObjectSetInteger(0,an,OBJPROP_BGCOLOR,(act==(int)RG_TPSL_NONE ? RG_GUI_HEADER_BG : RG_PAL_ACCENT));
         ObjectSetInteger(0,an,OBJPROP_COLOR,RG_GUI_TEXT);
         ObjectSetInteger(0,an,OBJPROP_STATE,false);
         ObjectSetString(0,an,OBJPROP_TOOLTIP,"What happens to the remaining parts when the TP"+IntegerToString(lv)+" part reaches its take profit (click to change)");
      }

      if(ObjectFind(0,tn)>=0)
      {
         bool tr=RG_RuntimeDefaultTPTrail(lv);
         ObjectSetString(0,tn,OBJPROP_TEXT,(tr ? "TR: ON" : "TR: OFF"));
         ObjectSetInteger(0,tn,OBJPROP_BGCOLOR,(tr ? RG_GUI_GREEN : RG_GUI_HEADER_BG));
         ObjectSetInteger(0,tn,OBJPROP_COLOR,RG_GUI_TEXT);
         ObjectSetInteger(0,tn,OBJPROP_STATE,false);
         ObjectSetString(0,tn,OBJPROP_TOOLTIP,"Arm the Trailing of the remaining parts when TP"+IntegerToString(lv)+" is hit (uses the trailing setup of the part)");
      }
   }
}

void RG_GUI_CreateRulesCard(int x,int y,int pw)
{
   int pad=RG_GUI_S(10);
   int gap=RG_GUI_S(5);
   int rowH=RG_GUI_S(30);

   // Header = fold button (same [ - ] / [ + ] habit as the other TOOLS sections).
   RG_GUI_CreateButton(
      RG_GUI_RULE_TITLE,
      "RULES",
      x+pad,
      y+RG_GUI_S(2),
      pw-(2*pad),
      RG_GUI_S(28),
      RG_GUI_HEADER_BG,
      RG_GUI_YELLOW,
      RG_GUI_Z_BUTTON+800
   );
   ObjectSetInteger(0,RG_GUI_RULE_TITLE,OBJPROP_FONTSIZE,RG_GUI_FS(10));

   if(!g_RG_GUI_RulesOpen)
   {
      RG_GUI_UpdateRulesCard();
      return;
   }

   // Profiles
   int bw=(pw-(2*pad)-(2*gap))/3;
   int py=y+RG_GUI_S(30);
   string pn[3];
   pn[0]=RG_GUI_RULE_PROF1;
   pn[1]=RG_GUI_RULE_PROF2;
   pn[2]=RG_GUI_RULE_PROF3;

   for(int i=0;i<3;i++)
   {
      RG_GUI_CreateButton(pn[i],"PROFILE",x+pad+i*(bw+gap),py,bw,rowH,RG_GUI_HEADER_BG,RG_GUI_TEXT,RG_GUI_Z_BUTTON+800);
      ObjectSetInteger(0,pn[i],OBJPROP_FONTSIZE,RG_GUI_FS(9));
   }

   // Auto Risk-Free distance
   int ry=y+RG_GUI_S(68);
   int btnW=RG_GUI_S(40);
   int valW=RG_GUI_S(100);
   int plusX=x+pw-pad-btnW;
   int valX=plusX-gap-valW;
   int minusX=valX-gap-btnW;

   RG_GUI_CreateText(RG_GUI_RULE_RF_L,"AUTO RF AFTER",x+RG_GUI_S(14),ry+RG_GUI_S(6),RG_GUI_TEXT,RG_GUI_FS(9),RG_GUI_Z_TEXT+10);
   RG_GUI_CreateButton(RG_GUI_RULE_RF_M,"-",minusX,ry,btnW,rowH,RG_GUI_HEADER_BG,RG_GUI_TEXT,RG_GUI_Z_BUTTON+800);
   RG_GUI_CreateButton(RG_GUI_RULE_RF_V,"0 pips",valX,ry,valW,rowH,RG_GUI_EDIT_BG,RG_GUI_EDIT_TEXT,RG_GUI_Z_BUTTON+800);
   RG_GUI_CreateButton(RG_GUI_RULE_RF_P,"+",plusX,ry,btnW,rowH,RG_GUI_HEADER_BG,RG_GUI_TEXT,RG_GUI_Z_BUTTON+800);
   ObjectSetString(0,RG_GUI_RULE_RF_M,OBJPROP_TOOLTIP,"Smaller distance (click: -50 pips)");
   ObjectSetString(0,RG_GUI_RULE_RF_P,OBJPROP_TOOLTIP,"Larger distance (click: +50 pips)");
   ObjectSetString(0,RG_GUI_RULE_RF_V,OBJPROP_TOOLTIP,"Profit (pips) the price must reach before AUTO RF moves the stop to Risk-Free. Separate for every symbol.");
   ObjectSetInteger(0,RG_GUI_RULE_RF_M,OBJPROP_FONTSIZE,RG_GUI_FS(10));
   ObjectSetInteger(0,RG_GUI_RULE_RF_P,OBJPROP_FONTSIZE,RG_GUI_FS(10));
   ObjectSetInteger(0,RG_GUI_RULE_RF_V,OBJPROP_FONTSIZE,RG_GUI_FS(9));

   // TP1 / TP2 behaviour
   int trW=RG_GUI_S(92);
   int lblW=RG_GUI_S(86);
   int actX=x+pad+lblW;
   int trX=x+pw-pad-trW;
   int actW=trX-gap-actX;

   int y1=y+RG_GUI_S(106);
   int y2=y+RG_GUI_S(142);

   RG_GUI_CreateText(RG_GUI_RULE_A1_L,"TP1 HIT",x+RG_GUI_S(14),y1+RG_GUI_S(6),RG_GUI_TEXT,RG_GUI_FS(9),RG_GUI_Z_TEXT+10);
   RG_GUI_CreateButton(RG_GUI_RULE_A1,"KEEP SL",actX,y1,actW,rowH,RG_GUI_HEADER_BG,RG_GUI_TEXT,RG_GUI_Z_BUTTON+800);
   RG_GUI_CreateButton(RG_GUI_RULE_T1,"TR: OFF",trX,y1,trW,rowH,RG_GUI_HEADER_BG,RG_GUI_TEXT,RG_GUI_Z_BUTTON+800);

   RG_GUI_CreateText(RG_GUI_RULE_A2_L,"TP2 HIT",x+RG_GUI_S(14),y2+RG_GUI_S(6),RG_GUI_TEXT,RG_GUI_FS(9),RG_GUI_Z_TEXT+10);
   RG_GUI_CreateButton(RG_GUI_RULE_A2,"KEEP SL",actX,y2,actW,rowH,RG_GUI_HEADER_BG,RG_GUI_TEXT,RG_GUI_Z_BUTTON+800);
   RG_GUI_CreateButton(RG_GUI_RULE_T2,"TR: OFF",trX,y2,trW,rowH,RG_GUI_HEADER_BG,RG_GUI_TEXT,RG_GUI_Z_BUTTON+800);

   ObjectSetInteger(0,RG_GUI_RULE_A1,OBJPROP_FONTSIZE,RG_GUI_FS(9));
   ObjectSetInteger(0,RG_GUI_RULE_A2,OBJPROP_FONTSIZE,RG_GUI_FS(9));
   ObjectSetInteger(0,RG_GUI_RULE_T1,OBJPROP_FONTSIZE,RG_GUI_FS(9));
   ObjectSetInteger(0,RG_GUI_RULE_T2,OBJPROP_FONTSIZE,RG_GUI_FS(9));

   RG_GUI_UpdateRulesCard();
}

// Click on the RULES card. true = handled.
bool RG_GUI_HandleRulesClick(string name)
{
   if(StringFind(name,RG_GUI_RULE_PREFIX,0)!=0)
      return(false);

   string msg="";

   if(name==RG_GUI_RULE_TITLE)
   {
      g_RG_GUI_RulesOpen=!g_RG_GUI_RulesOpen;
      RG_GUI_SaveToolsPreferences();
      RG_CreatePanel();
      return(true);
   }

   if(name==RG_GUI_RULE_PROF1 || name==RG_GUI_RULE_PROF2 || name==RG_GUI_RULE_PROF3)
   {
      int p=1;
      if(name==RG_GUI_RULE_PROF2) p=2;
      if(name==RG_GUI_RULE_PROF3) p=3;

      RG_RuntimeApplyRuleProfile(p);
      msg=Symbol()+" rules: "+(p==1 ? "SAFE" : (p==2 ? "BALANCED" : "RUNNER"));
   }
   else if(name==RG_GUI_RULE_RF_M || name==RG_GUI_RULE_RF_P)
   {
      int v=RG_RuntimeRiskFreeTriggerPips()+(name==RG_GUI_RULE_RF_P ? 50 : -50);

      RG_RuntimeSetRiskFreeTriggerPips(v);
      msg=Symbol()+" auto RF after "+IntegerToString(RG_RuntimeRiskFreeTriggerPips())+" pips";
   }
   else if(name==RG_GUI_RULE_A1 || name==RG_GUI_RULE_A2)
   {
      int lv=(name==RG_GUI_RULE_A1 ? 1 : 2);

      RG_RuntimeSetTPAction(lv,RG_GUI_RuleNextAction(lv,RG_RuntimeDefaultTPAction(lv)));
      msg=Symbol()+" TP"+IntegerToString(lv)+" hit: "+RG_GUI_RuleActionText(lv,RG_RuntimeDefaultTPAction(lv));
   }
   else if(name==RG_GUI_RULE_T1 || name==RG_GUI_RULE_T2)
   {
      int lv2=(name==RG_GUI_RULE_T1 ? 1 : 2);

      RG_RuntimeSetTPTrail(lv2,!RG_RuntimeDefaultTPTrail(lv2));
      msg=Symbol()+" TP"+IntegerToString(lv2)+" hit: trailing "+(RG_RuntimeDefaultTPTrail(lv2) ? "ON" : "OFF");
   }
   else
      return(true);   // title / labels: nothing to do

   RG_GUI_UpdateRulesCard();
   RG_MainStatus(msg);
   ChartRedraw();

   return(true);
}

void RG_GUI_UpdateLinkButton()
{
   if(ObjectFind(0,RG_GUI_LINK_BTN)<0)
      return;

   bool on=RG_SplitLinkEnabled();

   ObjectSetString(0,RG_GUI_LINK_BTN,OBJPROP_TEXT,(on ? "LINK PARTS: ON" : "LINK PARTS: OFF"));
   ObjectSetInteger(0,RG_GUI_LINK_BTN,OBJPROP_BGCOLOR,(on ? RG_GUI_GREEN : RG_GUI_HEADER_BG));
   ObjectSetInteger(0,RG_GUI_LINK_BTN,OBJPROP_COLOR,RG_GUI_TEXT);
   ObjectSetInteger(0,RG_GUI_LINK_BTN,OBJPROP_STATE,false);
   ObjectSetString(0,RG_GUI_LINK_BTN,OBJPROP_TOOLTIP,"ON: BE / RF / TR pressed on one part of a split position, and an SL line dragged on the chart, is applied to all its parts. OFF: each part alone.");
}

void RG_GUI_UpdatePosZoneButton(int ticket)
{
   if(ObjectFind(0,RG_GUI_PosZone(ticket))<0)
      return;

   int key=RG_TV_LvKeyForTicket(ticket);
   bool on=RG_TV_LvPosEnabled(key);

   ObjectSetInteger(0,RG_GUI_PosZone(ticket),OBJPROP_BGCOLOR,(on ? RG_GUI_GREEN : RG_GUI_HEADER_BG));
   ObjectSetInteger(0,RG_GUI_PosZone(ticket),OBJPROP_COLOR,(on ? RG_GUI_TEXT : RG_GUI_TEXT));
   ObjectSetInteger(0,RG_GUI_PosZone(ticket),OBJPROP_STATE,false);
}

string RG_GUI_KellyCapText()
{
   return(DoubleToString(RG_JournalKellyCap(),2));
}

bool RG_GUI_KellyEdit(string name,int x,int y,int w,int h,string text)
{
   if(ObjectFind(0,name)<0)
      if(!ObjectCreate(0,name,OBJ_EDIT,0,0,0))
         return(false);

   ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,name,OBJPROP_XSIZE,w);
   ObjectSetInteger(0,name,OBJPROP_YSIZE,h);
   ObjectSetInteger(0,name,OBJPROP_BGCOLOR,RG_GUI_EDIT_BG);
   ObjectSetInteger(0,name,OBJPROP_COLOR,clrWhite);
   ObjectSetInteger(0,name,OBJPROP_BORDER_COLOR,RG_GUI_BORDER);
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,RG_GUI_FS(8));
   ObjectSetString(0,name,OBJPROP_FONT,RG_GUI_FONT);
   ObjectSetInteger(0,name,OBJPROP_ALIGN,ALIGN_CENTER);
   ObjectSetInteger(0,name,OBJPROP_READONLY,true);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_SELECTED,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,name,OBJPROP_BACK,false);
   ObjectSetInteger(0,name,OBJPROP_ZORDER,60000);
   ObjectSetString(0,name,OBJPROP_TEXT,text);
   ObjectSetString(0,name,OBJPROP_TOOLTIP,"Kelly MAX RISK cap in % (0.1 - 5). No suggestion is ever above it.");

   return(true);
}

// HAMI10zC: the Risk value box of the panel is typeable (click, type, Enter).
// It is a read-only OBJ_EDIT; the keyboard is fed by RG_FocusEditKey (HAMI.mq4).
bool RG_GUI_RiskValueEdit(string name,int x,int y,int w,int h)
{
   if(ObjectFind(0,name)<0)
      if(!ObjectCreate(0,name,OBJ_EDIT,0,0,0))
         return(false);

   ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,name,OBJPROP_XSIZE,w);
   ObjectSetInteger(0,name,OBJPROP_YSIZE,h);
   ObjectSetInteger(0,name,OBJPROP_BGCOLOR,RG_GUI_EDIT_BG);
   ObjectSetInteger(0,name,OBJPROP_COLOR,RG_GUI_TEXT);
   ObjectSetInteger(0,name,OBJPROP_BORDER_COLOR,clrDimGray);
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,RG_GUI_TEXT_SIZE);
   ObjectSetString(0,name,OBJPROP_FONT,RG_GUI_FONT);
   ObjectSetInteger(0,name,OBJPROP_ALIGN,ALIGN_CENTER);
   ObjectSetInteger(0,name,OBJPROP_READONLY,true);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_SELECTED,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,name,OBJPROP_BACK,false);
   ObjectSetInteger(0,name,OBJPROP_ZORDER,RG_GUI_Z_TEXT);
   ObjectSetString(0,name,OBJPROP_TOOLTIP,"Click, type the risk (% or $) and press Enter. Esc cancels. The - / + buttons still work.");

   return(true);
}

// The typed risk was committed: validate it and store it for the current mode.
// Returns true when `name` is the risk box.
bool RG_GUI_RiskValueHandleEndEdit(string name)
{
   if(name!=RG_GUI_RISK_VALUE)
      return(false);

   ENUM_RG_RISK_MODE mode=RG_RuntimeRiskMode();

   string t=ObjectGetString(0,name,OBJPROP_TEXT);
   StringReplace(t,",",".");
   StringReplace(t,"%",""); StringReplace(t,"$",""); StringReplace(t,"|"," ");
   StringTrimLeft(t); StringTrimRight(t);

   double v=StringToDouble(t);

   if(StringLen(t)>0 && v>0.0 && mode!=RG_RISK_LOT)
   {
      if(mode==RG_RISK_PERCENT)
      {
         if(v>100.0) v=100.0;
         if(v<0.01)  v=0.01;
         v=NormalizeDouble(v,2);
      }
      else
      {
         if(v<1.0) v=1.0;
         v=NormalizeDouble(v,2);
      }

      RG_RuntimeSetRiskValue(v);
   }

   // Empty / zero / unreadable text keeps the old value.
   ObjectSetInteger(0,name,OBJPROP_BORDER_COLOR,clrDimGray);
   RG_GUI_UpdateRiskControls();
   return(true);
}

void RG_GUI_UpdateJournalRangeSummary();

// The cap box was edited: store it, show the stored (clamped) value and
// refresh the Kelly summary lines.
bool RG_GUI_KellyCapHandleEndEdit(string name)
{
   if(name!=RG_GUI_KELLY_CAP)
      return(false);

   string t=ObjectGetString(0,name,OBJPROP_TEXT);
   StringReplace(t,",",".");
   StringReplace(t,"%","");
   StringReplace(t,"|","");

   double v=StringToDouble(t);

   // Empty / zero / unreadable text keeps the old value.
   if(v>0.0)
      RG_JournalKellySetCap(v);

   ObjectSetString(0,name,OBJPROP_TEXT,RG_GUI_KellyCapText());
   RG_GUI_UpdateJournalRangeSummary();
   ChartRedraw();

   return(true);
}

void RG_GUI_UpdateJournalRangeSummary()
{
   datetime fd=StrToTime(g_RG_GUI_JournalReportFrom);
   datetime td=StrToTime(g_RG_GUI_JournalReportTo);
   if(fd<=0 || td<=0 || fd>td) return;
   double P=0.0,A=0.0,f=0.0; int trades=0,wins=0;
   RG_JournalCalculatePAF(fd,td,P,A,f,trades,wins);
   string txt="TRADES: "+IntegerToString(trades)+"   P: "+DoubleToString(P*100.0,2)+"%   A: "+DoubleToString(A,3)+"   f: "+DoubleToString(f*100.0,2)+"%   "+RG_JournalSafeRiskText(f,trades);
   string kellyTip=RG_JournalSafeRiskTip(f,trades);
   if(ObjectFind(0,RG_GUI_JV_RANGE_SUM)>=0)
   {
      ObjectSetString(0,RG_GUI_JV_RANGE_SUM,OBJPROP_TEXT,txt);
      ObjectSetString(0,RG_GUI_JV_RANGE_SUM,OBJPROP_TOOLTIP,kellyTip);
   }
   if(ObjectFind(0,RG_GUI_JV_REPORT_SUM)>=0)
   {
      ObjectSetString(0,RG_GUI_JV_REPORT_SUM,OBJPROP_TEXT,txt);
      ObjectSetString(0,RG_GUI_JV_REPORT_SUM,OBJPROP_TOOLTIP,kellyTip);
   }
}


// Recover user-created chart objects left non-selectable by an interrupted
// Journal dialog in an earlier EA build. Keep RiskGuard-owned objects out of
// this recovery pass so panel controls retain their intended behavior.
void RG_GUI_JournalRecoverUserChartObjects()
{
   int total=ObjectsTotal(0,0,-1);
   for(int i=0;i<total;i++)
   {
      string n=ObjectName(0,i,0,-1);
      if(n=="") continue;
      if(StringFind(n,"RG_",0)==0) continue;
      // These are user/indicator chart objects, not RiskGuard UI objects.
      // Clear stale selection and restore normal chart selectability.
      ObjectSetInteger(0,n,OBJPROP_SELECTED,false);
      ObjectSetInteger(0,n,OBJPROP_SELECTABLE,true);
   }
}

// While the rename dialog is open, MT4 must not have any chart object
// selected.  Otherwise Backspace is interpreted by the terminal as the
// Delete-Selected-Object command after our custom keyboard handler runs.
string g_RG_GUI_JournalProtectedNames[];
bool   g_RG_GUI_JournalProtectedSelectable[];
bool   g_RG_GUI_JournalProtectedSelected[];
int    g_RG_GUI_JournalProtectedCount=0;

void RG_GUI_JournalProtectChartObjects()
{
   // Protection can be requested repeatedly while a Journal dialog is open.
   // Keep the original snapshot until the matching restore call; otherwise a
   // second call records our own SELECTABLE=false state as the original state.
   if(g_RG_GUI_JournalProtectedCount>0) return;

   g_RG_GUI_JournalProtectedCount=0;
   int total=ObjectsTotal();
   if(total<=0) return;
   ArrayResize(g_RG_GUI_JournalProtectedNames,total);
   ArrayResize(g_RG_GUI_JournalProtectedSelectable,total);
   ArrayResize(g_RG_GUI_JournalProtectedSelected,total);
   for(int i=0;i<total;i++)
   {
      string n=ObjectName(i);
      if(n=="") continue;
      g_RG_GUI_JournalProtectedNames[g_RG_GUI_JournalProtectedCount]=n;
      g_RG_GUI_JournalProtectedSelectable[g_RG_GUI_JournalProtectedCount]=(bool)ObjectGetInteger(0,n,OBJPROP_SELECTABLE);
      g_RG_GUI_JournalProtectedSelected[g_RG_GUI_JournalProtectedCount]=(bool)ObjectGetInteger(0,n,OBJPROP_SELECTED);
      ObjectSetInteger(0,n,OBJPROP_SELECTED,false);
      ObjectSetInteger(0,n,OBJPROP_SELECTABLE,false);
      g_RG_GUI_JournalProtectedCount++;
   }
}

void RG_GUI_JournalRestoreChartObjects()
{
   for(int i=0;i<g_RG_GUI_JournalProtectedCount;i++)
   {
      string n=g_RG_GUI_JournalProtectedNames[i];
      if(ObjectFind(0,n)>=0)
      {
         ObjectSetInteger(0,n,OBJPROP_SELECTABLE,g_RG_GUI_JournalProtectedSelectable[i]);
         ObjectSetInteger(0,n,OBJPROP_SELECTED,false);
      }
   }
   g_RG_GUI_JournalProtectedCount=0;
   ArrayResize(g_RG_GUI_JournalProtectedNames,0);
   ArrayResize(g_RG_GUI_JournalProtectedSelectable,0);
   ArrayResize(g_RG_GUI_JournalProtectedSelected,0);
}

string RG_GUI_JV_Edit(int i){return(RG_GUI_JV_EDIT+IntegerToString(i));}
string RG_GUI_JV_Del(int i){return(RG_GUI_JV_DEL+IntegerToString(i));}

void RG_GUI_DeleteJournalReportObjects()
{
   // Delete every object owned by the Journal Data overlay, including stale
   // cells/text left by previous redraws. Preserve the main-tab JOURNAL DATA button.
   string overlayPrefix=RG_GUI_JV_PREFIX+"REPORT";
   string rowPrefix=RG_GUI_JV_PREFIX+"RROW_";
   string cellPrefix=RG_GUI_JV_PREFIX+"RC_";
   for(int i=ObjectsTotal(0,0,-1)-1;i>=0;i--)
   {
      string name=ObjectName(0,i,0,-1);
      // The date controls live on the main JOURNAL tab, not in the overlay.
      if(name==RG_GUI_JV_REPORT || name==RG_GUI_JV_REPORT_FROM ||
         name==RG_GUI_JV_REPORT_TO || name==RG_GUI_JV_REPORT_TODAY ||
         name==RG_GUI_JV_REPORT_WEEK || name==RG_GUI_JV_REPORT_ALL ||
         name==RG_GUI_JV_REPORT_MONTH) continue;
      if(StringFind(name,overlayPrefix,0)==0 ||
         StringFind(name,rowPrefix,0)==0 ||
         StringFind(name,cellPrefix,0)==0)
         ObjectDelete(0,name);
   }
   ChartRedraw();
}

void RG_GUI_DeleteJournalRev2Objects()
{
   ObjectDelete(0,RG_GUI_JV_POPUP);
   ObjectDelete(0,RG_GUI_JV_POPUP+"_T");
   ObjectDelete(0,RG_GUI_JV_POPUP+"_S");
   ObjectDelete(0,RG_GUI_JV_PREFIX+"LIMIT");
   ObjectDelete(0,RG_GUI_JV_CFG); ObjectDelete(0,RG_GUI_JV_CFG+"_T");
   ObjectDelete(0,RG_GUI_JV_NAMEEDIT); ObjectDelete(0,RG_GUI_JV_OK); ObjectDelete(0,RG_GUI_JV_CANCEL); ObjectDelete(0,RG_GUI_JV_CLEAR);
   ObjectDelete(0,RG_GUI_JV_ON); ObjectDelete(0,RG_GUI_JV_CLOSE);
   ObjectDelete(0,RG_GUI_JV_RR); ObjectDelete(0,RG_GUI_JV_VOL); ObjectDelete(0,RG_GUI_JV_SL); ObjectDelete(0,RG_GUI_JV_TP);
   ObjectDelete(0,RG_GUI_JV_PREV); ObjectDelete(0,RG_GUI_JV_NEXT);
   for(int i=0;i<RG_JOURNAL_MAX_ITEMS;i++)
   {
      ObjectDelete(0,RG_GUI_JV_Pat(i)); ObjectDelete(0,RG_GUI_JV_Trg(i)); ObjectDelete(0,RG_GUI_JV_Cond(i));
      ObjectDelete(0,RG_GUI_JV_Edit(i)); ObjectDelete(0,RG_GUI_JV_Del(i));
   }
   for(int j=0;j<9;j++) ObjectDelete(0,RG_GUI_JV_TFItem(j));
   ObjectDelete(0,RG_GUI_JV_PPREV); ObjectDelete(0,RG_GUI_JV_PNEXT);
   ObjectDelete(0,RG_GUI_JV_TPREV); ObjectDelete(0,RG_GUI_JV_TNEXT);
   ObjectDelete(0,RG_GUI_JV_CPREV); ObjectDelete(0,RG_GUI_JV_CNEXT);
   ObjectDelete(0,RG_GUI_JV_PREFIX+"PH"); ObjectDelete(0,RG_GUI_JV_PREFIX+"TH");
   ObjectDelete(0,RG_GUI_JV_PREFIX+"FH"); ObjectDelete(0,RG_GUI_JV_PREFIX+"CH");
   ObjectDelete(0,RG_GUI_JV_PREFIX+"PG");
   ObjectDelete(0,RG_GUI_JV_PREFIX+"COLL");
   ObjectDelete(0,RG_GUI_JV_REPORT_PANEL); ObjectDelete(0,RG_GUI_JV_REPORT_PANEL+"_T");
   ObjectDelete(0,RG_GUI_JV_FILTER_FROM_LABEL); ObjectDelete(0,RG_GUI_JV_FILTER_TO_LABEL); ObjectDelete(0,RG_GUI_JV_RANGE_SUM);
   ObjectDelete(0,RG_GUI_JV_REPORT); ObjectDelete(0,RG_GUI_JV_REPORT+"_T"); ObjectDelete(0,RG_GUI_JV_REPORT_CLOSE); ObjectDelete(0,RG_GUI_JV_REPORT_GEN); ObjectDelete(0,RG_GUI_JV_REPORT_FROM); ObjectDelete(0,RG_GUI_JV_REPORT_TO); ObjectDelete(0,RG_GUI_JV_REPORT_TODAY); ObjectDelete(0,RG_GUI_JV_REPORT_WEEK); ObjectDelete(0,RG_GUI_JV_REPORT_ALL); ObjectDelete(0,RG_GUI_JV_REPORT_MONTH); ObjectDelete(0,RG_GUI_JV_REPORT_SUM); ObjectDelete(0,RG_GUI_JV_REPORT_SUM+"_LEG");
}

bool RG_GUI_JV_EditField(string name,string text,int x,int y,int w,int h,int fontSize)
{
   // Create the native MT4 editor only once. Recreating it on every GUI
   // tick destroys keyboard focus and makes FROM/TO impossible to edit.
   bool created=false;
   if(ObjectFind(0,name)<0)
   {
      if(!ObjectCreate(0,name,OBJ_EDIT,0,0,0)) return(false);
      created=true;
   }

   ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,name,OBJPROP_XSIZE,w);
   ObjectSetInteger(0,name,OBJPROP_YSIZE,h);
   ObjectSetInteger(0,name,OBJPROP_COLOR,clrWhite);
   ObjectSetInteger(0,name,OBJPROP_BGCOLOR,RG_GUI_EDIT_BG);
   ObjectSetInteger(0,name,OBJPROP_BORDER_COLOR,RG_GUI_BORDER);
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,fontSize);
   ObjectSetString(0,name,OBJPROP_FONT,"Tahoma");
   ObjectSetInteger(0,name,OBJPROP_ALIGN,ALIGN_LEFT);
   ObjectSetInteger(0,name,OBJPROP_READONLY,false);
   ObjectSetInteger(0,name,OBJPROP_BACK,false);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,true);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,false);
   ObjectSetInteger(0,name,OBJPROP_SELECTED,false);
   ObjectSetInteger(0,name,OBJPROP_ZORDER,60000);

   // Set the initial text only when the object is first created. Never
   // overwrite user input on subsequent GUI refreshes.
   if(created)
      ObjectSetString(0,name,OBJPROP_TEXT,text);

   return(true);
}
void RG_GUI_JournalSetEditText(string text)
{
   g_RG_GUI_JournalEditBuffer=text;
   if(ObjectFind(0,RG_GUI_JV_NAMEEDIT)>=0)
      ObjectSetString(0,RG_GUI_JV_NAMEEDIT,OBJPROP_TEXT,text);
}

string RG_GUI_JournalKeyChar(int key)
{
   if(key>=65 && key<=90)
   {
      string a="ABCDEFGHIJKLMNOPQRSTUVWXYZ";
      return(StringSubstr(a,key-65,1));
   }
   if(key>=48 && key<=57)
   {
      string d="0123456789";
      return(StringSubstr(d,key-48,1));
   }
   if(key==32) return(" ");
   if(key==45) return("-");
   if(key==46) return(".");
   if(key==95) return("_");
   if(key==47) return("/");
   if(key==58) return(":");
   if(key==43) return("+");
   return("");
}

string RG_GUI_JournalDescriptionKeyText(int key,string flags)
{
   // CHARTEVENT_KEYDOWN supplies a virtual key, not a translated character.
   // Ask Windows to translate it using the active keyboard layout.
   if(key<32 || key>255) return("");

   uchar state[256];
   ArrayInitialize(state,0);
   GetKeyboardState(state);

   // Refresh modifier states because the MQL event callback can lag the
   // thread's keyboard-state snapshot.
   if(GetAsyncKeyState(16)<0) state[16]=128; // Shift
   if(GetAsyncKeyState(17)<0) state[17]=128; // Ctrl
   if(GetAsyncKeyState(18)<0) state[18]=128; // Alt

   // HAMI10j: the old calls took the keyboard layout handle (HKL) as a 64-bit
   // `long`. In a 32-bit MT4 an HKL is 4 bytes, so the call corrupted the stack
   // ("stack damaged, check DLL function call", RG_GUI.mqh line of
   // MapVirtualKeyExW) and the EA stopped on the first typed character.
   // MapVirtualKeyW / ToUnicode have NO pointer-sized parameter and use the
   // layout of the current thread, so they are correct in 32- and 64-bit MT4.
   uint scan=MapVirtualKeyW((uint)key,0);
   ushort outChars[8];
   ArrayInitialize(outChars,0);
   // wFlags=4: do not change the keyboard state (dead keys).
   int count=0;

   // The EA thread keeps the layout it had when it started, so a language switch
   // made inside MT4 was ignored (Persian only worked after leaving MT4 once).
   // Use the layout of the foreground window instead.
   uint fgPid=0;
   uint fgThread=GetWindowThreadProcessId(GetForegroundWindow(),fgPid);
   int hkl=(fgThread>0 ? GetKeyboardLayout(fgThread) : 0);
   if(hkl!=0)
      count=ToUnicodeEx((uint)key,scan,state,outChars,8,4,hkl);

   if(count<=0)
      count=ToUnicode((uint)key,scan,state,outChars,8,4);
   if(count>0 && outChars[0]>=32 && outChars[0]!=127)
   {
      // HAMI10s: the old code did `StringSetChar(result,0,..)`; in MQL4 that
      // function RETURNS the changed string and leaves its argument untouched,
      // so every typed character became a space (Excel cell = N spaces).
      return(ShortToString(outChars[0]));
   }

   // Keep the known-safe ASCII path as a fallback.
   return(RG_GUI_JournalKeyChar(key));
}

bool RG_GUI_HandleJournalReportKeyDown(long key)
{
   if(!g_RG_GUI_JournalReportEditFocused || g_RG_GUI_JournalReportEditField<=0) return(false);
   int k=(int)key;
   string value=(g_RG_GUI_JournalReportEditField==1 ? g_RG_GUI_JournalReportFrom : g_RG_GUI_JournalReportTo);
   if(k==13 || k==27) { g_RG_GUI_JournalReportEditFocused=false; return(true); }
   if(k==8) { int n=StringLen(value); if(n<=1) value=""; else value=StringSubstr(value,0,n-1); }
   else if(k==46) value="";
   else if(k>=48 && k<=57) { if(StringLen(value)<10) value+=CharToString((uchar)k); }
   else if(k==190 || k==110) { if(StringLen(value)<10) value+="."; }
   else return(true);
   if(g_RG_GUI_JournalReportEditField==1) { g_RG_GUI_JournalReportFrom=value; if(ObjectFind(0,RG_GUI_JV_REPORT_FROM)>=0) ObjectSetString(0,RG_GUI_JV_REPORT_FROM,OBJPROP_TEXT,value); }
   else { g_RG_GUI_JournalReportTo=value; if(ObjectFind(0,RG_GUI_JV_REPORT_TO)>=0) ObjectSetString(0,RG_GUI_JV_REPORT_TO,OBJPROP_TEXT,value); }
   ChartRedraw(); return(true);
}

bool RG_GUI_HandleJournalKeyDown(long key,string flags)
{
   if(g_RG_GUI_JournalEditType<0 || !g_RG_GUI_JournalEditFocused)
      return(false);

   int k=(int)key;

   // Enter commits through the same OK path used by the mouse button.
   if(k==13)
      return(true);

   // Escape is intentionally left to the dialog CANCEL button; do not discard
   // text just because the chart receives an ESC key.
   if(k==27)
      return(true);

   if(k==8) // Backspace
   {
      int n=StringLen(g_RG_GUI_JournalEditBuffer);
      if(n==1) g_RG_GUI_JournalEditBuffer=""; else if(n>1) g_RG_GUI_JournalEditBuffer=StringSubstr(g_RG_GUI_JournalEditBuffer,0,n-1);
      RG_GUI_JournalSetEditText(g_RG_GUI_JournalEditBuffer);
      return(true);
   }

   if(k==46) // Delete acts as clear in the simple journal editor.
   {
      g_RG_GUI_JournalEditBuffer="";
      RG_GUI_JournalSetEditText("");
      return(true);
   }

   string ch=RG_GUI_JournalKeyChar(k);
   if(ch=="") return(false);

   if(g_RG_GUI_JournalEditReplaceFirst)
   {
      g_RG_GUI_JournalEditBuffer="";
      g_RG_GUI_JournalEditReplaceFirst=false;
   }
   if(StringLen(g_RG_GUI_JournalEditBuffer)<80)
      g_RG_GUI_JournalEditBuffer+=ch;
   RG_GUI_JournalSetEditText(g_RG_GUI_JournalEditBuffer);
   return(true);
}

void RG_GUI_CreateJournalRenameDialog()
{
   if(g_RG_GUI_JournalEditType<0) return;
   int cw=(int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS,0), ch=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,0);
   int w=RG_GUI_S(340), h=RG_GUI_S(104); if(w>cw-RG_GUI_S(20)) w=cw-RG_GUI_S(20);
   int x=(cw-w)/2, y=(ch-h)/2;
   RG_GUI_CreateRect(RG_GUI_JV_CFG,x,y,w,h,RG_GUI_BG,RG_GUI_BORDER,RG_GUI_Z_PANEL+700);
   string title=(g_RG_GUI_JournalEditType==0?"EDIT CONDITION":(g_RG_GUI_JournalEditType==1?"EDIT PATTERN":"EDIT TRIGGER"));
   if(g_RG_GUI_JournalEditIndex<0) title=(g_RG_GUI_JournalEditType==0?"NEW CONDITION":(g_RG_GUI_JournalEditType==1?"NEW PATTERN":"NEW TRIGGER"));
   RG_GUI_CreateText(RG_GUI_JV_CFG+"_T",title,x+RG_GUI_S(10),y+RG_GUI_S(8),RG_GUI_YELLOW,RG_GUI_FS(10),RG_GUI_Z_TEXT+710);
   string val="";
   if(g_RG_GUI_JournalEditIndex>=0)
   {
      if(g_RG_GUI_JournalEditType==0 && g_RG_GUI_JournalEditIndex<g_RG_JournalConditionCount) val=g_RG_JournalConditions[g_RG_GUI_JournalEditIndex].name;
      if(g_RG_GUI_JournalEditType==1 && g_RG_GUI_JournalEditIndex<g_RG_JournalPatternCount) val=g_RG_JournalPatterns[g_RG_GUI_JournalEditIndex].name;
      if(g_RG_GUI_JournalEditType==2 && g_RG_GUI_JournalEditIndex<g_RG_JournalTriggerCount) val=g_RG_JournalTriggers[g_RG_GUI_JournalEditIndex].name;
   }
   if(val=="") val=(g_RG_GUI_JournalEditType==0?"New Condition":(g_RG_GUI_JournalEditType==1?"New Pattern":"New Trigger"));
   g_RG_GUI_JournalEditBuffer=val;
   g_RG_GUI_JournalEditFocused=true;
   g_RG_GUI_JournalEditReplaceFirst=(g_RG_GUI_JournalEditIndex<0);
   RG_GUI_JV_EditField(RG_GUI_JV_NAMEEDIT,val,x+RG_GUI_S(10),y+RG_GUI_S(33),w-RG_GUI_S(20),RG_GUI_S(25),RG_GUI_FS(9));
   RG_GUI_CreateButton(RG_GUI_JV_CLEAR,"CLEAR",x+RG_GUI_S(10),y+h-RG_GUI_S(30),RG_GUI_S(58),RG_GUI_S(22),RG_GUI_HEADER_BG,RG_GUI_TEXT,RG_GUI_Z_BUTTON+910);
   RG_GUI_CreateButton(RG_GUI_JV_OK,"OK",x+w-RG_GUI_S(132),y+h-RG_GUI_S(30),RG_GUI_S(58),RG_GUI_S(22),RG_GUI_GREEN,RG_GUI_TEXT,RG_GUI_Z_BUTTON+910);
   RG_GUI_CreateButton(RG_GUI_JV_CANCEL,"CANCEL",x+w-RG_GUI_S(68),y+h-RG_GUI_S(30),RG_GUI_S(58),RG_GUI_S(22),RG_GUI_HEADER_BG,RG_GUI_TEXT,RG_GUI_Z_BUTTON+910);
   // The field is a visual/custom-keyboard target. Do not give MT4 native edit focus;
   // native Backspace/Delete can otherwise propagate into chart/object handling.
   ObjectSetInteger(0,RG_GUI_JV_NAMEEDIT,OBJPROP_SELECTED,false);
   ObjectSetInteger(0,RG_GUI_JV_NAMEEDIT,OBJPROP_SELECTABLE,false);
   // Prevent the terminal's default Backspace/Delete object command while
   // the custom editor is active.
   RG_GUI_JournalProtectChartObjects();
   g_RG_GUI_JournalEditFocused=true;
}

void RG_GUI_CreateJournalSettings(int x,int y,int w,int h)
{
   RG_GUI_CreateJournalRenameDialog();
}

// ENTRY CHECKLIST: AUTO-HIDE
// The checklist rests as a slim bar in the bottom-left corner of the chart
// and opens only while the mouse is over it. "PIN OPEN" keeps it open.
bool g_RG_JVHoverOpen=false;
uint g_RG_JVLastInsideTick=0;
int  g_RG_JVRectX=0;
int  g_RG_JVRectY=0;
int  g_RG_JVRectW=0;
int  g_RG_JVRectH=0;

bool RG_GUI_JournalChecklistPinned()
{
   return(GlobalVariableCheck("RG_JV_PINNED") && GlobalVariableGet("RG_JV_PINNED")>0.5);
}

void RG_GUI_JournalChecklistToggle()
{
   GlobalVariableSet("RG_JV_PINNED",(RG_GUI_JournalChecklistPinned() ? 0.0 : 1.0));
   g_RG_JVHoverOpen=false;
}

bool RG_GUI_JournalChecklistCollapsed()
{
   // g_RG_JournalForceOpen: a blocked SET keeps the checklist open until the
   // preview ends or the trade is opened.
   return(!RG_GUI_JournalChecklistPinned() && !g_RG_JVHoverOpen && !g_RG_JournalForceOpen);
}

void RG_GUI_JournalChecklistRebuild()
{
   RG_GUI_DeleteJournalRev2Objects();
   RG_GUI_CreateJournalPreviewPopup();
   ChartRedraw();
}

// Mouse over the checklist bar -> open; away from it -> close again.
void RG_GUI_JournalChecklistMouse(int x,int y)
{
   if(!RG_JournalPreviewIsOpen())
      return;

   if(RG_GUI_JournalChecklistPinned())
      return;

   bool inside=(x>=g_RG_JVRectX && x<=g_RG_JVRectX+g_RG_JVRectW &&
                y>=g_RG_JVRectY && y<=g_RG_JVRectY+g_RG_JVRectH);

   uint now=GetTickCount();

   if(inside)
   {
      g_RG_JVLastInsideTick=now;

      if(!g_RG_JVHoverOpen)
      {
         g_RG_JVHoverOpen=true;
         RG_GUI_JournalChecklistRebuild();
      }
   }
   else if(g_RG_JVHoverOpen && now-g_RG_JVLastInsideTick>600)
   {
      g_RG_JVHoverOpen=false;
      RG_GUI_JournalChecklistRebuild();
   }
}

// Timer fallback: the mouse may stop moving outside the open checklist.
void RG_GUI_JournalChecklistTimer()
{
   if(!g_RG_JVHoverOpen || RG_GUI_JournalChecklistPinned())
      return;

   if(!RG_JournalPreviewIsOpen())
   {
      g_RG_JVHoverOpen=false;
      return;
   }

   if(GetTickCount()-g_RG_JVLastInsideTick>900)
   {
      g_RG_JVHoverOpen=false;
      RG_GUI_JournalChecklistRebuild();
   }
}

void RG_GUI_CreateJournalPreviewPopup()
{
   if(!RG_JournalPreviewIsOpen()) return;

   int cw=(int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS,0);
   // Subwindow 0 is the main price-chart window. Its pixel height ends at
   // the divider immediately above the indicator subwindows. Using the
   // whole-chart height would incorrectly place the checklist below them.
   int mainChartH=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,0);
   if(cw<=0 || mainChartH<=0) return;

   // Anchor the checklist to the bottom edge of the main chart window.
   // CHARTEVENT_CHART_CHANGE rebuilds it when indicator subwindows are resized.
   int outerX=RG_GUI_S(4);
   int outerW=cw-RG_GUI_S(8);
   if(outerW<RG_GUI_S(420)) outerW=cw-RG_GUI_S(2);

   int rowsP=(g_RG_JournalPatternCount+2)/3;
   int rowsT=(g_RG_JournalTriggerCount+2)/3;
   int rowsC=(g_RG_JournalConditionCount+2)/3;
   int rowsTF=3;
   int rows=rowsP;
   if(rowsT>rows) rows=rowsT;
   if(rowsC>rows) rows=rowsC;
   if(rows<rowsTF) rows=rowsTF;
   if(rows>6) rows=6;

   int btnH=RG_GUI_S(17);
   int rowGap=RG_GUI_S(3);
   int headH=RG_GUI_S(17);
   int titleH=RG_GUI_S(20);
   int bottomPad=RG_GUI_S(5);
   int afterMode=(RG_JournalEntryMode()==1 && g_RG_JournalAfterEntryTicket>0);
   int footerH=(afterMode?RG_GUI_S(28):0);
   int h=titleH+headH+rows*(btnH+rowGap)+bottomPad+footerH;
   if(h<RG_GUI_S(100)) h=RG_GUI_S(100);

   // Collapsed: a slim bar in the bottom-left corner (auto-hide).
   bool collapsed=RG_GUI_JournalChecklistCollapsed();

   if(collapsed)
   {
      h=titleH+bottomPad+RG_GUI_S(2);
      outerW=(afterMode ? RG_GUI_S(660) : RG_GUI_S(400));

      if(outerW>cw-RG_GUI_S(8))
         outerW=cw-RG_GUI_S(8);
   }

   int x=outerX;
   int y=mainChartH-h;
   if(y<RG_GUI_S(2)) y=RG_GUI_S(2);

   // Remembered for the hover test.
   g_RG_JVRectX=x;
   g_RG_JVRectY=y;
   g_RG_JVRectW=outerW;
   g_RG_JVRectH=h;

   RG_GUI_CreateRect(RG_GUI_JV_POPUP,x,y,outerW,h,RG_GUI_BG,RG_GUI_BORDER,RG_GUI_Z_PANEL+500);
   ObjectSetInteger(0,RG_GUI_JV_POPUP,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,RG_GUI_JV_POPUP,OBJPROP_HIDDEN,true);

   RG_GUI_CreateText(RG_GUI_JV_POPUP+"_T",afterMode?"AFTER-ENTRY JOURNAL  #"+IntegerToString(g_RG_JournalAfterEntryTicket):"ENTRY JOURNAL CHECKLIST",x+RG_GUI_S(8),y+RG_GUI_S(4),RG_GUI_YELLOW,RG_GUI_FS(9),RG_GUI_Z_TEXT+510);

   // Collapse / expand button
   int collW=RG_GUI_S(96);
   RG_GUI_CreateButton(RG_GUI_JV_PREFIX+"COLL",(RG_GUI_JournalChecklistPinned()?"AUTO-HIDE":"PIN OPEN"),x+outerW-collW-RG_GUI_S(8),y+RG_GUI_S(1),collW,RG_GUI_S(18),RG_GUI_HEADER_BG,RG_GUI_TEXT,RG_GUI_Z_BUTTON+530);
   ObjectSetInteger(0,RG_GUI_JV_PREFIX+"COLL",OBJPROP_FONTSIZE,RG_GUI_FS(7));

   if(collapsed)
   {
      // After-entry journal must stay saveable from the slim bar.
      if(afterMode)
      {
         int cfw=RG_GUI_S(82);
         int cfx=x+outerW-collW-RG_GUI_S(16)-cfw*2-RG_GUI_S(8);
         RG_GUI_CreateButton(RG_GUI_JV_AFTER_SKIP,"SKIP",cfx,y+RG_GUI_S(1),cfw,RG_GUI_S(18),RG_GUI_HEADER_BG,RG_GUI_TEXT,RG_GUI_Z_BUTTON+530);
         RG_GUI_CreateButton(RG_GUI_JV_AFTER_SAVE,"SAVE JOURNAL",cfx+cfw+RG_GUI_S(8),y+RG_GUI_S(1),cfw,RG_GUI_S(18),RG_GUI_GREEN,RG_GUI_TEXT,RG_GUI_Z_BUTTON+530);
         ObjectSetInteger(0,RG_GUI_JV_AFTER_SAVE,OBJPROP_FONTSIZE,RG_GUI_FS(6));
         ObjectSetInteger(0,RG_GUI_JV_AFTER_SKIP,OBJPROP_FONTSIZE,RG_GUI_FS(6));
      }
      else
      {
         ObjectDelete(0,RG_GUI_JV_AFTER_SAVE);
         ObjectDelete(0,RG_GUI_JV_AFTER_SKIP);
      }

      return;
   }

   int inner=x+RG_GUI_S(8);
   int avail=outerW-RG_GUI_S(16);
   int gap=RG_GUI_S(5);
   int colW=(avail-gap*3)/4;
   if(colW<RG_GUI_S(60)) colW=RG_GUI_S(60);

   int headY=y+titleH;
   int listY=headY+headH;
   int colX[4];
   colX[0]=inner;
   colX[1]=inner+colW+gap;
   colX[2]=inner+(colW+gap)*2;
   colX[3]=inner+(colW+gap)*3;

   RG_GUI_CreateText(RG_GUI_JV_PREFIX+"PH","PATTERN",colX[0],headY+RG_GUI_S(1),RG_GUI_CYAN,RG_GUI_FS(7),RG_GUI_Z_TEXT+510);
   RG_GUI_CreateText(RG_GUI_JV_PREFIX+"TH","TRIGGER",colX[1],headY+RG_GUI_S(1),RG_GUI_CYAN,RG_GUI_FS(7),RG_GUI_Z_TEXT+510);
   RG_GUI_CreateText(RG_GUI_JV_PREFIX+"CH","CONDITIONS",colX[2],headY+RG_GUI_S(1),RG_GUI_CYAN,RG_GUI_FS(7),RG_GUI_Z_TEXT+510);
   RG_GUI_CreateText(RG_GUI_JV_PREFIX+"FH","TIMEFRAME",colX[3],headY+RG_GUI_S(1),RG_GUI_CYAN,RG_GUI_FS(7),RG_GUI_Z_TEXT+510);

   // Three compact buttons per column per row. No page buttons are used;
   // this keeps selection fast and prevents the old P-/T-/C+ controls from
   // stealing space. Up to 18 user-defined items are visible at once.
   int itemW=(colW-RG_GUI_S(6))/3;
   if(itemW<RG_GUI_S(36)) itemW=RG_GUI_S(36);
   int tfW=(colW-RG_GUI_S(6))/3;
   int tfOrder[9]={PERIOD_M1,PERIOD_M5,PERIOD_M15,PERIOD_M30,PERIOD_H1,PERIOD_H4,PERIOD_D1,PERIOD_W1,PERIOD_MN1};

   for(int i=0;i<RG_JOURNAL_MAX_ITEMS;i++)
   {
      ObjectDelete(0,RG_GUI_JV_Pat(i));
      ObjectDelete(0,RG_GUI_JV_Trg(i));
      ObjectDelete(0,RG_GUI_JV_Cond(i));
   }
   for(int i=0;i<9;i++) ObjectDelete(0,RG_GUI_JV_TFItem(i));
   ObjectDelete(0,RG_GUI_JV_PPREV); ObjectDelete(0,RG_GUI_JV_PNEXT);
   ObjectDelete(0,RG_GUI_JV_TPREV); ObjectDelete(0,RG_GUI_JV_TNEXT);
   ObjectDelete(0,RG_GUI_JV_CPREV); ObjectDelete(0,RG_GUI_JV_CNEXT);

   int maxVisible=18;
   int showP=g_RG_JournalPatternCount; if(showP>maxVisible) showP=maxVisible;
   int showT=g_RG_JournalTriggerCount; if(showT>maxVisible) showT=maxVisible;
   int showC=g_RG_JournalConditionCount; if(showC>maxVisible) showC=maxVisible;

   for(int i=0;i<showP;i++)
   {
      int rr=i/3, cc=i%3;
      int bx=colX[0]+cc*(itemW+RG_GUI_S(3));
      int by=listY+rr*(btnH+rowGap);
      RG_GUI_CreateButton(RG_GUI_JV_Pat(i),(g_RG_JournalPreviewPatterns[i]?"[X] ":"[ ] ")+g_RG_JournalPatterns[i].name,bx,by,itemW,btnH,g_RG_JournalPreviewPatterns[i]?RG_GUI_GREEN:RG_GUI_HEADER_BG,g_RG_JournalPreviewPatterns[i]?RG_GUI_TEXT:RG_GUI_TEXT,RG_GUI_Z_BUTTON+520);
   }
   for(int i=0;i<showT;i++)
   {
      int rr=i/3, cc=i%3;
      int bx=colX[1]+cc*(itemW+RG_GUI_S(3));
      int by=listY+rr*(btnH+rowGap);
      RG_GUI_CreateButton(RG_GUI_JV_Trg(i),(g_RG_JournalPreviewTriggers[i]?"[X] ":"[ ] ")+g_RG_JournalTriggers[i].name,bx,by,itemW,btnH,g_RG_JournalPreviewTriggers[i]?RG_GUI_GREEN:RG_GUI_HEADER_BG,g_RG_JournalPreviewTriggers[i]?RG_GUI_TEXT:RG_GUI_TEXT,RG_GUI_Z_BUTTON+520);
   }
   for(int i=0;i<showC;i++)
   {
      int rr=i/3, cc=i%3;
      int bx=colX[2]+cc*(itemW+RG_GUI_S(3));
      int by=listY+rr*(btnH+rowGap);
      RG_GUI_CreateButton(RG_GUI_JV_Cond(i),(g_RG_JournalPreviewConditions[i]?"[X] ":"[ ] ")+g_RG_JournalConditions[i].name,bx,by,itemW,btnH,g_RG_JournalPreviewConditions[i]?RG_GUI_GREEN:RG_GUI_HEADER_BG,g_RG_JournalPreviewConditions[i]?RG_GUI_TEXT:RG_GUI_TEXT,RG_GUI_Z_BUTTON+520);
   }

   for(int i=0;i<9;i++)
   {
      int rr=i/3, cc=i%3;
      int tx=colX[3]+cc*(tfW+RG_GUI_S(3));
      int ty=listY+rr*(btnH+rowGap);
      RG_GUI_CreateButton(RG_GUI_JV_TFItem(i),(g_RG_JournalPreviewTFs[i]?"[X] ":"[ ] ")+RG_JournalTFName(tfOrder[i]),tx,ty,tfW,btnH,g_RG_JournalPreviewTFs[i]?RG_GUI_GREEN:RG_GUI_HEADER_BG,g_RG_JournalPreviewTFs[i]?RG_GUI_TEXT:RG_GUI_TEXT,RG_GUI_Z_BUTTON+520);
   }

   if(g_RG_JournalPatternCount>maxVisible || g_RG_JournalTriggerCount>maxVisible || g_RG_JournalConditionCount>maxVisible)
   {
      RG_GUI_CreateText(RG_GUI_JV_PREFIX+"LIMIT","+ items beyond visible area are stored and will be included in the Journal snapshot.",colX[0],y+h-RG_GUI_S(13),RG_GUI_MUTED,RG_GUI_FS(6),RG_GUI_Z_TEXT+510);
   }
   else ObjectDelete(0,RG_GUI_JV_PREFIX+"LIMIT");
   if(afterMode)
   {
      int fy=y+h-RG_GUI_S(25);
      int fw=RG_GUI_S(82);
      RG_GUI_CreateButton(RG_GUI_JV_AFTER_SKIP,"SKIP",x+outerW-fw*2-RG_GUI_S(18),fy,fw,RG_GUI_S(21),RG_GUI_HEADER_BG,RG_GUI_TEXT,RG_GUI_Z_BUTTON+530);
      RG_GUI_CreateButton(RG_GUI_JV_AFTER_SAVE,"SAVE JOURNAL",x+outerW-fw-RG_GUI_S(10),fy,fw,RG_GUI_S(21),RG_GUI_GREEN,RG_GUI_TEXT,RG_GUI_Z_BUTTON+530);
      ObjectSetInteger(0,RG_GUI_JV_AFTER_SAVE,OBJPROP_FONTSIZE,RG_GUI_FS(6));
      ObjectSetInteger(0,RG_GUI_JV_AFTER_SKIP,OBJPROP_FONTSIZE,RG_GUI_FS(6));
   }
   else { ObjectDelete(0,RG_GUI_JV_AFTER_SAVE); ObjectDelete(0,RG_GUI_JV_AFTER_SKIP); }
}

void RG_GUI_RefreshJournalPreviewState()
{
   if(!RG_JournalPreviewIsOpen()) return;
   int tfOrder[9]={PERIOD_M1,PERIOD_M5,PERIOD_M15,PERIOD_M30,PERIOD_H1,PERIOD_H4,PERIOD_D1,PERIOD_W1,PERIOD_MN1};
   int maxVisible=18;
   int showP=g_RG_JournalPatternCount; if(showP>maxVisible) showP=maxVisible;
   int showT=g_RG_JournalTriggerCount; if(showT>maxVisible) showT=maxVisible;
   int showC=g_RG_JournalConditionCount; if(showC>maxVisible) showC=maxVisible;
   for(int i=0;i<showP;i++) if(ObjectFind(0,RG_GUI_JV_Pat(i))>=0){ObjectSetString(0,RG_GUI_JV_Pat(i),OBJPROP_TEXT,(g_RG_JournalPreviewPatterns[i]?"[X] ":"[ ] ")+g_RG_JournalPatterns[i].name);ObjectSetInteger(0,RG_GUI_JV_Pat(i),OBJPROP_BGCOLOR,g_RG_JournalPreviewPatterns[i]?RG_GUI_GREEN:RG_GUI_HEADER_BG);ObjectSetInteger(0,RG_GUI_JV_Pat(i),OBJPROP_COLOR,g_RG_JournalPreviewPatterns[i]?RG_GUI_TEXT:RG_GUI_TEXT);}
   for(int i=0;i<showT;i++) if(ObjectFind(0,RG_GUI_JV_Trg(i))>=0){ObjectSetString(0,RG_GUI_JV_Trg(i),OBJPROP_TEXT,(g_RG_JournalPreviewTriggers[i]?"[X] ":"[ ] ")+g_RG_JournalTriggers[i].name);ObjectSetInteger(0,RG_GUI_JV_Trg(i),OBJPROP_BGCOLOR,g_RG_JournalPreviewTriggers[i]?RG_GUI_GREEN:RG_GUI_HEADER_BG);ObjectSetInteger(0,RG_GUI_JV_Trg(i),OBJPROP_COLOR,g_RG_JournalPreviewTriggers[i]?RG_GUI_TEXT:RG_GUI_TEXT);}
   for(int i=0;i<showC;i++) if(ObjectFind(0,RG_GUI_JV_Cond(i))>=0){ObjectSetString(0,RG_GUI_JV_Cond(i),OBJPROP_TEXT,(g_RG_JournalPreviewConditions[i]?"[X] ":"[ ] ")+g_RG_JournalConditions[i].name);ObjectSetInteger(0,RG_GUI_JV_Cond(i),OBJPROP_BGCOLOR,g_RG_JournalPreviewConditions[i]?RG_GUI_GREEN:RG_GUI_HEADER_BG);ObjectSetInteger(0,RG_GUI_JV_Cond(i),OBJPROP_COLOR,g_RG_JournalPreviewConditions[i]?RG_GUI_TEXT:RG_GUI_TEXT);}
   for(int i=0;i<9;i++) if(ObjectFind(0,RG_GUI_JV_TFItem(i))>=0){ObjectSetString(0,RG_GUI_JV_TFItem(i),OBJPROP_TEXT,(g_RG_JournalPreviewTFs[i]?"[X] ":"[ ] ")+RG_JournalTFName(tfOrder[i]));ObjectSetInteger(0,RG_GUI_JV_TFItem(i),OBJPROP_BGCOLOR,g_RG_JournalPreviewTFs[i]?RG_GUI_GREEN:RG_GUI_HEADER_BG);ObjectSetInteger(0,RG_GUI_JV_TFItem(i),OBJPROP_COLOR,g_RG_JournalPreviewTFs[i]?RG_GUI_TEXT:RG_GUI_TEXT);}
}


//====================================================
// TRADE DESCRIPTION editor (HAMI10n)
//
// HAMI10m log: "description saved chars=0" although text was visible in the box.
// Cause: a native OBJ_EDIT takes the keyboard itself when clicked, so the text
// was typed INTO MT4's edit control (small native length limit, noise) and
// CHARTEVENT_KEYDOWN never filled our buffer. There is NO native edit any more:
// the box is a rectangle (click target) + a few OBJ_LABEL lines. The text lives
// only in g_RG_GUI_JournalDescriptionBuffer (max RG_GUI_DESCRIPTION_MAX),
// word-wrapped, the last lines always visible. No GDI text measuring.
//====================================================
#define RG_GUI_DESC_LINE_CAP 14

string RG_GUI_DescLineName(int i)
{
   return(RG_GUI_JV_DESC_EDIT+"_L"+IntegerToString(i));
}

// Word-wrap into lines of at most maxChars characters. "\n" = hard line break.
int RG_GUI_DescWrap(string text,int maxChars,string &out[])
{
   ArrayResize(out,0);
   if(maxChars<4) maxChars=4;
   int n=StringLen(text);
   string cur="";
   int lastSpace=-1;
   int cnt=0;

   for(int i=0;i<n;i++)
   {
      int code=StringGetCharacter(text,i);
      if(code==13)
         continue;

      if(code==10)
      {
         ArrayResize(out,cnt+1);
         out[cnt]=cur;
         cnt++;
         cur="";
         lastSpace=-1;
         continue;
      }

      string c=StringSubstr(text,i,1);

      if(StringLen(cur)>=maxChars)
      {
         ArrayResize(out,cnt+1);
         if(code!=32 && lastSpace>0)
         {
            out[cnt]=StringSubstr(cur,0,lastSpace);
            cur=StringSubstr(cur,lastSpace+1)+c;
         }
         else
         {
            out[cnt]=cur;
            cur=(code==32 ? "" : c);
         }
         cnt++;

         lastSpace=-1;
         for(int k=StringLen(cur)-1;k>=0;k--)
         {
            if(StringGetCharacter(cur,k)==32)
            {
               lastSpace=k;
               break;
            }
         }
         continue;
      }

      cur+=c;
      if(code==32)
         lastSpace=StringLen(cur)-1;
   }

   ArrayResize(out,cnt+1);
   out[cnt]=cur;
   cnt++;
   return(cnt);
}

// Redraw the description from g_RG_GUI_JournalDescriptionBuffer. Called after
// every key; it only changes properties of existing labels.
void RG_GUI_JournalDescriptionRender()
{
   string en=RG_GUI_JV_DESC_EDIT;
   if(ObjectFind(0,en)<0)
      return;

   int ex=(int)ObjectGetInteger(0,en,OBJPROP_XDISTANCE);
   int ey=(int)ObjectGetInteger(0,en,OBJPROP_YDISTANCE);
   int ew=(int)ObjectGetInteger(0,en,OBJPROP_XSIZE);
   int eh=(int)ObjectGetInteger(0,en,OBJPROP_YSIZE);

   int fs=RG_GUI_FS(18);
   int padX=RG_GUI_S(8);
   int padY=RG_GUI_S(6);
   int lineH=RG_GUI_S(36);

   int maxLines=(eh-2*padY)/lineH;
   if(maxLines<1) maxLines=1;
   if(maxLines>RG_GUI_DESC_LINE_CAP) maxLines=RG_GUI_DESC_LINE_CAP;

   // Approximate character width (pixels) of Tahoma at this size; a little
   // generous so a line never runs over the frame.
   double disp=g_RG_GUI_DisplayScale;
   if(disp<=0.0) disp=1.0;
   double charW=fs*disp*0.70;
   int maxChars=(int)((ew-2*padX-RG_GUI_S(10))/charW);

   string lines[];
   int total=RG_GUI_DescWrap(g_RG_GUI_JournalDescriptionBuffer,maxChars,lines);
   int first=total-maxLines;
   if(first<0) first=0;

   bool focused=g_RG_GUI_JournalDescriptionEditFocused;
   bool empty=(StringLen(g_RG_GUI_JournalDescriptionBuffer)==0);

   color frame=(focused ? RG_GUI_YELLOW : RG_GUI_BORDER);
   ObjectSetInteger(0,en,OBJPROP_BORDER_COLOR,frame);
   ObjectSetInteger(0,en,OBJPROP_COLOR,frame);

   for(int i=0;i<RG_GUI_DESC_LINE_CAP;i++)
   {
      string ln=RG_GUI_DescLineName(i);

      if(i>=maxLines)
      {
         if(ObjectFind(0,ln)>=0)
            ObjectDelete(0,ln);
         continue;
      }

      int li=first+i;
      string t="";
      color tc=clrWhite;

      if(li<total)
         t=lines[li];

      if(empty && i==0 && !focused)
      {
         t="Click here and type your note...";
         tc=RG_GUI_MUTED;
      }

      if(focused && li==total-1)
         t+="|";

      if(t=="")
         t=" ";

      // Same helper and font as every other panel text (known to be visible);
      // re-created per call, at most ~9 small labels per key press.
      if(tc==clrWhite)
         tc=RG_GUI_TEXT;
      RG_GUI_CreateText(ln,t,ex+padX,ey+padY+i*lineH,tc,fs,RG_GUI_Z_TEXT+1320);
      ObjectSetInteger(0,ln,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,ln,OBJPROP_SELECTED,false);
   }

   // Counter in the info line under the title.
   string info=RG_GUI_JV_DESC_T+"_I";
   if(ObjectFind(0,info)>=0)
   {
      string it="Ticket #"+IntegerToString(g_RG_GUI_JournalDescriptionTicket)+"  |  "+
                IntegerToString(StringLen(g_RG_GUI_JournalDescriptionBuffer))+" / "+
                IntegerToString(RG_GUI_DESCRIPTION_MAX)+" characters";
      if(ObjectGetString(0,info,OBJPROP_TEXT)!=it)
         ObjectSetString(0,info,OBJPROP_TEXT,it);
   }
}

void RG_GUI_DeleteJournalDescriptionPanel()
{
   // Restore normal chart keyboard handling and chart-object selection state.
   ChartSetInteger(0,CHART_KEYBOARD_CONTROL,g_RG_GUI_JournalDescriptionPrevKeyboardControl);
   RG_GUI_JournalRestoreChartObjects();
   ObjectDelete(0,RG_GUI_JV_DESC);
   ObjectDelete(0,RG_GUI_JV_DESC_T);
   ObjectDelete(0,RG_GUI_JV_DESC_EDIT);
   for(int dli=0;dli<RG_GUI_DESC_LINE_CAP;dli++)
      ObjectDelete(0,RG_GUI_DescLineName(dli));
   ObjectDelete(0,RG_GUI_JV_DESC_SAVE);
   ObjectDelete(0,RG_GUI_JV_DESC_SKIP);
   g_RG_GUI_JournalDescriptionOpen=false;
   g_RG_GUI_JournalDescriptionEditFocused=false;
   g_RG_GUI_JournalDescriptionTicket=-1;
   g_RG_GUI_JournalDescriptionBuffer="";
}

void RG_GUI_OpenJournalDescription(int ticket)
{
   if(ticket<=0 || !RG_JournalEnabled()) return;
   g_RG_GUI_JournalDescriptionTicket=ticket;
   g_RG_GUI_JournalDescriptionBuffer=RG_JournalGetDescription(ticket);
   g_RG_GUI_JournalDescriptionOpen=true;
   g_RG_GUI_JournalDescriptionEditFocused=false;
   g_RG_GUI_JournalDescriptionPrevKeyboardControl=(bool)ChartGetInteger(0,CHART_KEYBOARD_CONTROL);
   ChartSetInteger(0,CHART_KEYBOARD_CONTROL,true);
   g_RG_GUI_JournalEditType=-1;
   g_RG_GUI_JournalEditFocused=false;
   g_RG_GUI_JournalEditReplaceFirst=false;
   RG_CreatePanel();
   RG_UpdateGUI();
   ChartRedraw();
}

void RG_GUI_CreateJournalDescriptionPanel()
{
   if(!g_RG_GUI_JournalDescriptionOpen || g_RG_GUI_JournalDescriptionTicket<=0) return;
   int cw=(int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS,0);
   int ch=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,0);
   int w=RG_GUI_S(560), h=RG_GUI_S(380);
   if(w>cw-RG_GUI_S(20)) w=cw-RG_GUI_S(20);
   if(h>ch-RG_GUI_S(20)) h=ch-RG_GUI_S(20);
   int x=(cw-w)/2, y=(ch-h)/2;
   int editH=h-RG_GUI_S(58)-RG_GUI_S(46);
   if(editH<RG_GUI_S(40)) editH=RG_GUI_S(40);
   if(ObjectFind(0,RG_GUI_JV_DESC)<0)
   {
      RG_GUI_CreateRect(RG_GUI_JV_DESC,x,y,w,h,RG_GUI_BG,RG_GUI_BORDER,RG_GUI_Z_PANEL+1300);
      RG_GUI_CreateText(RG_GUI_JV_DESC_T,"TRADE DESCRIPTION",x+RG_GUI_S(12),y+RG_GUI_S(10),RG_GUI_YELLOW,RG_GUI_FS(11),RG_GUI_Z_TEXT+1310);
      RG_GUI_CreateText(RG_GUI_JV_DESC_T+"_I","Ticket #"+IntegerToString(g_RG_GUI_JournalDescriptionTicket)+"  |  Add a note for this trade.",x+RG_GUI_S(12),y+RG_GUI_S(34),RG_GUI_MUTED,RG_GUI_FS(8),RG_GUI_Z_TEXT+1310);
      // HAMI10n: plain rectangle (no native OBJ_EDIT). Keyboard input is handled
      // by OnChartEvent; the text is drawn by RG_GUI_JournalDescriptionRender().
      RG_GUI_CreateRect(RG_GUI_JV_DESC_EDIT,x+RG_GUI_S(12),y+RG_GUI_S(58),w-RG_GUI_S(24),editH,RG_GUI_EDIT_BG,RG_GUI_BORDER,RG_GUI_Z_PANEL+1305);
      if(ObjectFind(0,RG_GUI_JV_DESC_EDIT)>=0)
      {
         ObjectSetInteger(0,RG_GUI_JV_DESC_EDIT,OBJPROP_SELECTABLE,false);
         ObjectSetInteger(0,RG_GUI_JV_DESC_EDIT,OBJPROP_SELECTED,false);
         ObjectSetInteger(0,RG_GUI_JV_DESC_EDIT,OBJPROP_ZORDER,RG_GUI_Z_PANEL+1305);
      }
      RG_GUI_JournalProtectChartObjects();
      RG_GUI_CreateButton(RG_GUI_JV_DESC_SAVE,"SAVE",x+w-RG_GUI_S(142),y+h-RG_GUI_S(32),RG_GUI_S(60),RG_GUI_S(22),RG_GUI_GREEN,RG_GUI_TEXT,RG_GUI_Z_BUTTON+1320);
      RG_GUI_CreateButton(RG_GUI_JV_DESC_SKIP,"SKIP",x+w-RG_GUI_S(74),y+h-RG_GUI_S(32),RG_GUI_S(60),RG_GUI_S(22),RG_GUI_HEADER_BG,RG_GUI_TEXT,RG_GUI_Z_BUTTON+1320);

      // Re-apply protection after SAVE/SKIP are created.
      RG_GUI_JournalProtectChartObjects();
      if(ObjectFind(0,RG_GUI_JV_DESC_EDIT)>=0)
      {
         ObjectSetInteger(0,RG_GUI_JV_DESC_EDIT,OBJPROP_SELECTABLE,false);
         ObjectSetInteger(0,RG_GUI_JV_DESC_EDIT,OBJPROP_SELECTED,false);
         ObjectSetInteger(0,RG_GUI_JV_DESC_EDIT,OBJPROP_ZORDER,RG_GUI_Z_PANEL+1305);
      }
      RG_GUI_JournalDescriptionRender();
   }
   else
   {
      ObjectSetInteger(0,RG_GUI_JV_DESC,OBJPROP_XDISTANCE,x);
      ObjectSetInteger(0,RG_GUI_JV_DESC,OBJPROP_YDISTANCE,y);
      ObjectSetInteger(0,RG_GUI_JV_DESC_EDIT,OBJPROP_XDISTANCE,x+RG_GUI_S(12));
      ObjectSetInteger(0,RG_GUI_JV_DESC_EDIT,OBJPROP_YDISTANCE,y+RG_GUI_S(58));
      RG_GUI_JournalDescriptionRender();
   }
}

void RG_GUI_CreateJournalReportPanel()
{
   if(!g_RG_GUI_JournalReportOpen) return;

   // J08: default report range matches the currently loaded MT4
   // Account History instead of silently limiting the report to 30 days.
   if(g_RG_GUI_JournalReportFrom=="")
   {
      datetime firstHistory=RG_JournalGetEarliestHistoryDate();
      if(firstHistory>0)
         g_RG_GUI_JournalReportFrom=TimeToString(firstHistory,TIME_DATE);
      else
         g_RG_GUI_JournalReportFrom=TimeToString(TimeCurrent(),TIME_DATE);
   }

   if(g_RG_GUI_JournalReportTo=="")
      g_RG_GUI_JournalReportTo=TimeToString(TimeCurrent(),TIME_DATE);

   int cw=(int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS,0);
   int ch=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,0);
   int w=RG_GUI_S(980), h=RG_GUI_S(650);
   if(w>cw-RG_GUI_S(10)) w=cw-RG_GUI_S(10);
   if(h>ch-RG_GUI_S(10)) h=ch-RG_GUI_S(10);
   int x=(cw-w)/2, y=(ch-h)/2;

   if(ObjectFind(0,RG_GUI_JV_REPORT_PANEL)<0)
   {
      RG_GUI_CreateRect(RG_GUI_JV_REPORT_PANEL,x,y,w,h,RG_GUI_BG,RG_GUI_BORDER,RG_GUI_Z_PANEL+1200);
      RG_GUI_CreateText(RG_GUI_JV_REPORT_PANEL+"_T","JOURNAL DATA",x+RG_GUI_S(12),y+RG_GUI_S(10),RG_GUI_YELLOW,RG_GUI_FS(11),RG_GUI_Z_TEXT+1210);
      RG_GUI_CreateButton(RG_GUI_JV_REPORT_GEN,"EXPORT EXCEL",x+RG_GUI_S(12),y+RG_GUI_S(42),RG_GUI_S(140),RG_GUI_S(26),RG_GUI_GREEN,RG_GUI_TEXT,65000);
      ObjectSetInteger(0,RG_GUI_JV_REPORT_GEN,OBJPROP_FONTSIZE,RG_GUI_FS(8));
      RG_GUI_CreateButton(RG_GUI_JV_REPORT_CLOSE,"CLOSE",x+w-RG_GUI_S(72),y+RG_GUI_S(10),RG_GUI_S(60),RG_GUI_S(22),RG_GUI_HEADER_BG,RG_GUI_TEXT,RG_GUI_Z_BUTTON+1220);
      RG_GUI_CreateText(RG_GUI_JV_REPORT_SUM,"",x+RG_GUI_S(170),y+RG_GUI_S(48),RG_GUI_TEXT,RG_GUI_FS(8),RG_GUI_Z_TEXT+1210);
      RG_GUI_CreateText(RG_GUI_JV_REPORT_SUM+"_LEG","SL: BE=entry  RF=risk free  TR=trailing  LP=profit locked  RD=risk reduced  RI=risk increased   |   EXIT: S&F=Set & Forget (TP/SL)  MANUAL=closed by hand",x+RG_GUI_S(12),y+RG_GUI_S(70),RG_GUI_MUTED,RG_GUI_FS(7),RG_GUI_Z_TEXT+1210);
   }

   datetime fd=StrToTime(g_RG_GUI_JournalReportFrom), td=StrToTime(g_RG_GUI_JournalReportTo);
   if(fd<=0) fd=TimeCurrent()-30*86400;
   if(td<=0) td=TimeCurrent();
   double P,A,f; int trades,wins; RG_JournalCalculatePAF(fd,td,P,A,f,trades,wins);
   ObjectSetString(0,RG_GUI_JV_REPORT_SUM,OBJPROP_TEXT,"TRADES: "+IntegerToString(trades)+"   P: "+DoubleToString(P*100.0,2)+"%   A: "+DoubleToString(A,3)+"   f: "+DoubleToString(f*100.0,2)+"%   "+RG_JournalSafeRiskText(f,trades));
   ObjectSetString(0,RG_GUI_JV_REPORT_SUM,OBJPROP_TOOLTIP,RG_JournalSafeRiskTip(f,trades));

   string heads[13]={"Ticket","Date","Time","Symbol","Type","TF","Pattern","Trigger","Condition","R/R","Volume","MGMT","Result"};
   int widths[13]={55,70,60,60,45,40,120,85,130,55,50,100,65};
   int totalW=0; for(int wi=0;wi<13;wi++) totalW+=RG_GUI_S(widths[wi]);
   int startX=x+w-RG_GUI_S(12)-totalW;
   if(startX<x+RG_GUI_S(8)) startX=x+RG_GUI_S(8);
   int headerY=y+RG_GUI_S(88), rowH=RG_GUI_S(23);

   // Remove any stale cells from a previous report instance before drawing
   // the current page. This prevents ghost columns/rows until timeframe change.
   for(int ci=0;ci<13;ci++)
   {
      ObjectDelete(0,RG_GUI_JV_REPORT_CELL(99,ci));
      ObjectDelete(0,RG_GUI_JV_REPORT_CELL(98,ci));
   }
   for(int ri=0;ri<20;ri++)
   {
      for(int ci=0;ci<13;ci++)
      {
         ObjectDelete(0,RG_GUI_JV_REPORT_ROW(ri)+"_"+IntegerToString(ci));
         ObjectDelete(0,RG_GUI_JV_REPORT_ROW(ri)+"_"+IntegerToString(ci)+"_T");
      }
   }

   int cursor=startX;
   for(int ci=0;ci<13;ci++)
   {
      int ww=RG_GUI_S(widths[ci]);
      RG_GUI_CreateRect(RG_GUI_JV_REPORT_CELL(99,ci),cursor,headerY,ww,rowH,RG_GUI_HEADER_BG,RG_GUI_BORDER,RG_GUI_Z_PANEL+1230);
      RG_GUI_CreateText(RG_GUI_JV_REPORT_CELL(98,ci),heads[ci],cursor+RG_GUI_S(3),headerY+RG_GUI_S(5),RG_GUI_CYAN,RG_GUI_FS(7),RG_GUI_Z_TEXT+1240);
      cursor+=ww;
   }

   RG_JournalRecord rows[]; int count=RG_JournalLoadClosedRecords(rows,fd,td);
   int maxPage=(count<=0?0:(count-1)/20); if(g_RG_GUI_JournalDataPage>maxPage)g_RG_GUI_JournalDataPage=maxPage;
   int first=g_RG_GUI_JournalDataPage*20;
   for(int ri=0;ri<20;ri++)
   {
      for(int ci=0;ci<13;ci++){ ObjectDelete(0,RG_GUI_JV_REPORT_CELL(ri,ci)); ObjectDelete(0,RG_GUI_JV_REPORT_ROW(ri)+"_"+IntegerToString(ci)); }
      int idx=first+ri; if(idx>=count) continue;
      string vals[13];
      vals[0]=IntegerToString(rows[idx].ticket); vals[1]=rows[idx].date; vals[2]=rows[idx].time; vals[3]=rows[idx].symbol; vals[4]=rows[idx].type; vals[5]=rows[idx].tf;
      vals[6]=rows[idx].pattern; vals[7]=rows[idx].trigger; vals[8]=rows[idx].conditions; vals[9]=rows[idx].rr; vals[10]=DoubleToString(rows[idx].lots,2);
      vals[11]="";
      if(rows[idx].partialEntry!="") vals[11]+="ENTRY x"+rows[idx].partialEntry;
      if(rows[idx].partialExit!="")
      {
         if(vals[11]!="") vals[11]+=" | ";
         vals[11]+=(rows[idx].partialExit=="MANUAL" ? "MANUAL" : "S&F");
      }
      if(rows[idx].slMove!="")
      {
         if(vals[11]!="") vals[11]+=" | ";
         vals[11]+="SL: "+rows[idx].slMove;
      }
      if(vals[11]=="") vals[11]="-";
      vals[12]=DoubleToString(rows[idx].net,2);
      cursor=startX; int yy=headerY+rowH*(ri+1);
      for(int ci=0;ci<13;ci++)
      {
         int ww=RG_GUI_S(widths[ci]);
         string bn=RG_GUI_JV_REPORT_ROW(ri)+"_"+IntegerToString(ci);
         RG_GUI_CreateRect(bn,cursor,yy,ww,rowH,RG_GUI_BG,RG_GUI_BORDER,RG_GUI_Z_PANEL+1230);
         RG_GUI_CreateText(bn+"_T",vals[ci],cursor+RG_GUI_S(3),yy+RG_GUI_S(5),ci==12?(rows[idx].net>=0?RG_GUI_GREEN:RG_GUI_RED):RG_GUI_TEXT,RG_GUI_FS(6),RG_GUI_Z_TEXT+1240);
         cursor+=ww;
      }
   }
   int navY=headerY+rowH*21+RG_GUI_S(5);
   RG_GUI_CreateButton(RG_GUI_JV_REPORT_PREV,"< PREV",x+RG_GUI_S(12),navY,RG_GUI_S(72),RG_GUI_S(24),RG_GUI_HEADER_BG,RG_GUI_TEXT,RG_GUI_Z_BUTTON+1240);
   RG_GUI_CreateButton(RG_GUI_JV_REPORT_NEXT,"NEXT >",x+RG_GUI_S(90),navY,RG_GUI_S(72),RG_GUI_S(24),RG_GUI_HEADER_BG,RG_GUI_TEXT,RG_GUI_Z_BUTTON+1240);
   RG_GUI_CreateText(RG_GUI_JV_REPORT_PANEL+"_PAGE","PAGE "+IntegerToString(g_RG_GUI_JournalDataPage+1)+" / "+IntegerToString(maxPage+1)+"   (20 RECORDS MAX)",x+RG_GUI_S(175),navY+RG_GUI_S(5),RG_GUI_MUTED,RG_GUI_FS(7),RG_GUI_Z_TEXT+1240);
}

void RG_GUI_CreateJournalTabPanel(int x,int top,int pw,int panelH)
{
   int inner=x+RG_GUI_S(10), innerW=pw-RG_GUI_S(20);
   RG_GUI_CreateRect(RG_PREFIX+"JOURNAL_BG",x+1,top,pw-2,panelH,RG_GUI_BG,RG_GUI_BORDER,RG_GUI_Z_PANEL+1);

   // Keep the title and ON/OFF control on separate, readable positions.
   RG_GUI_CreateText(RG_PREFIX+"JOURNAL_TITLE","TRADE JOURNAL",inner,top+RG_GUI_S(8),RG_GUI_YELLOW,RG_GUI_FS(11),RG_GUI_Z_TEXT+30);
   int onW=RG_GUI_S(108);
   int modeW=RG_GUI_S(122);
   RG_GUI_CreateButton(RG_GUI_JV_ON,RG_JournalEnabled()?"JOURNAL: ON":"JOURNAL: OFF",x+pw-onW-RG_GUI_S(10),top+RG_GUI_S(5),onW,RG_GUI_S(27),RG_JournalEnabled()?RG_GUI_GREEN:RG_GUI_HEADER_BG,RG_JournalEnabled()?RG_GUI_TEXT:RG_GUI_TEXT,RG_GUI_Z_BUTTON+200);
   ObjectSetInteger(0,RG_GUI_JV_ON,OBJPROP_FONTSIZE,RG_GUI_FS(7));
   RG_GUI_CreateButton(RG_GUI_JV_ENTRY_MODE,RG_JournalEntryMode()==0?"ENTRY: BEFORE":"ENTRY: AFTER",x+pw-onW-modeW-RG_GUI_S(16),top+RG_GUI_S(5),modeW,RG_GUI_S(27),RG_JournalEntryMode()==0?RG_GUI_HEADER_BG:RG_GUI_BLUE,RG_GUI_CYAN,RG_GUI_Z_BUTTON+201);
   ObjectSetInteger(0,RG_GUI_JV_ENTRY_MODE,OBJPROP_FONTSIZE,RG_GUI_FS(7));


   // Date range controls are available before opening JOURNAL DATA.
   if(g_RG_GUI_JournalReportFrom=="")
   {
      datetime firstHistory=RG_JournalGetEarliestHistoryDate();
      g_RG_GUI_JournalReportFrom=(firstHistory>0?TimeToString(firstHistory,TIME_DATE):TimeToString(TimeCurrent(),TIME_DATE));
   }
   if(g_RG_GUI_JournalReportTo=="") g_RG_GUI_JournalReportTo=TimeToString(TimeCurrent(),TIME_DATE);
   // Add breathing room between the date labels and editable date fields.
   RG_GUI_CreateText(RG_GUI_JV_FILTER_FROM_LABEL,"FROM",inner,top+RG_GUI_S(41),RG_GUI_MUTED,RG_GUI_FS(6),RG_GUI_Z_TEXT+30);
   RG_GUI_CreateText(RG_GUI_JV_FILTER_TO_LABEL,"TO",inner+RG_GUI_S(112),top+RG_GUI_S(41),RG_GUI_MUTED,RG_GUI_FS(6),RG_GUI_Z_TEXT+30);
   RG_GUI_JV_EditField(RG_GUI_JV_REPORT_FROM,g_RG_GUI_JournalReportFrom,inner,top+RG_GUI_S(56),RG_GUI_S(100),RG_GUI_S(26),RG_GUI_FS(7));
   RG_GUI_JV_EditField(RG_GUI_JV_REPORT_TO,g_RG_GUI_JournalReportTo,inner+RG_GUI_S(112),top+RG_GUI_S(56),RG_GUI_S(100),RG_GUI_S(26),RG_GUI_FS(7));
   // Date filters occupy their own full-width row; JOURNAL DATA is a separate action below.
   int dateBtnY=top+RG_GUI_S(88), dateBtnH=RG_GUI_S(27), dateGap=RG_GUI_S(4);
   int usableDateW=innerW-dateGap*3;
   int wToday=usableDateW*18/100, wWeek=usableDateW*25/100, wMonth=usableDateW*29/100;
   int wAll=usableDateW-wToday-wWeek-wMonth;
   int dateBtnX=inner;
   RG_GUI_CreateButton(RG_GUI_JV_REPORT_TODAY,"TODAY",dateBtnX,dateBtnY,wToday,dateBtnH,RG_GUI_HEADER_BG,RG_GUI_CYAN,RG_GUI_Z_BUTTON+520); dateBtnX+=wToday+dateGap;
   RG_GUI_CreateButton(RG_GUI_JV_REPORT_WEEK,"THIS WEEK",dateBtnX,dateBtnY,wWeek,dateBtnH,RG_GUI_HEADER_BG,RG_GUI_CYAN,RG_GUI_Z_BUTTON+520); dateBtnX+=wWeek+dateGap;
   RG_GUI_CreateButton(RG_GUI_JV_REPORT_MONTH,"THIS MONTH",dateBtnX,dateBtnY,wMonth,dateBtnH,RG_GUI_HEADER_BG,RG_GUI_CYAN,RG_GUI_Z_BUTTON+520); dateBtnX+=wMonth+dateGap;
   RG_GUI_CreateButton(RG_GUI_JV_REPORT_ALL,"ALL",dateBtnX,dateBtnY,wAll,dateBtnH,RG_GUI_HEADER_BG,RG_GUI_CYAN,RG_GUI_Z_BUTTON+520);
   int dataW=RG_GUI_S(150), dataY=dateBtnY+dateBtnH+RG_GUI_S(8);
   RG_GUI_CreateButton(RG_GUI_JV_REPORT,"JOURNAL DATA",inner,dataY,dataW,RG_GUI_S(27),RG_GUI_HEADER_BG,RG_GUI_CYAN,RG_GUI_Z_BUTTON+520);
   ObjectSetInteger(0,RG_GUI_JV_REPORT_TODAY,OBJPROP_FONTSIZE,RG_GUI_FS(6));
   ObjectSetInteger(0,RG_GUI_JV_REPORT_WEEK,OBJPROP_FONTSIZE,RG_GUI_FS(6));
   ObjectSetInteger(0,RG_GUI_JV_REPORT_MONTH,OBJPROP_FONTSIZE,RG_GUI_FS(6));
   ObjectSetInteger(0,RG_GUI_JV_REPORT_ALL,OBJPROP_FONTSIZE,RG_GUI_FS(6));
   ObjectSetInteger(0,RG_GUI_JV_REPORT,OBJPROP_FONTSIZE,RG_GUI_FS(6));
   // Kelly MAX RISK cap (editable): right of the JOURNAL DATA button.
   {
      int kLblX=inner+dataW+RG_GUI_S(12);
      int kEdX=kLblX+RG_GUI_S(100);
      RG_GUI_CreateText(RG_GUI_KELLY_LBL,"MAX RISK",kLblX,dataY+RG_GUI_S(8),RG_GUI_MUTED,RG_GUI_FS(6),RG_GUI_Z_TEXT+30);
      RG_GUI_KellyEdit(RG_GUI_KELLY_CAP,kEdX,dataY+RG_GUI_S(2),RG_GUI_S(44),RG_GUI_S(23),RG_GUI_KellyCapText());
      RG_GUI_CreateText(RG_GUI_KELLY_LBL+"_P","%",kEdX+RG_GUI_S(50),dataY+RG_GUI_S(8),RG_GUI_MUTED,RG_GUI_FS(6),RG_GUI_Z_TEXT+30);
   }
   // Summary statistics are intentionally shown only inside JOURNAL DATA.
   ObjectDelete(0,RG_GUI_JV_RANGE_SUM);
   // The explanatory line belongs ABOVE the Conditions / Patterns / Triggers tabs.
   RG_GUI_CreateText(RG_PREFIX+"JOURNAL_SUB","Define your own Conditions, Patterns and Triggers.",inner,top+RG_GUI_S(158),RG_GUI_MUTED,RG_GUI_FS(6),RG_GUI_Z_TEXT+30);
   int tabY=top+RG_GUI_S(181), gap=RG_GUI_S(6), tabW=(innerW-gap*2)/3;
   RG_GUI_CreateButton(RG_GUI_JV_MODE+"0","CONDITIONS",inner,tabY,tabW,RG_GUI_S(25),g_RG_GUI_JournalConfigMode==0?RG_GUI_GREEN:RG_GUI_HEADER_BG,g_RG_GUI_JournalConfigMode==0?RG_GUI_TEXT:RG_GUI_CYAN,RG_GUI_Z_BUTTON+520);
   RG_GUI_CreateButton(RG_GUI_JV_MODE+"1","PATTERNS",inner+tabW+gap,tabY,tabW,RG_GUI_S(25),g_RG_GUI_JournalConfigMode==1?RG_GUI_GREEN:RG_GUI_HEADER_BG,g_RG_GUI_JournalConfigMode==1?RG_GUI_TEXT:RG_GUI_CYAN,RG_GUI_Z_BUTTON+520);
   RG_GUI_CreateButton(RG_GUI_JV_MODE+"2","TRIGGERS",inner+(tabW+gap)*2,tabY,tabW,RG_GUI_S(25),g_RG_GUI_JournalConfigMode==2?RG_GUI_GREEN:RG_GUI_HEADER_BG,g_RG_GUI_JournalConfigMode==2?RG_GUI_TEXT:RG_GUI_CYAN,RG_GUI_Z_BUTTON+520);
   ObjectSetInteger(0,RG_GUI_JV_MODE+"0",OBJPROP_FONTSIZE,RG_GUI_FS(6));
   ObjectSetInteger(0,RG_GUI_JV_MODE+"1",OBJPROP_FONTSIZE,RG_GUI_FS(6));
   ObjectSetInteger(0,RG_GUI_JV_MODE+"2",OBJPROP_FONTSIZE,RG_GUI_FS(6));

   int count=(g_RG_GUI_JournalConfigMode==0?g_RG_JournalConditionCount:(g_RG_GUI_JournalConfigMode==1?g_RG_JournalPatternCount:g_RG_JournalTriggerCount));
   int pageSize=6, maxPage=(count<=0?0:(count-1)/pageSize); if(g_RG_GUI_JournalConfigPage>maxPage) g_RG_GUI_JournalConfigPage=maxPage;
   int listY=tabY+RG_GUI_S(38), chipW=(innerW-gap)/2, chipH=RG_GUI_S(30), rowGap=RG_GUI_S(8), first=g_RG_GUI_JournalConfigPage*pageSize;
   for(int r=0;r<3;r++) for(int c=0;c<2;c++)
   {
      int i=first+r*2+c, yy=listY+r*(chipH+rowGap), xx=inner+c*(chipW+gap);
      string name=""; if(g_RG_GUI_JournalConfigMode==0 && i<g_RG_JournalConditionCount) name=g_RG_JournalConditions[i].name; if(g_RG_GUI_JournalConfigMode==1 && i<g_RG_JournalPatternCount) name=g_RG_JournalPatterns[i].name; if(g_RG_GUI_JournalConfigMode==2 && i<g_RG_JournalTriggerCount) name=g_RG_JournalTriggers[i].name;
      if(i<count)
      {
         RG_GUI_CreateButton(RG_GUI_JV_Edit(i),name,xx,yy,chipW-RG_GUI_S(30),chipH,RG_GUI_HEADER_BG,RG_GUI_TEXT,RG_GUI_Z_BUTTON+540);
         ObjectSetInteger(0,RG_GUI_JV_Edit(i),OBJPROP_FONTSIZE,RG_GUI_FS(5));
         RG_GUI_CreateButton(RG_GUI_JV_Del(i),"X",xx+chipW-RG_GUI_S(26),yy,RG_GUI_S(22),chipH,RG_GUI_HEADER_BG,RG_GUI_RED,RG_GUI_Z_BUTTON+540);
         ObjectSetInteger(0,RG_GUI_JV_Del(i),OBJPROP_FONTSIZE,RG_GUI_FS(6));
      }
      else { ObjectDelete(0,RG_GUI_JV_Edit(i)); ObjectDelete(0,RG_GUI_JV_Del(i)); }
   }
   int addY=listY+3*(chipH+rowGap)+RG_GUI_S(3);
   RG_GUI_CreateButton(RG_GUI_JV_ADD,"+ ADD",inner,addY,RG_GUI_S(72),RG_GUI_S(23),RG_GUI_HEADER_BG,RG_GUI_GREEN,RG_GUI_Z_BUTTON+520);
   RG_GUI_CreateButton(RG_GUI_JV_PREV,"<",inner+RG_GUI_S(78),addY,RG_GUI_S(23),RG_GUI_S(23),RG_GUI_HEADER_BG,RG_GUI_TEXT,RG_GUI_Z_BUTTON+520);
   RG_GUI_CreateButton(RG_GUI_JV_NEXT,">",inner+RG_GUI_S(105),addY,RG_GUI_S(23),RG_GUI_S(23),RG_GUI_HEADER_BG,RG_GUI_TEXT,RG_GUI_Z_BUTTON+520);
   ObjectSetInteger(0,RG_GUI_JV_ADD,OBJPROP_FONTSIZE,RG_GUI_FS(6));
   ObjectSetInteger(0,RG_GUI_JV_PREV,OBJPROP_FONTSIZE,RG_GUI_FS(6));
   ObjectSetInteger(0,RG_GUI_JV_NEXT,OBJPROP_FONTSIZE,RG_GUI_FS(6));
   RG_GUI_CreateText(RG_GUI_JV_PREFIX+"PG","PAGE "+IntegerToString(g_RG_GUI_JournalConfigPage+1)+" / "+IntegerToString(maxPage+1),inner+RG_GUI_S(136),addY+RG_GUI_S(5),RG_GUI_MUTED,RG_GUI_FS(6),RG_GUI_Z_TEXT+30);
}

void RG_GUI_CreateJournalPanel(int x,int top,int pw)
{
   int secY=top; string sec=RG_GUI_JournalSectionName();
   RG_GUI_CreateButton(sec,g_RG_GUI_JournalOpen?"JOURNAL   [ - ]":"JOURNAL   [ + ]",x+RG_GUI_S(8),secY,pw-RG_GUI_S(16),RG_GUI_S(32),RG_GUI_HEADER_BG,RG_GUI_YELLOW,RG_GUI_Z_BUTTON+900);
   ObjectSetInteger(0,sec,OBJPROP_FONTSIZE,RG_GUI_FS(10));
   if(!g_RG_GUI_JournalOpen) return;
   ObjectDelete(0,RG_GUI_JournalSummaryName());
}

void RG_GUI_ToggleJournal()
{
   g_RG_GUI_JournalOpen=!g_RG_GUI_JournalOpen; RG_CreatePanel();
}

void RG_GUI_ToggleNews()
{
   g_RG_GUI_NewsEnabled=!g_RG_GUI_NewsEnabled;
   RG_GUI_SaveToolsPreferences();
   RG_GUI_RefreshNewsPanel();
   RG_NewsUiChanged();
}
void RG_GUI_ToggleNewsPanel()
{
   g_RG_GUI_NewsTimeframe=1;
   g_RG_GUI_NewsOpen=!g_RG_GUI_NewsOpen;
   RG_GUI_SaveToolsPreferences();
   g_RG_GUI_NewsSelector=0;
   RG_GUI_RefreshNewsPanel();
   RG_NewsUiChanged();
}
void RG_GUI_OpenNewsSelector(int mode)
{
   // Timeframe selection was intentionally removed. News is always CURRENT.
   if(mode!=2 && mode!=3) return;
   g_RG_GUI_NewsSelector=(g_RG_GUI_NewsSelector==mode ? 0 : mode);
   RG_GUI_RefreshNewsPanel();
   RG_NewsUiChanged();
}

void RG_GUI_SelectNewsTimeframe(int index)
{
   // Intentionally disabled: News always uses CURRENT timeframe.
   g_RG_GUI_NewsTimeframe=1;
}

void RG_GUI_ToggleNewsCurrency(int index)
{
   if(index<0 || index>8) return;
   if(index==8) { g_RG_GUI_NewsCurrencyMode=255; RG_GUI_SaveToolsPreferences(); RG_GUI_RefreshNewsPanel();
   RG_NewsUiChanged(); return; }
   if(g_RG_GUI_NewsCurrencyMode==255) g_RG_GUI_NewsCurrencyMode=0;
   int bit=(1<<index);
   if((g_RG_GUI_NewsCurrencyMode & bit)!=0) g_RG_GUI_NewsCurrencyMode &= ~bit;
   else g_RG_GUI_NewsCurrencyMode |= bit;
   RG_GUI_SaveToolsPreferences();
   RG_GUI_RefreshNewsPanel();
   RG_NewsUiChanged();
}
void RG_GUI_SelectNewsImpact(int index)
{
   if(index<0 || index>3) return;
   if(index==3)
   {
      g_RG_GUI_NewsImpactMode=7;
      RG_GUI_RefreshNewsPanel();
   RG_NewsUiChanged();
      return;
   }
   if(g_RG_GUI_NewsImpactMode==7)
      g_RG_GUI_NewsImpactMode=0;
   int bit=(1<<index);
   if((g_RG_GUI_NewsImpactMode & bit)!=0)
      g_RG_GUI_NewsImpactMode &= ~bit;
   else
      g_RG_GUI_NewsImpactMode |= bit;
   if(g_RG_GUI_NewsImpactMode==0)
      g_RG_GUI_NewsImpactMode=bit;
   RG_GUI_SaveToolsPreferences();
   RG_GUI_RefreshNewsPanel();
   RG_NewsUiChanged();
}
void RG_GUI_FinishNewsSelector()
{
   g_RG_GUI_NewsSelector=0;
   RG_GUI_RefreshNewsPanel();
   RG_NewsUiChanged();
}
void RG_GUI_CycleNewsTimeframe() { g_RG_GUI_NewsTimeframe=1; }
void RG_GUI_CycleNewsCurrency() { RG_GUI_OpenNewsSelector(2); }
void RG_GUI_CycleNewsImpact() { RG_GUI_OpenNewsSelector(3); }

string RG_GUI_ST_DisplayLabel(int i,string text)
{
   string t=text;
   StringTrimLeft(t);
   StringTrimRight(t);

   // NONE means no label at all.
   if(t=="NONE" || t=="None" || t=="none")
      return("");

   // The edit box shows the real label (it is editable in the panel).
   return(t);
}

bool RG_GUI_CreateToolEdit(string name,string text,int x,int y,int w,int h)
{
   bool exists=(ObjectFind(0,name)>=0);
   if(!exists)
   {
      if(!ObjectCreate(0,name,OBJ_EDIT,0,0,0))
         return(false);
   }

   ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,name,OBJPROP_XSIZE,w);
   ObjectSetInteger(0,name,OBJPROP_YSIZE,h);
   ObjectSetInteger(0,name,OBJPROP_BGCOLOR,RG_GUI_EDIT_BG);
   ObjectSetInteger(0,name,OBJPROP_COLOR,clrWhite);
   ObjectSetInteger(0,name,OBJPROP_BORDER_COLOR,RG_GUI_BORDER);
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,RG_GUI_FS(8));
   ObjectSetString(0,name,OBJPROP_FONT,RG_GUI_FONT);

   // Special Times: Time (HH:MM) and Label are edited right here in the panel
   // (they are saved per account, see RG_SpecialTimes.mqh).
   // Same recipe as the (working) Risk fields: selectable edit box ABOVE the
   // panel background. The previous z-order (100) put it BEHIND the panel
   // rectangle (50000), which swallowed every click.
   // READONLY: no MT4 editor; the click gives the box the keyboard (main file).
   ObjectSetInteger(0,name,OBJPROP_READONLY,true);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_SELECTED,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,name,OBJPROP_BACK,false);
   ObjectSetInteger(0,name,OBJPROP_ALIGN,ALIGN_LEFT);
   ObjectSetInteger(0,name,OBJPROP_ZORDER,60000);

   // Always refresh the displayed value.  Previously this was done only
   // when the object was first created, so Reset/Input changes could leave
   // stale text inside the edit box.
   ObjectSetString(0,name,OBJPROP_TEXT,text);

   return(true);
}

void RG_GUI_CreateTabButtons(int x,int y,int w)
{
   int gap=RG_GUI_S(5);
   int inset=RG_GUI_S(7);
   int bw=(w-(2*inset)-(gap*2))/3;
   if(bw<70) bw=70;

   int ty=y+RG_GUI_HEADER_H+RG_GUI_S(5);
   int th=RG_GUI_TAB_H-RG_GUI_S(8);
   if(th<24) th=24;

   bool tools=g_RG_GUI_ToolsOpen;
   bool journal=g_RG_GUI_JournalTabOpen;

   RG_GUI_CreateButton(
      RG_GUI_TRADE_TAB,
      "TRADE",
      x+inset,ty,bw,th,
      (!tools && !journal ? RG_GUI_BLUE : RG_GUI_HEADER_BG),
      RG_GUI_TEXT,
      RG_GUI_Z_BUTTON+50
   );

   RG_GUI_CreateButton(
      RG_GUI_TOOLS_TAB,
      "TOOLS",
      x+inset+bw+gap,ty,bw,th,
      (tools ? RG_GUI_BLUE : RG_GUI_HEADER_BG),
      RG_GUI_TEXT,
      RG_GUI_Z_BUTTON+50
   );

   RG_GUI_CreateButton(
      RG_GUI_JOURNAL_TAB,
      "JOURNAL",
      x+inset+(bw+gap)*2,ty,bw,th,
      (journal ? RG_GUI_BLUE : RG_GUI_HEADER_BG),
      RG_GUI_TEXT,
      RG_GUI_Z_BUTTON+50
   );

   ObjectSetInteger(0,RG_GUI_TRADE_TAB,OBJPROP_FONTSIZE,RG_GUI_BUTTON_SIZE);
   ObjectSetInteger(0,RG_GUI_TOOLS_TAB,OBJPROP_FONTSIZE,RG_GUI_BUTTON_SIZE);
   ObjectSetInteger(0,RG_GUI_JOURNAL_TAB,OBJPROP_FONTSIZE,RG_GUI_BUTTON_SIZE);
}


void RG_GUI_CreateToolsPanel()
{
   if(!g_RG_GUI_ToolsOpen || !g_RG_GUI_PanelExpanded) return;

   int w=RG_GUI_GetPanelWidth();
   int x=RG_GUI_GetPanelX(w);
   int y=RG_GUI_GetPanelY();
   int pw=w;

   int sessionH=RG_GUI_ToolsSplitH()+RG_GUI_SessionsBodyH();
   int specialH=(g_RG_GUI_SpecialTimesOpen ? RG_GUI_S(396) : RG_GUI_S(48));
   int newsH=RG_GUI_S(176);
   if(!g_RG_GUI_NewsOpen) newsH=RG_GUI_S(42);
   else if(g_RG_GUI_NewsSelector==2) newsH=RG_GUI_S(286);
   else if(g_RG_GUI_NewsSelector==3) newsH=RG_GUI_S(226);

   int ph=sessionH+specialH+newsH+RG_GUI_S(20);
   int top=y+RG_GUI_HEADER_H+RG_GUI_TAB_H+RG_GUI_S(10);

   RG_GUI_CreateRect(
      RG_PREFIX+"TOOLS_BG",
      x+1,
      top,
      pw-2,
      ph,
      RG_GUI_BG,
      RG_GUI_BORDER,
      RG_GUI_Z_PANEL+1
   );

   //=================================================
   // MARKET SESSIONS
   //=================================================
   // SPLIT MANAGEMENT: LINK of the parts of one split position.
   RG_GUI_CreateText(
      RG_GUI_LINK_LABEL,
      "SPLIT MANAGEMENT",
      x+RG_GUI_S(14),
      top+RG_GUI_S(18),
      RG_GUI_YELLOW,
      RG_GUI_FS(10),
      RG_GUI_Z_TEXT+10
   );
   RG_GUI_CreateButton(
      RG_GUI_LINK_BTN,
      "LINK PARTS",
      x+pw-RG_GUI_S(8)-RG_GUI_S(170),
      top+RG_GUI_S(8),
      RG_GUI_S(170),
      RG_GUI_S(32),
      RG_GUI_HEADER_BG,
      RG_GUI_TEXT,
      RG_GUI_Z_BUTTON+800
   );
   ObjectSetInteger(0,RG_GUI_LINK_BTN,OBJPROP_FONTSIZE,RG_GUI_FS(9));
   RG_GUI_UpdateLinkButton();

   RG_GUI_CreateRulesCard(x,top+RG_GUI_S(50),pw);

   int sessionTop=top+RG_GUI_ToolsSplitH()+RG_GUI_S(8);
   RG_GUI_CreateToolsSessionsPanel(x,sessionTop,pw);

   //=================================================
   // SPECIAL TIMES
   //=================================================
   int specialTop=top+sessionH;

   string sec=RG_GUI_ST_SpecialTimesSectionName();
   int masterW=RG_GUI_S(74);
   int masterGap=RG_GUI_S(6);
   RG_GUI_CreateButton(
      sec,
      g_RG_GUI_SpecialTimesOpen ? "SPECIAL TIMES   [ - ]" : "SPECIAL TIMES   [ + ]",
      x+RG_GUI_S(8),
      specialTop+RG_GUI_S(8),
      pw-RG_GUI_S(16)-masterW-masterGap,
      RG_GUI_S(32),
      RG_GUI_HEADER_BG,
      RG_GUI_YELLOW,
      RG_GUI_Z_BUTTON+800
   );
   ObjectSetInteger(0,sec,OBJPROP_FONTSIZE,RG_GUI_FS(10));

   // Master switch for all Special Times (single events keep their own ON/OFF).
   bool stMasterOn=RG_SpecialTimesMasterOn();
   string stMaster=RG_GUI_ST_MasterName();
   RG_GUI_CreateButton(
      stMaster,
      stMasterOn ? "ALL ON" : "ALL OFF",
      x+pw-RG_GUI_S(8)-masterW,
      specialTop+RG_GUI_S(8),
      masterW,
      RG_GUI_S(32),
      stMasterOn ? RG_GUI_GREEN : RG_GUI_HEADER_BG,
      RG_GUI_TEXT,
      RG_GUI_Z_BUTTON+800
   );
   ObjectSetInteger(0,stMaster,OBJPROP_FONTSIZE,RG_GUI_FS(9));
   ObjectSetString(0,stMaster,OBJPROP_TOOLTIP,"Show / hide ALL Special Times lines at once (each event keeps its own ON/OFF)");

   if(g_RG_GUI_SpecialTimesOpen)
   {
      string dwn=RG_GUI_ST_DisplayWindowName();
      string lmn=RG_GUI_ST_LabelModeName();
      bool first=(RG_SpecialTimesGetDisplayWindow()==RG_ST_DISPLAY_FIRST_INDICATOR);
      bool timeOnly=(RG_SpecialTimesGetLabelMode()==RG_ST_LABEL_TIME_ONLY);

      int ctrlY=specialTop+RG_GUI_S(70);
      int ctrlGap=RG_GUI_S(8);
      int ctrlW=(pw-RG_GUI_S(28)-ctrlGap)/2;

      RG_GUI_CreateButton(
         dwn,
         first ? "WINDOW: 1ST INDICATOR" : "WINDOW: MAIN",
         x+RG_GUI_S(10),
         ctrlY,
         ctrlW,
         RG_GUI_S(30),
         RG_PAL_CARD_ALT,
         clrWhite,
         RG_GUI_Z_BUTTON+800
      );
      ObjectSetInteger(0,dwn,OBJPROP_FONTSIZE,RG_GUI_FS(8));

      RG_GUI_CreateButton(
         lmn,
         timeOnly ? "LABEL: TIME ONLY" : "LABEL: TIME + LABEL",
         x+RG_GUI_S(10)+ctrlW+ctrlGap,
         ctrlY,
         ctrlW,
         RG_GUI_S(30),
         RG_PAL_GREEN,
         clrWhite,
         RG_GUI_Z_BUTTON+800
      );
      ObjectSetInteger(0,lmn,OBJPROP_FONTSIZE,RG_GUI_FS(8));

      int rowH=RG_GUI_S(48);
      string clearPast=RG_GUI_TOOLS_PREFIX+"CLEAR_PAST_SPECIAL_TIMES";
      RG_GUI_CreateButton(
         clearPast,
         "CLEAR PAST SPECIAL TIMES",
         x+RG_GUI_S(10),
         ctrlY+RG_GUI_S(36),
         pw-RG_GUI_S(20),
         RG_GUI_S(28),
         clrMaroon,
         clrWhite,
         RG_GUI_Z_BUTTON+800
      );
      ObjectSetInteger(0,clearPast,OBJPROP_FONTSIZE,RG_GUI_FS(8));

      int rowY=specialTop+RG_GUI_S(148);
      int colGap=RG_GUI_S(10);
      int colW=(pw-RG_GUI_S(20)-colGap)/2;
      if(colW<170) colW=170;

      for(int i=0;i<10;i++)
      {
         int col=i/5;
         int row=i%5;
         int cx=x+RG_GUI_S(10)+col*(colW+colGap);
         int yy=rowY+row*rowH;

         string en=RG_GUI_ST_EnableName(i);
         string tn=RG_GUI_ST_TimeName(i);
         string ln=RG_GUI_ST_LabelName(i);
         string cn=RG_GUI_ST_ColorName(i);

         bool enabled=RG_SpecialTimesGetEnabled(i);
         color cc=RG_SpecialTimesGetColor(i);

         int onW=RG_GUI_S(38);
         int timeW=RG_GUI_S(60);
         int colorW=RG_GUI_S(22);
         int gap=RG_GUI_S(3);
         int labelW=RG_GUI_S(58);

         int maxLabelW=colW-onW-timeW-colorW-(gap*3);
         if(labelW>maxLabelW) labelW=maxLabelW;
         if(labelW<48) labelW=48;

         RG_GUI_CreateButton(
            en,
            enabled ? "ON" : "OFF",
            cx,
            yy,
            onW,
            RG_GUI_S(30),
            enabled ? RG_GUI_GREEN : RG_GUI_HEADER_BG,
            enabled ? RG_GUI_TEXT : RG_GUI_TEXT,
            RG_GUI_Z_BUTTON+20
         );

         RG_GUI_CreateToolEdit(
            tn,
            RG_SpecialTimesGetTime(i),
            cx+onW+gap,
            yy,
            timeW,
            RG_GUI_S(30)
         );
         ObjectSetInteger(0,tn,OBJPROP_FONTSIZE,RG_GUI_FS(7));

         RG_GUI_CreateToolEdit(
            ln,
            RG_SpecialTimesGetLabel(i),
            cx+onW+gap+timeW+gap,
            yy,
            labelW,
            RG_GUI_S(30)
         );
         ObjectSetString(
            0,
            ln,
            OBJPROP_TEXT,
            RG_GUI_ST_DisplayLabel(i,RG_SpecialTimesGetLabel(i))
         );
         ObjectSetInteger(0,ln,OBJPROP_FONTSIZE,RG_GUI_FS(7));

         RG_GUI_CreateButton(
            cn,
            " ",
            cx+colW-colorW,
            yy,
            colorW,
            RG_GUI_S(30),
            cc,
            clrBlack,
            RG_GUI_Z_BUTTON+20
         );
      }

      RG_GUI_CreateText(
         RG_PREFIX+"TOOLS_HINT",
         "Type a time (HH:MM) or a label and press Enter. Saved for this account.",
         x+RG_GUI_S(12),
         specialTop+specialH-RG_GUI_S(16),
         RG_GUI_MUTED,
         RG_GUI_FS(8),
         RG_GUI_Z_TEXT+10
      );
   }

   //=================================================
   // NEWS
   //=================================================
   int newsTop=specialTop+specialH+RG_GUI_S(8);

   string ns=RG_GUI_NewsSectionName();
   RG_GUI_CreateButton(
      ns,
      g_RG_GUI_NewsOpen ? "NEWS   [ - ]" : "NEWS   [ + ]",
      x+RG_GUI_S(8),
      newsTop,
      pw-RG_GUI_S(16),
      RG_GUI_S(32),
      RG_GUI_HEADER_BG,
      RG_GUI_CYAN,
      RG_GUI_Z_BUTTON+800
   );
   ObjectSetInteger(0,ns,OBJPROP_FONTSIZE,RG_GUI_FS(10));

   if(!g_RG_GUI_NewsOpen)
      return;

   int ny=newsTop+RG_GUI_S(42);
   int gap=RG_GUI_S(6);
   int bw=(pw-RG_GUI_S(20)-gap)/2;
   if(bw<100) bw=100;

   string ne=RG_GUI_NewsEnableName();
   string nc=RG_GUI_NewsCurrencyName();
   string ni=RG_GUI_NewsImpactName();

   RG_GUI_CreateButton(
      ne,
      g_RG_GUI_NewsEnabled ? "NEWS: ON" : "NEWS: OFF",
      x+RG_GUI_S(10),
      ny,
      bw,
      RG_GUI_S(30),
      g_RG_GUI_NewsEnabled ? RG_GUI_GREEN : RG_GUI_HEADER_BG,
      g_RG_GUI_NewsEnabled ? RG_GUI_TEXT : RG_GUI_TEXT,
      RG_GUI_Z_BUTTON+810
   );

   // News is always CURRENT timeframe and is suppressed on H4 and higher.
   RG_GUI_CreateButton(
      RG_GUI_NewsTimeframeName(),
      "TF: CURRENT",
      x+RG_GUI_S(10)+bw+gap,
      ny,
      bw,
      RG_GUI_S(30),
      RG_GUI_HEADER_BG,
      clrWhite,
      RG_GUI_Z_BUTTON+810
   );
   ObjectSetInteger(0,RG_GUI_NewsTimeframeName(),OBJPROP_FONTSIZE,RG_GUI_FS(9));

   ny+=RG_GUI_S(36);

   RG_GUI_CreateButton(
      nc,
      RG_GUI_NewsCurrencyText(),
      x+RG_GUI_S(10),
      ny,
      bw,
      RG_GUI_S(30),
      RG_PAL_GREEN,
      clrWhite,
      RG_GUI_Z_BUTTON+810
   );

   RG_GUI_CreateButton(
      ni,
      RG_GUI_NewsImpactText(),
      x+RG_GUI_S(10)+bw+gap,
      ny,
      bw,
      RG_GUI_S(30),
      RG_PAL_RED,
      clrWhite,
      RG_GUI_Z_BUTTON+810
   );

   ny+=RG_GUI_S(42);

   if(g_RG_GUI_NewsSelector==2)
   {
      int sg=RG_GUI_S(5);
      int sw=(pw-RG_GUI_S(20)-2*sg)/3;
      string curNames[9]={"USD","EUR","GBP","JPY","AUD","CAD","CHF","NZD","ALL"};

      for(int i=0;i<9;i++)
      {
         int col=i%3;
         int row=i/3;
         int sx=x+RG_GUI_S(10)+col*(sw+sg);
         int sy=ny+row*RG_GUI_S(30);
         bool sel=(i==8
            ? g_RG_GUI_NewsCurrencyMode==255
            : g_RG_GUI_NewsCurrencyMode!=255 &&
              (g_RG_GUI_NewsCurrencyMode&(1<<i))!=0);

         RG_GUI_CreateButton(
            RG_GUI_NewsCurrencyItemName(i),
            curNames[i],
            sx,
            sy,
            sw,
            RG_GUI_S(26),
            sel ? RG_GUI_GREEN : RG_GUI_HEADER_BG,
            sel ? RG_GUI_TEXT : RG_GUI_TEXT,
            RG_GUI_Z_BUTTON+850
         );
      }

      RG_GUI_CreateButton(
         RG_GUI_NewsDoneName(),
         "DONE",
         x+RG_GUI_S(10),
         ny+2*RG_GUI_S(30),
         pw-RG_GUI_S(20),
         RG_GUI_S(26),
         RG_GUI_HEADER_BG,
         RG_GUI_CYAN,
         RG_GUI_Z_BUTTON+850
      );
   }
   else if(g_RG_GUI_NewsSelector==3)
   {
      int sg=RG_GUI_S(5);
      int sw=(pw-RG_GUI_S(20)-2*sg)/3;
      string impNames[4]={"HIGH","MED","LOW","ALL"};

      for(int i=0;i<4;i++)
      {
         int col=i%3;
         int row=i/3;
         int sx=x+RG_GUI_S(10)+col*(sw+sg);
         int sy=ny+row*RG_GUI_S(30);
         bool sel=(i==0
            ? ((g_RG_GUI_NewsImpactMode&1)!=0)
            : i==1
            ? ((g_RG_GUI_NewsImpactMode&2)!=0)
            : i==2
            ? ((g_RG_GUI_NewsImpactMode&4)!=0)
            : g_RG_GUI_NewsImpactMode==7);

         RG_GUI_CreateButton(
            RG_GUI_NewsImpactItemName(i),
            impNames[i],
            sx,
            sy,
            sw,
            RG_GUI_S(26),
            sel ? RG_GUI_RED : RG_GUI_HEADER_BG,
            RG_GUI_TEXT,
            RG_GUI_Z_BUTTON+850
         );
      }

      RG_GUI_CreateButton(
         RG_GUI_NewsDoneName(),
         "DONE",
         x+RG_GUI_S(10),
         ny+2*RG_GUI_S(30),
         pw-RG_GUI_S(20),
         RG_GUI_S(26),
         RG_GUI_HEADER_BG,
         RG_GUI_CYAN,
         RG_GUI_Z_BUTTON+850
      );
   }

   if(g_RG_GUI_NewsSelector==0)
   {
      int infoY=newsTop+RG_GUI_S(116);

      RG_GUI_CreateText(
         RG_GUI_NewsSourceName(),
         "SOURCE: FOREXFACTORY",
         x+RG_GUI_S(12),
         infoY,
         RG_GUI_MUTED,
         RG_GUI_FS(7),
         RG_GUI_Z_TEXT+20
      );

      RG_GUI_CreateText(
         RG_GUI_NewsStatusName(),
         "TIME + CURRENCY + IMPACT | SERVER TIME",
         x+RG_GUI_S(12),
         infoY+RG_GUI_S(14),
         RG_GUI_MUTED,
         RG_GUI_FS(6),
         RG_GUI_Z_TEXT+20
      );

      RG_GUI_CreateText(
         RG_GUI_NEWS_PREFIX+"FUTURE",
         "TODAY NEWS ONLY",
         x+RG_GUI_S(12),
         infoY+RG_GUI_S(28),
         RG_GUI_MUTED,
         RG_GUI_FS(6),
         RG_GUI_Z_TEXT+20
      );
   }

   // Draw the session visualization whenever the Tools surface is rebuilt.
   // This is independent from the panel controls and uses Broker Server Time.
   RG_GUI_DrawMarketSessions();

   ChartRedraw();
}

void RG_GUI_ToggleSpecialTimes()
{
   g_RG_GUI_SpecialTimesOpen=!g_RG_GUI_SpecialTimesOpen;
   RG_GUI_SaveToolsPreferences();
   RG_CreatePanel();

   // Rebuilds delete chart objects, including cached News labels.
   // Redraw News immediately after the Special Times dropdown changes.
   RG_NewsUiChanged();
}

void RG_GUI_ToggleTools()
{
   g_RG_GUI_ToolsOpen=!g_RG_GUI_ToolsOpen;
   g_RG_GUI_JournalTabOpen=false;
   RG_GUI_SaveToolsPreferences();
   RG_CreatePanel();
}

void RG_GUI_ToggleJournalTab()
{
   g_RG_GUI_JournalTabOpen=!g_RG_GUI_JournalTabOpen;
   g_RG_GUI_ToolsOpen=false;
   RG_CreatePanel();
}

void RG_GUI_UpdateToolsPanel()
{
   if(!g_RG_GUI_ToolsOpen) return;

   // Keep Market Sessions controls synchronized with runtime state.
   string sn=RG_GUI_SessionControlName("ON_VALUE");
   if(ObjectFind(0,sn)>=0)
   {
      if(g_RG_GUI_SessionsEnabled)
         ObjectSetString(0,sn,OBJPROP_TEXT,"ON");
      else
         ObjectSetString(0,sn,OBJPROP_TEXT,"OFF");
      if(g_RG_GUI_SessionsEnabled)
      {
         ObjectSetInteger(0,sn,OBJPROP_BGCOLOR,RG_GUI_GREEN);
         ObjectSetInteger(0,sn,OBJPROP_COLOR,RG_GUI_TEXT);
      }
      else
      {
         ObjectSetInteger(0,sn,OBJPROP_BGCOLOR,RG_GUI_HEADER_BG);
         ObjectSetInteger(0,sn,OBJPROP_COLOR,RG_GUI_TEXT);
      }
   }

   sn=RG_GUI_SessionControlName("CURRENT_VALUE");
   if(ObjectFind(0,sn)>=0)
   {
      if(g_RG_GUI_SessionsCurrent)
         ObjectSetString(0,sn,OBJPROP_TEXT,"ON");
      else
         ObjectSetString(0,sn,OBJPROP_TEXT,"OFF");
      if(g_RG_GUI_SessionsCurrent)
      {
         ObjectSetInteger(0,sn,OBJPROP_BGCOLOR,RG_GUI_GREEN);
         ObjectSetInteger(0,sn,OBJPROP_COLOR,RG_GUI_TEXT);
      }
      else
      {
         ObjectSetInteger(0,sn,OBJPROP_BGCOLOR,RG_GUI_HEADER_BG);
         ObjectSetInteger(0,sn,OBJPROP_COLOR,RG_GUI_TEXT);
      }
   }

   sn=RG_GUI_SessionControlName("PAST_VALUE");
   if(ObjectFind(0,sn)>=0)
   {
      ObjectSetString(0,sn,OBJPROP_TEXT,g_RG_GUI_SessionsPast ? "ON" : "OFF");
      ObjectSetInteger(0,sn,OBJPROP_BGCOLOR,g_RG_GUI_SessionsPast ? RG_GUI_GREEN : RG_GUI_HEADER_BG);
      ObjectSetInteger(0,sn,OBJPROP_COLOR,g_RG_GUI_SessionsPast ? RG_GUI_TEXT : RG_GUI_TEXT);
   }

   sn=RG_GUI_SessionControlName("FUTURE_ON_VALUE");
   if(ObjectFind(0,sn)>=0)
   {
      ObjectSetString(0,sn,OBJPROP_TEXT,g_RG_GUI_SessionsFutureEnabled ? "ON" : "OFF");
      ObjectSetInteger(0,sn,OBJPROP_BGCOLOR,g_RG_GUI_SessionsFutureEnabled ? RG_GUI_GREEN : RG_GUI_HEADER_BG);
      ObjectSetInteger(0,sn,OBJPROP_COLOR,g_RG_GUI_SessionsFutureEnabled ? RG_GUI_TEXT : RG_GUI_TEXT);
   }

   sn=RG_GUI_SessionControlName("FUTURE_VALUE");
   if(ObjectFind(0,sn)>=0)
   {
      ObjectSetString(0,sn,OBJPROP_TEXT,IntegerToString(g_RG_GUI_SessionsFuture));
      ObjectSetInteger(0,sn,OBJPROP_BGCOLOR,RG_GUI_HEADER_BG);
      ObjectSetInteger(0,sn,OBJPROP_COLOR,RG_GUI_TEXT);
   }

   sn=RG_GUI_SessionControlName("LABELS_VALUE");
   if(ObjectFind(0,sn)>=0)
   {
      if(g_RG_GUI_SessionsLabels)
         ObjectSetString(0,sn,OBJPROP_TEXT,"ON");
      else
         ObjectSetString(0,sn,OBJPROP_TEXT,"OFF");
      if(g_RG_GUI_SessionsLabels)
      {
         ObjectSetInteger(0,sn,OBJPROP_BGCOLOR,RG_GUI_GREEN);
         ObjectSetInteger(0,sn,OBJPROP_COLOR,RG_GUI_TEXT);
      }
      else
      {
         ObjectSetInteger(0,sn,OBJPROP_BGCOLOR,RG_GUI_HEADER_BG);
         ObjectSetInteger(0,sn,OBJPROP_COLOR,RG_GUI_TEXT);
      }
   }

   string sec=RG_GUI_ST_SpecialTimesSectionName();
   if(ObjectFind(0,sec)>=0)
   {
      if(g_RG_GUI_SpecialTimesOpen)
         ObjectSetString(0,sec,OBJPROP_TEXT,"SPECIAL TIMES   [ - ]");
      else
         ObjectSetString(0,sec,OBJPROP_TEXT,"SPECIAL TIMES   [ + ]");
   }

   string stMasterU=RG_GUI_ST_MasterName();
   if(ObjectFind(0,stMasterU)>=0)
   {
      bool mOn=RG_SpecialTimesMasterOn();
      ObjectSetString(0,stMasterU,OBJPROP_TEXT,mOn ? "ALL ON" : "ALL OFF");
      ObjectSetInteger(0,stMasterU,OBJPROP_BGCOLOR,mOn ? RG_GUI_GREEN : RG_GUI_HEADER_BG);
      ObjectSetInteger(0,stMasterU,OBJPROP_COLOR,RG_GUI_TEXT);
   }

   if(g_RG_GUI_SpecialTimesOpen)
   {
      string dwn=RG_GUI_ST_DisplayWindowName();
      string lmn=RG_GUI_ST_LabelModeName();
      if(ObjectFind(0,dwn)>=0)
      {
         bool first=(RG_SpecialTimesGetDisplayWindow()==RG_ST_DISPLAY_FIRST_INDICATOR);
         if(first)
            ObjectSetString(0,dwn,OBJPROP_TEXT,"WINDOW: 1ST INDICATOR");
         else
            ObjectSetString(0,dwn,OBJPROP_TEXT,"WINDOW: MAIN");
      }
      if(ObjectFind(0,lmn)>=0)
      {
         bool timeOnly=(RG_SpecialTimesGetLabelMode()==RG_ST_LABEL_TIME_ONLY);
         if(timeOnly)
            ObjectSetString(0,lmn,OBJPROP_TEXT,"LABEL: TIME ONLY");
         else
            ObjectSetString(0,lmn,OBJPROP_TEXT,"LABEL: TIME + LABEL");
      }
      for(int i=0;i<10;i++)
      {
         string en=RG_GUI_ST_EnableName(i);
         string ln=RG_GUI_ST_LabelName(i);
         string cn=RG_GUI_ST_ColorName(i);
         if(ObjectFind(0,en)>=0)
         {
            bool v=RG_SpecialTimesGetEnabled(i);
            if(v)
               ObjectSetString(0,en,OBJPROP_TEXT,"ON");
            else
               ObjectSetString(0,en,OBJPROP_TEXT,"OFF");
            if(v)
               ObjectSetInteger(0,en,OBJPROP_BGCOLOR,RG_GUI_GREEN);
            else
               ObjectSetInteger(0,en,OBJPROP_BGCOLOR,RG_GUI_HEADER_BG);
            if(v)
               ObjectSetInteger(0,en,OBJPROP_COLOR,RG_GUI_TEXT);
            else
               ObjectSetInteger(0,en,OBJPROP_COLOR,RG_GUI_TEXT);
         }
         // The label edit box is NOT rewritten here: it is an editable field
         // (it used to be forced back to "LB1..LB10" on every update, which
         // erased whatever the trader typed).
         if(ObjectFind(0,cn)>=0)
            ObjectSetInteger(0,cn,OBJPROP_BGCOLOR,RG_SpecialTimesGetColor(i));
      }
   }

   if(ObjectFind(0,RG_GUI_NewsEnableName())>=0)
   {
      bool on=g_RG_GUI_NewsEnabled;
      if(on)
         ObjectSetString(0,RG_GUI_NewsEnableName(),OBJPROP_TEXT,"NEWS: ON");
      else
         ObjectSetString(0,RG_GUI_NewsEnableName(),OBJPROP_TEXT,"NEWS: OFF");
      if(on)
         ObjectSetInteger(0,RG_GUI_NewsEnableName(),OBJPROP_BGCOLOR,RG_GUI_GREEN);
      else
         ObjectSetInteger(0,RG_GUI_NewsEnableName(),OBJPROP_BGCOLOR,RG_GUI_HEADER_BG);
      if(on)
         ObjectSetInteger(0,RG_GUI_NewsEnableName(),OBJPROP_COLOR,RG_GUI_TEXT);
      else
         ObjectSetInteger(0,RG_GUI_NewsEnableName(),OBJPROP_COLOR,RG_GUI_TEXT);
   }
   if(ObjectFind(0,RG_GUI_NewsCurrencyName())>=0)
      ObjectSetString(0,RG_GUI_NewsCurrencyName(),OBJPROP_TEXT,RG_GUI_NewsCurrencyText());
   if(ObjectFind(0,RG_GUI_NewsImpactName())>=0)
      ObjectSetString(0,RG_GUI_NewsImpactName(),OBJPROP_TEXT,RG_GUI_NewsImpactText());
}


#include <GUI/RG_Fx.mqh>

//====================================================
// Create Panel
//====================================================

// Incremented on every panel rebuild (used by the Backspace self-healing
// guard in the main EA to learn which objects belong to the panel).
int g_RG_GUI_PanelEpoch=0;

bool RG_CreatePanelCore();

// Builds the panel, then draws the optional HAMI effects on top of it.
bool RG_CreatePanel()
{
   bool ok=RG_CreatePanelCore();

   if(ok)
   {
      // Header title/status/slogan labels are plain labels removed by
      // RG_DeletePanel(); refresh them now instead of waiting for the next
      // timer tick (that delay was the visible blink on tab switches).
      RG_LicenseApplyStatus();
      RG_FX_Apply();
   }

   return(ok);
}

bool RG_CreatePanelCore()
{
   g_RG_GUI_PanelEpoch++;

   RG_DeletePanel();

   int w=
      RG_GUI_GetPanelWidth();

   int x=
      RG_GUI_GetPanelX(w);

   int y=RG_GUI_GetPanelY();

   if(y<5)
      y=5;

   RG_GUI_ReserveChartSpace(0);

   //=================================================
   // Collapsed
   //=================================================

   if(!g_RG_GUI_PanelExpanded)
   {
      if(!RG_GUI_CreateRect(
         RG_GUI_PANEL,
         x,
         y,
         w,
         RG_GUI_HEADER_H,
         RG_GUI_BG,
         RG_GUI_BORDER,
         RG_GUI_Z_PANEL))
      {
         return(false);
      }

      RG_GUI_CreateRect(
         RG_GUI_HEADER,
         x+1,
         y+1,
         w-2,
         RG_GUI_HEADER_H-1,
         RG_GUI_HEADER_BG,
         RG_GUI_HEADER_BG,
         RG_GUI_Z_HEADER
      );

      RG_GUI_CreateButton(
         RG_GUI_PANEL_TOGGLE,
         "HAMI   [ + ]",
         x+2,
         y+RG_GUI_S(2),
         w-4,
         RG_GUI_HEADER_H-RG_GUI_S(4),
         RG_GUI_HEADER_BG,
         RG_GUI_TEXT,
         RG_GUI_Z_BUTTON
      );

      ObjectSetInteger(0,RG_GUI_PANEL_TOGGLE,OBJPROP_FONTSIZE,RG_GUI_TITLE_SIZE);
   ObjectSetInteger(0,RG_GUI_PANEL_TOGGLE,OBJPROP_BORDER_COLOR,RG_GUI_HEADER_BG);
      ObjectSetText(RG_GUI_PANEL_TOGGLE,"HAMI   [ + ]",RG_GUI_TITLE_SIZE,RG_GUI_FONT,RG_GUI_TEXT);
      RG_GUI_CreateHeaderLogo(x,y);

      g_RG_GUI_LastChartWidth=
         (int)ChartGetInteger(
            0,
            CHART_WIDTH_IN_PIXELS,
            0
         );

      ChartRedraw();

      return(true);
   }

   // Layout is based on ACTUAL open managed positions.
   // RG_RuntimeMaxOpenPositions() is a trading limit, not a UI row reservation.
   int count=
      RG_GUI_GetPositionCount();

   int rows=count;
   if(rows<1) rows=1;
   if(rows>RG_GUI_VISIBLE_POSITION_ROWS) rows=RG_GUI_VISIBLE_POSITION_ROWS;

   RGGuiLayout L;

   RG_GUI_CalculateLayout(
      x,
      y,
      w,
      rows,
      g_RG_GUI_PositionsExpanded,
      L
   );

   if(g_RG_GUI_ToolsOpen)
   {
         int specialH=(g_RG_GUI_SpecialTimesOpen ? RG_GUI_S(396) : RG_GUI_S(48));
      int newsH=RG_GUI_S(176);
      if(!g_RG_GUI_NewsOpen) newsH=RG_GUI_S(42);
      
      else if(g_RG_GUI_NewsSelector==2) newsH=RG_GUI_S(286);
      else if(g_RG_GUI_NewsSelector==3) newsH=RG_GUI_S(226);
      int sessionH=RG_GUI_ToolsSplitH()+RG_GUI_SessionsBodyH();
       int toolsH=sessionH+specialH+newsH+RG_GUI_S(20);
      L.panelH=RG_GUI_HEADER_H+RG_GUI_TAB_H+RG_GUI_S(4)+toolsH+RG_GUI_S(8);
   }

   if(g_RG_GUI_JournalTabOpen)
      L.panelH=RG_GUI_HEADER_H+RG_GUI_TAB_H+RG_GUI_S(4)+RG_GUI_JOURNAL_TAB_H+RG_GUI_S(8);

   if(!RG_GUI_CreateRect(
      RG_GUI_PANEL,
      x,
      y,
      w,
      L.panelH,
      RG_GUI_BG,
      RG_GUI_BORDER,
      RG_GUI_Z_PANEL))
   {
      return(false);
   }

   RG_GUI_CreateRect(
      RG_GUI_HEADER,
      x+1,
      y+1,
      w-2,
      RG_GUI_HEADER_H-1,
      RG_GUI_HEADER_BG,
      RG_GUI_HEADER_BG,
      RG_GUI_Z_HEADER
   );

   RG_GUI_CreateButton(
      RG_GUI_PANEL_TOGGLE,
      "HAMI   [ - ]",
      x+2,
      y+RG_GUI_S(2),
      w-4,
      RG_GUI_HEADER_H-RG_GUI_S(4),
      RG_GUI_HEADER_BG,
      RG_GUI_TEXT,
      RG_GUI_Z_BUTTON
   );

   ObjectSetInteger(0,RG_GUI_PANEL_TOGGLE,OBJPROP_FONTSIZE,RG_GUI_TITLE_SIZE);
   ObjectSetInteger(0,RG_GUI_PANEL_TOGGLE,OBJPROP_BORDER_COLOR,RG_GUI_HEADER_BG);
   ObjectSetText(RG_GUI_PANEL_TOGGLE,"HAMI   [ - ]",RG_GUI_TITLE_SIZE,RG_GUI_FONT,RG_GUI_TEXT);
   RG_GUI_CreateHeaderLogo(x,y);

   RG_GUI_CreateTabButtons(x,y,w);
   RG_GUI_CreateToolsPanel();

   if(g_RG_GUI_JournalTabOpen)
   {
      int journalH=RG_GUI_JOURNAL_TAB_H;
      L.panelH=RG_GUI_HEADER_H+RG_GUI_TAB_H+RG_GUI_S(4)+journalH+RG_GUI_S(8);
      RG_GUI_CreateJournalTabPanel(x,y+RG_GUI_HEADER_H+RG_GUI_TAB_H+RG_GUI_S(10),w,journalH);
      g_RG_GUI_LastChartWidth=
         (int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS,0);
      ChartRedraw();
      return(true);
   }

   if(g_RG_GUI_ToolsOpen)
   {
      g_RG_GUI_LastChartWidth=
         (int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS,0);
      ChartRedraw();
      return(true);
   }

   //=================================================
   // RISK ROW
   //=================================================

   int riskY=L.riskY;
   int riskX=x+RG_GUI_PAD;

   // The Risk row must always fit INSIDE the panel.  Its six controls
   // previously used independently scaled fixed widths, which could
   // exceed the available content width on smaller charts.
   int riskAvail=w-(2*RG_GUI_PAD);
   if(riskAvail<220)
      riskAvail=220;

   int riskGap=RG_GUI_S(7);
   int riskLabelW=RG_GUI_S(60);
   int riskMinusW=RG_GUI_S(46);
   int riskValueW=RG_GUI_S(64);
   int riskPlusW=RG_GUI_S(46);
   int riskModeW=RG_GUI_S(56);

   int riskBase=
      riskLabelW+
      riskValueW+
      riskMinusW+
      riskPlusW+
      (riskModeW*3)+
      (riskGap*6);

   if(riskBase>riskAvail)
   {
      double f=((double)riskAvail)/((double)riskBase);
      if(f<0.65)
         f=0.65;

      riskLabelW=(int)MathRound(riskLabelW*f);
      riskMinusW=(int)MathRound(riskMinusW*f);
      riskValueW=(int)MathRound(riskValueW*f);
      riskPlusW=(int)MathRound(riskPlusW*f);
      riskModeW=(int)MathRound(riskModeW*f);
      riskGap=(int)MathRound(riskGap*f);
   }

   int riskRowH=RG_GUI_RISK_H;

   RG_GUI_CreateText(
      RG_PREFIX+"RISK_LABEL",
      "Risk",
      riskX,
      riskY+(riskRowH/2),
      RG_GUI_TEXT,
      RG_GUI_TEXT_SIZE,
      RG_GUI_Z_TEXT
   );

   ObjectSetInteger(
      0,
      RG_PREFIX+"RISK_LABEL",
      OBJPROP_ANCHOR,
      ANCHOR_LEFT
   );

   int rx=
      riskX+
      riskLabelW+
      riskGap;

   RG_GUI_CreateButton(
      RG_GUI_RISK_MINUS,
      "-",
      rx,
      riskY+((riskRowH-RG_GUI_S(46))/2),
      riskMinusW,
      RG_GUI_S(46),
      RG_GUI_HEADER_BG,
      RG_GUI_TEXT,
      RG_GUI_Z_BUTTON
   );

   rx+=
      riskMinusW+
      riskGap;

   {
      int riskEditH=RG_GUI_S(34);
      if(riskEditH>riskRowH) riskEditH=riskRowH;
      RG_GUI_RiskValueEdit(
         RG_GUI_RISK_VALUE,
         rx,
         riskY+((riskRowH-riskEditH)/2),
         riskValueW,
         riskEditH
      );
   }

   rx+=
      riskValueW+
      riskGap;

   RG_GUI_CreateButton(
      RG_GUI_RISK_PLUS,
      "+",
      rx,
      riskY+((riskRowH-RG_GUI_S(46))/2),
      riskPlusW,
      RG_GUI_S(46),
      RG_GUI_HEADER_BG,
      RG_GUI_TEXT,
      RG_GUI_Z_BUTTON
   );

   rx+=
      riskPlusW+
      riskGap;

   RG_GUI_CreateButton(
      RG_GUI_RISK_PERCENT,
      "%",
      rx,
      riskY+((riskRowH-RG_GUI_S(46))/2),
      riskModeW,
      RG_GUI_S(46),
      RG_GUI_HEADER_BG,
      RG_GUI_TEXT,
      RG_GUI_Z_BUTTON
   );

   rx+=
      riskModeW+
      riskGap;

   RG_GUI_CreateButton(
      RG_GUI_RISK_DOLLAR,
      "$",
      rx,
      riskY+((riskRowH-RG_GUI_S(46))/2),
      riskModeW,
      RG_GUI_S(46),
      RG_GUI_HEADER_BG,
      RG_GUI_TEXT,
      RG_GUI_Z_BUTTON
   );

   rx+=
      riskModeW+
      riskGap;

   RG_GUI_CreateButton(
      RG_GUI_RISK_LOT,
      "Lot",
      rx,
      riskY+((riskRowH-RG_GUI_S(46))/2),
      riskModeW,
      RG_GUI_S(46),
      RG_GUI_HEADER_BG,
      RG_GUI_TEXT,
      RG_GUI_Z_BUTTON
   );

   //=================================================
   // ALLOWED LOT CARD
   //=================================================

   RG_GUI_CreateRect(
      RG_GUI_ALLOWED_LOT_BG,
      x+RG_GUI_PAD,
      L.previewLotY,
      w-(2*RG_GUI_PAD),
      RG_GUI_S(92),
      RG_GUI_HEADER_BG,
      RG_GUI_BORDER,
      RG_GUI_Z_PANEL+1
   );

   RG_GUI_CreateText(
      RG_GUI_RISK_INFO,
      "ALLOWED LOT : --",
      x+(w/2),
      L.previewLotY+RG_GUI_S(16),
      RG_GUI_YELLOW,
      RG_GUI_TEXT_SIZE,
      RG_GUI_Z_TEXT
   );

   ObjectSetInteger(
      0,
      RG_GUI_RISK_INFO,
      OBJPROP_ANCHOR,
      ANCHOR_CENTER
   );

   // Pyramid sizing controls: second line of the same card
   RG_GUI_CreatePyramidControls(
      x,
      L.previewLotY,
      w
   );

   // Split controls: third line of the same card
   RG_GUI_CreateSplitControls(
      x,
      L.previewLotY,
      w
   );

   //=================================================
   // PRIMARY ACTIONS
   //=================================================

   RG_GUI_CreateButton(
      RG_GUI_BUY,
      "BUY",
      L.actionX,
      L.primaryY,
      L.actionW,
      RG_GUI_BUTTON_H,
      RG_GUI_GREEN,
      RG_GUI_TEXT,
      RG_GUI_Z_BUTTON
   );

   RG_GUI_CreateButton(
      RG_GUI_SELL,
      "SELL",
      L.actionX+
      L.actionW+
      L.actionGap,
      L.primaryY,
      L.actionW,
      RG_GUI_BUTTON_H,
      RG_GUI_RED,
      RG_GUI_TEXT,
      RG_GUI_Z_BUTTON
   );

   RG_GUI_CreateButton(
      RG_GUI_SET,
      "SET",
      L.actionX+
      (L.actionW+
       L.actionGap)*2,
      L.primaryY,
      L.setW,
      (RG_GUI_BUTTON_H*2)+8,
      RG_GUI_BLUE,
      RG_GUI_TEXT,
      RG_GUI_Z_BUTTON
   );

   //=================================================
   // PENDING ACTIONS
   // Direction only. EA detects STOP vs LIMIT from Entry.
   //=================================================

   RG_GUI_CreateButton(
      RG_GUI_PENDING_BUY,
      "PENDING BUY",
      L.actionX,
      L.pendingY,
      L.actionW,
      RG_GUI_BUTTON_H,
      RG_GUI_GREEN,
      RG_GUI_TEXT,
      RG_GUI_Z_BUTTON
   );

   ObjectSetInteger(0,RG_GUI_PENDING_BUY,OBJPROP_FONTSIZE,RG_GUI_BUTTON_SIZE);

   RG_GUI_CreateButton(
      RG_GUI_PENDING_SELL,
      "PENDING SELL",
      L.actionX+
      L.actionW+
      L.actionGap,
      L.pendingY,
      L.actionW,
      RG_GUI_BUTTON_H,
      RG_GUI_RED,
      RG_GUI_TEXT,
      RG_GUI_Z_BUTTON
   );

   ObjectSetInteger(0,RG_GUI_PENDING_SELL,OBJPROP_FONTSIZE,RG_GUI_BUTTON_SIZE);

   //=================================================
   // UTILITY ACTIONS
   //=================================================

   RG_GUI_CreateButton(
      RG_GUI_CLOSE,
      "CLOSE ALL",
      L.actionX,
      L.utilityY,
      L.actionW,
      RG_GUI_BUTTON_H,
      RG_GUI_ORANGE,
      RG_PAL_BG,
      RG_GUI_Z_BUTTON
   );

   RG_GUI_CreateButton(
      RG_GUI_AUTO_RF,
      (RG_AutoRiskFreeEnabled() ? "AUTO RF: ON" : "AUTO RF: OFF"),
      L.actionX+
      L.actionW+
      L.actionGap,
      L.utilityY,
      L.actionW,
      RG_GUI_BUTTON_H,
      (RG_AutoRiskFreeEnabled() ? RG_GUI_GREEN : RG_GUI_HEADER_BG),
      (RG_AutoRiskFreeEnabled() ? RG_GUI_TEXT : RG_GUI_TEXT),
      RG_GUI_Z_BUTTON
   );

   RG_GUI_CreateButton(
      RG_GUI_CANCEL,
      "CANCEL",
      L.actionX+
      (L.actionW+
       L.actionGap)*2,
      L.utilityY,
      L.setW,
      RG_GUI_BUTTON_H,
      RG_GUI_RED,
      RG_GUI_TEXT,
      RG_GUI_Z_BUTTON
   );

   //=================================================
   // OPEN POSITIONS
   //=================================================

   RG_GUI_CreateButton(
      RG_GUI_SECTION_TOGGLE,
      RG_GUI_PositionCaptionCounts(count)+
      "  "+
      (
         g_RG_GUI_PositionsExpanded ?
         "[ - ]" :
         "[ + ]"
      ),
      x+RG_GUI_PAD,
      L.positionY,
      w-(2*RG_GUI_PAD)-RG_GUI_LVZ_W-RG_GUI_S(4),
      RG_GUI_SECTION_H,
      RG_GUI_HEADER_BG,
      RG_GUI_YELLOW,
      RG_GUI_Z_BUTTON
   );

   // Live zones on/off (the zones of open positions on the chart).
   RG_GUI_CreateButton(
      RG_GUI_LVZ_BTN,
      "ZONES",
      x+w-RG_GUI_PAD-RG_GUI_LVZ_W,
      L.positionY,
      RG_GUI_LVZ_W,
      RG_GUI_SECTION_H,
      RG_GUI_HEADER_BG,
      RG_GUI_TEXT,
      RG_GUI_Z_BUTTON
   );
   ObjectSetInteger(0,RG_GUI_LVZ_BTN,OBJPROP_FONTSIZE,RG_GUI_FS(7));
   RG_GUI_UpdateLiveZonesButton();

   // Scrollbar is drawn in the fixed-height position viewport.


   //=================================================
   // MARKET / ACCOUNT INFORMATION
   //=================================================

   RG_GUI_CreateRect(
      RG_GUI_MARKET_BG,
      x+RG_GUI_PAD,
      L.marketY,
      w-(2*RG_GUI_PAD),
      RG_GUI_MARKET_H,
      RG_GUI_HEADER_BG,
      RG_GUI_BORDER,
      RG_GUI_Z_PANEL+1
   );

   RG_GUI_CreateText(
      RG_GUI_SYMBOL,
      "",
      x+RG_GUI_PAD+RG_GUI_S(14),
      L.marketY+RG_GUI_S(8),
      RG_GUI_MUTED,
      RG_GUI_MARKET_TEXT_SIZE,
      RG_GUI_Z_TEXT
   );

   RG_GUI_CreateText(
      RG_GUI_SPREAD,
      "",
      x+RG_GUI_PAD+((w-(2*RG_GUI_PAD))/2),
      L.marketY+RG_GUI_S(8),
      RG_GUI_MUTED,
      RG_GUI_MARKET_TEXT_SIZE,
      RG_GUI_Z_TEXT
   );

   RG_GUI_CreateText(
      RG_GUI_MARKET_ACTIVE,
      "",
      x+RG_GUI_PAD+RG_GUI_S(14),
      L.marketY+RG_GUI_S(43),
      RG_GUI_MUTED,
      RG_GUI_MARKET_TEXT_SIZE,
      RG_GUI_Z_TEXT
   );

   RG_GUI_CreateText(
      RG_GUI_MARKET_MAXLOT,
      "",
      x+RG_GUI_PAD+((w-(2*RG_GUI_PAD))/2),
      L.marketY+RG_GUI_S(43),
      RG_GUI_MUTED,
      RG_GUI_MARKET_TEXT_SIZE,
      RG_GUI_Z_TEXT
   );

   RG_GUI_CreateText(
      RG_GUI_PROFIT,
      "",
      x+RG_GUI_PAD+RG_GUI_S(14),
      L.marketY+RG_GUI_S(78),
      RG_GUI_GREEN,
      RG_GUI_MARKET_TEXT_SIZE,
      RG_GUI_Z_TEXT
   );

   RG_GUI_CreateText(
      RG_GUI_MARKET_SERVER,
      "",
      x+RG_GUI_PAD+((w-(2*RG_GUI_PAD))/2),
      L.marketY+RG_GUI_S(78),
      RG_GUI_MUTED,
      RG_GUI_MARKET_TEXT_SIZE,
      RG_GUI_Z_TEXT
   );

   //=================================================
   // FOOTER
   //=================================================

   RG_GUI_CreateRect(
      RG_GUI_FOOTER,
      x+1,
      L.footerY,
      w-2,
      RG_GUI_FOOTER_H-1,
      RG_GUI_FOOTER_BG,
      RG_GUI_FOOTER_BG,
      RG_GUI_Z_PANEL+1
   );

   RG_GUI_CreateText(
      RG_GUI_BALANCE_TEXT,
      "",
      x+(w/4),
      L.footerY+RG_GUI_S(27),
      RG_GUI_MUTED,
      RG_GUI_BALANCE_SIZE,
      RG_GUI_Z_TEXT
   );

   ObjectSetInteger(0,RG_GUI_BALANCE_TEXT,OBJPROP_ANCHOR,ANCHOR_CENTER);

   RG_GUI_CreateText(
      RG_GUI_PL_TEXT,
      "",
      x+((w*3)/4),
      L.footerY+RG_GUI_S(27),
      RG_GUI_MUTED,
      RG_GUI_BALANCE_SIZE,
      RG_GUI_Z_TEXT
   );

   ObjectSetInteger(0,RG_GUI_PL_TEXT,OBJPROP_ANCHOR,ANCHOR_CENTER);

   g_RG_GUI_LastChartWidth=
      (int)ChartGetInteger(
         0,
         CHART_WIDTH_IN_PIXELS,
         0
      );

   RG_GUI_UpdateRiskControls();
   RG_GUI_UpdatePositionSectionLayout();
   RG_GUI_UpdateRiskInfo();
   RG_UpdateGUI();
   RG_UpdateFooter();

   // News objects are intentionally excluded from RG_DeletePanel(), so
   // switching Trade/Tools does not erase chart news.
   if(g_RG_GUI_NewsEnabled && g_RG_NewsDrawDirty)
      RG_NewsDraw();

   ChartRedraw();

   return(true);
}

//====================================================
// Closed-account P/L
//====================================================

double RG_GUI_ClosedPL()
{
   datetime now=TimeCurrent();
   datetime start=0;

   if(RG_RuntimePanelPLPeriod()==RG_PL_TODAY)
      start=StrToTime(TimeToString(now,TIME_DATE));
   else if(RG_RuntimePanelPLPeriod()==RG_PL_WEEK)
   {
      datetime dayStart=StrToTime(TimeToString(now,TIME_DATE));
      int dow=TimeDayOfWeek(dayStart);
      start=dayStart-(((dow+6)%7)*86400);
   }
   else if(RG_RuntimePanelPLPeriod()==RG_PL_MONTH)
   {
      string ds=TimeToString(now,TIME_DATE);
      start=StrToTime(StringSubstr(ds,0,8)+"01");
   }

   // The closed P/L only changes when the account history changes, so the full
   // history scan is cached (re-done when the size, period or day changes, and
   // anyway every 10 seconds).
   static int      cacheHistory=-1;
   static int      cachePeriod=-1;
   static datetime cacheStart=-1;
   static uint     cacheTick=0;
   static double   cacheTotal=0.0;

   int historyNow=OrdersHistoryTotal();
   int periodNow=(int)RG_RuntimePanelPLPeriod();

   if(historyNow==cacheHistory && periodNow==cachePeriod && start==cacheStart &&
      cacheTick!=0 && GetTickCount()-cacheTick<10000)
      return(cacheTotal);

   double total=0.0;
   for(int i=historyNow-1;i>=0;i--)
   {
      if(!OrderSelect(i,SELECT_BY_POS,MODE_HISTORY))
         continue;
      if(OrderType()!=OP_BUY && OrderType()!=OP_SELL)
         continue;
      if(RG_RuntimePanelPLPeriod()!=RG_PL_ALL && OrderCloseTime()<start)
         continue;
      total+=OrderProfit()+OrderSwap()+OrderCommission();
   }

   cacheHistory=historyNow;
   cachePeriod=periodNow;
   cacheStart=start;
   cacheTick=GetTickCount();
   cacheTotal=total;
   return(total);
}

//====================================================
// Footer
//====================================================

void RG_UpdateFooter()
{
   int active=
      RG_GUI_ActivePositionCount();

   if(ObjectFind(
      0,
      RG_GUI_MARKET_MAXLOT)>=0)
   {
      RG_GUI_SetText(
         RG_GUI_MARKET_MAXLOT,
         "Max Lot : "+
         DoubleToString(
            RG_RuntimeMaxLot(),
            2
         ),
         RG_GUI_MUTED
      );
   }

   if(ObjectFind(
      0,
      RG_GUI_MARKET_ACTIVE)>=0)
   {
      RG_GUI_SetText(
         RG_GUI_MARKET_ACTIVE,
         "Active : "+
         IntegerToString(active)+
         "/"+
         IntegerToString(RG_RuntimeMaxOpenPositions()),
         RG_GUI_MUTED
      );
   }

   if(ObjectFind(
      0,
      RG_GUI_MARKET_SERVER)>=0)
   {
      RG_GUI_SetText(
         RG_GUI_MARKET_SERVER,
         "Server : "+
         TimeToString(
            TimeCurrent(),
            TIME_SECONDS
         ),
         RG_GUI_MUTED
      );
   }

   double closedPL=RG_GUI_ClosedPL();
   string periodName=
      (RG_RuntimePanelPLPeriod()==RG_PL_TODAY ? "Today" :
       RG_RuntimePanelPLPeriod()==RG_PL_WEEK ? "Week" :
       RG_RuntimePanelPLPeriod()==RG_PL_MONTH ? "Month" : "All");

   if(ObjectFind(0,RG_GUI_BALANCE_TEXT)>=0)
   {
      RG_GUI_SetText(
         RG_GUI_BALANCE_TEXT,
         "Balance : "+DoubleToString(AccountBalance(),2),
         RG_GUI_MUTED
      );
   }

   if(ObjectFind(0,RG_GUI_PL_TEXT)>=0)
   {
      RG_GUI_SetText(
         RG_GUI_PL_TEXT,
         periodName+" P/L : "+
         (closedPL>=0.0 ? "+$" : "-$")+
         DoubleToString(MathAbs(closedPL),2),
         (closedPL>0.0 ? RG_GUI_GREEN :
          closedPL<0.0 ? RG_GUI_RED : RG_GUI_MUTED)
      );
   }

   if(!g_RG_GUI_PanelExpanded &&
      ObjectFind(
         0,
         RG_GUI_PANEL_TOGGLE)>=0)
   {
      ObjectSetString(
         0,
         RG_GUI_PANEL_TOGGLE,
         OBJPROP_TEXT,
         "HAMI   | Server: "+
         TimeToString(
            TimeCurrent(),
            TIME_SECONDS
         )+
         "   [ + ]"
      );
   }
}

//====================================================
// GUI Update
//====================================================

void RG_UpdateGUI()
{
   if(g_RG_GUI_JournalDescriptionOpen)
   {
      if(ObjectFind(0,RG_GUI_JV_DESC)<0)
         RG_GUI_CreateJournalDescriptionPanel();
   }
   else if(g_RG_GUI_JournalReportOpen)
   {
      if(ObjectFind(0,RG_GUI_JV_REPORT_PANEL)<0)
         RG_GUI_CreateJournalReportPanel();
   }
   else if(g_RG_GUI_JournalSettingsOpen)
   {
      if(ObjectFind(0,RG_GUI_JV_POPUP)<0)
         RG_GUI_CreateJournalSettings(40,40,RG_GUI_S(760),RG_GUI_S(350));
   }
   else if(RG_JournalPreviewIsOpen())
   {
      if(ObjectFind(0,RG_GUI_JV_POPUP)<0)
         RG_GUI_CreateJournalPreviewPopup();
      else
         RG_GUI_RefreshJournalPreviewState();
   }
   RG_RuntimeSyncInputDefaults();
   RefreshRates();
   RG_GUI_UpdateToolsPanel();

   if(ObjectFind(0,RG_GUI_AUTO_RF)>=0)
   {
      bool autoRF=RG_AutoRiskFreeEnabled();

      ObjectSetInteger(
         0,
         RG_GUI_AUTO_RF,
         OBJPROP_BGCOLOR,
         (autoRF ? RG_GUI_GREEN : RG_GUI_HEADER_BG)
      );

      ObjectSetInteger(
         0,
         RG_GUI_AUTO_RF,
         OBJPROP_COLOR,
         (autoRF ? RG_GUI_TEXT : RG_GUI_TEXT)
      );

      ObjectSetString(
         0,
         RG_GUI_AUTO_RF,
         OBJPROP_TEXT,
         (autoRF ? "AUTO RF: ON" : "AUTO RF: OFF")
      );
   }

   int chartWidth=
      (int)ChartGetInteger(
         0,
         CHART_WIDTH_IN_PIXELS,
         0
      );

   if(g_RG_GUI_LastChartWidth>0 &&
      chartWidth>0 &&
      chartWidth!=g_RG_GUI_LastChartWidth)
   {
      RG_CreatePanel();
      return;
   }

   if(!g_RG_GUI_PanelExpanded)
      return;

   // Tools tab has its own content and panel height. Do not run Trade-tab
   // position/market/footer layout updates while Tools is visible.
   if(g_RG_GUI_ToolsOpen || g_RG_GUI_JournalTabOpen)
      return;

   // Pyramid sizing + split controls
   RG_GUI_UpdatePyramidControls();
   RG_GUI_UpdateSplitControls();

   if(ObjectFind(
      0,
      RG_GUI_SYMBOL)>=0)
   {
      RG_GUI_SetText(
         RG_GUI_SYMBOL,
         "Symbol : "+
         Symbol(),
         RG_GUI_MUTED
      );
   }

   if(ObjectFind(
      0,
      RG_GUI_SPREAD)>=0)
   {
      double spread=
         (
            Point>0 ?
            (Ask-Bid)/Point :
            0
         );

      RG_GUI_SetText(
         RG_GUI_SPREAD,
         "Spread : "+
         DoubleToString(
            spread,
            1
         ),
         RG_GUI_MUTED
      );
   }

   double profit=0;

   for(int i=OrdersTotal()-1;i>=0;i--)
   {
      if(!OrderSelect(
         i,
         SELECT_BY_POS,
         MODE_TRADES))
      {
         continue;
      }

      if(!RG_GUI_IsManagedOrder())
         continue;

      profit+=
         OrderProfit()+
         OrderSwap()+
         OrderCommission();
   }

   RG_GUI_SetText(
      RG_GUI_PROFIT,
      "Profit : "+
      (
         profit>=0 ?
         "+$" :
         "-$"
      )+
      DoubleToString(
         MathAbs(profit),
         2
      ),
      profit>=0 ?
      RG_GUI_GREEN :
      RG_GUI_RED
   );

   RG_GUI_UpdatePositionSectionLayout();
   RG_GUI_UpdateRiskInfo();
   RG_UpdateFooter();
}

void RG_RefreshGUI()
{
   RG_UpdateGUI();
   ChartRedraw();
}

//====================================================
// Panel Drag
//====================================================

bool RG_GUI_PointInsidePanelHeader(int px,int py)
{
   int w=RG_GUI_GetPanelWidth();
   int x=RG_GUI_GetPanelX(w);
   int y=RG_GUI_GetPanelY();

   return(
      px>=x &&
      px<=x+w &&
      py>=y &&
      py<=y+RG_GUI_HEADER_H
   );
}

// JREV2_ objects are mostly floating overlays (checklist drawer at the bottom
// of the chart, report/description/settings popups) that must NOT follow the
// panel. The controls that live inside the JOURNAL tab share the same prefix
// and MUST move with the panel; they are listed here.
bool RG_GUI_IsJournalTabObject(string name)
{
   string pfx=RG_GUI_JV_PREFIX;

   if(StringFind(name,pfx,0)!=0)
      return(false);

   string s=StringSubstr(name,StringLen(pfx));

   if(s=="ON" || s=="ENTRY_MODE" ||
      s=="FILTER_FROM_LABEL" || s=="FILTER_TO_LABEL" ||
      s=="REPORT_FROM" || s=="REPORT_TO" ||
      s=="REPORT_TODAY" || s=="REPORT_WEEK" ||
      s=="REPORT_MONTH" || s=="REPORT_ALL" ||
      s=="REPORT" || s=="RANGE_SUM" ||
      s=="ADD" || s=="PREV" || s=="NEXT" || s=="PG")
      return(true);

   if(StringFind(s,"SET_MODE_",0)==0)
      return(true);

   // Numbered chips: EDIT_<n> / DEL_<n>. EDIT_OK, EDIT_CANCEL and EDIT_CLEAR
   // belong to the rename dialog and are not tab controls.
   string tail="";
   if(StringFind(s,"EDIT_",0)==0)
      tail=StringSubstr(s,5);
   else if(StringFind(s,"DEL_",0)==0)
      tail=StringSubstr(s,4);

   if(StringLen(tail)>0)
   {
      int ch=StringGetChar(tail,0);
      if(ch>='0' && ch<='9')
         return(true);
   }

   return(false);
}

void RG_GUI_MovePanelObjects(int dx,int dy)
{
   for(int i=ObjectsTotal()-1;i>=0;i--)
   {
      string name=ObjectName(i);

      // GUI objects use RG_ prefix.
      // Trade visualization uses RGTV_ and is intentionally excluded.
      if(StringFind(name,RG_PREFIX,0)!=0)
         continue;

      // Special Times are chart-anchored to the bottom edge and must
      // never move with the draggable RiskGuard panel.
      if(StringFind(name,"RG_ST_",0)==0)
         continue;

      // News markers are chart-timeline objects, not panel objects.
      // Never move them when the RiskGuard panel is dragged.
      if(StringFind(name,RG_NEWS_OBJ_PREFIX,0)==0)
         continue;

      // Journal checklist is a fixed bottom drawer and the journal popups
      // are overlays: they must not move with the draggable main panel.
      // The controls inside the JOURNAL tab share that prefix and do move.
      if(StringFind(name,RG_GUI_JV_PREFIX,0)==0 &&
         !RG_GUI_IsJournalTabObject(name))
         continue;

      if(ObjectFind(0,name)<0)
         continue;

      int ox=(int)ObjectGetInteger(0,name,OBJPROP_XDISTANCE);
      int oy=(int)ObjectGetInteger(0,name,OBJPROP_YDISTANCE);

      ObjectSetInteger(0,name,OBJPROP_XDISTANCE,ox+dx);
      ObjectSetInteger(0,name,OBJPROP_YDISTANCE,oy+dy);
   }
}

void RG_GUI_SetPanelRuntimePosition(int newX,int newY)
{
   RG_GUI_InitPanelPosition();

   int w=RG_GUI_GetPanelWidth();
   int chartWidth=(int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS,0);

   if(chartWidth>0)
   {
      if(PanelRightAlign)
      {
         int maxRight=chartWidth-w-5;
         if(maxRight<5)
            maxRight=5;

         if(newX<5)
            newX=5;

         if(newX>maxRight)
            newX=maxRight;
      }
      else
      {
         int maxLeft=chartWidth-w-5;
         if(maxLeft<5)
            maxLeft=5;

         if(newX<5)
            newX=5;

         if(newX>maxLeft)
            newX=maxLeft;
      }
   }
   else
   {
      if(newX<5)
         newX=5;
   }

   if(newY<5)
      newY=5;

   int chartHeight=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,0);
   if(chartHeight>0 && ObjectFind(0,RG_GUI_PANEL)>=0)
   {
      int panelHeight=(int)ObjectGetInteger(0,RG_GUI_PANEL,OBJPROP_YSIZE);
      int maxY=chartHeight-panelHeight-5;

      if(maxY<5)
         maxY=5;

      if(newY>maxY)
         newY=maxY;
   }

   g_RG_GUI_PanelX=newX;
   g_RG_GUI_PanelY=newY;
}

void RG_GUI_EndPanelDrag()
{
   if(g_RG_GUI_PanelMouseScrollStateCaptured)
   {
      ChartSetInteger(
         0,
         CHART_MOUSE_SCROLL,
         g_RG_GUI_PanelMouseScrollWasEnabled
      );

      g_RG_GUI_PanelMouseScrollStateCaptured=false;
   }

   g_RG_GUI_PanelDragging=false;
}

// Returns true when the current mouse event was consumed by panel drag.
bool RG_GUI_HandlePanelMouseMove(int x,int y,string flags)
{
   bool leftDown=(StringFind(flags,"1",0)>=0);

   if(!leftDown)
   {
      RG_GUI_EndPanelDrag();
      return(false);
   }

   if(!g_RG_GUI_PanelDragging)
   {
      if(!RG_GUI_PointInsidePanelHeader(x,y))
         return(false);

      g_RG_GUI_PanelDragging=true;
      g_RG_GUI_PanelDragMoved=false;

      // While dragging the RiskGuard panel, prevent MT4 from interpreting
      // the same left-mouse drag as a chart scroll/pan operation.
      // The previous chart setting is restored when the drag ends.
      g_RG_GUI_PanelMouseScrollWasEnabled=
         (bool)ChartGetInteger(
            0,
            CHART_MOUSE_SCROLL,
            0
         );

      g_RG_GUI_PanelMouseScrollStateCaptured=true;

      ChartSetInteger(
         0,
         CHART_MOUSE_SCROLL,
         false
      );

      g_RG_GUI_PanelDragStartMouseX=x;
      g_RG_GUI_PanelDragStartMouseY=y;
      g_RG_GUI_PanelDragStartX=g_RG_GUI_PanelX;
      g_RG_GUI_PanelDragStartY=g_RG_GUI_PanelY;
      return(true);
   }

   int dx=x-g_RG_GUI_PanelDragStartMouseX;
   int dy=y-g_RG_GUI_PanelDragStartMouseY;

   if(MathAbs(dx)<2 && MathAbs(dy)<2)
      return(true);

   int newX=g_RG_GUI_PanelDragStartX;
   int newY=g_RG_GUI_PanelDragStartY+dy;

   // In right-aligned mode PanelX is a right margin, so screen-right
   // movement means a smaller right margin.
   if(PanelRightAlign)
      newX=g_RG_GUI_PanelDragStartX-dx;
   else
      newX=g_RG_GUI_PanelDragStartX+dx;

   int oldPanelX=g_RG_GUI_PanelX;
   int oldPanelY=g_RG_GUI_PanelY;

   RG_GUI_SetPanelRuntimePosition(newX,newY);

   int actualDX=0;
   int actualDY=
      g_RG_GUI_PanelY-oldPanelY;

   if(PanelRightAlign)
      actualDX=oldPanelX-g_RG_GUI_PanelX;
   else
      actualDX=g_RG_GUI_PanelX-oldPanelX;

   if(actualDX!=0 || actualDY!=0)
   {
      // Move by the delta from the PREVIOUS mouse event, not from the
      // original drag point. This prevents cumulative over-movement.
      RG_GUI_MovePanelObjects(actualDX,actualDY);
      g_RG_GUI_PanelDragMoved=true;
      ChartRedraw();
   }

   return(true);
}

// A drag begins on the header, but the header is also the collapse button.
// If the user actually moved the panel, consume the following click so the
// panel does not collapse accidentally when the mouse is released.
bool RG_GUI_ConsumePanelToggleClick()
{
   if(!g_RG_GUI_PanelDragMoved)
      return(false);

   g_RG_GUI_PanelDragMoved=false;
   return(true);
}

//====================================================
// Risk button hold / acceleration support
//====================================================

bool RG_GUI_PointInsideObject(
   string name,
   int px,
   int py)
{
   if(ObjectFind(0,name)<0)
      return(false);

   int ox=
      (int)ObjectGetInteger(
         0,
         name,
         OBJPROP_XDISTANCE
      );

   int oy=
      (int)ObjectGetInteger(
         0,
         name,
         OBJPROP_YDISTANCE
      );

   int ow=
      (int)ObjectGetInteger(
         0,
         name,
         OBJPROP_XSIZE
      );

   int oh=
      (int)ObjectGetInteger(
         0,
         name,
         OBJPROP_YSIZE
      );

   return(
      px>=ox &&
      px<=ox+ow &&
      py>=oy &&
      py<=oy+oh
   );
}

void RG_GUI_HandleRiskMouseHold(
   int x,
   int y,
   string flags)
{
   static uint holdStart=0;
   static uint lastRepeat=0;
   static int  lastDirection=0;

   if(StringFind(
      flags,
      "1",
      0)<0)
   {
      holdStart=0;
      lastRepeat=0;
      lastDirection=0;
      return;
   }

   int direction=0;

   if(RG_GUI_PointInsideObject(
      RG_GUI_RISK_PLUS,
      x,
      y))
   {
      direction=1;
   }
   else
   if(RG_GUI_PointInsideObject(
      RG_GUI_RISK_MINUS,
      x,
      y))
   {
      direction=-1;
   }
   else
   {
      holdStart=0;
      lastRepeat=0;
      lastDirection=0;
      return;
   }

   uint now=
      GetTickCount();

   if(lastDirection!=direction ||
      holdStart==0)
   {
      holdStart=now;
      lastRepeat=now;
      lastDirection=direction;
      return;
   }

   uint held=
      now-holdStart;

   uint interval=260;

   if(held>3000)
      interval=70;
   else
   if(held>1800)
      interval=100;
   else
   if(held>900)
      interval=150;

   if(now-lastRepeat>=interval)
   {
      RG_GUI_AdjustRisk(direction);

      if(RG_RuntimePreviewActive())
         RG_GUI_UpdateRiskInfo();

      lastRepeat=now;
   }
}

void RG_GUI_ResetRiskMouseHold()
{
   // Internal state resets automatically
   // when the next mouse move has no left button.
}

#include <GUI/RG_PyramidUI.mqh>
#include <GUI/RG_SplitUI.mqh>

#endif
