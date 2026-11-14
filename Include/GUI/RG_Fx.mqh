#ifndef RG_FX_MQH
#define RG_FX_MQH

//====================================================
// HAMI visual effects (phase 4a)
//
// Pure decoration. Native MT4 objects cannot glow or shade, so these are small
// ARGB bitmaps (ResourceCreate + OBJ_BITMAP_LABEL) drawn ABOVE/AROUND the real
// buttons. No button, name or click path is replaced: every effect object is
// named RG_FX_* so it moves with the panel and is removed by RG_DeletePanel()
// on every rebuild. Effects are drawn once per rebuild, never on the timer.
//
// Set g_RG_FX_Enabled=false to turn all of it off (plain phase 3 look).
//====================================================

bool g_RG_FX_Enabled=true;

#define RG_FX_PREFIX RG_PREFIX+"FX_"

uint RG_FX_Pack(int a,int r,int g,int b)
{
   if(a<0)   a=0;
   if(a>255) a=255;
   if(r<0)   r=0;
   if(r>255) r=255;
   if(g<0)   g=0;
   if(g>255) g=255;
   if(b<0)   b=0;
   if(b>255) b=255;
   return(((uint)a<<24)|((uint)r<<16)|((uint)g<<8)|(uint)b);
}

// Creates/updates the resource and the bitmap label that shows it.
bool RG_FX_Put(string tag,int x,int y,int w,int h,uint &px[],int zorder)
{
   if(w<=0 || h<=0)
      return(false);

   string res="HAMI_FX_"+tag;
   string obj=RG_FX_PREFIX+tag;

   if(!ResourceCreate(res,px,w,h,0,0,w,COLOR_FORMAT_ARGB_NORMALIZE))
      return(false);

   if(ObjectFind(0,obj)<0)
      if(!ObjectCreate(0,obj,OBJ_BITMAP_LABEL,0,0,0))
         return(false);

   ObjectSetInteger(0,obj,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,obj,OBJPROP_ANCHOR,ANCHOR_LEFT_UPPER);
   ObjectSetInteger(0,obj,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,obj,OBJPROP_YDISTANCE,y);
   ObjectSetString(0,obj,OBJPROP_BMPFILE,0,"::"+res);
   ObjectSetString(0,obj,OBJPROP_BMPFILE,1,"::"+res);
   ObjectSetInteger(0,obj,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,obj,OBJPROP_SELECTED,false);
   ObjectSetInteger(0,obj,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,obj,OBJPROP_BACK,false);
   // Click priority 0: effects are decoration and must never take a click
   // away from the real button/label underneath (the halo bitmap covers the
   // whole button rectangle, only its pixels are transparent).
   ObjectSetInteger(0,obj,OBJPROP_ZORDER,0);
   return(true);
}

// Soft glow around a w x h rectangle; the rectangle itself stays transparent.
void RG_FX_Halo(string tag,int x,int y,int w,int h,color c,int pad,int maxAlpha,int zorder)
{
   if(pad<2)
      pad=2;

   int W=w+(2*pad);
   int H=h+(2*pad);

   uint px[];
   if(ArrayResize(px,W*H)<0)
      return;

   int r=(int)(c&0xFF);
   int g=(int)((c>>8)&0xFF);
   int b=(int)((c>>16)&0xFF);

   for(int j=0;j<H;j++)
   {
      for(int i=0;i<W;i++)
      {
         double dx=0.0;
         double dy=0.0;

         if(i<pad)           dx=pad-i;
         else if(i>=pad+w)   dx=i-(pad+w-1);

         if(j<pad)           dy=pad-j;
         else if(j>=pad+h)   dy=j-(pad+h-1);

         double d=MathSqrt((dx*dx)+(dy*dy));
         int a=0;

         if(d>0.0)
         {
            double t=1.0-(d/(double)pad);
            if(t>0.0)
               a=(int)(maxAlpha*MathPow(t,1.5));
         }

         px[(j*W)+i]=RG_FX_Pack(a,r,g,b);
      }
   }

   RG_FX_Put(tag,x-pad,y-pad,W,H,px,zorder);
}

// Single bitmap per button: thin light line on the top edge and thin shade on
// the bottom edge (3D feel); the middle stays fully transparent. Same-size
// buttons share one resource. strength: 100 = bright button, ~45 = dark button.
string g_RG_FX_GlossKeys[];

