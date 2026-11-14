#ifndef __RG_LEVEL_EDIT_MQH__
#define __RG_LEVEL_EDIT_MQH__

#include <RG_Settings.mqh>
#include <RG_Runtime.mqh>
#include <Trade/RG_MultiTP.mqh>
#include <GUI/RG_TradeVisualization.mqh>
#include <GUI/RG_PosOverlay.mqh>

//====================================================
// RiskGuard MT4
// EDIT TAGS ON THE PREVIEW / POSITION
//
// Handles the price boxes and buttons that sit next to every level of the
// drawing (see RG_TV_DrawModel):
//
//   Entry / SL price box   type a price + Enter
//   TPn price box          type a price + Enter
//   TPn close % box        type a number + Enter
//   TPn SL-action button   Keep SL -> BE -> RF -> previous TP
//   TPn TR button          arm Trailing when the TP is reached
//   TPn x button           delete the TP (levels renumber)
//
// The same tags work on the Preview (nothing is sent to the broker) and on a
// live position / pending order (SL, TP plan and pending Entry are applied).
//====================================================

// Which drawing does an object belong to? ticket = 0 -> Preview.
// Only tag objects (kind starts with "G") are accepted.
bool RG_LE_Resolve(string name,int &ticket,string &kind)
{
   ticket=0;
   kind="";

   string pk=RG_TV_KindOf(name,RG_TV_PV_NS);

   if(pk!="")
   {
      ticket=0;
      kind=pk;
      return(StringSubstr(kind,0,1)=="G");
   }

   int t=0;
   string k="";

   if(RG_PO_ParseName(name,t,k))
   {
      ticket=t;
      kind=k;
      return(StringSubstr(kind,0,1)=="G");
   }

   return(false);
}

void RG_LE_Redraw(int ticket)
{
   if(ticket==0)
      RG_TV_RedrawPreview();
   else
      RG_PO_Redraw(ticket);
}

//====================================================
// Typed values
//====================================================

bool RG_LE_HandleEndEdit(string name)
{
   int ticket=0;
   string kind="";

   if(!RG_LE_Resolve(name,ticket,kind))
      return(false);

   if(ticket>0 && !RG_MTP_IsOpenTicket(ticket))
   {
      RG_PO_Update();
      return(true);
   }

   // Keep the edit tag on screen while the trader is working with it.
   RG_TV_KeepSelection();

   string text=ObjectGetString(0,name,OBJPROP_TEXT);

   StringReplace(text,",",".");
   StringReplace(text,"%","");
   StringReplace(text," ","");

   double value=StringToDouble(text);

   int direction=RG_RuntimePreviewDirection();

   int pLvl=RG_TV_LevelOfKind(kind,"GP");
   int cLvl=RG_TV_LevelOfKind(kind,"GC");

   if(kind=="GE")
   {
      if(value>0.0)
      {
         if(ticket==0)
            RG_TV_PreviewSetEntry(direction,value);
         else
            RG_PO_ApplyEntry(ticket,value);
      }
   }
   else if(kind=="GS")
   {
      if(value>0.0)
      {
         if(ticket==0)
            RG_TV_PreviewSetSL(direction,value);
         else
            RG_PO_ApplySL(ticket,value);
      }
   }
   else if(pLvl>0)
   {
      if(value>0.0)
      {
         if(ticket==0)
            RG_TV_PreviewSetTP(direction,pLvl,value);
         else
            RG_PO_SetTP(ticket,pLvl,value);
      }
   }
   else if(cLvl>0)
   {
      int pct=(int)MathRound(value);

      if(pct<0) pct=0;
      if(pct>100) pct=100;

      if(ticket==0)
      {
         RG_RuntimeSetPreviewTPClose(cLvl,pct);
      }
      else
      {
         RGTPPlan plan;

         if(RG_MTP_Load(ticket,plan) && !plan.hit[cLvl-1] && plan.price[cLvl-1]>0.0)
         {
            plan.closePct[cLvl-1]=pct;
            RG_MTP_Save(ticket,plan);
         }
      }
   }

   // Re-draw so an invalid text is replaced by the real value.
   RG_LE_Redraw(ticket);

   return(true);
}

//====================================================
// Buttons
//====================================================

bool RG_LE_HandleClick(string name)
{
   int ticket=0;
   string kind="";

   if(!RG_LE_Resolve(name,ticket,kind))
      return(false);

   int aLvl=RG_TV_LevelOfKind(kind,"GA");
   int tLvl=RG_TV_LevelOfKind(kind,"GT");
   int xLvl=RG_TV_LevelOfKind(kind,"GX");

   // Edit boxes also raise click events: nothing to do for them.
   if(aLvl==0 && tLvl==0 && xLvl==0)
      return(false);

   RG_TV_KeepSelection();

   if(ObjectFind(0,name)>=0)
      ObjectSetInteger(0,name,OBJPROP_STATE,false);

   if(ticket>0 && !RG_MTP_IsOpenTicket(ticket))
   {
      RG_PO_Update();
      return(true);
   }

   int lvl=(aLvl>0 ? aLvl : (tLvl>0 ? tLvl : xLvl));

   if(ticket==0)
   {
      if(!RG_RuntimePreviewActive())
         return(true);

      if(aLvl>0)
      {
         RG_RuntimeSetPreviewTPAction(lvl,RG_MTP_NextAction(RG_RuntimePreviewTPAction(lvl)));
      }
      else if(tLvl>0)
      {
         RG_RuntimeSetPreviewTPTrail(lvl,!RG_RuntimePreviewTPTrail(lvl));
      }
      else
      {
         RG_RuntimeSetPreviewTPn(lvl,0.0);
         RG_RuntimePreviewCompactTPs();

         RG_RuntimeSetPreviewPrices(
            RG_RuntimePreviewEntry(),
            RG_RuntimePreviewSL(),
            RG_RuntimePreviewTPn(1)
         );
      }

      RG_TV_RedrawPreview();

      return(true);
   }

   // Live position
   if(xLvl>0)
   {
      RG_PO_DeleteLevel(ticket,xLvl);
      return(true);
   }

   RGTPPlan plan;

   if(RG_MTP_Load(ticket,plan) && !plan.hit[lvl-1] && plan.price[lvl-1]>0.0)
   {
      if(aLvl>0)
         plan.action[lvl-1]=RG_MTP_NextAction(plan.action[lvl-1]);
      else
         plan.trail[lvl-1]=!plan.trail[lvl-1];

      RG_MTP_Save(ticket,plan);
   }

   RG_PO_Redraw(ticket);

   return(true);
}

#endif
