#ifndef __RG_SETTINGS_MQH__
#define __RG_SETTINGS_MQH__

//====================================================
// RiskGuard MT4
// RG-029-006
// Settings
//====================================================

//====================================================
// GENERAL
//====================================================

input string RG_SECTION_GENERAL =
   "========== GENERAL ==========";

input int MagicNumber = 29006;

input bool AllowBuy = true;

input bool AllowSell = true;

input int MaxOpenPositions = 1;


//====================================================
// LOT
//====================================================

enum ENUM_RG_LOT_MODE
{
   LOT_FIXED = 0,
   LOT_RISK  = 1
};

input string RG_SECTION_LOT =
   "========== LOT ==========";

input ENUM_RG_LOT_MODE LotMode = LOT_FIXED;

input double FixedLot = 0.01;

// Maximum trade volume allowed by RiskGuard.
input double MaxLot = 5.0;

//====================================================
// RISK ENGINE / PREVIEW
//====================================================

enum ENUM_RG_RISK_MODE
{
   RG_RISK_PERCENT = 0,
   RG_RISK_DOLLAR  = 1,
   RG_RISK_LOT     = 2
};

input ENUM_RG_RISK_MODE DefaultRiskMode = RG_RISK_LOT;
input double RiskValue = 1.0;
input int ATRPeriod = 14;
input double ATRMultiplier = 1.0;
input double InitialRR = 2.0;


//====================================================
// STOP LOSS
//====================================================

input string RG_SECTION_SL =
   "========== STOP LOSS ==========";

input bool UseStopLoss = true;

input int StopLossPips = 100; // PIP distance


//====================================================
// JOURNAL: KELLY RISK SUGGESTION
//
// Full Kelly (f) is far too aggressive for trading (often 15-40% per trade).
// The Journal therefore also shows a practical risk:
//   SAFE RISK = min( Kelly f * JournalKellyFraction , JournalKellyMaxRiskPercent )
// and makes no suggestion before JournalKellyMinTrades closed trades.
//====================================================

input string RG_SECTION_KELLY =
   "========== JOURNAL: KELLY RISK ==========";

input double JournalKellyFraction       = 0.25; // part of full Kelly that is used (0.25 = quarter Kelly)
input double JournalKellyMaxRiskPercent = 2.0;  // never suggest more than this % risk per trade
input int    JournalKellyMinTrades      = 30;   // minimum closed trades for a suggestion
input int    JournalKellyConfidenceTrades = 30; // confidence factor N/(N+this): few trades = smaller suggestion (0 = off)

//====================================================
// PYRAMID POSITION SIZING  (only in % risk mode)
//
// The money risk of a new position is the normal % risk of the balance PLUS
// a share of the net result of the last closed trades:
//
//   risk = balance * Risk% + (net result of last N trades) * PyramidPercent
//
// Winning streaks raise the volume, losing streaks lower it. If the lowered
// volume falls below the broker minimum lot the position is NOT ALLOWED.
// The three values can also be changed live in the ALLOWED LOT card of the
// panel; these inputs are only the first-run defaults.
//====================================================

input string RG_SECTION_PYRAMID =
   "========== PYRAMID POSITION SIZING ==========";

input bool   UsePyramid     = false;  // Pyramid sizing ON at start
input double PyramidPercent = 20.0;   // % of the last trades' net result
input int    PyramidTrades  = 4;      // how many closed trades are summed

//====================================================
// MULTI TAKE PROFIT  (TP1 nearest ... TP3 farthest)
//
// UseTakeProfit = false  -> no TP levels at all.
// UseTakeProfit = true   -> the Preview is created with TP1 / TP2 / TP3
//                           (drag the zone edges, Delete removes a TP).
//
// SET opens ONE ORDER PER TAKE PROFIT, all with the same Stop Loss:
//   TP1 order = TP1_ClosePercent  of the volume
//   TP2 order = TP2_ClosePercent  of the volume
//   TP3 order = whatever remains  (the farthest TP always gets the rest)
// Every order is a normal MT4 position with its own native Entry / SL / TP
// lines. A volume that cannot be divided (e.g. 0.01 lot) is given to the
// farthest TP: one order on TP3.
//
// Default TP levels are derived from the Preview SL distance (R):
//   TP1 = InitialRR * R
//   TP2 = TP1 + TP2_ExtraR * R
//   TP3 = TP2 + TP3_ExtraR * R
// so TP1 < TP2 < TP3 is always true by construction.
//====================================================

// What happens to the OTHER orders of the trade when a TP order is closed by
// its take profit.
enum ENUM_RG_TP_SL_ACTION
{
   RG_TPSL_NONE = 0,   // Keep SL
   RG_TPSL_BE   = 1,   // Move SL to Break-Even (Entry)
   RG_TPSL_RF   = 2,   // Move SL to Risk-Free (Entry + spread + commission)
   RG_TPSL_PREV = 3    // Move SL to previous TP (TP1 -> Entry)
};

