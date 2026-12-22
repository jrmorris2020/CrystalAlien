import re,os
SC=1.2;VX=46+int(150*SC);W=866
def tok(s): return s.replace('@VX@',str(VX)).replace('@S@',str(SC))
def run(S,D,cc):
    os.makedirs(D,exist_ok=True)
    def load(n): return re.sub(r'^var §.*\n','',open(f'{S}/DoAction{n}.as').read(),flags=re.M)
    F={n:load(n) for n in ['','_4','_9','_11','_12','_13','_15','_19','_22','_23','_24','_26','_27','_28']}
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
    r('_4','      this.MCportal._x = (- this.parent.posX)','''      var al = this.parent.parent.ccAl;
      if(al && this.parent.parent.count - al.t < 90 && !((this.parent.parent.count - al.t) % 16))
      {
         var pu = this.MC.attachMovie("pulse","ccpulse",20);
         pu._xscale = pu._yscale = 45;
         pu._x = al.x * this.scaler + this.marginX;
         pu._y = al.y * this.scaler + this.marginY;
      }
      this.MCportal._x = (- this.parent.posX)''')
    # 11 arena: wider view, zoom and pan
    r('_11','this.viewWidth = 450;',f'this.viewWidth = {W-VX};')
    r('_11','this.arenaMC._x = 150;',f'this.arenaMC._x = {VX};')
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
'''%(VX,W-VX,W-VX))
    r('_11','      this.terrainMC.filters = new Array(_loc5_);\n','      var ccSnow = new Color(this.terrainMC);\n      ccSnow.setTransform({ra:110,rb:52,ga:150,gb:82,ba:180,bb:98,aa:100,ab:0});\n')
    r('_12','this.maxOnScreen = 6;','this.maxOnScreen = 3.75;')
    r('_15','this.health -= weapon.dmg;','this.health -= ccDmg(this,weapon.dmg);')
    r('_19','this.health -= weapon.dmg;','this.health -= ccDmg(this,weapon.dmg);')
    # 12 construction: tap instead of hover, queue, drag to place, swipe to scroll
    r('_12','this.MC.hitTest(_xmouse,_ymouse,true)','(TOUCHING || CCLINGER) && this.MC.hitTest(PX,PY,true)')
    r('_12','{x:_xmouse,y:_ymouse}','{x:PX,y:PY}')
    r('_12','   this.doPrereq = false;\n   this.mask','   this.qB = new Array();\n   this.qU = new Array();\n   this.doPrereq = false;\n   this.mask')
    r('_12','         if(_loc2_.disabled || _loc6_)','''         if(CC.queue)
         {
            _loc6_ = false;
         }
         var n = this.ccPending(_loc2_);
         if(_loc2_.active && n > 1)
         {
            if(!_loc2_.MC.ccn)
            {
               var q = _loc2_.MC.attachMovie("cc_t_num","ccn",50);
               q._x = 2;
               q.filters = [new flash.filters.GlowFilter(0,1,3,3,10,1)];
               q._y = 1;
            }
            _loc2_.MC.ccn.message = "X" + n;
         }
         else if(_loc2_.MC.ccn)
         {
            _loc2_.MC.ccn.removeMovieClip();
         }
         if(_loc2_.disabled || _loc6_)''')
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
   this.ccPress = function(o)
   {
      if(this.parent.control.advancedCursorState == "superweapon")
      {
         return undefined;
      }
      if(o == this.constructingBuilding && o.progress == o.constructionTime)
      {
         this.parent.parent.sfx.play("INT_cursor_select");
         this.parent.parent.hud.showMessage(dialogue("int_construction_hint"));
         return undefined;
      }
      if(o == this.constructingUnit && o.progress == o.constructionTime && o.superweapon)
      {
         this.parent.control.resetSelected();
         this.parent.control.advancedCursorState = "superweapon";
         this.cancel(this.constructingUnit);
         return undefined;
      }
      if(o.inProgress && !CC.queue)
      {
         this.cancel(o);
         return undefined;
      }
      var busy = o.isBuilding ? this.constructingBuilding : this.constructingUnit;
      if(!busy)
      {
         this.ccStart(o);
         return undefined;
      }
      if(CC.queue && !o.superweapon && o.total + this.ccPending(o) < o.max)
      {
         (o.isBuilding ? this.qB : this.qU).push(o);
         this.parent.parent.sfx.play("INT_cursor_select");
         return undefined;
      }
      this.parent.parent.sfx.play("INT_invalid");
   };
   this.ccUnqueue = function(o)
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
         this.cancel(o,true);
      }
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
      this.cancel(o);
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
               var rp = this.parent.ccRally[nu.stats.home.type];
               if(CC.rally && rp && !nu.stats.miner && !nu.stats.boomerang)
               {
                  nu.nav.voyage(rp.x,rp.y,true);
               }''')
    # 13 placement: a missed drop keeps the finished building ready
    r('_13','         this.parent.parent.cash += this.stats.cost;\n','         this.parent.ccReturn(this.type);\n')
    # 15/19 alerts and tallies
    r('_15','      if(weapon.dmg)\n      {\n','      if(weapon.dmg)\n      {\n         this.parent.ccAlert(this);\n')
    r('_15','            this.parent.parent.sfx.play("INT_damage_" + (random(3) + 1));\n','            this.parent.parent.sfx.play("INT_damage_" + (random(3) + 1));\n            if(this.friend && this.stats.isHQ && this.active && this.parent.active)\n            {\n               ccSnd("CC_redalert",false);\n            }\n')
    r('_22','            this.parent.hud.showMessage(dialogue("int_power_off"));\n            this.parent.sfx.play("INT_warning");\n','            this.parent.hud.showMessage(dialogue("int_power_off"));\n            ccSnd("CC_power","INT_warning");\n')
    r('_22','      this.parent.sfx.play("INT_optionsadd");\n','      ccSnd("CC_victory","INT_optionsadd");\n')
    r('_19','      if(weapon.dmg)\n      {\n','      if(weapon.dmg)\n      {\n         this.parent.ccAlert(this);\n')
    r('_15','      this.active = false;\n      this.MC.removeMovieClip();\n','      this.active = false;\n      if(!sold)\n      {\n         this.parent.ccTally(this);\n      }\n      this.MC.removeMovieClip();\n')
    r('_19','      if(!accomplished)\n      {\n','      if(!accomplished)\n      {\n         this.parent.ccTally(this);\n')
    # 22 level
    r('_22','      this.camera = new Camera(this);\n','      this.ccLost = 0;\n      this.ccKills = 0;\n      this.ccMined = 0;\n      this.ccMade = 0;\n      this.ccDiff = CC.diff;\n      this.ccRally = new Object();\n      this.ccAl = false;\n      this.camera = new Camera(this);\n')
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
            ccDebrief(this.parent);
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
    r('_22','      this.setup();\n','      this.setup();\n      for(var cu in this.units)\n      {\n         if(this.units[cu].friend)\n         {\n            this.ccMade++;\n         }\n      }\n')
    r('_22','         this.cash += cash * 5;\n','         this.cash += cash * 5;\n         this.ccMined += cash;\n')
    # 23 control
    cut('_23','      if(Key.isDown(27) || MOUSEDOWN','      this.UP = Key','''      if(Key.isDown(27))
      {
         ccPause();
         return undefined;
      }
''')
    cut('_23','      this.posX = Math.round(limit(_xmouse','      if(MOUSESCROLL > 0)','      this.ccPos();\n      if(this.parent.construction.buildingSite)\n      {\n         if(PX > %d){ this.RIGHT = true; }\n         else if(PX < %d){ if(ccG.away){ this.LEFT = true; } }\n         else if(PX > %d){ ccG.away = true; }\n         if(PY < 26){ this.UP = true; }\n         else if(PY > 345){ this.DOWN = true; }\n      }\n'%(W-50,VX+30,VX+70))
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
''')
    cut('_23','      if(_xmouse < SCREENX - this.parent.arena.viewWidth)\n      {\n         this.cursorState = "standard";\n      }\n      this.updateCursor','      this.updateCursor','')
    r('_23','      this.cursorMC._x = _xmouse;\n      this.cursorMC._y = _ymouse;\n','''      this.cursorMC._visible = this.advancedCursorState != false;
      this.cursorMC._x = (PX - 46) / @S@;
      this.cursorMC._y = PY / @S@;
