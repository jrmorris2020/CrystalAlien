   // ---- the desktop's control: mouse and keyboard. The phone's is ../control.as; both send the same orders ----
   // Left picks, right gives orders, and a left click on empty ground lets go of everything. CLASSIC in the options brings back
   // the original's way: left does both and right lets go. The wheel zooms or scrolls the icons. What a building in hand, a tool
   // or a click may do to the match goes out as an order (see design/multiplayer.md).
   this.ccBoxS = "";
   this.ccAllK = "";
   this.ccAllN = 0;
   this.ccLastT = false;
   this.ccLastN = 0;
   this.ccNumK = 0;
   this.ccNumN = 0;
   this.ccMinerId = 0;
   this.ccRoll = 0;
   this.ccNear = 0;
   this.handle = function()
   {
      cfLines(this);
      this.cursorMC._visible = this.active;
      var L = this.parent;
      var q = ccEvents;
      ccEvents = new Array();
      if(!this.active)
      {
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
      // every press and release since the last turn, in order, each where the pointer was at that moment
      var i = 0;
      while(i < q.length)
      {
         var e = q[i];
         i++;
         this.ccPos(e.x,e.y);
         if(e.k == "right"){ this.ccRight(e.x,e.y); }
         if(e.k == "down"){ this.ccPress(e.x,e.y); }
         if(e.k == "up"){ this.ccRelease(e.x,e.y); }
         this.updateSelected();
         // the pause menu has come up, or another level
         if(!L.parent.active || L.parent.level != L){ return undefined; }
      }
      var mx = _root._xmouse;
      var my = _root._ymouse;
      var onMap = mx > @VX@;
      this.ccPos(mx,my);
      this.ccEdges(mx,my,onMap);
      if(this.dblClickCount)
      {
         this.dblClickCount--;
         if(!this.dblClickCount && this.singleClick)
         {
            this.singleClick = false;
            this.doConfirmedPress();
         }
      }
      this.activeTarget = false;
      this.cursorState = "standard";
      if(this.advancedCursorState == "superweapon")
      {
         this.cursorState = "superweapon";
      }
      else if(!L.construction.buildingSite)
      {
         if(onMap && !this.isDragging){ this.doCursor(); }
         if(this.MOUSEDOWN && this.ccRadar)
         {
            L.arena.radar.ccJump(mx,my);
         }
         if(this.MOUSEDOWN && this.ccMapPress)
         {
            this.ccStretch(mx,my);
         }
         this.doSquads();
      }
      if(Key.isDown(this.keyFIRE) || Key.isDown(4))
      {
         if(!this.FIRE)
         {
            L.parent.sfx.play("INT_invalid");
            this.ccLetGo();
         }
         this.FIRE = true;
      }
      else { this.FIRE = false; }
      this.updateSelected();
      this.ccRallyDraw();
      ccBoxShow(this);
      if(!onMap)
      {
         this.cursorState = "standard";
      }
      this.updateCursor();
   };
   // ---- the left button goes down, and comes up ----
   this.ccPress = function(x, y)
   {
      var L = this.parent;
      var onMap = x > @VX@;
      this.MOUSEDOWN = true;
      this.ccRadar = false;
      this.ccMapPress = false;
      if(L.parent.hud.MC.exit.hitTest(x,y,true))
      {
         ccPause();
         return undefined;
      }
      var k = ccDbKey(x,y);
      if(k.length)
      {
         ccDbPress(L,k);
         return undefined;
      }
      if(!onMap)
      {
         this.ccSide(x,y);
         return undefined;
      }
      if(this.advancedCursorState == "superweapon")
      {
         this.advancedCursorState = false;
         this.cursorState = "standard";
         ccOrder(L,L.parent.team,"strike",{x:this.posX,y:this.posY});
         return undefined;
      }
      if(L.construction.buildingSite)
      {
         this.ccPut();
         return undefined;
      }
      this.pressX = this.posX;
      this.pressY = this.posY;
      this.ccSx = x;
      this.ccSy = y;
      this.ccMapPress = true;
   };
   this.ccRelease = function(x, y)
   {
      var L = this.parent;
      if(!this.MOUSEDOWN){ return undefined; }
      this.MOUSEDOWN = false;
      this.ccRadar = false;
      if(L.construction.buildingSite)
      {
         // click to pick it up and click to put it down, or drag it out in one go
         if(this.ccCarry && x > @VX@){ this.ccPut(); }
         this.ccCarry = false;
         return undefined;
      }
      if(this.ccMapPress)
      {
         this.ccMapPress = false;
         this.ccStretch(x,y);
         this.doCursor();
         this.doRelease();
      }
      this.isDragging = false;
   };
   // the box that selects a group, from where the button went down
   this.ccStretch = function(x, y)
   {
      var dx = this.ccSx - x;
      var dy = this.ccSy - y;
      if(this.isDragging)
      {
         this.doDrag();
      }
      else if(dx * dx + dy * dy > 49 && !this.advancedCursorState)
      {
         this.parent.parent.sfx.play("INT_cursor_drag");
         this.isDragging = true;
         this.dblClickCount = 0;
         this.doDrag(true);
      }
   };
   // the building in hand is put down here, if it fits. Time held: Shift keeps another one in hand
   this.ccPut = function()
   {
      var c = this.parent.construction;
      var s = c.buildingSite;
      s.age = 99;
      s.handle();
      if(!s.breakGround()){ return undefined; }
      delete c.buildingSite;
      if(s.free && Key.isDown(16)){ this.ccLift(s.stats); }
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
   this.ccPos = function(x, y)
   {
      var a = this.parent.arena;
      this.posX = Math.round((limit(x,@VX@ + 1,SCREENX) - @VX@) / a.ccZ - a.MC._x);
      this.posY = Math.round(limit(y,1,SCREENY) / a.ccZ - a.MC._y) * 2;
      this.tilePos = a.translatePos(this.posX,this.posY);
   };
   // ---- a left press on the sidebar ----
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
      if(this.advancedCursorState == "sell" && !L.ccStop)
      {
         // the sell tool also takes back what is being built or waits to be placed
         this.ccTake(o);
      }
      else if(this.ccReady(o))
      {
         // finished: into the hand. The one that was there goes back
         if(c.buildingSite){ this.ccCancel(); }
         this.ccCarry = this.ccLift(o);
         if(this.ccCarry){ L.parent.sfx.play("INT_cursor_select"); }
         this.MOUSEDOWN = true;
      }
      else if(o.disabled && !(o == c.constructingBuilding || o == c.constructingUnit))
      {
         L.parent.sfx.play("INT_invalid");
      }
      else { c.ccPress(o); }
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
   // a building that waits to be placed; with the debug mode's time held, anything
   this.ccReady = function(o)
   {
      return this.parent.ccStop || o == this.parent.construction.constructingBuilding && o.progress == o.constructionTime;
   };
   this.ccLift = function(o)
   {
      return this.parent.ccStop ? ccDbLift(this.parent.construction,o) : this.parent.construction.ccLift();
   };
   // an icon taken back: one from the queue, what is being built, and last the finished building, for all of its price
   this.ccTake = function(o)
   {
      var c = this.parent.construction;
      if(this.ccReady(o) && c.ccPending(o) == 1)
      {
         var tool = this.advancedCursorState;
         this.ccLift(o);
         this.ccScrap();
         this.advancedCursorState = tool;
      }
      else { c.ccUnqueue(o); }
   };
   // the building in hand is not wanted after all. The phone has a bin for this
   this.ccScrap = function()
   {
      var c = this.parent.construction;
      if(!c.buildingSite){ return undefined; }
      c.buildingSite.scrap();
      delete c.buildingSite;
      this.ccCarry = false;
   };
   this.ccBin = function(){ return false; };
   // sell and repair: the button, or its key, switches the tool on and off
   this.ccTool = function(k)
   {
      if(this.parent.training){ return undefined; }
      var same = this.advancedCursorState == k;
      this.resetSelected();
      if(!same){ this.advancedCursorState = k; }
      this.parent.parent.sfx.play("INT_cursor_select");
   };
   // ---- the right button: cancel, or an order for whatever is selected ----
   this.ccRight = function(mx, my)
   {
      var L = this.parent;
      var c = L.construction;
      if(this.isDragging)
      {
         this.isDragging = false;
         this.ccMapPress = false;
         this.dragMC._visible = false;
         return undefined;
      }
      if(this.advancedCursorState || c.buildingSite)
      {
         if(!c.buildingSite){ L.parent.sfx.play("INT_invalid"); }
         this.ccCarry = false;
         this.resetSelected();
         return undefined;
      }
      if(mx <= @VX@)
      {
         var o = this.ccOption(mx,my);
         if(o && !L.ccStop){ this.ccTake(o); }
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
      if(this.selected[0].isBuilding)
      {
         this.ccRallyTo();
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
   // where the units go that the selected building makes; true if it makes any
   this.ccRallyTo = function()
   {
      var L = this.parent;
      var b = this.selected[0];
      if(!CC.rally || !b.friend || !(ccUnitHomes[b.type.substr(0,2)] || ccSkOn && b.type.substr(0,2) == "BF")){ return false; }
      ccOrder(L,L.parent.team,"rally",{n:b.type,x:this.posX,y:this.posY});
      L.parent.sfx.play("INT_cursor_move");
      this.ccMark(this.posX,this.posY);
      return true;
   };
   this.ccMark = function(x, y)
   {
      var p = this.parent.arena.MC.attachMovie("pulse","pulse",99999997);
      p._x = x;
      p._y = y / 2;
   };
   this.ccMoveTo = function()
   {
      this.ccMark(this.pressX,this.pressY);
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
   // what the selected units do to the thing under the pointer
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
      var twice = now - this.ccLastN < 500 && t == this.ccLastT;
      // a Scout clicked twice in a row is a double click as long as there is another one to take
      if(s == "deploy" && !(ccSkOn && t.type.substr(0,2) == "US" && this.ccLikes(t.type) > 1)){ twice = false; }
      if(t.isUnit && t.friend && (Key.isDown(17) || twice))
      {
         // double click, or Ctrl and click: every unit of that kind in view
         this.ccLastT = false;
         this.singleClick = false;
         this.dblClickCount = 0;
         this.ccAllLike(t.type);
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
         else if(!(this.selected[0].isBuilding && this.ccRallyTo()))
         {
            this.singleClick = true;
            this.dblClickCount = this.sensitivity;
         }
         return undefined;
      }
      this.singleClick = false;
      if(s == "target")
      {
         // a miner sent to the crystals
         this.pressX = this.posX;
         this.pressY = this.posY;
         this.ccMoveTo();
      }
      else if(!Key.isDown(16))
      {
         this.ccLetGo();
      }
   };
   this.ccPick = function(t)
   {
      var L = this.parent;
      var was = t.selected;
      if(!Key.isDown(16) || t.isBuilding || this.selected[0].isBuilding)
      {
         this.resetSelected();
         was = false;
      }
      if(t.isBuilding){ this.selected = new Array(t); }
      t.selected = !was;
      L.parent.sfx.play("INT_cursor_select");
      ccTrapHint(L,t);
      // with more than one headquarters: new miners come out of the one that was clicked last
      if(ccBig && t.stats.isHQ && t.friend && L.ccMain[t.team] != t.ccId)
      {
         ccSend(L,"main",[],t,0,0);
         if(!(CC.main > 2))
         {
            CC.main = CC.main ? CC.main + 1 : 1;
            L.parent.hud.showMessage(dialogue("int_cc_main"));
         }
      }
   };
   // let go of everything
   this.ccLetGo = function()
   {
      if(this.selected.length && !(CC.tip > 2)){ CC.tip = CC.tip ? CC.tip + 1 : 1; }
      this.resetSelected();
   };
   // ---- whole groups ----
   this.ccFresh = function()
   {
      if(this.selected[0].isBuilding || !Key.isDown(16)){ this.resetSelected(); }
   };
   this.ccLikes = function(type)
   {
      var l = this.parent.units;
      var n = 0;
      var i = l.length - 1;
      while(i > -1)
      {
         if(l[i].active && l[i].friend && l[i].type == type && l[i].posX > 0 && this.parent.arena.onDisplay(l[i])){ n++; }
         i--;
      }
      return n;
   };
   // every unit of one kind in view
   this.ccAllLike = function(type)
   {
      var l = this.parent.units;
      var i = 0;
      this.ccFresh();
      while(i < l.length)
      {
         var u = l[i];
         i++;
         if(u.active && u.friend && u.type == type && u.posX > 0 && this.parent.arena.onDisplay(u)){ u.selected = true; }
      }
      this.updateSelected();
      this.parent.parent.sfx.play("INT_cursor_select");
   };
   // A: every fighter in view, pressed twice every one on the map. T: the same for those on foot, engineers with them. Miners are
   // never among them. If there is nobody in view, the first press looks further. Shift adds them to what is selected
   this.ccArmy = function(foot)
   {
      var L = this.parent;
      var now = getTimer();
      var all = this.ccAllK == foot && now - this.ccAllN < 700;
      this.ccAllK = foot;
      this.ccAllN = all ? 0 : now;
      this.ccFresh();
      var n = this.ccMuster(foot,all);
      if(!n && !all){ n = this.ccMuster(foot,true); }
      // no fighters left at all: the engineers
      if(!n && !foot){ n = this.ccMuster(true,true); }
      this.updateSelected();
      L.parent.sfx.play(n ? "INT_cursor_select" : "INT_invalid");
      if(!(CC.arm > 2) && n)
      {
         CC.arm = CC.arm ? CC.arm + 1 : 1;
         L.parent.hud.showMessage(dialogue("int_cc_army"));
      }
   };
   this.ccMuster = function(foot, all)
   {
      var l = this.parent.units;
      var a = this.parent.arena;
      var n = 0;
      var i = 0;
      while(i < l.length)
      {
         var u = l[i];
         var k = u.type.substr(0,2);
         i++;
         if(u.active && u.friend && !(u.posX < 0) && !u.stats.miner && !u.stats.pickup && (foot ? k == "UA" || k == "UB" || k == "UC" : u.stats.weapon) && (all || a.onDisplay(u)))
         {
            u.selected = true;
            n++;
         }
      }
      return n;
   };
   // the next miner with nothing to do
   this.ccMiner = function()
   {
      var u = this.parent.units;
      var to = false;
      var i = 0;
      while(i < u.length)
      {
         var n = u[i].nav;
         // one fresh from the headquarters thinks it is on its way, but stands
         if(u[i].active && u[i].friend && u[i].stats.miner && !n.npath && !n.progress && !(n.path.length > 1) && (!n.lastFed || n.still > 60 || !n.feeding && !n.headingHome))
         {
            // the first after the one it was last time, or the first of all
            if(!to || !(to.ccId > this.ccMinerId) && u[i].ccId > this.ccMinerId){ to = u[i]; }
         }
         i++;
      }
      if(!to){ return undefined; }
      this.ccMinerId = to.ccId;
      this.resetSelected();
      to.selected = true;
      this.parent.camera.focus = {posX:to.posX,posY:to.posY};
      this.parent.parent.sfx.play("INT_cursor_select");
   };
   // D: selected transports let their passengers out, a selected Scout sets its trap
   this.ccDeploy = function()
   {
      var l = this.selected;
      var n = 0;
      var i = 0;
      while(i < l.length)
      {
         var u = l[i];
         i++;
         if(u.isUnit && (u.stats.carrier ? u.stats.contents.length && (!u.stats.flying || u.nav.landerPerc == 100) : ccSkOn && u.type.substr(0,2) == "US"))
         {
            ccSend(this.parent,"deploy",[],u,0,0);
            n++;
         }
      }
      this.parent.parent.sfx.play(n ? "INT_cursor_select" : "INT_invalid");
   };
   this.ccCancel = function()
   {
      if(this.isDragging)
      {
         this.isDragging = false;
         this.dragMC._visible = false;
      }
      this.MOUSEDOWN = false;
      this.ccMapPress = false;
      this.ccCarry = false;
      this.ccRadar = false;
      if(this.parent.construction.buildingSite)
      {
         this.parent.construction.buildingSite.destroy();
         delete this.parent.construction.buildingSite;
      }
   };
   // ---- the keyboard ----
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
      if(k == 65){ this.ccArmy(false); }
      if(k == 84){ this.ccArmy(true); }
      if(k == 68){ this.ccDeploy(); }
      if(k == 46 || k == 8){ this.ccScrap(); }
      // 4 with these is the debug mode's
      if((k == 107 || k == 187) && !Key.isDown(52)){ this.ccZoom(2); }
      if((k == 109 || k == 189) && !Key.isDown(52)){ this.ccZoom(-2); }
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
      var i = 0;
      while(i < l.length)
      {
         if(l[i].active && l[i].posX > 0)
         {
            x += l[i].posX;
            y += l[i].posY;
            k++;
         }
         i++;
      }
      if(k){ this.parent.camera.focus = {posX:x / k,posY:y / k}; }
   };
   // d: notches of the wheel, away from you above 0
   this.ccWheel = function(d)
   {
      if(_root._xmouse > @VX@)
      {
         this.ccZoom(d);
         return undefined;
      }
      if(_root._ymouse < 170){ return undefined; }
      this.ccRoll += d;
      if(Math.abs(this.ccRoll) < 1){ return undefined; }
      this.parent.construction.ccArrow(_root._xmouse < 61 ? "buildings" : "units",this.ccRoll > 0 ? 1 : -1);
      this.ccRoll = 0;
   };
   this.ccZoom = function(d)
   {
      var x = limit(_root._xmouse,@VX@,SCREENX);
      this.parent.arena.ccPan(0,0,Math.pow(1.12,d),x,limit(_root._ymouse,0,SCREENY));
   };
   this.ccRallyDraw = function()
   {
      var b = this.selected[0];
      cfRally(this,b,b.isBuilding && b.friend ? this.parent.ccRally[b.team][b.type] : false);
   };
