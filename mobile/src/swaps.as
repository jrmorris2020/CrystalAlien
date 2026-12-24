//@ arena.handle
   this.handle = function()
   {
      this.count++;
      if(this.count > 90)
      {
         this.count = 1;
      }
      this.shroud.handle();
      this.radar.handle();
      this.posX = - this.parent.camera.posX + this.viewWidth2;
      this.posY = - this.parent.camera.posY / 2 + this.viewHeight2;
      var x = this.ccX;
      var y = this.ccY;
      if(!x && !y)
      {
         x = this.posX;
         y = this.posY;
      }
      x = Math.round(0.75 * x + 0.25 * this.posX);
      y = Math.round(0.75 * y + 0.25 * this.posY);
      if(x != this.ccX || y != this.ccY || this.count < 3)
      {
         this.ccX = x;
         this.ccY = y;
         this.MC._x = x;
         this.MC._y = y;
         this.ccG.look();
      }
      // crystals grow; their picture changes at a quarter, a half and three quarters
      var l = this.baitList;
      var g = this.baitGrow;
      var i = l.length - 1;
      while(i > -1)
      {
         var t = l[i];
         var c = this.baits[t.x];
         var v = c[t.y];
         if(v < 100)
         {
            c[t.y] = v + g;
         }
         var f = v > 75 ? 1 : v > 50 ? 2 : v > 25 ? 3 : 4;
         if(f != t.ccF)
         {
            t.ccF = f;
            this.ccG.cell(t);
         }
         i--;
      }
      // the dust drifts with one still picture that slides along, instead of a new one every turn
      var w = this.windMC;
      w._x = - this.count * 4;
      w._y = this.count * 2;
      if(random(5) == 1 && w._alpha < 200)
      {
         w._alpha += 25;
      }
      else
      {
         w._alpha *= 0.95;
      }
   };
   this.ccWind = function()
   {
      var m = new flash.geom.Matrix();
      m.rotate(-0.463);
      var w = this.windMC;
      w.clear();
      w.beginBitmapFill(this.windBitmap,m);
      w.moveTo(0,-180);
      w.lineTo(this.width + 360,-180);
      w.lineTo(this.width + 360,this.height);
      w.lineTo(0,this.height);
      w.lineTo(0,-180);
      w.endFill();
   };
//@ arena.tiles
   // the original took the map apart letter by letter from the front, which got slower with every letter:
   // two seconds on the largest maps. This reads the same letters in the same order.
   this.layoutTiles = function()
   {
      var D = this.parent.parent.data;
      var m = D["map" + ccMapOf(this.parent.level)];
      var F = this.parent.fractomiser;
      var cols = cfCode(m[0]);
      var rows = cfCode(m[1]);
      var n = 2;
      var x = 0;
      var y = 0;
      this.cols = cols;
      this.rows = rows;
      this.tileHandles = new Object();
      this.baitList = new Array();
      this.tiles = new Array();
      this.baits = new Array();
      this.useds = new Array();
      this.ccG = new CfGround(this);
      while(x <= cols)
      {
         this.tiles[x] = new Array();
         this.baits[x] = new Array();
         x++;
      }
      while(y <= rows + 1)
      {
         x = 0;
         while(x <= cols + 1)
         {
            var rich = F.spit(0.25,1);
            if(x && y && x <= cols && y <= rows)
            {
               var id = cfCode(m[n]);
               var t = new Tile(this,id,(x - 1) * 96,(y - 1) * 96,x,y);
               n++;
               this.tileHandles["_" + x + "_" + y] = t;
               this.tiles[x][y] = id ? D.tileDatumA[id] : false;
               this.baits[x][y] = id && D.tileDatumB[id] ? 100 * rich : 0;
               if(id && D.tileDatumB[id]){ this.baitList.push(t); }
            }
            else if(x <= cols)
            {
               this.tiles[x][y] = true;
               this.baits[x][y] = 0;
            }
            x++;
         }
         y++;
      }
      this.width = cols * 96;
      this.height = rows * 48;
      this.pathFinder = new PathFinder(this,this.tiles,this.baits);
      this.radar = new Radar(this);
      this.shroud = new Shroud(this);
      this.ccWind();
   };
