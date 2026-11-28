#ifndef __RG_RUNTIME_MQH__
#define __RG_RUNTIME_MQH__

#include <RG_Settings.mqh>

//====================================================
// ACCOUNT-WIDE SETTINGS PERSISTENCE
//
// Max Open Positions and Max Lot are account-wide.  The FIXED LOT is stored
// per account AND per symbol (each symbol keeps its own lot, so changing it on
// one symbol never changes another).  Everything survives chart/symbol
// changes and terminal restarts.  Per-chart LASTINPUT
// values let an intentional change in the MT4 Inputs dialog update
// the shared value without allowing another chart with default Inputs
// to overwrite it.
//====================================================
string RG_RuntimeAccountKey(string suffix)
{
   return("RG_ACCOUNT_SETTINGS_"+IntegerToString(AccountNumber())+"_"+suffix);
}

// Per-symbol fixed-lot key. GlobalVariable names are limited to 63 characters,
// so a very long symbol name is cut to fit.
string RG_RuntimeFixedLotKey()
{
   string base=RG_RuntimeAccountKey("FIXED_LOT_");
   string sym=Symbol();
   int room=63-StringLen(base);
   if(room<1) room=1;
   if(StringLen(sym)>room) sym=StringSubstr(sym,0,room);
   return(base+sym);
}

// Starting lot for a symbol that has no lot of its own yet: the old
// account-wide value (kept for upgrades), otherwise the Input default.
double RG_RuntimeFixedLotSeed()
{
   string legacy=RG_RuntimeAccountKey("FIXED_LOT");
   if(GlobalVariableCheck(legacy))
   {
      double v=GlobalVariableGet(legacy);
      if(v>0.0) return(v);
   }
   return(FixedLot);
}

void RG_RuntimePersistFixedLot(double value)
{
   if(value<=0.0) return;
   GlobalVariableSet(RG_RuntimeFixedLotKey(),value);
}

void RG_RuntimePersistMaxOpenPositions(int value)
{
   if(value<1) return;
   GlobalVariableSet(RG_RuntimeAccountKey("MAX_OPEN_POSITIONS"),(double)value);
}

void RG_RuntimePersistMaxLot(double value)
{
   if(value<=0.0) return;
   GlobalVariableSet(RG_RuntimeAccountKey("MAX_LOT"),value);
}


//====================================================
// RiskGuard MT4
// Runtime state
//
// Runtime is initialized once from Input defaults.
// Preview values are independent from live market ticks.
//
// BUY / SELL = create one frozen preview
// SET        = accept preview + send selected market order
// CANCEL     = clear preview without sending
//====================================================

double g_RG_FixedLot   = 0.0;
ENUM_RG_RISK_MODE g_RG_RiskMode = RG_RISK_LOT;
double g_RG_RiskValue = 0.0;
double g_RG_RiskPercentValue = 1.0;
double g_RG_RiskDollarValue  = 5.0;
int    g_RG_StopLoss   = 0;
int    g_RG_TakeProfit = 0;

// Live copies of MT4 Inputs. Operational modules consume these values
// so an input change is propagated immediately on the next timer/tick.
int    g_RG_MaxOpenPositions = 1;
double g_RG_MaxLot = 5.0;
int    g_RG_RiskFreeTriggerPips = 400;
bool   g_RG_UseStopLoss = true;
bool   g_RG_UseTakeProfit = true;
int    g_RG_ATRPeriod = 14;
double g_RG_ATRMultiplier = 1.0;
double g_RG_InitialRR = 2.0;
ENUM_RG_LOT_MODE g_RG_LotMode = LOT_FIXED;
ENUM_RG_PL_PERIOD g_RG_PanelPLPeriod = RG_PL_TODAY;
int    g_RG_MagicNumber = 29006;
bool   g_RG_AllowBuy = true;
bool   g_RG_AllowSell = true;

bool g_RG_RuntimeReady     = false;
bool g_RG_SettingsApplied = false;

// Performance guard: account-wide settings are synchronized at most once
// per timer interval. This function may still be called from GUI/tick code,
// but it performs no GlobalVariable I/O until the interval has elapsed.
uint g_RG_LastAccountSyncMs = 0;

int  g_RG_PreviewDirection = 0;
bool g_RG_PreviewActive = false;

double g_RG_PreviewEntry = 0.0;
double g_RG_PreviewSL    = 0.0;
double g_RG_PreviewTP    = 0.0;   // TP1 = nearest take profit

// Multi-TP Preview state.
// TP1 is g_RG_PreviewTP (kept for backwards compatibility).
// A price of 0.0 means "this level does not exist / was deleted".
double g_RG_PreviewTP2   = 0.0;
double g_RG_PreviewTP3   = 0.0;
int    g_RG_PreviewTPClose[3];    // % of initial volume closed at TPn
int    g_RG_PreviewTPAction[3];   // ENUM_RG_TP_SL_ACTION applied at TPn
bool   g_RG_PreviewTPTrail[3];    // arm Trailing at TPn

// Distance of each TP from Entry in broker POINTS (set by ApplyPreview).
int    g_RG_TPPoints[3];

bool g_RG_PreviewUsePips = false;

void RG_RuntimeLoadTPDefaults();

//====================================================
// Preview persistence across chart timeframe changes
//====================================================

string RG_RuntimePreviewGVPrefix()
{
   return("RiskGuard.Preview."+IntegerToString((int)ChartID())+"."+Symbol()+".");
}

