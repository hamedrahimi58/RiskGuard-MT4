#ifndef __RG_PYRAMID_UI_MQH__
#define __RG_PYRAMID_UI_MQH__

#include <RG_Settings.mqh>
#include <RG_Runtime.mqh>
#include <Trade/RG_Pyramid.mqh>

//====================================================
// RiskGuard MT4
// PYRAMID CONTROLS (second line of the ALLOWED LOT card, TRADE tab)
//
//   [PYR: ON]  [20] % of last [4] trades   = +$6.80
//   (result of the last trades x percent = money added to the risk;
//    hover the amount for the details)
//
// Only the % risk mode uses it (see RG_GUI_CalculateRiskLot).
//====================================================

string g_RG_PYRUI_Sig="";

string RG_PYRUI_N(string part)
{
   string n="PYR_"+part;

   return(RG_PREFIX+n);
}

bool RG_PYRUI_Edit(string name,int x,int y,int w,int h,string text)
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
   ObjectSetInteger(0,name,OBJPROP_COLOR,RG_GUI_EDIT_TEXT);
   ObjectSetInteger(0,name,OBJPROP_BORDER_COLOR,RG_GUI_BORDER);
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,RG_GUI_FS(8));
   ObjectSetString(0,name,OBJPROP_FONT,RG_GUI_FONT);
   ObjectSetInteger(0,name,OBJPROP_ALIGN,ALIGN_CENTER);
   // READONLY: MT4 never starts its own editor (it froze / ignored typing).
   // A click gives the box the keyboard (RG_FocusEdit in the main file).
   ObjectSetInteger(0,name,OBJPROP_READONLY,true);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_SELECTED,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,name,OBJPROP_BACK,false);
   ObjectSetInteger(0,name,OBJPROP_ZORDER,60000);
   ObjectSetString(0,name,OBJPROP_TEXT,text);

   return(true);
}

// y = top of the ALLOWED LOT card
void RG_GUI_CreatePyramidControls(int x,int y,int w)
{
   int cx=x+RG_GUI_PAD+RG_GUI_S(8);
   int ry=y+RG_GUI_S(34);
   int h=RG_GUI_S(20);
   int tY=ry+RG_GUI_S(3);

   int btnW=RG_GUI_S(72);
   int pctW=RG_GUI_S(40);
   int nW=RG_GUI_S(30);
   int g=RG_GUI_S(10);

   int xPct=cx+btnW+g;
   int xTxt1=xPct+pctW+RG_GUI_S(8);
   int xN=xTxt1+RG_GUI_S(68);
   int xTxt2=xN+nW+RG_GUI_S(8);
   int xInfo=xTxt2+RG_GUI_S(56);

   RG_GUI_CreateButton(RG_PYRUI_N("BTN"),"PYR: OFF",cx,ry,btnW,h,RG_GUI_HEADER_BG,RG_GUI_TEXT,RG_GUI_Z_BUTTON);
   ObjectSetInteger(0,RG_PYRUI_N("BTN"),OBJPROP_FONTSIZE,RG_GUI_FS(7));

   RG_PYRUI_Edit(RG_PYRUI_N("PCT"),xPct,ry,pctW,h,"20");
   RG_GUI_CreateText(RG_PYRUI_N("T1"),"% of last",xTxt1,tY,RG_GUI_MUTED,RG_GUI_FS(8),RG_GUI_Z_TEXT);
   RG_PYRUI_Edit(RG_PYRUI_N("N"),xN,ry,nW,h,"4");
   RG_GUI_CreateText(RG_PYRUI_N("T2"),"trades",xTxt2,tY,RG_GUI_MUTED,RG_GUI_FS(8),RG_GUI_Z_TEXT);
   RG_GUI_CreateText(RG_PYRUI_N("INFO"),"",xInfo,tY,RG_GUI_MUTED,RG_GUI_FS(8),RG_GUI_Z_TEXT);

   g_RG_PYRUI_Sig="";
   RG_GUI_UpdatePyramidControls();
}

string RG_PYRUI_Money(double v)
{
   string sign=(v>=0.0 ? "+$" : "-$");

   return(sign+DoubleToString(MathAbs(v),2));
}

