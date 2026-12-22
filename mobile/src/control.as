   this.doConfirmedPress = function()
   {
      if(this.selected.length && !this.selected[0].isUnit)
      {
         this.resetSelected();
         return undefined;
      }
      if(this.selected.length && !Key.isDown(16))
      {
         var p = this.parent.arena.MC.attachMovie("pulse","pulse",99999997);
         p._x = this.pressX;
         p._y = this.pressY / 2;
         ccSend(this.parent,"move",this.selected,false,this.pressX,this.pressY);
         this.parent.parent.sfx.play("INT_cursor_move");
      }
   };
   // the original's click rules, with each command sent as an order
   this.doRelease = function()
   {
      var L = this.parent;
      var t = this.activeTarget;
      var s = this.cursorState;
      if(this.dblClickCount)
      {
         this.doDblClick();
      }
      else if(this.isDragging)
      {
         this.doDragRelease();
         this.dblClickCount = 0;
      }
      else
      {
         if(t)
         {
            this.singleClick = false;
            if(s == "select" || s == "standard" && t.friend)
            {
               if(!Key.isDown(16))
               {
                  this.resetSelected();
               }
               if(t.isBuilding)
               {
                  this.resetSelected();
                  this.selected = new Array(t);
               }
               if(!t.isBuilding && this.selected[0].isBuilding)
               {
                  this.resetSelected();
               }
               t.selected = !t.selected;
               L.parent.sfx.play("INT_cursor_select");
            }
            if(s == "target")
            {
               t.hilite = true;
               ccSend(L,"attack",this.selected,t,0,0);
               L.parent.sfx.play("INT_cursor_target");
            }
            if(s == "repair")
            {
               if(this.advancedCursorState == "repair")
               {
                  L.parent.sfx.play("INT_cursor_select");
                  ccSend(L,"repair",[],t,0,0);
               }
               t.hilite = true;
               ccSend(L,"use",this.selected,t,0,0);
            }
            if(s == "sell")
            {
               L.parent.sfx.play("INT_cursor_select");
               t.hilite = true;
               ccSend(L,"sell",[],t,0,0);
            }
            if(s == "deploy")
            {
               ccSend(L,"deploy",[],t,0,0);
            }
            if(s == "infiltrate")
            {
               if(t.friend && !t.stats.carrier)
               {
                  ccSend(L,"home",this.selected,false,0,0);
               }
               else
               {
                  ccSend(L,"use",this.selected,t,0,0);
               }
               t.hilite = true;
               L.parent.sfx.play("INT_cursor_target");
            }
         }
         this.dblClickCount = this.sensitivity;
      }
      this.mouseDownCount = 0;
   };
   this.ccPos = function()
   {
      var a = this.parent.arena;
      this.posX = Math.round((limit(PX,@VX@ + 1,866) - @VX@) / a.ccZ - a.MC._x);
      this.posY = Math.round(limit(PY - (this.parent.construction.buildingSite ? 40 : 0),1,400) / a.ccZ - a.MC._y) * 2;
      this.tilePos = a.translatePos(this.posX,this.posY);
   };
   this.ccOption = function(x, y)
   {
      var c = this.parent.construction;
      if(!c.MC.hitTest(x,y,true))
      {
         return false;
      }
      for(var i in c.options)
      {
         var o = c.options[i];
         if(o.active)
         {
            var p = {x:x,y:y};
            o.MC.globalToLocal(p);
            if(p.x >= -4 && p.x <= c.mugshotWidth + 4 && p.y > 0 && p.y <= c.mugshotHeight)
            {
               return o;
            }
         }
      }
      return false;
   };
   this.ccDown = function(x, y)
   {
      var lx = (x - 46) / @S@;
      var ly = y / @S@;
      ccG = {m:"map",x:x,y:y,ly:y};
      if(x < @VX@)
      {
         ccG.m = "hud";
         if(ly > 32 && ly < 168)
         {
            ccG.m = this.parent.arena.radar.ccJump(lx,ly) ? "radar" : "hud";
         }
         else if(ly >= 208)
         {
            ccG.m = "col";
            ccG.o = this.ccOption(x,y);
            ccG.col = lx < 61 ? "Buildings" : "Units";
         }
         return undefined;
      }
      this.ccPos();
      this.pressX = this.posX;
      this.pressY = this.posY;
   };
   this.ccMove = function(x, y)
   {
      var g = ccG;
      var dx = x - g.x;
      var dy = y - g.y;
      if(g.m == "radar")
      {
         this.parent.arena.radar.ccJump((x - 46) / @S@,y / @S@);
      }
      if(g.m == "map" && !this.isDragging && !this.advancedCursorState && dx * dx + dy * dy > 200)
      {
         this.parent.parent.sfx.play("INT_cursor_drag");
         this.isDragging = true;
         this.ccPos();
         this.doDrag(true);
      }
      if(g.m == "col")
      {
         if(!g.sc && dx > 18 && g.o && g.o == this.parent.construction.constructingBuilding && this.parent.construction.ccLift())
         {
            ccG.m = "place";
            return undefined;
         }
         if(!g.sc && Math.abs(dy) > 9)
         {
            g.sc = true;
         }
         if(g.sc)
         {
            this.parent.construction["scroll" + g.col] += (y - g.ly) / (30 * @S@);
            g.ly = y;
         }
      }
   };
   this.ccUp = function(x, y)
   {
      var g = ccG;
      var c = this.parent.construction;
      ccG = {m:"none"};
      this.ccPos();
      if(g.m == "place")
      {
         c.buildingSite.handle();
         if(x > @VX@ && c.buildingSite.breakGround())
         {
            delete c.buildingSite;
         }
         else
         {
            c.buildingSite.destroy();
            delete c.buildingSite;
         }
         return undefined;
      }
      if(g.m == "col")
      {
         if(g.sc)
         {
         }
         else if(g.o && !g.held)
         {
            if(g.o.disabled)
            {
               this.parent.parent.sfx.play("INT_invalid");
            }
            else
            {
               c.ccPress(g.o);
            }
         }
         return undefined;
      }
      if(g.m == "hud")
      {
         this.ccHud((x - 46) / @S@,y / @S@);
         return undefined;
      }
      if(g.m == "map")
      {
         if(this.isDragging)
         {
            this.doDragRelease();
         }
         else
         {
            this.ccTap();
         }
      }
   };
   this.ccHold = function(x, y)
   {
      if(ccG.m == "col" && ccG.o && !ccG.sc)
      {
         ccG.held = true;
         this.parent.construction.ccUnqueue(ccG.o);
      }
   };
   this.ccCancel = function()
   {
      if(this.isDragging)
      {
         this.isDragging = false;
         this.dragMC._visible = false;
      }
      if(this.parent.construction.buildingSite)
      {
         this.parent.construction.buildingSite.destroy();
         delete this.parent.construction.buildingSite;
      }
      ccG = {m:"none"};
   };
   this.ccHud = function(lx, y)
   {
      if(y <= 32)
      {
         if(lx < 32)
         {
            ccPause();
            return undefined;
         }
         if(lx > 78 && !this.parent.training)
         {
            var s = lx < 110 ? "sell" : "repair";
            var same = this.advancedCursorState == s;
            this.resetSelected();
            if(!same)
            {
               this.advancedCursorState = s;
            }
            this.parent.parent.sfx.play("INT_cursor_select");
            return undefined;
         }
         this.ccMiner();
      }
      if(y >= 168 && y < 208)
      {
         this.parent.construction.ccArrow(lx < 61 ? "buildings" : "units",y < 189 ? 1 : -1);
      }
   };
   this.ccMiner = function()
   {
      var u = this.parent.units;
      var i = 0;
      while(i < u.length)
      {
         if(u[i].active && u[i].friend && u[i].stats.miner && !u[i].nav.feeding && !u[i].nav.headingHome && u[i].nav.path.length <= 1 && !u[i].nav.npath)
         {
            this.resetSelected();
            u[i].selected = true;
            this.parent.camera.focus = {posX:u[i].posX,posY:u[i].posY};
            this.parent.parent.sfx.play("INT_cursor_select");
            return undefined;
         }
         i++;
      }
   };
   this.ccTap = function()
   {
      if(this.advancedCursorState == "superweapon")
      {
         this.advancedCursorState = false;
         this.cursorState = "standard";
         ccOrder(this.parent,this.parent.parent.team,"strike",{x:this.posX,y:this.posY});
         return undefined;
      }
      this.doCursor();
      if(!this.activeTarget)
      {
         this.ccSnap();
      }
      var t = this.activeTarget;
      var now = getTimer();
      if(t.isUnit && t.friend && t == this.ccLastT && now - this.ccLastN < 400 && this.cursorState != "deploy")
      {
         for(var i in this.parent.units)
         {
            var u = this.parent.units[i];
            if(u.friend && u.type == t.type && this.parent.arena.onDisplay(u))
            {
               u.selected = true;
            }
         }
         this.ccLastT = false;
         this.parent.parent.sfx.play("INT_cursor_select");
         return undefined;
      }
      this.ccLastT = t;
      this.ccLastN = now;
      var b = this.selected[0];
      if(!t && CC.rally && b.isBuilding && b.friend && ccUnitHomes[b.type.substr(0,2)] && !this.advancedCursorState)
      {
         ccOrder(this.parent,this.parent.parent.team,"rally",{n:b.type,x:this.posX,y:this.posY});
         this.parent.parent.sfx.play("INT_cursor_move");
         var p = this.parent.arena.MC.attachMovie("pulse","pulse",99999997);
         p._x = this.posX;
         p._y = this.posY / 2;
         return undefined;
      }
      this.pressX = this.posX;
      this.pressY = this.posY;
      this.singleClick = true;
      this.dblClickCount = 0;
      this.isDragging = false;
      this.doRelease();
      this.dblClickCount = 0;
      if(this.singleClick)
      {
         this.doConfirmedPress();
      }
      this.singleClick = false;
   };
   this.ccSnap = function()
   {
      var sx = this.posX;
      var sy = this.posY;
      var best = false;
      var bd = 9999;
      for(var i in this.parent.units)
      {
         var u = this.parent.units[i];
         if(u.active && !u.stats.pickup && (!u.friend || !this.selected.length))
         {
            var d = distance(u.posX,u.posY - u.stats.altitudeT2 - u.stats.size2,sx,sy);
            if(d < u.stats.size + 24 / this.parent.arena.ccZ && d < bd)
            {
               best = u;
               bd = d;
            }
         }
      }
      if(best)
      {
         this.posX = best.posX;
         this.posY = best.posY - best.stats.altitudeT2 - best.stats.size2;
         this.tilePos = this.parent.arena.translatePos(this.posX,this.posY);
         this.doCursor();
         if(!this.activeTarget)
         {
            this.posX = sx;
            this.posY = sy;
            this.tilePos = this.parent.arena.translatePos(sx,sy);
            this.doCursor();
         }
      }
   };
   this.ccRallyDraw = function()
   {
      var b = this.selected[0];
      var r = this.parent.ccRally[b.team][b.type];
      if(!b.isBuilding || !b.friend || !r)
      {
         return undefined;
      }
      var l = this.drawMC.attachMovie("dashedline","ccrl",9001);
      l._x = b.posX;
      l._y = b.posY / 2;
      l._xscale = r.x - b.posX;
      l._yscale = (r.y - b.posY) / 2;
      var m = this.drawMC.attachMovie("marker","ccrm",9002);
      m._x = r.x;
      m._y = r.y / 2;
   };
