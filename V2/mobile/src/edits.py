import re,os,sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import map4,map5
from target import PHONE,PC
def run(S,D,cc,T=PHONE):
    """the patched scripts of one of the two games (target.py) go from S to D"""
    os.makedirs(D,exist_ok=True);here=os.path.dirname(cc)
    def load(n): return re.sub(r'^var §.*\n','',open(f'{S}/DoAction{n}.as').read(),flags=re.M)
    F={n:load(n) for n in ['']+['_2']*T.PC+['_3','_4','_5','_9','_10','_11','_12','_13','_14','_15','_16','_17','_18','_19','_22','_23','_24','_25','_26','_27','_28']}
    def r(n,a,b,c=1):
        k=F[n].count(a);assert k==c or c==0 and k,(n,a[:70],k);F[n]=F[n].replace(a,b)
    def cut(n,a,z,b):
        i=F[n].index(a);j=F[n].index(z,i);F[n]=F[n][:i]+b+F[n][j:]
    F['']='ccNoTracker = true;\n'
    # 4 radar: portal follows zoom, attack alerts, jump helper
    r('_4','   this.addBlip = function','''   this.ccPortal = function()
   {
      this.MCportal._width = this.parent.viewWidth / this.parent.tileSize * this.tileSize;
      this.MCportal._height = this.parent.viewHeight * 2 / this.parent.tileSize * this.tileSize;
   };
   this.ccJump = function(lx, ly)
   {
      var L = this.parent.parent;
      if(!this.active)
      {
         if(L.ccAl && L.count - L.ccAl.t < 230){ L.camera.focus = {posX:L.ccAl.x,posY:L.ccAl.y}; return true; }
         return false;
      }
      var hr = L.parent.hud.MC.radar;
      L.camera.posX = limit((lx - hr._x - this.marginX) / this.width,0,1) * this.parent.width;
      L.camera.posY = limit((ly - hr._y - this.marginY) / this.height,0,1) * this.parent.height * 2;
      return true;
   };
   this.addBlip = function''')
    # 11 arena: wider view, zoom and pan
    r('_11','this.viewWidth = 450;',f'this.viewWidth = {T.VW};')
    r('_11','this.arenaMC._x = 150;',f'this.arenaMC._x = {T.VX};')
    r('_11','   this.posX = 0;\n','''   this.ccZ = 1;
   this.ccSync = function(mx, my)
   {
      var c = this.parent.camera;
      c.focus = false;
      c.dx = c.dy = 0;
      c.posX = limit(- mx + this.viewWidth2,this.viewWidth2,this.width - this.viewWidth2);
      c.posY = limit((- my + this.viewHeight2) * 2,this.viewHeight,this.height * 2 - this.viewHeight);
      this.posX = this.MC._x = Math.round(- c.posX + this.viewWidth2);
      this.posY = this.MC._y = Math.round(- c.posY / 2 + this.viewHeight2);
   };
   this.ccPan = function(dx, dy, s, cx, cy)
   {
      var mx = this.MC._x + dx / this.ccZ;
      var my = this.MC._y + dy / this.ccZ;
      if(s != 1)
      {
         var lx = cx - %d;
         var z = limit(this.ccZ * s,max(0.6,max(%d / this.width,400 / this.height)),1.6);
         mx += lx / z - lx / this.ccZ;
         my += cy / z - cy / this.ccZ;
         this.ccZoom(z);
      }
      this.ccSync(mx,my);
   };
   this.ccZoom = function(z)
   {
      this.ccZ = z;
      this.arenaMC._xscale = this.arenaMC._yscale = z * 100;
      this.viewWidth = %d / z;
      this.viewHeight = 400 / z;
      this.viewWidth2 = this.viewWidth / 2;
      this.viewHeight2 = this.viewHeight / 2;
      this.mask._width = this.viewWidth;
      this.mask._height = this.viewHeight;
      this.radar.ccPortal();
   };
   this.posX = 0;
'''%(T.VX,T.VW,T.VW))
    r('_12','this.maxOnScreen = 6;',f'this.maxOnScreen = {T.ICONS};')
    r('_15','this.health -= weapon.dmg;','this.health -= ccDmg(this,ccArmDmg(this,weapon));')
    # 12 a new headquarters says where it may stand
    r('_12','         else\n         {\n            this.parent.parent.sfx.play("INT_constructioncomplete_building");\n         }\n','         else\n         {\n            this.parent.parent.sfx.play("INT_constructioncomplete_building");\n            ccBaseSay(this.parent,item);\n         }\n')
    # 24 an ordinary message takes the place of a long one (ccLong)
    r('_24','   this.showMessage = function(message)\n   {\n','   this.showMessage = function(message)\n   {\n      this.ccTill = 0;\n')
    # 15 a building put down in plain view leaves the view where it is; the original jumped there every time. In a match between two people
    # it appears a moment after the tap, and by then the player may be looking elsewhere: there the view never jumps
    r('_15','      this.parent.camera.focus = this;\n','      var ax = this.posX + this.parent.arena.MC._x;\n      var ay = this.posY / 2 + this.parent.arena.MC._y;\n      if(!(this.parent.count > 5 && (ccMir || ax > 90 && ax < this.parent.arena.viewWidth - 90 && ay > 50 && ay < this.parent.arena.viewHeight - 20)))\n      {\n         this.parent.camera.focus = this;\n      }\n')
    r('_19','this.health -= weapon.dmg;','this.health -= ccDmg(this,ccArmDmg(this,weapon));')
    # 12 construction: tap instead of hover, queue, drag to place, swipe to scroll
    r('_12','   this.doPrereq = false;\n   this.mask','   this.qB = new Array();\n   this.qU = new Array();\n   this.doPrereq = false;\n   this.mask')
    r('_12','      this.construct(this.constructingBuilding);\n','''      if(!this.constructingBuilding && !this.buildingSite)
      {
         this.ccNext(this.qB);
      }
      if(!this.constructingUnit)
      {
         this.ccNext(this.qU);
      }
      this.construct(this.constructingBuilding);
''')
    cut('_12','   this.doMouse = function(x, y)','   this.cancel = function(item, refund)','''   this.ccPending = function(o)
   {
      var q = o.isBuilding ? this.qB : this.qU;
      var n = o == this.constructingBuilding || o == this.constructingUnit ? 1 : 0;
      for(var i in q)
      {
         if(q[i] == o)
         {
            n++;
         }
      }
      return n;
   };
   this.ccNext = function(q)
   {
      while(q.length)
      {
         var o = q.shift();
         o.checkMax(o.total);
         if(o.active && !o.disabled)
         {
            this.ccStart(o);
            return undefined;
         }
      }
   };
   this.ccStart = function(o)
   {
      if(!this.parent.cash)
      {
         this.parent.parent.sfx.play("INT_nofunds");
         return undefined;
      }
      o.inProgress = true;
      if(o.isBuilding)
      {
         this.constructingBuilding = o;
      }
      else
      {
         this.constructingUnit = o;
      }
      this.parent.parent.sfx.play("INT_construction");
   };
   // a tap on a build icon: finished things are used, anything else becomes an order
   this.ccPress = function(o)
   {
      if(this.parent.control.advancedCursorState == "superweapon")
      {
         return undefined;
      }
      if(o == this.constructingBuilding && o.progress == o.constructionTime)
      {
         this.parent.parent.sfx.play("INT_cursor_select");
         if(!ccBaseSay(this.parent,o)){ this.parent.parent.hud.showMessage(dialogue("int_construction_hint")); }
         return undefined;
      }
      if(o == this.constructingUnit && o.progress == o.constructionTime && o.superweapon)
      {
         this.parent.control.resetSelected();
         this.parent.control.advancedCursorState = "superweapon";
         this.parent.parent.sfx.play("INT_cursor_select");
         return undefined;
      }
      ccOrder(this.parent,this.parent.parent.team,"build",{n:o.type,q:CC.queue ? 1 : 0});
   };
   this.ccDoBuild = function(o, q)
   {
      if(o.inProgress && !q)
      {
         this.ccDrop(o);
         return undefined;
      }
      o.checkMax(o.total);
      if(!o.active || o.disabled)
      {
         this.parent.parent.sfx.play("INT_invalid");
         return undefined;
      }
      var busy = o.isBuilding ? this.constructingBuilding : this.constructingUnit;
      if(!busy)
      {
         this.ccStart(o);
         return undefined;
      }
      if(q && !o.superweapon && o.total + this.ccPending(o) < o.max + (o.ccUp ? o.ccUp : 0))
      {
         (o.isBuilding ? this.qB : this.qU).push(o);
         this.parent.parent.sfx.play("INT_cursor_select");
         return undefined;
      }
      this.parent.parent.sfx.play("INT_invalid");
   };
   this.ccUnqueue = function(o)
   {
      ccOrder(this.parent,this.parent.parent.team,"unbuild",{n:o.type});
   };
   // the charged superweapon is only used up when it is fired
   this.ccSpendStrike = function()
   {
      var o = this.constructingUnit;
      if(!o || !o.superweapon || o.progress != o.constructionTime)
      {
         return false;
      }
      o.MC.progress._visible = false;
      o.inProgress = false;
      o.progress = 0;
      this.constructingUnit = false;
      return true;
   };
   this.ccDoUnbuild = function(o)
   {
      var q = o.isBuilding ? this.qB : this.qU;
      var i = q.length - 1;
      while(i >= 0)
      {
         if(q[i] == o)
         {
            q.splice(i,1);
            this.parent.parent.sfx.play("INT_invalid");
            return undefined;
         }
         i--;
      }
      if(o == this.constructingBuilding || o == this.constructingUnit)
      {
         this.ccDrop(o);
      }
   };
   // called off with its money back, unless it is nearly done (ccLate in match.as). A finished building goes into the bin
   this.ccDrop = function(o)
   {
      if(ccTooLate(o.progress,o))
      {
         this.parent.parent.sfx.play("INT_invalid");
         this.parent.parent.hud.showMessage(dialogue(o.isBuilding && o.progress == o.constructionTime ? "int_cc_bin" : "int_cc_late"));
         return undefined;
      }
      this.cancel(o,true);
   };
   this.ccLift = function()
   {
      var o = this.constructingBuilding;
      if(!o || o.progress != o.constructionTime)
      {
         return false;
      }
      this.parent.control.resetSelected();
      this.buildingSite = new BuildingSite(this,o.type);
      ccBaseSay(this.parent,o);
      // no longer in the yard, but in hand
      this.constructingBuilding = false;
      o.progress = 0;
      o.inProgress = false;
      o.MC.progress._visible = false;
      return true;
   };
   this.ccReturn = function(type)
   {
      var o = this.shortcuts[type];
      delete this.buildingSite;
      o.progress = o.constructionTime;
      o.inProgress = false;
      this.constructingBuilding = o;
   };
   this.ccArrow = function(col, dir)
   {
      var up = this.MC._parent[col + "_up"];
      var dn = this.MC._parent[col + "_down"];
      if(!(dir > 0 ? up : dn)._visible)
      {
         return undefined;
      }
      if(col == "buildings")
      {
         this.scrollBuildingsDir = dir;
      }
      else
      {
         this.scrollUnitsDir = dir;
      }
      this.parent.parent.sfx.play("INT_scrollv");
   };
''')
    r('_12','this.parent.units.push(new Unit(this.parent,item.type,null,null,0.125 * random(8),this.parent.parent.team));','''var nu = new Unit(this.parent,item.type,null,null,0.125 * random(8),this.parent.parent.team);
               this.parent.units.push(nu);
               this.parent.ccMade++;
               var rp = this.parent.ccRally[nu.team][nu.stats.home.type];
               if(rp && !nu.stats.miner && !nu.stats.boomerang)
               {
                  nu.nav.voyage(rp.x,rp.y,true);
               }''')
    # 13 placement: a missed drop keeps the finished building ready; a good one becomes an order
    # 13 a building in hand: checked by the same rule as the order, its tiles kept from turn to turn
    # 12 the menu is made anew at every building won or lost: the wipe over what is being built comes back with it
    r('_12','            MC.progress._visible = false;\n','            MC.progress._visible = _loc3_.progress > 0;\n            MC.progress.gotoAndStop(_loc3_.progress > 0 ? Math.ceil(100 * _loc3_.progress / _loc3_.constructionTime) : 1);\n')
    F['_13']=open(here+'/site.as').read()
    # 15/19 alerts and tallies
    r('_15','      if(weapon.dmg)\n      {\n','      if(weapon.dmg)\n      {\n         this.parent.ccAlert(this);\n')
    r('_15','            this.parent.parent.sfx.play("INT_damage_" + (random(3) + 1));\n','            this.parent.parent.sfx.play("INT_damage_" + (random(3) + 1));\n            if(this.friend && this.stats.isHQ && this.active && this.parent.active)\n            {\n               ccSnd("CC_redalert",false);\n            }\n')
    r('_22','            this.parent.hud.showMessage(dialogue("int_power_off"));\n            this.parent.sfx.play("INT_warning");\n','            this.parent.hud.showMessage(dialogue("int_power_off"));\n            ccSnd("CC_power","INT_warning");\n')
    r('_22','      this.parent.sfx.play("INT_optionsadd");\n','      ccSnd("CC_victory","INT_optionsadd");\n')
    r('_19','      if(weapon.dmg)\n      {\n','      if(weapon.dmg)\n      {\n         this.parent.ccAlert(this);\n')
    r('_15','      this.active = false;\n      this.MC.removeMovieClip();\n','      this.active = false;\n      if(!sold)\n      {\n         this.parent.ccTally(this);\n      }\n      this.MC.removeMovieClip();\n')
    r('_19','      if(!accomplished)\n      {\n','      if(!accomplished)\n      {\n         this.parent.ccTally(this);\n')
    # 22 level
    r('_22','      this.camera = new Camera(this);\n','      this.ccLost = 0;\n      this.ccKills = 0;\n      this.ccMined = 0;\n      this.ccMade = 0;\n      this.ccDiff = CC.diff;\n      this.ccPain = CC.diff;\n      this.ccAl = false;\n      this.camera = new Camera(this);\n')
    r('_22','   this.outtro = function()','''   this.ccTally = function(o)
   {
      if(!this.active || o.stats.pickup)
      {
         return undefined;
      }
      if(o.friend)
      {
         this.ccLost++;
      }
      else
      {
         this.ccKills++;
      }
   };
   this.ccAlert = function(o)
   {
      if(!o.friend || !this.active || this.arena.onDisplay(o) || this.ccAl && this.count - this.ccAl.t < 160)
      {
         return undefined;
      }
      this.ccAl = {x:o.posX,y:o.posY,t:this.count + 1};
      ccSnd("CC_klaxon","INT_warning");
      this.arena.radar.flash.gotoAndPlay("flash");
   };
   this.outtro = function()''')
    i=F['_22'].index('         Mouse.show();\n         var _loc4_');j=F['_22'].index('   this.win = function()')
    body=F['_22'][i:j]
    F['_22']=F['_22'][:i]+'''         if(this.victory)
         {
            if(this.ccSkirmish){ ccSkDebrief(this.parent); }
            else { ccDebrief(this.parent); }
         }
         else if(this.ccSkirmish)
         {
            ccSkDebrief(this.parent);
         }
         else
         {
            this.ccNext();
         }
      }
   };
   this.ccNext = function()
   {
      if(true)
      {
'''+body+F['_22'][j:]
    r('_22','      this.setup();\n','      this.setup();\n      for(var cu in this.units)\n      {\n         if(this.units[cu].friend)\n         {\n            this.ccMade++;\n         }\n      }\n      if(this.level < 41)\n      {\n         cmStart(this);\n      }\n')
    r('_22','         this.cash += cash * 5;\n','         this.cash += cash * 5;\n         this.ccMined += cash;\n')
    # 23 control: what the hands do
    (mouse if T.PC else fingers)(r,cut,here)
    cut('_23','      if(this.cursorState == "superweapon")\n      {\n         this.parent.cash +=','      this.cursorState = "standard";\n      for(var _loc2_ in this.selected)','')
    # 24 hud
    r('_24','   this.MC.gotoAndStop(this.parent.team);\n','   this.MC.gotoAndStop(this.parent.team);\n   this.MC._x = %d;\n   this.MC._xscale = %g;\n   this.MC._yscale = %g;\n   this.MC.popup._x = %g;\n   this.MC.popup._xscale = %g;\n   this.MC.popup._yscale = %g;\n'%(T.HX,T.S*100,T.S*100,(T.OX-T.HX)/T.S,100/T.S,100/T.S))
    for f in ['pressRestart','pressQuit','pressResume']: r('_24',f'   this.{f} = function()\n   {{\n',f'   this.{f} = function()\n   {{\n      ccClose();\n')
    # 27 panel: centre, keep keyboard closed, game speed
    r('_27','   this.MC.parent = this;\n','   this.MC.parent = this;\n   this.MC._x = %d;\n'%T.OX)
    cut('_27','            if(String(Selection.getFocus())','            this.MC.splash.side_good.start_button.gotoAndStop("active");','')
    r('_27','      this.game.handle();\n','''      ccAcc += ccSpeeds[CC.speed];
      while(ccAcc >= 1)
      {
         ccAcc--;
         this.game.handle();
      }
''')
    r('_27','      this.MC.gotoAndStop(this.state);\n','      this.MC.gotoAndStop(this.state);\n      if(this.state == "movie" && !this.MC.ccb)\n      {\n         var bk = this.MC.attachMovie("cc_dim","ccb",-16384);\n         bk._x = -%d;\n      }\n      this.MC.ccb._visible = this.state == "movie";\n'%T.OX)
    r('_27','            this.level = _loc3_ - 1;\n','            this.level = _loc3_ - 1;\n            ccUnlock(Number(_loc3_));\n            ccSave();\n')
    # 28 boot
    r('_28','SCREENX = 600;',f'SCREENX = {T.W};');r('_28','SCREENX2 = 300;',f'SCREENX2 = {T.W//2};')
    r('_28','initDialogue();\n','ccInit();\ninitDialogue();\n')
    r('_28','   panel.handle();\n','   panel.handle();\n   ccFrame();\n')
    core(F,r)
    extras(F,r)
    sound(F,r,T)
    fast(F,r,cut,here,T)
    debug(F,r,cut)
    soft(F,r,T)
    two(F,r)
    own={n:open(f'{here}/{n}').read() for n in ('fast.as','match.as','miner.as','extras.as','arms.as','tech.as','soft.as','trap.as','bases.as','brain.as','missions.as','skirmish.as','twin.as','debug.as','roll.as','online.as')+('pc/hands.as',)*T.PC}
    # phone and desktop play the same match: nothing in the rules may ask which of the two it is
    for n,t in list(own.items())[1:13]+[(n,F[n]) for n in ('_5','_6','_7','_12','_13','_14','_15','_16','_17','_18','_19','_22')]: assert 'ccPC' not in t,f'{n} asks for ccPC'
    F['_28']=''.join(own.values())+open(cc).read()+F['_28']
    for n,s in F.items(): open(f'{D}/DoAction{n}.as','w').write(s if n=='_26' else T.tok(s))   # 26 holds the maps, and those letters mean something else
