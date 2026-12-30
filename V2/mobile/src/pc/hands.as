// ---- the desktop's side of cc.as: what comes from the mouse, the keys and the window, and the screens that only a desktop has ----
ccEvents = new Array(); // presses and releases in a battle, each with its place, until the control's next turn
ccOut = false;          // the mouse has left the window, and which way
ccFullOn = false;
function ccEvent(k){ if(ccMode == "battle"){ ccEvents.push({k:k,x:_root._xmouse,y:_root._ymouse}); } }
function ccHandsFrame(m)
{
   // a press on a menu is none on the map behind it
   if(m != ccMode){ ccEvents = new Array(); }
   if(m == "splash"){ ccCaret(); }
}
// commands from the page (V2/pc/main.js), beside those of cc.as
function ccHandsCmd(c, a, b)
{
   if(c == "key"){ return ccKeyDown(a,b); }
   if(c == "right"){ ccEvent("right"); return true; }
   if(c == "wheel"){ if(ccMode == "battle"){ panel.game.level.control.ccWheel(a); } return true; }
   // the mouse left the window, and which way; without a way (another window took over) the map stands still
   if(c == "out"){ ccOut = {n:a || b ? 0 : 99,x:a,y:b}; return true; }
   if(c == "full")
   {
      ccFullOn = a ? true : false;
      if(ccScreen == "options"){ ccOptions(); }
      return true;
   }
   return false;
}
// one press of a key: its number, and the letter if it writes one. True when the game had a use for it
function ccKeyDown(k, ch)
{
   if(ccMode == "splash"){ return ccType(k,ch); }
   if(ccMode == "battle" && k != 27 && k != 70 && k != 80){ panel.game.level.control.ccKeyDown(k); return true; }
   if(k == 70){ ccFull(); return true; }
   if(ccScreen == "pause" || ccMode == "battle")
   {
      if(k != 27 && k != 80){ return false; }
      if(ccScreen == "pause"){ panel.game.hud.pressResume(); }
      else if(k == 80 || !panel.game.level.control.ccEsc()){ ccPause(); }
      return true;
   }
   if(k == 27 && ccBackB.fn)
   {
      // back, as the button at the foot of the screen does it
      panel.sfx.play("INT_cursor_select");
      ccBackB.fn(ccBackB.arg,ccBackB);
      return true;
   }
   return false;
}
function ccFull(){ flash.external.ExternalInterface.call("ccFull"); }
// ---- the box for access codes on the title: it takes what is typed, as the original did. Enter is the arrow beside it ----
function ccType(k, ch)
{
   var c = panel.MC.splash.bottom.code;
   var s = c.code.length ? String(c.code) : "";
   if(k == 8){ s = s.substr(0,s.length - 1); }
   else if(ch.length == 1 && ch != " " && s.length < 14){ s += ch; }
   else { return false; }
   c.code = s;
   ccCaretN = 0;
   return true;
}
ccCaretN = 0;
function ccCaret()
{
   var c = panel.MC.splash.bottom.code;
   var f = c.codeentry;
   if(!f){ return undefined; }
   var m = c.ccc;
   if(!m)
   {
      m = c.createEmptyMovieClip("ccc",90);
      m.beginFill(65280,100);
      m.moveTo(0,0);
      m.lineTo(1.5,0);
      m.lineTo(1.5,15);
      m.lineTo(0,15);
      m.lineTo(0,0);
      m.endFill();
   }
   m._x = f._x + f._width / 2 + (c.code.length ? f.textWidth / 2 + 1 : 0);
   m._y = f._y + 1;
   m._visible = f._visible && ccCaretN % 24 < 12;
   ccCaretN++;
}
// ---- the list of controls: first what the mouse does, in one of two ways, then all that is the same in both ----
ccHelpM = [["LEFT CLICK","SELECT A UNIT OR BUILDING"],["CLICK GROUND","DESELECT EVERYTHING"],["RIGHT CLICK","MOVE, ATTACK, RALLY, CANCEL"],["DOUBLE CLICK","ALL OF THAT TYPE"]];
ccHelpC = [["LEFT CLICK","SELECT, MOVE, ATTACK, RALLY"],["RIGHT CLICK","DESELECT EVERYTHING"],["DOUBLE CLICK","A UNIT: ALL OF THAT TYPE"],["","THE GROUND: DESELECT"]];
ccHelp = [["DRAG","SELECT A GROUP"],["SHIFT","ADD TO A SELECTION"],["SPACE OR ESC","DESELECT OR CANCEL"],["SCREEN EDGE","SCROLL. ALSO THE ARROWS"],["WHEEL, + AND -","ZOOM, OR SCROLL THE ICONS"],["ICON","RIGHT CLICK TAKES IT BACK"],["DELETE","BUILDING IN HAND: REFUND"],
   ["A","FIGHTERS IN VIEW. TWICE: ALL"],["T","TROOPS ON FOOT"],["D","UNLOAD, OR SET A TRAP"],["Q + NUMBER","SET A SQUAD"],["NUMBER","SELECT IT. TWICE: GO THERE"],["H","GO TO YOUR BASE"],["M","NEXT IDLE MINER"],["S","SELL A BUILDING"],["R","REPAIR A BUILDING"],["F","FULL SCREEN"],["P","PAUSE"]];
function ccControls()
{
   ccLayer("controls","cc_bg");
   ccPanelArt(87,12,692,328);
   ccText("c20",183,24,"CONTROLS");
   var a = (CC.classic ? ccHelpC : ccHelpM).concat(ccHelp);
   var i = 0;
   while(i < a.length)
   {
      var x = i < 11 ? 100 : 436;
      var y = 56 + i % 11 * 25;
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
// how to let go of a selection is said in the training missions, and elsewhere until the player has done it three times
function ccTip(L){ return L.level < 3 || L.level == 11 || L.level == 12 || !(CC.tip > 2); }
