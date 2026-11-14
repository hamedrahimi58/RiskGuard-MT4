#ifndef __RG_SPLIT_UI_MQH__
#define __RG_SPLIT_UI_MQH__

#include <RG_Settings.mqh>
#include <RG_Runtime.mqh>
#include <Trade/RG_SplitCore.mqh>

//====================================================
// RiskGuard MT4
// SPLIT CONTROLS (third line of the ALLOWED LOT card, TRADE tab)
//
//   PARTS [3]   VOLUME % [40] [30] rest   0.04+0.03+0.03
//
//   PARTS   1 = no split: ONE order with the TP1 target
//           2 = TP1 + TP2 orders      3 = TP1 + TP2 + TP3 orders
//   VOLUME  share of the TP1 and TP2 order; the farthest TP order always
//           receives the rest (a volume that cannot be divided goes to it).
//
// The values are remembered; the Preview follows them at once.
//====================================================

string g_RG_SPLITUI_Sig="";

string RG_SPLITUI_N(string part)
{
   string n="SPL_"+part;

   return(RG_PREFIX+n);
}

bool RG_SPLITUI_Edit(string name,int x,int y,int w,int h,string text)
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
void RG_GUI_CreateSplitControls(int x,int y,int w)
{
   int cx=x+RG_GUI_PAD+RG_GUI_S(8);
   int ry=y+RG_GUI_S(64);
   int h=RG_GUI_S(20);
   int tY=ry+RG_GUI_S(3);

   // Layout uses estimated text widths so the whole row (including the
   // lot list on the right) always stays inside the card. The lot list is
   // right-aligned to the card edge; its font shrinks only for very long lists.
   int gap=RG_GUI_S(10);
   int x1=cx;
   int xParts=x1+RG_GUI_S(46)+gap;
   int xVol=xParts+RG_GUI_S(26)+gap;
   int xP1=xVol+RG_GUI_S(50)+gap;
   int xP2=xP1+RG_GUI_S(38)+RG_GUI_S(8);
   int xRest=xP2+RG_GUI_S(38)+gap;
   int xInfoRight=x+w-RG_GUI_PAD-RG_GUI_S(10);

   RG_GUI_CreateText(RG_SPLITUI_N("T0"),"PARTS",x1,tY,RG_GUI_MUTED,RG_GUI_FS(8),RG_GUI_Z_TEXT);
   RG_SPLITUI_Edit(RG_SPLITUI_N("PARTS"),xParts,ry,RG_GUI_S(26),h,"3");
   RG_GUI_CreateText(RG_SPLITUI_N("T1"),"VOL %",xVol,tY,RG_GUI_MUTED,RG_GUI_FS(8),RG_GUI_Z_TEXT);
   RG_SPLITUI_Edit(RG_SPLITUI_N("P1"),xP1,ry,RG_GUI_S(38),h,"40");
   RG_SPLITUI_Edit(RG_SPLITUI_N("P2"),xP2,ry,RG_GUI_S(38),h,"30");
   RG_GUI_CreateText(RG_SPLITUI_N("T2"),"rest",xRest,tY,RG_GUI_MUTED,RG_GUI_FS(8),RG_GUI_Z_TEXT);
   RG_GUI_CreateText(RG_SPLITUI_N("INFO"),"",xInfoRight,tY,RG_GUI_MUTED,RG_GUI_FS(8),RG_GUI_Z_TEXT);
   ObjectSetInteger(0,RG_SPLITUI_N("INFO"),OBJPROP_ANCHOR,ANCHOR_RIGHT_UPPER);

   g_RG_SPLITUI_Sig="";
   RG_GUI_UpdateSplitControls();
}

// Locked boxes are dimmed and ignore the click (the object itself is always
// READONLY, the keyboard is handled by RG_FocusEditKey).
bool g_RG_SPLITUI_LockParts=false;
bool g_RG_SPLITUI_LockP1=false;
bool g_RG_SPLITUI_LockP2=false;

void RG_SPLITUI_SetEditable(string name,bool editable)
{
   if(name==RG_SPLITUI_N("PARTS")) g_RG_SPLITUI_LockParts=!editable;
   if(name==RG_SPLITUI_N("P1"))    g_RG_SPLITUI_LockP1=!editable;
   if(name==RG_SPLITUI_N("P2"))    g_RG_SPLITUI_LockP2=!editable;

   ObjectSetInteger(0,name,OBJPROP_READONLY,true);
   ObjectSetInteger(0,name,OBJPROP_BGCOLOR,(editable ? RG_GUI_EDIT_BG : C'16,22,38'));
}