void RG_RuntimeSavePreviewSnapshot()
{
   if(!RG_RuntimePreviewActive())
      return;

   string p=RG_RuntimePreviewGVPrefix();

   GlobalVariableSet(p+"active",1.0);
   GlobalVariableSet(p+"direction",(double)RG_RuntimePreviewDirection());
   GlobalVariableSet(p+"entry",RG_RuntimePreviewEntry());
   GlobalVariableSet(p+"sl",RG_RuntimePreviewSL());
   GlobalVariableSet(p+"tp",RG_RuntimePreviewTP());
   GlobalVariableSet(p+"usepips",RG_RuntimePreviewUsePips()?1.0:0.0);
   GlobalVariableSet(p+"riskmode",(double)RG_RuntimeRiskMode());
   GlobalVariableSet(p+"riskvalue",RG_RuntimeRiskValue());
   GlobalVariableSet(p+"riskpercent",g_RG_RiskPercentValue);
   GlobalVariableSet(p+"riskdollar",g_RG_RiskDollarValue);
   GlobalVariableSet(p+"fixedlot",RG_RuntimeFixedLot());
   GlobalVariableSet(p+"slpoints",(double)RG_RuntimeStopLoss());
   GlobalVariableSet(p+"tppoints",(double)RG_RuntimeTakeProfit());

   // Multi-TP state
   GlobalVariableSet(p+"tp2",g_RG_PreviewTP2);
   GlobalVariableSet(p+"tp3",g_RG_PreviewTP3);
   for(int i=0;i<3;i++)
   {
      string n=IntegerToString(i+1);
      GlobalVariableSet(p+"tpc"+n,(double)g_RG_PreviewTPClose[i]);
      GlobalVariableSet(p+"tpa"+n,(double)g_RG_PreviewTPAction[i]);
      GlobalVariableSet(p+"tpt"+n,g_RG_PreviewTPTrail[i]?1.0:0.0);
   }
}

bool RG_RuntimeRestorePreviewSnapshot()
{
   string p=RG_RuntimePreviewGVPrefix();

   if(!GlobalVariableCheck(p+"active") ||
      GlobalVariableGet(p+"active")<0.5)
      return(false);

   int direction=(int)GlobalVariableGet(p+"direction");
   double entry=GlobalVariableGet(p+"entry");
   double sl=GlobalVariableGet(p+"sl");
   double tp=GlobalVariableGet(p+"tp");

   if((direction!=OP_BUY && direction!=OP_SELL) || entry<=0.0)
      return(false);

   RG_RuntimeInit();

   if(GlobalVariableCheck(p+"riskmode"))
      g_RG_RiskMode=(ENUM_RG_RISK_MODE)(int)GlobalVariableGet(p+"riskmode");
   if(GlobalVariableCheck(p+"riskpercent"))
      g_RG_RiskPercentValue=GlobalVariableGet(p+"riskpercent");
   if(GlobalVariableCheck(p+"riskdollar"))
      g_RG_RiskDollarValue=GlobalVariableGet(p+"riskdollar");
   if(GlobalVariableCheck(p+"riskvalue"))
      g_RG_RiskValue=GlobalVariableGet(p+"riskvalue");
   else
      g_RG_RiskValue=(g_RG_RiskMode==RG_RISK_PERCENT ? g_RG_RiskPercentValue : (g_RG_RiskMode==RG_RISK_DOLLAR ? g_RG_RiskDollarValue : g_RG_FixedLot));
   if(GlobalVariableCheck(p+"fixedlot"))
      g_RG_FixedLot=GlobalVariableGet(p+"fixedlot");
   if(GlobalVariableCheck(p+"slpoints"))
      g_RG_StopLoss=(int)GlobalVariableGet(p+"slpoints");
   if(GlobalVariableCheck(p+"tppoints"))
      g_RG_TakeProfit=(int)GlobalVariableGet(p+"tppoints");

   g_RG_PreviewDirection=direction;
   g_RG_PreviewActive=true;
   g_RG_PreviewEntry=entry;
   g_RG_PreviewSL=sl;
   g_RG_PreviewTP=tp;
   g_RG_PreviewUsePips=(GlobalVariableCheck(p+"usepips") && GlobalVariableGet(p+"usepips")>0.5);
   g_RG_SettingsApplied=false;

   // Multi-TP state (defaults first, then whatever was saved)
   RG_RuntimeLoadTPDefaults();
   g_RG_PreviewTP2=(GlobalVariableCheck(p+"tp2") ? GlobalVariableGet(p+"tp2") : 0.0);
   g_RG_PreviewTP3=(GlobalVariableCheck(p+"tp3") ? GlobalVariableGet(p+"tp3") : 0.0);
   for(int i=0;i<3;i++)
   {
      string n=IntegerToString(i+1);
      if(GlobalVariableCheck(p+"tpc"+n)) g_RG_PreviewTPClose[i]=(int)MathRound(GlobalVariableGet(p+"tpc"+n));
      if(GlobalVariableCheck(p+"tpa"+n)) g_RG_PreviewTPAction[i]=(int)MathRound(GlobalVariableGet(p+"tpa"+n));
      if(GlobalVariableCheck(p+"tpt"+n)) g_RG_PreviewTPTrail[i]=(GlobalVariableGet(p+"tpt"+n)>0.5);
   }

   return(true);
}

void RG_RuntimeClearPreviewSnapshot()
{
   string p=RG_RuntimePreviewGVPrefix();

   GlobalVariableDel(p+"active");
   GlobalVariableDel(p+"direction");
   GlobalVariableDel(p+"entry");
   GlobalVariableDel(p+"sl");
   GlobalVariableDel(p+"tp");
   GlobalVariableDel(p+"usepips");
   GlobalVariableDel(p+"riskmode");
   GlobalVariableDel(p+"riskvalue");
   GlobalVariableDel(p+"riskpercent");
   GlobalVariableDel(p+"riskdollar");
   GlobalVariableDel(p+"fixedlot");
   GlobalVariableDel(p+"slpoints");
   GlobalVariableDel(p+"tppoints");

   GlobalVariableDel(p+"tp2");
   GlobalVariableDel(p+"tp3");
   for(int i=0;i<3;i++)
   {
      string n=IntegerToString(i+1);
      GlobalVariableDel(p+"tpc"+n);
      GlobalVariableDel(p+"tpa"+n);
      GlobalVariableDel(p+"tpt"+n);
   }
}