''')
    cut('_23','   this.doPress = function()','   this.doRelease = function()',open(os.path.dirname(cc)+'/control.as').read())
    # 24 hud
    r('_24','   this.MC.gotoAndStop(this.parent.team);\n','   this.MC.gotoAndStop(this.parent.team);\n   this.MC._x = 46;\n   this.MC._xscale = %g;\n   this.MC._yscale = %g;\n   this.MC.popup._x = %g;\n   this.MC.popup._xscale = %g;\n   this.MC.popup._yscale = %g;\n'%(SC*100,SC*100,87/SC,100/SC,100/SC)+'')
    r('_24','      else if(this.parent.level.control.selected.length)','      else if(this.parent.level.control.selected.length && (this.parent.level.level < 3 || this.parent.level.level == 11 || this.parent.level.level == 12))')
    r('_24','      this.MC.deselect = "";\n','''      this.MC.deselect = "";
      var am = this.parent.level.control.advancedCursorState;
      if(am)
      {
         this.MC.deselect = dialogue("int_cc_" + am);
         return undefined;
      }
''')
    for f in ['pressRestart','pressQuit','pressResume']: r('_24',f'   this.{f} = function()\n   {{\n',f'   this.{f} = function()\n   {{\n      ccClose();\n')
    # 27 panel: centre, keep keyboard closed, game speed
    r('_27','   this.MC.parent = this;\n','   this.MC.parent = this;\n   this.MC._x = 133;\n   var bk = this.MC.attachMovie("cc_dim","ccb",-16384);\n   bk._x = -133;\n')
    cut('_27','            if(String(Selection.getFocus())','            this.MC.splash.side_good.start_button.gotoAndStop("active");','')
    r('_27','      this.game.handle();\n','''      ccAcc += ccSpeeds[CC.speed];
      while(ccAcc >= 1)
      {
         ccAcc--;
         this.game.handle();
      }
