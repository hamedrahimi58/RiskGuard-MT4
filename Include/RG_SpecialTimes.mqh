#ifndef __RG_SPECIAL_TIMES_MQH__
#define __RG_SPECIAL_TIMES_MQH__

//====================================================
// RiskGuard MT4 - SPECIAL TIMES RG-067-023
//
// - 10 daily events
// - Broker server time (TimeCurrent)
// - retain the previous 7 days of event markers
// - remove history only after it is older than 7 days
// - visible only on M1 / M5 / M15 / H1
// - event marker is aligned to the actual chart time axis
// - bottom timeline is chart-anchored and never moves with GUI panel
//====================================================

enum RG_ST_DisplayWindowMode
{
   RG_ST_DISPLAY_MAIN_CHART=0,
   RG_ST_DISPLAY_FIRST_INDICATOR=1
};

enum RG_ST_LabelDisplayMode
{
   RG_ST_LABEL_TIME_AND_LABEL=0,
   RG_ST_LABEL_TIME_ONLY=1
};

input bool RG_ST_Enable=true;
input RG_ST_DisplayWindowMode RG_ST_DisplayWindow=RG_ST_DISPLAY_MAIN_CHART;
input RG_ST_LabelDisplayMode RG_ST_LabelMode=RG_ST_LABEL_TIME_AND_LABEL;
input int  RG_ST_BarHeight=26;
input int  RG_ST_BarMargin=4;
input int  RG_ST_FontSize=9;
input string RG_ST_Font="Times New Roman";

string RG_ST_01_Time="03:00"; string RG_ST_01_Label="NONE"; color RG_ST_01_Color=clrGold; bool RG_ST_01_Enable=false;
string RG_ST_02_Time="08:00"; string RG_ST_02_Label="NONE"; color RG_ST_02_Color=clrOrange; bool RG_ST_02_Enable=false;
string RG_ST_03_Time="09:00"; string RG_ST_03_Label="NONE"; color RG_ST_03_Color=clrAqua; bool RG_ST_03_Enable=false;
string RG_ST_04_Time="10:00"; string RG_ST_04_Label="GOOD FOR X"; color RG_ST_04_Color=clrLime; bool RG_ST_04_Enable=false;
string RG_ST_05_Time="11:30"; string RG_ST_05_Label="LONDON"; color RG_ST_05_Color=clrViolet; bool RG_ST_05_Enable=false;
string RG_ST_06_Time="13:30"; string RG_ST_06_Label="NONE"; color RG_ST_06_Color=clrTomato; bool RG_ST_06_Enable=false;
string RG_ST_07_Time="15:00"; string RG_ST_07_Label="NONE"; color RG_ST_07_Color=clrDeepSkyBlue; bool RG_ST_07_Enable=false;
string RG_ST_08_Time="16:00"; string RG_ST_08_Label="IMPORTANT"; color RG_ST_08_Color=clrWhite; bool RG_ST_08_Enable=false;
string RG_ST_09_Time="19:00"; string RG_ST_09_Label="GOOD FOR CONTINUE"; color RG_ST_09_Color=clrYellow; bool RG_ST_09_Enable=false;
string RG_ST_10_Time="23:55"; string RG_ST_10_Label="MARKET CLOSE"; color RG_ST_10_Color=clrAqua; bool RG_ST_10_Enable=false;

#define RG_ST_PREFIX "RG_ST_"
#define RG_ST_BAR RG_ST_PREFIX+"BAR"
#define RG_ST_EVENT_PREFIX RG_ST_PREFIX+"EVENT_"
#define RG_ST_MARK_PREFIX RG_ST_PREFIX+"MARK_"
#define RG_ST_GV_PREFIX "RG_ST_CFG_"
// Must match RG_GUI object names without depending on RG_GUI include order.
#define RG_ST_GUI_TOOLS_PREFIX "RG_TOOLS_ST_"

// Muted, solid line colour: dark chart -> the event colour faded toward the
// background; light chart -> a darkened version of it.
color RG_ST_DimColor(color c)
{
   int r=(int)(c&0xFF), g=(int)((c>>8)&0xFF), b=(int)((c>>16)&0xFF);
   color bg=(color)ChartGetInteger(0,CHART_COLOR_BACKGROUND);
   int br=(int)(bg&0xFF), bgG=(int)((bg>>8)&0xFF), bb=(int)((bg>>16)&0xFF);
   if((br+bgG+bb)/3<128)
   {
      r=(r+br)/2; g=(g+bgG)/2; b=(b+bb)/2;
   }
   else
   {
      r=(r*60)/100; g=(g*60)/100; b=(b*60)/100;
   }
   return((color)(r|(g<<8)|(b<<16)));
}

