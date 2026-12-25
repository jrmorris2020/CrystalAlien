// Standalone build: one-finger gestures read by the SWF itself, for players such as FlashArch.
ccSolo = true; ccZooms = [1,0.75,1.4]; ccZoomNames = ["1X","WIDE","CLOSE"]; ccS = {m:"none"};
function ccSoloDown()
{
   ccS = {m:ccMode == "battle" ? "pend" : "none",t:getTimer(),moved:false};
}
// a touch reports "down" before its new position, so the start point is read on the next event or frame
function ccSoloStart()
{
   var s = ccS;
   if(s.m != "pend"){ return undefined; }
   s.x = _root._xmouse;
   s.lx = s.x;
   s.y = _root._ymouse;
   s.ly = s.y;
   s.m = s.x < @VX@ || panel.game.level.control.ccKey(s.x,s.y).length ? "hud" : "wait";
   if(s.m == "hud"){ ccCmd("down",s.x,s.y); }
}
function ccSoloMove()
{
   if(ccS.m == "pend"){ ccSoloStart(); return undefined; }
   var s = ccS;
   if(s.m == "none"){ return undefined; }
   if(ccMode != "battle"){ ccS = {m:"none"}; return undefined; }
   var x = _root._xmouse;
   var y = _root._ymouse;
   if((x - s.x) * (x - s.x) + (y - s.y) * (y - s.y) > 120){ s.moved = true; }
   if(!s.moved){ return undefined; }
   if(s.m == "wait"){ s.m = "pan"; }
   if(s.m == "pan"){ ccCmd("two",x - s.lx,y - s.ly,1,x,y); }
   if(s.m == "hud" || s.m == "box"){ ccCmd("move",x,y); }
   s.lx = x;
   s.ly = y;
}
function ccSoloUp()
{
   ccSoloStart();
   var s = ccS;
   ccS = {m:"none"};
   if(ccMode != "battle" || s.m == "none"){ return undefined; }
   var x = _root._xmouse;
   var y = _root._ymouse;
   if(s.m == "hud"){ ccCmd("up",x,y); }
   if(s.m == "wait"){ ccCmd("down",s.x,s.y); ccCmd("up",s.x,s.y); }
   if(s.m == "box")
   {
      if(s.moved){ ccCmd("up",x,y); }
      else { ccCmd("cancel"); ccCmd("twotap"); }
   }
}
function ccSoloFrame()
{
   ccSoloStart();
   // a move, too, reports before its new position: without a look at every frame, whatever is dragged stays one step
   // behind the finger, and a building lands somewhere else than it was shown
   ccSoloMove();
   var s = ccS;
   if(s.m == "none" || s.moved || s.held){ return undefined; }
   var d = getTimer() - s.t;
   s.fr = s.fr ? s.fr + 1 : 1;
   if(s.fr < 6){ return undefined; }
   if(s.m == "hud" && d > 480){ s.held = true; ccCmd("hold",s.x,s.y); }
   if(s.m == "wait" && d > 330)
   {
      s.held = true;
      s.m = "box";
      ccCmd("down",s.x,s.y);
      panel.sfx.play("INT_cursor_select");
      var a = panel.game.level.arena;
      var p = a.MC.attachMovie("pulse","pulse",99999997);
      p._x = (s.x - @VX@) / a.ccZ - a.MC._x;
      p._y = s.y / a.ccZ - a.MC._y;
   }
}
