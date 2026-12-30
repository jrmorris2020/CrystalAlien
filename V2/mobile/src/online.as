// ---- online skirmish: its screens ----
// The connection is the page's business (play/net.js, play/link.js). This file asks for it with ccNet and hears from it in ccOnCmd.
// What the two games tell each other before and after a match stands in ccOnMsg; design/online.md lists it. A match begins with
// ccRollStart(cfg). It ends in ccOnDebrief, by itself or through ccRollEnd(why).
// here: the other player is there and has the same rules. me, you: who has pressed READY for the settings number n. go: when the
// count-down ends. match: one is being played. The settings are the next match's; side is this player's own
ccOn = {ask:true,st:"",host:false,code:"",here:false,said:false,late:false,n:0,me:false,you:false,go:0,s:0,t:0,bye:0,since:0,why:"",match:false,map:0,side:"good",sup:true,seed:0,played:0};
ccOnT = new Object(); // the texts and buttons that change
ccOnB = new Array();  // what shows the host's choice: buttons for the host, texts for the guest
ccOnKinds = ["side","map","sup"];
function ccNet(c, a, b){ return flash.external.ExternalInterface.call("ccNet",c,a,b); }
// FlashArch and Ruffle know no ccNet, and without the code that plays one match on two machines there is nothing to connect for
function ccOnCan(){ return typeof ccRollStart == "function" && ccNet("can") == 1; }
// ONLINE takes the middle of the row under the skirmish screen. 1 when it is there
function ccOnDoor()
{
   if(!ccOnCan()){ return 0; }
   ccButton(336,347,"ONLINE",ccOnScreen);
   return 1;
}
function ccOnRec()
{
   if(!CC.on){ CC.on = {w:0,l:0}; }
   return CC.on;
}
function ccOnWonLost()
{
   var r = ccOnRec();
   return r.w + r.l ? "WON " + r.w + "   LOST " + r.l : "NOT PLAYED YET";
}
function ccOnReset()
{
   var o = ccOn;
   o.here = false; o.said = false; o.me = false; o.you = false; o.match = false; o.late = false;
   o.go = 0; o.bye = 0; o.why = ""; o.st = "";
   ccNet("close");
}
// ---- host or join? ----
function ccOnScreen()
{
   ccOnReset();
   ccLayer("online","cc_bg");
   ccPanelArt(133,12,600,328);
   ccText("c20",183,24,"ONLINE MATCH");
   ccButton(333,78,"HOST",ccOnHost);
   ccText("c14",233,122,"YOU GET A CODE AND CHOOSE MAP AND SIDES");
   ccButton(333,170,"JOIN",ccOnJoin);
   ccText("c14",233,214,"YOU TYPE THE CODE OF THE OTHER PLAYER");
   ccText("c14",233,288,ccOnWonLost());
   ccButton(336,347,"BACK",ccSkScreen);
}
function ccOnHost(c)
{
   var o = ccOn;
   ccOnReset();
   o.host = true;
   // back from fetching the newest version, under the same code
   o.code = c.length == 6 ? c : "";
   o.map = ccSk.map;
   o.side = ccSk.side;
   o.sup = ccSk.sup;
   ccNet("host",o.code);
   ccOnRoom();
}
// ---- the room: the host waits here with the code, and once both are there they agree on the match ----
function ccOnRoom()
{
   var o = ccOn;
   var i = 0;
   ccLayer("onroom","cc_bg");
   ccPanelArt(133,12,600,328);
   ccText("c20",183,24,"ONLINE MATCH");
   ccOnB = new Array();
   while(i < 3)
   {
      ccOnB.push(o.host ? ccButton(168,60 + i * 44,"",ccOnToggle,ccOnKinds[i]) : ccText("c14",68,70 + i * 44,""));
      i++;
   }
   ccOnT = {map:ccText("c14",345,54,""),size:ccText("c14",345,284,"")};
   ccText("c14",345,303,ccOnWonLost());
   if(o.here)
   {
      ccText("l14",161,206,"YOU");
      ccText("l14",161,230,"OTHER PLAYER");
      ccOnT.me = ccText("r14",178,206,"");
      ccOnT.you = ccText("r14",178,230,"");
      ccOnT.line = ccText("c12w",157,262,"");
      ccOnT.ms = ccText("c12",193,303,"",0x555555);
      ccOnT.b = ccButton(238,347,"READY",ccOnReady);
   }
   else
   {
      ccText("c12",193,200,"YOUR CODE");
      ccOnT.code = ccOnBig(268,212,"",190);
      ccOnT.line = ccText("c14",68,264,"");
      ccText("c12w",157,287,"GIVE THE OTHER PLAYER THIS CODE OR SEND THE LINK");
      ccOnT.b = ccButton(238,347,ccNet("canshare") == 2 ? "SHARE LINK" : "COPY LINK",ccOnShare);
   }
   ccButton(434,347,"BACK",ccOnScreen);
   ccOnInfo();
   ccOnShow();
}
// large letters round a middle
function ccOnBig(x, y, s, k)
{
   var t = ccText("c20",x - 250 * k / 100,y,s);
   t._xscale = k;
   t._yscale = k;
   return t;
}
function ccOnInfo()
{
   var o = ccOn;
   var i = 0;
   ccSk.side = o.side;
   ccSk.map = o.map;
   ccSk.sup = o.sup;
   while(i < 3){ ccOnB[i].message = ccSkLabel(ccOnKinds[i]); i++; }
   ccOnT.map.message = ccTitle(ccMaps[o.map].m).split(":")[0];
   ccOnT.size.message = ccSkSize[o.map] + " MAP";
   ccSkMap(ccMaps[o.map],545,177,200);
}
function ccOnToggle(k)
{
   var o = ccOn;
   if(o.go){ return undefined; }
   if(k == "side"){ o.side = o.side == "good" ? "evil" : "good"; }
   if(k == "map"){ o.map = (o.map + 1) % ccMaps.length; }
   if(k == "sup"){ o.sup = !o.sup; }
   if(ccScreen == "onroom"){ ccOnInfo(); }
   ccOnSet();
   ccOnShow();
}
function ccOnShare(){ if(ccOn.st == "waiting"){ ccNet("share"); } }
// everything on these screens that changes by itself
function ccOnShow()
{
   var o = ccOn;
   var T = ccOnT;
   var lost = o.st == "lost";
   if(ccScreen == "onjoin")
   {
      var c = o.code;
      while(c.length < 6){ c += "-"; }
      T.code.message = c.substr(0,3) + " " + c.substr(3);
      T.line.message = o.why.length ? ccOnWhy(o.why) : o.st == "open" || lost ? "CONNECTED" : o.st != "joining" ? o.code.length == 6 ? "NOW PRESS JOIN" : "TYPE THE SIX DIGITS THAT THE OTHER PLAYER SEES" : getTimer() - o.since < 9000 ? "LOOKING FOR THE OTHER PLAYER" : "THE OTHER PLAYER IS NOT THERE YET. KEEP THIS OPEN";
   }
   if(ccScreen == "onroom" && !o.here)
   {
      T.code.message = o.st == "waiting" || o.late ? o.code.substr(0,3) + " " + o.code.substr(3) : "--- ---";
      T.line.message = o.st == "waiting" || o.late ? o.why.length ? ccOnWhy(o.why) : "WAITING FOR THE OTHER PLAYER" : "CONNECTING";
   }
   if(ccScreen == "onroom" && o.here)
   {
      ccOnFlag(T.me,o.me);
      ccOnFlag(T.you,o.you);
      T.line.message = lost ? "CONNECTION LOST, TRYING AGAIN" : o.go ? "THE MATCH STARTS" : o.me ? "WAITING FOR THE OTHER PLAYER" : o.host ? "BOTH PRESS READY. YOU CAN STILL CHANGE THE SETTINGS" : "BOTH PRESS READY. THE HOST CHOOSES THE SETTINGS";
      T.ms.message = lost ? "" : "DELAY " + ccNet("rtt") + " MS";
      T.b.message = o.me ? "NOT READY" : "READY";
      T.b._visible = !o.go;
   }
   if(ccScreen == "debrief" && T.again)
   {
      T.b._visible = o.here && !o.go;
      T.b.message = o.me ? "NOT READY" : "PLAY AGAIN";
      T.swap._visible = o.here && !o.go;
      T.pick._visible = o.here && !o.go && o.host;
      T.pick.message = "MAP: " + (o.map + 1) + " OF " + ccMaps.length;
      T.next.message = o.here ? "NEXT: MAP " + (o.map + 1) + ", YOU ARE THE " + (o.side == "good" ? "ASTRONAUTS" : "ALIENS") : "";
      T.line.message = !o.here ? T.why : lost ? "CONNECTION LOST, TRYING AGAIN" : o.go ? "THE MATCH STARTS IN " + o.s : o.me ? "WAITING FOR THE OTHER PLAYER" : o.you ? "THE OTHER PLAYER WANTS TO PLAY AGAIN" : "";
   }
}
function ccOnFlag(t, on)
{
   t.message = on ? "READY" : "NOT READY";
   t.tf.textColor = on ? 0x2A7A00 : 0x8A3A00;
}
// ---- the keypad ----
function ccOnJoin(c)
{
   var o = ccOn;
   var i = 0;
   var a = ["1","2","3","4","5","6","7","8","9","DELETE","0","JOIN"];
   ccOnReset();
   o.host = false;
   // from a link the code comes along
   o.code = c.length == 6 ? c : "";
   ccLayer("onjoin","cc_bg");
   ccPanelArt(133,12,600,328);
   ccText("c20",28,40,"JOIN A MATCH");
   ccOnT = {code:ccOnBig(278,104,"",190),line:ccText("c12w",167,176,"")};
   while(i < 12)
   {
      ccOnPad(414 + i % 3 * 96,46 + Math.floor(i / 3) * 63,a[i]);
      i++;
   }
   ccButton(336,347,"BACK",ccOnScreen);
   if(o.code.length){ ccOnDial(1); }
   ccOnShow();
}
function ccOnPad(x, y, k)
{
   var p = ccL.attachMovie("cc_pad","p" + ccN,ccN++);
   p._x = ccOX + x;
   p._y = y;
   var t = k.length == 1 ? ccOnBig(x + 46,y + 14,k,130) : ccText("c14",x - 154,y + 21,k);
   t.tf.textColor = 0xFFFFFF;
   t.filters = [new flash.filters.GlowFilter(0,1,3,3,10,1)];
   // the fields are much wider than what stands in them, so a plate of its own takes the touch, up to half way to the next key
   var h = ccL.createEmptyMovieClip("h" + ccN,ccN++);
   h.beginFill(0,0);
   h.moveTo(-2,-3); h.lineTo(94,-3); h.lineTo(94,60); h.lineTo(-2,60); h.lineTo(-2,-3);
   h.endFill();
   h._x = ccOX + x;
   h._y = y;
   h.p = p;
   h.k = k;
   h.onPress = function(){ this.p._alpha = 60; };
   h.onReleaseOutside = function(){ this.p._alpha = 100; };
   h.onRelease = function(){ this.p._alpha = 100; ccOnType(this.k); };
}
// a key of the keypad, or of the keyboard
function ccOnType(k)
{
   var o = ccOn;
   var busy = o.st == "joining" || o.st == "open" || o.st == "lost";
   if(k == "DELETE")
   {
      if(busy){ ccOnReset(); }
      o.code = o.code.substr(0,o.code.length - 1);
      o.why = "";
   }
   else if(busy){ return undefined; }
   else if(k == "JOIN"){ if(o.code.length == 6){ ccOnDial(0); } }
   else if(o.code.length < 6){ o.code += k; o.why = ""; }
   panel.sfx.play("INT_cursor_select");
   ccOnShow();
}
// patient: the code came with a link, so it is right, and whoever sent it may still be in the app it was sent with
function ccOnDial(patient)
{
   var o = ccOn;
   o.said = false;
   o.why = "";
   o.st = "joining";
   o.since = getTimer();
   ccNet("join",o.code,patient);
}
// ---- what went wrong ----
function ccOnWhy(d)
{
   if(d == "nocode"){ return "NOBODY IS WAITING UNDER THIS CODE. CHECK THE SIX DIGITS"; }
   if(d == "full"){ return "THIS MATCH ALREADY HAS TWO PLAYERS"; }
   if(d == "offline"){ return "NO INTERNET CONNECTION"; }
   if(d == "services"){ return "THE ONLINE SERVICE DOES NOT ANSWER. TRY AGAIN IN A MINUTE"; }
   if(d == "left"){ return "THE OTHER PLAYER HAS LEFT"; }
   if(d == "rules"){ return "THERE IS A NEWER VERSION OF THE GAME. THE OTHER PLAYER HAS IT ALREADY"; }
   if(d == "late"){ return "THE OTHER PLAYER IS UPDATING"; }
   if(d == "apart"){ return "THE TWO GAMES NO LONGER MATCHED"; }
   if(d == "gave"){ return "YOU HAVE SURRENDERED"; }
   if(d == "beat"){ return "THE OTHER PLAYER HAS SURRENDERED"; }
   return "THE CONNECTION WAS LOST";
}
function ccOnFail(d)
{
   var a = ccOnWhy(d).split(". ");
   var i = 0;
   ccLayer("onfail","cc_bg");
   ccPanelArt(133,12,600,328);
   ccText("c20",183,24,"ONLINE MATCH");
   while(i < a.length){ ccText("c14",233,(a.length > 1 ? 146 : 160) + i * 26,a[i]); i++; }
   ccButton(238,347,d == "rules" ? "UPDATE" : "TRY AGAIN",d == "rules" ? ccOnReload : ccOn.host ? ccOnHost : ccOnJoin);
   ccButton(434,347,"BACK",ccOnScreen);
}
// the page fetches the newest version and comes back under the same code by itself
function ccOnReload()
{
   var c = (ccOn.host ? "h" : "") + ccOn.code;
   ccOnReset();
   ccLayer("onnew","cc_bg");
   ccPanelArt(133,12,600,328);
   ccText("c20",183,24,"ONLINE MATCH");
   ccText("c14",233,146,"LOADING THE NEWEST VERSION");
   ccText("c14",233,172,"THEN " + (ccPC ? "CLICK" : "TAP") + " TO START, AND YOU ARE BACK HERE");
   ccNet("reload",c);
}
// the other player has an older version and fetches this one: wait for it under the same code
function ccOnLate()
{
   var o = ccOn;
   ccOnReset();
   if(o.host)
   {
      ccNet("host",o.code);
      o.why = "late";
      ccOnRoom();
      return undefined;
   }
   ccOnDial(1);
   o.why = "late";
   ccOnShow();
}
// ---- what comes from the page ----
function ccOnCmd(c, a, b)
{
   if(c == "state"){ ccOnState(a,b); }
   if(c == "msg"){ ccOnMsg(a); }
   if(c == "want"){ ccOn.ask = true; }
   if(c == "copied" && ccScreen == "onroom" && !ccOn.here){ ccOnT.b.message = "LINK COPIED"; }
   if(c == "key")
   {
      if(ccScreen != "onjoin"){ return false; }
      ccOnType(a == "del" ? "DELETE" : a == "join" ? "JOIN" : a);
   }
   return true;
}
function ccOnState(s, d)
{
   var o = ccOn;
   o.st = s;
   if(s == "waiting"){ o.code = ccNet("code"); }
   if(s == "open" && !o.said)
   {
      o.said = true;
      ccNet("send",{k:"hello",rules:ccNet("rules"),made:ccNet("made")});
   }
   if(s == "closed")
   {
      if(o.late && d.length){ ccOnLate(); return undefined; }
      o.here = false;
      o.go = 0;
      // closed by this player, or during a match, which sees to it itself
      if(!d.length || o.match){ return undefined; }
      o.why = d;
      if(ccScreen == "onroom" && o.host && (d == "left" || d == "lost"))
      {
         // the room stays open under the same code
         ccOnReset();
         o.why = d;
         panel.sfx.play("INT_optionsremove");
         ccNet("host",o.code);
         ccOnRoom();
         return undefined;
      }
      if(ccScreen == "onroom"){ ccOnFail(d); }
      ccOnT.why = ccOnWhy(d);
   }
   ccOnShow();
}
// ---- what the two games tell each other. The host decides, the guest only says that it is ready ----
function ccOnMsg(m)
{
   var o = ccOn;
   if(m.k == "hello")
   {
      if(String(m.rules) != String(ccNet("rules")))
      {
         // the other one has to hear of it too before the line is cut
         o.bye = getTimer() + 2000;
         var d = Number(m.made) - ccNet("made");
         if(d > 0 || !(d < 0) && String(m.rules) > String(ccNet("rules"))){ ccOnFail("rules"); return undefined; }
         o.late = true;
         o.why = "late";
         ccOnShow();
         return undefined;
      }
      o.here = true;
      o.why = "";
      panel.sfx.play("INT_collect");
      if(o.host)
      {
         ccOnSet();
         ccOnRoom();
      }
   }
   if(m.k == "set" && !o.host)
   {
      var i = Math.floor(Number(m.map));
      o.map = i > 0 && i < ccMaps.length ? i : 0;
      o.side = m.side == "good" ? "evil" : "good";
      o.sup = m.sup == 1;
      o.n = Number(m.n);
      o.me = false;
      o.you = false;
      if(o.match){ return undefined; }
      if(ccScreen == "onjoin"){ ccOnRoom(); }
      else if(ccScreen == "onroom"){ ccOnInfo(); }
   }
   if(m.k == "ready" && m.n == o.n)
   {
      o.you = m.on == 1;
      if(o.you && !o.match){ panel.sfx.play("INT_cursor_select"); }
      ccOnBoth();
   }
   if(m.k == "start" && !o.host && m.n == o.n)
   {
      o.seed = Math.floor(Number(m.seed));
      o.go = getTimer() + 3000;
   }
   // the guest would like the other side
   if(m.k == "again" && o.host){ ccOnToggle("side"); }
   ccOnShow();
}
// the host tells what will be played. Whoever was ready has to look at it again
function ccOnSet()
{
   var o = ccOn;
   o.n++;
   o.me = false;
   o.you = false;
   if(o.here){ ccNet("send",{k:"set",n:o.n,map:o.map,side:o.side,sup:o.sup ? 1 : 0}); }
}
function ccOnReady()
{
   var o = ccOn;
   if(!o.here || o.go){ return undefined; }
   o.me = !o.me;
   ccNet("send",{k:"ready",n:o.n,on:o.me ? 1 : 0});
   ccOnBoth();
   ccOnShow();
}
function ccOnBoth()
{
   var o = ccOn;
   if(!o.host || !o.me || !o.you || o.go || o.match){ return undefined; }
   o.seed = 1 + random(999999);
   ccNet("send",{k:"start",n:o.n,seed:o.seed});
   // the word is on its way for half of the time there and back
   o.go = getTimer() + 3000 + ccNet("rtt") / 2;
}
// ---- every frame ----
function ccOnFrame()
{
   var o = ccOn;
   var t = getTimer();
   if(o.ask && ccMode == "splash")
   {
      o.ask = false;
      var c = ccOnCan() ? ccNet("wanted") : "";
      if(c.length == 6){ ccOnJoin(c); }
      if(c.length == 7){ ccOnHost(c.substr(1)); }
   }
   if(o.bye && t > o.bye)
   {
      o.bye = 0;
      if(o.late){ ccOnLate(); }
      else { ccNet("close"); }
   }
   if(o.go)
   {
      // while the line is down the count stands still
      if(o.st == "lost"){ o.go += t - o.t; }
      var s = Math.ceil((o.go - t) / 1000);
      if(s < 1){ ccOnLaunch(); return undefined; }
      if(s != o.s)
      {
         o.s = s;
         panel.sfx.play("INT_cursor_select");
         if(ccScreen == "onroom"){ ccOnCount(s); }
         ccOnShow();
      }
   }
   else { o.s = 0; }
   if(Math.floor(t / 1000) != Math.floor(o.t / 1000) && (ccScreen == "onroom" || ccScreen == "onjoin")){ ccOnShow(); }
   o.t = t;
}
// 3, 2, 1 over the map
function ccOnCount(s)
{
   ccL.oncount.removeMovieClip();
   var t = ccL.attachMovie("cc_t_c20","oncount",950);
   t._xscale = 500;
   t._yscale = 500;
   t._x = ccOX + 545 - 1250;
   t._y = 112;
   t.message = s;
   t.tf.textColor = 0xFFFFFF;
   t.filters = [new flash.filters.GlowFilter(0,1,5,5,10,1)];
}
// both get here, each with its own side. Nothing is left of the match before
function ccOnLaunch()
{
   var o = ccOn;
   o.go = 0;
   o.me = false;
   o.you = false;
   o.n++;
   o.match = true;
   o.played = o.map;
   ccClose();
   if(panel.game)
   {
      panel.game.destroy();
      delete panel.game;
   }
   panel.sfx.play("INT_collect");
   panel.sfx.play("music_intro_stop");
   ccRollStart({map:o.map,side:o.side,sup:o.sup,seed:o.seed,host:o.host ? 1 : 0});
}
// ---- during a match ----
// a line at the top of the map, "" takes it away
function ccOnNotice(s)
{
   var m = _root.ccOnN;
   if(!s.length){ m.removeMovieClip(); return undefined; }
   if(!m)
   {
      m = _root.attachMovie("cc_t_c14","ccOnN",60);
      m._x = (@VX@ + SCREENX) / 2 - 200;
      m._y = 10;
      m.tf.textColor = 0xFFFFFF;
      m.filters = [new flash.filters.GlowFilter(0,1,3,3,10,1)];
   }
   m.message = s;
}
// the pause menu, but nothing pauses: the match goes on behind it
function ccOnMenu(nm, x, y, w, h)
{
   ccLayer(nm,"cc_dim");
   ccL.bg._alpha = 60;
   ccPanelArt(x,y,w,h);
}
function ccOnPause()
{
   panel.game.level.control.ccCancel();
   TOUCHING = false;
   ccOnMenu("onpause",253,70,360,252);
   ccText("c20",183,88,"ONLINE MATCH");
   ccButton(333,130,"RESUME",ccClose);
   ccButton(333,180,"OPTIONS",ccOnOptions);
   ccButton(333,230,"SURRENDER",ccOnGive);
   ccText("c12",358,286,"THE MATCH GOES ON",0x555555);
}
function ccOnOptions()
{
   // no speed, and no other pictures: loading them would keep the other player waiting
   var a = ["queue","snd","rally",ccPC ? "classic" : "zoom"];
   var i = 0;
   ccOnMenu("onoptions",160,60,546,262);
   ccText("c20",183,78,"OPTIONS");
   while(i < 4){ ccButton(i % 2 ? 460 : 202,116 + Math.floor(i / 2) * 50,ccLabel(a[i]),ccToggle,a[i]); i++; }
   ccSlider(212,254,"MUSIC","mus");
   ccSlider(470,254,"SOUND EFFECTS","sfx");
   ccButton(336,347,"BACK",ccOnPause);
}
function ccOnGive()
{
   ccOnMenu("ongive",253,110,360,172);
   ccText("c20",183,134,"GIVE UP THIS MATCH?");
   ccButton(333,170,"SURRENDER",ccOnGiven);
   ccButton(333,218,"BACK",ccOnPause);
}
function ccOnGiven()
{
   ccClose();
   if(typeof ccRollGive == "function"){ ccRollGive(); }
   else { ccRollEnd("gave"); }
}
// ---- the end of a match ----
// why: "" for the match's own end; "left": the other player is gone, which counts as won; "gave": this one gave up;
// "lost" and "apart" (the two games no longer show the same) count for nobody
function ccRollEnd(why){ if(ccOn.match){ ccOnDebrief(panel.game,why); } }
function ccOnDebrief(g, why)
{
   var L = g.level;
   var o = ccOn;
   var r = ccOnRec();
   if(!why.length){ why = ""; }
   var none = why == "lost" || why == "apart";
   var win = why == "left" || why == "beat" || why != "gave" && !none && L.victory;
   ccRollStop();
   o.match = false;
   if(win){ r.w++; }
   else if(!none){ r.l++; }
   ccSave();
   g.active = false;
   panel.sfx.mute(false);
   Mouse.show();
   ccOnNotice("");
   ccLayer("debrief","cc_bg");
   ccPanelArt(133,12,600,328);
   ccText("c20",183,28,none ? "NO RESULT" : win ? "VICTORY" : "DEFEAT");
   ccText("c14",233,56,why.length ? ccOnWhy(why) : ccTitle(ccMaps[o.played].m).split(":")[0] + ": ONLINE");
   ccEmblem(g.team,238,172,190,win ? 3 : 0);
   var y = 94;
   var rows = [["TIME",ccTime(L.count / 23)],["LOSSES",L.ccLost],["ENEMIES DESTROYED",L.ccKills],["CRYSTALS MINED",Math.round(L.ccMined)],["WON / LOST ONLINE",r.w + " / " + r.l]];
   var i = 0;
   while(i < rows.length)
   {
      ccText("l14",330,y + i * 28,rows[i][0]);
      ccText("r14",450,y + i * 28,rows[i][1]);
      i++;
   }
   ccOnT = {again:true,why:o.st == "closed" && why != "left" && why != "lost" ? ccOnWhy("left") : ""};
   ccOnT.next = ccText("c14",233,242,"",0x555555);
   ccOnT.pick = ccButton(333,260,"",ccOnToggle,"map");
   ccOnT.line = ccText("c14",233,306,"");
   ccOnT.b = ccButton(140,347,"",ccOnReady);
   ccOnT.swap = ccButton(336,347,"SWAP SIDES",ccOnSwap);
   ccButton(532,347,"MENU",ccOnMain);
   ccOnShow();
}
function ccOnSwap()
{
   if(ccOn.host){ ccOnToggle("side"); }
   else { ccNet("send",{k:"again"}); }
}
function ccOnMain()
{
   ccOnReset();
   ccClose();
   panel.gameOver("quit");
}