def fingers(r,cut,here):
    """the phone's control: control.as"""
    cut('_23','      if(Key.isDown(27) || MOUSEDOWN','      this.UP = Key','''      if(Key.isDown(27))
      {
         ccPause();
         return undefined;
      }
''')
    cut('_23','      this.posX = Math.round(limit(_xmouse','      if(MOUSESCROLL > 0)','      this.ccPos();\n      this.ccEdges();\n')
    cut('_23','      if(this.dblClickCount)\n      {\n         this.dblClickCount--;','      if(this.FIRE || ASnative','''      this.activeTarget = false;
      if(this.advancedCursorState)
      {
         this.cursorState = this.advancedCursorState;
      }
      else if(this.parent.construction.buildingSite)
      {
         this.cursorState = "standard";
      }
      else if(TOUCHING && ccG.m == "map" && !this.isDragging)
      {
         this.doCursor();
      }
      if(this.isDragging)
      {
         this.doDrag();
      }
      this.doSquads();
      this.ccRallyDraw();
      ccBoxShow(this);
''')
    cut('_23','      if(_xmouse < SCREENX - this.parent.arena.viewWidth)\n      {\n         this.cursorState = "standard";\n      }\n      this.updateCursor','      this.updateCursor','')
    r('_23','      this.cursorMC._x = _xmouse;\n      this.cursorMC._y = _ymouse;\n','''      this.cursorMC._visible = this.advancedCursorState != false;
      this.cursorMC._x = (PX - @HX@) / @S@;
      this.cursorMC._y = PY / @S@;
''')
    cut('_23','   this.doConfirmedPress = function()','   this.doDblClick = function()',open(here+'/control.as').read())