input string RG_SECTION_TP =
   "========== MULTI TAKE PROFIT ==========";

input bool UseTakeProfit = true;

// Legacy single-TP distance. Kept so saved presets still load.
// Multi-TP levels are derived from InitialRR / TP2_ExtraR / TP3_ExtraR.
input int TakeProfitPips = 200; // PIP distance (legacy fallback)

input double TP2_ExtraR = 1.0;   // TP2 distance beyond TP1 (in R)
input double TP3_ExtraR = 1.0;   // TP3 distance beyond TP2 (in R)

// Share of the volume of each TP order. Editable in the Preview (boxes next
// to the TP lines). The TP3 order receives the remainder.
input int TP1_ClosePercent = 40;
input int TP2_ClosePercent = 30;
input int TP3_ClosePercent = 30;

// Management of the remaining orders when the TPn order reaches its TP.
input ENUM_RG_TP_SL_ACTION TP1_SLAction = RG_TPSL_BE;
input ENUM_RG_TP_SL_ACTION TP2_SLAction = RG_TPSL_PREV;
input ENUM_RG_TP_SL_ACTION TP3_SLAction = RG_TPSL_NONE;

// Arm the per-position Trailing engine on the remaining orders.
input bool TP1_ArmTrailing = false;
input bool TP2_ArmTrailing = false;
input bool TP3_ArmTrailing = false;


//====================================================
// RISK FREE
//====================================================

input string RG_SECTION_RISKFREE =
   "========== RISK FREE ==========";

// Manual RF is always available from the position row.
// Auto RF is controlled only by the panel ON/OFF button.
input int RiskFreeTriggerPips = 400; // PIP distance

// Display period for closed-account P/L shown on the panel.
enum ENUM_RG_PL_PERIOD
{
   RG_PL_TODAY = 0,
   RG_PL_WEEK  = 1,
   RG_PL_MONTH = 2,
   RG_PL_ALL   = 3
};

input ENUM_RG_PL_PERIOD PanelPLPeriod = RG_PL_TODAY;


//====================================================
// TRAILING
//====================================================

// Trailing is configured per position from the TR setup window.
// No trailing parameters are exposed in the main MT4 Inputs dialog.
enum ENUM_RG_TRAILING_METHOD
{
   RG_TRAILING_DISTANCE = 0,
   RG_TRAILING_CANDLE   = 1,
   RG_TRAILING_MOVING   = 2,
   RG_TRAILING_FRACTAL  = 3
};


//====================================================
// PANEL
//====================================================

input string RG_SECTION_PANEL =
   "========== PANEL ==========";

input int PanelX = 20;

// When true, the panel is anchored to the right side of the chart
// and MT4 reserves chart-shift space for it.
input bool PanelRightAlign = false;

input int PanelY = 20;

input int PanelWidth = 640;

input int PanelHeight = 840;


//====================================================
// PANEL THEME
//====================================================

#define RG_COLOR_BACKGROUND      C'35,35,35'
#define RG_COLOR_PANEL           C'35,35,35'
#define RG_COLOR_HEADER          C'25,25,25'

#define RG_COLOR_BORDER          clrDimGray

#define RG_COLOR_TEXT            clrWhite
#define RG_COLOR_TITLE           clrWhite

#define RG_COLOR_BUY             clrLime
#define RG_COLOR_SELL            clrTomato
#define RG_COLOR_CLOSE           clrOrange

#define RG_COLOR_SUCCESS         clrLime
#define RG_COLOR_WARNING         clrGold
#define RG_COLOR_ERROR           clrRed

#define RG_COLOR_EDIT_BG         clrBlack
#define RG_COLOR_EDIT_TEXT       clrWhite


//====================================================
// FONT
//====================================================

#define RG_FONT_NAME             "Segoe UI"

#define RG_FONT_TITLE_SIZE       24
#define RG_FONT_STATUS_SIZE      20
#define RG_FONT_LABEL_SIZE       20
#define RG_FONT_BUTTON_SIZE      20


//====================================================
// LAYOUT
//====================================================

#define RG_PADDING               24

#define RG_HEADER_HEIGHT         56
#define RG_STATUS_HEIGHT         48

#define RG_EDIT_WIDTH            180
#define RG_EDIT_HEIGHT           44

#define RG_BUTTON_WIDTH          220
#define RG_BUTTON_HEIGHT         68

#define RG_ROW_SPACING           60


//====================================================
// PREFIX
//====================================================

#define RG_PREFIX "RG_"

#endif