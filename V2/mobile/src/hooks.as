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
   // how long each part of a turn takes, in thousandths of a millisecond
   if(c == "prof")
   {
      var pr = new Array({n:"hud",o:g.hud,f:"handle"},{n:"g.control",o:g.control,f:"handle"},{n:"control",o:L.control,f:"handle"},{n:"cleanup",o:L,f:"cleanup"},{n:"camera",o:L.camera,f:"handle"},{n:"arena",o:L.arena,f:"handle"},{n:"shroud",o:L.arena.shroud,f:"handle"},{n:"shroud.update",o:L.arena.shroud,f:"update"},{n:"radar",o:L.arena.radar,f:"handle"},{n:"wind",o:L.arena,f:"drawWind"},{n:"construction",o:L.construction,f:"handle"});
      var ps = "";
      var pi = 0;
      while(pi < pr.length)
      {
         var pe = pr[pi];
         var pt = getTimer();
         var pn = 0;
         while(getTimer() - pt < 60)
         {
            pe.o[pe.f]();
            pn++;
         }
         ps += pe.n + "=" + Math.round((getTimer() - pt) / pn * 1000) + " ";
         pi++;
      }
      var pf = new Array("draw","engageEnemy");
      pi = 0;
      while(pi < 2)
      {
         pt = getTimer();
         pn = 0;
         while(getTimer() - pt < 60)
         {
            for(var pk in L.units){ L.units[pk][pf[pi]](); }
            pn++;
         }
         ps += "units." + pf[pi] + "=" + Math.round((getTimer() - pt) / pn * 1000) + " ";
         pt = getTimer();
         pn = 0;
         while(getTimer() - pt < 60)
         {
            for(pk in L.buildings){ L.buildings[pk][pf[pi]](); }
            pn++;
         }
         ps += "buildings." + pf[pi] + "=" + Math.round((getTimer() - pt) / pn * 1000) + " ";
         pi++;
      }
      return L.units.length + " units, " + L.buildings.length + " buildings: " + ps;
   }
   // the same turn as Level.handle, with the time of each step added up; only for timing, the order inside a turn differs
   if(c == "steps")
   {
      var T = {ind:0,clean:0,ctl:0,brain:0,orders:0,cam:0,fog:0,radar:0,arena:0,weap:0,uTgt:0,uEng:0,uNav:0,uHal:0,uDraw:0,uBlip:0,blds:0,con:0};
      var tn = a;
      var i = 0;
      var u;
      var t1;
      var t0 = getTimer();
      var tt = t0;
      while(tn > 0 && L.active)
      {
         tn--;
         L.count++;
         L.handleIndicators(); t1 = getTimer(); T.ind += t1 - t0; t0 = t1;
         L.cleanup(); t1 = getTimer(); T.clean += t1 - t0; t0 = t1;
         L.control.handle(); t1 = getTimer(); T.ctl += t1 - t0; t0 = t1;
         if(L.ccB.good){ cbBrainRun(L,L.ccB.good); }
         if(L.ccB.evil){ cbBrainRun(L,L.ccB.evil); }
         t1 = getTimer(); T.brain += t1 - t0; t0 = t1;
         ccRunOrders(L);
         if(L.ccStrikes.length){ ccRunStrikes(L); }
         t1 = getTimer(); T.orders += t1 - t0; t0 = t1;
         L.camera.handle(); t1 = getTimer(); T.cam += t1 - t0; t0 = t1;
         L.arena.shroud.handle(); t1 = getTimer(); T.fog += t1 - t0; t0 = t1;
         L.arena.radar.handle(); t1 = getTimer(); T.radar += t1 - t0; t0 = t1;
         var sh = L.arena.shroud.handle; var rh = L.arena.radar.handle;
         L.arena.shroud.handle = function(){}; L.arena.radar.handle = function(){};
         L.arena.handle(); t1 = getTimer(); T.arena += t1 - t0; t0 = t1;
         L.arena.shroud.handle = sh; L.arena.radar.handle = rh;
         for(i in L.weapons){ L.weapons[i].handle(); }
         t1 = getTimer(); T.weap += t1 - t0; t0 = t1;
         for(i in L.units)
         {
            u = L.units[i];
            u.count++;
            if(u.target && !u.target.active)
            {
               u.target = false;
               if(!u.friend && !u.hal){ u.hal = new UnitHAL(u,"seek"); }
            }
         }
         t1 = getTimer(); T.uTgt += t1 - t0; t0 = t1;
         for(i in L.units){ L.units[i].engageEnemy(); }
         t1 = getTimer(); T.uEng += t1 - t0; t0 = t1;
         for(i in L.units){ L.units[i].nav.handle(); }
         t1 = getTimer(); T.uNav += t1 - t0; t0 = t1;
         for(i in L.units)
         {
            u = L.units[i];
            if(u.active)
            {
               if(u.deploy){ u.doDeploy(); }
               if(u.stats.boomerang && !u.stats.home.active){ u.destroy(); }
               u.ordered = false;
               u.draw();
            }
         }
         t1 = getTimer(); T.uDraw += t1 - t0; t0 = t1;
         for(i in L.units){ L.arena.radar.addBlip(L.units[i]); }
         t1 = getTimer(); T.uBlip += t1 - t0; t0 = t1;
         for(i in L.buildings){ L.buildings[i].handle(); }
         t1 = getTimer(); T.blds += t1 - t0; t0 = t1;
         L.outcome();
         L.construction.handle();
         t1 = getTimer(); T.con += t1 - t0; t0 = t1;
      }
      var so2 = "";
      for(var tk in T){ so2 = tk + "=" + Math.round(T[tk] / (a - tn) * 1000) + " " + so2; }
      return "microseconds a turn, " + L.units.length + " units " + L.buildings.length + " buildings, turn " + L.count + ": all=" + Math.round((getTimer() - tt) / (a - tn) * 1000) + " | " + so2;
   }
   // time and check the route finder: a = how many random routes, b = seed. Returns the time each and a checksum of all routes
   if(c == "paths")
   {
      var fp = L.arena.pathFinder;
      var sd = b;
      var pq = 0;
      var hs = 0;
      var ln = 0;
      var t9 = getTimer();
      var worst = 0;
      while(pq < a)
      {
         sd = sd * 16807 % 2147483647; var ax = 1 + sd % L.arena.cols;
         sd = sd * 16807 % 2147483647; var ay = 1 + sd % L.arena.rows;
         sd = sd * 16807 % 2147483647; var bx = 1 + sd % L.arena.cols;
         sd = sd * 16807 % 2147483647; var by = 1 + sd % L.arena.rows;
         sd = sd * 16807 % 2147483647; var md = sd % 10;
         var t8 = getTimer();
         var r9 = fp.findPath({x:ax,y:ay},{x:bx,y:by},md == 0,true,true,md > 7);
         t8 = getTimer() - t8;
         if(t8 > worst){ worst = t8; }
         var q9 = 0;
         while(q9 < r9.length){ hs = (hs * 31 + r9[q9].x * 64 + r9[q9].y) % 1000000007; q9++; }
         hs = (hs * 31 + (r9 ? r9.length + 1 : 0)) % 1000000007;
         ln += r9 ? r9.length : 0;
         pq++;
      }
      return "routes=" + a + " ms each=" + Math.round((getTimer() - t9) / a * 100) / 100 + " worst=" + worst + " steps=" + ln + " check=" + hs;
   }
   // the slow steps of setting up a skirmish, one by one, in milliseconds
   if(c == "sktime")
   {
      var st0 = getTimer();
      var so3 = "";
      var B = L.ccB[g.oppo];
      var F1 = cbFieldNew(L,B.hx,B.hy);
      so3 += "fieldNew=" + (getTimer() - st0); st0 = getTimer();
      cbFieldRun(L,F1,5000);
      so3 += " fieldRun=" + (getTimer() - st0); st0 = getTimer();
      cbFront(L,B,9);
      so3 += " front=" + (getTimer() - st0); st0 = getTimer();
      ccSkSurvey(L,g.team,{x:B.hx,y:B.hy},7);
      so3 += " survey=" + (getTimer() - st0); st0 = getTimer();
      L.arena.layoutTiles();
      so3 += " layoutTiles=" + (getTimer() - st0); st0 = getTimer();
      var bb = new Building(L,"BA_good",5,5);
      so3 += " building=" + (getTimer() - st0); st0 = getTimer();
      var uu = new Unit(L,"UD_good",null,null,0.5);
      so3 += " miner=" + (getTimer() - st0); st0 = getTimer();
      uu = new Unit(L,"UA_good",null,null,0.5);
      so3 += " trooper=" + (getTimer() - st0); st0 = getTimer();
      cfMapPic(10);
      so3 += " mapPic=" + (getTimer() - st0); st0 = getTimer();
      return so3;
   }
   // switch a function off and on again, to see what it costs
   if(c == "stub")
   {
      var sq = a.split(".");
      var so = panel;
      if(sq[0] == "root"){ sq.shift(); so = _root; }
      while(sq.length > 1){ so = so[sq.shift()]; }
      if(b){ so["cc_" + sq[0]] = so[sq[0]]; so[sq[0]] = function(){}; }
      else { so[sq[0]] = so["cc_" + sq[0]]; }
      return typeof so[sq[0]];
   }
   if(c == "sum"){ return ccHookSum(L); }
   if(c == "dump"){ return ccHookDump(L); }
   if(c == "tree")
   {
      var tq = a.split(".");
      var to = _root;
      while(tq.length > 0){ to = to[tq.shift()]; }
      return ccHookTree(to,b,"");
   }
   if(c == "goto")
   {
      // stops a clip, given by its path below panel, at a frame: to compare pictures of two players
      var gq = a.split(".");
      var go = panel;
      while(gq.length > 0){ go = go[gq.shift()]; }
      go.gotoAndStop(b);
      return go._currentframe;
   }
   // 0 or false the original pictures, 1 or true the upscaled ones, 2 the 16-bit ones
   if(c == "hd"){ ccArtSet(Number(a)); return 1; }
   if(c == "hurt")
   {
      var hq = b ? L.buildings[a] : L.units[a];
      hq.health = hq.stats.maxHealth * 0.2;
      hq.pain({dmg:1});
      return hq.type;
   }
   if(c == "fine"){ return cfFine(a) + " " + ccSet + " " + CC.hd + " " + CC.px; }
   if(c == "win"){ L.win(); return 1; }
   if(c == "lose"){ L.lose(); return 1; }
   if(c == "cash"){ L.cash += a; return 1; }
   if(c == "cam"){ L.camera.focus = {posX:(a - 0.5) * 96,posY:(b - 0.5) * 96}; return 1; }
   if(c == "mk"){ L.units.push(new Unit(L,a,b,d,e == undefined ? 0.5 : e,a.substr(3))); return 1; }
   if(c == "mb"){ L.buildings.push(new Building(L,a,b,d,a.substr(3))); return 1; }
   if(c == "ore")
   {
      var ox = 1;
      var os = "";
      while(ox < L.arena.cols)
      {
         var oy = 1;
         while(oy < L.arena.rows - 1)
         {
            var on = ccXOre(L,L.parent.team,ox,oy);
            if(on > 1){ os += ox + "," + oy + "," + on + " "; }
            oy++;
         }
         ox++;
      }
      return os;
   }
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
function ccHookTree(m, n, p)
{
   var s = "";
   for(var k in m)
   {
      var q = m[k];
      if(typeof q == "movieclip" && q._parent == m)
      {
         s += p + k + "[" + q._currentframe + "/" + q._totalframes + (q.ccW ? " W" : "") + (q._visible ? "" : " hidden") + "] ";
         if(n > 0){ s += ccHookTree(q,n - 1,p + k + "."); }
      }
   }
   return s;
}
function ccHookDump(L)
{
   var o = "";
   var i = 0;
   var u;
   while(i < L.units.length)
   {
      u = L.units[i];
      o += u.type + (u.friend ? "+" : "-") + u.ccId + " " + Math.round(u.posX * 100) / 100 + "," + Math.round(u.posY * 100) / 100 + " h" + u.health + " c" + u.count + " t" + (u.target ? u.target.type + u.target.ccId : "-") + " p" + (u.nav && u.nav.path ? u.nav.path.length : "-") + "|";
      i++;
   }
   i = 0;
   while(i < L.weapons.length)
   {
      u = L.weapons[i];
      o += "W" + u.type + " " + Math.round(u.posX * 100) / 100 + "," + Math.round(u.posY * 100) / 100 + "|";
      i++;
   }
   i = 0;
   while(i < L.buildings.length)
   {
      u = L.buildings[i];
      o += u.type + " h" + u.health + "|";
      i++;
   }
   var y = L.ccB.good ? L.ccB.good.yard : L.ccB.evil.yard;
   o += "$" + L.cash + "/" + L.cashOppo + "|" + y.b + " " + y.bp + "|" + y.u + " " + y.up + "|" + L.parent.powerLow + "|" + ccLowPower(L,"good") + "|" + ccLowPower(L,"evil") + "|";
   return o + "seed" + ccSeed;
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