//====================================================
// PIP helpers for user-configured distance Inputs
//====================================================
// All user-facing distance Inputs are PIPs. Runtime keeps SL/TP
// internally as broker POINTS for compatibility with existing sizing/trade code.
double RG_RuntimePipSize()
{
   double point=MarketInfo(Symbol(),MODE_POINT);
   int digits=(int)MarketInfo(Symbol(),MODE_DIGITS);
   if(point<=0.0) return(0.0);
   return((digits==3 || digits==5) ? point*10.0 : point);
}

int RG_RuntimePipsToPoints(double pips)
{
   double pip=RG_RuntimePipSize();
   double point=MarketInfo(Symbol(),MODE_POINT);
   if(pips<=0.0 || pip<=0.0 || point<=0.0) return(0);
   return((int)MathRound((pips*pip)/point));
}

double RG_RuntimePointsToPips(double points)
{
   double pip=RG_RuntimePipSize();
   double point=MarketInfo(Symbol(),MODE_POINT);
   if(points<0.0 || pip<=0.0 || point<=0.0) return(0.0);
   return(points*point/pip);
}

//====================================================
// Init
//====================================================

// Called from OnInit so changing EA Inputs and pressing OK
// immediately reloads the input values without requiring a
// complete terminal restart.
void RG_RuntimeResetForInputs()
{
   g_RG_RuntimeReady=false;
   g_RG_SettingsApplied=false;
   g_RG_LastAccountSyncMs=0;

   string lotKey=RG_RuntimeFixedLotKey();
   string maxKey=RG_RuntimeAccountKey("MAX_OPEN_POSITIONS");
   string lastLotKey=RG_RuntimeAccountKey("LASTINPUT_LOT_"+IntegerToString((int)ChartID()));
   string lastMaxKey=RG_RuntimeAccountKey("LASTINPUT_MAX_"+IntegerToString((int)ChartID()));
   string lastMaxLotKey=RG_RuntimeAccountKey("LASTINPUT_MAXLOT_"+IntegerToString((int)ChartID()));
   string maxLotKey=RG_RuntimeAccountKey("MAX_LOT");

   // FixedLot: if this chart's Input changed since its last initialization,
   // treat that as an intentional user change and publish it account-wide.
   // Otherwise an existing account value wins over the chart's default.
   if(GlobalVariableCheck(lastLotKey) && MathAbs(FixedLot-GlobalVariableGet(lastLotKey))>0.0000001)
   {
      if(FixedLot>0.0) GlobalVariableSet(lotKey,FixedLot);
   }
   else if(!GlobalVariableCheck(lotKey))
   {
      double seedLot=RG_RuntimeFixedLotSeed();
      if(seedLot>0.0) GlobalVariableSet(lotKey,seedLot);
   }

   // MaxOpenPositions uses the same intentional-input-change rule.
   if(GlobalVariableCheck(lastMaxKey) && MaxOpenPositions!=(int)GlobalVariableGet(lastMaxKey))
   {
      if(MaxOpenPositions>0) GlobalVariableSet(maxKey,(double)MaxOpenPositions);
   }
   else if(!GlobalVariableCheck(maxKey) && MaxOpenPositions>0)
   {
      GlobalVariableSet(maxKey,(double)MaxOpenPositions);
   }

   // MaxLot is also account-wide.  Only a real change in this chart's
   // Input may publish a new value; a newly opened chart must not overwrite
   // the account value with its default.
   if(GlobalVariableCheck(lastMaxLotKey) && MathAbs(MaxLot-GlobalVariableGet(lastMaxLotKey))>0.0000001)
   {
      if(MaxLot>0.0) GlobalVariableSet(maxLotKey,MaxLot);
   }
   else if(!GlobalVariableCheck(maxLotKey) && MaxLot>0.0)
   {
      GlobalVariableSet(maxLotKey,MaxLot);
   }

   GlobalVariableSet(lastLotKey,FixedLot);
   GlobalVariableSet(lastMaxKey,(double)MaxOpenPositions);
   GlobalVariableSet(lastMaxLotKey,MaxLot);

   if(GlobalVariableCheck(lotKey)) g_RG_FixedLot=GlobalVariableGet(lotKey);
   else g_RG_FixedLot=RG_RuntimeFixedLotSeed();

   if(GlobalVariableCheck(maxKey)) g_RG_MaxOpenPositions=(int)MathRound(GlobalVariableGet(maxKey));
   else g_RG_MaxOpenPositions=MaxOpenPositions;

   if(GlobalVariableCheck(maxLotKey)) g_RG_MaxLot=GlobalVariableGet(maxLotKey);
   else g_RG_MaxLot=MaxLot;

   g_RG_RiskMode=DefaultRiskMode;
   g_RG_RiskPercentValue=1.0;
   g_RG_RiskDollarValue=5.0;
   g_RG_RiskValue=(DefaultRiskMode==RG_RISK_PERCENT ? g_RG_RiskPercentValue : (DefaultRiskMode==RG_RISK_DOLLAR ? g_RG_RiskDollarValue : g_RG_FixedLot));
}