struct RG_ST_Event { bool enabled; string hhmm; string label; color textColor; int minutes; };
RG_ST_Event g_RG_ST_Events[10];
bool g_RG_ST_Initialized=false;
// "Clear past" cutoff as a day key (YYYYMMDD, 0 = nothing cleared). Occurrences
// on days BEFORE this day are never drawn again. It is stored per chart and
// does not expire, so the cleared history stays gone after restarting MT4 and
// on the following days; days from the cutoff on keep being drawn normally.
int g_RG_ST_ClearedBeforeKey=0;

int RG_ST_TodayKey()
{
   datetime now=TimeCurrent();
   return(TimeYear(now)*10000+TimeMonth(now)*100+TimeDay(now));
}

int RG_ST_DayKeyOf(datetime t)
{
   return(TimeYear(t)*10000+TimeMonth(t)*100+TimeDay(t));
}

string RG_ST_PastClearedGV()
{
   return(RG_ST_ModeGV("PAST_CLEARED_DAY"));
}
RG_ST_DisplayWindowMode g_RG_ST_DisplayWindowMode=RG_ST_DISPLAY_MAIN_CHART;
RG_ST_LabelDisplayMode g_RG_ST_LabelDisplayMode=RG_ST_LABEL_TIME_AND_LABEL;
int g_RG_ST_LastWidth=0;
int g_RG_ST_LastHeight=0;
int g_RG_ST_LastMinute=-1;

string RG_ST_ModeGV(string field)
{
   return(RG_ST_GV_PREFIX+IntegerToString(AccountNumber())+"_"+IntegerToString((int)ChartID())+"_MODE_"+field);
}

// MASTER ON/OFF for ALL Special Times (HAMI10h). Account-wide (like the saved
// event list), default ON. The ON/OFF state of each single event is kept as it is.
string RG_ST_MasterGV()
{
   return(RG_ST_GV_PREFIX+IntegerToString(AccountNumber())+"_MASTER");
}

bool RG_SpecialTimesMasterOn()
{
   string k=RG_ST_MasterGV();
   if(!GlobalVariableCheck(k)) return(true);
   return(GlobalVariableGet(k)>0.5);
}

bool g_RG_ST_MasterWasOff=false;

// true = master is OFF: nothing is drawn. Lines are removed once, not on every tick.
bool RG_ST_MasterBlocked()
{
   if(RG_SpecialTimesMasterOn())
   {
      g_RG_ST_MasterWasOff=false;
      return(false);
   }
   if(!g_RG_ST_MasterWasOff)
   {
      RG_ST_DeleteObjects();
      g_RG_ST_MasterWasOff=true;
      ChartRedraw();
   }
   return(true);
}

RG_ST_DisplayWindowMode RG_SpecialTimesGetDisplayWindow()
{
   return(g_RG_ST_DisplayWindowMode);
}

RG_ST_LabelDisplayMode RG_SpecialTimesGetLabelMode()
{
   return(g_RG_ST_LabelDisplayMode);
}

void RG_SpecialTimesSetDisplayWindow(RG_ST_DisplayWindowMode mode)
{
   if(mode!=RG_ST_DISPLAY_MAIN_CHART && mode!=RG_ST_DISPLAY_FIRST_INDICATOR)
      mode=RG_ST_DISPLAY_MAIN_CHART;
   if(g_RG_ST_DisplayWindowMode==mode)
   {
      GlobalVariableSet(RG_ST_ModeGV("WINDOW"),(double)mode);
      RG_SpecialTimesUpdate();
      ChartRedraw();
      return;
   }

   g_RG_ST_DisplayWindowMode=mode;
   GlobalVariableSet(RG_ST_ModeGV("WINDOW"),(double)mode);

   // OBJ_VLINE / OBJ_TEXT cannot be moved between subwindows after creation.
   // Delete and recreate them so the selected display window is actually used.
   RG_ST_DeleteObjects();
   RG_SpecialTimesUpdate();
   ChartRedraw();
}

void RG_SpecialTimesSetLabelMode(RG_ST_LabelDisplayMode mode)
{
   if(mode!=RG_ST_LABEL_TIME_AND_LABEL && mode!=RG_ST_LABEL_TIME_ONLY)
      mode=RG_ST_LABEL_TIME_AND_LABEL;
   g_RG_ST_LabelDisplayMode=mode;
   GlobalVariableSet(RG_ST_ModeGV("LABEL"),(double)mode);
   RG_SpecialTimesUpdate();
   ChartRedraw();
}

