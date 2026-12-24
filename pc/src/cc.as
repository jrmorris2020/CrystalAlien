// CrystAlien Conflict for PC: added screens, medals, options and keys. Original logic is called, not replaced.
ccMode = ""; ccCovered = false; ccAcc = 0; ccPage = "good";
ccOX = -77; // the added screens are laid out for a stage 154 wider than this one
ccTapped = 0; ccRDown = false; ccOut = false; ccKeys = new Object();
ccSpeeds = [1,1.5,2]; ccSpeedNames = ["1X","1.5X","2X"];
ccPar = [0,150,150,360,420,600,720,900,720,720,1200,180,180,360,420,480,600,900,900,900,1200,480,480,600,300,0,300,300,600,480,0,600,600,720];
ccUnitHomes = {BC:1,BE:1,BK:1};
function ccInit()
{
   _level0.username = "PLAYER";
   if(!SO.data.cc)
   {
      SO.data.cc = {open:{},best:{},medal:{},scores:new Array(),queue:true,rally:true,speed:0,diff:1};
   }
   CC = SO.data.cc;
   if(CC.diff == undefined){ CC.diff = 1; }
   _global.ccHD = CC.hd == true;
   ccUnlock(1);
   ccUnlock(11);
   var i = 1;
   var gu = SO.data.goodUnlocked ? SO.data.goodUnlocked : 0;
   var eu = SO.data.evilUnlocked ? SO.data.evilUnlocked : 0;
   while(i <= gu){ ccUnlock(i + 1); i++; }
   i = 11;
   while(i <= eu){ ccUnlock(i + 1); i++; }
   if(SO.data.conflictGoodUnlocked){ i = 1; while(i <= 10){ ccUnlock(i); i++; } }
   if(SO.data.conflictEvilUnlocked){ i = 11; while(i <= 20){ ccUnlock(i); i++; } }
   if(SO.data.specialGoodUnlocked){ ccUnlock(31); }
   flash.external.ExternalInterface.addCallback("cc",_root,ccCmd);
   Key.addListener(ccKL);
}
// ---- keys that act once per press ----
ccKL = new Object();
ccKL.onKeyDown = function()
{
   var k = Key.getCode();
   if(ccKeys["k" + k]){ return undefined; }
   ccKeys["k" + k] = k;
   if(k == 27 || k == 80)
   {
      if(ccScreen == "pause"){ panel.game.hud.pressResume(); }
      else if(ccMode == "battle" && !(k == 27 && panel.game.level.control.ccEsc())){ ccPause(); }
      return undefined;
   }
   if(ccMode != "battle"){ return undefined; }
   if(k == 70){ ccFull(); }
   else { panel.game.level.control.ccKeyDown(k); }
};
function ccFull(){ Stage.displayState = ccIsFull() ? "normal" : "fullScreen"; }
function ccIsFull(){ return Stage.displayState == "fullScreen"; }
function ccWheel(d)
{
   if(ccMode == "battle"){ panel.game.level.control.ccWheel(d); }
}
ccDiffs = ["EASY","NORMAL","HARD","LUNATIC"];
// damage your side takes and deals. Lunatic's is smaller in a skirmish (4), and in missions where the enemy also has
// an economy to cheat with or you only get a handful of units (5)
ccHurt = [0.7,1,1,1.35,1.05,1.15];
ccHit = [1.3,1,1,0.8,1,0.9];
function ccKey(n, d){ return ["e","m","h","l"][d] + n; }
function ccDmg(o, dmg)
{
   var d = o.parent.ccPain;
   if(d == undefined || d == 1){ return dmg; }
   // the driller you race to save lasts as long as ever; hardier, it would repair itself and win the mission alone
   if(o == o.parent.specialBuilding){ return dmg; }
   return dmg * (o.friend ? ccHurt[d] : ccHit[d]);
}
function ccMaxLoss(L){ return Math.max(1,Math.floor(L.ccMade * 0.2)); }
function ccSave(){ SO.data.cc = CC; SO.flush(); }
function ccUnlock(n){ CC.open["m" + n] = true; }
function ccTeam(n){ return n > 10 && n < 21 || n > 25 && n < 30 ? "evil" : "good"; }
function ccTitle(n)
{
   var s = dialogue("int_level" + n + "_start");
   var a = s.indexOf("\"");
   var b = s.lastIndexOf("\"");
   if(a >= 0 && b > a){ s = s.substring(a + 1,b); }
   return s.toUpperCase();
}
function ccTime(t)
{
   var s = Math.floor(t);
   var r = s % 60;
   return Math.floor(s / 60) + ":" + (r < 10 ? "0" + r : r);
}
function ccPlay(n)
{
   ccClose();
   panel.sfx.play("music_intro_stop");
   panel.level = n - 1;
   panel.startGame(ccTeam(n));
}
function ccFrame()
{
   var m = "menu";
   if(ccScreen){ m = "menu"; }
   else if(panel.state == "hidden" && panel.game.active && panel.game.level.camera){ m = "battle"; }
   else if(panel.state == "splash" && panel.count > 12 && !panel.MC.splash.scorePopup){ m = "splash"; ccSplash(); }
   if(panel.state == "splash" && !ccCovered){ ccShine(); }
   if(m != ccMode)
   {
      ccMode = m;
      MOUSEDOWN = false;
      ccTapped = 0;
   }
   // released keys, also those let go while another window had the keyboard
   for(var k in ccKeys)
   {
      if(!Key.isDown(ccKeys[k])){ delete ccKeys[k]; }
   }
}
// The title's crystal flickers and its letters shimmer as they always did. The original worked out glows and blurs for
// them again every frame, the most expensive thing in the whole game; these are ready-made steps, one shown at a time.
function ccShine()
{
   var a = panel.MC.splash.glow.ava;
   var i = panel.MC.splash.glow.icon;
   var k = 1;
   if(a.n == undefined)
   {
      a.n = 0;
      a.k = 0;
      while(k < 9)
      {
         a["v" + k]._visible = false;
         k++;
      }
   }
   if(a.n < 11){ a._alpha = a.n * 10; }
   a.n++;
   k = Math.round(Math.sin(a.n / 20) * 8);
   if(k < 0){ k = 0; }
   if(k != a.k)
   {
      a["v" + a.k]._visible = false;
      a["v" + k]._visible = true;
      a.k = k;
   }
   if(i.k == undefined)
   {
      i.k = 0;
      k = 1;
      while(k < 5)
      {
         i["v" + k]._visible = false;
         k++;
      }
   }
   k = (i.k + 1 + random(4)) % 5;
   i["v" + i.k]._visible = false;
   i["v" + k]._visible = true;
   i.k = k;
}
// ---- commands from the page ----
function ccCmd(c, a, b, d, e, f)
{
   var g = panel.game;
   var ct = g.level.control;
   // the mouse left the window, and which way; without a way (another window took over) the map stands still
   if(c == "out"){ ccOut = {n:a || b ? 0 : 99,x:a,y:b}; return true; }
   if(c == "right"){ ccRDown = true; return true; }
   if(c == "state"){ return ccState(); }
   if(c == "play"){ ccPlay(a); return true; }
   return false;
}
function ccState()
{
   var g = panel.game;
   var L = g.level;
   var s = "mode=" + ccMode + ";state=" + panel.state + ";screen=" + ccScreen + ";level=" + L.level + ";count=" + L.count + ";cash=" + L.cash + ";sel=" + L.control.selected.length + ";cam=" + Math.round(L.camera.posX) + "," + Math.round(L.camera.posY) + ";z=" + L.arena.ccZ + ";fps=" + g.fps + ";qU=" + L.construction.qU.length + ";qB=" + L.construction.qB.length + ";cu=" + L.construction.constructingUnit.type + ";cb=" + L.construction.constructingBuilding.type + "," + L.construction.constructingBuilding.progress + ";site=" + L.construction.buildingSite.type + "," + L.construction.buildingSite.valid + ";units=";
   for(var i in L.units)
   {
      var u = L.units[i];
      s += u.type + ":" + Math.round((u.posX + L.arena.MC._x) * L.arena.ccZ + @VX@) + "," + Math.round((u.posY / 2 + L.arena.MC._y - u.stats.altitude - u.stats.size2 / 2) * L.arena.ccZ) + (u.friend ? "+" : "-") + (u.selected ? "*" : "") + " ";
   }
   s += ";blds=";
   for(i in L.buildings)
   {
      u = L.buildings[i];
      s += u.type + ":" + Math.round((u.posX + L.arena.MC._x) * L.arena.ccZ + @VX@) + "," + Math.round((u.posY / 2 + L.arena.MC._y) * L.arena.ccZ) + (u.friend ? "+" : "-") + " ";
   }
   s += ";opts=";
   for(i in L.construction.options)
   {
      u = L.construction.options[i];
      if(u.active)
      {
         var p = {x:25,y:15};
         u.MC.localToGlobal(p);
         s += u.type + ":" + Math.round(p.x) + "," + Math.round(p.y) + ":" + u.total + "/" + u.max + " ";
      }
   }
   return s;
}
// ---- screens, assembled from the game's own art ----
function ccClose()
{
   ccScreen = "";
   ccL.removeMovieClip();
   ccCover(false);
}
// what lies behind a full screen is not drawn, only kept
function ccCover(on)
{
   panel.MC.splash._visible = !on;
   panel.game.MC._visible = !on;
   ccCovered = on;
}
function ccLayer(name, bg)
{
   ccClose();
   ccScreen = name;
   ccL = _root.createEmptyMovieClip("ccL",50);
   ccN = 1;
   var d = ccL.attachMovie(bg,"bg",0);
   d.onRelease = function(){};
   d.useHandCursor = false;
   ccCover(bg == "cc_bg");
   return ccL;
}
function ccPanelArt(x, y, w, h)
{
   var p = ccL.attachMovie("cc_panel","p" + ccN,ccN++);
   p._xscale = w / 514 * 100;
   p._yscale = h / 362 * 100;
   p._x = ccOX + x - 43 * w / 514;
   p._y = y - 48 * h / 362;
}
function ccText(kind, x, y, s, col)
{
   var t = ccL.attachMovie("cc_t_" + kind,"t" + ccN,ccN++);
   t._x = ccOX + x;
   t._y = y;
   t.message = s;
   if(col != undefined){ t.tf.textColor = col; }
   // one picture instead of one drawing step a letter
   t.cacheAsBitmap = true;
   return t;
}
function ccButton(x, y, s, fn, arg)
{
   var b = ccL.attachMovie("cc_btn","b" + ccN,ccN++);
   b._x = ccOX + x;
   b._y = y;
   b.gotoAndStop(1);
   b.message = s;
   b.fn = fn;
   b.arg = arg;
   b.onPress = function(){ this.gotoAndStop(2); };
   b.onRollOver = function(){ this.gotoAndStop(2); };
   b.onRollOut = function(){ this.gotoAndStop(1); };
   b.onReleaseOutside = function(){ this.gotoAndStop(1); };
   b.onRelease = function(){ this.gotoAndStop(1); panel.sfx.play("INT_cursor_select"); this.fn(this.arg,this); };
   return b;
}
function ccEmblem(team, x, y, sc, medal)
{
   var m = ccL.attachMovie("cc_" + team,"e" + ccN,ccN++);
   m._x = ccOX + x;
   m._y = y;
   m._xscale = sc;
   m._yscale = sc;
   var c = new Color(m);
   if(medal == 3){ c.setTransform({ra:100,rb:0,ga:76,gb:0,ba:12,bb:0,aa:100,ab:0}); }
   if(medal == 2){ c.setTransform({ra:80,rb:0,ga:84,gb:0,ba:90,bb:0,aa:100,ab:0}); }
   if(medal == 1){ c.setTransform({ra:82,rb:0,ga:50,gb:0,ba:26,bb:0,aa:100,ab:0}); }
   return m;
}
function ccBack(){ ccClose(); }
function ccSplash()
{
   var b = panel.MC.splash.bottom;
   if(b.ccm){ return undefined; }
   ccSideLink("good",-20,67);
   ccSideLink("evil",532,533);
   ccBarLink(b,"ccm","MISSIONS",-47,66,ccMissions,"r12");
   ccBarLink(b,"cco","OPTIONS",534,606,ccOptions,"l12");
}
// a fifth entry under each side's menu, following the slope of its panel
function ccSideLink(team, x, cx)
{
   var m = panel.MC.splash["side_" + team].createEmptyMovieClip("ccsk",70);
   var g = team == "good";
   var t = m.attachMovie(g ? "cc_t_r12" : "cc_t_l12","t",1);
   t._x = x;
   t._y = 324.5;
   t.message = "SKIRMISH";
   var c = m.attachMovie("cc_chev","c",2);
   c._xscale = g ? 100 : -100;
   c._x = cx;
   c._y = 310.5;
   var h = m.createEmptyMovieClip("h",3);
   h.beginFill(0,0);
   var l = g ? x + 14 : cx - 30;
   var r = g ? cx + 30 : x + 76;
   h.moveTo(l,319); h.lineTo(r,319); h.lineTo(r,352); h.lineTo(l,352); h.lineTo(l,319);
   h.endFill();
   h.team = team;
   h.onRelease = function(){ panel.sfx.play("INT_cursor_select"); ccSkScreen(this.team); };
}
function ccBarLink(b, nm, label, x, cx, fn, kind)
{
   var m = b.createEmptyMovieClip(nm,nm == "ccm" ? 60 : 61);
   var t = m.attachMovie("cc_t_" + kind,"t",1);
   t._x = x;
   t._y = 367;
   t.message = label;
   var c = m.attachMovie("cc_chev","c",2);
   c._x = cx - 14;
   c._y = 356;
   var h = m.createEmptyMovieClip("h",3);
   h.beginFill(0,0);
   h.moveTo(x,350); h.lineTo(cx + 12,350); h.lineTo(cx + 12,400); h.lineTo(x,400); h.lineTo(x,350);
   h.endFill();
   h.fn = fn;
   h.onRelease = function(){ panel.sfx.play("INT_cursor_select"); this.fn(); };
}
function ccMissions(page)
{
   if(page == "good" || page == "evil"){ ccPage = page; }
   ccLayer("missions","cc_bg");
   ccPanelArt(87,12,692,328);
   ccEmblem(ccPage,CC.diff == 1 ? 236 : 206,36,58,0);
   ccText("c20",183,22,(ccPage == "good" ? "ASTRO MISSIONS" : "ALIEN MISSIONS") + (CC.diff == 1 ? "" : ": " + ccDiffs[CC.diff]));
   var l = ccPage == "good" ? [1,2,3,4,5,6,7,8,9,10,21,22,23,24,31,32,33] : [11,12,13,14,15,16,17,18,19,20,26,27,28,29];
   var i = 0;
   while(i < l.length)
   {
      ccCell(l[i],108 + Math.floor(i / 6) * 220,62 + i % 6 * 43);
      i++;
   }
   ccButton(180,347,ccPage == "good" ? "ALIEN MISSIONS" : "ASTRO MISSIONS",ccMissions,ccPage == "good" ? "evil" : "good");
   ccButton(476,347,"BACK",ccBack);
}
function ccCell(n, x, y)
{
   var open = CC.open["m" + n];
   var num = n < 11 ? n : n < 21 ? n - 10 : "+";
   var a = open ? 100 : 35;
   ccText("l12",x,y,num)._alpha = a;
   var t = ccText("l12w",x + 20,y,open || n < 21 ? ccTitle(n) : "ACCESS CODE REQUIRED");
   t._alpha = a;
   var best = CC.best[ccKey(n,CC.diff)];
   if(best){ ccText("r12",x + 92,y,ccTime(best),0x8A3A00); }
   if(CC.medal[ccKey(n,CC.diff)]){ ccEmblem(ccTeam(n),x + 200,y + 7,42,CC.medal[ccKey(n,CC.diff)]); }
   if(!open){ return undefined; }
   var h = ccL.createEmptyMovieClip("h" + ccN,ccN++);
   h.beginFill(0,0);
   h.moveTo(x - 6,y - 7); h.lineTo(x + 213,y - 7); h.lineTo(x + 213,y + 36); h.lineTo(x - 6,y + 36); h.lineTo(x - 6,y - 7);
   h._x = ccOX;
   h.endFill();
   h.n = n;
   h.onRelease = function(){ panel.sfx.play("INT_collect"); ccPlay(this.n); };
}
function ccOnOff(v){ return v ? "ON" : "OFF"; }
function ccSnd(n, o){ var s = CC.snd ? n : o; if(s){ panel.sfx.play(s); } }
function ccToggle(k, b)
{
   if(k.substr(0,5) == "cheat"){ panel[k] = !panel[k]; }
   else if(k == "hd"){ CC.hd = !CC.hd; cfArtSet(CC.hd); }
   else if(k == "diff"){ CC.diff = (CC.diff + 1) % 4; }
   else if(k == "speed"){ CC.speed = (CC.speed + 1) % 3; }
   else if(k == "full"){ ccFull(); }
   else if(k == "classic"){ CC.classic = !CC.classic; CC.tip = 0; }
   else { CC[k] = !CC[k]; }
   if(k == "rally" && !CC.rally && panel.game.level.ccQ){ ccOrder(panel.game.level,panel.game.team,"rally",{n:"*"}); }
   ccSave();
   b.message = ccLabel(k);
}
function ccLabel(k)
{
   if(k == "diff"){ return "SKILL: " + ccDiffs[CC.diff]; }
   if(k == "speed"){ return "SPEED: " + ccSpeedNames[CC.speed]; }
   if(k == "full"){ return "FULL SCREEN: " + ccOnOff(ccIsFull()); }
   if(k == "classic"){ return "MOUSE: " + (CC.classic ? "CLASSIC" : "MODERN"); }
   if(k == "hd"){ return "IMAGES: " + (CC.hd ? "UPSCALED" : "ORIGINAL"); }
   if(k == "queue"){ return "BUILD QUEUE: " + ccOnOff(CC.queue); }
   if(k == "snd"){ return "NEW SOUNDS: " + ccOnOff(CC.snd); }
   if(k == "rally"){ return "RALLY POINTS: " + ccOnOff(CC.rally); }
   var names = {cheatCashup:"FAT WALLET",cheatBuildspeed:"QUICK BUILD",cheatFirepower:"RAPID FIRE",cheatShields:"TRIPLE ARMOR",cheatShroud:"CLEAR SKIES"};
   return names[k] + ": " + ccOnOff(panel[k]);
}
function ccOptions()
{
   ccLayer("options","cc_bg");
   ccPanelArt(160,12,546,328);
   ccText("c14",98,30,"GAME");
   ccText("c14",356,30,"CHEATS");
   var a = ["diff","speed","queue","rally","hd","full"];
   var i = 0;
   while(i < a.length){ ccButton(202,53 + i * 37,ccLabel(a[i]),ccToggle,a[i]); i++; }
   a = ["cheatCashup","cheatBuildspeed","cheatFirepower","cheatShields","cheatShroud"];
   i = 0;
   while(i < a.length){ ccButton(460,53 + i * 37,ccLabel(a[i]),ccToggle,a[i]); i++; }
   ccText("c12",481,288,"NO MEDALS OR SCORES");
   ccText("c12w",190,288,"SKILL APPLIES FROM THE NEXT MISSION YOU START.  MEDALS ARE KEPT FOR EACH ONE");
   ccButton(238,347,"CONTROLS",ccControls);
   ccButton(434,347,"BACK",ccBack);
}
// what the mouse does: two ways of using its buttons, then all that is the same in both
ccHelpM = [["LEFT CLICK","SELECT A UNIT OR BUILDING"],["CLICK GROUND","DESELECT EVERYTHING"],["RIGHT CLICK","MOVE, ATTACK, OR CANCEL"],["DOUBLE CLICK","ALL OF THAT TYPE"]];
ccHelpC = [["LEFT CLICK","SELECT, MOVE, ATTACK"],["RIGHT CLICK","DESELECT EVERYTHING"],["DOUBLE CLICK","A UNIT: ALL OF THAT TYPE"],["","THE GROUND: DESELECT"]];
ccHelp = [["DRAG","SELECT A GROUP"],["SHIFT","ADD TO A SELECTION"],["SPACE OR ESC","DESELECT OR CANCEL"],["SCREEN EDGE","SCROLL. ALSO THE ARROWS"],["WHEEL","ZOOM, OR SCROLL THE ICONS"],["A","FIGHTERS IN VIEW. TWICE: ALL"],["Q + NUMBER","SET A SQUAD"],["NUMBER","SELECT IT. TWICE: GO THERE"],["H","GO TO YOUR BASE"],["M","NEXT IDLE MINER"],["S","SELL A BUILDING"],["R","REPAIR A BUILDING"],["F","FULL SCREEN"],["P","PAUSE"]];
function ccControls()
{
   ccLayer("controls","cc_bg");
   ccPanelArt(87,12,692,328);
   ccText("c20",183,24,"CONTROLS");
   var a = (CC.classic ? ccHelpC : ccHelpM).concat(ccHelp);
   var i = 0;
   while(i < a.length)
   {
      var x = i < 9 ? 100 : 436;
      var y = 60 + i % 9 * 29;
      ccText("r12",x + 20,y,a[i][0],0x8A3A00);
      ccText("l12",x + 122,y,a[i][1]);
      i++;
   }
   ccButton(180,347,ccLabel("classic"),ccMouse);
   ccButton(476,347,"BACK",ccOptions);
}
function ccMouse()
{
   ccToggle("classic",{});
   ccControls();
}
function ccPause()
{
   var g = panel.game;
   g.level.control.ccCancel();
   g.level.control.cursorMC._visible = false;
   MOUSEDOWN = false;
   Mouse.show();
   g.hud.popup();
   g.active = false;
   ccLayer("pause","cc_dim");
   ccL.bg._alpha = 0;
   ccL.bg._height = 1;
   var a = ["speed","hd","queue","snd","rally","classic"];
   var i = 0;
   while(i < a.length){ ccButton(i % 2 ? 460 : 202,125 + Math.floor(i / 2) * 52,ccLabel(a[i]),ccToggle,a[i]); i++; }
}
// ---- debrief ----
function ccDebrief(g)
{
   var L = g.level;
   var n = L.level;
   var t = L.count / 23;
   var team = ccTeam(n);
   var cheat = panel.cheatsEnabled();
   var key = ccKey(n,L.ccDiff);
   var maxLoss = ccMaxLoss(L);
   var few = L.ccLost <= maxLoss;
   var fast = t <= ccPar[n];
   var medal = fast && few ? 3 : fast || few ? 2 : 1;
   if(n < 10 || n > 10 && n < 20){ ccUnlock(n + 1); }
   if(n == 4){ ccUnlock(31); }
   if(n == 31 || n == 32){ ccUnlock(n + 1); }
   var best = CC.best[key];
   var rec = !cheat && (!best || t < best);
   if(rec){ CC.best[key] = t; }
   if(!cheat && (!CC.medal[key] || CC.medal[key] < medal)){ CC.medal[key] = medal; }
   ccSave();
   if(!cheat){ ccSnd("CC_medal",false); }
   g.active = false;
   Mouse.show();
   var red = 0xB01C00;
   ccLayer("debrief","cc_bg");
   ccPanelArt(133,12,600,328);
   ccText("c20",183,28,"MISSION DEBRIEF");
   ccText("c14",233,56,ccTitle(n) + (L.ccDiff == 1 ? "" : ": " + ccDiffs[L.ccDiff]));
   ccEmblem(team,238,172,190,cheat ? 0 : medal);
   ccText("c14",38,240,cheat ? "CHEATS ENABLED" : ["","BRONZE","SILVER","GOLD"][medal]);
   ccText("r12",473,96,"YOU",0x555555);
   ccText("r12",593,96,"FOR GOLD",0x555555);
   var y = 118;
   var rows = [["TIME",ccTime(t),"UNDER " + ccTime(ccPar[n]),fast],["LOSSES",L.ccLost,maxLoss + " OR FEWER",few],["BEST TIME",CC.best[key] ? ccTime(CC.best[key]) : "-","",true],["ENEMIES DESTROYED",L.ccKills,"",true],["CRYSTALS MINED",Math.round(L.ccMined),"",true]];
   var i = 0;
   while(i < rows.length)
   {
      var col = rows[i][3] ? 0 : red;
      ccText("l14",330,y + i * 30,rows[i][0],col);
      ccText("r14",363,y + i * 30,rows[i][1],col);
      if(rows[i][2].length){ ccText("r12",593,y + 1 + i * 30,rows[i][2],col); }
      i++;
   }
   ccText("c14",300,280,cheat ? "CHEATS ARE ON, SO NO MEDAL" : medal == 3 ? "BOTH GOALS MET" : medal == 2 ? "MEET BOTH GOALS FOR GOLD" : "MEET ONE GOAL FOR SILVER, BOTH FOR GOLD");
   ccButton(328,347,"CONTINUE",ccDebriefDone,g);
}
function ccDebriefDone(g)
{
   ccClose();
   g.active = true;
   Mouse.hide();
   g.level.ccNext();
}
// ---- scores kept in the browser ----
function sendScore(score)
{
   CC.scores.push({score:score,user:(panel.team == "evil" ? "ALIENS" : "ASTRONAUTS") + (CC.diff == 1 ? "" : " " + ccDiffs[CC.diff])});
   CC.scores.sortOn("score",Array.NUMERIC | Array.DESCENDING);
   CC.scores = CC.scores.slice(0,15);
   ccSave();
}
function getScores(MC)
{
   var p = MC.attachMovie("scorePopup","scorePopup",MC.getNextHighestDepth());
   var i = 0;
   while(i < CC.scores.length)
   {
      p.popup.attachMovie("scoreRow","scoreRow" + i,i + 20,{_x:0,_y:120 + i * 16,position:i + 1,user:CC.scores[i].user,score:CC.scores[i].score});
      i++;
   }
}
