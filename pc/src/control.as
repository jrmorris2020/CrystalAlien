   // ---- mouse and keyboard ----
   // The original's left-click rules stay as they were. New: right click gives orders or cancels, the wheel zooms or scrolls,
   // quick trackpad taps are never missed, and every command goes out as an order (see design/multiplayer.md).
   this.handle = function()
   {
      this.drawMC = this.parent.arena.tileMC.createEmptyMovieClip("draw",9999998);
      this.cursorMC._visible = this.active;
      if(!this.active)
      {
         return undefined;
      }
      var L = this.parent;
      var mx = _root._xmouse;
      var my = _root._ymouse;
      var onMap = mx > @VX@;
      var down = MOUSEDOWN;
      if(down && !this.MOUSEDOWN && L.parent.hud.MC.exit.hitTest(mx,my,true))
      {
         ccPause();
         return undefined;
      }
      // keys that act while held
      this.UP = Key.isDown(this.keyUP);
      this.RIGHT = Key.isDown(this.keyRIGHT);
      this.DOWN = Key.isDown(this.keyDOWN);
      this.LEFT = Key.isDown(this.keyLEFT);
      if(Key.isDown(72))
      {
         L.camera.focus = L.findBuilding("BA_" + L.parent.team,L.parent.team) || L.findBuilding("BK_" + L.parent.team,L.parent.team);
      }
      this.ccPos();
      // resting at the edge scrolls the map, as in the original, unless the mouse has left the game
      if(this.prevMouseX == mx && this.prevMouseY == my && L.count > 20)
      {
         this.still++;
      }
      else
      {
         this.still = 0;
         ccOut = false;
      }
      this.prevMouseX = mx;
      this.prevMouseY = my;
      if(this.still > 1 && !ccOut && !this.ccRadar)
      {
         var m = this.scrollMargin;
         if(mx > SCREENX - m && mx <= SCREENX){ this.RIGHT = true; }
         else if(onMap && mx < @VX@ + m && (!this.isDragging || mx < @VX@ + 8)){ this.LEFT = true; }
         if(onMap && my < m && my >= 0){ this.UP = true; }
         else if(onMap && my > SCREENY - m && my <= SCREENY){ this.DOWN = true; }
      }
      if(this.dblClickCount)
      {
         this.dblClickCount--;
         if(!this.dblClickCount && this.singleClick)
         {
            this.doConfirmedPress();
         }
      }
      // right button: cancel, or an order for whatever is selected
      var r = Key.isDown(2) || ccRDown;
      ccRDown = false;
      if(r && !this.ccRWas)
      {
         this.ccRight(mx,my);
      }
      this.ccRWas = r;
      var press = down && !this.MOUSEDOWN;
      var release = !down && this.MOUSEDOWN;
      this.MOUSEDOWN = down;
      if(this.advancedCursorState == "superweapon")
      {
         this.activeTarget = false;
         this.cursorState = "superweapon";
         if(press && onMap)
         {
            this.advancedCursorState = false;
            this.cursorState = "standard";
            ccOrder(L,L.parent.team,"strike",{x:this.posX,y:this.posY});
         }
         else if(press)
         {
            this.ccSide(mx,my);
         }
      }
      else if(L.construction.buildingSite)
      {
         this.activeTarget = false;
         this.cursorState = "standard";
         // click to pick up and click to put down, or drag it out in one go
         var drop = release && this.ccCarry && onMap;
         if(release){ this.ccCarry = false; }
         if((press || drop) && onMap && L.construction.buildingSite.breakGround())
         {
            delete L.construction.buildingSite;
         }
         else if(press && !onMap)
         {
            this.ccSide(mx,my);
         }
      }
      else
      {
         this.ccCarry = false;
         this.doCursor();
         if(press)
         {
            this.ccRadar = false;
            if(!onMap)
            {
               this.ccSide(mx,my);
               this.singleClick = false;
               this.ccMapPress = false;
            }
            else
            {
               this.pressX = this.posX;
               this.pressY = this.posY;
               this.singleClick = true;
               this.ccMapPress = true;
            }
         }
         if(down && this.ccRadar)
         {
            L.arena.radar.ccJump(mx,my);
         }
         if(release)
         {
            if(this.ccMapPress){ this.doRelease(); }
            this.ccMapPress = false;
            this.ccRadar = false;
            this.isDragging = false;
         }
         if(down && this.ccMapPress)
         {
            var dx = this.pressX - this.posX;
            var dy = this.pressY - this.posY;
            if(!this.isDragging && dx * dx + dy * dy > 2000 / (L.arena.ccZ * L.arena.ccZ))
            {
               L.parent.sfx.play("INT_cursor_drag");
               this.isDragging = true;
               this.dblClickCount = 0;
               this.doDrag(true);
            }
            else if(this.isDragging)
            {
               this.doDrag();
            }
         }
         this.doSquads();
         this.ccRallyDraw();
      }
      this.FIRE = Key.isDown(this.keyFIRE) || Key.isDown(4);
      if(this.FIRE && !this.ccFireWas)
      {
         L.parent.sfx.play("INT_invalid");
         this.resetSelected();
      }
      this.ccFireWas = this.FIRE;
      this.updateSelected();
      if(!onMap)
      {
         this.cursorState = "standard";
      }
      this.updateCursor();
      // a tap so short that it began and ended between two frames still counts as one full click
      if(ccTapped == 2){ MOUSEDOWN = false; }
      ccTapped = 0;
   };
   this.ccPos = function()
   {
      var a = this.parent.arena;
      this.posX = Math.round((limit(_root._xmouse,@VX@ + 1,SCREENX) - @VX@) / a.ccZ - a.MC._x);
      this.posY = Math.round(limit(_root._ymouse,1,SCREENY) / a.ccZ - a.MC._y) * 2;
      this.tilePos = a.translatePos(this.posX,this.posY);
   };
   // a left press on the sidebar
   this.ccSide = function(mx, my)
   {
      var L = this.parent;
      var c = L.construction;
      var h = L.parent.hud.MC;
      if(my > 30 && my < 170 && L.arena.radar.ccJump(mx,my))
      {
         this.ccRadar = true;
         return undefined;
      }
      if(!L.training && (h.sell.hitTest(mx,my,true) || h.repair.hitTest(mx,my,true)))
      {
         this.ccTool(h.sell.hitTest(mx,my,true) ? "sell" : "repair");
         return undefined;
      }
      if(my < 30 && mx > 26 && mx < 88)
      {
         this.ccMiner();
         return undefined;
      }
      var b = ["buildings","units"];
      var i = 0;
      while(i < 2)
      {
         if(h[b[i] + "_up"]._visible && h[b[i] + "_up"].hitTest(mx,my,true)){ c.ccArrow(b[i],1); return undefined; }
         if(h[b[i] + "_down"]._visible && h[b[i] + "_down"].hitTest(mx,my,true)){ c.ccArrow(b[i],-1); return undefined; }
         i++;
      }
      var o = this.ccOption(mx,my);
      if(!o){ return undefined; }
      if(o.disabled && !(o == c.constructingBuilding || o == c.constructingUnit))
      {
         L.parent.sfx.play("INT_invalid");
         return undefined;
      }
      c.ccPress(o);
      this.ccCarry = c.buildingSite ? true : false;
   };
   // sell and repair: the button, or its key, switches the tool on and off
   this.ccTool = function(k)
   {
      if(this.parent.training){ return undefined; }
      var same = this.advancedCursorState == k;
      this.resetSelected();
      if(!same){ this.advancedCursorState = k; }
      this.parent.parent.sfx.play("INT_cursor_select");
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
            if(p.x > 0 && p.x <= c.mugshotWidth && p.y > 0 && p.y <= c.mugshotHeight)
            {
               return o;
            }
         }
      }
      return false;
   };
   this.ccRight = function(mx, my)
   {
      var L = this.parent;
      if(this.isDragging)
      {
         this.isDragging = false;
         this.ccMapPress = false;
         this.dragMC._visible = false;
         return undefined;
      }
      if(this.advancedCursorState || L.construction.buildingSite)
      {
         if(!L.construction.buildingSite){ L.parent.sfx.play("INT_invalid"); }
         this.ccCarry = false;
         this.resetSelected();
         return undefined;
      }
      if(mx <= @VX@)
      {
         var o = this.ccOption(mx,my);
         if(o){ L.construction.ccUnqueue(o); }
         return undefined;
      }
      if(!this.selected.length){ return undefined; }
      this.dblClickCount = 0;
      this.singleClick = false;
      var b = this.selected[0];
      if(b.isBuilding)
      {
         if(CC.rally && b.friend && ccUnitHomes[b.type.substr(0,2)])
         {
            ccOrder(L,L.parent.team,"rally",{n:b.type,x:this.posX,y:this.posY});
            L.parent.sfx.play("INT_cursor_move");
            var p = L.arena.MC.attachMovie("pulse","pulse",99999997);
            p._x = this.posX;
            p._y = this.posY / 2;
         }
         return undefined;
      }
      this.doCursor();
      var s = this.cursorState;
      if(this.activeTarget && (s == "target" || s == "repair" || s == "infiltrate" || s == "deploy"))
      {
         this.ccCommand(this.activeTarget,s);
         return undefined;
      }
      this.pressX = this.posX;
      this.pressY = this.posY;
      this.ccMoveTo();
   };
   this.ccMoveTo = function()
   {
      var p = this.parent.arena.MC.attachMovie("pulse","pulse",99999997);
      p._x = this.pressX;
      p._y = this.pressY / 2;
      ccSend(this.parent,"move",this.selected,false,this.pressX,this.pressY);
      this.parent.parent.sfx.play("INT_cursor_move");
   };
   this.doConfirmedPress = function()
   {
      if(this.selected.length && !this.selected[0].isUnit)
      {
         this.resetSelected();
         return undefined;
      }
      if(this.selected.length && !Key.isDown(16))
      {
         this.ccMoveTo();
      }
   };
   // what the selected units do to the thing under the cursor
   this.ccCommand = function(t, s)
   {
      var L = this.parent;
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
            else
            {
               this.ccCommand(t,s);
            }
         }
         this.dblClickCount = this.sensitivity;
         this.ccLastT = t;
      }
   };
   // double click: every unit of that type in view when it was on one of yours, otherwise deselect as before
   this.doDblClick = function()
   {
      var t = this.activeTarget;
      this.singleClick = false;
      this.dblClickCount = 0;
      if(t.isUnit && t.friend && t == this.ccLastT)
      {
         this.ccAllLike(t.type);
         return undefined;
      }
      this.resetSelected();
   };
   // every fighter in view, or every unit of one type
   this.ccAllLike = function(type)
   {
      var n = 0;
      if(this.selected[0].isBuilding || !Key.isDown(16)){ this.resetSelected(); }
      for(var i in this.parent.units)
      {
         var u = this.parent.units[i];
         if(u.active && u.friend && (type ? u.type == type : u.stats.weapon) && this.parent.arena.onDisplay(u))
         {
            u.selected = true;
            n++;
         }
      }
      if(n){ this.parent.parent.sfx.play("INT_cursor_select"); }
   };
   // the next miner with nothing to do
   this.ccMiner = function()
   {
      var u = this.parent.units;
      var i = 0;
      while(i < u.length)
      {
         if(u[i].active && u[i].friend && u[i].stats.miner && !u[i].nav.feeding && !u[i].nav.headingHome && !(u[i].nav.path.length > 1) && !u[i].nav.npath)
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
   this.ccCancel = function()
   {
      if(this.isDragging)
      {
         this.isDragging = false;
         this.dragMC._visible = false;
      }
      this.ccMapPress = false;
      this.ccCarry = false;
      this.ccRadar = false;
      if(this.parent.construction.buildingSite)
      {
         this.parent.construction.buildingSite.destroy();
         delete this.parent.construction.buildingSite;
      }
   };
   // one press of a key
   this.ccKeyDown = function(k)
   {
      if(k == 83){ this.ccTool("sell"); }
      if(k == 82){ this.ccTool("repair"); }
      if(k == 77){ this.ccMiner(); }
      if(k == 65){ this.ccAllLike(false); }
   };
   this.ccWheel = function(d)
   {
      var c = this.parent.construction;
      if(_root._xmouse <= @VX@)
      {
         var col = _root._xmouse < 61 ? "buildings" : "units";
         if(_root._ymouse > 170){ c.ccArrow(col,d > 0 ? 1 : -1); }
         return undefined;
      }
      this.parent.arena.ccPan(0,0,d > 0 ? 1.12 : 0.893,_root._xmouse,_root._ymouse);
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
