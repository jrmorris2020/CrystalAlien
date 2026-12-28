// ---- miners in a skirmish: a box of crystals for each ----
// A miner that is sent to a crystal works in the three by three tiles round it and comes back there. The original's took the next
// best crystals after every bite and wandered up to sixteen tiles, often enough over to the enemy. When nothing in the box has
// grown, the box becomes five by five, and stays so until the miner is sent somewhere else. The same for both sides
ccRipe = 25;
// the crystals under an order for miners: each gets a box of its own, the first one round the tile that was tapped. The boxes of
// the side's other miners count as taken, so three miners sent there one after the other do not share one either
function ccBoxes(L, us, x, y)
{
   var taken = new Array();
   var go = new Object();
   var i = us.length - 1;
   var u;
   while(i > -1)
   {
      go["u" + us[i].ccId] = true;
      i--;
   }
   i = L.units.length - 1;
   while(i > -1)
   {
      u = L.units[i];
      if(u.active && u.stats.miner && u.ccBox && u.team == us[0].team && !go["u" + u.ccId]){ taken.push(u.ccBox); }
      i--;
   }
   i = 0;
   while(i < us.length)
   {
      u = us[i];
      i++;
      if(u.stats.miner)
      {
         u.ccBox = L.arena.baits[x][y] ? ccBoxNew(L,u.team,x,y,taken) : false;
         if(u.ccBox){ taken.push(u.ccBox); }
      }
   }
}
function ccBoxNew(L, side, x, y, taken)
{
   var i = taken.length - 1;
   while(i > -1)
   {
      // one row of tiles in common is no harm, more is
      if(Math.abs(taken[i].x - x) < 2 && Math.abs(taken[i].y - y) < 2){ break; }
      i--;
   }
   if(i < 0){ return {x:x,y:y,r:1}; }
   var a = L.arena;
   var l = a.baitList;
   var D = L.ccD[side].d;
   var best = false;
   var bs = -9999;
   i = l.length - 1;
   while(i > -1)
   {
      var tx = l[i].x;
      var ty = l[i].y;
      var d = Math.max(Math.abs(tx - x),Math.abs(ty - y));
      i--;
      if(d < 6 && D[tx][ty])
      {
         var v = - d;
         var k = 0;
         while(k < 9)
         {
            if(a.baits[tx - 1 + k % 3][ty - 1 + Math.floor(k / 3)]){ v++; }
            k++;
         }
         k = 0;
         while(k < taken.length)
         {
            // tiles that both boxes would hold
            var w = 3 - Math.abs(taken[k].x - tx);
            var h = 3 - Math.abs(taken[k].y - ty);
            if(w > 0 && h > 0){ v -= w * h * 1.5; }
            k++;
         }
         if(v > bs)
         {
            bs = v;
            best = {x:tx,y:ty,r:1};
         }
      }
   }
   return best ? best : {x:x,y:y,r:1};
}
// the best tile of a box that nobody else stands on, with more than so many crystals: near ones first, then rich ones
function ccBoxBest(L, u, more)
{
   var a = L.arena;
   var b = u.ccBox;
   var D = L.ccD[u.team].d;
   var n = u.nav;
   var best = false;
   var bs = -9999;
   var x = b.x - b.r;
   while(x <= b.x + b.r)
   {
      var y = b.y - b.r;
      while(y <= b.y + b.r)
      {
         var q = a.baits[x][y];
         if(q && q > more && D[x][y] && (!a.tiles[x][y] || a.tiles[x][y] == u))
         {
            var v = min(q,100) * (more < ccRipe ? 1 : 0.02) - 8 * Math.max(Math.abs(x - n.nextX),Math.abs(y - n.nextY));
            if(v > bs)
            {
               bs = v;
               best = {x:x,y:y};
            }
         }
         y++;
      }
      x++;
   }
   return best;
}
// on to the next bite. A dry box is made wider once; if that does not help, the miner takes home what it has, or nibbles at what
// is growing until there is something to take home
function ccGraze(n)
{
   var u = n.parent;
   var L = u.parent;
   var t = ccBoxBest(L,u,ccRipe);
   if(!t && u.ccBox.r < 2)
   {
      u.ccBox.r = 2;
      t = ccBoxBest(L,u,ccRipe);
   }
   if(!t){ t = ccBoxBest(L,u,10); }
   if(!t && ccBig && ccDry(L,u.ccBox))
   {
      ccSpent(n);
      return undefined;
   }
   if(!t)
   {
      if(u.cargo >= 60)
      {
         n.returnHome();
         return undefined;
      }
      t = ccBoxBest(L,u,0);
   }
   n.headingHome = false;
   if(t && (t.x != n.nextX || t.y != n.nextY)){ n.voyage(t.x,t.y,false,false); }
   if(!t || t.x == n.nextX && t.y == n.nextY || !(n.npath.length > 1))
   {
      // here, or nowhere to go: one more bite's time on the spot
      n.npath = new Array({x:n.nextX,y:n.nextY},{x:n.nextX,y:n.nextY});
   }
   n.feeding = true;
}
// the boxes of the miners that are selected: yellow with hash marks, on the ground under the troops
ccBoxPics = new Array();
function ccBoxPic(r)
{
   var b = ccBoxPics[r];
   if(b){ return b; }
   var n = r * 2 + 1;
   var w = n * 32;
   var h = n * 16;
   b = new flash.display.BitmapData(w,h,true,0x30FFD400);
   ccBoxPics[r] = b;
   var y = 0;
   while(y < h)
   {
      // one row of slanting marks, sixteen apart
      var x = -((y * 2) % 16);
      while(x < w)
      {
         b.fillRect(new flash.geom.Rectangle(x,y,4,1),0x90FFD400);
         x += 16;
      }
      y++;
   }
   var i = 1;
   while(i < n)
   {
      b.fillRect(new flash.geom.Rectangle(i * 32,0,1,h),0xA0FFE640);
      b.fillRect(new flash.geom.Rectangle(0,i * 16,w,1),0xA0FFE640);
      i++;
   }
   b.fillRect(new flash.geom.Rectangle(0,0,w,2),0xFFFFE100);
   b.fillRect(new flash.geom.Rectangle(0,h - 2,w,2),0xFFFFE100);
   b.fillRect(new flash.geom.Rectangle(0,0,2,h),0xFFFFE100);
   b.fillRect(new flash.geom.Rectangle(w - 2,0,2,h),0xFFFFE100);
   return b;
}
function ccBoxShow(C)
{
   var l = C.selected;
   var s = "";
   var i = 0;
   var b;
   while(i < l.length)
   {
      b = l[i].ccBox;
      if(b && l[i].active){ s += b.x + "," + b.y + "," + b.r + ";"; }
      i++;
   }
   if(s == C.ccBoxS){ return undefined; }
   C.ccBoxS = s;
   var a = C.parent.arena;
   var m = C.ccBoxM;
   if(!m)
   {
      m = a.MC.createEmptyMovieClip("minerbox",-2);
      C.ccBoxM = m;
      C.ccBoxN = 0;
   }
   var n = 0;
   i = 0;
   while(i < l.length)
   {
      b = l[i].ccBox;
      if(b && l[i].active)
      {
         var p = m.createEmptyMovieClip("b" + n,n + 1);
         p.attachBitmap(ccBoxPic(b.r),1,"never",false);
         p._xscale = p._yscale = a.tileSize / 32 * 100;
         p._x = (b.x - b.r - 1) * a.tileSize;
         p._y = (b.y - b.r - 1) * a.tileSize / 2;
         n++;
      }
      i++;
   }
   i = n;
   while(i < C.ccBoxN)
   {
      m["b" + i].removeMovieClip();
      i++;
   }
   C.ccBoxN = n;
}
