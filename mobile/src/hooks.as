// Test builds only (build.py <file name>): lets the test scripts drive and inspect a match. Never in a release.
function ccHook(c, a, b, d, e, f)
{
   var g = panel.game;
   var L = g.level;
   if(c == "sk")
   {
      ccSk.side = a;
      ccSk.map = b;
      ccSk.lv = d;
      ccSk.both = e != undefined;
      ccSk.lv2 = e;
      ccNextSeed = f;
      ccClose();
      panel.sfx.play("music_intro_stop");
      panel.level = 40 + b;
      panel.startGame(a);
      return 1;
   }
   if(c == "mis")
   {
      CC.diff = b;
      ccPlay(a);
      return 1;
   }
   if(c == "skip")
   {
      ccNextSeed = a;
      panel.doEndMovie("skip");
      g.active = false;
      return 1;
   }
   if(c == "freeze"){ g.active = !a; return g.active; }
   if(c == "ticks")
   {
      var n = a;
      var t0 = getTimer();
      while(n > 0 && L.active)
      {
         L.handle();
         n--;
      }
      return ccHookSum(L) + " ms=" + (getTimer() - t0);
   }
   if(c == "sum"){ return ccHookSum(L); }
   if(c == "win"){ L.win(); return 1; }
   if(c == "lose"){ L.lose(); return 1; }
   if(c == "cash"){ L.cash += a; return 1; }
   if(c == "speed"){ L.construction.speed = a; return 1; }
   if(c == "rate"){ ccSpeeds[0] = a; return 1; }
   if(c == "clear"){ L.arena.shroud.clear(); return 1; }
   if(c == "get" || c == "set")
   {
      // a path below panel, such as game.level.cash, or below the main timeline, such as root.ccMode
      var q = a.split(".");
      var o = panel;
      if(q[0] == "root")
      {
         q.shift();
         o = _root;
      }
      while(q.length > (c == "set" ? 1 : 0)){ o = o[q.shift()]; }
      if(c == "get"){ return String(o); }
      o[q[0]] = b;
      return 1;
   }
}
function ccHookSum(L)
{
   var x = 0;
   var h = 0;
   var i = 0;
   while(i < L.units.length)
   {
      x += L.units[i].posX * 3 + L.units[i].posY;
      h += L.units[i].health;
      i++;
   }
   i = 0;
   while(i < L.buildings.length)
   {
      h += L.buildings[i].health;
      i++;
   }
   return L.count + " seed=" + ccSeed + " cash=" + Math.round(L.cash) + "/" + Math.round(L.cashOppo) + " n=" + L.units.length + "/" + L.buildings.length + "/" + L.weapons.length + " x=" + Math.round(x) + " h=" + Math.round(h);
}