def mouse(r,cut,here):
    """the desktop's control: pc/control.as. What it does with whatever lies under the pointer (doCursor) is the same in both"""
    cut('_23','   this.doConfirmedPress = function()','   this.doDrag = function(firsttime)','')
    # over the black bars beside the game the pointer stays at its edge
    r('_23','      this.cursorMC._x = _xmouse;\n      this.cursorMC._y = _ymouse;\n','      this.cursorMC._x = limit(_root._xmouse,0,SCREENX - 6);\n      this.cursorMC._y = limit(_root._ymouse,0,SCREENY - 6);\n')
    cut('_23','   this.handle = function()','   this.doCursor = function()',open(here+'/pc/control.as').read())
    # 28 each press and release is kept with its place until the control's turn: a quick click is over before that
    r('_28','   MOUSEDOWN = true;\n','   MOUSEDOWN = true;\n   ccEvent("down");\n')
    r('_28','   MOUSEDOWN = false;\n};','   MOUSEDOWN = false;\n   ccEvent("up");\n};')
    # 2 some hints depend on which mouse buttons are used for what
    r('_2','   var _loc2_ = this.dialogueStore[id];\n','   var _loc2_ = this.dialogueStore[id];\n   if(CC.classic && this.dialogueStore[id + "_c"].length)\n   {\n      _loc2_ = this.dialogueStore[id + "_c"];\n   }\n')
def two(F,r):
    """A match between two people: twin.as (ccTwo, the match itself) and roll.as (ccMir, what is on the screen). Both are off otherwise."""
    # ---- the twin: the same rules from either side, and nothing that only a screen needs ----
    r('_22','      this.construction = new Construction(this);\n','      this.construction = new Construction(this);\n      if(ccTwo)\n      {\n         ccTwinQuiet(this);\n      }\n')
    # a person's troops shoot at what they meet, but not at every shed; the computer's look for something to do by themselves
    r('_22','                  if(!(this.friend && !this.ccC && !_loc3_.stats.weapon))','                  if(!((this.friend || ccTwo) && !this.ccC && !_loc3_.stats.weapon))')
    r('_19','   if(!this.friend)\n   {\n      if(!target)\n','   if(!this.friend && !ccTwo && !ccMir)\n   {\n      if(!target)\n')
    r('_19','         if(!this.friend && !this.hal)\n','         if(!this.friend && !this.hal && !ccTwo)\n')
    r('_18','this.target.friend && this.target.stats.carrier)','(ccTwo ? this.target.team == this.parent.team : this.target.friend) && this.target.stats.carrier)')
    r('_15','      if((this.friend || this.team == this.type.substr(3)) && this.parent.active)\n','      if((this.friend || ccTwo || this.team == this.type.substr(3)) && this.parent.active)\n')
    # when both last headquarters fall in the same turn, the first one decides
    r('_15','      if(this.friend && this.stats.isHQ)\n      {\n         this.parent.lose();\n','      if(ccTwo && !this.parent.active)\n      {\n         return undefined;\n      }\n      if(this.friend && this.stats.isHQ)\n      {\n         this.parent.lose();\n')
    r('_22','      if(!(this.count % 320))\n','      if(!ccTwo && !(this.count % 320))\n')
    r('_22','         this.cashOppo += cash * 5 * (this.ccBonus ? this.ccBonus : 1);\n','         this.cashOppo += cash * 5 * (this.ccBonus ? this.ccBonus : 1);\n         if(ccTwo)\n         {\n            this.ccMinedOppo += cash;\n         }\n')
    r('_22','      if(this.weapons.length > 50)\n      {\n         return undefined;\n      }\n','      if(this.weapons.length > 50)\n      {\n         return undefined;\n      }\n      if(ccTwo)\n      {\n         ccNote("shot",shooter.ccId,type,x,y,tx,ty,target.ccId);\n      }\n')
    r('_22','   this.launchSuperweapon = function(x, y)\n   {\n','   this.launchSuperweapon = function(x, y)\n   {\n      if(ccTwo)\n      {\n         ccNote("nuke",x,y);\n      }\n')
    r('_5','      if(cfNear(this.parent.arena,this.posX,this.posY / 2,60) || cfNear(this.parent.arena,this.targetX,this.targetY / 2,60))\n','      if(!ccTwo && (cfNear(this.parent.arena,this.posX,this.posY / 2,60) || cfNear(this.parent.arena,this.targetX,this.targetY / 2,60)))\n')
    r('_5','      this.draw();\n','      if(!ccTwo)\n      {\n         this.draw();\n      }\n')
    r('_19','      this.draw();\n','      if(!ccTwo)\n      {\n         this.draw();\n      }\n')
    # a turret looks round while it waits: in its drawing, or in the twin, which draws nothing
    r('_15','      this.engageEnemy();\n      this.draw();\n','      this.engageEnemy();\n      if(ccTwo)\n      {\n         ccIdle(this);\n      }\n      else\n      {\n         this.draw();\n      }\n')
    i=F['_15'].index('         if(!(this.count % 4) && this.blink && ');j=F['_15'].index('            if(this.angle < 0)\n            {\n               this.angle += 1;\n            }\n         }\n',i)
    F['_15']=F['_15'][:i]+'         if(!ccMir)\n         {\n            ccIdle(this);\n         }\n'+F['_15'][j+len('            if(this.angle < 0)\n            {\n               this.angle += 1;\n            }\n         }\n'):]
    r('_15','         if(!this.MCsprite.building.smoke)\n','         if(!ccTwo && !this.MCsprite.building.smoke)\n')
    # sparks at the drill are something the screen has to know about
    for v,n in (('true',1),('false',3)): r('_18',f'this.parent.MCsprite.unit.sparks._visible = {v};\n',f'this.parent.MCsprite.unit.sparks._visible = this.parent.ccSpark = {v};\n',n)
    # ---- the screen of an online match: its troops and buildings take no tiles, that is the twin's business ----
    r('_19','   this.setBlock = function(x, y)\n   {\n','   this.setBlock = function(x, y)\n   {\n      if(ccMir)\n      {\n         this.tilePos = {x:x,y:y};\n         return undefined;\n      }\n')
    r('_19','   this.freeBlock = function()\n   {\n','   this.freeBlock = function()\n   {\n      if(ccMir)\n      {\n         return undefined;\n      }\n')
    r('_15','   this.setBlock = function(reveal)\n   {\n','   this.setBlock = function(reveal)\n   {\n      if(ccMir)\n      {\n         return undefined;\n      }\n')
    r('_15','   this.freeBlock = function(explode)\n   {\n','   this.freeBlock = function(explode)\n   {\n      if(ccMir)\n      {\n         return undefined;\n      }\n')
    r('_15','   if(ccBig && this.stats.isHQ && this.parent.ccBase)\n','   if(ccBig && this.stats.isHQ && this.parent.ccBase && !ccMir)\n')
    r('_22','   this.handle = function()\n   {\n      if(this.ccStop && this.active)\n','   this.handle = function()\n   {\n      if(ccMir)\n      {\n         ccRollTurn(this);\n         return undefined;\n      }\n      if(this.ccStop && this.active)\n')
    r('_11','         else if(v < 100)\n         {\n            c[t.y] = v + g;\n','         else if(v < 100 && !ccMir)\n         {\n            c[t.y] = v + g;\n')
    # there the blast only shows; what it does comes from the twin
    r('_22','      this.parent.sfx.play("INT_superweapon");\n','      this.parent.sfx.play("INT_superweapon");\n      if(ccMir)\n      {\n         return undefined;\n      }\n')
    a='      if(!this.constructingBuilding.active)\n      {\n         this.cancel(this.constructingBuilding,true);\n      }\n';z='      this.construct(this.constructingUnit);\n'
    i=F['_12'].index(a);j=F['_12'].index(z,i)+len(z);yard=F['_12'][i:j]
    F['_12']=F['_12'][:i]+'      if(ccMir)\n      {\n         ccMirYard(this);\n      }\n      else\n      {\n'+''.join('   '+l+'\n' for l in yard.splitlines())+'      }\n'+F['_12'][j:]
    r('_27','      ccAcc += ccSpeeds[CC.speed];\n','      ccAcc += ccMir ? 1 : ccSpeeds[CC.speed];\n')
