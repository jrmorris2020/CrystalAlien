// A building in hand, looking for its place: green tiles where it can stand, red ones where it cannot.
// The tiles are made once and moved, and nothing is worked out again before the pointer has moved a little.
// free: put down by the debug mode, for nothing and anywhere, troops too (debug.as)
function BuildingSite(parent, type, free)
{
   this.parent = parent;
   this.type = type;
   this.tilePos = {x:0,y:0};
   this.valid = false;
   this.free = free ? true : false;
   this.stats = this.free ? parent.shortcuts[type] : new BuildingStats(this);
   this.foot = this.stats.isUnit ? [0,0,1,1] : ccFoot[type.substr(0,2)];
   this.arena = this.parent.parent.arena;
   this.parent.parent.control.resetSelected();
   this.px = -999;
   this.py = -999;
   this.age = 0;
   this.turns = 0;
   this.fits = function(L, side, x, y)
   {
      return this.free ? ccDbFits(L,this.type,x,y) : ccCanPlace(L,side,this.type,x,y);
   };
   this.handle = function()
   {
      var L = this.parent.parent;
      var c = L.control;
      var t = c.tilePos;
      var mx = c.posX;
      var my = c.posY / 2;
      if(!this.free && !(this.turns % 46)){ ccZone(this); }
      this.turns++;
      this.age++;
      if(Math.abs(mx - this.px) + Math.abs(my - this.py) < 12 && this.age < 6)
      {
         return undefined;
      }
      this.age = 0;
      this.px = mx;
      this.py = my;
      var x = t.x;
      var y = t.y;
      var side = L.parent.team;
      this.valid = this.fits(L,side,x,y);
      if(!this.valid && @SNAP@)
      {
         // a finger is not that exact: the closest place where it fits counts, up to @SNAP@ points of the map away.
         // The place it already moved aside to counts as closer than it is, so that it does not jump to and fro
         var best = @SNAP@ * @SNAP@;
         var ts = this.arena.tileSize;
         var i = -2;
         while(i < 3)
         {
            var j = -4;
            while(j < 5)
            {
               var dx = (t.x + i - 0.5) * ts - mx;
               var dy = (t.y + j - 0.5) * ts / 2 - my;
               var d = dx * dx + dy * dy;
               if(t.x + i == this.tilePos.x && t.y + j == this.tilePos.y){ d *= 0.6; }
               if(d < best && this.fits(L,side,t.x + i,t.y + j))
               {
                  best = d;
                  x = t.x + i;
                  y = t.y + j;
                  this.valid = true;
               }
               j++;
            }
            i++;
         }
      }
      this.tilePos.x = x;
      this.tilePos.y = y;
      this.show();
      this.MC._visible = !c.ccBin(PX,PY);
   };
   this.show = function()
   {
      var f = this.foot;
      var ts = this.arena.tileSize;
      var a = this.arena;
      var n = f[2] * f[3];
      var i = 0;
      if(!this.MC._parent)
      {
         this.MC = a.MC.createEmptyMovieClip("buildingsite",99996);
         while(i < n)
         {
            var p = this.MC.attachMovie("placer","p" + i,i);
            p._alpha = 50;
            p._x = i % f[2] * ts;
            p._y = Math.floor(i / f[2]) * ts / 2;
            i++;
         }
      }
      var x0 = this.tilePos.x + f[0];
      var y0 = this.tilePos.y + f[1];
      this.MC._x = (x0 - 1) * ts;
      this.MC._y = (y0 - 1) * ts / 2;
      // red: the tiles in the way, or all of them when it is too far from the base or too close to the enemy's
      var L = this.parent.parent;
      var U = cfUsed(L);
      var bad = new Array();
      this.foe = !this.valid && !this.free && ccBeyond(L,L.parent.team,this.type,this.tilePos.x,this.tilePos.y,true);
      this.far = this.foe || !this.valid && !this.free && ccFar(L,L.parent.team,this.type,this.tilePos.x,this.tilePos.y);
      // a skirmish driller: any free ground will do as long as enough of it holds crystals
      var dig = ccSkOn && this.stats.refinery;
      var ore = dig ? ccXOre(L,L.parent.team,x0,y0) : 0;
      var seen = dig ? ccXSeen(L,L.parent.team) : false;
      i = 0;
      while(i < n && !this.valid)
      {
         var x = x0 + i % f[2];
         var y = y0 + Math.floor(i / f[2]);
         var v = U[x][y];
         bad[i] = x < 1 || y < 1 || x > a.cols || y > a.rows || (this.stats.refinery ? !dig && !a.baits[x][y] || typeof v == "object" || a.tiles[x][y] || seen && !seen[x][y] : v && !(ccBig && v.isUnit && !v.ccOre && !v.ccHeld && v.team == L.parent.team));
         i++;
      }
      if(dig)
      {
         // free, but too few crystals: all of it is wrong. Where it fits, what it will bring every time
         this.dry = !this.valid;
         this.road = ore >= ccXOres && !ccXOpen(L,x0,y0);
         i = 0;
         while(i < n)
         {
            if(bad[i]){ this.dry = false; }
            i++;
         }
         this.pay(this.valid ? "+$" + ccXPay(ore) * 5 + " EVERY 13 SECONDS" : "");
      }
      i = 0;
      while(i < n)
      {
         this.MC["p" + i].gotoAndStop(this.valid || !this.far && !this.dry && !bad[i] ? "valid" : "invalid");
         i++;
      }
   };
   // the amount over the middle of the site
   this.pay = function(s)
   {
      var m = this.MC.pay;
      if(!m)
      {
         m = this.MC.attachMovie("cc_t_c14","pay",50);
         m._x = this.arena.tileSize - 200;
         m._y = -30;
         m.tf.textColor = 16777215;
         m.filters = [new flash.filters.GlowFilter(0,1,4,4,10,1)];
      }
      if(m.message != s){ m.message = s; }
   };
   // a new headquarters: is it the fog, or is nobody of ours beside it
   this.fog = function()
   {
      var f = this.foot;
      var L = this.parent.parent;
      return ccFogBy(L,L.parent.team,this.tilePos.x + f[0],this.tilePos.y + f[1],f[2],f[3]);
   };
   this.breakGround = function()
   {
      var L = this.parent.parent;
      if(!this.valid)
      {
         L.parent.hud.showMessage(dialogue(this.foe ? "int_cc_foe" : this.far ? ccBig && this.stats.weapon ? "int_cc_tower" : ccBig && this.stats.isHQ ? this.fog() ? "int_cc_nest" : "int_cc_alone" : "int_cc_far" : this.dry ? this.road ? "int_cc_road" : "int_cc_dry" : this.stats.refinery && !ccSkOn ? "int_cc_crystals" : "int_cc_room"));
         return undefined;
      }
      if(this.free && ccDbLost(L,this.type,L.parent.team))
      {
         L.parent.hud.showMessage(dialogue("int_cc_pad"));
         return undefined;
      }
      ccOrder(L,L.parent.team,this.free ? "make" : "place",{n:this.type,x:this.tilePos.x,y:this.tilePos.y});
      // it stands: what was said about its place has done its work
      if(L.parent.hud.ccTill){ L.parent.hud.ccTill = 1; }
      this.destroy(true);
      return true;
   };
   // into the bin: all of the money comes back
   this.scrap = function()
   {
      if(!this.free){ ccOrder(this.parent.parent,this.parent.parent.parent.team,"scrap",{n:this.type}); }
      this.destroy(true);
   };
   this.destroy = function(success)
   {
      this.MC.removeMovieClip();
      this.arena.ccZoneMC._visible = false;
      if(!success)
      {
         if(!this.free){ this.parent.ccReturn(this.type); }
         this.parent.parent.parent.sfx.play("INT_invalid");
      }
   };
}
// Where the building in hand may go, in blue over the whole map, so nobody has to feel for the border: a small picture with a
// block for every tile, laid on the ground under the troops. Made when it is picked up and again every two seconds, one for a battle
function ccZone(S)
{
   var L = S.parent.parent;
   var a = S.arena;
   var f = S.foot;
   var side = L.parent.team;
   var b = a.ccZoneB;
   if(!b)
   {
      b = new flash.display.BitmapData(a.cols * 16,a.rows * 8,true,0);
      a.ccZoneB = b;
      a.ccZoneMC = a.MC.createEmptyMovieClip("sitezone",-1);
      a.ccZoneMC.attachBitmap(b,1,"never",false);
      a.ccZoneMC._xscale = a.ccZoneMC._yscale = a.tileSize / 16 * 100;
   }
   // every tile that such a building would cover somewhere
   var on = new Array();
   var x = 0;
   var y;
   var i;
   var j;
   while(x <= a.cols + 1)
   {
      on[x] = new Array();
      x++;
   }
   x = 1;
   while(x <= a.cols)
   {
      y = 1;
      while(y <= a.rows)
      {
         if(ccCanPlace(L,side,S.type,x,y,true))
         {
            i = x + f[0];
            while(i < x + f[0] + f[2])
            {
               j = y + f[1];
               while(j < y + f[1] + f[3])
               {
                  on[i][j] = true;
                  j++;
               }
               i++;
            }
         }
         y++;
      }
      x++;
   }
   // squares with the ground showing between them, and a bright line where the ground ends
   b.fillRect(b.rectangle,0);
   x = 1;
   while(x <= a.cols)
   {
      y = 1;
      while(y <= a.rows)
      {
         if(on[x][y])
         {
            i = (x - 1) * 16;
            j = (y - 1) * 8;
            b.fillRect(new flash.geom.Rectangle(i,j,15,7),0x8A0F7BFF);
            if(!on[x - 1][y]){ b.fillRect(new flash.geom.Rectangle(i,j,1,8),0xE6A8E4FF); }
            if(!on[x + 1][y]){ b.fillRect(new flash.geom.Rectangle(i + 15,j,1,8),0xE6A8E4FF); }
            if(!on[x][y - 1]){ b.fillRect(new flash.geom.Rectangle(i,j,16,1),0xE6A8E4FF); }
            if(!on[x][y + 1]){ b.fillRect(new flash.geom.Rectangle(i,j + 7,16,1),0xE6A8E4FF); }
         }
         y++;
      }
      x++;
   }
   a.ccZoneMC._visible = true;
}
