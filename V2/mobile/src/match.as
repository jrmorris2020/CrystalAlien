// ---- match core: one random source, one order list, the same yard rules for both sides ----
// Every order from a person or from the computer is plain data, stamped with its turn and side, and runs in ccExec.
// Nothing here reads the screen, the clock or the camera. See design/multiplayer.md.
ccSeed = 1;
ccNextSeed = 0;
function ccRnd(n)
{
   n = Math.floor(n);
   if(!(n > 0)){ return 0; }
   ccSeed = ccSeed * 16807 % 2147483647;
   return ccSeed % n;
}
function ccRndF()
{
   ccSeed = ccSeed * 16807 % 2147483647;
   return ccSeed / 2147483647;
}
function ccMatchInit(L)
{
   ccSeed = ccNextSeed ? ccNextSeed : 1 + random(2147483000);
   ccNextSeed = 0;
   L.ccSeed0 = ccSeed;
   var i = 0;
   while(i < 12)
   {
      ccRnd(2);
      i++;
   }
   L.ccIds = 0;
   L.ccAll = new Object();
   L.ccQ = new Array();
   L.ccB = new Object();
   // what each side has explored; a skirmish puts one in for people too
   L.ccEye = L.ccB;
   L.ccStrikes = new Array();
   // traps on the map and vehicles in them (trap.as), and what each side remembers of the ground (soft.as)
   L.ccTraps = new Array();
   L.ccCaught = new Array();
   L.ccFog = false;
   L.ccRally = {good:new Object(),evil:new Object()};
}
// a turret with nothing to shoot at turns to and fro
function ccIdle(b)
{
   var s = b.stats;
   if(!s.weapon || !s.rotatable || b.count % 4 || !b.blink || (b.friend ? b.parent.powerOff : b.parent.powerOffOppo)){ return undefined; }
   var a = b.angle + sgn(Math.sin(b.count / 100)) * 0.0625;
   b.angle = a >= 1 ? a - 1 : a < 0 ? a + 1 : a;
}
// ---- orders ----
function ccOrder(L, side, k, o)
{
   o.k = k;
   o.s = side;
   L.ccQ.push(o);
}
// an order from the person playing on this device, for the units they have selected
function ccSend(L, k, sel, g, x, y)
{
   var u = new Array();
   var i = 0;
   while(i < sel.length)
   {
      if(sel[i].isUnit){ u.push(sel[i].ccId); }
      i++;
   }
   ccOrder(L,L.parent.team,k,{u:u,g:g ? g.ccId : 0,x:x,y:y});
}
function ccRunOrders(L)
{
   // buildings go by the ground as it was when the turn began, whatever the orders before them did
   var i = L.ccQ.length - 1;
   while(i > -1)
   {
      if(L.ccQ[i].k == "place"){ cfUsed(L); }
      i--;
   }
   while(L.ccQ.length)
   {
      var o = L.ccQ.shift();
      o.t = L.count;
      if(L.ccRec){ L.ccRec.push(o); }
      ccExec(L,o);
   }
}
// something for the ears and eyes of whoever plays that side: a sound, a line of text (its name) and what it is about, for the button
// that jumps there. In a match between two people the twin only writes it down (twin.as)
function ccSay(L, side, snd, line, o)
{
   if(ccTwo)
   {
      ccNote("say",side,snd,line,o ? o.posX : 0,o ? o.posY : 0);
      return undefined;
   }
   if(side == L.parent.team && !L.ccB[side]){ ccSayNow(L,snd,line,o); }
}
function ccSayNow(L, snd, line, o)
{
   if(o){ L.ccAl = {x:o.posX,y:o.posY,t:L.count}; }
   if(snd.length){ L.parent.sfx.play(snd); }
   if(!line.length){ return undefined; }
   var s = dialogue(line);
   if(line == "int_cc_trap_set")
   {
      // when it is live and when it is gone, the first three times
      if(CC.trs > 2){ return undefined; }
      CC.trs = CC.trs ? CC.trs + 1 : 1;
      ccSave();
      s = s.split("#").join(Math.round(ccTrap.arm / 23)).split("*").join(Math.round(ccTrap.life / 23));
   }
   if(line == "int_cc_base"){ ccLong(L.parent.hud,s); }
   else { L.parent.hud.showMessage(s); }
}
function ccWake(u, me)
{
   u.count += u.stats.reaction - u.count % u.stats.reaction - ccRnd(20);
   // in the twin nobody is meant: whoever gave the order sees his own troops light up at once (roll.as), and nobody else should
   if(me && !ccTwo)
   {
      u.hilite = true;
      u.ordered = true;
   }
}
function ccExec(L, o)
{
   if(ccTwo && ccTwoOrder(L,o)){ return undefined; }
   // whether a person gave it. In the twin both sides are people
   var me = ccTwo || o.s == L.parent.team && !L.ccB[o.s];
   var us = new Array();
   var i = 0;
   while(i < o.u.length)
   {
      var u = L.ccAll[o.u[i]];
      // passengers of a dropship wait off the map and take no orders
      if(u.active && u.team == o.s && !(u.posX < 0)){ us.push(u); }
      i++;
   }
   var g = o.g ? L.ccAll[o.g] : false;
   if(!g.active){ g = false; }
   // a Scout that is told anything else leaves its trap
   i = us.length - 1;
   while(i > -1)
   {
      us[i].ccLay = 0;
      i--;
   }
   if(o.k == "move")
   {
      i = 0;
      while(i < us.length)
      {
         us[i].freeBlock();
         us[i].target = false;
         i++;
      }
      if(ccSkOn){ ccBoxes(L,us,Math.ceil(o.x / 96),Math.ceil(o.y / 96)); }
      i = 0;
      while(i < us.length)
      {
         if(me){ us[i].ordered = true; }
         var b = us[i].ccBox;
         if(b){ us[i].nav.voyage((b.tx - 0.5) * 96,(b.ty - 0.5) * 96,me); }
         else { us[i].nav.voyage(o.x,o.y,me); }
         if(ccTwo){ us[i].hilite = false; }
         // somebody is on that crystal already, or it has not grown: another one of the box
         if(b && (L.arena.tiles[b.tx][b.ty] || !(L.arena.baits[b.tx][b.ty] > ccRipe))){ ccGraze(us[i].nav); }
         if(me || ccSkOn){ ccLeave(us[i]); }
         i++;
      }
      i = 0;
      while(i < us.length)
      {
         us[i].setBlock(us[i].tilePos.x,us[i].tilePos.y);
         i++;
      }
   }
   else if(o.k == "attack" || o.k == "use")
   {
      if(!g){ return undefined; }
      i = 0;
      while(i < us.length)
      {
         u = us[i];
         if(o.k == "attack" ? u.stats.weapon : u.stats.repair || g.stats.carrier && u.stats.carriable)
         {
            ccWake(u,me);
            u.target = g;
         }
         i++;
      }
   }
   else if(o.k == "home")
   {
      i = 0;
      while(i < us.length)
      {
         ccWake(us[i],me);
         us[i].target = false;
         us[i].nav.returnHome();
         if(me || ccSkOn){ ccLeave(us[i]); }
         i++;
      }
   }
   else if(o.k == "mine")
   {
      i = 0;
      while(i < us.length)
      {
         us[i].nav.voyage(o.x,o.y,false,true);
         i++;
      }
   }
   else if(o.k == "deploy")
   {
      if(g && g.team == o.s)
      {
         if(ccSkOn && g.type.substr(0,2) == "US"){ ccTrapOrder(L,g,me); }
         else { g.deploy = true; }
      }
   }
   else if(o.k == "sell")
   {
      if(g && g.team == o.s && g.isBuilding && !g.stats.isHQ){ g.destroy(true); }
   }
   else if(o.k == "repair")
   {
      if(g && g.team == o.s && g.isBuilding){ g.repairing = true; }
   }
   else if(o.k == "main")
   {
      if(g && g.team == o.s && g.stats.isHQ && L.ccMain){ L.ccMain[o.s] = g.ccId; }
   }
   else if(o.k == "rally")
   {
      if(o.n == "*"){ L.ccRally[o.s] = new Object(); }
      else { L.ccRally[o.s][o.n] = {x:o.x,y:o.y}; }
   }
   else if(o.k == "place")
   {
      ccExecPlace(L,o,me);
   }
   else if(o.k == "strike")
   {
      ccExecStrike(L,o,me);
   }
   else if(o.k == "build")
   {
      if(me)
      {
         L.construction.ccDoBuild(L.construction.shortcuts[o.n],o.q);
      }
      else { ccYardStart(L,L.ccB[o.s].yard,o.n); }
   }
   else if(o.k == "make"){ ccDbMake(L,o); }
   else if(o.k == "swap"){ ccDbSwap(L); }
   else if(o.k == "scrap")
   {
      // a finished building nobody wants: the whole price comes back
      if(me)
      {
         L.cash += L.construction.shortcuts[o.n].cost;
         L.parent.sfx.play("INT_collect");
      }
      else { ccYardStop(L,o.s,L.ccB[o.s].yard,o.n); }
   }
   else if(o.k == "unbuild")
   {
      if(me){ L.construction.ccDoUnbuild(L.construction.shortcuts[o.n]); }
      else { ccYardStop(L,o.s,L.ccB[o.s].yard,o.n); }
   }
}
// a miner that is told to go drops its work and goes. The original let it finish its bite and then think for up to a second; sent
// to other crystals, it looked round for the nearest ones after that bite and forgot where it had been told to go
function ccLeave(u)
{
   var n = u.nav;
   if(!u.stats.miner || !n.npath){ return undefined; }
   if(n.currentX == n.nextX && n.currentY == n.nextY){ n.progress = 0; }
   n.ccGo = true;
}
function ccExecPlace(L, o, me)
{
   var ok = ccCanPlace(L,o.s,o.n,o.x,o.y);
   if(me)
   {
      if(!ok)
      {
         L.construction.ccReturn(o.n);
         L.parent.sfx.play("INT_invalid");
         return undefined;
      }
      L.parent.sfx.play("INT_breakground");
   }
   else
   {
      var y = L.ccB[o.s].yard;
      if(y.b != o.n || !y.bDone){ return undefined; }
      if(!ok){ return undefined; }
      y.b = "";
      y.bp = 0;
      y.bDone = false;
   }
   if(o.s == L.parent.team){ L.outcomeFutures++; }
   var b = new Building(L,o.n,o.x,o.y,o.s);
   L.buildings.push(b);
   if(ccBig){ ccAside(L,b); }
}
function ccExecStrike(L, o, me)
{
   if(me)
   {
      if(!L.construction.ccSpendStrike()){ return undefined; }
      ccStamp(L,o.s,Math.ceil(o.x / 96),Math.ceil(o.y / 96),4);
      L.launchSuperweapon(o.x,o.y);
      return undefined;
   }
   var y = L.ccB[o.s].yard;
   if(y.u != "UK_" + o.s || !y.uDone){ return undefined; }
   y.u = "";
   y.up = 0;
   y.uDone = false;
   // the computer's strikes give a warning first
   L.ccStrikes.push({t:L.count + 115,x:o.x,y:o.y,s:o.s});
   L.parent.hud.showMessage(dialogue("int_cc_strike"));
   L.parent.sfx.play("INT_warning");
}
function ccRunStrikes(L)
{
   var i = 0;
   while(i < L.ccStrikes.length)
   {
      if(L.count >= L.ccStrikes[i].t)
      {
         var s = L.ccStrikes[i];
         L.ccStrikes.splice(i,1);
         ccStamp(L,s.s,Math.ceil(s.x / 96),Math.ceil(s.y / 96),4);
         L.launchSuperweapon(s.x,s.y);
      }
      else { i++; }
   }
}
// ---- what a side may build, the same tech tree as the original sidebar ----
// is there still room for another unit of this type
function ccRoom(L, type, side)
{
   var st = L.construction.shortcuts[type];
   if(!L.ccSkirmish){ return st.total < st.max; }
   var n = 0;
   var i = 0;
   while(i < L.units.length)
   {
      if(L.units[i].active && L.units[i].type == type && L.units[i].team == side){ n++; }
      i++;
   }
   return n < ccXMost(L,side,type);
}
function ccCount(L, side, k)
{
   var n = 0;
   var i = L.buildings.length - 1;
   while(i > -1)
   {
      var b = L.buildings[i];
      if(b.active && b.team == side && b.type.substr(0,2) == k){ n++; }
      i--;
   }
   return n;
}
function ccHas(L, side, b){ return L.findBuilding(b + "_" + side,side) != false; }
function ccMay(L, side, type)
{
   var k = type.substr(0,2);
   if(!ccHas(L,side,"BA")){ return false; }
   if(k == "BB" || k == "UD"){ return true; }
   if(ccSkOn && ccXNeeds(k)){ return ccXMay(L,side,type); }
   if(k == "BC"){ return ccHas(L,side,"BB"); }
   if(k == "BE"){ return ccHas(L,side,"BC"); }
   if(k == "UE"){ return ccHas(L,side,"BE"); }
   if(k == "UG"){ return ccHas(L,side,"BF"); }
   if(!ccHas(L,side,"BC")){ return false; }
   if(k == "BD" || k == "BF" || k == "UA" || k == "UB"){ return true; }
   if(k == "UC"){ return ccHas(L,side,"BG"); }
   if(!ccHas(L,side,"BE") || !ccHas(L,side,"BF")){ return false; }
   if(k == "BG" || k == "UF"){ return true; }
   if(!ccHas(L,side,"BG")){ return false; }
   if(k == "BH" || k == "UH"){ return true; }
   if(k == "UK"){ return L.ccSuper && ccHas(L,side,"BH"); }
   return false;
}
// footprint of a building relative to the tile it is placed on: x offset, y offset, width, height
ccFoot = {BA:[0,-2,2,4],BB:[0,0,1,2],BC:[0,0,2,2],BD:[0,0,1,2],BE:[0,-1,2,3],BF:[0,-1,2,3],BG:[0,0,1,2],BH:[0,0,1,2],BI:[-1,-1,4,3],BK:[0,-2,2,4],BL:[0,-1,2,3]};
// past: troops in the way do not count, they will be gone in a moment (the colours on the map, site.as)
function ccCanPlace(L, side, type, x, y, past)
{
   var f = ccFoot[type.substr(0,2)];
   var a = L.arena;
   var U = cfUsed(L);
   var st = L.construction.shortcuts[type];
   var x0 = x + f[0];
   var y0 = y + f[1];
   if(ccBeyond(L,side,type,x,y)){ return false; }
   if(ccSkOn && st.refinery){ return ccXOre(L,side,x0,y0) >= ccXOres && ccXOpen(L,x0,y0); }
   var i = x0;
   var j;
   var v;
   while(i < x0 + f[2])
   {
      j = y0;
      while(j < y0 + f[3])
      {
         if(i < 1 || j < 1 || i > a.cols || j > a.rows){ return false; }
         v = U[i][j];
         if(st.refinery)
         {
            if(!a.baits[i][j] || typeof v == "object" || a.tiles[i][j]){ return false; }
         }
         // troops: on the big map our own step aside
         else if(v && !(v.isUnit && !v.ccOre && !v.stats.pickup && (past || ccBig && !v.ccHeld && v.team == side))){ return false; }
         j++;
      }
      i++;
   }
   return !ccFar(L,side,type,x,y);
}
// skirmish: the middle of the map belongs to nobody. A building stands clearly nearer to its own headquarters than to the
// enemy's, counted in steps over the ground, so nobody can creep up to a base or build round it. Turrets stay further back:
// their reach ends about half way, or one side could shut the other off from the crystals in the middle. What stands on
// crystals may go a little past half way
ccOurs = 0.8;
ccOursGun = 0.6;
ccOursOre = 1.25;
// real: only because of the border, not for a rock or the edge of the map (what the player is told, site.as)
function ccBeyond(L, side, type, x, y, real)
{
   if(!L.ccD){ return false; }
   var f = ccFoot[type.substr(0,2)];
   var D = ccBig ? L.ccD0 : L.ccD;
   var A = D[side].d;
   var B = D[side == "good" ? "evil" : "good"].d;
   var st = L.construction.shortcuts[type];
   var n = st.refinery ? ccOursOre : ccBig ? ccBigOurs : st.weapon ? L.ccGun : ccOurs;
   var i = x + f[0];
   while(i < x + f[0] + f[2])
   {
      // on the big map the row of its door counts: the docks all point south, and a side would else have to build further back
      var j = y + (ccBig ? f[1] + f[3] - 1 : f[1]);
      while(j < y + f[1] + f[3])
      {
         if(A[i][j] && B[i][j] ? A[i][j] > B[i][j] * n : ccBig && !real){ return true; }
         j++;
      }
      i++;
   }
   return false;
}
// a miner whose way home ended further out than miners waiting their turn at the headquarters stand: it tries again for a
// quarter of a minute before it unloads there, so closing its road does not bring the headquarters to the crystals
function ccAway(h, u)
{
   if(ccBig && !h.active){ return true; }
   var x = u.tilePos.x - h.stats.dockPos.x;
   var y = u.tilePos.y - h.stats.dockPos.y;
   u.ccTry = x * x + y * y > 20 ? (u.ccTry ? u.ccTry : 0) + 1 : 0;
   if(u.ccTry > 16){ u.ccTry = 0; }
   return u.ccTry > 0;
}
// an engineer makes anything whole again. A skirmish headquarters stands several times as much as one in a mission: it gets
// back what that one has
function ccMended(L, b)
{
   var m = b.stats.maxHealth;
   b.health = L.ccSkirmish && b.stats.isHQ ? min(m,b.health + m / ccSkHQ) : m;
   b.healthPerc = Math.ceil(b.health / m * 100);
   if(b.healthPerc <= 25){ return undefined; }
   b.MCsprite.unit.smoke.removeMovieClip();
   b.MCsprite.building.smoke.removeMovieClip();
}
// buildings that make or use power stand near another one of their side
function ccFar(L, side, type, x, y)
{
   var f = ccFoot[type.substr(0,2)];
   var U = cfUsed(L);
   var st = L.construction.shortcuts[type];
   if(ccBig)
   {
      if(st.weapon){ return !ccTower(L,side,x + f[0],y + f[1],f[2],f[3]); }
      if(st.isHQ && ccFogBy(L,side,x + f[0],y + f[1],f[2],f[3])){ return true; }
      // a landing strip next to troops would walk to the enemy with them
      if(st.power && !st.isRadar && ccTroops(L,side,x + f[0],y + f[1],f[2],f[3])){ return false; }
   }
   if(!st.power){ return false; }
   var i = x + f[0] - st.powerMargin;
   var j;
   var v;
   while(i < x + f[0] + f[2] + st.powerMargin)
   {
      j = y + f[1] - st.powerMargin;
      while(j < y + f[1] + f[3] + st.powerMargin)
      {
         v = U[i][j];
         if(v.isBuilding && v.team == side && v.stats.power){ return false; }
         j++;
      }
      i++;
   }
   return true;
}
// ---- the computer's build yard: same speed, cost and power rules as the player's sidebar ----
function ccYardNew(){ return {b:"",bp:0,bDone:false,u:"",up:0,uDone:false,speed:8}; }
function ccCash(L, side){ return side == L.parent.team ? L.cash : L.cashOppo; }
function ccPay(L, side, n)
{
   if(side == L.parent.team){ L.cash -= n; }
   else { L.cashOppo -= n; }
}
function ccLowPower(L, side){ return side == L.parent.team ? L.powerLow : L.powerLowOppo; }
function ccYardStart(L, y, type)
{
   if(!type.length){ return undefined; }
   if(type.charAt(0) == "B")
   {
      if(y.b.length){ return undefined; }
      y.b = type;
      y.bp = 0;
      y.bDone = false;
   }
   else
   {
      if(y.u.length){ return undefined; }
      y.u = type;
      y.up = 0;
      y.uDone = false;
   }
}
// more than three quarters done is too late to call off, for both sides and the superweapon too: until then it is a change of
// mind, after that a trick to keep the enemy guessing. A finished building can still be scrapped
ccLate = 0.75;
function ccTooLate(p, st){ return p > st.constructionTime * ccLate; }
// taken back, with the money that has gone into it so far, as in the player's sidebar
function ccYardStop(L, side, y, type)
{
   var st = L.construction.shortcuts[type];
   if(y.u == type && !y.uDone && !ccTooLate(y.up,st))
   {
      ccYardBack(L,side,type,y.up);
      y.u = "";
      y.up = 0;
      return undefined;
   }
   if(y.b != type){ return undefined; }
   if(!y.bDone && ccTooLate(y.bp,st)){ return undefined; }
   ccYardBack(L,side,type,y.bp);
   y.b = "";
   y.bp = 0;
   y.bDone = false;
}
// skirmish: every power plant that stands makes both sidebars that much faster than the bare speed
ccPlant = 0.05;
function ccSpeed(L, side, n){ return ccSkOn ? n * (1 + ccPlant * ccCount(L,side,"BB")) : n; }
// one turn of work on an item: returns the new progress, or the old one when the money has run out
function ccYardStep(L, side, y, type, p)
{
   var st = L.construction.shortcuts[type];
   var n = ccSpeed(L,side,y.speed);
   if(ccLowPower(L,side)){ n *= 0.5; }
   n = ccWhole(L,n);
   if(p + n > st.constructionTime){ n = st.constructionTime - p; }
   var c = ccDue(st,p,n);
   if(ccCash(L,side) < c){ return p; }
   ccPay(L,side,c);
   return p + n;
}
// whole steps only: the fraction of a step comes out as one more in some turns, so 5% are 5% and not rounded up to a step
function ccWhole(L, n){ return ccSkOn ? Math.floor(n * (L.count + 1) + 0.0001) - Math.floor(n * L.count + 0.0001) : Math.ceil(n); }
// what n more steps cost after the first p. Rounded over the whole of it and not at every step: the original rounds each step up,
// which does no harm where a step is a dollar, but would make a slow building a fifth dearer than its price
function ccDue(st, p, n)
{
   var k = st.cost / st.constructionTime;
   return ccSkOn ? Math.floor((p + n) * k + 0.0001) - Math.floor(p * k + 0.0001) : Math.ceil(n / st.constructionTime * st.cost);
}
function ccYardBack(L, side, type, p)
{
   var st = L.construction.shortcuts[type];
   ccPay(L,side,- Math.floor(p / st.constructionTime * st.cost));
}
// what an item needs may fall while it is in the works: then it is off and its money comes back, as in the player's sidebar
function ccYardRun(L, side, y)
{
   if(y.b.length && !y.bDone)
   {
      if(!ccMay(L,side,y.b))
      {
         ccYardBack(L,side,y.b,y.bp);
         y.b = "";
         y.bp = 0;
      }
      else
      {
         y.bp = ccYardStep(L,side,y,y.b,y.bp);
         if(y.bp >= L.construction.shortcuts[y.b].constructionTime){ y.bDone = true; }
      }
   }
   if(y.u.length && !y.uDone)
   {
      if(!ccMay(L,side,y.u))
      {
         ccYardBack(L,side,y.u,y.up);
         y.u = "";
         y.up = 0;
      }
      else
      {
         y.up = ccYardStep(L,side,y,y.u,y.up);
         if(y.up >= L.construction.shortcuts[y.u].constructionTime)
         {
            if(y.u.substr(0,2) == "UK"){ y.uDone = true; }
            else
            {
               L.units.push(new Unit(L,y.u,null,null,0.125 * ccRnd(8),side));
               y.u = "";
            }
            y.up = 0;
         }
      }
   }
}
