   // ---- mouse and keyboard ----
   // Left picks, right gives orders, and a left click on empty ground lets go of everything. CLASSIC in the options brings back
   // the original's way: left does both and right lets go. The wheel zooms or scrolls the icons, quick trackpad taps are never
   // missed, and every command goes out as an order (see design/multiplayer.md).
   this.handle = function()
   {
      cfLines(this);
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
      this.UP = Key.isDown(this.keyUP) ? 1 : 0;
      this.RIGHT = Key.isDown(this.keyRIGHT) ? 1 : 0;
      this.DOWN = Key.isDown(this.keyDOWN) ? 1 : 0;
      this.LEFT = Key.isDown(this.keyLEFT) ? 1 : 0;
      if(Key.isDown(72))
      {
         L.camera.focus = L.findBuilding("BA_" + L.parent.team,L.parent.team) || L.findBuilding("BK_" + L.parent.team,L.parent.team);
      }
      this.ccPos();
      this.ccEdges(mx,my,onMap);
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
               this.ccSx = mx;
               this.ccSy = my;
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
            var dx = this.ccSx - mx;
            var dy = this.ccSy - my;
            if(!this.isDragging && dx * dx + dy * dy > 49)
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
      }
      this.FIRE = Key.isDown(this.keyFIRE) || Key.isDown(4);
      if(this.FIRE && !this.ccFireWas)
      {
         L.parent.sfx.play("INT_invalid");
         this.ccLetGo();
      }
      this.ccFireWas = this.FIRE;
      this.updateSelected();
      this.ccRallyDraw();
      if(!onMap)
      {
         this.cursorState = "standard";
      }
      this.updateCursor();
      // a tap so short that it began and ended between two frames still counts as one full click
      if(ccTapped == 2){ MOUSEDOWN = false; }
      ccTapped = 0;
   };
   // ---- the map scrolls while the pointer is near its edge ----
   // It need not be still, as in the original: near the edge the map moves slowly, at the edge at full speed. Black bars beside
   // the game count as its edge, and a mouse that slips out of the window goes on scrolling that way for two seconds.
   this.ccEdges = function(mx, my, onMap)
   {
      if(mx != this.prevMouseX || my != this.prevMouseY)
      {
         // where the pointer happens to rest when a battle begins says nothing yet
         ccOut = this.prevMouseX == undefined ? {n:99} : false;
         this.prevMouseX = mx;
         this.prevMouseY = my;
      }
      var r = 0;
      var l = 0;
      var u = 0;
      var d = 0;
      if(ccOut)
      {
         ccOut.n++;
         if(ccOut.n < 46)
         {
            r = ccOut.x > 0 ? 1 : 0;
            l = ccOut.x < 0 ? 1 : 0;
            u = ccOut.y < 0 ? 1 : 0;
            d = ccOut.y > 0 ? 1 : 0;
         }
      }
      else if(!this.ccRadar)
      {
         r = this.ccPull(SCREENX - mx);
         // the sidebar lies between the map and the left edge of the screen, so both of them pull left
         l = mx < 5 ? 1 : onMap && (!this.isDragging || mx < @VX@ + 8) ? this.ccPull((mx - @VX@) * 1.5) : 0;
         if(onMap)
         {
            u = this.ccPull(my);
            d = this.ccPull(SCREENY - my);
         }
      }
      if(!r && !l && !u && !d)
      {
         this.ccNear = 0;
         return undefined;
      }
      // a pointer only passing through does nothing; on its way to the sidebar it gets a moment longer
      this.ccNear++;
      if(this.parent.count < 20 || this.ccNear < (l && !r && !u && !d && mx > 5 ? 7 : 3)){ return undefined; }
      this.RIGHT = max(this.RIGHT,r);
      this.LEFT = max(this.LEFT,l);
      this.UP = max(this.UP,u);
      this.DOWN = max(this.DOWN,d);
   };
   // how hard an edge pulls from this far away
   this.ccPull = function(d)
   {
      if(d > this.scrollMargin){ return 0; }
      return d < 10 ? 1 : 0.35 + 0.65 * (this.scrollMargin - d) / (this.scrollMargin - 10);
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
      if(CC.classic)
      {
         L.parent.sfx.play("INT_invalid");
         this.ccLetGo();
         return undefined;
      }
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
      if(!this.activeTarget){ cfSnap(this,10,false); }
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
   // the original's single click on the ground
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
   // the left button came up over the map
   this.doRelease = function()
   {
      var L = this.parent;
      if(this.isDragging)
      {
         this.doDragRelease();
         this.dblClickCount = 0;
         return undefined;
      }
      if(!this.activeTarget){ cfSnap(this,10,!CC.classic || !this.selected.length); }
      var t = this.activeTarget;
      var s = this.cursorState;
      var now = getTimer();
      var twice = now - this.ccLastN < 500;
      if(t.isUnit && t.friend && s != "deploy" && (Key.isDown(17) || twice && t == this.ccLastT))
      {
         // double click, or Ctrl and click: every unit of that kind in view
         this.ccLastT = false;
         this.singleClick = false;
         this.dblClickCount = 0;
         this.ccAllLike(t.type,false);
         return undefined;
      }
      this.ccLastT = t;
      this.ccLastN = now;
      if(t)
      {
         this.singleClick = false;
         if(s == "select" || s == "standard" && t.friend)
         {
            this.ccPick(t);
         }
         else
         {
            this.ccCommand(t,s);
         }
         return undefined;
      }
      // the sell and repair tools stay in hand after a miss
      if(this.advancedCursorState)
      {
         L.parent.sfx.play("INT_invalid");
         return undefined;
      }
      if(CC.classic)
      {
         // the original's rules: one click sends them there, two let go
         if(this.dblClickCount)
         {
            this.dblClickCount = 0;
            this.singleClick = false;
            this.ccLetGo();
         }
         else
         {
            this.dblClickCount = this.sensitivity;
         }
         return undefined;
      }
      this.singleClick = false;
      if(s == "target")
      {
         // a miner sent to the crystals
         this.ccMoveTo();
      }
      else if(!Key.isDown(16))
      {
         this.ccLetGo();
      }
   };
   this.ccPick = function(t)
   {
      var was = t.selected;
      if(!Key.isDown(16) || t.isBuilding || this.selected[0].isBuilding)
      {
         this.resetSelected();
         was = false;
      }
      if(t.isBuilding){ this.selected = new Array(t); }
      t.selected = !was;
      this.parent.parent.sfx.play("INT_cursor_select");
   };
   // let go of everything
   this.ccLetGo = function()
   {
      if(this.selected.length && !(CC.tip > 2)){ CC.tip = CC.tip ? CC.tip + 1 : 1; }
      this.resetSelected();
   };
   // every fighter, or every unit of one type: those in view, or on the whole map
   this.ccAllLike = function(type, everywhere)
   {
      var n = 0;
      if(this.selected[0].isBuilding || !Key.isDown(16)){ this.resetSelected(); }
      for(var i in this.parent.units)
      {
         var u = this.parent.units[i];
         if(u.active && u.friend && u.posX > 0 && (type ? u.type == type : u.stats.weapon) && (everywhere || this.parent.arena.onDisplay(u)))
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
   // Escape first lets go of whatever is in hand; true when there was something
   this.ccEsc = function()
   {
      if(!this.selected.length && !this.advancedCursorState && !this.parent.construction.buildingSite){ return false; }
      this.parent.parent.sfx.play("INT_invalid");
      this.ccLetGo();
      return true;
   };
   // one press of a key
   this.ccKeyDown = function(k)
   {
      var now = getTimer();
      if(k == 83){ this.ccTool("sell"); }
      if(k == 82){ this.ccTool("repair"); }
      if(k == 77){ this.ccMiner(); }
      if(k == 65)
      {
         // once for the fighters in view, twice for all of them
         this.ccAllLike(false,now - this.ccAllN < 700);
         this.ccAllN = now;
      }
      if(k > 48 && k < 58)
      {
         // a squad's number twice goes to where it is
         if(k == this.ccNumK && now - this.ccNumN < 500 && !Key.isDown(81)){ this.ccGoSquad(k - 48); }
         this.ccNumK = k;
         this.ccNumN = now;
      }
   };
   this.ccGoSquad = function(n)
   {
      var l = this.parent.squads["squad" + n];
      var x = 0;
      var y = 0;
      var k = 0;
      for(var i in l)
      {
         if(l[i].active && l[i].posX > 0)
         {
            x += l[i].posX;
            y += l[i].posY;
            k++;
         }
      }
      if(k){ this.parent.camera.focus = {posX:x / k,posY:y / k}; }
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
      cfRally(this,b,b.isBuilding && b.friend ? this.parent.ccRally[b.team][b.type] : false);
   };