def sound(F,r,T):
    """Music and effects each on a clip of their own, so that each has its own volume."""
    r('_25','   this.sound = new Sound(this.MC);\n','   this.sound = new Sound(this.MC);\n   this.MCm = this.parent.MC.attachMovie("soundFX","soundMusic",5);\n   this.soundM = new Sound(this.MCm);\n   this.ccOff = false;\n   this.ccVol = function()\n   {\n      this.sound.setVolume(this.ccOff ? 0 : ccVolume("sfx"));\n      this.soundM.setVolume(this.ccOff ? 0 : ccVolume("mus"));\n   };\n   this.ccVol();\n')
    # what the player's own touches sound like comes before the noise of battle, which can be ten turns behind
    r('_25','   this.buffer = new Array();\n','   this.buffer = new Array();\n   this.ccFirst = new Array();\n')
    r('_25','      var _loc2_ = this.buffer.shift();\n','      var _loc2_ = this.ccFirst.length ? this.ccFirst.shift() : this.buffer.shift();\n')
    r('_25','   this.play = function(what)\n   {\n','   this.play = function(what)\n   {\n      if(what.substr(0,10) == "INT_cursor" || what == "INT_invalid" || what == "INT_breakground")\n      {\n         this.ccFirst.push(String(what));\n         return undefined;\n      }\n')
    r('_25','      this.MC.gotoAndPlay(what);\n','      if(what.substr(0,5) == "music")\n      {\n         this.MCm.gotoAndPlay(what);\n      }\n      else\n      {\n         this.MC.gotoAndPlay(ccXSound(what));\n      }\n')
    r('_25','      this.sound.setVolume(Number(!onOrOff) * 100);\n','      this.ccOff = onOrOff ? true : false;\n      this.ccVol();\n')
    # the films' own effects follow the effects slider; their music comes from the music clip (build.py)
    r('_27','         this.MC.movieholder.attachMovie(','         new Sound(this.MC.movieholder).setVolume(ccVolume("sfx"));\n         this.MC.movieholder.attachMovie(')
    r('_24',f'   this.MC._x = {T.HX};\n',f'   this.MC._x = {T.HX};\n   ccKeysNew(this);\n')
def soft(F,r,T):
    """Soft fog, the satellite's pulse and the bear trap: soft.as and trap.as. All of it asks for a skirmish first."""
    # whoever moves or is built looks round
    r('_19','         cbSee(this.parent.ccEye[this.team],x,y,this.stats.spread);\n      }\n','         cbSee(this.parent.ccEye[this.team],x,y,this.stats.spread);\n      }\n      if(this.parent.ccFog && this.active)\n      {\n         ccStamp(this.parent,this.team,x,y,ccSoftEye(this));\n         if(this.ccShotT > this.parent.count)\n         {\n            ccShotAt(this.parent,this);\n         }\n      }\n')
    # whoever fires is seen by those he fires at
    r('_22','   this.fireWeapon = function(shooter, type, x, y, tx, ty, target)\n   {\n','   this.fireWeapon = function(shooter, type, x, y, tx, ty, target)\n   {\n      if(this.ccFog)\n      {\n         ccShot(this,shooter,target);\n      }\n')
    r('_15','               cbSee(this.parent.ccEye[this.team],_loc3_,_loc2_,this.stats.spread);\n            }\n','               cbSee(this.parent.ccEye[this.team],_loc3_,_loc2_,this.stats.spread);\n               ccStamp(this.parent,this.team,_loc3_,_loc2_,ccSoftEye(this));\n            }\n')
    # a satellite does not lift a skirmish's fog
    r('_22','      this.arena.shroud.active = !(_loc7_ && !this.powerLow);\n','      this.arena.shroud.active = ccSkOn || !(_loc7_ && !this.powerLow);\n')
    # the computer believes in a lost building until somebody looks
    r('_15','         this.parent.ccTally(this);\n      }\n      this.MC.removeMovieClip();\n','         this.parent.ccTally(this);\n      }\n      ccSoftLost(this);\n      this.MC.removeMovieClip();\n')
    # power plants speed up the player's sidebar as they do the computer's (match.as)
    r('_12','      var _loc3_ = this.speed;\n','      var _loc3_ = ccSpeed(this.parent,this.parent.parent.team,this.speed);\n')
    r('_12','      _loc3_ = Math.ceil(_loc3_);\n','      _loc3_ = ccWhole(this.parent,_loc3_);\n')
    r('_12','Math.ceil(_loc3_ / item.constructionTime * item.cost)','ccDue(item,item.progress,_loc3_)')
    # nothing to see and nothing to hear in the dark
    r('_22','      if(!this.parent.arena.onDisplay(this))\n','      if(!this.parent.arena.onDisplay(this) || !ccShown(this.parent,this))\n')
    r('_23','            if(this.parent.buildings[_loc2_].checkForHit(this.posX,this.posY))\n','            if(this.parent.buildings[_loc2_].checkForHit(this.posX,this.posY) && ccShown(this.parent,this.parent.buildings[_loc2_]))\n')
    # a vehicle in a trap goes nowhere, whatever it is told; arriving on a tile springs one
    r('_18','      this.target = this.parent.target;\n','      this.target = this.parent.target;\n      if(this.parent.ccHeld && ccHeld(this.parent))\n      {\n         return undefined;\n      }\n')
    r('_18','      this.progress = 0;\n      this.path.shift();\n','      this.progress = 0;\n      this.path.shift();\n      if(this.parent.parent.ccTraps.length)\n      {\n         ccTrapStep(this.parent);\n      }\n')
    # one Scout, tapped again, sets a trap; an engineer can be sent to a vehicle in one
    r('_23','               if(this.activeTarget.selected)\n               {\n','               if(ccSkOn && this.selected.length == 1 && this.activeTarget == this.selected[0] && this.activeTarget.type.substr(0,2) == "US")\n               {\n                  this.cursorState = "deploy";\n                  return undefined;\n               }\n               if(this.activeTarget.selected)\n               {\n')
    r('_23','this.activeTarget.stats.repairable && this.activeTarget.healthPerc < 100)','(this.activeTarget.stats.repairable && this.activeTarget.healthPerc < 100 || this.activeTarget.ccHeld))')
    if not T.PC: r('_23','               t.selected = !t.selected;\n               L.parent.sfx.play("INT_cursor_select");\n','               t.selected = !t.selected;\n               L.parent.sfx.play("INT_cursor_select");\n               ccTrapHint(L,t);\n')
def debug(F,r,cut):
    """The debug mode behind the code beeblebrox: see debug.as."""
    r('_27','         this.MC.splash.bottom.code.result = "TESTMODE";\n         TESTMODE = true;\n','         TESTMODE = true;\n         CHEATMODE = true;\n')
    r('_27','   this.enterCode = function(code)\n   {\n','   this.enterCode = function(code)\n   {\n      // a phone keyboard starts with a capital\n      code = code.toLowerCase();\n')
    r('_27','      if(code == "1337")\n      {\n','      if(code == "beeblebrox")\n      {\n         _loc3_ = "cheatDebug";\n      }\n      if(code == "1337")\n      {\n         TESTMODE = false;\n         CHEATMODE = false;\n')
    r('_27','      return this.cheatCashup || ','      return TESTMODE || this.cheatCashup || ')
    # its old keys for another level go by the same list: a level that does not exist would never finish loading
    r('_26','               this.sfx.play("cheater");\n               this.levelUp();\n               this.crackcount = 5;\n','               this.crackcount = 5;\n               ccDbLevel(this,1);\n               return undefined;\n')
    cut('_26','               this.sfx.play("cheater");\n               this.currentLevel -= 2;\n','            }\n            if(Key.isDown(111))','               this.crackcount = 5;\n               ccDbLevel(this,-1);\n               return undefined;\n')
    r('_26','   this.levelUp = function()\n   {\n','   this.levelUp = function()\n   {\n      ccDbHome(this);\n')
    r('_22','   this.handle = function()\n   {\n      this.count++;\n','   this.handle = function()\n   {\n      if(this.ccStop && this.active)\n      {\n         ccDbStill(this);\n         return undefined;\n      }\n      this.count++;\n')
    r('_22','      this.ccLost = 0;\n','      this.ccStop = false;\n      this.ccLost = 0;\n')
    # while time is held the menu offers everything, and nothing is worked on
    r('_12','      if(this.buildingSite && !this.shortcuts[this.buildingSite.type].active)\n','      if(this.parent.ccStop)\n      {\n         ccDbMenu(this);\n      }\n      if(this.buildingSite && !this.shortcuts[this.buildingSite.type].active)\n')
    r('_12','         var al = o.disabled || busy ? 50 : 100;\n','         var al = (o.disabled || busy) && !this.parent.ccStop ? 50 : 100;\n')
    r('_12','         item.MC.progress.gotoAndStop(100);\n         return undefined;\n      }\n','         item.MC.progress.gotoAndStop(100);\n         return undefined;\n      }\n      if(this.parent.ccStop)\n      {\n         return undefined;\n      }\n')
