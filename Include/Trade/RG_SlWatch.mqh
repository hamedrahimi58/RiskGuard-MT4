#ifndef __RG_SLWATCH_MQH__
#define __RG_SLWATCH_MQH__

//====================================================
// HAMI10zF: SL SNAPSHOT used to LINK the parts of a split position when the
// stop line is dragged on the CHART.
//
// MT4 sends the OrderModify of a dragged SL line itself - the EA gets no
// event. The EA therefore remembers the SL of every part it has seen and
// compares it each moment. Every SL change made by the EA itself (BE, RF,
// trailing, split manager) calls RG_SplitLinkNoteSL() right after the
// modify, so only changes made from OUTSIDE (chart drag, terminal dialog,
// phone) look like a manual move.
//====================================================

#define RG_SW_MAX 128

int    g_RG_SW_Ticket[RG_SW_MAX];
double g_RG_SW_SL[RG_SW_MAX];       // SL the EA expects the part to have
double g_RG_SW_Prev[RG_SW_MAX];     // SL before the last EA modify (-1 = unknown)
uint   g_RG_SW_NoteTick[RG_SW_MAX]; // time of the last EA modify (0 = none)
int    g_RG_SW_Count=0;

int RG_SW_Find(int ticket)
{
   for(int i=0;i<g_RG_SW_Count;i++)
      if(g_RG_SW_Ticket[i]==ticket)
         return(i);

   return(-1);
}

void RG_SW_Set(int ticket,double sl)
{
   if(ticket<=0)
      return;

   int i=RG_SW_Find(ticket);

   if(i<0)
   {
      if(g_RG_SW_Count>=RG_SW_MAX)
         return;

      i=g_RG_SW_Count;
      g_RG_SW_Count++;
      g_RG_SW_Ticket[i]=ticket;
      g_RG_SW_Prev[i]=-1.0;
      g_RG_SW_NoteTick[i]=0;
   }

   g_RG_SW_SL[i]=sl;
}

// Forget tickets that are no longer open.
void RG_SW_Prune()
{
   int i=0;

   while(i<g_RG_SW_Count)
   {
      bool keep=false;

      if(OrderSelect(g_RG_SW_Ticket[i],SELECT_BY_TICKET))
         keep=(OrderCloseTime()==0);

      if(keep)
      {
         i++;
         continue;
      }

      g_RG_SW_Count--;
      g_RG_SW_Ticket[i]=g_RG_SW_Ticket[g_RG_SW_Count];
      g_RG_SW_SL[i]=g_RG_SW_SL[g_RG_SW_Count];
      g_RG_SW_Prev[i]=g_RG_SW_Prev[g_RG_SW_Count];
      g_RG_SW_NoteTick[i]=g_RG_SW_NoteTick[g_RG_SW_Count];
   }
}

// Call right after the EA itself changed the SL of `ticket`.
// The terminal may still report the OLD SL for a moment after OrderModify,
// so the old value is kept too: the watcher ignores it for a while.
void RG_SplitLinkNoteSL(int ticket,double newSL)
{
   if(ticket<=0)
      return;

   double prev=-1.0;
   int i=RG_SW_Find(ticket);

   if(i>=0)
      prev=g_RG_SW_SL[i];
   else if(OrderTicket()==ticket)
      prev=OrderStopLoss();

   RG_SW_Set(ticket,newSL);

   i=RG_SW_Find(ticket);

   if(i>=0)
   {
      g_RG_SW_Prev[i]=prev;
      g_RG_SW_NoteTick[i]=GetTickCount();
   }
}

#endif