//@ arena.snow
   this.doSnow = function()
   {
      this.ccSnow = true;
      this.ccG.src = cfPic("cc_snow");
      var c = new Color(this.terrainMC);
      c.setTransform({ra:110,rb:52,ga:150,gb:82,ba:180,bb:98,aa:100,ab:0});
      this.windBitmap = flash.display.BitmapData.loadBitmap("snow");
      this.ccWind();
   };
//@ unit.draw
   this.draw = function()
   {
      var a = this.parent.arena;
      var s = this.stats;
      var m = this.MC;
      var p = this.MCsprite;
      var x = Math.round(this.posX);
      var y = Math.round(this.posY / 2);
      var up = 0;
      var see = x + a.ccX > -160 && y + a.ccY > -60 && x + a.ccX < a.viewWidth + 160 && y + a.ccY < a.viewHeight + 240;
      if(see != this.ccSee)
      {
         this.ccSee = see;
         m._visible = see;
      }
      if(see)
      {
         if(s.altitude > 0)
         {
            up = s.altitude + 5 * Math.sin(this.count / (100 / s.vibrate));
            x += Math.cos(this.count / s.vibrate) * 6;
            y += Math.cos(this.count / s.vibrate * 0.8) * 3;
            var e = p.unit.beam;
            if(random(5) == 1 && e._alpha < 100)
            {
               e._alpha += 25;
            }
            else
            {
               e._alpha *= 0.95;
            }
            e._yscale = up;
         }
         else
         {
            up = random(s.vibrate) / 10;
            if(this.nav.progress)
            {
               up += s.speed * random(s.vibrate) / 40;
            }
         }
         if(x != this.ccMx)
         {
            this.ccMx = x;
            m._x = x;
         }
         if(y != this.ccMy)
         {
            this.ccMy = y;
            m._y = y;
         }
         var k = p.unit.sparks;
         if(k._visible)
         {
            k._alpha = random(100);
         }
         var b = this.nav.bank;
         if(b != this.ccBk)
         {
            this.ccBk = b;
            this.ccFr = 0;
            p.unit.gotoAndStop(b);
         }
         var f = Math.round(this.angle * 16) + 1;
         if(f != this.ccFr)
         {
            this.ccFr = f;
            p.unit.bank.gotoAndStop(f);
            this.ccHh = p.unit.bank._height / 2;
            if(s.transformer)
            {
               f += b == "landing" ? 16 : b == "ground" ? 32 : 0;
            }
            p.shadow.gotoAndStop(f);
         }
         p.unit._y = - this.ccHh - up;
         if(this.posX != this.ccPx || this.posY != this.ccPy || s.altitude != this.ccPa)
         {
            this.ccPx = this.posX;
            this.ccPy = this.posY;
            this.ccPa = s.altitude;
            m.swapDepths(a.getZ(this));
         }
         var fl = this.pulse ? 1 : 0;
         if(fl)
         {
            p.pulse._y = - up - s.size2;
         }
         if(fl != this.ccPu)
         {
            this.ccPu = fl;
            p.pulse._visible = fl == 1;
         }
         var hv = this.selected ? 100 : this.parent.control.activeTarget == this ? 50 : 0;
         if(hv != this.ccHv)
         {
            this.ccHv = hv;
            p.health._visible = hv > 0;
            p.health._alpha = hv;
            p.squad._visible = hv == 100;
         }
         if(hv)
         {
            var hy = - Math.round(s.altitude + s.size2 + 20);
            if(hy != this.ccHy)
            {
               this.ccHy = hy;
               p.health._y = hy;
               p.squad._y = hy;
            }
            if(this.healthPerc != this.ccHp)
            {
               this.ccHp = this.healthPerc;
               p.health.gotoAndStop(this.healthPerc);
            }
            if(this.squadNumber != this.ccSq)
            {
               this.ccSq = this.squadNumber;
               p.squad.squad = this.squadNumber;
            }
         }
         fl = this.hilite ? 1 : 0;
         if(fl != this.ccHl)
         {
            this.ccHl = fl;
            this.color.setTransform(fl ? hiliteColorTransform : resetColorTransform);
         }
      }
      this.pulse = false;
      this.hilite = false;
      if(this.selected && (this.target || this.nav.path.length > 1))
      {
         if(this.target)
         {
            cfLine(this.parent.control,x,y - up,this.target.posX,this.target.posY / 2 - this.target.stats.altitude);
         }
         else
         {
            var q = this.nav.npath ? this.nav.npath : this.nav.path;
            q = q[q.length - 1];
            cfLine(this.parent.control,x,y - up,(q.x - 1 + this.nav.offsetX) * 96,(q.y - 1 + this.nav.offsetY) * 48);
         }
      }
   };
