// ---- skirmish: one base each, same rules, last headquarters standing ----
// starting places chosen so that two equal commanders each win about half of their matches
ccMaps = [
   {m:10,good:[6,21],evil:[25,6],grow:0.02,see:7},
   {m:7,good:[5,26],evil:[19,9],grow:0.07,see:9},
   {m:3,good:[4,5],evil:[18,10],grow:0.1,see:7},
   {m:5,good:[2,7],evil:[19,3],grow:0.1,see:9}
];
// a headquarters four times as tough as in the missions, so one lucky strike does not end a match
ccSkHQ = 4;
// what Lunatic's commander gets for free: income and building speed, times normal
ccSkCheat = {income:1.15,yard:10};
// the match being set up or played
ccSk = {side:"good",map:0,lv:1,sup:true,cash:5000};
ccSkB = new Array(); // the setup screen's buttons and texts
ccSkT = new Array();
function ccMapOf(n){ return n > 40 ? ccMaps[n - 41].m : n; }
function ccTurn(L)
{
   if(L.ccB.good){ cbBrainRun(L,L.ccB.good); }
   if(L.ccB.evil){ cbBrainRun(L,L.ccB.evil); }
   ccRunOrders(L);
   if(L.ccStrikes.length){ ccRunStrikes(L); }
}
function ccSkSetup()
{
   var M = ccMaps[this.level - 41];
   var foe = this.parent.oppo;
   this.ccSuper = ccSk.sup;
   this.ccEven = true;
   this.ccSkirmish = true;
   this.ccDiff = ccSk.lv;
   this.ccPain = ccSk.lv == 3 ? 4 : ccSk.lv;
   this.ccBonus = ccSk.lv == 3 ? ccSkCheat.income : 1;
   // the superweapon takes about a minute to charge, for both sides
   this.construction.shortcuts.UK_good.constructionTime = 12000;
   this.construction.shortcuts.UK_evil.constructionTime = 12000;
   if(ccSk.both){ cbBrainNew(this,this.parent.team,ccSk.lv2,true); }
   var E = cbBrainNew(this,foe,ccSk.lv,true);
   if(ccSk.lv == 3){ E.yard.speed = ccSkCheat.yard; }
   var i = 0;
   var a = ["good","evil"];
   while(i < 2)
   {
      // Lunatic's commander sees the whole map; every other one has to explore
      if(this.ccB[a[i]] && this.ccB[a[i]].lv < 3){ cbFog(this,this.ccB[a[i]]); }
      i++;
   }
   i = 0;
   while(i < 2)
   {
      var h = new Building(this,"BA_" + a[i],M[a[i]][0],M[a[i]][1]);
      h.stats.maxHealth *= ccSkHQ;
      h.health = h.stats.maxHealth;
      this.buildings.push(h);
      this.units.push(new Unit(this,"UD_" + a[i],null,null,0.5));
      ccSkSurvey(this,a[i],h.stats.dockPos,M.see);
      i++;
   }
   this.arena.baitGrow = M.grow;
   this.cash = ccSk.cash;
   this.cashOppo = ccSk.cash;
   i = 0;
   while(i < 2)
   {
      if(this.ccB[a[i]]){ ccSkBrain(this,this.ccB[a[i]]); }
      i++;
   }
   this.jukebox = 1 + random(4);
}
// each side starts knowing the ground round its base, crystals included, with its first miner on the way to them
function ccSkSurvey(L, side, p, r)
{
   var me = side == L.parent.team;
   var B = L.ccB[side];
   var x = max(1,p.x - r);
   while(x <= min(L.arena.cols,p.x + r))
   {
      var y = max(1,p.y - r);
      while(y <= min(L.arena.rows,p.y + r))
      {
         if((x - p.x) * (x - p.x) + (y - p.y) * (y - p.y) <= r * r)
         {
            if(me){ L.arena.shroud.reveal(x,y,1); }
            if(B.seen){ cbSee(B,x,y,1); }
         }
         y++;
      }
      x++;
   }
   if(B){ return undefined; }
   var F = cbFieldNew(L,p.x,p.y);
   cbFieldRun(L,F,5000);
   var u = L.units[L.units.length - 1];
   var o = cbOre(L,{dh:F},u,{miners:new Array()});
   if(o){ ccOrder(L,side,"move",{u:[u.ccId],x:(o.x - 0.5) * 96,y:(o.y - 0.5) * 96}); }
}
// both headquarters are marked on the map picture before a match, so each side knows where the other starts
function ccSkBrain(L, B)
{
   var h = L.findBuilding("BA_" + B.s,B.s);
   var e = L.findBuilding("BA_" + B.f,B.f);
   B.hx = h.stats.dockPos.x;
   B.hy = h.stats.dockPos.y;
   B.ex = e.stats.dockPos.x;
   B.ey = e.stats.dockPos.y;
   B.dh = cbFieldNew(L,B.hx,B.hy);
   B.df = cbFieldNew(L,B.ex,B.ey);
   cbFieldRun(L,B.dh,5000);
   cbFieldRun(L,B.df,5000);
   cbFront(L,B,9);
}
// only a destroyed headquarters ends a match; Building.destroy calls win or lose
function ccSkOutcome()
{
}
// ---- setup screen ----
ccSkNote = ["A SLOW ENEMY, AND YOUR SIDE HITS HARDER","A STEADY ENEMY THAT PLAYS BY YOUR RULES","A SHARP ENEMY THAT PLAYS BY YOUR RULES","AS SHARP AS HARD, AND IT CHEATS"];
ccSkSize = ["LARGE","MEDIUM","SMALL","SMALL"];
function ccSkLoad()
{
   if(!CC.sk){ CC.sk = {map:0,lv:1,sup:1,rec:{}}; }
   ccSk.map = CC.sk.map < ccMaps.length ? CC.sk.map : 0;
   ccSk.lv = CC.sk.lv;
   ccSk.sup = CC.sk.sup ? true : false;
}
function ccSkScreen(side)
{
   ccSkLoad();
   if(side == "good" || side == "evil"){ ccSk.side = side; }
   ccLayer("skirmish","cc_bg");
   ccPanelArt(133,12,600,328);
   ccText("c20",183,24,"SKIRMISH");
   ccSkDraw();
   ccButton(238,347,"START",ccSkStart);
   ccButton(434,347,"BACK",ccBack);
}
function ccSkDraw()
{
   var a = ["side","map","lv","sup"];
   var i = 0;
   ccSkB = new Array();
   while(i < a.length)
   {
      ccSkB.push(ccButton(168,66 + i * 46,ccSkLabel(a[i]),ccSkToggle,a[i]));
      i++;
   }
   ccSkT = [ccText("c12w",155,256,""),ccText("c14",345,54,""),ccText("c14",345,284,""),ccText("c14",345,303,"")];
   ccSkInfo();
}
function ccSkLabel(k)
{
   if(k == "side"){ return "SIDE: " + (ccSk.side == "good" ? "ASTRONAUTS" : "ALIENS"); }
   if(k == "map"){ return "MAP: " + (ccSk.map + 1) + " OF " + ccMaps.length; }
   if(k == "lv"){ return "SKILL: " + ccDiffs[ccSk.lv]; }
   return "SUPERWEAPON: " + ccOnOff(ccSk.sup);
}
function ccSkToggle(k, b)
{
   if(k == "side"){ ccSk.side = ccSk.side == "good" ? "evil" : "good"; }
   if(k == "map"){ ccSk.map = (ccSk.map + 1) % ccMaps.length; }
   if(k == "lv"){ ccSk.lv = (ccSk.lv + 1) % 4; }
   if(k == "sup"){ ccSk.sup = !ccSk.sup; }
   CC.sk.map = ccSk.map;
   CC.sk.lv = ccSk.lv;
   CC.sk.sup = ccSk.sup ? 1 : 0;
   ccSave();
   b.message = ccSkLabel(k);
   ccSkInfo();
}
function ccSkKey(){ return "m" + ccMaps[ccSk.map].m + "l" + ccSk.lv; }
function ccSkInfo()
{
   var M = ccMaps[ccSk.map];
   var r = CC.sk.rec[ccSkKey()];
   ccSkT[0].message = ccSkNote[ccSk.lv];
   ccSkT[1].message = ccTitle(M.m == 10 ? 10 : M.m).split(":")[0];
   ccSkT[2].message = ccSkSize[ccSk.map] + " MAP";
   ccSkT[3].message = r ? "WON " + r.w + "   LOST " + r.l + (r.t ? "   BEST " + ccTime(r.t) : "") : "NOT PLAYED YET";
   ccSkMap(M,545,177,200);
}
// the map as the radar shows it, with both headquarters marked
function ccSkMap(M, cx, cy, size)
{
   var D = ccGameData();
   var s = D["map" + M.m];
   if(!ccAsc)
   {
      ccAsc = new Object();
      var q = ccAscii();
      var n = 0;
      while(n < q.length)
      {
         if(ccAsc["c" + q[n]] == undefined){ ccAsc["c" + q[n]] = n; }
         n++;
      }
   }
   var cols = ccAsc["c" + s[0]];
   var rows = ccAsc["c" + s[1]];
   var k = size / max(cols,rows);
   ccL.skmap.removeMovieClip();
   var m = ccL.createEmptyMovieClip("skmap",900);
   var t = m.createEmptyMovieClip("t",1);
   var i = 0;
   while(i < cols * rows)
   {
      var id = ccAsc["c" + s[i + 2]];
      if(id)
      {
         var c = t.attachMovie(ccAsc["c" + D.tiles[id]] & 16 ? "bait" : "tile","t" + i,i + 1);
         c.gotoAndStop(ccAsc["c" + D.tiles[id]] & 16 ? 1 : id);
         c._x = (i % cols) * 96;
         c._y = Math.floor(i / cols) * 48;
      }
      i++;
   }
   var w = Math.round(cols * k);
   var h = Math.round(rows * k);
   var b = new flash.display.BitmapData(w,h,false,12868654);
   var z = new flash.geom.Matrix();
   z.scale(k / 96,k / 48);
   b.draw(t,z);
   t.removeMovieClip();
   var p = m.createEmptyMovieClip("p",2);
   p.beginFill(0,100);
   p.moveTo(-2,-2); p.lineTo(w + 2,-2); p.lineTo(w + 2,h + 2); p.lineTo(-2,h + 2); p.lineTo(-2,-2);
   p.endFill();
   p.createEmptyMovieClip("b",1).attachBitmap(b,1,true,true);
   m._x = Math.round(cx + ccOX - w / 2);
   m._y = Math.round(cy - h / 2);
   var e = ["good","evil"];
   i = 0;
   while(i < 2)
   {
      var g = m.attachMovie("cc_" + e[i],"e" + i,10 + i);
      g._xscale = 44;
      g._yscale = 44;
      g._x = M[e[i]][0] * k;
      g._y = (M[e[i]][1] - 1) * k;
      i++;
   }
   // mark the player's own corner
   var y = m.attachMovie("cc_t_num","you",20);
   y.message = "YOU";
   y.filters = [new flash.filters.GlowFilter(0,1,3,3,10,1)];
   y._x = M[ccSk.side][0] * k - 32;
   y._y = (M[ccSk.side][1] - 1) * k + 9;
}
function ccSkStart()
{
   ccClose();
   panel.sfx.play("INT_collect");
   panel.sfx.play("music_intro_stop");
   panel.level = 40 + ccSk.map;
   panel.startGame(ccSk.side);
}
// ---- result ----
function ccSkDebrief(g)
{
   var L = g.level;
   var win = L.victory;
   var t = L.count / 23;
   var cheat = panel.cheatsEnabled();
   var k = ccSkKey();
   if(!CC.sk){ CC.sk = {map:ccSk.map,lv:ccSk.lv,sup:ccSk.sup ? 1 : 0,rec:{}}; }
   if(!CC.sk.rec[k]){ CC.sk.rec[k] = {w:0,l:0,t:0}; }
   var r = CC.sk.rec[k];
   if(!cheat)
   {
      if(win)
      {
         r.w++;
         if(!r.t || t < r.t){ r.t = t; }
      }
      else { r.l++; }
   }
   ccSave();
   g.active = false;
   Mouse.show();
   ccLayer("debrief","cc_bg");
   ccPanelArt(133,12,600,328);
   ccText("c20",183,28,win ? "VICTORY" : "DEFEAT");
   ccText("c14",233,56,ccTitle(ccMaps[ccSk.map].m).split(":")[0] + ": " + ccDiffs[ccSk.lv]);
   ccEmblem(g.team,238,172,190,win && !cheat ? 3 : 0);
   ccText("c14",38,240,cheat ? "CHEATS ENABLED" : "");
   var y = 104;
   var rows = [["TIME",ccTime(t)],["BEST WIN",r.t ? ccTime(r.t) : "-"],["LOSSES",L.ccLost],["ENEMIES DESTROYED",L.ccKills],["CRYSTALS MINED",Math.round(L.ccMined)],["WON / LOST",r.w + " / " + r.l]];
   var i = 0;
   while(i < rows.length)
   {
      ccText("l14",330,y + i * 30,rows[i][0]);
      ccText("r14",450,y + i * 30,rows[i][1]);
      i++;
   }
   ccButton(238,347,"PLAY AGAIN",ccSkAgain,g);
   ccButton(434,347,"MENU",ccSkMenu,g);
}
function ccSkAgain(g)
{
   ccClose();
   g.active = true;
   g.currentLevel--;
   g.levelUp();
}
function ccSkMenu(g)
{
   ccClose();
   panel.gameOver("quit");
}
