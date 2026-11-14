//====================================================
//
// RiskGuard MT4
// GUI Theme
//
// Version : 2.0
// Branch  : RG-022
//
//====================================================

#ifndef __RG_THEME_MQH__
#define __RG_THEME_MQH__

//----------------------------------------------------
// HAMI central palette (single source for the whole panel)
// RG_GUI_* colours in RG_GUI.mqh are mapped to these.
//----------------------------------------------------
#define RG_PAL_BG            C'8,14,30'
#define RG_PAL_HEADER        C'12,22,48'
#define RG_PAL_CARD          C'14,26,56'
#define RG_PAL_CARD_ALT      C'17,31,66'
#define RG_PAL_BORDER        C'28,70,150'
#define RG_PAL_TEXT          C'236,241,250'
#define RG_PAL_MUTED         C'140,156,188'
#define RG_PAL_ACCENT        C'24,104,255'
#define RG_PAL_ACCENT_LIGHT  C'94,200,255'
#define RG_PAL_GREEN         C'30,160,90'
#define RG_PAL_RED           C'205,55,65'
#define RG_PAL_GOLD          C'224,172,36'
#define RG_PAL_EDIT_BG       C'7,14,34'

//----------------------------------------------------
// Background
//----------------------------------------------------
#define RG_COLOR_BACKGROUND      C'35,35,35'
#define RG_COLOR_PANEL           C'35,35,35'
#define RG_COLOR_HEADER          C'25,25,25'

//----------------------------------------------------
// Borders
//----------------------------------------------------
#define RG_COLOR_BORDER          clrDimGray

//----------------------------------------------------
// Text
//----------------------------------------------------
#define RG_COLOR_TEXT            clrWhite
#define RG_COLOR_TITLE           clrWhite

//----------------------------------------------------
// Buttons
//----------------------------------------------------
#define RG_COLOR_BUY             clrLime
#define RG_COLOR_SELL            clrTomato
#define RG_COLOR_CLOSE           clrOrange

//----------------------------------------------------
// Status
//----------------------------------------------------
#define RG_COLOR_SUCCESS         clrLime
#define RG_COLOR_WARNING         clrGold
#define RG_COLOR_ERROR           clrRed

//----------------------------------------------------
// Edit Controls
//----------------------------------------------------
#define RG_COLOR_EDIT_BG         clrBlack
#define RG_COLOR_EDIT_TEXT       clrWhite

//----------------------------------------------------
// Fonts
//----------------------------------------------------
#define RG_FONT_NAME             "Segoe UI"

#define RG_FONT_TITLE_SIZE       12
#define RG_FONT_STATUS_SIZE      10
#define RG_FONT_LABEL_SIZE       10
#define RG_FONT_BUTTON_SIZE      10

//----------------------------------------------------
// Layout
//----------------------------------------------------
#define RG_PADDING               12

#define RG_HEADER_HEIGHT         28
#define RG_STATUS_HEIGHT         24

#define RG_EDIT_WIDTH            90
#define RG_EDIT_HEIGHT           22

#define RG_BUTTON_WIDTH          110
#define RG_BUTTON_HEIGHT         34

#define RG_ROW_SPACING           30

#endif