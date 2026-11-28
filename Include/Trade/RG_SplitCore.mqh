#ifndef __RG_SPLITCORE_MQH__
#define __RG_SPLITCORE_MQH__

#include <RG_Settings.mqh>
#include <RG_Runtime.mqh>
#include <Trade/RG_MultiTP.mqh>

//====================================================
// RiskGuard MT4
// SPLIT ORDERS - one SET, one order per Take Profit
//
// With TP1 / TP2 / TP3 in the Preview, SET opens up to three orders:
//
//   order 1: TP1, share of the volume (default 40%)
//   order 2: TP2, share of the volume (default 30%)
//   order 3: TP3, whatever remains   (default 30%)
//
// All orders share the same Stop Loss and the same group id in their
// comment:  "RG G<group> T<level>".  They are ordinary MT4 orders - the
// chart shows their native Entry / SL / TP lines, each TP line can be dragged
// in MT4, and every panel button (BE, RF, TR, X ...) works per order.
//
// A trade made of several orders counts ONCE for "Active x/N".
//====================================================

// Allocation made by RG_SplitAllocate()
int    g_RG_SplitCount=0;
int    g_RG_SplitLevel[3];     // TP level 1..3 of each order
double g_RG_SplitLots[3];      // volume of each order
double g_RG_SplitTP[3];        // Preview TP price of each order

// Total volume opened by the last SET (the Journal records it as the
// volume of the whole trade). 0 = a single order.
double g_RG_SplitLastTotal=0.0;

//====================================================
// SPLIT SETTINGS (panel: ALLOWED LOT card, third line)
//
//   parts  : 1 = no split (one order, TP1)   2 = TP1+TP2   3 = TP1+TP2+TP3
//   share  : volume % of the TP1 order and of the TP2 order
//            (the farthest TP order always receives the rest)
// parts and shares: per account AND symbol. EA inputs = first-run defaults.
//====================================================

string RG_SplitKey(string name)
{
   return("RG_SPLIT_"+name+"_"+IntegerToString(AccountNumber()));
}

// HAMI10zI: the NUMBER OF PARTS and the volume SHARES are kept PER SYMBOL (a trader
// may use 3 parts on USDJPY, 1 on XAUUSD, 2 on NQ100). GlobalVariable names are limited to 63
// characters, so a very long symbol name is cut to fit.
string RG_SplitSymKey(string name)
{
   string base=RG_SplitKey(name)+"_";
   string sym=Symbol();
   int room=63-StringLen(base);

   if(room<1) room=1;

   if(StringLen(sym)>room)
      sym=StringSubstr(sym,0,room);

   return(base+sym);
}

// Value of this symbol; a symbol that has none yet starts from the old
// account-wide value (upgrade), otherwise from `def`.
double RG_SplitReadValue(string name,double def)
{
   string ks=RG_SplitSymKey(name);

   if(GlobalVariableCheck(ks))
      return(GlobalVariableGet(ks));

   string kl=RG_SplitKey(name);

   if(GlobalVariableCheck(kl))
      return(GlobalVariableGet(kl));

   return(def);
}

int RG_SplitPartsValue()
{
   int v=(int)MathRound(RG_SplitReadValue("PARTS",3.0));

   if(v<1) v=1;
   if(v>3) v=3;

   return(v);
}

void RG_SplitSetParts(int v)
{
   if(v<1) v=1;
   if(v>3) v=3;

   GlobalVariableSet(RG_SplitSymKey("PARTS"),(double)v);
}

int RG_SplitPctValue(int level)
{
   // HAMI10zK: the volume shares follow the number of parts: per symbol too.
   int v=(int)MathRound(RG_SplitReadValue("P"+IntegerToString(level),(double)RG_RuntimeDefaultTPClose(level)));

   if(v<0) v=0;
   if(v>100) v=100;

   return(v);
}

void RG_SplitSetPct(int level,int v)
{
   if(level<1 || level>3)
      return;

   if(v<0) v=0;
   if(v>100) v=100;

   GlobalVariableSet(RG_SplitSymKey("P"+IntegerToString(level)),(double)v);
}

// Make the Preview follow the split settings: TP levels beyond 'parts' are
// removed, missing ones are created (same default distances as a new
// Preview) and the volume shares are applied.
void RG_SplitApplyToPreviewEx(int direction)
{
   if(!RG_RuntimeUseTakeProfit())
      return;

   double entry=RG_RuntimePreviewEntry();
   double sl=RG_RuntimePreviewSL();

   if(entry<=0.0)
      return;

   int parts=RG_SplitPartsValue();

   RG_RuntimePreviewCompactTPs();

   for(int i=parts+1;i<=3;i++)
      RG_RuntimeSetPreviewTPn(i,0.0);

   double sign=(direction==OP_BUY ? 1.0 : -1.0);
   double r=MathAbs(entry-sl);

   if(sl<=0.0 || r<=0.0)
      r=Point*200.0;

   double prev=entry;

   for(int n=1;n<=parts;n++)
   {
      double price=RG_RuntimePreviewTPn(n);

      if(price<=0.0)
      {
         double mult=1.0;

         if(n==1) mult=RG_RuntimeInitialRR();
         else if(n==2) mult=TP2_ExtraR;
         else mult=TP3_ExtraR;

         if(mult<=0.0)
            mult=1.0;

         price=NormalizeDouble(prev+sign*r*mult,Digits);
         RG_RuntimeSetPreviewTPn(n,price);
      }

      prev=price;
   }

   for(int k=1;k<=3;k++)
      RG_RuntimeSetPreviewTPClose(k,RG_SplitPctValue(k));

   RG_RuntimeSetPreviewPrices(entry,sl,RG_RuntimePreviewTPn(1));
}