void RG_GUI_UpdatePyramidControls()
{
   if(ObjectFind(0,RG_PYRUI_N("BTN"))<0)
      return;

   bool on=RG_PyramidEnabled();
   bool pctMode=(RG_RuntimeRiskMode()==RG_RISK_PERCENT);
   double pct=RG_PyramidPercentValue();
   int n=RG_PyramidTradesValue();

   string onText=(on ? "1" : "0");
   string sig=onText+"|"+DoubleToString(pct,2)+"|"+IntegerToString(n);

   // Edit boxes are rewritten only when the stored values change, so typing
   // is never interrupted.
   if(sig!=g_RG_PYRUI_Sig)
   {
      g_RG_PYRUI_Sig=sig;

      ObjectSetString(0,RG_PYRUI_N("BTN"),OBJPROP_TEXT,(on ? "PYR: ON" : "PYR: OFF"));
      ObjectSetInteger(0,RG_PYRUI_N("BTN"),OBJPROP_BGCOLOR,(on ? RG_GUI_GREEN : RG_GUI_HEADER_BG));
      ObjectSetInteger(0,RG_PYRUI_N("BTN"),OBJPROP_COLOR,RG_GUI_TEXT);
      ObjectSetInteger(0,RG_PYRUI_N("BTN"),OBJPROP_STATE,false);

      ObjectSetString(0,RG_PYRUI_N("PCT"),OBJPROP_TEXT,DoubleToString(pct,(pct==MathFloor(pct) ? 0 : 1)));
      ObjectSetString(0,RG_PYRUI_N("N"),OBJPROP_TEXT,IntegerToString(n));
   }

   string info="";
   string tip="Pyramid sizing: % risk mode only";
   color ic=RG_GUI_MUTED;

   if(!pctMode)
   {
      info="% mode only";
   }
   else if(on)
   {
      int used=0;
      double net=RG_PyramidNetResult(n,used);
      double add=net*pct/100.0;

      // Short text (the card is narrow): the money added to / removed from the
      // risk. The full explanation is in the tooltip.
      info="= "+RG_PYRUI_Money(add);

      if(used<n)
         info+=" ("+IntegerToString(used)+")";

      tip="Last "+IntegerToString(used)+" closed trades: "+RG_PYRUI_Money(net)+
          "  x "+DoubleToString(pct,(pct==MathFloor(pct) ? 0 : 1))+"%  =  "+RG_PYRUI_Money(add)+
          " added to the risk";

      ic=(add>=0.0 ? RG_GUI_GREEN : RG_GUI_RED);
   }

   ObjectSetString(0,RG_PYRUI_N("INFO"),OBJPROP_TEXT,info);
   ObjectSetString(0,RG_PYRUI_N("INFO"),OBJPROP_TOOLTIP,tip);
   ObjectSetInteger(0,RG_PYRUI_N("INFO"),OBJPROP_COLOR,ic);
}

//====================================================
// Events
//====================================================

void RG_PYRUI_Changed()
{
   g_RG_PYRUI_Sig="";
   g_RG_PyrCacheTick=0;

   RG_GUI_UpdatePyramidControls();
   RG_GUI_UpdateRiskInfo();
   RG_TV_RedrawPreview();
}

bool RG_PYRUI_HandleClick(string name)
{
   if(name!=RG_PYRUI_N("BTN"))
      return(false);

   ObjectSetInteger(0,name,OBJPROP_STATE,false);

   RG_PyramidSetEnabled(!RG_PyramidEnabled());
   RG_PYRUI_Changed();

   return(true);
}

bool RG_PYRUI_HandleEndEdit(string name)
{
   if(name==RG_PYRUI_N("PCT"))
   {
      string t=ObjectGetString(0,name,OBJPROP_TEXT);
      StringReplace(t,",",".");
      StringReplace(t,"%","");

      double v=StringToDouble(t);

      if(v>=0.0)
         RG_PyramidSetPercent(v);

      RG_PYRUI_Changed();
      return(true);
   }

   if(name==RG_PYRUI_N("N"))
   {
      RG_PyramidSetTrades((int)MathRound(StringToDouble(ObjectGetString(0,name,OBJPROP_TEXT))));
      RG_PYRUI_Changed();
      return(true);
   }

   return(false);
}

#endif
