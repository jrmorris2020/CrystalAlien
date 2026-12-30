   this.ccArmed = false;
   this.ccArmyT = 0;
   this.ccBoxS = "";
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
               if(ccBig && t.stats.isHQ && t.friend && L.ccMain[t.team] != t.ccId)
               {
                  ccSend(L,"main",[],t,0,0);
                  if(!(CC.main > 2))
                  {
                     CC.main = CC.main ? CC.main + 1 : 1;
                     L.parent.hud.showMessage(dialogue("int_cc_main"));
                  }
               }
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
      this.posX = Math.round((limit(PX,@VX@ + 1,@W@) - @VX@) / a.ccZ - a.MC._x);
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
   // the keys on the right edge of the map: pause at the top, and let go of everything at the bottom while there is something to let go of
   this.ccKey = function(x, y)
   {
      if(this.parent.construction.buildingSite){ return ""; }
      var d = ccDbKey(x,y);
      if(d.length){ return d; }
      if(x < 774){ return ""; }
      if(y < 68){ return "pause"; }
      if(y <= 318){ return ""; }
      // the army's key stays for a moment after a tap, so that it can be tapped twice
      if(this.ccArmed && (getTimer() < this.ccArmyT || !this.selected.length && !this.advancedCursorState)){ return "army"; }
      return this.selected.length || this.advancedCursorState ? "clear" : "";
   };
   // The army's key: every fighter on the screen, with a second tap every one on the map, held down only those on foot, engineers
   // with them. Miners are never among them. If there is nobody on the screen, the first tap looks further
   this.ccArmy = function(foot)
   {
      var L = this.parent;
      var all = !foot && getTimer() < this.ccArmyT;
      var n = this.ccMuster(foot,all);
      if(!n && !all){ n = this.ccMuster(foot,true); }
      // no fighters left at all: the engineers
      if(!n && !foot){ n = this.ccMuster(true,true); }
      this.ccArmyT = foot || all ? 0 : getTimer() + 500;
      L.parent.sfx.play(n ? "INT_cursor_select" : "INT_invalid");
      if(!(CC.arm > 2) && L.parent.team)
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
      this.resetSelected();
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
      if(n){ this.updateSelected(); }
      return n;
   };
   // the bin in the corner, for a building in hand that is not wanted after all
   this.ccBin = function(x, y)
   {
      return x >= 774 && y > 318 && this.parent.construction.buildingSite != undefined;
   };
   this.ccDown = function(x, y)
   {
      var lx = (x - @HX@) / @S@;
      var ly = y / @S@;
      ccG = {m:"map",x:x,y:y,ly:y};
      ccG.k = this.ccKey(x,y);
      if(ccG.k.length)
      {
         ccG.m = "key";
         if(ccG.k == "army" && getTimer() < this.ccArmyT){ this.ccArmyT = getTimer() + 500; }
         return undefined;
      }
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
         this.parent.arena.radar.ccJump((x - @HX@) / @S@,y / @S@);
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
         // a finished building comes along as soon as the finger leaves its icon for the map, also after a start straight up or
         // down, which scrolls the icons
         if(this.ccReady(g.o) && (dx > 6 && dx * 2 > Math.abs(dy) || dx > 26) && this.ccLift(g.o))
         {
            ccG.m = "place";
            this.parent.parent.sfx.play("INT_cursor_select");
            return undefined;
         }
         if(!g.sc && Math.abs(dy) > (this.ccReady(g.o) ? 16 : 9))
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
   this.ccReady = function(o)
   {
      return o && (this.parent.ccStop || o == this.parent.construction.constructingBuilding && o.progress == o.constructionTime);
   };
   this.ccLift = function(o)
   {
      return this.parent.ccStop ? ccDbLift(this.parent.construction,o) : this.parent.construction.ccLift();
   };
   // While a building or a selection box is dragged, the map scrolls at its edges, faster the closer. An edge counts once the
   // finger has been clear of it, so that lifting a building off the lowest icons does not send the map down at once.
   this.ccEdges = function()
   {
      var g = ccG;
      if(!TOUCHING || g.m != "place" && !(g.m == "map" && this.isDragging) || this.ccBin(PX,PY)){ return undefined; }
      if(PX > @VX@ + 75){ g.el = true; }
      if(PX < 780){ g.er = true; }
      if(PY > 72){ g.eu = true; }
      if(PY < 318){ g.ed = true; }
      var r = g.er ? this.ccPull(@W@ - PX) : 0;
      var l = g.el ? this.ccPull(PX - @VX@) : 0;
      var u = g.eu ? this.ccPull(PY * 1.4) : 0;
      var d = g.ed ? this.ccPull(400 - PY) : 0;
      if(r){ this.RIGHT = r; }
      if(l){ this.LEFT = l; }
      if(u){ this.UP = u; }
      if(d){ this.DOWN = d; }
   };
   this.ccPull = function(d)
   {
      if(d > 56){ return 0; }
      return d < 20 ? 1 : 0.3 + 0.7 * (56 - d) / 36;
   };
   // let go of everything
   this.ccLetGo = function()
   {
      this.parent.parent.sfx.play("INT_invalid");
      this.resetSelected();
   };
   this.ccUp = function(x, y)
   {
      var g = ccG;
      var c = this.parent.construction;
      ccG = {m:"none"};
      if(g.m == "key")
      {
         if(this.ccKey(x,y) == g.k)
         {
            if(g.k == "pause"){ ccPause(); }
            else if(g.k == "clear"){ this.ccLetGo(); }
            else if(g.k == "army"){ this.ccArmy(false); }
            else { ccDbPress(this.parent,g.k); }
         }
         return undefined;
      }
      this.ccPos();
      if(g.m == "place")
      {
         c.buildingSite.handle();
         if(this.ccBin(x,y))
         {
            c.buildingSite.scrap();
            delete c.buildingSite;
         }
         else if(x > @VX@ && c.buildingSite.breakGround())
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
         else if(g.o && this.parent.ccStop)
         {
            this.parent.parent.sfx.play("INT_cursor_select");
         }
         else if(g.o && !g.held)
         {
            if(this.advancedCursorState == "sell")
            {
               // the sell tool also takes back what is being built or waits to be placed
               c.ccUnqueue(g.o);
            }
            else if(g.o.disabled)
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
         this.ccHud((x - @HX@) / @S@,y / @S@);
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
      if(ccG.m == "key" && ccG.k == "army")
      {
         ccG = {m:"none"};
         this.ccArmy(true);
         return undefined;
      }
      if(ccG.m == "col" && !ccG.sc && this.ccReady(ccG.o))
      {
         // pressing a finished building picks it up. It used to cancel it, which is no way to treat a hesitating finger
         if(this.ccLift(ccG.o))
         {
            ccG.m = "place";
            this.parent.parent.sfx.play("INT_cursor_select");
         }
         return undefined;
      }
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
         if(lx > 63 && !this.parent.training)
         {
            var s = lx < 106.5 ? "sell" : "repair";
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
         var n = u[i].nav;
         // one fresh from the headquarters thinks it is on its way, but stands
         if(u[i].active && u[i].friend && u[i].stats.miner && !n.npath && !n.progress && !(n.path.length > 1) && (!n.lastFed || n.still > 60 || !n.feeding && !n.headingHome))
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
         cfSnap(this,24,!this.selected.length);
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
      if(!t && CC.rally && b.isBuilding && b.friend && (ccUnitHomes[b.type.substr(0,2)] || ccSkOn && b.type.substr(0,2) == "BF") && !this.advancedCursorState)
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
   this.ccRallyDraw = function()
   {
      var b = this.selected[0];
      cfRally(this,b,b.isBuilding && b.friend ? this.parent.ccRally[b.team][b.type] : false);
   };