void RG_SplitApplyToPreview()
{
   if(!RG_RuntimePreviewActive())
      return;

   RG_SplitApplyToPreviewEx(RG_RuntimePreviewDirection());
}

// "RG G123456 T2"  ->  group 123456, level 2
// Ticket number after "from #" / "to #" in a comment ("from #123" is written by
// MT4 on the remainder of a partially closed order, "to #456" on the closed part).
int RG_SplitLinkedTicket(string comment,bool from)
{
   string tag=(from ? "from #" : "to #");
   int p=StringFind(comment,tag,0);

   if(p<0)
      return(0);

   return((int)StringToInteger(StringSubstr(comment,p+StringLen(tag),12)));
}

bool RG_SplitParseDirect(string comment,int &gid,int &level)
{
   gid=0;
   level=0;

   int p=StringFind(comment,"RG G",0);

   if(p<0)
      return(false);

   int q=StringFind(comment," T",p);

   if(q<0)
      return(false);

   gid=(int)StringToInteger(StringSubstr(comment,p+4,q-(p+4)));
   level=(int)StringToInteger(StringSubstr(comment,q+2,1));

   return(gid>0 && level>=1 && level<=3);
}

// HAMI10zF: TICKET REGISTRY.
// MT4 rewrites the comment of a partially closed order: the closed part gets
// "to #<new ticket>" and the remainder "from #<old ticket>" - the SET tag
// "RG G<id> T<n>" is lost on BOTH. So the tag can no longer be found by
// following comments. Every order opened by a split SET is therefore also
// stored here (ticket -> group*10+level, GlobalVariable, account-wide), and
// the remainder of a partial close inherits the entry of its parent.
string RG_SplitRegKey(int ticket)
{
   return("RG_STK_"+IntegerToString(AccountNumber())+"_"+IntegerToString(ticket));
}

void RG_SplitRegSet(int ticket,int gid,int level)
{
   if(ticket<=0 || gid<=0 || level<1 || level>3)
      return;

   GlobalVariableSet(RG_SplitRegKey(ticket),(double)gid*10.0+(double)level);
}

bool RG_SplitRegGet(int ticket,int &gid,int &level)
{
   gid=0;
   level=0;

   if(ticket<=0)
      return(false);

   string key=RG_SplitRegKey(ticket);

   if(!GlobalVariableCheck(key))
      return(false);

   int v=(int)MathRound(GlobalVariableGet(key));

   gid=v/10;
   level=v%10;

   if(gid>0 && level>=1 && level<=3)
      return(true);

   gid=0;
   level=0;

   return(false);
}

// The group of an order is found by (1) the SET tag in its comment,
// (2) the registry entry of the order itself (closed part "to #..."),
// (3) the registry entry of its parent ("from #...") or the old comment chain.
// Must be called with the order selected whose comment is `comment` (every
// caller does); the selected order is restored afterwards.
bool RG_SplitParse(string comment,int &gid,int &level)
{
   if(RG_SplitParseDirect(comment,gid,level))
      return(true);

   bool hasTo=(StringFind(comment,"to #",0)>=0);
   int link=RG_SplitLinkedTicket(comment,true);

   if(!hasTo && link<=0)
      return(false);

   int cur=OrderTicket();
   bool own=(cur>0 && OrderComment()==comment);

   if(own && RG_SplitRegGet(cur,gid,level))
      return(true);

   if(link<=0)
   {
      gid=0;
      level=0;
      return(false);
   }

   bool found=false;

   for(int hop=0;hop<8 && link>0;hop++)
   {
      if(RG_SplitRegGet(link,gid,level))
      {
         found=true;
         break;
      }

      if(!OrderSelect(link,SELECT_BY_TICKET))
         break;

      string c2=OrderComment();

      if(RG_SplitParseDirect(c2,gid,level))
      {
         found=true;
         break;
      }

      link=RG_SplitLinkedTicket(c2,true);
   }

   if(cur>0)
      OrderSelect(cur,SELECT_BY_TICKET);

   if(!found)
   {
      gid=0;
      level=0;
      return(false);
   }

   // Remember the remainder too, so a second partial close still resolves.
   if(own && !GlobalVariableCheck(RG_SplitRegKey(cur)))
      RG_SplitRegSet(cur,gid,level);

   return(true);
}