//@ building.draw
   this.draw = function()
   {
      var a = this.parent.arena;
      var s = this.stats;
      var p = this.MCsprite;
      if(s.weapon && s.rotatable)
      {
         var f = Math.round(this.angle * 16) + 1;
         if(f != this.ccFr)
         {
            this.ccFr = f;
            p.building.gotoAndStop(f);
            p.shadow.gotoAndStop(f);
         }
         if(!(this.count % 4) && this.blink && (this.friend && !this.parent.powerOff || !this.friend && !this.parent.powerOffOppo))
         {
            this.angle += sgn(Math.sin(this.count / 100)) * 0.0625;
            if(this.angle >= 1)
            {
               this.angle -= 1;
            }
            if(this.angle < 0)
            {
               this.angle += 1;
            }
         }
      }
      var see = cfNear(a,this.posX,this.posY / 2,280);
      if(see != this.ccSee)
      {
         this.ccSee = see;
         this.MC._visible = see;
      }
      if(see)
      {
         var hv = this.selected ? 100 : this.parent.control.activeTarget == this ? 50 : 0;
         if(hv != this.ccHv)
         {
            this.ccHv = hv;
            p.health._visible = hv > 0;
            p.title._visible = hv > 0;
            p.health._alpha = hv;
            p.title._alpha = hv;
         }
         if(hv && this.healthPerc != this.ccHp)
         {
            this.ccHp = this.healthPerc;
            p.health.gotoAndStop(this.healthPerc);
         }
         var fl = this.repairing ? 1 : 0;
         if(fl != this.ccRp)
         {
            this.ccRp = fl;
            p.repairing._visible = fl == 1;
         }
         fl = this.hilite ? 1 : 0;
         if(fl != this.ccHl)
         {
            this.ccHl = fl;
            this.color.setTransform(fl ? hiliteColorTransform : resetColorTransform);
         }
         fl = this.pulse ? 1 : 0;
         if(fl != this.ccPu)
         {
            this.ccPu = fl;
            p.pulse._y = - s.size2;
            p.pulse._visible = fl == 1;
         }
      }
      this.hilite = false;
      this.pulse = false;
   };
//@ construction.icons
      this.overOption = false;
      var any = false;
      var over = @HOVER@;
      var l = this.ccAct;
      var i = l.length - 1;
      while(i > -1)
      {
         var o = l[i];
         var m = o.MC;
         i--;
         o.checkMax(o.total);
         var n = this.ccPending(o);
         if(n > 1)
         {
            if(!m.ccn)
            {
               var q = m.attachMovie("cc_t_num","ccn",50);
               q._x = 2;
               q._y = 1;
               q.filters = [new flash.filters.GlowFilter(0,1,3,3,10,1)];
               o.ccN = 0;
            }
            if(n != o.ccN)
            {
               o.ccN = n;
               m.ccn.message = "X" + n;
            }
         }
         else if(m.ccn)
         {
            m.ccn.removeMovieClip();
         }
         var busy = !CC.queue && (o.isBuilding ? this.constructingBuilding && this.constructingBuilding != o : this.constructingUnit && this.constructingUnit != o);
         var al = o.disabled || busy ? 50 : 100;
         if(al != o.ccA)
         {
            o.ccA = al;
            m._alpha = al;
         }
         var gl = false;
         if(over)
         {
            var w = @AT@;
            m.globalToLocal(w);
            if(w.x > 0 && w.x <= this.mugshotWidth && w.y > 0 && w.y <= this.mugshotHeight)
            {
               any = true;
               var t = "$" + o.cost;
               if(o.progress)
               {
                  var pc = Math.ceil(100 * o.progress / o.constructionTime);
                  if(pc >= 100)
                  {
                     t = dialogue("int_construction_complete");
                  }
                  else if(!this.sufficientFunds)
                  {
                     t = dialogue("int_construction_insufficient");
                  }
                  else
                  {
                     t = (pc < 10 ? "0" : "") + pc + dialogue("int_construction_progress");
                  }
               }
               if(o.disabled)
               {
                  t = dialogue("int_construction_max");
               }
               else
               {
                  this.overOption = o;
                  gl = al == 100;
               }
               this.parent.arena.radar.showStats(o.title,t);
            }
         }
         if(gl != o.ccGl)
         {
            o.ccGl = gl;
            m.filters = gl ? [this.glowFilter] : [];
         }
      }
      this.parent.arena.radar.stats._visible = any;
   };
