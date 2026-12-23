// ---- Hard and Lunatic in the story missions ----
// The same commander thinks for the enemy, using only the units the mission gives it. Easy and Normal never start it.
// g: a guard under fire calls every guard within this many tiles; afterwards they go back to their posts
// h: wanderers gather until they are worth this much, then hit a weak spot together
// f: no attack before this turn; p: pause between attacks; c: most that goes out at once (all counted from the end of the tutorial)
// r: [first turn, then every, how many] guards that leave to join the attackers
// a: strike fighters choose their targets, with at least this pause between raids
// b: its fighters are replaced as they fall, so it presses on
// w: until this turn the wanderers roam freely, as the mission opens; n: this many of them always do
// l: values Lunatic uses instead
// y: [army, first turn, pause] for a working enemy headquarters: it rebuilds what it loses and trains up to that much army
ccMis = {
   m3:{g:5,h:400,f:3000,p:850,c:700,r:[2600,2400,2],l:{f:3200,p:900,c:600}},
   m4:{g:4,h:700,f:1500,p:500},
   m5:{g:3,h:1200,f:3000,p:1100,c:1800,r:[6000,3000,1]},
   m6:{g:4,h:1200,f:2500,p:900,c:1800,b:1},
   m7:{g:6,h:1800,f:1500,p:600,r:[3000,2500,2]},
   m8:{g:4},
   m10:{g:6,h:2400,f:5000,p:1700,c:3600,a:500,y:[5000,5500,700]},
   m14:{g:3,h:600,f:1800,p:650,c:1200},
   m15:{g:3},
   m16:{g:5,h:1200,f:1500,p:650,c:2400},
   m18:{g:5,h:800,f:2000,p:600,a:500},
   m19:{g:4},
   m20:{g:6,h:2400,f:5000,p:1700,c:3600,a:500,y:[5000,5500,700]},
   m21:{g:4,h:400,f:2300,p:900,c:400,n:2},
   m22:{g:5,h:400,f:300,p:500,w:1400,y:[3000,5000,700]},
   m23:{a:700},
   m26:{g:4},
   m28:{g:4},
   m29:{g:4},
   m31:{g:4},
   m32:{g:5}
};
// Lunatic's damage bonus is smaller where you have a handful of units and no way to replace them, and in two
// missions that endless enemy numbers already make hard
ccFew = {m14:1,m21:1,m8:1,m9:1,m12:1,m13:1,m15:1,m17:1,m19:1,m24:1,m26:1,m27:1,m28:1,m29:1,m31:1,m32:1,m33:1};
function cmStart(L)
{
   if(L.ccDiff > 2 && ccFew["m" + L.level]){ L.ccPain = 5; }
   var M = ccMis["m" + L.level];
   if(!M || !(L.ccDiff > 1)){ return undefined; }
   if(L.ccDiff > 2 && M.l)
   {
      var N = new Object();
      for(var k in M){ N[k] = M[k]; }
      for(k in M.l){ N[k] = M.l[k]; }
      M = N;
   }
   var side = L.parent.oppo;
   var foe = L.parent.team;
   var B = cbBrainNew(L,side,L.ccDiff + 2,false);
   B.m = M;
   B.last = 0;
   B.was = new Array();
   B.aim = 0;
   // where the mission gives the enemy endless money, losses are nothing to run from
   B.brave = M.b || L.cashOppo > 50000;
   B.care = B.brave ? 0.2 : 0.7;
   // home is the enemy's main building, the target end is yours; without one, wherever the units stand
   var h = cmMain(L,side);
   var e = cmMain(L,foe);
   if(!h || !e){ B.m = {g:M.g}; }
   B.hx = h ? h.x : 1;
   B.hy = h ? h.y : 1;
   B.ex = e ? e.x : 1;
   B.ey = e ? e.y : 1;
   B.fx = B.hx;
   B.fy = B.hy;
   B.dh = cbFieldNew(L,B.hx,B.hy);
   B.df = cbFieldNew(L,B.ex,B.ey);
   cbFieldRun(L,B.dh,5000);
   cbFieldRun(L,B.df,5000);
   // gather near home, never more than a third of the way to you
   var d = B.df.d[B.hx][B.hy];
   if(cmHouse(L,side) && d > 12){ cbFront(L,B,limit(Math.floor(d / 3),4,9)); }
   var i = 0;
   while(i < L.buildings.length)
   {
      var b = L.buildings[i];
      if(b.team == side && b.stats.topLeftX > 0)
      {
         var f = ccFoot[b.type.substr(0,2)];
         B.was.push({n:b.type,x:b.stats.topLeftX - f[0],y:b.stats.topLeftY - f[1]});
      }
      i++;
   }
   if(B.m.y)
   {
      B.yard = ccYardNew();
      B.bT = B.m.y[1];
      B.uT = B.m.y[1];
      if(L.ccDiff > 2)
      {
         L.ccPain = 5;
         B.yard.speed = 10;
         L.ccBonus = 1.25;
      }
   }
}
function cmHouse(L, side)
{
   var i = 0;
   while(i < L.buildings.length)
   {
      if(L.buildings[i].active && L.buildings[i].team == side && L.buildings[i].stats.topLeftX > 0){ return true; }
      i++;
   }
   return false;
}
// the building a side is run from
function cmMain(L, side)
{
   var l = ["BA","BK","BC","BE","BG","BF","BB"];
   var i = 0;
   while(i < l.length)
   {
      var j = 0;
      while(j < L.buildings.length)
      {
         var b = L.buildings[j];
         if(b.active && b.team == side && b.stats.topLeftX > 0 && b.type.substr(0,2) == l[i]){ return b.stats.dockPos; }
         j++;
      }
      i++;
   }
   i = 0;
   while(i < L.units.length)
   {
      if(L.units[i].team == side && !L.units[i].stats.pickup){ return L.units[i].tilePos; }
      i++;
   }
   return false;
}
function cmTurn(L, B, P)
{
   if(L.training || !L.active){ return undefined; }
   if(!B.t0)
   {
      B.t0 = L.count;
      B.last = L.count;
   }
   if(B.n % P.mil == 3)
   {
      cmTake(L,B);
      var V = cbLook(L,B);
      if(B.m.g){ cmGuards(L,B,P,V); }
      if(B.m.h){ cmHunt(L,B,P,V); }
   }
   if(B.m.a && B.n % P.air == 6){ cbWing(L,B,P); }
   if(B.yard && B.n % 23 == 1){ cmYard(L,B,P); }
   if(L.level == 10 || L.level == 20){ cmStrike(L,B); }
}
// sort the enemy's units into guards, who keep their posts, and hunters, who answer to the commander
function cmTake(L, B)
{
   var M = B.m;
   var free = 0;
   var wild = 0;
   if(M.r && L.count >= (B.rT ? B.rT : B.t0 + M.r[0]))
   {
      free = M.r[2];
      B.rT = L.count + M.r[1];
   }
   var i = 0;
   while(i < L.units.length)
   {
      var u = L.units[i];
      if(u.active && u.team == B.s && u.hal && u.stats.weapon)
      {
         var k = u.hal.type;
         if(u.stats.boomerang)
         {
            if(M.a){ u.ccC = true; }
         }
         else if(u.ccPost)
         {
            var due = u.ccPost.t == "still" && u.hal.standStill && u.hal.standStill < L.count;
            if(free > 0 && !u.ccC || due)
            {
               free--;
               if(M.h){ cmFree(u); }
               else if(due)
               {
                  // its time has come: from now on it roams the map, as the mission meant it to
                  u.ccPost = false;
                  u.ccC = false;
                  u.hal.type = "seek";
               }
            }
         }
         else if(!u.ccC)
         {
            if(k == "still" && u.hal.standStill && u.hal.standStill < L.count || k == "seek")
            {
               // units walled in by the map stay as the mission placed them
               if(k == "seek" && (M.w && L.count < B.t0 + M.w || M.n && wild < M.n)){ wild++; }
               else if(M.h && (u.stats.flying || B.df.d[u.tilePos.x][u.tilePos.y])){ cmFree(u); }
            }
            else if(M.g && (k == "still" || k == "roam")){ u.ccPost = {x:u.tilePos.x,y:u.tilePos.y,t:k}; }
         }
      }
      i++;
   }
}
function cmFree(u)
{
   u.ccPost = false;
   u.ccC = true;
   u.target = false;
}
// guards: one under fire is everyone's business, but nobody is lured far from the post
function cmGuards(L, B, P, V)
{
   var calls = new Array();
   var out = new Array();
   var i = 0;
   var u;
   while(i < V.def.length)
   {
      u = V.def[i];
      if(u.target || u.ccHurtT && L.count - u.ccHurtT < 60){ calls.push(u); }
      if(u.ccC){ out.push(u); }
      i++;
   }
   i = 0;
   while(i < V.def.length && calls.length)
   {
      u = V.def[i];
      if(!u.ccC && cbNear(calls,u.posX,u.posY,B.m.g * 96).length)
      {
         u.ccC = true;
         u.target = false;
         u.ccCallT = L.count;
         out.push(u);
      }
      i++;
   }
   var go = new Array();
   var foes = new Array();
   i = 0;
   while(i < out.length)
   {
      u = out[i];
      var p = u.ccPost;
      var px = (p.x - 0.5) * 96;
      var py = (p.y - 0.5) * 96;
      var near = cbNear(V.foes,px,py,(B.m.g + 1.5) * 96);
      if(near.length)
      {
         u.ccCallT = L.count;
         go.push(u);
         var j = 0;
         while(j < near.length)
         {
            if(!near[j].ccSeen)
            {
               near[j].ccSeen = true;
               foes.push(near[j]);
            }
            j++;
         }
      }
      else if(L.count - u.ccCallT > 90)
      {
         // quiet again: back to the post, then on guard as before
         if(Math.abs(u.tilePos.x - p.x) <= 1 && Math.abs(u.tilePos.y - p.y) <= 1 || L.count - u.ccCallT > 900)
         {
            u.ccC = false;
            u.hal.type = p.t;
            u.target = false;
         }
         else if(!u.nav.npath && !(u.nav.path.length > 1) || u.nav.stuck > 3){ cbGo(B,u,p.x,p.y); }
      }
      i++;
   }
   i = 0;
   while(i < foes.length)
   {
      foes[i].ccSeen = false;
      i++;
   }
   if(go.length){ cbEngage(L,B,P,go,foes,false); }
}
// hunters: gather, strike together at a weak spot, pull out when it goes badly
function cmHunt(L, B, P, V)
{
   var alarm = cbIntruders(L,B,V);
   var i = B.g.length - 1;
   while(i >= 0)
   {
      var G = B.g[i];
      var us = V.by["g" + G.id];
      if(!us.length){ B.g.splice(i,1); }
      else { cbGroup(L,B,P,V,G,us); }
      i--;
   }
   if(!V.pool.length){ return undefined; }
   if(alarm.length)
   {
      cbEngage(L,B,P,V.pool,alarm,false);
      return undefined;
   }
   if(!(B.n % 5) || P.mil > 20){ cbPost(L,B,V.pool,B.fx,B.fy,3); }
   var M = B.m;
   var gap = M.p;
   var t = L.count;
   if(t < B.t0 + M.f || t < B.last + gap || cbSum(V.pool) < M.h && t < B.last + gap * 3){ return undefined; }
   var l = V.pool;
   if(M.c)
   {
      l = new Array();
      var n = 0;
      i = 0;
      while(i < V.pool.length && n < M.c)
      {
         l.push(V.pool[i]);
         n += V.pool[i].stats.cost;
         i++;
      }
   }
   cbStartGroup(L,B,V,"main",l);
   B.last = t;
   B.waves++;
}
// the enemy's build yard in the few missions that have one: lost buildings first, then troops
function cmYard(L, B, P)
{
   var y = B.yard;
   var cash = ccCash(L,B.s);
   var C = cbCount(L,B.s);
   var hot = B.lv > 4;
   var i = 0;
   var w;
   if(y.b.length && y.bDone)
   {
      while(i < B.was.length)
      {
         w = B.was[i];
         if(w.n == y.b && ccCanPlace(L,B.s,w.n,w.x,w.y))
         {
            ccOrder(L,B.s,"place",{n:w.n,x:w.x,y:w.y});
            B.bT = L.count + B.m.y[2] * (hot ? 1 : 1.4);
            return undefined;
         }
         i++;
      }
   }
   if(!y.b.length && L.count >= B.bT)
   {
      i = 0;
      while(i < B.was.length)
      {
         w = B.was[i];
         if(cash >= L.construction.shortcuts[w.n].cost && ccMay(L,B.s,w.n) && ccCanPlace(L,B.s,w.n,w.x,w.y) && !cmHot(L,B,w))
         {
            ccOrder(L,B.s,"build",{n:w.n});
            break;
         }
         i++;
      }
   }
   if(!y.u.length && L.count >= B.uT)
   {
      var army = 0;
      i = 0;
      while(i < L.units.length)
      {
         if(L.units[i].active && L.units[i].team == B.s && L.units[i].stats.weapon){ army += L.units[i].stats.cost; }
         i++;
      }
      var k = army < B.m.y[0] * (hot ? 1.15 : 1) ? cbNextUnit(L,B,P,C) : "";
      if(k.length && cash >= L.construction.shortcuts[k + "_" + B.s].cost)
      {
         ccOrder(L,B.s,"build",{n:k + "_" + B.s});
         B.uT = L.count + L.construction.shortcuts[k + "_" + B.s].constructionTime / 8 + B.m.y[2] * (hot ? 0.8 : 1);
      }
   }
}
// no building sites under fire
function cmHot(L, B, w)
{
   var i = 0;
   while(i < L.units.length)
   {
      var u = L.units[i];
      if(u.active && u.team == B.f && u.stats.weapon && Math.abs(u.tilePos.x - w.x) < 6 && Math.abs(u.tilePos.y - w.y) < 6){ return true; }
      i++;
   }
   return false;
}
// missions 10 and 20: the superweapon still comes every 5000 turns, now at the best target and with a warning
function cmStrike(L, B)
{
   var c = L.count % 5000;
   if(c == 4885 && L.findBuilding("BH_" + B.s,B.s))
   {
      var V = cbLook(L,B);
      var e = cbCluster(V);
      B.aim = e ? e.ccId : 0;
      L.parent.hud.showMessage(dialogue("int_cc_strike"));
      L.parent.sfx.play("INT_warning");
   }
   if(c == 0 && B.aim && L.ccAll[B.aim].active){ L.friendlyTarget = L.ccAll[B.aim]; }
}