// Detect a deliberate change made in this chart's Inputs and publish it
// account-wide.  A different chart whose Inputs still contain their old
// defaults must NOT overwrite the shared value.  After the check, every chart
// reloads the shared account value so the panel updates without a terminal
// restart.
void RG_RuntimeSyncAccountInputs()
{
   // Keep account-wide settings synchronized without doing terminal
   // GlobalVariable I/O on every tick. This is especially important when
   // several RiskGuard charts are open at the same time.
   uint now=GetTickCount();
   if(g_RG_LastAccountSyncMs!=0 && (uint)(now-g_RG_LastAccountSyncMs)<750)
      return;
   g_RG_LastAccountSyncMs=now;

   string lotKey=RG_RuntimeFixedLotKey();
   string maxKey=RG_RuntimeAccountKey("MAX_OPEN_POSITIONS");
   string lastLotKey=RG_RuntimeAccountKey("LASTINPUT_LOT_"+IntegerToString((int)ChartID()));
   string lastMaxKey=RG_RuntimeAccountKey("LASTINPUT_MAX_"+IntegerToString((int)ChartID()));
   string lastMaxLotKey=RG_RuntimeAccountKey("LASTINPUT_MAXLOT_"+IntegerToString((int)ChartID()));
   string maxLotKey=RG_RuntimeAccountKey("MAX_LOT");

   bool lotChanged=false;
   bool maxChanged=false;
   bool maxLotChanged=false;

   bool hasLastLot=GlobalVariableCheck(lastLotKey);
   bool hasLastMax=GlobalVariableCheck(lastMaxKey);
   bool hasLastMaxLot=GlobalVariableCheck(lastMaxLotKey);

   if(hasLastLot)
      lotChanged=(MathAbs(FixedLot-GlobalVariableGet(lastLotKey))>0.0000001);
   else
      GlobalVariableSet(lastLotKey,FixedLot);

   if(hasLastMax)
      maxChanged=(MaxOpenPositions!=(int)MathRound(GlobalVariableGet(lastMaxKey)));
   else
      GlobalVariableSet(lastMaxKey,(double)MaxOpenPositions);

   if(hasLastMaxLot)
      maxLotChanged=(MathAbs(MaxLot-GlobalVariableGet(lastMaxLotKey))>0.0000001);
   else
      GlobalVariableSet(lastMaxLotKey,MaxLot);

   // Only publish a value when this chart's Inputs actually changed.
   if(lotChanged && FixedLot>0.0)
      GlobalVariableSet(lotKey,FixedLot);

   if(maxChanged && MaxOpenPositions>0)
      GlobalVariableSet(maxKey,(double)MaxOpenPositions);

   if(maxLotChanged && MaxLot>0.0)
      GlobalVariableSet(maxLotKey,MaxLot);

   // Update per-chart snapshots only after a real change or first creation.
   if(lotChanged || !hasLastLot)
      GlobalVariableSet(lastLotKey,FixedLot);

   if(maxChanged || !hasLastMax)
      GlobalVariableSet(lastMaxKey,(double)MaxOpenPositions);

   if(maxLotChanged || !hasLastMaxLot)
      GlobalVariableSet(lastMaxLotKey,MaxLot);

   // Consume the single account-wide source of truth.
   if(GlobalVariableCheck(lotKey))
      g_RG_FixedLot=GlobalVariableGet(lotKey);
   else
   {
      double seedLot=RG_RuntimeFixedLotSeed();
      if(seedLot>0.0)
      {
         g_RG_FixedLot=seedLot;
         GlobalVariableSet(lotKey,seedLot);
      }
   }

   if(GlobalVariableCheck(maxKey))
      g_RG_MaxOpenPositions=(int)MathRound(GlobalVariableGet(maxKey));
   else if(MaxOpenPositions>0)
   {
      g_RG_MaxOpenPositions=MaxOpenPositions;
      GlobalVariableSet(maxKey,(double)MaxOpenPositions);
   }

   if(GlobalVariableCheck(maxLotKey))
      g_RG_MaxLot=GlobalVariableGet(maxLotKey);
   else if(MaxLot>0.0)
   {
      g_RG_MaxLot=MaxLot;
      GlobalVariableSet(maxLotKey,MaxLot);
   }

   if(g_RG_RiskMode==RG_RISK_LOT)
      g_RG_RiskValue=g_RG_FixedLot;
}

// Account-wide values are synchronized on every timer/tick.  The remaining
// operational Inputs stay chart-local as before.
void RG_RuntimeSyncInputDefaults()
{
   RG_RuntimeInit();
   RG_RuntimeSyncAccountInputs();

   if(g_RG_PreviewActive) return;

   // MaxLot is account-wide; use the synchronized shared value.
   if(GlobalVariableCheck(RG_RuntimeAccountKey("MAX_LOT")))
      g_RG_MaxLot=GlobalVariableGet(RG_RuntimeAccountKey("MAX_LOT"));
   else
      g_RG_MaxLot=MaxLot;
   g_RG_StopLoss=RG_RuntimePipsToPoints(StopLossPips);
   g_RG_TakeProfit=RG_RuntimePipsToPoints(TakeProfitPips);
   g_RG_RiskFreeTriggerPips=RiskFreeTriggerPips;
   g_RG_UseStopLoss=UseStopLoss;
   g_RG_UseTakeProfit=UseTakeProfit;
   g_RG_ATRPeriod=ATRPeriod;
   g_RG_ATRMultiplier=ATRMultiplier;
   g_RG_InitialRR=InitialRR;
   g_RG_LotMode=LotMode;
   g_RG_PanelPLPeriod=PanelPLPeriod;
   g_RG_MagicNumber=MagicNumber;
   g_RG_AllowBuy=AllowBuy;
   g_RG_AllowSell=AllowSell;
}

//====================================================
// Init
//====================================================