def extras(F,r):
    """The skirmish extras: every hook asks ccSkOn first, so the story missions run as before. See extras.as."""
    r('_22','   this.level = level;\n','   this.level = level;\n   ccSkOn = level > 40;\n   ccBig = ccSkOn && ccMaps[level - 41].big == true;\n')
    # numbers of units and buildings
    r('_17','   this.constructionTime = this.cost;\n','   if(ccSkOn)\n   {\n      ccXUnit(this);\n   }\n   this.constructionTime = this.cost;\n')
    r('_14','   if(this.parent.friend)\n   {\n      if(this.parent.parent.parent.parent.cheatFirepower','   if(ccSkOn)\n   {\n      ccXBuild(this);\n   }\n   if(this.parent.friend)\n   {\n      if(this.parent.parent.parent.parent.cheatFirepower')
    r('_17','      this.disabled = total >= this.max;','      this.disabled = total >= this.max + (this.ccUp ? this.ccUp : 0);')
    # an engineer takes two places in a transport, and a loaded one shows how full it is
    r('_19','         if(this.target.stats.contents.length >= this.target.stats.capacity)\n','         if(!ccFits(this.target,this))\n')
    r('_23','this.activeTarget.stats.carrier && this.activeTarget.stats.contents.length < this.activeTarget.stats.capacity)','this.activeTarget.stats.carrier)')
    r('_23','if(this.selected[_loc2_].stats.carriable)','if(this.selected[_loc2_].stats.carriable && ccFits(this.activeTarget,this.selected[_loc2_]))')
    # the build menu: the scout right after the first soldiers
    r('_12','new Array("A","B","C",','new Array("A","S","B","C",')
    r('_12','      this.shortcuts.BL_evil.active = false;\n','      this.shortcuts.BL_evil.active = false;\n      if(ccSkOn)\n      {\n         ccXMenu(this);\n      }\n')
    # a Switch Fighter lands when it rests, not in the middle of a fight, where every laser could reach it
    r('_18','         if(this.still > 20 && ','         if(this.still > 20 && !(ccSkOn && this.parent.weaponCharge && this.stats.transformer) && ')
    # crates: anyone on the ground may take one, and the money goes to his side
    r('_18','      if(this.parent.friend && !this.parent.stats.flying)\n','      if((this.parent.friend || ccSkOn) && !this.parent.stats.flying)\n')
    r('_18','               if(this.parent.friend)\n               {\n                  this.checkCollect();\n','               if(this.parent.friend || ccSkOn)\n               {\n                  this.checkCollect();\n')
    r('_19','         this.parent.cash += _loc3_;\n','         if(ccSkOn)\n         {\n            ccXGift(collectee,_loc3_);\n         }\n         else\n         {\n            this.parent.cash += _loc3_;\n         }\n')
    # the driller pays by the crystals under it and leaves bare ground bare
    r('_15','            this.parent.cashUp(this.stats.revenue,this);\n            this.refine();\n','            var pay = ccXRevenue(this);\n            if(pay)\n            {\n               this.parent.cashUp(pay,this);\n               this.refine();\n            }\n')
    r('_15','            this.parent.arena.baits[_loc3_][_loc2_] = 10;\n','            if(!ccSkOn || this.parent.arena.baits[_loc3_][_loc2_])\n            {\n               this.parent.arena.baits[_loc3_][_loc2_] = 10;\n            }\n')