string RG_ST_GV(int i,string field)
{
   return(RG_ST_GV_PREFIX+IntegerToString(AccountNumber())+"_"+IntegerToString((int)ChartID())+"_"+IntegerToString(i+1)+"_"+field);
}

bool RG_SpecialTimesGetEnabled(int i)
{
   if(i<0 || i>=10) return(false);
   return(g_RG_ST_Events[i].enabled);
}

string RG_SpecialTimesGetTime(int i)
{
   if(i<0 || i>=10) return("");
   return(g_RG_ST_Events[i].hhmm);
}

string RG_SpecialTimesGetLabel(int i)
{
   if(i<0 || i>=10) return("");
   return(g_RG_ST_Events[i].label);
}

color RG_SpecialTimesGetColor(int i)
{
   if(i<0 || i>=10) return(clrGold);
   return(g_RG_ST_Events[i].textColor);
}

// Special Times are edited in the TOOLS tab of the panel and saved per
// ACCOUNT (not per chart), so they survive timeframe changes, chart
// re-opening and terminal restarts. The values below the inputs are only the
// first-run defaults.
string RG_ST_ConfigFile()
{
   return("RiskGuard_ST2_"+IntegerToString(AccountNumber())+".csv");
}

void RG_ST_SaveFile()
{
   int h=FileOpen(RG_ST_ConfigFile(),FILE_COMMON|FILE_WRITE|FILE_CSV|FILE_ANSI,';');
   if(h==INVALID_HANDLE) return;

   for(int i=0;i<10;i++)
   {
      string lab=g_RG_ST_Events[i].label;
      StringReplace(lab,";",",");

      FileWrite(h,i,(g_RG_ST_Events[i].enabled?1:0),g_RG_ST_Events[i].minutes,(int)g_RG_ST_Events[i].textColor,lab);
   }

   // Row 99 = master ON/OFF (survives a terminal restart even if the global variable expired).
   FileWrite(h,99,(RG_SpecialTimesMasterOn()?1:0),0,0,"MASTER");

   FileClose(h);
}

// Apply what the trader saved from the panel over the defaults.
void RG_ST_LoadFile()
{
   if(!FileIsExist(RG_ST_ConfigFile(),FILE_COMMON))
      return;

   int h=FileOpen(RG_ST_ConfigFile(),FILE_COMMON|FILE_READ|FILE_CSV|FILE_ANSI,';');
   if(h==INVALID_HANDLE) return;

   for(int n=0;n<11 && !FileIsEnding(h);n++)
   {
      int idx=(int)FileReadNumber(h);
      int en=(int)FileReadNumber(h);
      int mins=(int)FileReadNumber(h);
      int col=(int)FileReadNumber(h);
      string lab=FileReadString(h);

      if(idx==99)
      {
         GlobalVariableSet(RG_ST_MasterGV(),(en!=0)?1.0:0.0);
         continue;
      }

      if(idx<0 || idx>=10)
         continue;

      g_RG_ST_Events[idx].enabled=(en!=0 && mins>=0);
      g_RG_ST_Events[idx].minutes=mins;
      g_RG_ST_Events[idx].hhmm=RG_ST_TimeText(mins);
      g_RG_ST_Events[idx].textColor=(color)col;

      if(StringLen(lab)>0)
         g_RG_ST_Events[idx].label=lab;
   }

   FileClose(h);
}

//====================================================
// STANDARD MT4 OBJ_EDIT
// Time/Label fields are native MT4 edit controls created by RG_GUI.
// No external Windows window, polling loop, or asynchronous keyboard
// handling is used here.
//====================================================

bool RG_ST_IsTimeObject(string name,int &idx)
{
   string prefix=RG_ST_GUI_TOOLS_PREFIX+"TIME_";
   if(StringFind(name,prefix,0)!=0) return(false);
   int n=StrToInteger(StringSubstr(name,StringLen(prefix)));
   if(n<1 || n>10) return(false);
   idx=n-1;
   return(true);
}

bool RG_ST_IsLabelObject(string name,int &idx)
{
   string prefix=RG_ST_GUI_TOOLS_PREFIX+"LABEL_";
   if(StringFind(name,prefix,0)!=0) return(false);
   int n=StrToInteger(StringSubstr(name,StringLen(prefix)));
   if(n<1 || n>10) return(false);
   idx=n-1;
   return(true);
}

bool RG_SpecialTimesBeginEdit(string objectName)
{
   // Kept for compatibility with existing EA code.
   // Standard MT4 OBJ_EDIT receives focus automatically on click.
   return(false);
}

bool RG_SpecialTimesHandleKeyDown(int key)
{
   // No custom keyboard polling. MT4 OBJ_EDIT handles keyboard input.
   return(false);
}