void RG_RuntimeInit()
{
   // IMPORTANT:
   // Do not re-read Inputs on every trade operation.
   // Runtime values must survive from preview -> SET.
   if(g_RG_RuntimeReady)
      return;

   if(GlobalVariableCheck(RG_RuntimeFixedLotKey()))
      g_RG_FixedLot=GlobalVariableGet(RG_RuntimeFixedLotKey());
   else
      g_RG_FixedLot=RG_RuntimeFixedLotSeed();

   if(GlobalVariableCheck(RG_RuntimeAccountKey("MAX_OPEN_POSITIONS")))
      g_RG_MaxOpenPositions=(int)MathRound(GlobalVariableGet(RG_RuntimeAccountKey("MAX_OPEN_POSITIONS")));
   else
      g_RG_MaxOpenPositions=MaxOpenPositions;

   g_RG_RiskMode   = DefaultRiskMode;
   g_RG_RiskPercentValue = 1.0;
   g_RG_RiskDollarValue  = 5.0;
   g_RG_RiskValue  = (g_RG_RiskMode==RG_RISK_PERCENT ? g_RG_RiskPercentValue : (g_RG_RiskMode==RG_RISK_DOLLAR ? g_RG_RiskDollarValue : FixedLot));
   g_RG_StopLoss   = RG_RuntimePipsToPoints(StopLossPips);
   g_RG_TakeProfit = RG_RuntimePipsToPoints(TakeProfitPips);
   // MaxOpenPositions is account-wide and was loaded above.
   if(GlobalVariableCheck(RG_RuntimeAccountKey("MAX_LOT")))
      g_RG_MaxLot = GlobalVariableGet(RG_RuntimeAccountKey("MAX_LOT"));
   else
      g_RG_MaxLot = MaxLot;
   g_RG_RiskFreeTriggerPips = RiskFreeTriggerPips;
   g_RG_UseStopLoss = UseStopLoss;
   g_RG_UseTakeProfit = UseTakeProfit;
   g_RG_ATRPeriod = ATRPeriod;
   g_RG_ATRMultiplier = ATRMultiplier;
   g_RG_InitialRR = InitialRR;
   g_RG_LotMode = LotMode;
   g_RG_PanelPLPeriod = PanelPLPeriod;
   g_RG_MagicNumber = MagicNumber;
   g_RG_AllowBuy = AllowBuy;
   g_RG_AllowSell = AllowSell;

   g_RG_RuntimeReady     = true;
   g_RG_SettingsApplied = false;

   g_RG_PreviewDirection = 0;
   g_RG_PreviewActive = false;

   g_RG_PreviewEntry = 0.0;
   g_RG_PreviewSL    = 0.0;
   g_RG_PreviewTP    = 0.0;
   g_RG_PreviewTP2   = 0.0;
   g_RG_PreviewTP3   = 0.0;
   RG_RuntimeLoadTPDefaults();

   g_RG_PreviewUsePips = false;
}


//====================================================
// Live Input getters
//====================================================

int RG_RuntimeMaxOpenPositions(){ RG_RuntimeInit(); g_RG_MaxOpenPositions=RG_RuntimeMaxOpenPositionsLive(); return(g_RG_MaxOpenPositions); }

void RG_RuntimeSetMaxOpenPositions(int value)
{
   RG_RuntimeInit();
   if(value<1) return;
   g_RG_MaxOpenPositions=value;
   RG_RuntimePersistMaxOpenPositions(value);
}
double RG_RuntimeMaxLot(){ RG_RuntimeInit(); return(g_RG_MaxLot); }
//====================================================
// HAMI10zM: RULES - kept per account AND per symbol (GlobalVariables), edited
// in the TOOLS tab. The EA Inputs are only the defaults of a symbol that has
// no value of its own yet.
//   RFPIPS = auto Risk-Free trigger (pips)
//   A1 / A2 = SL action when the TP1 / TP2 order reaches its TP
//   T1 / T2 = arm Trailing on the remaining orders at TP1 / TP2
//====================================================
string RG_RuntimeRuleKeyFor(string name,string sym)
{
   string base="RG_RULE_"+name+"_"+IntegerToString(AccountNumber())+"_";
   int room=63-StringLen(base);

   if(room<1) room=1;

   if(StringLen(sym)>room)
      sym=StringSubstr(sym,0,room);

   return(base+sym);
}

double RG_RuntimeRuleGetFor(string name,string sym,double def)
{
   string k=RG_RuntimeRuleKeyFor(name,sym);

   if(GlobalVariableCheck(k))
      return(GlobalVariableGet(k));

   return(def);
}

double RG_RuntimeRuleGet(string name,double def)
{
   return(RG_RuntimeRuleGetFor(name,Symbol(),def));
}

void RG_RuntimeRuleSet(string name,double v)
{
   GlobalVariableSet(RG_RuntimeRuleKeyFor(name,Symbol()),v);
}

int RG_RuntimeRiskFreeTriggerPipsFor(string sym)
{
   RG_RuntimeInit();

   int v=(int)MathRound(RG_RuntimeRuleGetFor("RFPIPS",sym,(double)g_RG_RiskFreeTriggerPips));

   if(v<1) v=1;

   return(v);
}

// HAMI10zN: Max Open Positions is ONE account-wide value. The limit is read from
// the shared account value at every check (not from this chart's own Input), so
// a change made in the Inputs of ANY chart applies to ALL charts at once.
int RG_RuntimeMaxOpenPositionsLive()
{
   string k=RG_RuntimeAccountKey("MAX_OPEN_POSITIONS");

   if(GlobalVariableCheck(k))
   {
      int v=(int)MathRound(GlobalVariableGet(k));

      if(v>=1)
         return(v);
   }

   return(MaxOpenPositions);
}

int RG_RuntimeRiskFreeTriggerPips(){ return(RG_RuntimeRiskFreeTriggerPipsFor(Symbol())); }

void RG_RuntimeSetRiskFreeTriggerPips(int v)
{
   if(v<1) v=1;
   if(v>100000) v=100000;

   RG_RuntimeRuleSet("RFPIPS",(double)v);
}
bool RG_RuntimeUseStopLoss(){ RG_RuntimeInit(); return(g_RG_UseStopLoss); }
bool RG_RuntimeUseTakeProfit(){ RG_RuntimeInit(); return(g_RG_UseTakeProfit); }
int RG_RuntimeATRPeriod(){ RG_RuntimeInit(); return(g_RG_ATRPeriod); }
double RG_RuntimeATRMultiplier(){ RG_RuntimeInit(); return(g_RG_ATRMultiplier); }
double RG_RuntimeInitialRR(){ RG_RuntimeInit(); return(g_RG_InitialRR); }
ENUM_RG_LOT_MODE RG_RuntimeLotMode(){ RG_RuntimeInit(); return(g_RG_LotMode); }
ENUM_RG_PL_PERIOD RG_RuntimePanelPLPeriod(){ RG_RuntimeInit(); return(g_RG_PanelPLPeriod); }
int RG_RuntimeMagicNumber(){ RG_RuntimeInit(); return(g_RG_MagicNumber); }
bool RG_RuntimeAllowBuy(){ RG_RuntimeInit(); return(g_RG_AllowBuy); }
bool RG_RuntimeAllowSell(){ RG_RuntimeInit(); return(g_RG_AllowSell); }