def core(F,r):
    """Rules shared by every mode: repeatable random numbers, ids, one order list, the computer commander."""
    # repeatable random numbers wherever the rules use them; looks and sounds keep Flash's own
    r('_12','0.125 * random(8)','0.125 * ccRnd(8)')
    r('_15','this.count = random(1000);','this.count = ccRnd(1000);')
    r('_15','0.125 * random(8)','0.125 * ccRnd(8)')
    F['_16']=F['_16'].replace('random(','ccRnd(')
    F['_17']=F['_17'].replace('random(','ccRnd(')
    r('_18','         this.increment = this.oincrement / 1.5;\n','         this.increment = ccTechPace(this.parent,this.oincrement / 1.5);\n')
    r('_18','         this.increment = this.oincrement;\n','         this.increment = ccTechPace(this.parent,this.oincrement);\n')
    r('_18','Math.random()','ccRndF()',2)
    F['_18']=F['_18'].replace('(random(3) + 1)','(RANDOM3 + 1)').replace('random(','ccRnd(').replace('RANDOM3','random(3)')
    r('_19','angle = random(16) * 0.0625;','angle = ccRnd(16) * 0.0625;')
    r('_19','this.count = random(1000);','this.count = ccRnd(1000);')
    r('_19','- random(20);','- ccRnd(20);')
    r('_22','this.buildings[random(this.buildings.length)]','this.buildings[ccRnd(this.buildings.length)]')
    r('_22','this.blink = 10 + random(4);','this.blink = 10 + ccRnd(4);')
    r('_22','fireWeapon(this,this.stats.weapon,','fireWeapon(this,ccArmGun(this,target),')
    r('_22','+ random(this.stats.maxWeaponCharge);','+ ccRnd(this.stats.maxWeaponCharge);')
    # ids and owners
    r('_19','   this.stats = new UnitStats(this);\n','   this.ccId = ++this.parent.ccIds;\n   this.parent.ccAll[this.ccId] = this;\n   this.ccC = this.parent.ccB[this.team].yard ? true : false;\n   this.stats = new UnitStats(this);\n')
    r('_15','   this.stats = new BuildingStats(this);\n','   this.ccId = ++this.parent.ccIds;\n   this.parent.ccAll[this.ccId] = this;\n   this.stats = new BuildingStats(this);\n')
    r('_19','      this.active = false;\n      this.MC.removeMovieClip();\n','      this.active = false;\n      delete this.parent.ccAll[this.ccId];\n      this.MC.removeMovieClip();\n')
    r('_15','      this.active = false;\n','      this.active = false;\n      delete this.parent.ccAll[this.ccId];\n')
    # what each side has explored
    r('_19','         this.parent.arena.shroud.reveal(x,y,this.stats.spread);\n      }\n','         this.parent.arena.shroud.reveal(x,y,this.stats.spread);\n      }\n      if(this.parent.ccEye[this.team].seen)\n      {\n         cbSee(this.parent.ccEye[this.team],x,y,this.stats.spread);\n      }\n')
    r('_15','            if(reveal)\n            {\n','            if(this.parent.ccEye[this.team].seen)\n            {\n               cbSee(this.parent.ccEye[this.team],_loc3_,_loc2_,this.stats.spread);\n            }\n            if(reveal)\n            {\n')
    # commanded units wait for orders instead of wandering
    r('_16','   this.handle = function()\n   {\n','   this.handle = function()\n   {\n      if(this.parent.ccC)\n      {\n         return undefined;\n      }\n')
    r('_22','         if(target && this.hal && !(target.isBuilding && target.stats.weapon))','         if(target && this.hal && !this.ccC && !(target.isBuilding && target.stats.weapon))')
    r('_22','               if(_loc3_.stats.threat >= _loc4_)\n','               var _loc7_ = this.ccC ? cbThreat(this,_loc3_) : ccArmThreat(this,_loc3_);\n               if(_loc7_ >= _loc4_)\n')
    r('_22','                  if(!(this.friend && !_loc3_.stats.weapon))','                  if(!(this.friend && !this.ccC && !_loc3_.stats.weapon))')
    r('_22','                        target = _loc3_;\n                        _loc4_ = target.stats.threat;\n','                        target = _loc3_;\n                        _loc4_ = _loc7_;\n')
    r('_22','                     if(_loc2_.stats.threat >= _loc4_)\n','                     var _loc8_ = this.ccC ? cbThreat(this,_loc2_) : ccArmThreat(this,_loc2_);\n                     if(_loc8_ >= _loc4_)\n')
    r('_22','                           target = _loc2_;\n                           _loc4_ = target.stats.threat;\n','                           target = _loc2_;\n                           _loc4_ = _loc8_;\n')
    r('_19','         this.parent.ccAlert(this);\n','         this.parent.ccAlert(this);\n         this.ccHurtT = this.parent.count;\n         cbFelt(this,weapon.shooter);\n')
    r('_15','         this.parent.ccAlert(this);\n','         this.parent.ccAlert(this);\n         cbFelt(this,weapon.shooter);\n')
    # the turn: orders and commanders run once the person's input has been read
    r('_22','      this.uniqid = 1;\n','      this.uniqid = 1;\n      ccMatchInit(this);\n')
    r('_22','      this.control.handle();\n','      this.control.handle();\n      ccTurn(this);\n')
    r('_22','      this.powerChargeOppo = 0;\n','      this.powerChargeOppo = this.ccEven ? 50 : 0;\n')
    r('_22','         this.cashOppo += cash * 5;\n','         this.cashOppo += cash * 5 * (this.ccBonus ? this.ccBonus : 1);\n')
    # skirmish levels: their own setup, no intro film, a mission's map
    r('_22','   this.outcome = this.stats.outcome;\n','   this.outcome = this.stats.outcome;\n   if(this.level > 40)\n   {\n      this.setup = ccSkSetup;\n      this.outcome = ccSkOutcome;\n   }\n')
    r('_22','   if(!BUILDMODE)\n   {\n      var _loc26_ = this.parent.parent;\n','   if(!BUILDMODE && this.level < 41)\n   {\n      var _loc26_ = this.parent.parent;\n')
    r('_22','   else\n   {\n      this.init();\n   }\n','   else\n   {\n      this.parent.level = this;\n      this.init();\n   }\n')
    # skirmish: the superweapon follows the setup screen, for both sides
    r('_12','         if(this.parent.level != 10 && this.parent.level != 20)\n','         if(this.parent.level != 10 && this.parent.level != 20 && this.parent.level < 41)\n')
    r('_12','      if(this.buildingSite && !this.shortcuts[this.buildingSite.type].active)\n','      if(this.parent.ccSkirmish && !this.parent.ccSuper)\n      {\n         this.shortcuts.UK_good.active = false;\n         this.shortcuts.UK_evil.active = false;\n      }\n      if(this.buildingSite && !this.shortcuts[this.buildingSite.type].active)\n')
    # skirmish: both sides repair by order and pay the same, and keep the same unit limits
    r('_15','            if(this.repairing || !this.friend && (','            if(this.repairing || !this.friend && !this.parent.ccSkirmish && (')
    r('_15','               if(this.friend && this.parent.cash >= _loc2_ ||','               if(this.parent.ccSkirmish && this.stats.isHQ)\n               {\n                  _loc2_ = 5;\n               }\n               if(this.friend && this.parent.cash >= _loc2_ ||')
    r('_15','            if(this.parent.construction.shortcuts[_loc2_].total < this.parent.construction.shortcuts[_loc2_].max)\n','            if(ccRoom(this.parent,_loc2_,this.team))\n')
    # a miner in skirmish unloads at its headquarters, not wherever its way home is closed
    r('_18','         if(this.stats.miner && this.headingHome || ','         if(this.parent.parent.ccSkirmish && this.stats.miner && this.headingHome && ccAway(this.stats.home,this.parent))\n         {\n            this.hesitate = 20;\n            this.returnHome();\n            return undefined;\n         }\n         if(this.stats.miner && this.headingHome || ')
    r('_19','      this.target.health = this.target.stats.maxHealth;\n      this.target.MCsprite.unit.smoke.removeMovieClip();\n      this.target.MCsprite.building.smoke.removeMovieClip();\n      this.target.healthPerc = 100;\n','      ccMended(this.parent,this.target);\n')
    # a miner that is sent somewhere goes at once and does not look for crystals of its own first (ccLeave in match.as)
    r('_18','         if(!this.target && !this.parent.stats.carrier)\n','         if(this.ccGo)\n         {\n            this.ccGo = false;\n            this.hesitate = 0;\n         }\n         else if(!this.target && !this.parent.stats.carrier)\n')
    r('_18','      if(this.stats.bait && this.feeding)\n','      if(this.stats.bait && this.feeding && !(this.npath && this.ccGo))\n')
    # a skirmish miner keeps to its box (miner.as)
    r('_18','      bait = bait && this.stats.bait;\n','      bait = bait && this.stats.bait;\n      if(bait && this.parent.ccBox)\n      {\n         ccGraze(this);\n         return undefined;\n      }\n')
    r('_18','               this.voyage(this.lastFed.x,this.lastFed.y,false,false);\n','               if(this.parent.ccBox)\n               {\n                  ccGraze(this);\n               }\n               else\n               {\n                  this.voyage(this.lastFed.x,this.lastFed.y,false,false);\n               }\n')
    r('_18','         if(this.parent.stats.boomerang)\n         {\n            this.returnHome();\n','         if(this.parent.ccBox && !this.feeding && !this.headingHome)\n         {\n            ccGraze(this);\n         }\n         if(this.parent.stats.boomerang)\n         {\n            this.returnHome();\n')
    # one that looks for crystals by itself, after an order to come home for example, gets its box where it finds them
    r('_18','            this.feeding = true;\n         }\n      }\n      else if(!manual && bait)\n','            this.feeding = true;\n            if(ccSkOn && bait)\n            {\n               this.parent.ccBox = ccBoxRound(this.parent.parent,this.parent.team,_loc7_.x,_loc7_.y,new Array());\n            }\n         }\n      }\n      else if(!manual && bait)\n')
    # a new one waits at the headquarters for its order, as it always did, so it has none yet
    r('_19','      this.nav.npath = false;\n','      this.nav.npath = false;\n      this.ccBox = false;\n')
    # an engineer cannot take a headquarters in skirmish: it has to be destroyed
    r('_18','            if(this.target.team != this.parent.team)\n            {\n','            if(this.target.team != this.parent.team && this.parent.parent.ccSkirmish && this.target.stats.isHQ)\n            {\n               this.parent.target = false;\n               return true;\n            }\n            if(this.target.team != this.parent.team)\n            {\n')
    r('_23','               if(this.activeTarget.isBuilding)\n               {\n                  for(_loc2_ in this.selected)','               if(this.activeTarget.isBuilding && !(this.parent.ccSkirmish && this.activeTarget.stats.isHQ))\n               {\n                  for(_loc2_ in this.selected)')
    # ---- the big map and its rules (map5.py, bases.as) ----
    q=lambda s:s.replace('\\','\\\\').replace("'","\\'").replace('"','\\"')
    r('_26',',ending:0}',',map50:"'+q(map5.text(F['_26'],F['_3']))+'".split("",10000),map51:"'+q(map5.text(F['_26'],F['_3'],map4.ROWS))+'".split("",10000),ending:0}')
    # its lowest rows lie deeper than Flash lets a clip be taken away again
    # above the upper edge of the map this went below 0, and Flash never removes a clip from down there: rockets and explosions stayed
    r('_11','      var _loc2_ = Math.ceil((x + y * 2880) / 10);\n','      var _loc2_ = max(1,ccBig ? Math.ceil((x + y * 3840) / 16) : Math.ceil((x + y * 2880) / 10));\n')
    # home bases come last in the build menu, so that nothing moves when they can be had
    r('_12','   this.gap = 5;\n','   if(ccBig)\n   {\n      this.options.push(this.options.shift());\n      this.options.push(this.options.shift());\n   }\n   this.gap = 5;\n')
    # more than one base: each knows its way to the crystals, and only the last one ends the match
    r('_15','   this.pain();\n}','   if(ccBig && this.stats.isHQ && this.parent.ccBase)\n   {\n      ccBaseNew(this.parent,this);\n   }\n   this.pain();\n}')
    r('_15','      if(this.friend && this.stats.isHQ)\n      {\n         this.parent.lose();\n','      if(ccBig && this.stats.isHQ && ccBaseGone(this.parent,this))\n      {\n         return undefined;\n      }\n      if(this.friend && this.stats.isHQ)\n      {\n         this.parent.lose();\n')
    r('_18','   this.returnHome = function()\n   {\n','   this.returnHome = function()\n   {\n      if(ccBig && this.stats.miner)\n      {\n         ccNear(this.parent);\n      }\n')
    r('_18','               if(!this.parent.stats.home.active ||','               if(ccBig)\n               {\n                  ccNear(this.parent);\n               }\n               if(!this.parent.stats.home.active ||')
    # crystals can be eaten up
    r('_18','- _loc2_,1,100);','- _loc2_,ccBig ? 0 : 1,100);')
    # a vehicle shot in the very turn it steps on to the next tile kept that tile for good: nobody could drive or build there again
    r('_19','   this.setBlock = function(x, y)\n   {\n      if(this.stats.obstruct)\n','   this.setBlock = function(x, y)\n   {\n      if(this.active && this.stats.obstruct)\n')
    # a building may be put down on our own troops: they do not take its tiles away when they leave
    r('_19','         this.parent.arena.tiles[this.tilePos.x][this.tilePos.y] = false;\n         this.parent.arena.tiles[x][y] = this;\n','         if(!ccBig || this.parent.arena.tiles[this.tilePos.x][this.tilePos.y] == this)\n         {\n            this.parent.arena.tiles[this.tilePos.x][this.tilePos.y] = false;\n         }\n         if(!ccBig || !this.parent.arena.tiles[x][y].isBuilding)\n         {\n            this.parent.arena.tiles[x][y] = this;\n         }\n')
    r('_19','      if(this.stats.obstruct)\n      {\n         this.parent.arena.tiles[this.tilePos.x][this.tilePos.y] = false;\n','      if(this.stats.obstruct && (!ccBig || this.parent.arena.tiles[this.tilePos.x][this.tilePos.y] == this))\n      {\n         this.parent.arena.tiles[this.tilePos.x][this.tilePos.y] = false;\n')
    # the map data moves into a function, so the setup screen can draw a map before a match starts
    i=F['_26'].index('   this.data = {');j=F['_26'].index('};\n',i)+3
    lit=F['_26'][i+len('   this.data = '):j]
    F['_26']='ccDat = false;\nfunction ccGameData()\n{\n   if(!ccDat)\n   {\n      ccDat = '+lit+'   }\n   return ccDat;\n}\n'+F['_26'][:i]+'   this.data = ccGameData();\n'+F['_26'][j:]
    k=re.search(r'function ascii2num\(char\)\n\{\n   var _loc3_ = (new Array\(.*?\));\n',F['_3'],re.S).group(1)
    F['_3']+='function ccAscii()\n{\n   return '+k+';\n}\n'

NB=[(0,-1,10),(1,-1,14),(1,0,10),(1,1,14),(0,1,10),(-1,1,14),(-1,0,10),(-1,-1,14)]
def neighbours():
    """The eight steps of the route finder, written out so a route costs no function calls."""
    o=[]
    for dx,dy,inc in NB:
        c={0:'0',1:'1',-1:'2'};X={0:'x',1:'x1',-1:'x2'}[dx];Y={0:'y',1:'y1',-1:'y2'}[dy];cx,cy=c[dx],c[dy]
        edge=' && '.join(e for e in ({1:'x < cols',-1:'x > 1'}.get(dx),{1:'y < rows',-1:'y > 1'}.get(dy)) if e)
        o.append(f'''         if({edge})
         {{
            k = g + {inc};
            q = t{cx}[{Y}];
            if((!q || k < q.g) && (fly || !m{cx}[{Y}]))
            {{
               w = {{x:{X},y:{Y},g:k,h:a{cx} + b{cy},p:n}};
               t{cx}[{Y}] = w;
               f = k + a{cx} + b{cy};
               if(Q[f]){{ E[f].n = w; }}
               else {{ Q[f] = w; }}
               E[f] = w;
               if(f < fm){{ fm = f; }}
               open++;
            }}
         }}''')
    return '\n'.join(o)
