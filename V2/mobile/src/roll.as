// ---- the screen of an online match ----
// The match itself is the twin (twin.as, play/twin.js), kept together with the other player's by play/roll.js. What is seen and
// touched here is an ordinary level without a life of its own: ccMir is on, and nothing in it moves, shoots, mines or is built by
// itself. Every turn it is made to look like the twin. What the player orders goes to the twin and takes effect there two turns
// later; the sound and the light that answer him come at once.
// The twin's things are only read here, never changed: it has to stay the same on both devices.
ccMir = false;
ccRl = false;
function ccRoll(k, a){ return flash.external.ExternalInterface.call("ccRoll",k,a); }
// c: map, side, sup (superweapon), seed; host: 1 or 0. The lobby has closed whatever was open before (online.as)
function ccRollStart(c)
{
   // no cheats against people; what was set comes back afterwards
   ccRl = {map:ccSk.map,side:ccSk.side,sup:ccSk.sup,test:TESTMODE,mode:CHEATMODE,on:new Array(),line:false,dry:0};
   var a = ["cheatCashup","cheatBuildspeed","cheatFirepower","cheatShields","cheatShroud"];
   var i = 0;
   while(i < a.length)
   {
      if(panel[a[i]]){ ccRl.on.push(a[i]); }
      panel[a[i]] = false;
      i++;
   }
   TESTMODE = CHEATMODE = false;
   ccSk.map = c.map;
   ccSk.side = c.side;
   ccSk.sup = c.sup ? true : false;
   ccNextSeed = c.seed;
   ccMir = true;
   ccRoll("start",c);
   panel.level = 40 + c.map;
   panel.startGame(c.side);
}
// called when the match is over in whatever way (online.as)
function ccRollStop()
{
   if(!ccRl){ return undefined; }
   ccRoll("stop");
   ccMir = false;
   ccSk.map = ccRl.map;
   ccSk.side = ccRl.side;
   ccSk.sup = ccRl.sup;
   TESTMODE = ccRl.test;
   CHEATMODE = ccRl.mode;
   while(ccRl.on.length){ panel[ccRl.on.shift()] = true; }
   ccRl = false;
}
function ccRollGive()
{
   ccRoll("gave");
   ccRollEnd("gave");
}
function ccNul(){}
// ---- one picture ----
function ccRollTurn(L)
{
   if(!L.ccN){ ccRollFirst(L); }
   L.ccN++;
   L.handleIndicators();
   L.cleanup();
   L.control.handle();
   // the orders just given
   var l = L.ccQ;
   var i = 0;
   L.ccQ = new Array();
   while(i < l.length)
   {
      if(l[i].s == L.parent.team && ccRoll("give",l[i]) == 1){ ccRollSaid(L,l[i]); }
      i++;
   }
   var r = ccRoll("tick");
   if(r.L)
   {
      ccMirror(L,r.L,r.j);
      i = 0;
      while(i < r.e.length)
      {
         ccRollShow(L,r.e[i]);
         i++;
      }
      ccMirGone(L);
   }
   L.camera.handle();
   L.arena.handle();
   l = L.weapons;
   i = l.length - 1;
   while(i > -1)
   {
      l[i].handle();
      i--;
   }
   l = L.units;
   i = l.length - 1;
   while(i > -1)
   {
      if(l[i].active){ l[i].draw(); }
      i--;
   }
   l = L.buildings;
   i = l.length - 1;
   while(i > -1)
   {
      if(l[i].active){ l[i].draw(); }
      i--;
   }
   L.construction.handle();
   if(L.active && r.s == "over"){ ccRollDone(L,r.L); }
   if(!L.active)
   {
      ccRollLine("");
      L.outtro();
      return undefined;
   }
   if(r.s == "wait"){ ccRollLine("WAITING FOR THE OTHER PLAYER"); }
   else if(r.s == "heal"){ ccRollLine("ONE MOMENT"); }
   else if(r.s.length)
   {
      ccRollEnd(r.s);
      return undefined;
   }
   else { ccRollLine(""); }
}
function ccRollLine(s)
{
   if(ccRl.line == s){ return undefined; }
   ccRl.line = s;
   ccOnNotice(s);
}
// what the level has laid out for itself is the same as in the twin: the first headquarters and miners, with the same numbers
function ccRollFirst(L)
{
   var l = L.arena.baitList;
   var i = l.length - 1;
   L.ccN = 0;
   L.ccMt = 0;
   L.ccQ = new Array();
   L.ccAl = false;
   while(i > -1)
   {
      l[i].ccN = 0;
      i--;
   }
   l = L.units;
   i = l.length - 1;
   while(i > -1)
   {
      l[i].pain = ccNul;
      i--;
   }
   l = L.buildings;
   i = l.length - 1;
   while(i > -1)
   {
      l[i].pain = ccNul;
      i--;
   }
}
// the end is certain: no order can come any more that would change it
function ccRollDone(L, S)
{
   L.victory = (S.victory ? true : false) == (L.parent.team == "good");
   L.active = false;
   L.parent.sfx.play("music_ingame_" + L.jukebox + "_stop");
   if(L.victory)
   {
      L.arena.shroud.clear();
      ccSnd("CC_victory","INT_optionsadd");
   }
   else { L.parent.sfx.play("INT_optionsremove"); }
}
// ---- an answer at once to an order that the twin has yet to carry out ----
function ccRollSaid(L, o)
{
   var k = o.k;
   var u;
   if(k == "move" || k == "attack" || k == "use" || k == "home")
   {
      var said = new Object();
      var i = 0;
      while(i < o.u.length)
      {
         u = L.ccAll[o.u[i]];
         i++;
         if(u.active && (k != "attack" || u.stats.weapon) && (k != "use" || u.stats.repair || u.stats.carriable))
         {
            u.hilite = true;
            if(!said[u.type])
            {
               said[u.type] = true;
               L.parent.sfx.play(u.type + "_comply");
            }
         }
      }
   }
   else if(k == "deploy")
   {
      u = L.ccAll[o.g];
      u.hilite = true;
      L.parent.sfx.play(u.type + "_comply");
   }
   // no longer in the yard for the eye
   else if(k == "place" || k == "scrap"){ L.construction.ccGo = {n:o.n,t:L.ccN,u:false}; }
   else if(k == "strike"){ L.construction.ccGo = {n:"UK_" + o.s,t:L.ccN,u:true}; }
}
// ---- the same things in the same places ----
function ccMirror(L, S, jump)
{
   var side = L.parent.team;
   var me = side == "good";
   var A = L.arena;
   var B = S.arena;
   var i;
   var l;
   L.count = S.count;
   L.ccMt++;
   L.cash = me ? S.cash : S.cashOppo;
   L.cashOppo = me ? S.cashOppo : S.cash;
   L.ccLost = me ? S.ccLost : S.ccKills;
   L.ccKills = me ? S.ccKills : S.ccLost;
   L.ccMined = me ? S.ccMined : S.ccMinedOppo;
   // what is only looked up is the twin's own
   A.tiles = B.tiles;
   A.baits = B.baits;
   L.ccD = S.ccD;
   L.ccD0 = S.ccD0;
   L.ccMain = S.ccMain;
   L.ccRally = S.ccRally;
   L.ccAge = S.ccAge;
   L.ccEye = S.ccEye;
   if(L.ccS != S)
   {
      L.ccS = S;
      l = A.baitList;
      i = l.length - 1;
      while(i > -1)
      {
         l[i].ccOf = B.tileHandles["_" + l[i].x + "_" + l[i].y];
         i--;
      }
      i = 0;
      while(i < 4)
      {
         ccMirFog(L,S,side,i);
         i++;
      }
   }
   ccMirFog(L,S,side,L.ccN % 4);
   if(L.ccN % 12 == 1)
   {
      // prices, times and limits that change during a match
      var a = L.construction.shortcuts;
      var b = S.construction.shortcuts;
      for(var k in b)
      {
         a[k].cost = b[k].cost;
         a[k].max = b[k].max;
         a[k].constructionTime = b[k].constructionTime;
      }
   }
   // buildings first, a unit asks for its home
   l = S.buildings;
   i = 0;
   while(i < l.length)
   {
      if(l[i].active){ ccMirBuilding(L,S,l[i]); }
      i++;
   }
   l = S.units;
   i = 0;
   while(i < l.length)
   {
      if(l[i].active){ ccMirUnit(L,S,l[i],jump[l[i].ccId]); }
      i++;
   }
   ccMirTraps(L,S);
}
// what is left over is gone in the twin
function ccMirGone(L)
{
   var n = L.ccMt;
   var l = L.units;
   var i = l.length - 1;
   while(i > -1)
   {
      if(l[i].ccMt != n && l[i].active){ ccMirOut(L,l[i]); }
      i--;
   }
   l = L.buildings;
   i = l.length - 1;
   while(i > -1)
   {
      if(l[i].ccMt != n && l[i].active)
      {
         ccMirOut(L,l[i]);
         L.construction.doPrerequisites(l[i]);
      }
      i--;
   }
}
function ccMirOut(L, d)
{
   d.active = false;
   d.selected = false;
   if(L.ccAll[d.ccId] == d){ delete L.ccAll[d.ccId]; }
   d.MC.removeMovieClip();
}
// ours for one of the twin's, or false. After turns were taken back a number may belong to something else
function ccMirOf(L, o)
{
   var d = L.ccAll[o.ccId];
   if(!d){ return false; }
   if(d.type == o.type && (o.isBuilding || d.team == o.team)){ return d; }
   ccMirOut(L,d);
   if(o.isBuilding || d.isBuilding){ L.construction.doPrerequisites(d); }
   return false;
}
function ccMirUnit(L, S, o, jump)
{
   var d = ccMirOf(L,o);
   if(!d)
   {
      L.ccIds = o.ccId - 1;
      d = new Unit(L,o.type,o.tilePos.x,o.tilePos.y,o.angle,o.team);
      d.pain = ccNul;
      d.health = o.health;
      d.ccJx = d.ccJy = 0;
      L.units.push(d);
      if(d.friend){ L.ccMade++; }
   }
   d.ccMt = L.ccMt;
   var s = d.stats;
   var q = o.stats;
   // turns that were played again have put it somewhere else: it slides there within a few turns instead of jumping
   if(jump)
   {
      d.ccJx = jump[0] + (d.ccJx ? d.ccJx : 0);
      d.ccJy = jump[1] + (d.ccJy ? d.ccJy : 0);
   }
   d.posX = o.posX;
   d.posY = o.posY;
   if(d.ccJx || d.ccJy)
   {
      d.ccJx *= 0.75;
      d.ccJy *= 0.75;
      if(Math.abs(d.ccJx) + Math.abs(d.ccJy) < 1 || o.posX < 0){ d.ccJx = d.ccJy = 0; }
      d.posX += d.ccJx;
      d.posY += d.ccJy;
   }
   if(o.posX < 0){ d.selected = false; }
   d.tilePos = o.tilePos;
   d.angle = o.angle;
   d.count = o.count;
   d.nav = o.nav;
   d.cargo = o.cargo;
   d.ccBox = o.ccBox;
   d.ccShotT = o.ccShotT;
   d.ccHeld = o.ccHeld;
   d.ccLay = o.ccLay;
   d.target = o.target ? L.ccAll[o.target.ccId] ? L.ccAll[o.target.ccId] : o.target : false;
   if(o.hilite){ d.hilite = true; }
   s.altitude = q.altitude;
   s.altitudeT2 = q.altitudeT2;
   s.weaponRange = q.weaponRange;
   s.contents = q.contents;
   s.home = q.home ? L.ccAll[q.home.ccId] : false;
   if(s.maxHealth != q.maxHealth)
   {
      s.maxHealth = q.maxHealth;
      d.MCsprite.health._xscale = min(500,s.maxHealth * 0.5);
   }
   if(o.health < d.health - 0.001)
   {
      d.hilite = true;
      L.ccAlert(d);
      d.makeNoise(d.type + "_pain_" + (random(2) + 1));
   }
   d.health = o.health;
   d.healthPerc = o.healthPerc;
   var m = d.MCsprite.unit;
   var on = o.healthPerc <= 25 && s.mechanical ? 1 : 0;
   if(on != d.ccSm)
   {
      d.ccSm = on;
      if(on)
      {
         var f = m.attachMovie("smoke","smoke",1);
         f._x = m.bank._width / 2;
         f._y = m.bank._height / 2;
      }
      else { m.smoke.removeMovieClip(); }
   }
   on = o.ccSpark ? 1 : 0;
   if(on != d.ccSp)
   {
      d.ccSp = on;
      m.sparks._visible = on == 1;
   }
   on = o.ccHeld > S.count ? 1 : 0;
   if(on != d.ccJw)
   {
      d.ccJw = on;
      if(on){ d.MC.attachMovie("cc_trap_shut","trap",60); }
      else { d.MC.trap.removeMovieClip(); }
   }
}
function ccMirBuilding(L, S, o)
{
   var d = ccMirOf(L,o);
   if(!d)
   {
      L.ccIds = o.ccId - 1;
      // its own numbers have moved half a tile or a whole one off the tile it was put on (BuildingStats)
      d = new Building(L,o.type,o.tilePos.x + (o.stats.width % 2 ? 0.5 : 0),o.tilePos.y + (o.stats.height != 2 ? 1 : 0),o.team);
      d.pain = ccNul;
      d.health = o.health;
      L.buildings.push(d);
   }
   d.ccMt = L.ccMt;
   var s = d.stats;
   var q = o.stats;
   if(d.team != o.team)
   {
      // taken by the other side
      d.team = o.team;
      d.friend = o.team == L.parent.team;
      d.selected = false;
      d.hilite = true;
      d.MCbaseplate.gotoAndStop(o.team + (s.width == 1 ? "_1" : "_2"));
      L.construction.doPrerequisites(d);
   }
   d.angle = o.angle;
   d.count = o.count;
   d.repairing = o.repairing;
   d.ccShotT = o.ccShotT;
   d.target = o.target;
   if(o.hilite){ d.hilite = true; }
   s.weaponRange = q.weaponRange;
   if(s.maxHealth != q.maxHealth)
   {
      s.maxHealth = q.maxHealth;
      d.MCsprite.health._xscale = min(500,s.maxHealth * 5);
   }
   if(o.health < d.health - 0.001)
   {
      d.hilite = true;
      L.ccAlert(d);
      L.parent.sfx.play(["UD_good_pain_1","UD_good_pain_2","UE_good_pain_1","UE_good_pain_1","UH_good_pain_1","UH_good_pain_1"][random(6)]);
   }
   d.health = o.health;
   d.healthPerc = o.healthPerc;
   var on = o.healthPerc <= 25 ? 1 : 0;
   if(on != d.ccSm)
   {
      var was = d.ccSm;
      var p = d.MCsprite;
      d.ccSm = on;
      if(on)
      {
         if(!s.weapon || s.isHQ)
         {
            p.building.gotoAndStop(1);
            p.shadow.gotoAndStop(1);
         }
         L.parent.sfx.play("INT_damage_" + (random(3) + 1));
         if(d.friend && s.isHQ && L.active){ ccSnd("CC_redalert",false); }
         var f = p.building.attachMovie("smoke","smoke",1);
         f._x = p.building._width / 2;
         f._y = p.building._height / 2;
         f._xscale = f._yscale = 200;
      }
      else if(was)
      {
         p.building.smoke.removeMovieClip();
         if(!s.weapon || s.isHQ)
         {
            p.building.gotoAndPlay("loopstart");
            p.shadow.gotoAndStop(15);
         }
      }
   }
}
function ccMirTraps(L, S)
{
   var old = L.ccTraps;
   var now = new Array();
   var i = 0;
   var j;
   while(i < S.ccTraps.length)
   {
      var t = S.ccTraps[i];
      var m = false;
      i++;
      j = old.length - 1;
      while(j > -1)
      {
         if(old[j].s == t.s && old[j].x == t.x && old[j].y == t.y && old[j].t == t.t)
         {
            m = old[j];
            old.splice(j,1);
         }
         j--;
      }
      if(!m)
      {
         m = {s:t.s,x:t.x,y:t.y,t:t.t,seen:t.seen,posX:t.posX,posY:t.posY};
         ccTrapPic(L,m);
      }
      m.seen = t.seen;
      if(L.ccN % 6 == 0){ ccTrapShow(L,m); }
      now.push(m);
   }
   i = old.length - 1;
   while(i > -1)
   {
      old[i].MC.removeMovieClip();
      i--;
   }
   L.ccTraps = now;
}
// the fog is the twin's too; only its picture is kept here. A quarter of the map is compared every turn
function ccMirFog(L, S, side, x)
{
   var a = ["good","evil"];
   var i = 0;
   while(i < 2)
   {
      var F = L.ccFog[a[i]];
      var G = S.ccFog[a[i]];
      F.at = G.at;
      F.kn = G.kn;
      F.gh = G.gh;
      F.mem = G.mem;
      F.bub = G.bub;
      F.ring = G.ring;
      i++;
   }
   F = L.ccFog[side];
   var A = L.arena;
   var H = A.shroud;
   var V = S.ccEye[side].seen;
   var t = L.count - ccSoftT + 92;
   while(x <= A.cols + 1)
   {
      var at = F.at[x];
      var dk = F.dk[x];
      var e = V[x];
      var h = H.tiles[x];
      var y = 0;
      while(y <= A.rows + 1)
      {
         if(dk[y] && at[y] > t)
         {
            dk[y] = 0;
            F.todo.push(x,y);
         }
         if(e[y] && !h[y])
         {
            h[y] = true;
            H.todo.push({x:x,y:y});
         }
         y++;
      }
      x += 4;
   }
}
// ---- what there is to see and hear, once (ccNote in twin.as, note() in roll.js) ----
function ccRollShow(L, e)
{
   var k = e[0];
   if(k == "shot")
   {
      var g = L.ccAll[e[1]];
      if(!g || L.weapons.length > 50){ return undefined; }
      var t = L.ccAll[e[7]];
      // a trap has no number
      if(!t){ t = {pain:ccNul,posX:e[5],posY:e[6],checkForHit:ccMirHit}; }
      g.pulse = true;
      if(e[2] == "both")
      {
         L.weapons.push(new Weapon(L,g,"laser",e[3] - 1,e[4] - 1,e[5],e[6],t));
         L.weapons.push(new Weapon(L,g,"rocket",e[3] - 1,e[4] - 1,e[5],e[6],t));
      }
      else { L.weapons.push(new Weapon(L,g,e[2],e[3] - 1,e[4] - 1,e[5],e[6],t)); }
   }
   else if(k == "noise"){ L.ccAll[e[1]].makeNoise(e[2]); }
   else if(k == "boom"){ L.explode(e[1],e[2],e[3] == 1); }
   else if(k == "nuke"){ L.launchSuperweapon(e[1],e[2]); }
   else if(k == "say"){ ccSayNow(L,e[2],e[3],e[4] || e[5] ? {posX:e[4],posY:e[5]} : false); }
   else if(k == "gift")
   {
      var u = L.ccAll[e[1]];
      if(u.friend && !L.arena.onDisplay(u)){ L.parent.sfx.play("INT_collect"); }
   }
}
function ccMirHit(x, y){ return distance(this.posX,this.posY,x,y) < 40; }
// ---- the build menu shows the twin's yard ----
function ccMirYard(C)
{
   var L = C.parent;
   if(!L.ccS){ return undefined; }
   var Y = L.ccS.ccYd[L.parent.team];
   var b = Y.b.length ? C.shortcuts[Y.b] : false;
   var u = Y.u.length ? C.shortcuts[Y.u] : false;
   var g = C.ccGo;
   // what the building in hand needs has fallen. A turn that is played again may say so for a moment
   if(C.buildingSite && (Y.b != C.buildingSite.type || !Y.bDone))
   {
      C.ccLost++;
      if(C.ccLost > 8)
      {
         C.buildingSite.destroy(true);
         delete C.buildingSite;
         L.parent.sfx.play("INT_invalid");
      }
   }
   else { C.ccLost = 0; }
   if(g && (L.ccN > g.t + 14 || (g.u ? Y.u != g.n || !Y.uDone : Y.b != g.n || !Y.bDone))){ g = C.ccGo = false; }
   if(C.buildingSite || g && !g.u){ b = false; }
   if(g.u){ u = false; }
   ccMirItem(C.constructingBuilding,b,Y.bp,!Y.bDone);
   ccMirItem(C.constructingUnit,u,Y.up,!Y.uDone);
   C.constructingBuilding = b;
   C.constructingUnit = u;
   C.sufficientFunds = !Y.dry;
   var s = Y.qb.join() + "/" + Y.qu.join();
   if(s != C.ccQs)
   {
      C.ccQs = s;
      C.qB = ccMirQueue(C,Y.qb);
      C.qU = ccMirQueue(C,Y.qu);
   }
}
function ccMirQueue(C, q)
{
   var r = new Array();
   var i = 0;
   while(i < q.length)
   {
      r.push(C.shortcuts[q[i]]);
      i++;
   }
   return r;
}
function ccMirItem(was, o, p, busy)
{
   if(was && was != o)
   {
      was.MC.progress._visible = false;
      was.inProgress = false;
      was.progress = 0;
   }
   if(!o){ return undefined; }
   o.inProgress = busy;
   if(p == o.progress && was == o){ return undefined; }
   o.progress = p;
   o.MC.progress._visible = true;
   o.MC.progress.gotoAndStop(max(1,Math.ceil(100 * p / o.constructionTime)));
}