void RG_SpecialTimesCancelEdit()
{
   // No external editor to destroy. Kept as a compatibility no-op.
}

bool RG_ST_ParseTime(string value,int &minutes)
{
   minutes=-1;
   if(StringLen(value)!=5 || StringSubstr(value,2,1)!=":") return(false);
   int hh=(int)StringToInteger(StringSubstr(value,0,2));
   int mm=(int)StringToInteger(StringSubstr(value,3,2));
   if(hh<0||hh>23||mm<0||mm>59) return(false);
   minutes=hh*60+mm;
   return(true);
}

string RG_ST_TimeText(int minutes)
{
   if(minutes<0)return("--:--");
   int hh=minutes/60, mm=minutes%60;
   return((hh<10?"0":"")+IntegerToString(hh)+":"+(mm<10?"0":"")+IntegerToString(mm));
}

void RG_SpecialTimesSetEvent(int i,bool enabled,string hhmm,string label,color cc)
{
   if(i<0||i>=10)return;
   int mins=-1;
   if(!RG_ST_ParseTime(hhmm,mins)) enabled=false;
   if(StringLen(label)==0) label="SPECIAL "+IntegerToString(i+1);
   g_RG_ST_Events[i].enabled=enabled;
   g_RG_ST_Events[i].hhmm=RG_ST_TimeText(mins);
   g_RG_ST_Events[i].label=label;
   g_RG_ST_Events[i].textColor=cc;
   g_RG_ST_Events[i].minutes=mins;
   GlobalVariableSet(RG_ST_GV(i,"E"),enabled?1.0:0.0);
   GlobalVariableSet(RG_ST_GV(i,"M"),(double)mins);
   GlobalVariableSet(RG_ST_GV(i,"C"),(double)cc);
   GlobalVariableSet(RG_ST_GV(i,"L"),(double)0.0);
   RG_ST_SaveFile();
}

bool RG_SpecialTimesToggleEvent(int i)
{
   if(i<0||i>=10)return(false);
   g_RG_ST_Events[i].enabled=!g_RG_ST_Events[i].enabled;
   GlobalVariableSet(RG_ST_GV(i,"E"),g_RG_ST_Events[i].enabled?1.0:0.0);
   RG_ST_SaveFile();
   return(g_RG_ST_Events[i].enabled);
}

// Switch ALL Special Times on/off at once. Single-event states are not touched.
void RG_SpecialTimesSetMaster(bool on)
{
   GlobalVariableSet(RG_ST_MasterGV(),on?1.0:0.0);
   RG_ST_SaveFile();
   g_RG_ST_LastMinute=-1; // force a full redraw when switched back on
   if(on)
   {
      g_RG_ST_MasterWasOff=false;
      RG_SpecialTimesUpdate();
   }
   else
   {
      RG_ST_MasterBlocked();
   }
   ChartRedraw();
}