int RG_SplitNewGroupId()
{
   string k="RG_SPLIT_SEQ";

   double seq=0.0;

   if(GlobalVariableCheck(k))
      seq=GlobalVariableGet(k);

   seq+=1.0;

   GlobalVariableSet(k,seq);

   return(100000+(int)MathMod(seq,900000.0));
}

string RG_SplitComment(int gid,int level)
{
   return("RG G"+IntegerToString(gid)+" T"+IntegerToString(level));
}

// Divide the total volume between the TP orders of the Preview.
// Returns the number of orders (0 = no TP: a single order without TP).
//   * a level whose share is below the minimum lot gets no order,
//   * a level that would leave less than the minimum lot gets no order,
//   * the LAST (farthest) TP always receives what remains.
// So 0.01 lot with 30/30/40 gives one order on TP3.
int RG_SplitAllocate(double totalLot,string sym)
{
   g_RG_SplitCount=0;

   if(!RG_RuntimeUseTakeProfit())
      return(0);

   int last=0;

   for(int n=1;n<=3;n++)
      if(RG_RuntimePreviewTPn(n)>0.0)
         last=n;

   if(last==0)
      return(0);

   double remaining=totalLot;

   for(int i=1;i<=3;i++)
   {
      double price=RG_RuntimePreviewTPn(i);

      if(price<=0.0)
         continue;

      double vol=0.0;

      if(i==last)
         vol=remaining;
      else
         vol=RG_MTP_PartialVolume(sym,totalLot,remaining,RG_RuntimePreviewTPClose(i));

      if(vol>remaining)
         vol=remaining;

      if(vol<=0.0)
         continue;

      g_RG_SplitLevel[g_RG_SplitCount]=i;
      g_RG_SplitLots[g_RG_SplitCount]=NormalizeDouble(vol,2);
      g_RG_SplitTP[g_RG_SplitCount]=price;
      g_RG_SplitCount++;

      remaining-=vol;

      if(remaining<=0.0000001)
         break;
   }

   return(g_RG_SplitCount);
}

//====================================================
// Counting: a trade made of several orders counts once
//====================================================

int g_RG_SplitSeen[64];
int g_RG_SplitSeenCount=0;

void RG_SplitSeenReset()
{
   g_RG_SplitSeenCount=0;
}

// true when this order starts a NEW trade (single order, or the first order
// of its group seen so far).
bool RG_SplitCountsNew(string comment)
{
   int gid=0;
   int level=0;

   if(!RG_SplitParse(comment,gid,level))
      return(true);

   for(int i=0;i<g_RG_SplitSeenCount;i++)
      if(g_RG_SplitSeen[i]==gid)
         return(false);

   if(g_RG_SplitSeenCount<64)
   {
      g_RG_SplitSeen[g_RG_SplitSeenCount]=gid;
      g_RG_SplitSeenCount++;
   }

   return(true);
}

//====================================================
// HAMI10zC: LINK of the parts of one split position.
// ON  = a stop-loss move made on the PANEL (BE / RF / TR) on one part is
//       applied to every open part of the same SET (same "RG G<id>").
// OFF = each part is managed alone. Default ON.
//====================================================
string RG_SplitLinkKey()
{
   // HAMI10zJ: one LINK switch for the whole account (was per chart).
   return("RG_SPLIT_LINK_"+IntegerToString(AccountNumber()));
}

bool RG_SplitLinkEnabled()
{
   string key=RG_SplitLinkKey();

   if(GlobalVariableCheck(key))
      return(GlobalVariableGet(key)>0.5);

   return(true);
}

void RG_SplitSetLinkEnabled(bool on)
{
   GlobalVariableSet(RG_SplitLinkKey(),on ? 1.0 : 0.0);
}

// Open market orders of the same split group as `ticket` (including itself).
// A ticket that is not part of a split gives just itself.
int RG_SplitGroupOpenTickets(int ticket,int &tickets[])
{
   ArrayResize(tickets,0);

   if(ticket<=0)
      return(0);

   ArrayResize(tickets,1);
   tickets[0]=ticket;

   if(!OrderSelect(ticket,SELECT_BY_TICKET,MODE_TRADES))
      return(1);

   int gid=0,lvl=0;
   string sym=OrderSymbol();

   if(!RG_SplitParse(OrderComment(),gid,lvl))
      return(1);

   for(int i=0;i<OrdersTotal();i++)
   {
      if(!OrderSelect(i,SELECT_BY_POS,MODE_TRADES))
         continue;

      int ot=OrderType();

      if(ot!=OP_BUY && ot!=OP_SELL)
         continue;

      if(OrderTicket()==ticket || OrderSymbol()!=sym)
         continue;

      int g2=0,l2=0;

      if(!RG_SplitParse(OrderComment(),g2,l2) || g2!=gid)
         continue;

      int n=ArraySize(tickets);
      ArrayResize(tickets,n+1);
      tickets[n]=OrderTicket();
   }

   // The loop changed the selected order.
   OrderSelect(ticket,SELECT_BY_TICKET,MODE_TRADES);

   return(ArraySize(tickets));
}

#endif