def fast(F,r,cut,here,T):
    """The parts that made every frame expensive, replaced. See fast.as, route.as, fog.as and swaps.as."""
    S={};name=None
    for l in open(f'{here}/swaps.as'):
        if l.startswith('//@ '): name=l[4:].strip();S[name]=''
        else: S[name]+=l
    # 3 the map's letters are looked up in a table instead of a list built anew for each
    i=F['_3'].index('function ascii2num(char)\n{\n')+len('function ascii2num(char)\n{\n');j=F['_3'].index('\n}\n',i)
    F['_3']=F['_3'][:i]+'   return cfCode(char);'+F['_3'][j:]
    # 4 radar: a ready-made picture, and blips drawn as one shape
    cut('_4','   var _loc6_ = new flash.geom.Matrix();\n','   this.handle = function()\n','   this.MC.attachBitmap(this.tileBitmap,0,true,false);\n   cfRadarPic(this);\n')
    cut('_4','   this.handle = function()\n','   this.ccPortal = function()\n','   this.handle = function()\n   {\n      cfRadarRun(this);\n   };\n')
    # 5 lasers without a filter
    cut('_5','      MC.lineStyle(3,_loc2_,100);\n','      this.dx = this.dy = 0;\n','      if(cfNear(this.parent.arena,this.posX,this.posY / 2,60) || cfNear(this.parent.arena,this.targetX,this.targetY / 2,60))\n      {\n         cfBeam(MC,this.posX,this.posY / 2,this.targetX,this.targetY / 2,_loc2_);\n      }\n')
    r('_5','   this.MC.swapDepths(this.parent.arena.getZ(this));\n','   this.MC.swapDepths(this.parent.arena.getZ(this.posX,this.posY + 100));\n')
    r('_5','      this.MC.swapDepths(this.parent.arena.getZ(this.posX,this.posY + 100));\n      this.MC._alpha','      if(this.type != "laser")\n      {\n         this.MC.swapDepths(this.parent.arena.getZ(this.posX,this.posY + 100));\n      }\n      this.MC._alpha')
    # 6 and 7 route finder and fog
    F['_6']=open(f'{here}/route.as').read().replace('@NEIGHBOURS@',neighbours())
    F['_7']=open(f'{here}/fog.as').read()
    # 10 and 11 the ground
    i=F['_10'].index('   var _loc2_ = this.parent.tileMC.getNextHighestDepth();\n')
    F['_10']=F['_10'][:i]+'   this.ccF = 1;\n   this.parent.ccG.add(this);\n}\n'
    r('_11','   this.scorchMC = this.MC.createEmptyMovieClip("scorch",-2);\n   this.scorchMC.cacheAsBitmap = true;\n','   this.ccX = 0;\n   this.ccY = 0;\n')
    cut('_11','   this.handle = function()\n','   this.getZ = function(x, y)\n',S['arena.handle'])
    cut('_11','   this.layoutTiles = function()\n','   this.closestAvailable = function(pos)\n',S['arena.tiles'])
    cut('_11','   this.doSnow = function()\n','   this.layoutTiles();\n}',S['arena.snow'])
    r('_11','      this.posY = this.MC._y = Math.round(- c.posY / 2 + this.viewHeight2);\n','      this.posY = this.MC._y = Math.round(- c.posY / 2 + this.viewHeight2);\n      this.ccX = this.posX;\n      this.ccY = this.posY;\n      this.ccG.look();\n')
    # 12 build icons: only those on offer, and only what changed
    r('_12','   this.qU = new Array();\n   this.doPrereq','   this.qU = new Array();\n   this.ccAct = new Array();\n   this.doPrereq')
    cut('_12','      this.overOption = false;\n','   this.scroll = function()\n',S['construction.icons'])
    r('_12','      this.buildings = 0;\n      this.units = 0;\n','      this.buildings = 0;\n      this.units = 0;\n      this.ccAct = new Array();\n')
    r('_12','            this[_loc4_]++;\n','            this[_loc4_]++;\n            this.ccAct.push(_loc3_);\n            _loc3_.ccA = 100;\n            _loc3_.ccGl = false;\n')
    # 13 the building being placed reads the map of taken tiles
    # 15 and 19 buildings and units
    cut('_15','   this.draw = function()\n','   this.checkForHit = function(',S['building.draw'])
    cut('_19','   this.draw = function()\n','   this.checkForHit = function(',S['unit.draw'])
    for n in ('_15','_19'): r(n,'      this.parent.arena.radar.addBlip(this);\n','')
    # 15, 19, 22, 5, 27 the pictures come from the original or the finer set; units and buildings can change clothes on the spot
    cut('_19','   this.MCsprite = this.MC.attachMovie("unit","unit",1);\n','   this.handle = function()',S['unit.dress'])
    cut('_15','   this.MCbaseplate = this.MC.attachMovie("baseplate","baseplate",1);\n','   this.MC._x = this.posX;\n',S['building.dress'])
    r('_15','   this.color = new Color(this.MCsprite.building);\n','')
    for n,x in (('_22','explosion'),('_22','superweapon'),('_5','weapon'),('_27','movie')): r(n,f'attachMovie("{x}",',f'attachMovie(cfFine("{x}"),')
    # 22 the turn's bookkeeping, burn marks, and giving pictures back at the end of a level
    cut('_22','   this.cleanup = function()\n','      var _loc12_ = this.powerLow;\n',S['level.cleanup'])
    cut('_22','      var _loc3_ = this.arena.scorchMC.attachMovie("scorch"','      if(pulse)\n','      this.arena.ccG.scorch(x,y / 2,false);\n')
    cut('_22','      _loc13_ = this.arena.scorchMC.attachMovie("superweapon_scorch"','      this.camera.shake += 200;\n','      this.arena.ccG.scorch(x,y / 2,true);\n')
    r('_22','      this.parent.sfx.play("INT_windscape_stop");\n','      this.parent.sfx.play("INT_windscape_stop");\n      this.arena.ccG.free();\n      this.arena.shroud.free();\n')
    # 23 lines kept from turn to turn
    if not T.PC: r('_23','      this.drawMC = this.parent.arena.tileMC.createEmptyMovieClip("draw",9999998);\n','      cfLines(this);\n')
    r('_23','this.parent.arena.shroud.active && this.parent.arena.shroud.MC["shroud_" + this.tilePos.x + "_" + this.tilePos.y]._currentframe == 1','this.parent.arena.shroud.dark(this.tilePos.x,this.tilePos.y)')
    # 23 the nearest unit under the pointer, not the first in the list; and boxes that touch are enough
    cut('_23','      for(var _loc2_ in this.parent.units)\n      {\n         if(this.parent.units[_loc2_].checkForHit(this.posX,this.posY))\n','      if(!this.activeTarget)\n','      var _loc2_ = cfHit(this.parent,this.posX,this.posY);\n      if(_loc2_)\n      {\n         this.activeTarget = _loc2_;\n         if(_loc2_.friend)\n         {\n            this.cursorState = "select";\n         }\n      }\n')
    cut('_23','   this.doDragRelease = function()\n','   this.updateSelected = function()\n','   this.doDragRelease = function()\n   {\n      this.isDragging = false;\n      this.dragMC._visible = false;\n      cfBox(this,Key.isDown(16));\n   };\n')
    # 9 scrolling can be slower than full speed: the flags are shares of it now
    for a,b in (('dy -','UP'),('dx +','RIGHT'),('dy +','DOWN'),('dx -','LEFT')): r('_9',f'         if(this.parent.control.{b})\n         {{\n            this.{a}= this.accelerate;\n',f'         if(this.parent.control.{b})\n         {{\n            this.{a}= this.accelerate * this.parent.control.{b};\n')
    # 24 the sidebar's texts and power bars
    cut('_24','   this.draw = function()\n','   this.doCash = function()\n',S['hud.draw'])
    cut('_24','   this.doPower = function()\n','   this.flash = function()\n',S['hud.power'])
    # 22 an explosion out of sight leaves its mark and shakes the ground, but is not drawn
    i=F['_22'].index('      var _loc2_ = this.arena.MC.attachMovie(cfFine("explosion")');j=F['_22'].index('      this.camera.shake += 5;\n',i);w=F['_22'][i:j];w=w.replace('      this.arena.ccG.scorch(x,y / 2,false);\n','')
    F['_22']=F['_22'][:i]+'      this.arena.ccG.scorch(x,y / 2,false);\n      if(cfNear(this.arena,x,y / 2,120))\n      {\n'+''.join('   '+l+'\n' for l in w.splitlines())+'      }\n'+F['_22'][j:]
    # 27 picture quality is set when it changes, not every frame
    r('_27','_quality = "low";','cfQuality("low");');r('_27','_quality = "high";','cfQuality("high");')

# names and lines of the skirmish extras
WORDS={'US_good_title': 'Pathfinder Scout',
 'US_evil_title': 'Skitter Scout',
 'UR_evil_title': 'Crystal Ravager',
 'BL_evil_title': 'Crystal Leech',
 'cc_dry': 'IT NEEDS CRYSTALS UNDER IT', 'cc_road': 'IT WOULD BLOCK THE WAY',
 # the bear trap and the satellite's pulse
 'cc_trap': 'TAP THE SCOUT AGAIN TO SET A TRAP NEXT TO CRYSTALS',
 'cc_trap_no': 'A TRAP HAS TO LIE NEXT TO CRYSTALS',
 'cc_trap_set': 'TRAP SET. LIVE IN # SECONDS, GONE IN *',
 'cc_trap_seen': 'TRAP FOUND. SOLDIERS CAN SHOOT IT',
 'cc_trap_miner': 'YOUR TRAP HAS CAUGHT A MINER',
 'cc_trap_hit': 'YOUR TRAP HAS CAUGHT A VEHICLE',
 'cc_trapped_miner': 'A MINER IS IN A TRAP. AN ENGINEER CAN FREE IT',
 'cc_trapped': 'A VEHICLE IS IN A TRAP. AN ENGINEER CAN FREE IT',
 # skirmish maps 4 and 5
 'level51_start': '"PIRATES OF THE SKY"',
 'level50_start': '"TWIN RIDGES"',
 'cc_main': 'NEW MINERS COME OUT HERE',
 'cc_basegone': 'A HEADQUARTERS HAS FALLEN',
 'cc_spent': 'A MINER HAS NO CRYSTALS LEFT',
 'cc_drilled': 'A DRILLER HAS NO CRYSTALS LEFT',
 'cc_tower': 'IT HAS TO STAND NEXT TO ANOTHER TOWER OR A HEADQUARTERS',
 'cc_nest': 'TOO CLOSE TO THE FOG',
 'cc_alone': 'NO TROOPS OR BUILDINGS NEARBY',
 'cc_base': 'PLACE YOUR NEW BASE NEAR YOUR TROOPS, ON YOUR SIDE OF THE MAP, AWAY FROM FOG.'}