//@ level.cleanup
   this.cleanup = function()
   {
      var sc = this.construction.shortcuts;
      this.construction.resetTotals();
      this.arena.ccU = false;
      this.weapons = cfAlive(this.weapons);
      this.units = cfAlive(this.units);
      this.buildings = cfAlive(this.buildings);
      var fr = 0;
      var en = 0;
      var fut = 0;
      var thr = 0;
      var l = this.units;
      var i = l.length - 1;
      var o;
      var s;
      while(i > -1)
      {
         o = l[i];
         s = o.stats;
         i--;
         if(o.friend)
         {
            sc[o.type].total++;
            fr++;
            if(s.weapon || s.repair){ fut++; }
         }
         else
         {
            en++;
            if(s.weapon || s.repair){ thr++; }
         }
      }
      var ch = 50;
      var dr = 0;
      var cho = this.ccEven ? 50 : 0;
      var dro = 0;
      var _loc8_ = false;
      var _loc7_ = false;
      l = this.buildings;
      i = 0;
      while(i < l.length)
      {
         o = l[i];
         s = o.stats;
         i++;
         var w = s.power;
         if(o.friend)
         {
            sc[o.type].total++;
            fut++;
            _loc8_ = _loc8_ || s.isRadar;
            _loc7_ = _loc7_ || s.isSatellite;
            if(w > 0){ ch += w * (o.healthPerc / 100); }
            if(w < 0){ dr += - w; }
         }
         else
         {
            if(s.isThreat){ thr++; }
            if(w > 0){ cho += w * (o.healthPerc / 100); }
            if(w < 0){ dro += - w; }
         }
      }
      this.friends = fr;
      this.enemies = en;
      this.outcomeFutures = fut;
      this.outcomeThreats = thr;
      this.powerCharge = ch;
      this.powerDrain = dr;
      this.powerChargeOppo = cho;
      this.powerDrainOppo = dro;
//@ hud.draw
   this.draw = function()
   {
      var L = this.parent.level;
      if(CHEATMODE)
      {
         this.MC.readout = L.count + ": " + VERSION + ": " + this.parent.fps + " FPS";
      }
      if(this.displayCash != this.ccCash)
      {
         this.ccCash = this.displayCash;
         this.MC.cash = "$" + this.displayCash;
      }
      var t = L.training ? 1 : 0;
      if(t != this.ccTr)
      {
         this.ccTr = t;
         this.MC.training._visible = t == 1;
      }
      // the line of help at the top of the map
      var w = "";
      var am = L.control.advancedCursorState;
      if(am)
      {
         w = dialogue("int_cc_" + am);
      }
      else if(L.construction.buildingSite)
      {
         w = dialogue("int_buildingsite_deselect").toUpperCase();
      }
      else if(L.control.selected.length && (L.level < 3 || L.level == 11 || L.level == 12))
      {
         w = dialogue("int_deselect").toUpperCase();
      }
      if(w != this.ccWord)
      {
         this.ccWord = w;
         this.MC.deselect = w;
      }
   };
//@ hud.power
   this.doPower = function()
   {
      var L = this.parent.level;
      var k = L.powerCharge + "," + L.powerDrain + "," + L.powerLow;
      if(k == this.ccPw)
      {
         return undefined;
      }
      this.ccPw = k;
      var s = min(0.2,90 / max(L.powerCharge,L.powerDrain));
      var p = this.MC.power;
      p.red._yscale = L.powerLow ? L.powerDrain * s : 0;
      p.yellow._yscale = L.powerLow ? 0 : L.powerDrain * s;
      p.green._yscale = L.powerCharge * s;
   };