//====================================================
// Risk mode / value
//====================================================

ENUM_RG_RISK_MODE RG_RuntimeRiskMode()
{
   RG_RuntimeInit();
   return(g_RG_RiskMode);
}

void RG_RuntimeSetRiskMode(ENUM_RG_RISK_MODE mode)
{
   RG_RuntimeInit();
   g_RG_RiskMode=mode;

   if(mode==RG_RISK_PERCENT)
      g_RG_RiskValue=g_RG_RiskPercentValue;
   else
   if(mode==RG_RISK_DOLLAR)
      g_RG_RiskValue=g_RG_RiskDollarValue;
   else
      g_RG_RiskValue=g_RG_FixedLot;
}

double RG_RuntimeRiskValue()
{
   RG_RuntimeInit();

   if(g_RG_RiskMode==RG_RISK_PERCENT)
      return(g_RG_RiskPercentValue);

   if(g_RG_RiskMode==RG_RISK_DOLLAR)
      return(g_RG_RiskDollarValue);

   return(g_RG_FixedLot);
}

void RG_RuntimeSetRiskValue(double value)
{
   RG_RuntimeInit();
   if(value<=0.0)
      return;

   if(g_RG_RiskMode==RG_RISK_PERCENT)
      g_RG_RiskPercentValue=value;
   else
   if(g_RG_RiskMode==RG_RISK_DOLLAR)
      g_RG_RiskDollarValue=value;
   else
   {
      g_RG_FixedLot=value;
      RG_RuntimePersistFixedLot(value);
   }

   g_RG_RiskValue=value;
}

double RG_RuntimeRiskPercentValue()
{
   RG_RuntimeInit();
   return(g_RG_RiskPercentValue);
}

double RG_RuntimeRiskDollarValue()
{
   RG_RuntimeInit();
   return(g_RG_RiskDollarValue);
}

//====================================================
// Values
//====================================================

double RG_RuntimeFixedLot()
{
   RG_RuntimeInit();
   return(g_RG_FixedLot);
}

void RG_RuntimeSetFixedLot(double value)
{
   RG_RuntimeInit();

   if(value>0)
   {
      g_RG_FixedLot=value;
      RG_RuntimePersistFixedLot(value);
   }
}

int RG_RuntimeStopLoss()
{
   RG_RuntimeInit();
   return(g_RG_StopLoss);
}

void RG_RuntimeSetStopLoss(int value)
{
   RG_RuntimeInit();

   if(value>=0)
      g_RG_StopLoss=value;
}

int RG_RuntimeTakeProfit()
{
   RG_RuntimeInit();
   return(g_RG_TakeProfit);
}

void RG_RuntimeSetTakeProfit(int value)
{
   RG_RuntimeInit();

   if(value>=0)
      g_RG_TakeProfit=value;
}

//====================================================
// SET state
//====================================================

bool RG_RuntimeSettingsApplied()
{
   return(g_RG_SettingsApplied);
}

void RG_RuntimeClearSettingsApplied()
{
   g_RG_SettingsApplied=false;
}

//====================================================
// Preview direction
//====================================================

void RG_RuntimeSetPreviewDirection(int direction)
{
   RG_RuntimeInit();

   if(direction==OP_BUY || direction==OP_SELL)
   {
      g_RG_PreviewDirection=direction;
      g_RG_PreviewActive=true;
   }
   else
   {
      RG_RuntimeClearPreview();
   }
}

bool RG_RuntimePreviewActive()
{
   return(g_RG_PreviewActive);
}

int RG_RuntimePreviewDirection()
{
   return(g_RG_PreviewDirection);
}

//====================================================
// Preview prices
//====================================================

void RG_RuntimeSetPreviewPrices(
   double entry,
   double sl,
   double tp)
{
   RG_RuntimeInit();

   g_RG_PreviewEntry = entry;
   g_RG_PreviewSL    = sl;
   g_RG_PreviewTP    = tp;
}

double RG_RuntimePreviewEntry()
{
   return(g_RG_PreviewEntry);
}

double RG_RuntimePreviewSL()
{
   return(g_RG_PreviewSL);
}

double RG_RuntimePreviewTP()
{
   // TP1 = nearest take profit.
   return(g_RG_PreviewTP);
}

//====================================================
// Multi-TP Preview accessors (n = 1..3, TP1 nearest)
//====================================================

int RG_RuntimeDefaultTPClose(int n)
{
   int v=0;
   if(n==1) v=TP1_ClosePercent;
   else if(n==2) v=TP2_ClosePercent;
   else if(n==3) v=TP3_ClosePercent;
   if(v<0) v=0;
   if(v>100) v=100;
   return(v);
}

// HAMI10zM: per symbol (RULES card); the Inputs are the fallback.
int RG_RuntimeDefaultTPAction(int n)
{
   int def=(int)RG_TPSL_NONE;

   if(n==1) def=(int)TP1_SLAction;
   else if(n==2) def=(int)TP2_SLAction;
   else if(n==3) def=(int)TP3_SLAction;
   else return(def);

   int v=(int)MathRound(RG_RuntimeRuleGet("A"+IntegerToString(n),(double)def));

   if(v<0 || v>3) v=def;

   return(v);
}

bool RG_RuntimeDefaultTPTrail(int n)
{
   bool def=false;

   if(n==1) def=TP1_ArmTrailing;
   else if(n==2) def=TP2_ArmTrailing;
   else if(n==3) def=TP3_ArmTrailing;
   else return(false);

   return(RG_RuntimeRuleGet("T"+IntegerToString(n),(def ? 1.0 : 0.0))>0.5);
}

void RG_RuntimeSetTPAction(int n,int action)
{
   if(n<1 || n>3) return;
   if(action<0 || action>3) action=0;

   RG_RuntimeRuleSet("A"+IntegerToString(n),(double)action);
}