XML={
 'deselect':'TAP WITH TWO FINGERS TO DESELECT','buildingsite_deselect':'LET GO TO BUILD, OR DROP IT IN THE BIN FOR A REFUND',
 'construction_hint':'tap the icon, wait for it to build, then drag it into your base','construction_complete':'DRAG TO DEPLOY',
 'gameComplete2':'YOUR SCORE HAS BEEN SAVED','gameComplete3':'YOUR SCORE HAS BEEN SAVED',
 'gameComplete4':'SCORES CANNOT BE SAVED WITH CHEATS ENABLED.  TURN CHEATS OFF IN OPTIONS',
 'level1_ind1':'tap the miner','level1_ind6':'you can deselect the miner by tapping with two fingers','level1_ind7':'you can move around the map by dragging with two fingers, and pinch to zoom',
 'level4_ind4':'use the radar to dominate mars &lt;BR&gt;(tap the radar to jump there)',
 'level9_ind4':None,'level11_ind2':'Tap the Drone','level11_ind5':'you can move around the map by dragging with two fingers, and pinch to zoom','level13_ind4':'tap the extracter'}
# the phone's page has one-finger controls as well (solo.as), and its texts speak of those
SOLO={'deselect':'TAP DESELECT OR HOLD THE MAP','level1_ind6':'to deselect the miner, tap the deselect button in the lower right corner',
 'level1_ind7':'you can move around the map by dragging. to select a group, hold, then drag','level11_ind5':'you can move around the map by dragging. to select a group, hold, then drag'}
# the desktop's wording: the original's texts fit a mouse already, except where the buttons do something else now
XML_PC={
 'deselect':'RIGHT CLICK TO MOVE.  CLICK THE GROUND TO DESELECT','buildingsite_deselect':'CLICK TO BUILD.  RIGHT CLICK: PUT IT BACK.  DELETE: REFUND',
 'gameComplete2':XML['gameComplete2'],'gameComplete3':XML['gameComplete3'],'gameComplete4':XML['gameComplete4'],
 'level1_ind2':'right click here to move the miner','level1_ind3':'right click the crystals',
 'level1_ind6':'to deselect the miner, click the empty ground','level1_ind7':'move the mouse to the edge of the screen to look around, or use the arrow keys.  zoom with the wheel',
 'level11_ind3':'right click here to move the drone','level11_ind5':'move the mouse to the edge of the screen to look around, or use the arrow keys.  zoom with the wheel',
 'level13_ind5':'right click here to move the extracter'}
# the same hints when the mouse is set to CLASSIC, the original's one-button way
CLASSIC={'deselect':'RIGHT CLICK TO DESELECT','deselect_b':'RIGHT CLICK TO DESELECT','level1_ind2':'click here to move the miner','level1_ind3':'mine some crystals',
 'level1_ind6':'to deselect the miner, right click','level11_ind3':'click here to move the drone','level13_ind5':'click here to move the extracter'}
# lines of our own, for both
LINES={'cc_sell':'TAP A BUILDING TO SELL IT','cc_repair':'TAP A BUILDING TO REPAIR IT','cc_army':'TAP TWICE FOR THE WHOLE MAP, HOLD FOR TROOPS ON FOOT',
 'cc_superweapon':'TAP THE TARGET','cc_strike':'ENEMY SUPERWEAPON INCOMING!','cc_strike_own':'SUPERWEAPON LAUNCHED. IMPACT IN 5 SECONDS','cc_far':'TOO FAR FROM YOUR BASE','cc_foe':'TOO CLOSE TO THE ENEMY','cc_room':'NO ROOM HERE',
 'cc_late':'TOO LATE TO CANCEL, OVER 75% DONE','cc_bin':'FINISHED. DRAG IT INTO THE BIN FOR A REFUND','cc_stop':'TIME STOPPED: DRAG ANYTHING ONTO THE MAP, FREE',
 'cc_free':'LET GO TO PUT IT DOWN, OR DROP IT IN THE BIN','cc_go':'TIME RUNS AGAIN','cc_pad':'IT NEEDS ITS LANDING PAD FIRST',
 'cc_side_good':'YOU NOW LEAD THE ASTRONAUTS','cc_side_evil':'YOU NOW LEAD THE ALIENS','code_cheatDebug':'DEBUG MODE ON','cc_crystals':'IT HAS TO STAND ON CRYSTALS'}
# and what the desktop says instead, for any of LINES and WORDS
LINES_PC={'deselect_b':'CLICK THE GROUND TO DESELECT','cc_sell':'CLICK A BUILDING TO SELL IT','cc_repair':'CLICK A BUILDING TO REPAIR IT',
 'cc_army':'PRESS A TWICE FOR THE WHOLE MAP, T FOR TROOPS ON FOOT','cc_superweapon':'CLICK THE TARGET','cc_bin':'FINISHED. RIGHT CLICK ITS ICON FOR A REFUND',
 'cc_stop':'TIME STOPPED: PUT ANYTHING ON THE MAP, FREE','cc_free':'CLICK TO PUT IT DOWN.  RIGHT CLICK TO CANCEL',
 'cc_trap':'CLICK THE SCOUT AGAIN TO SET A TRAP NEXT TO CRYSTALS'}
def xml(src,T):
    """the game's texts: the original's, reworded, and our own"""
    t=open(src,'rb').read().decode('utf-16')
    for k,v in (XML_PC if T.PC else {**XML,**SOLO}).items():
        p=re.compile(rf'(<int_{k}>)(.*?)(</int_{k}>)',re.S);assert p.search(t),k
        if v is None: t=p.sub(lambda m:m[1]+re.sub('click on','tap',m[2],flags=re.I)+m[3],t)
        else: t=p.sub(lambda m:m[1]+v+m[3],t)
    own={**LINES,**WORDS}
    if T.PC: own={**own,**LINES_PC,**{k+'_c':v for k,v in CLASSIC.items()}}
    for n in range(41,46): own[f'level{n}_start']='DESTROY THE ENEMY HEADQUARTERS';own[f'level{n}_complete']='ENEMY HEADQUARTERS DESTROYED'
    assert t.count('</root>')==1;t=t.replace('</root>',''.join(f'  <int_{k}>{v}</int_{k}>\r\n' for k,v in own.items())+'</root>')
    left=[x for x in re.findall(r'<int_(\w+)>([^<]*)<',t) if re.search(r'\btap|finger|pinch|touch|bin\b' if T.PC else r'click|mouse|cursor|press',x[1],re.I)]
    print('finger' if T.PC else 'mouse','wording left:',left)
    return t
def solo(r,T):
    """the one-finger controls (solo.as) listen in on the mouse"""
    r('   MOUSEDOWN = true;\n','   MOUSEDOWN = true;\n   ccSoloDown();\n')
    r('   MOUSEDOWN = false;\n};','   MOUSEDOWN = false;\n   ccSoloUp();\n};\nonMouseMove = function()\n{\n   ccSoloMove();\n};')
    r('   ccFrame();\n','   ccFrame();\n   ccSoloFrame();\n')
    r('   else if(k == "speed"){',T.tok('   else if(k == "zoom"){ CC.zoom = ((CC.zoom ? CC.zoom : 0) + 1) % 3; var ar = panel.game.level.arena; ar.ccPan(0,0,ccZooms[CC.zoom] / ar.ccZ,@MID@,200); }\n   else if(k == "speed"){'))
    r('   if(k == "queue"){ return','   if(k == "zoom"){ return "ZOOM: " + ccZoomNames[CC.zoom ? CC.zoom : 0]; }\n   if(k == "queue"){ return')
def pack(D,here,src,T=PHONE):
    """One self-contained SWF: the texts packed inside, and on the phone the one-finger controls."""
    t=xml(src,T);t=t[t.index('<root'):] if '<root' in t else re.sub(r'^\s*<\?xml.*?\?>','',t)
    t=re.sub(r'>\s+<','><',t).replace('\r','').replace('\n',' ').replace('\t',' ')
    q=lambda x:x.replace('\\','\\\\').replace('"','\\"')
    parts=[t[i:i+4000] for i in range(0,len(t),4000)]
    open(f'{D}/DoAction.as','w').write('ccNoTracker = true;\nccXML = "";\n'+''.join(f'ccXML += "{q(p)}";\n' for p in parts))
    p=f'{D}/DoAction_28.as';s=open(p).read()
    def r(a,b):
        nonlocal s
        assert s.count(a)==1,(a,s.count(a));s=s.replace(a,b)
    r('ccInit();\ninitDialogue();\n','ccInit();\nccLoad();\n')
    if not T.PC: solo(r,T)
    s=('' if T.PC else T.tok(open(here+'/solo.as').read()))+'''
function ccLoad()
{
   this.dialogueStore = {length:0};
   var x = new XML();
   x.ignoreWhite = true;
   x.parseXML(ccXML);
   var c = x.firstChild.childNodes;
   for(var i in c)
   {
      this.dialogueStore[String(c[i].nodeName)] = String(c[i].firstChild.nodeValue);
      this.dialogueStore.length++;
   }
   ccIv = setInterval(ccGo,60);
}
function ccGo()
{
   clearInterval(ccIv);
   _root.panel = new Panel();
   _root.nextFrame();
}
'''+s
    open(p,'w').write(s)
    if T.PC: return
    p=f'{D}/DoAction_22.as';s=open(p).read()
    k='      this.setup();\n';assert s.count(k)==1
    s=s.replace(k,k+T.tok('      if(CC.zoom)\n      {\n         this.arena.ccPan(0,0,ccZooms[CC.zoom],@MID@,200);\n      }\n'));open(p,'w').write(s)
