// A building in hand, looking for its place: green tiles where it can stand, red ones where it cannot.
// The tiles are made once and moved, and nothing is worked out again before the pointer has moved a little.
function BuildingSite(parent, type)
{
   this.parent = parent;
   this.type = type;
   this.tilePos = {x:0,y:0};
   this.valid = false;
   this.stats = new BuildingStats(this);
   this.arena = this.parent.parent.arena;
   this.parent.parent.control.resetSelected();
   this.px = -999;
   this.py = -999;
   this.age = 0;
   this.handle = function()
   {
      var L = this.parent.parent;
      var c = L.control;
      var t = c.tilePos;
      var mx = c.posX;
      var my = c.posY / 2;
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
      this.valid = ccCanPlace(L,side,this.type,x,y);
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
               if(d < best && ccCanPlace(L,side,this.type,t.x + i,t.y + j))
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
   };
   this.show = function()
   {
      var f = ccFoot[this.type.substr(0,2)];
      var ts = this.arena.tileSize;
      var a = this.arena;
      var n = f[2] * f[3];
      var i = 0;
      if(!this.MC._parent)
      {
         this.MC = a.MC.createEmptyMovieClip("buildingsite",99996);
         this.MC._alpha = 50;
         while(i < n)
         {
            var p = this.MC.attachMovie("placer","p" + i,i);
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
      this.foe = !this.valid && ccBeyond(L,L.parent.team,this.type,this.tilePos.x,this.tilePos.y);
      this.far = this.foe || !this.valid && ccFar(L,L.parent.team,this.type,this.tilePos.x,this.tilePos.y);
      i = 0;
      while(i < n && !this.valid)
      {
         var x = x0 + i % f[2];
         var y = y0 + Math.floor(i / f[2]);
         var v = U[x][y];
         bad[i] = x < 1 || y < 1 || x > a.cols || y > a.rows || (this.stats.refinery ? !a.baits[x][y] || typeof v == "object" || a.tiles[x][y] : v);
         i++;
      }
      i = 0;
      while(i < n)
      {
         this.MC["p" + i].gotoAndStop(this.valid || !this.far && !bad[i] ? "valid" : "invalid");
         i++;
      }
   };
   this.breakGround = function()
   {
      var L = this.parent.parent;
      if(!this.valid)
      {
         L.parent.sfx.play("INT_invalid");
         L.parent.hud.showMessage(dialogue(this.foe ? "int_cc_foe" : this.far ? "int_cc_far" : this.stats.refinery ? "int_cc_crystals" : "int_cc_room"));
         return undefined;
      }
      ccOrder(L,L.parent.team,"place",{n:this.type,x:this.tilePos.x,y:this.tilePos.y});
      this.destroy(true);
      return true;
   };
   this.destroy = function(success)
   {
      this.MC.removeMovieClip();
      if(!success)
      {
         this.parent.ccReturn(this.type);
         this.parent.parent.parent.sfx.play("INT_invalid");
      }
   };
}
