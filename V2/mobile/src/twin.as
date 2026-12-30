// ---- the twin: a match between two people, played without pictures ----
// An online match exists twice on every device. The twin is the match itself: these same scripts in a world of their own
// (play/twin.js), without clips, sounds and hands. It is the same on both devices, and it can be taken back and played again
// when an order arrives late. What stands on the screen only follows it (roll.as).
// In the twin both sides are people: ccTwo is on, nobody has a computer (L.ccB is empty) and both build yards are kept here
// (L.ccYd). "good" is always the side that counts as friend, whoever plays it. Everywhere else ccTwo stays off, so matches
// against the computer and the missions run as if this file did not exist.
// Nothing in here may look at a clip, the clock, an option or CC. What a player should see or hear is written down with ccNote,
// which play/twin.js provides: it is no part of the match and may be shown late, or once only if a turn is played twice.
ccTwo = false;
function ccTwinNew(map, sup, seed)
{
   ccTwo = true;
   ccMir = false;
   ccSk.map = map;
   ccSk.side = "good";
   // the skill at which both sides play by the same numbers
   ccSk.lv = 2;
   ccSk.both = false;
   ccSk.sup = sup ? true : false;
   ccNextSeed = seed;
   var n = function(){};
   panel = {level:40 + map,state:"hidden",sfx:{play:n},cheatCashup:false,cheatBuildspeed:false,cheatFirepower:false,cheatShields:false,cheatShroud:false};
   panel.game = new Game(panel,"good",40 + map);
   return panel.game.level;
}
// what only the screen needs is left out: called before anything stands on the map
function ccTwinQuiet(L)
{
   var n = function(){};
   var A = L.arena;
   A.shroud = {active:true,all:false,tiles:new Array(),reveal:n,clear:n,handle:n,free:n};
   A.ccG = {scorch:n,bare:n,cell:n,look:n,free:n};
   L.construction.resetTotals = n;
   L.ccAlert = n;
   L.explode = function(x, y, soft){ ccNote("boom",x,y,soft ? 1 : 0); };
   // a cry of pain goes with the loss of health, which the screen sees by itself
   L.makeNoise = function(s)
   {
      if(s.indexOf("_pain_") < 0){ ccNote("noise",this.ccId,s); }
   };
   L.ccYd = {good:ccTwoYard(),evil:ccTwoYard()};
   L.ccMinedOppo = 0;
}
// one turn: what Level.handle does, without what belongs to the screen. q: the orders given for it. After the end of the match
// nothing changes any more
function ccTwinTurn(L, q)
{
   if(!L.active){ return undefined; }
   L.count++;
   var i = 0;
   while(i < q.length)
   {
      L.ccQ.push(q[i]);
      i++;
   }
   var l = L.units;
   i = l.length - 1;
   while(i > -1)
   {
      if(l[i].hilite){ l[i].hilite = false; }
      i--;
   }
   l = L.buildings;
   i = l.length - 1;
   while(i > -1)
   {
      if(l[i].hilite){ l[i].hilite = false; }
      i--;
   }
   L.cleanup();
   ccTurn(L);
   ccTwinGrow(L.arena);
   i = L.weapons.length - 1;
   while(i > -1)
   {
      L.weapons[i].handle();
      i--;
   }
   i = L.units.length - 1;
   while(i > -1)
   {
      L.units[i].handle();
      i--;
   }
   i = L.buildings.length - 1;
   while(i > -1)
   {
      L.buildings[i].handle();
      i--;
   }
   ccTwoRun(L,"good");
   ccTwoRun(L,"evil");
}
// crystals grow; where there is a screen, arena.handle does it
function ccTwinGrow(A)
{
   var l = A.baitList;
   var g = A.baitGrow;
   var i = l.length - 1;
   while(i > -1)
   {
      var t = l[i];
      var c = A.baits[t.x];
      var v = c[t.y];
      if(ccBig)
      {
         if(!ccOreTurn(A,t,v,g)){ l.splice(i,1); }
      }
      else if(v < 100){ c[t.y] = v + g; }
      i--;
   }
}
// ---- a person's build yard: the side panel's rules, for either side and without a panel ----
// b, u: what is in the works, bp, up: how far, bDone, uDone: finished and waiting; qb, qu: what comes next; dry: no money for it
function ccTwoYard()
{
   var y = ccYardNew();
   y.qb = new Array();
   y.qu = new Array();
   y.dry = false;
   return y;
}
// may this side order it: its own things, and those of a building it has captured
function ccCan(L, side, type)
{
   var k = type.substr(0,2);
   var f = type.substr(2);
   if(f == "_" + side){ return ccMay(L,side,type) ? true : false; }
   if(ccXNeeds(k)){ return ccXMay(L,side,type); }
   if(k == "UA" || k == "UB"){ return L.findBuilding("BC" + f,side) != false; }
   if(k == "UC"){ return L.findBuilding("BC" + f,side) != false && L.findBuilding("BG" + f,side) != false; }
   if(k == "UE"){ return L.findBuilding("BE" + f,side) != false; }
   return false;
}
function ccTotal(L, side, type)
{
   var l = type.charAt(0) == "B" ? L.buildings : L.units;
   var n = 0;
   var i = l.length - 1;
   while(i > -1)
   {
      if(l[i].active && l[i].type == type && l[i].team == side){ n++; }
      i--;
   }
   return n;
}
function ccTwoFree(L, side, type){ return ccCan(L,side,type) && ccTotal(L,side,type) < ccXMost(L,side,type); }
// the orders of the build yard; true when it was one
function ccTwoOrder(L, o)
{
   var k = o.k;
   if(k == "make" || k == "swap"){ return true; }
   if(k != "build" && k != "unbuild" && k != "scrap" && k != "place" && k != "strike"){ return false; }
   var Y = L.ccYd[o.s];
   if(k == "strike")
   {
      if(Y.u.substr(0,2) != "UK" || !Y.uDone){ return true; }
      Y.u = "";
      Y.up = 0;
      Y.uDone = false;
      // both sides are warned and have the same time to run
      L.ccStrikes.push({t:L.count + 115,x:o.x,y:o.y,s:o.s});
      ccSay(L,o.s,"INT_radaronline","int_cc_strike_own");
      ccSay(L,o.s == "good" ? "evil" : "good","INT_warning","int_cc_strike");
      return true;
   }
   var st = L.construction.shortcuts[o.n];
   if(!st){ return true; }
   var b = st.isBuilding;
   if(k == "place")
   {
      if(Y.b != o.n || !Y.bDone){ return true; }
      if(!ccCanPlace(L,o.s,o.n,o.x,o.y))
      {
         ccSay(L,o.s,"INT_invalid","");
         return true;
      }
      ccTwoClear(Y,true);
      ccSay(L,o.s,"INT_breakground","");
      var n = new Building(L,o.n,o.x,o.y,o.s);
      L.buildings.push(n);
      if(ccBig){ ccAside(L,n); }
      return true;
   }
   if(k == "scrap")
   {
      // a finished building nobody wants: the whole price comes back
      if(Y.b != o.n || !Y.bDone){ return true; }
      ccTwoClear(Y,true);
      ccPay(L,o.s,- st.cost);
      ccSay(L,o.s,"INT_collect","");
      return true;
   }
   if(k == "unbuild")
   {
      var q = b ? Y.qb : Y.qu;
      var i = q.length - 1;
      while(i > -1)
      {
         if(q[i] == o.n)
         {
            q.splice(i,1);
            ccSay(L,o.s,"INT_invalid","");
            return true;
         }
         i--;
      }
      if((b ? Y.b : Y.u) == o.n){ ccTwoDrop(L,o.s,Y,b); }
      return true;
   }
   if((b ? Y.b == o.n && !Y.bDone : Y.u == o.n && !Y.uDone) && !o.q)
   {
      ccTwoDrop(L,o.s,Y,b);
      return true;
   }
   if(!ccTwoFree(L,o.s,o.n)){ ccSay(L,o.s,"INT_invalid",""); }
   else if(!(b ? Y.b : Y.u).length){ ccTwoStart(L,o.s,Y,b,o.n); }
   else if(o.q && !st.superweapon && ccTotal(L,o.s,o.n) + ccTwoPending(Y,b,o.n) < ccXMost(L,o.s,o.n))
   {
      (b ? Y.qb : Y.qu).push(o.n);
      ccSay(L,o.s,"INT_cursor_select","");
   }
   else { ccSay(L,o.s,"INT_invalid",""); }
   return true;
}
function ccTwoPending(Y, b, n)
{
   var q = b ? Y.qb : Y.qu;
   var c = (b ? Y.b : Y.u) == n ? 1 : 0;
   var i = q.length - 1;
   while(i > -1)
   {
      if(q[i] == n){ c++; }
      i--;
   }
   return c;
}
function ccTwoStart(L, side, Y, b, n)
{
   if(!ccCash(L,side))
   {
      ccSay(L,side,"INT_nofunds","");
      return undefined;
   }
   ccTwoClear(Y,b);
   if(b){ Y.b = n; }
   else { Y.u = n; }
   ccSay(L,side,"INT_construction","");
}
function ccTwoClear(Y, b)
{
   if(b)
   {
      Y.b = "";
      Y.bp = 0;
      Y.bDone = false;
   }
   else
   {
      Y.u = "";
      Y.up = 0;
      Y.uDone = false;
   }
}
// called off with its money back, unless it is nearly done (ccLate in match.as). A finished building goes into the bin
function ccTwoDrop(L, side, Y, b)
{
   var n = b ? Y.b : Y.u;
   var p = b ? Y.bp : Y.up;
   if((b ? Y.bDone : Y.uDone) || ccTooLate(p,L.construction.shortcuts[n]))
   {
      ccSay(L,side,"INT_invalid",b && Y.bDone ? "int_cc_bin" : "int_cc_late");
      return undefined;
   }
   ccYardBack(L,side,n,p);
   ccTwoClear(Y,b);
   ccSay(L,side,"INT_invalid","");
}
// one turn of work in a person's yard. What an item needs may fall in the meantime: then it is off, and its money comes back
function ccTwoRun(L, side)
{
   var Y = L.ccYd[side];
   var s = L.construction.shortcuts;
   var p;
   if(Y.b.length && !ccCan(L,side,Y.b))
   {
      ccYardBack(L,side,Y.b,Y.bp);
      ccTwoClear(Y,true);
      ccSay(L,side,"INT_invalid","");
   }
   if(Y.u.length && !ccCan(L,side,Y.u))
   {
      ccYardBack(L,side,Y.u,Y.up);
      ccTwoClear(Y,false);
      ccSay(L,side,"INT_invalid","");
   }
   if(!Y.b.length && Y.qb.length){ ccTwoNext(L,side,Y,true); }
   if(!Y.u.length && Y.qu.length){ ccTwoNext(L,side,Y,false); }
   var dry = false;
   if(Y.b.length && !Y.bDone)
   {
      p = ccYardStep(L,side,Y,Y.b,Y.bp);
      if(p == Y.bp){ dry = true; }
      Y.bp = p;
      if(p >= s[Y.b].constructionTime)
      {
         Y.bDone = true;
         ccSay(L,side,"INT_constructioncomplete_building",ccBaseLine(s[Y.b]));
      }
   }
   if(Y.u.length && !Y.uDone)
   {
      p = ccYardStep(L,side,Y,Y.u,Y.up);
      if(p == Y.up){ dry = true; }
      Y.up = p;
      if(p >= s[Y.u].constructionTime)
      {
         if(s[Y.u].superweapon)
         {
            Y.uDone = true;
            ccSay(L,side,"INT_constructioncomplete_building","");
         }
         else
         {
            ccTwoUnit(L,side,Y.u);
            ccTwoClear(Y,false);
            ccSay(L,side,"INT_constructioncomplete_unit","");
         }
      }
   }
   if(dry != Y.dry){ Y.dry = dry; }
}
function ccTwoNext(L, side, Y, b)
{
   var q = b ? Y.qb : Y.qu;
   while(q.length)
   {
      var n = q.shift();
      if(ccTwoFree(L,side,n))
      {
         ccTwoStart(L,side,Y,b,n);
         return undefined;
      }
   }
}
function ccTwoUnit(L, side, type)
{
   var u = new Unit(L,type,null,null,0.125 * ccRnd(8),side);
   L.units.push(u);
   var r = L.ccRally[side][u.stats.home.type];
   if(r && !u.stats.miner && !u.stats.boomerang)
   {
      u.nav.voyage(r.x,r.y,true);
      u.hilite = false;
   }
}