void RG_ST_LoadEvents()
{
   g_RG_ST_DisplayWindowMode=RG_ST_DisplayWindow;
   g_RG_ST_LabelDisplayMode=RG_ST_LabelMode;

   string wgv=RG_ST_ModeGV("WINDOW");
   string lgv=RG_ST_ModeGV("LABEL");
   if(GlobalVariableCheck(wgv))
   {
      int v=(int)GlobalVariableGet(wgv);
      if(v==RG_ST_DISPLAY_MAIN_CHART || v==RG_ST_DISPLAY_FIRST_INDICATOR)
         g_RG_ST_DisplayWindowMode=(RG_ST_DisplayWindowMode)v;
   }
   if(GlobalVariableCheck(lgv))
   {
      int v2=(int)GlobalVariableGet(lgv);
      if(v2==RG_ST_LABEL_TIME_AND_LABEL || v2==RG_ST_LABEL_TIME_ONLY)
         g_RG_ST_LabelDisplayMode=(RG_ST_LabelDisplayMode)v2;
   }

   string tt[10]; string ll[10]; color cc[10]; bool ee[10];
   tt[0]=RG_ST_01_Time; ll[0]=RG_ST_01_Label; cc[0]=RG_ST_01_Color; ee[0]=RG_ST_01_Enable;
   tt[1]=RG_ST_02_Time; ll[1]=RG_ST_02_Label; cc[1]=RG_ST_02_Color; ee[1]=RG_ST_02_Enable;
   tt[2]=RG_ST_03_Time; ll[2]=RG_ST_03_Label; cc[2]=RG_ST_03_Color; ee[2]=RG_ST_03_Enable;
   tt[3]=RG_ST_04_Time; ll[3]=RG_ST_04_Label; cc[3]=RG_ST_04_Color; ee[3]=RG_ST_04_Enable;
   tt[4]=RG_ST_05_Time; ll[4]=RG_ST_05_Label; cc[4]=RG_ST_05_Color; ee[4]=RG_ST_05_Enable;
   tt[5]=RG_ST_06_Time; ll[5]=RG_ST_06_Label; cc[5]=RG_ST_06_Color; ee[5]=RG_ST_06_Enable;
   tt[6]=RG_ST_07_Time; ll[6]=RG_ST_07_Label; cc[6]=RG_ST_07_Color; ee[6]=RG_ST_07_Enable;
   tt[7]=RG_ST_08_Time; ll[7]=RG_ST_08_Label; cc[7]=RG_ST_08_Color; ee[7]=RG_ST_08_Enable;
   tt[8]=RG_ST_09_Time; ll[8]=RG_ST_09_Label; cc[8]=RG_ST_09_Color; ee[8]=RG_ST_09_Enable;
   tt[9]=RG_ST_10_Time; ll[9]=RG_ST_10_Label; cc[9]=RG_ST_10_Color; ee[9]=RG_ST_10_Enable;

   for(int i=0;i<10;i++)
   {
      int mins=-1;
      RG_ST_ParseTime(tt[i],mins);
      g_RG_ST_Events[i].enabled=ee[i];
      g_RG_ST_Events[i].hhmm=RG_ST_TimeText(mins);
      g_RG_ST_Events[i].label=ll[i];
      g_RG_ST_Events[i].textColor=cc[i];
      g_RG_ST_Events[i].minutes=mins;

      string k=RG_ST_GV(i,"E"); if(GlobalVariableCheck(k)) g_RG_ST_Events[i].enabled=(GlobalVariableGet(k)>0.5);
      k=RG_ST_GV(i,"C"); if(GlobalVariableCheck(k)) g_RG_ST_Events[i].textColor=(color)((int)GlobalVariableGet(k));
   }

   // Times / labels / colours / ON-OFF saved from the panel win.
   RG_ST_LoadFile();
}

bool RG_ST_TimeframeAllowed()
{
   int tf=Period();
   return(tf==PERIOD_M1 || tf==PERIOD_M5 || tf==PERIOD_M15);
}

//====================================================
// LINES DELETED BY THE TRADER STAY DELETED
//
// A vertical line / label deleted by hand (Delete or Backspace) is remembered
// per event and day, so the updater (and a re-attached EA) does not draw it
// again. RiskGuard's own deletions (redraw every minute, clear past, event OFF)
// are not remembered.
//====================================================

uint g_RG_ST_SelfDeleteTick=0;

void RG_ST_MarkSelfDelete()
{
   g_RG_ST_SelfDeleteTick=GetTickCount();
}

string RG_ST_DelKey(int event1,string suffix)
{
   return("RGSTD_"+IntegerToString(event1)+"_"+suffix);
}

bool RG_ST_UserDeleted(int event1,string suffix)
{
   return(GlobalVariableCheck(RG_ST_DelKey(event1,suffix)));
}

// Called for every deleted chart object. Returns true when it was a Special
// Times object.
bool RG_ST_HandleObjectDelete(string name)
{
   string prefix="";
   string other="";

   if(StringFind(name,RG_ST_MARK_PREFIX,0)==0)
   {
      prefix=RG_ST_MARK_PREFIX;
      other=RG_ST_EVENT_PREFIX;
   }
   else if(StringFind(name,RG_ST_EVENT_PREFIX,0)==0)
   {
      prefix=RG_ST_EVENT_PREFIX;
      other=RG_ST_MARK_PREFIX;
   }
   else
      return(false);

   // Our own redraw / cleanup: nothing to remember.
   if(GetTickCount()-g_RG_ST_SelfDeleteTick<2500)
      return(true);

   string rest=StringSubstr(name,StringLen(prefix));
   int us=StringFind(rest,"_",0);

   if(us<=0)
      return(true);

   int event1=(int)StringToInteger(StringSubstr(rest,0,us));
   string suffix=StringSubstr(rest,us+1);

   if(event1<1 || event1>10 || StringLen(suffix)!=8)
      return(true);

   GlobalVariableSet(RG_ST_DelKey(event1,suffix),1.0);

   // The line and its label go together.
   string companion=other+IntegerToString(event1)+"_"+suffix;

   if(ObjectFind(0,companion)>=0)
   {
      RG_ST_MarkSelfDelete();
      ObjectDelete(0,companion);
   }

   return(true);
}