void RG_FX_Gloss(string tag,int x,int y,int w,int h,int strength,int zorder)
{
   if(w<24 || h<14)
      return;

   string key="HAMI_FXG_"+IntegerToString(w)+"x"+IntegerToString(h)+"_"+IntegerToString(strength);
   string obj=RG_FX_PREFIX+tag;

   bool known=false;
   for(int k=0;k<ArraySize(g_RG_FX_GlossKeys);k++)
      if(g_RG_FX_GlossKeys[k]==key) { known=true; break; }

   if(!known)
   {
      uint px[];
      if(ArrayResize(px,w*h)<0)
         return;
      ArrayInitialize(px,0);

      int tA0=(85*strength)/100;
      int tA1=(28*strength)/100;
      int bA0=(30*strength)/100;
      int bA1=(70*strength)/100;
      if(strength<70)
      {
         bA0=(45*(100-strength))/100;
         bA1=(95*(100-strength))/100;
      }

      for(int i=1;i<w-1;i++)
      {
         px[(1*w)+i]=RG_FX_Pack(tA0,255,255,255);
         px[(2*w)+i]=RG_FX_Pack(tA1,255,255,255);
         px[((h-3)*w)+i]=RG_FX_Pack(bA0,0,0,0);
         px[((h-2)*w)+i]=RG_FX_Pack(bA1,0,0,0);
      }

      if(!ResourceCreate(key,px,w,h,0,0,w,COLOR_FORMAT_ARGB_NORMALIZE))
         return;

      int n=ArraySize(g_RG_FX_GlossKeys);
      ArrayResize(g_RG_FX_GlossKeys,n+1);
      g_RG_FX_GlossKeys[n]=key;
   }

   if(ObjectFind(0,obj)<0)
      if(!ObjectCreate(0,obj,OBJ_BITMAP_LABEL,0,0,0))
         return;

   ObjectSetInteger(0,obj,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,obj,OBJPROP_ANCHOR,ANCHOR_LEFT_UPPER);
   ObjectSetInteger(0,obj,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,obj,OBJPROP_YDISTANCE,y);
   ObjectSetString(0,obj,OBJPROP_BMPFILE,0,"::"+key);
   ObjectSetString(0,obj,OBJPROP_BMPFILE,1,"::"+key);
   ObjectSetInteger(0,obj,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,obj,OBJPROP_SELECTED,false);
   ObjectSetInteger(0,obj,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,obj,OBJPROP_BACK,false);
   ObjectSetInteger(0,obj,OBJPROP_ZORDER,0);
}

// Same, but reads the geometry of an existing button; optional glow halo.
void RG_FX_ButtonGlow(string tag,string button,color glow,int pad,int maxAlpha,bool halo)
{
   if(ObjectFind(0,button)<0)
      return;

   int x=(int)ObjectGetInteger(0,button,OBJPROP_XDISTANCE);
   int y=(int)ObjectGetInteger(0,button,OBJPROP_YDISTANCE);
   int w=(int)ObjectGetInteger(0,button,OBJPROP_XSIZE);
   int h=(int)ObjectGetInteger(0,button,OBJPROP_YSIZE);

   if(halo)
      RG_FX_Halo(tag+"_H",x,y,w,h,glow,pad,maxAlpha,0);

}

// Shade every static panel button. Live position rows (RG_POS_*) and the
// header toggle are skipped: rows scroll/redraw all the time.
void RG_FX_GlossAll()
{
   int total=ObjectsTotal(0,0,OBJ_BUTTON);
   for(int i=0;i<total;i++)
   {
      string name=ObjectName(0,i,0,OBJ_BUTTON);

      if(StringFind(name,RG_PREFIX,0)!=0)
         continue;
      if(StringFind(name,RG_FX_PREFIX,0)==0)
         continue;
      if(name==RG_GUI_PANEL_TOGGLE)
         continue;
      if(StringFind(name,RG_GUI_POS_PREFIX,0)==0)
         continue;

      int x=(int)ObjectGetInteger(0,name,OBJPROP_XDISTANCE);
      int y=(int)ObjectGetInteger(0,name,OBJPROP_YDISTANCE);
      int w=(int)ObjectGetInteger(0,name,OBJPROP_XSIZE);
      int h=(int)ObjectGetInteger(0,name,OBJPROP_YSIZE);
      color fill=(color)ObjectGetInteger(0,name,OBJPROP_BGCOLOR);

      int r=(int)(fill&0xFF);
      int g=(int)((fill>>8)&0xFF);
      int b=(int)((fill>>16)&0xFF);
      int strength=((r+g+b)<200 ? 45 : 100);

      RG_FX_Gloss("GL_"+StringSubstr(name,StringLen(RG_PREFIX)),x,y,w,h,strength,0);
   }
}