void RG_RuntimeSetTPTrail(int n,bool value)
{
   if(n<1 || n>3) return;

   RG_RuntimeRuleSet("T"+IntegerToString(n),(value ? 1.0 : 0.0));
}

// Profiles (TP1 / TP2 behaviour of this symbol; the Risk-Free distance is
// symbol specific and is NOT part of a profile):
//   1 SAFE      TP1 -> SL to Risk-Free, TP2 -> SL to TP1
//   2 BALANCED  TP1 -> SL to Break-Even, TP2 -> SL to TP1
//   3 RUNNER    like BALANCED + Trailing armed when TP2 is hit
void RG_RuntimeProfileValues(int p,int &a1,int &a2,bool &t1,bool &t2)
{
   a1=(int)RG_TPSL_BE;
   a2=(int)RG_TPSL_PREV;
   t1=false;
   t2=false;

   if(p==1) a1=(int)RG_TPSL_RF;
   if(p==3) t2=true;
}

void RG_RuntimeApplyRuleProfile(int p)
{
   if(p<1 || p>3) return;

   int a1,a2;
   bool t1,t2;

   RG_RuntimeProfileValues(p,a1,a2,t1,t2);

   RG_RuntimeSetTPAction(1,a1);
   RG_RuntimeSetTPAction(2,a2);
   RG_RuntimeSetTPTrail(1,t1);
   RG_RuntimeSetTPTrail(2,t2);
}

// 1..3 = the profile the current rules equal, 0 = custom.
int RG_RuntimeRuleProfile()
{
   for(int p=1;p<=3;p++)
   {
      int a1,a2;
      bool t1,t2;

      RG_RuntimeProfileValues(p,a1,a2,t1,t2);

      if(RG_RuntimeDefaultTPAction(1)==a1 &&
         RG_RuntimeDefaultTPAction(2)==a2 &&
         RG_RuntimeDefaultTPTrail(1)==t1 &&
         RG_RuntimeDefaultTPTrail(2)==t2)
         return(p);
   }

   return(0);
}

// Load per-level management defaults from the EA Inputs.
void RG_RuntimeLoadTPDefaults()
{
   for(int i=0;i<3;i++)
   {
      g_RG_PreviewTPClose[i]=RG_RuntimeDefaultTPClose(i+1);
      g_RG_PreviewTPAction[i]=RG_RuntimeDefaultTPAction(i+1);
      g_RG_PreviewTPTrail[i]=RG_RuntimeDefaultTPTrail(i+1);
   }
}

double RG_RuntimePreviewTPn(int n)
{
   if(n==1) return(g_RG_PreviewTP);
   if(n==2) return(g_RG_PreviewTP2);
   if(n==3) return(g_RG_PreviewTP3);
   return(0.0);
}

void RG_RuntimeSetPreviewTPn(int n,double price)
{
   if(price<0.0)
      price=0.0;

   if(n==1) g_RG_PreviewTP=price;
   else if(n==2) g_RG_PreviewTP2=price;
   else if(n==3) g_RG_PreviewTP3=price;
}

int RG_RuntimePreviewTPClose(int n)
{
   if(n<1 || n>3) return(0);
   return(g_RG_PreviewTPClose[n-1]);
}

void RG_RuntimeSetPreviewTPClose(int n,int pct)
{
   if(n<1 || n>3) return;
   if(pct<0) pct=0;
   if(pct>100) pct=100;
   g_RG_PreviewTPClose[n-1]=pct;
}

int RG_RuntimePreviewTPAction(int n)
{
   if(n<1 || n>3) return((int)RG_TPSL_NONE);
   return(g_RG_PreviewTPAction[n-1]);
}

void RG_RuntimeSetPreviewTPAction(int n,int action)
{
   if(n<1 || n>3) return;
   if(action<0 || action>3) action=0;
   g_RG_PreviewTPAction[n-1]=action;
}

bool RG_RuntimePreviewTPTrail(int n)
{
   if(n<1 || n>3) return(false);
   return(g_RG_PreviewTPTrail[n-1]);
}

void RG_RuntimeSetPreviewTPTrail(int n,bool value)
{
   if(n<1 || n>3) return;
   g_RG_PreviewTPTrail[n-1]=value;
}

int RG_RuntimePreviewTPCount()
{
   int count=0;
   for(int i=1;i<=3;i++)
      if(RG_RuntimePreviewTPn(i)>0.0)
         count++;
   return(count);
}

// Farthest existing TP (the "final" target). 0 when no TP exists.
double RG_RuntimeFarthestPreviewTP()
{
   for(int i=3;i>=1;i--)
   {
      double p=RG_RuntimePreviewTPn(i);
      if(p>0.0)
         return(p);
   }
   return(0.0);
}

// Direction-aware geometry check for a set of up to three TP prices.
//   BUY : Entry < TP1 < TP2 < TP3
//   SELL: Entry > TP1 > TP2 > TP3
// A price of 0 means "level not present" and is skipped.
bool RG_RuntimeTPSetValid(
   int direction,
   double entry,
   double tp1,
   double tp2,
   double tp3)
{
   double p[3];
   p[0]=tp1;
   p[1]=tp2;
   p[2]=tp3;

   double prev=entry;

   for(int i=0;i<3;i++)
   {
      if(p[i]<=0.0)
         continue;

      if(direction==OP_BUY && p[i]<=prev)
         return(false);

      if(direction==OP_SELL && p[i]>=prev)
         return(false);

      prev=p[i];
   }

   return(true);
}

bool RG_RuntimePreviewTPsValid(int direction,double entry)
{
   return(
      RG_RuntimeTPSetValid(
         direction,
         entry,
         g_RG_PreviewTP,
         g_RG_PreviewTP2,
         g_RG_PreviewTP3
      )
   );
}