void RG_ST_DeleteObjects()
{
   RG_ST_MarkSelfDelete();

   // Remove all objects owned by Special Times from EVERY chart subwindow,
   // including dated historical occurrences. Objects in indicator windows must
   // also be deleted when the timeframe is not allowed. This is used only when the feature is disabled or hidden
   // by the project's timeframe rules, or when the user explicitly resets it.
   for(int n=ObjectsTotal(0,-1,-1)-1;n>=0;n--)
   {
      string name=ObjectName(0,n,-1,-1);
      if(StringFind(name,RG_ST_PREFIX,0)==0) ObjectDelete(0,name);
   }
}

bool RG_ST_CreateBar()
{
   // RG-067-014: bottom bar removed. Special Times are drawn directly
   // on the chart as native vertical time lines.
   return(true);
}

bool RG_ST_EventDateTime(int minutes,datetime &dt)
{
   if(minutes<0 || minutes>1439)return(false);
   datetime now=TimeCurrent();
   int secIntoDay=TimeHour(now)*3600+TimeMinute(now)*60+TimeSeconds(now);
   datetime todayStart=now-secIntoDay;
   dt=todayStart+(minutes*60);
   return(dt>0);
}

bool RG_ST_GetXForTime(datetime eventTime,int &x)
{
   int width=(int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS,0);
   if(width<=0)return(false);
   double price=Bid;
   if(price<=0) price=MarketInfo(Symbol(),MODE_BID);
   int yy=0,xx=0;
   if(!ChartTimePriceToXY(0,0,eventTime,price,xx,yy)) return(false);
   x=xx;
   return(x>=0 && x<=width);
}

int RG_ST_LabelWidth(string text)
{
   int n=StringLen(text);
   int w=44+(n*5);
   if(w<78) w=78;
   if(w>150) w=150;
   return(w);
}

string RG_ST_DateSuffix(datetime dt)
{
   return(IntegerToString(TimeYear(dt))+StringFormat("%02d",TimeMonth(dt))+StringFormat("%02d",TimeDay(dt)));
}

void RG_ST_DeleteEventObject(int i)
{
   RG_ST_MarkSelfDelete();

   // Historical occurrences are date-suffixed; stale ones are pruned in DrawEvents.
   string baseA=RG_ST_EVENT_PREFIX+IntegerToString(i+1)+"_";
   string baseB=RG_ST_MARK_PREFIX+IntegerToString(i+1)+"_";
   for(int n=ObjectsTotal(0,-1,-1)-1;n>=0;n--)
   {
      string name=ObjectName(0,n,-1,-1);
      if(StringFind(name,baseA,0)==0 || StringFind(name,baseB,0)==0) ObjectDelete(0,name);
   }
}

