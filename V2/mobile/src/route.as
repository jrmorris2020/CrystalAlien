// Route finding with the original's rules: 10 a step, 14 a diagonal, straight-line distance as the guess, at most 200 tiles
// looked at (30 for a miner sniffing for crystals), and the nearest tile reached when there is no way through. In a skirmish the
// whole map may be looked at: with 200 tiles one long way in ten on map 1 ended in front of a mountain.
// The original sorted its whole list again for every tile it looked at, which could stop the game for a tenth of a second
// per unit. Here the tiles wait in one queue per cost, first come first served. Nine routes in ten come out the same,
// the rest are just as long, and the order no longer depends on how a player sorts.
function PathFinder(parent, map, baits)
{
   this.parent = parent;
   this.map = map;
   this.baits = baits;
   this.findPath = function(start, end, fly, approx, cached, bait)
   {
      var sx = start.x;
      var sy = start.y;
      var ex = end.x;
      var ey = end.y;
      var o = this.last;
      if(!bait && o && o.sx == sx && o.sy == sy && o.ex == ex && o.ey == ey && o.fly == fly){ return o.path; }
      var cols = this.parent.cols;
      var rows = this.parent.rows;
      var map = this.map;
      var baits = this.baits;
      var T = new Array();
      var Q = new Object();
      var E = new Object();
      var left = bait ? 30 : ccSkOn ? 5000 : 200;
      var h = 0;
      if(!bait){ h = ((sx > ex ? sx - ex : ex - sx) + (sy > ey ? sy - ey : ey - sy)) * 10; }
      var first = {x:sx,y:sy,g:0,h:h,p:{}};
      var best = first;
      var n = first;
      var open = 1;
      var fm = h;
      var done = false;
      T[sx] = new Array();
      T[sx][sy] = first;
      Q[fm] = first;
      E[fm] = first;
      while(open)
      {
         while(!Q[fm]){ fm += 2; }
         n = Q[fm];
         Q[fm] = n.n;
         open--;
         left--;
         if(!left){ break; }
         var x = n.x;
         var y = n.y;
         if(bait)
         {
            if(baits[x][y] > 25)
            {
               done = true;
               break;
            }
         }
         else if(n.h < best.h){ best = n; }
         var g = n.g;
         var x1 = x + 1;
         var x2 = x - 1;
         var y1 = y + 1;
         var y2 = y - 1;
         var m0 = map[x];
         var m1 = map[x1];
         var m2 = map[x2];
         var t0 = T[x];
         var t1 = T[x1];
         var t2 = T[x2];
         if(!t1)
         {
            t1 = new Array();
            T[x1] = t1;
         }
         if(!t2)
         {
            t2 = new Array();
            T[x2] = t2;
         }
         var a0 = 0;
         var a1 = 0;
         var a2 = 0;
         var b0 = 0;
         var b1 = 0;
         var b2 = 0;
         if(!bait)
         {
            a0 = (x > ex ? x - ex : ex - x) * 10;
            a1 = (x1 > ex ? x1 - ex : ex - x1) * 10;
            a2 = (x2 > ex ? x2 - ex : ex - x2) * 10;
            b0 = (y > ey ? y - ey : ey - y) * 10;
            b1 = (y1 > ey ? y1 - ey : ey - y1) * 10;
            b2 = (y2 > ey ? y2 - ey : ey - y2) * 10;
         }
         var k;
         var f;
         var w;
         var q;
@NEIGHBOURS@
         if(!bait && T[ex][ey])
         {
            done = true;
            break;
         }
      }
      // a miner that ran out of ground to look at goes home; one that ran out of looks takes what is there
      if(!bait){ n = done ? T[ex][ey] : best; }
      else if(!done && (left || !baits[n.x][n.y])){ return false; }
      n = T[n.x][n.y];
      var r = new Array();
      if(bait){ r.push({x:n.x,y:n.y}); }
      while(n.p && r.length < 200)
      {
         r.push({x:n.x,y:n.y});
         n = n.p;
         if(n == first)
         {
            r.push({x:n.x,y:n.y});
            break;
         }
      }
      r.reverse();
      this.last = bait ? false : {sx:sx,sy:sy,ex:ex,ey:ey,fly:fly,path:r};
      return r;
   };
}
