// ---- debug mode, switched on by the code beeblebrox and off by 1337 ----
// It keeps what the code did before (the keys 4 and 2, then 4 with + - / * and so on) and adds a bar of four keys at the foot of
// the map: one level back; hold time and put down anything for nothing; change sides with the enemy; one level on.
// What touches the match is an order like any other ("make", "swap"). Results do not count while it is on (cheatsEnabled).
ccDbKeys = ["prev","wand","swap","next"];
ccDbX = @DBX@;
ccDbY = 348;
ccDbLevels = [1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,26,27,28,29,31,32,33];
ccDbKinds = ["BB","BC","BD","BE","BF","BG","BH","BL","UA","UB","UC","UD","UE","UF","UG","UH","UP","UR","US"];
// made for the skirmish: a mission has no numbers for them
ccDbOnlySk = {US_good:1,US_evil:1,UR_evil:1,BL_evil:1};
function ccDbBar(H, m, t)
{
   var a;
   var i = 0;
   while(i < 4)
   {
      a = m.attachMovie("cc_" + ccDbKeys[i] + "_" + t,"db_" + ccDbKeys[i],10 + i);
      a._x = ccDbX + i * 56;
      a._y = ccDbY;
      i++;
   }
   a = m.attachMovie("cc_key","db_lit",14);
   a._x = ccDbX + 58;
   a._y = ccDbY + 2;
   a._visible = false;
   // turn, time and speed, to name a moment by
   a = m.attachMovie("cc_t_r14","db_text",15);
   a._x = @DBT@;
   a._y = 372;
   a.tf.textColor = 16777215;
   a.filters = [new flash.filters.GlowFilter(0,1,3,3,10,1)];
   // the news lines rise from behind the bar otherwise
   H.MC.messageUp._y = @DBM@;
}
function ccDbText(H, L)
{
   if(L.count % 12 && !L.ccStop){ return undefined; }
   var s = "TURN " + L.count + "   " + ccTime(L.count / 23) + "   " + L.parent.fps + " FPS";
   var m = H.ccKs.db_text;
   if(m.message != s && (!L.ccStop || H.ccKt != L.count)){ m.message = s; }
   H.ccKt = L.count;
}
// which key of the bar lies under a finger
function ccDbKey(x, y)
{
   if(ccMir){ return ""; }
   if(!TESTMODE || y < ccDbY - 4 || x < ccDbX || x >= ccDbX + 224){ return ""; }
   return ccDbKeys[Math.floor((x - ccDbX) / 56)];
}
function ccDbPress(L, k)
{
   if(!L.active){ return undefined; }
   if(k == "prev"){ ccDbLevel(L.parent,-1); }
   if(k == "next"){ ccDbLevel(L.parent,1); }
   if(k == "swap"){ ccOrder(L,L.parent.team,"swap",{}); }
   if(k == "wand")
   {
      L.ccStop = !L.ccStop;
      L.parent.sfx.play("INT_cursor_select");
      L.construction.doPrerequisites();
      if(!L.ccStop){ L.parent.hud.showMessage(dialogue("int_cc_go")); }
   }
}
// ---- another level: the next map of a skirmish, or the next mission with whoever plays it ----
function ccDbLevel(g, d)
{
   g.sfx.play("cheater");
   if(ccSkOn)
   {
      ccSk.map = (ccSk.map + d + ccMaps.length) % ccMaps.length;
      g.currentLevel = 40 + ccSk.map;
      g.levelUp();
      return undefined;
   }
   var n = ccDbLevels.length;
   var i = 0;
   while(i < n - 1 && ccDbLevels[i] != g.level.level){ i++; }
   var to = ccDbLevels[(i + d + n) % n];
   if(ccTeam(to) == (g.ccHome ? g.ccHome : g.team))
   {
      g.currentLevel = to - 1;
      g.levelUp();
      return undefined;
   }
   g.active = false;
   g.destroy();
   panel.level = to - 1;
   panel.startGame(ccTeam(to));
}
// a new level is played with the side it was chosen for
function ccDbHome(g)
{
   if(!g.ccHome || g.ccHome == g.team){ return undefined; }
   g.oppo = g.team;
   g.team = g.ccHome;
   ccDbHud(g,0);
}
// ---- time held: everything is drawn, nothing moves, and only the orders of this file are carried out ----
function ccDbStill(L)
{
   var i;
   L.cleanup();
   L.control.handle();
   var q = L.ccQ;
   L.ccQ = new Array();
   i = 0;
   while(i < q.length)
   {
      if(q[i].k == "make" || q[i].k == "swap"){ ccExec(L,q[i]); }
      else { L.ccQ.push(q[i]); }
      i++;
   }
   L.camera.handle();
   var gr = L.arena.baitGrow;
   L.arena.baitGrow = 0;
   L.arena.handle();
   L.arena.baitGrow = gr;
   i = 0;
   while(i < L.units.length)
   {
      if(L.units[i].active){ L.units[i].draw(); }
      i++;
   }
   i = 0;
   while(i < L.buildings.length)
   {
      if(L.buildings[i].active){ L.buildings[i].draw(); }
      i++;
   }
   L.construction.handle();
}
// everything your side can have, whatever has been built so far
function ccDbMenu(C)
{
   var i = 0;
   while(i < ccDbKinds.length)
   {
      var o = C.shortcuts[ccDbKinds[i] + "_" + C.parent.parent.team];
      if(ccSkOn || !ccDbOnlySk[o.type]){ o.active = true; }
      i++;
   }
}
function ccDbLift(C, o)
{
   if(o.type.substr(0,2) == "UK")
   {
      C.parent.parent.sfx.play("INT_invalid");
      return false;
   }
   C.buildingSite = new BuildingSite(C,o.type,true);
   return true;
}
// any open ground will do, near a base or not; what flies needs none, and a driller needs crystals
function ccDbFits(L, type, x, y)
{
   var a = L.arena;
   var st = L.construction.shortcuts[type];
   var f = st.isUnit ? [0,0,1,1] : ccFoot[type.substr(0,2)];
   var U = cfUsed(L);
   var ore = 0;
   var i = x + f[0];
   while(i < x + f[0] + f[2])
   {
      var j = y + f[1];
      while(j < y + f[1] + f[3])
      {
         if(i < 1 || j < 1 || i > a.cols || j > a.rows){ return false; }
         if(!st.flying)
         {
            if(a.tiles[i][j] || typeof U[i][j] == "object"){ return false; }
            if(a.baits[i][j]){ ore++; }
            else if(U[i][j]){ return false; }
         }
         j++;
      }
      i++;
   }
   if(st.isUnit){ return true; }
   return st.refinery ? ore >= (ccSkOn ? ccXOres : 6) : !ore;
}
// a strike fighter without its landing pad would fall apart at once
function ccDbLost(L, type, side)
{
   var st = L.construction.shortcuts[type];
   return st.boomerang ? !ccHas(L,side,"BF") : false;
}
function ccDbMake(L, o)
{
   if(!ccDbFits(L,o.n,o.x,o.y) || ccDbLost(L,o.n,o.s))
   {
      L.parent.sfx.play("INT_invalid");
      return undefined;
   }
   L.arena.ccU = false;
   if(L.construction.shortcuts[o.n].isUnit)
   {
      L.units.push(new Unit(L,o.n,o.x,o.y,0.125 * ccRnd(8),o.s));
      L.parent.sfx.play("INT_constructioncomplete_unit");
      return undefined;
   }
   L.outcomeFutures++;
   L.buildings.push(new Building(L,o.n,o.x,o.y,o.s));
   L.parent.sfx.play("INT_breakground");
}
// ---- the other side of the match ----
// In a skirmish the computer takes over what you leave, with the same skill, knowing what you had explored. A mission's enemy
// has its commander kept until you come back; your own troops go and look for a fight meanwhile
function ccDbSwap(L)
{
   var g = L.parent;
   var was = g.team;
   var now = g.oppo;
   var C = L.construction;
   if(!L.active || L.ccB[was]){ return undefined; }
   if(!g.ccHome)
   {
      g.ccHome = was;
   }
   if(!L.ccKeep){ L.ccKeep = {good:false,evil:false,see_good:false,see_evil:false}; }
   L.control.ccCancel();
   L.control.resetSelected();
   var old = L.ccB[now];
   var see = L.ccEye[now].seen ? L.ccEye[now].seen : L.ccKeep["see_" + now];
   L.ccKeep["see_" + was] = L.arena.shroud.tiles;
   L.ccKeep[now] = old;
   delete L.ccB[now];
   var B = false;
   if(L.ccSkirmish)
   {
      B = cbBrainNew(L,was,ccSk.lv,true);
      if(ccSkCheats()){ B.yard.speed = ccSkCheat.yard; }
      B.seen = L.ccEye[was].seen;
      L.ccEye[was] = B;
      L.ccEye[now] = {seen:old.seen};
      ccSkBrain(L,B);
   }
   else if(L.ccKeep[was])
   {
      B = L.ccKeep[was];
      L.ccB[was] = B;
   }
   ccDbYards(L,C,B ? B.yard : false,old ? old.yard : false);
   // the two purses, and everything else that is kept as yours and theirs
   var t = L.cash;
   L.cash = L.cashOppo;
   L.cashOppo = t;
   t = L.powerLow;
   L.powerLow = L.powerLowOppo;
   L.powerLowOppo = t;
   t = L.powerOff;
   L.powerOff = L.powerOffOppo;
   L.powerOffOppo = t;
   t = L.ccLost;
   L.ccLost = L.ccKills;
   L.ccKills = t;
   g.team = now;
   g.oppo = was;
   var i = 0;
   while(i < L.units.length)
   {
      ccDbTurn(L,L.units[i],now);
      i++;
   }
   i = 0;
   while(i < L.buildings.length)
   {
      var b = L.buildings[i];
      b.friend = b.team == now;
      b.selected = false;
      b.repairing = false;
      i++;
   }
   L.friendlyTarget = false;
   L.ccAl = false;
   L.ccRally = {good:new Object(),evil:new Object()};
   L.training = false;
   L.indicators = new Array();
   L.indicator = false;
   ccDbFog(L,see);
   ccSoftSwap(L);
   ccDbHud(g,L.cash);
   L.cleanup();
   C.scrollBuildings = 0;
   C.scrollUnits = 0;
   C.doPrerequisites();
   var h = cmMain(L,now);
   if(h){ L.camera.focus = {posX:(h.x - 0.5) * 96,posY:(h.y - 0.5) * 96}; }
   g.flash();
   g.hud.showMessage(dialogue("int_cc_side_" + now));
}
function ccDbTurn(L, u, now)
{
   u.friend = u.team == now;
   u.ccC = L.ccB[u.team].yard ? true : false;
   u.selected = false;
   u.ordered = false;
   // whatever its last commander had in mind for it
   u.ccG = 0;
   u.ccSc = false;
   u.ccCr = 0;
   u.ccPost = false;
   u.ccWaitT = 0;
   u.ccRunT = 0;
   if(u.friend)
   {
      if(u.hal){ u.ccHal = u.hal; }
      u.hal = false;
   }
   else if(!u.hal){ u.hal = u.ccHal ? u.ccHal : new UnitHAL(u,"seek"); }
}
// what is being built changes hands as well: the side panel and the computer's yard keep it in different ways
function ccDbYards(L, C, to, from)
{
   var a = [C.constructingBuilding,C.constructingUnit];
   var i = 0;
   while(i < 2)
   {
      var o = a[i];
      if(o)
      {
         var done = o.progress >= o.constructionTime;
         if(!to){ L.cash += Math.floor(o.progress / o.constructionTime * o.cost); }
         else if(i)
         {
            to.u = o.type;
            to.up = done ? 0 : o.progress;
            to.uDone = done;
         }
         else
         {
            to.b = o.type;
            to.bp = o.progress;
            to.bDone = done;
         }
         o.progress = 0;
         o.inProgress = false;
         o.MC.progress._visible = false;
      }
      i++;
   }
   C.qB = new Array();
   C.qU = new Array();
   C.constructingBuilding = false;
   C.constructingUnit = false;
   if(!from){ return undefined; }
   if(from.b.length)
   {
      o = C.shortcuts[from.b];
      o.progress = from.bDone ? o.constructionTime : from.bp;
      o.inProgress = !from.bDone;
      C.constructingBuilding = o;
   }
   if(from.u.length)
   {
      o = C.shortcuts[from.u];
      o.progress = from.uDone ? o.constructionTime : from.up;
      o.inProgress = !from.uDone;
      C.constructingUnit = o;
   }
   from.b = "";
   from.bp = 0;
   from.bDone = false;
   from.u = "";
   from.up = 0;
   from.uDone = false;
}
// the dark as the side knows it that is played now
function ccDbFog(L, seen)
{
   var S = L.arena.shroud;
   var i;
   for(i in S.b){ S.b[i].dispose(); }
   L.arena.radar.raw.dispose();
   S.MC.removeMovieClip();
   S.tiles = new Array();
   S.codes = new Array();
   S.todo = new Array();
   S.b = new Array();
   S.c = new Array();
   S.left = new Array();
   S.count = 0;
   S.shown = undefined;
   S.reset();
   i = 1;
   while(i <= S.cols && seen)
   {
      var j = 1;
      while(j <= S.rows)
      {
         if(seen[i][j]){ S.reveal(i,j,1); }
         j++;
      }
      i++;
   }
   i = 0;
   while(i < L.units.length)
   {
      var u = L.units[i];
      if(u.friend && u.active && u.posX > 0){ S.reveal(u.tilePos.x,u.tilePos.y,u.stats.spread); }
      i++;
   }
   i = 0;
   while(i < L.buildings.length)
   {
      u = L.buildings[i];
      if(u.friend && u.active){ S.reveal(u.stats.topLeftX,u.stats.topLeftY,u.stats.spread); }
      i++;
   }
}
// the side panel in the other side's colours
function ccDbHud(g, cash)
{
   var H = g.hud;
   H.MC.gotoAndStop(g.team);
   H.MC.training.gotoAndStop(g.team);
   H.MC.indicator.arrow.gotoAndStop(g.team);
   H.ccKs.removeMovieClip();
   H.MC.cclit.removeMovieClip();
   ccKeysNew(H);
   H.ccKc = -1;
   H.ccKl = -1;
   H.ccKw = -1;
   H.ccTr = -1;
   H.ccPw = "";
   H.ccCash = -1;
   H.displayCash = cash;
}