void RG_ST_DrawEvents()
{
   if(!RG_ST_TimeframeAllowed()) { RG_ST_DeleteObjects(); return; }

   datetime now=TimeCurrent();
   int secIntoDay=TimeHour(now)*3600+TimeMinute(now)*60+TimeSeconds(now);
   datetime todayStart=now-secIntoDay;
   datetime oldestDay=todayStart-6*86400; // keep today plus the previous six days
   datetime cutoff=todayStart-7*86400;    // weekly cleanup boundary

   // Cleared history: anything dated before the clear day is removed as well.
   if(g_RG_ST_ClearedBeforeKey>10000000)
   {
      datetime clearedDay=StringToTime(StringFormat("%04d.%02d.%02d",
                          g_RG_ST_ClearedBeforeKey/10000,
                          (g_RG_ST_ClearedBeforeKey/100)%100,
                          g_RG_ST_ClearedBeforeKey%100));
      if(clearedDay>cutoff) cutoff=clearedDay;
   }

   RG_ST_MarkSelfDelete();

   // Remove only dated Special Times objects older than the seven-day retention
   // window. Do not remove an event merely because its scheduled time has passed.
   for(int n=ObjectsTotal(0,-1,-1)-1;n>=0;n--)
   {
      string obj=ObjectName(0,n,-1,-1);
      if(StringFind(obj,RG_ST_EVENT_PREFIX,0)!=0 && StringFind(obj,RG_ST_MARK_PREFIX,0)!=0) continue;
      int nameLen=StringLen(obj);
      if(nameLen<8) { ObjectDelete(0,obj); continue; }
      string ds=StringSubstr(obj,nameLen-8,8);
      if(StringLen(ds)==8)
      {
         int yy=(int)StringToInteger(StringSubstr(ds,0,4));
         int mm=(int)StringToInteger(StringSubstr(ds,4,2));
         int dd=(int)StringToInteger(StringSubstr(ds,6,2));
         if(yy>1970 && mm>=1 && mm<=12 && dd>=1 && dd<=31)
         {
            string dateText=StringFormat("%04d.%02d.%02d",yy,mm,dd);
            datetime objectDay=StringToTime(dateText);
            if(objectDay>0 && objectDay<cutoff) ObjectDelete(0,obj);
         }
      }
   }

   for(int i=0;i<10;i++)
   {
      if(!g_RG_ST_Events[i].enabled) { RG_ST_DeleteEventObject(i); continue; }
      for(int day=0;day<7;day++)
      {
         datetime dayStart=todayStart-day*86400;
         if(g_RG_ST_ClearedBeforeKey>0 && RG_ST_DayKeyOf(dayStart)<g_RG_ST_ClearedBeforeKey) continue;
         datetime dt=dayStart+g_RG_ST_Events[i].minutes*60;
         if(dt<oldestDay || dt>now+86400) continue;
         string suffix=RG_ST_DateSuffix(dt);

         // Deleted by the trader: stays deleted.
         if(RG_ST_UserDeleted(i+1,suffix))
            continue;

         string mark=RG_ST_MARK_PREFIX+IntegerToString(i+1)+"_"+suffix;
         string name=RG_ST_EVENT_PREFIX+IntegerToString(i+1)+"_"+suffix;
         int targetWindow=(g_RG_ST_DisplayWindowMode==RG_ST_DISPLAY_FIRST_INDICATOR ? 1 : 0);
         if(ObjectFind(0,mark)<0) ObjectCreate(0,mark,OBJ_VLINE,targetWindow,dt,0);
         else ObjectSetInteger(0,mark,OBJPROP_TIME1,dt);
         ObjectSetInteger(0,mark,OBJPROP_COLOR,RG_ST_DimColor(g_RG_ST_Events[i].textColor));
         ObjectSetInteger(0,mark,OBJPROP_STYLE,STYLE_SOLID);
         ObjectSetInteger(0,mark,OBJPROP_WIDTH,1);
         ObjectSetInteger(0,mark,OBJPROP_SELECTABLE,false);
         ObjectSetInteger(0,mark,OBJPROP_SELECTED,false);
         ObjectSetInteger(0,mark,OBJPROP_HIDDEN,true);
         ObjectSetInteger(0,mark,OBJPROP_BACK,true);
         ObjectSetInteger(0,mark,OBJPROP_ZORDER,100);

         double topPrice=WindowPriceMax(targetWindow);
         double bottomPrice=WindowPriceMin(targetWindow);
         if(topPrice<=bottomPrice) continue;
         // All Special Times labels share ONE height (no per-event stagger).
         double range=topPrice-bottomPrice;
         double labelPrice=bottomPrice+(range*0.04);
         string display=(g_RG_ST_LabelDisplayMode==RG_ST_LABEL_TIME_ONLY ?
                         RG_ST_TimeText(g_RG_ST_Events[i].minutes) :
                         g_RG_ST_Events[i].label+" "+RG_ST_TimeText(g_RG_ST_Events[i].minutes));
         if(ObjectFind(0,name)<0) ObjectCreate(0,name,OBJ_TEXT,targetWindow,dt,labelPrice);
         else { ObjectSetInteger(0,name,OBJPROP_TIME1,dt); ObjectSetDouble(0,name,OBJPROP_PRICE1,labelPrice); }
         ObjectSetString(0,name,OBJPROP_TEXT,display);
         ObjectSetString(0,name,OBJPROP_FONT,RG_ST_Font);
         ObjectSetInteger(0,name,OBJPROP_FONTSIZE,RG_ST_FontSize<7?7:RG_ST_FontSize);
         ObjectSetInteger(0,name,OBJPROP_COLOR,g_RG_ST_Events[i].textColor);
         ObjectSetInteger(0,name,OBJPROP_ANCHOR,ANCHOR_LEFT_LOWER);
         ObjectSetDouble(0,name,OBJPROP_ANGLE,90.0);
         ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
         ObjectSetInteger(0,name,OBJPROP_SELECTED,false);
         ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
         // HAMI10zO: BACK=true. With BACK=false the vertical time label was drawn
         // ABOVE older panel objects, so a letter of it peeked out between the
         // SPECIAL TIMES and ALL ON buttons (reported by the user).
         ObjectSetInteger(0,name,OBJPROP_BACK,true);
         ObjectSetInteger(0,name,OBJPROP_ZORDER,120);
      }
   }
}