// Header bottom: soft glow rising from a thin bright accent line, strongest
// in the middle and fading to both sides. Plus a faint highlight on the top.
void RG_FX_HeaderEdges(int x,int y,int w,int h,int zorder)
{
   if(w<40 || h<12)
      return;

   color c=RG_PAL_ACCENT_LIGHT;
   int r=(int)(c&0xFF);
   int g=(int)((c>>8)&0xFF);
   int b=(int)((c>>16)&0xFF);

   int rows=6;
   uint px[];
   ArrayResize(px,w*rows);

   int alphaRow[6]={14,28,46,70,255,150};

   for(int i=0;i<w;i++)
   {
      double t=(double)i/(double)(w-1);
      double bell=MathPow(MathSin(3.14159265*t),0.6);
      for(int k=0;k<rows;k++)
         px[(k*w)+i]=RG_FX_Pack((int)(alphaRow[k]*bell),r,g,b);
   }

   RG_FX_Put("HDR_LINE",x,y+h-rows,w,rows,px,zorder);

   uint tp[];
   ArrayResize(tp,w);
   for(int n=0;n<w;n++)
   {
      double tt=(double)n/(double)(w-1);
      double bl=MathPow(MathSin(3.14159265*tt),0.6);
      tp[n]=RG_FX_Pack((int)(55*bl),255,255,255);
   }
   RG_FX_Put("HDR_TOP",x,y,w,1,tp,zorder);
}

// Called once after every panel rebuild (see RG_CreatePanel wrapper).
void RG_FX_Apply()
{
   if(!g_RG_FX_Enabled)
      return;

   // Header
   if(ObjectFind(0,RG_GUI_HEADER)>=0)
   {
      int hx=(int)ObjectGetInteger(0,RG_GUI_HEADER,OBJPROP_XDISTANCE);
      int hy=(int)ObjectGetInteger(0,RG_GUI_HEADER,OBJPROP_YDISTANCE);
      int hw=(int)ObjectGetInteger(0,RG_GUI_HEADER,OBJPROP_XSIZE);
      int hh=(int)ObjectGetInteger(0,RG_GUI_HEADER,OBJPROP_YSIZE);
      RG_FX_HeaderEdges(hx,hy,hw,hh,RG_GUI_Z_BUTTON+8);
   }

   // Soft glow around the active tab and the three main trade buttons
   string tabs[3];
   tabs[0]=RG_GUI_TRADE_TAB;
   tabs[1]=RG_GUI_TOOLS_TAB;
   tabs[2]=RG_GUI_JOURNAL_TAB;
   for(int i=0;i<3;i++)
   {
      if(ObjectFind(0,tabs[i])<0)
         continue;
      if((color)ObjectGetInteger(0,tabs[i],OBJPROP_BGCOLOR)==RG_GUI_BLUE)
         RG_FX_Halo("TAB_H",
                    (int)ObjectGetInteger(0,tabs[i],OBJPROP_XDISTANCE),
                    (int)ObjectGetInteger(0,tabs[i],OBJPROP_YDISTANCE),
                    (int)ObjectGetInteger(0,tabs[i],OBJPROP_XSIZE),
                    (int)ObjectGetInteger(0,tabs[i],OBJPROP_YSIZE),
                    RG_PAL_ACCENT,RG_GUI_S(6),150,0);
   }

   if(ObjectFind(0,RG_GUI_BUY)>=0)
      RG_FX_ButtonGlow("BUY",RG_GUI_BUY,RG_PAL_GREEN,RG_GUI_S(5),135,true);
   if(ObjectFind(0,RG_GUI_SELL)>=0)
      RG_FX_ButtonGlow("SELL",RG_GUI_SELL,RG_PAL_RED,RG_GUI_S(5),135,true);
   if(ObjectFind(0,RG_GUI_SET)>=0)
      RG_FX_ButtonGlow("SET",RG_GUI_SET,RG_PAL_ACCENT,RG_GUI_S(5),150,true);

   // 3D shading on every static button
   RG_FX_GlossAll();

   ChartRedraw();
}

#endif