''')
    r('_27','      this.MC.gotoAndStop(this.state);\n','      this.MC.gotoAndStop(this.state);\n      this.MC.ccb._visible = this.state == "movie";\n')
    r('_27','            this.level = _loc3_ - 1;\n','            this.level = _loc3_ - 1;\n            ccUnlock(Number(_loc3_));\n            ccSave();\n')
    # 28 boot
    r('_28','SCREENX = 600;',f'SCREENX = {W};');r('_28','SCREENX2 = 300;',f'SCREENX2 = {W//2};')
    r('_28','initDialogue();\n','ccInit();\ninitDialogue();\n')
    r('_28','   panel.handle();\n','   panel.handle();\n   ccFrame();\n')
    F['_28']=open(cc).read()+F['_28']
    for n,s in F.items(): open(f'{D}/DoAction{n}.as','w').write(tok(s))
XML={
 'deselect':'TAP WITH TWO FINGERS TO DESELECT','buildingsite_deselect':'LET GO TO BUILD',
 'construction_hint':'tap the icon, wait for it to build, then drag it into your base','construction_complete':'DRAG TO DEPLOY',
 'gameComplete2':'YOUR SCORE HAS BEEN SAVED','gameComplete3':'YOUR SCORE HAS BEEN SAVED',
 'gameComplete4':'SCORES CANNOT BE SAVED WITH CHEATS ENABLED.  TURN CHEATS OFF IN OPTIONS',
 'level1_ind1':'tap the miner','level1_ind6':'you can deselect the miner by tapping with two fingers','level1_ind7':'you can move around the map by dragging with two fingers, and pinch to zoom',
 'level4_ind4':'use the radar to dominate mars &lt;BR&gt;(tap the radar to jump there)',
 'level9_ind4':None,'level11_ind2':'Tap the Drone','level11_ind5':'you can move around the map by dragging with two fingers, and pinch to zoom','level13_ind4':'tap the extracter'}
def xml(src,dst):
    t=open(src,'rb').read().decode('utf-16')
    for k,v in XML.items():
        p=re.compile(rf'(<int_{k}>)(.*?)(</int_{k}>)',re.S);assert p.search(t),k
        if v is None: t=p.sub(lambda m:m[1]+re.sub('click on','tap',m[2],flags=re.I)+m[3],t)
        else: t=p.sub(lambda m:m[1]+v+m[3],t)
    t=t.replace('</root>','  <int_cc_sell>TAP A BUILDING TO SELL IT</int_cc_sell>\r\n  <int_cc_repair>TAP A BUILDING TO REPAIR IT</int_cc_repair>\r\n  <int_cc_superweapon>TAP THE TARGET</int_cc_superweapon>\r\n</root>');assert 'int_cc_sell' in t
    left=[x for x in re.findall(r'<int_(\w+)>([^<]*)<',t) if re.search(r'click|mouse|cursor|press',x[1],re.I)]
    print('mouse wording left:',left)
    open(dst,'wb').write(t.encode('utf-16'))

def solo(D,src,xmlsrc):
    """One self-contained SWF: text packed inside, one-finger controls."""
    global XML
    keep=dict(XML)
    XML.update({'deselect':'HOLD, THEN LET GO TO DESELECT','level1_ind6':'to deselect the miner, hold your finger on the map, then let go',
      'level1_ind7':'you can move around the map by dragging. to select a group, hold, then drag','level11_ind5':'you can move around the map by dragging. to select a group, hold, then drag'})
    xml(xmlsrc,'/tmp/solo.xml');XML.clear();XML.update(keep)
    t=open('/tmp/solo.xml','rb').read().decode('utf-16');t=t[t.index('<root'):] if '<root' in t else re.sub(r'^\s*<\?xml.*?\?>','',t)
    t=re.sub(r'>\s+<','><',t).replace('\r','').replace('\n',' ').replace('\t',' ')
    q=lambda x:x.replace('\\','\\\\').replace('"','\\"')
    parts=[t[i:i+4000] for i in range(0,len(t),4000)]
    open(f'{D}/DoAction.as','w').write('ccNoTracker = true;\nccXML = "";\n'+''.join(f'ccXML += "{q(p)}";\n' for p in parts))
    p=f'{D}/DoAction_28.as';s=open(p).read()
    def r(a,b):
        nonlocal s
        assert s.count(a)==1,(a,s.count(a));s=s.replace(a,b)
    r('ccInit();\ninitDialogue();\n','ccInit();\nccLoad();\n')
    r('   MOUSEDOWN = true;\n','   MOUSEDOWN = true;\n   ccSoloDown();\n')
    r('   MOUSEDOWN = false;\n};','   MOUSEDOWN = false;\n   ccSoloUp();\n};\nonMouseMove = function()\n{\n   ccSoloMove();\n};')
    r('   ccFrame();\n','   ccFrame();\n   ccSoloFrame();\n')
    r('var a = ["speed","queue","rally","snd"];\n   var i = 0;\n   while(i < a.length){ ccButton(328,112 + i * 50','var a = ["speed","queue","rally","zoom","snd"];\n   var i = 0;\n   while(i < a.length){ ccButton(328,84 + i * 43')
    r('   else if(k == "speed"){','   else if(k == "zoom"){ CC.zoom = ((CC.zoom ? CC.zoom : 0) + 1) % 3; var ar = panel.game.level.arena; ar.ccPan(0,0,ccZooms[CC.zoom] / ar.ccZ,546,200); }\n   else if(k == "speed"){')
    r('   if(k == "queue"){ return','   if(k == "zoom"){ return "ZOOM: " + ccZoomNames[CC.zoom ? CC.zoom : 0]; }\n   if(k == "queue"){ return')
    s=tok(open(src).read())+'''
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
    p=f'{D}/DoAction_22.as';s=open(p).read()
    k='      this.setup();\n';assert s.count(k)==1
    s=s.replace(k,k+'      if(CC.zoom)\n      {\n         this.arena.ccPan(0,0,ccZooms[CC.zoom],546,200);\n      }\n');open(p,'w').write(s)