// Remove gaps so that TP1 is always the nearest existing level and TP3 the
// farthest. Each level carries its own management settings with it.
void RG_RuntimePreviewCompactTPs()
{
   double pr[3];
   int    cl[3];
   int    ac[3];
   bool   tr[3];

   int k=0;

   for(int i=1;i<=3;i++)
   {
      double price=RG_RuntimePreviewTPn(i);

      if(price<=0.0)
         continue;

      pr[k]=price;
      cl[k]=g_RG_PreviewTPClose[i-1];
      ac[k]=g_RG_PreviewTPAction[i-1];
      tr[k]=g_RG_PreviewTPTrail[i-1];
      k++;
   }

   for(int j=k;j<3;j++)
   {
      pr[j]=0.0;
      cl[j]=RG_RuntimeDefaultTPClose(j+1);
      ac[j]=RG_RuntimeDefaultTPAction(j+1);
      tr[j]=RG_RuntimeDefaultTPTrail(j+1);
   }

   g_RG_PreviewTP=pr[0];
   g_RG_PreviewTP2=pr[1];
   g_RG_PreviewTP3=pr[2];

   for(int m=0;m<3;m++)
   {
      g_RG_PreviewTPClose[m]=cl[m];
      g_RG_PreviewTPAction[m]=ac[m];
      g_RG_PreviewTPTrail[m]=tr[m];
   }
}

// Runtime TP distance (broker POINTS) of level n, set by ApplyPreview.
int RG_RuntimeTPPoints(int n)
{
   if(n<1 || n>3) return(0);
   return(g_RG_TPPoints[n-1]);
}

//====================================================
// Preview input mode
//
// false = absolute PRICE fields
// true  = PIPS distance fields for SL / TP
// Entry is always an absolute price.
//====================================================

void RG_RuntimeSetPreviewUsePips(bool usePips)
{
   g_RG_PreviewUsePips=usePips;
}

bool RG_RuntimePreviewUsePips()
{
   return(g_RG_PreviewUsePips);
}

//====================================================
// Clear preview
//====================================================

void RG_RuntimeClearPreview()
{
   g_RG_PreviewDirection=0;
   g_RG_PreviewActive=false;

   g_RG_PreviewEntry=0.0;
   g_RG_PreviewSL=0.0;
   g_RG_PreviewTP=0.0;
   g_RG_PreviewTP2=0.0;
   g_RG_PreviewTP3=0.0;
   RG_RuntimeLoadTPDefaults();

   g_RG_SettingsApplied=false;
}

//====================================================
// Apply preview values
//
// The stored preview prices are the decision snapshot.
// Runtime SL/TP points are derived from that snapshot and
// are later used by the market-order protection layer.
//
// IMPORTANT:
// A market order executes at the actual market price at
// SET time. Therefore the stored distances are preserved
// from the preview decision rather than forcing a stale
// preview entry price onto a market order.
//====================================================

bool RG_RuntimeApplyPreview(
   double lot,
   double entry,
   double sl,
   double tp)
{
   RG_RuntimeInit();

   if(lot<=0)
      return(false);

   int direction=g_RG_PreviewDirection;

   if(direction!=OP_BUY && direction!=OP_SELL)
      return(false);

   if(entry<=0)
      return(false);

   if(UseStopLoss)
   {
      if(sl<=0)
         return(false);

      if(direction==OP_BUY && sl>=entry)
         return(false);

      if(direction==OP_SELL && sl<=entry)
         return(false);
   }
   else
   {
      sl=0.0;
   }

   // Multi-TP:
   // TP levels are optional (the trader may delete any of them), but every
   // level that exists must be beyond Entry and correctly ordered.
   // 'tp' is TP1; TP2 / TP3 come from the Runtime preview state.
   double tp2=g_RG_PreviewTP2;
   double tp3=g_RG_PreviewTP3;

   if(UseTakeProfit)
   {
      if(!RG_RuntimeTPSetValid(direction,entry,tp,tp2,tp3))
         return(false);
   }
   else
   {
      tp=0.0;
      tp2=0.0;
      tp3=0.0;
   }

   double point=MarketInfo(Symbol(),MODE_POINT);

   if(point<=0)
      return(false);

   int slPoints=0;
   int tpPoints=0;

   if(UseStopLoss)
      slPoints=(int)MathRound(MathAbs(entry-sl)/point);

   if(UseStopLoss && slPoints<=0)
      return(false);

   double tpPrices[3];
   tpPrices[0]=tp;
   tpPrices[1]=tp2;
   tpPrices[2]=tp3;

   for(int ti=0;ti<3;ti++)
   {
      g_RG_TPPoints[ti]=0;

      if(tpPrices[ti]<=0.0)
         continue;

      int pts=(int)MathRound(MathAbs(tpPrices[ti]-entry)/point);

      if(pts<=0)
         return(false);

      g_RG_TPPoints[ti]=pts;

      // Legacy single value = farthest level (the broker TP).
      if(pts>tpPoints)
         tpPoints=pts;
   }

   g_RG_FixedLot=lot;
   g_RG_StopLoss=slPoints;
   g_RG_TakeProfit=tpPoints;

   g_RG_PreviewEntry=entry;
   g_RG_PreviewSL=sl;
   g_RG_PreviewTP=tp;
   g_RG_PreviewTP2=tp2;
   g_RG_PreviewTP3=tp3;

   g_RG_SettingsApplied=true;

   return(true);
}

//====================================================
// Legacy-compatible GUI apply
//
// Kept for compatibility with existing modules.
// These values are interpreted as PIP distances.
//====================================================

bool RG_RuntimeApplyGUI(
   string lotText,
   string slText,
   string tpText)
{
   RG_RuntimeInit();

   if(StringLen(lotText)>0)
   {
      double lot=StrToDouble(lotText);

      if(lot>0)
         g_RG_FixedLot=lot;
   }

   if(StringLen(slText)>0)
   {
      int sl=(int)StringToInteger(slText);

      if(sl>=0)
         g_RG_StopLoss=RG_RuntimePipsToPoints(sl);
   }

   if(StringLen(tpText)>0)
   {
      int tp=(int)StringToInteger(tpText);

      if(tp>=0)
         g_RG_TakeProfit=RG_RuntimePipsToPoints(tp);
   }

   g_RG_SettingsApplied=true;
   return(true);
}

#endif