void RG_SpecialTimesInit()
{
   RG_ST_LoadEvents();
   // Keep the user's clear-history action permanently (across MT4/EA restarts
   // and new days): the stored value is the first day that may be drawn.
   string clearedKey=RG_ST_PastClearedGV();
   g_RG_ST_ClearedBeforeKey=(GlobalVariableCheck(clearedKey) ? (int)GlobalVariableGet(clearedKey) : 0);
   g_RG_ST_Initialized=true;
   if(RG_ST_MasterBlocked()) return;
   if(!RG_ST_Enable || !RG_ST_TimeframeAllowed()){RG_ST_DeleteObjects();return;}
   RG_ST_DrawEvents();
   g_RG_ST_LastWidth=(int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS,0);
   g_RG_ST_LastHeight=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,0);
   g_RG_ST_LastMinute=TimeMinute(TimeCurrent());
   ChartRedraw();
}

// Speed: the periodic updaters (OnTick / OnTimer) call
// RG_SpecialTimesUpdateThrottled(), so the heavy redraw of the event lines
// (object scan + ~1000 property writes) runs at most every 500 ms instead of
// on every tick. Calls caused by a user action use RG_SpecialTimesUpdate() and
// update immediately.
uint g_RG_ST_LastDrawTick=0;
bool g_RG_ST_Throttle=false;

void RG_SpecialTimesUpdateThrottled();

void RG_SpecialTimesUpdate()
{
   g_RG_ST_Throttle=false;
   RG_SpecialTimesUpdateCore();
}

void RG_SpecialTimesUpdateThrottled()
{
   g_RG_ST_Throttle=true;
   RG_SpecialTimesUpdateCore();
   g_RG_ST_Throttle=false;
}

void RG_SpecialTimesUpdateCore()
{
   if(!g_RG_ST_Initialized){RG_SpecialTimesInit();return;}
   if(RG_ST_MasterBlocked()) return;
   if(!RG_ST_Enable || !RG_ST_TimeframeAllowed()){RG_ST_DeleteObjects();return;}
   int w=(int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS,0);
   int h=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,0);
   int m=TimeMinute(TimeCurrent());
   if(w!=g_RG_ST_LastWidth||h!=g_RG_ST_LastHeight||m!=g_RG_ST_LastMinute)
   {
      g_RG_ST_LastWidth=w;g_RG_ST_LastHeight=h;g_RG_ST_LastMinute=m;
      RG_ST_DeleteObjects();RG_ST_DrawEvents();g_RG_ST_LastDrawTick=GetTickCount();ChartRedraw();return;
   }
   uint nowTick=GetTickCount();
   if(g_RG_ST_Throttle && g_RG_ST_LastDrawTick!=0 && (uint)(nowTick-g_RG_ST_LastDrawTick)<500) return;
   g_RG_ST_LastDrawTick=nowTick;
   RG_ST_DrawEvents();
}


// Delete historical Special Times occurrences before today. Today's and future
// occurrences remain and will be recreated by the normal updater if needed.
void RG_SpecialTimesClearPast()
{
   RG_ST_MarkSelfDelete();

   datetime now=TimeCurrent();
   int secIntoDay=TimeHour(now)*3600+TimeMinute(now)*60+TimeSeconds(now);
   datetime todayStart=now-secIntoDay;

   // Persistent cutoff (stored, no expiry): otherwise the normal updater, or the
   // next start of MT4, recreates the deleted historical objects.
   g_RG_ST_ClearedBeforeKey=RG_ST_TodayKey();
   GlobalVariableSet(RG_ST_PastClearedGV(),(double)g_RG_ST_ClearedBeforeKey);

   for(int n=ObjectsTotal(0,-1,-1)-1;n>=0;n--)
   {
      string obj=ObjectName(0,n,-1,-1);
      if(StringFind(obj,RG_ST_EVENT_PREFIX,0)!=0 && StringFind(obj,RG_ST_MARK_PREFIX,0)!=0) continue;
      int nameLen=StringLen(obj);
      if(nameLen<8) continue;
      string ds=StringSubstr(obj,nameLen-8,8);
      int yy=(int)StringToInteger(StringSubstr(ds,0,4));
      int mm=(int)StringToInteger(StringSubstr(ds,4,2));
      int dd=(int)StringToInteger(StringSubstr(ds,6,2));
      if(yy<1971 || mm<1 || mm>12 || dd<1 || dd>31) continue;
      datetime objectDay=StringToTime(StringFormat("%04d.%02d.%02d",yy,mm,dd));
      if(objectDay>0 && objectDay<todayStart) ObjectDelete(0,obj);
   }
   ChartRedraw();
}

void RG_SpecialTimesDelete(){RG_ST_DeleteObjects();g_RG_ST_Initialized=false;ChartRedraw();}

#endif