bool RG_SPLITUI_IsLocked(string name)
{
   if(name==RG_SPLITUI_N("PARTS")) return(g_RG_SPLITUI_LockParts);
   if(name==RG_SPLITUI_N("P1"))    return(g_RG_SPLITUI_LockP1);
   if(name==RG_SPLITUI_N("P2"))    return(g_RG_SPLITUI_LockP2);

   return(false);
}

void RG_GUI_UpdateSplitControls()
{
   if(ObjectFind(0,RG_SPLITUI_N("PARTS"))<0)
      return;

   bool tpOn=RG_RuntimeUseTakeProfit();

   // While a Preview exists it shows the real number of TP levels.
   int parts=RG_SplitPartsValue();

   if(RG_RuntimePreviewActive() && tpOn)
   {
      int count=RG_RuntimePreviewTPCount();

      if(count>=1)
         parts=count;
   }

   int p1=RG_SplitPctValue(1);
   int p2=RG_SplitPctValue(2);

   if(RG_RuntimePreviewActive() && tpOn)
   {
      p1=RG_RuntimePreviewTPClose(1);
      p2=RG_RuntimePreviewTPClose(2);
   }

   string sig=IntegerToString(parts)+"|"+IntegerToString(p1)+"|"+IntegerToString(p2)+"|"+(tpOn?"1":"0");

   // Edit boxes are rewritten only when the stored values change, so typing
   // is never interrupted.
   if(sig!=g_RG_SPLITUI_Sig)
   {
      g_RG_SPLITUI_Sig=sig;

      ObjectSetString(0,RG_SPLITUI_N("PARTS"),OBJPROP_TEXT,IntegerToString(parts));
      ObjectSetString(0,RG_SPLITUI_N("P1"),OBJPROP_TEXT,IntegerToString(p1));
      ObjectSetString(0,RG_SPLITUI_N("P2"),OBJPROP_TEXT,IntegerToString(p2));

      RG_SPLITUI_SetEditable(RG_SPLITUI_N("PARTS"),tpOn);
      RG_SPLITUI_SetEditable(RG_SPLITUI_N("P1"),(tpOn && parts>=2));
      RG_SPLITUI_SetEditable(RG_SPLITUI_N("P2"),(tpOn && parts>=3));
   }

   // Real result for the current Preview: volume of each order.
   string info="";

   if(!tpOn)
   {
      info="TP off";
   }
   else if(RG_RuntimePreviewActive())
   {
      double lot=RG_GUI_CalculateRiskLot(RG_RuntimePreviewDirection(),RG_RuntimePreviewEntry(),RG_RuntimePreviewSL());

      if(lot>0.0)
      {
         int n=RG_SplitAllocate(lot,Symbol());

         if(n<=1)
            info="1 order";
         else
         {
            for(int i=0;i<n;i++)
            {
               if(i>0)
                  info+="+";

               info+=DoubleToString(g_RG_SplitLots[i],2);
            }
         }
      }
   }

   // Long lists (big lots) get a smaller font instead of leaving the card.
   int infoLen=StringLen(info);
   int infoFs=RG_GUI_FS(8);
   if(infoLen>16) infoFs=RG_GUI_FS(6);
   else if(infoLen>14) infoFs=RG_GUI_FS(7);
   ObjectSetInteger(0,RG_SPLITUI_N("INFO"),OBJPROP_FONTSIZE,infoFs);
   ObjectSetString(0,RG_SPLITUI_N("INFO"),OBJPROP_TEXT,info);
}

//====================================================
// Events
//====================================================

void RG_SPLITUI_Changed()
{
   g_RG_SPLITUI_Sig="";

   // The Preview follows the new settings at once.
   RG_SplitApplyToPreview();
   RG_TV_RedrawPreview();

   RG_GUI_UpdateSplitControls();
   RG_GUI_UpdateRiskInfo();
}

bool RG_SPLITUI_HandleEndEdit(string name)
{
   if(name==RG_SPLITUI_N("PARTS"))
   {
      RG_SplitSetParts((int)MathRound(StringToDouble(ObjectGetString(0,name,OBJPROP_TEXT))));
      RG_SPLITUI_Changed();
      return(true);
   }

   if(name==RG_SPLITUI_N("P1") || name==RG_SPLITUI_N("P2"))
   {
      string t=ObjectGetString(0,name,OBJPROP_TEXT);
      StringReplace(t,"%","");

      int level=(name==RG_SPLITUI_N("P1") ? 1 : 2);

      RG_SplitSetPct(level,(int)MathRound(StringToDouble(t)));
      RG_SPLITUI_Changed();
      return(true);
   }

   return(false);
}

#endif
