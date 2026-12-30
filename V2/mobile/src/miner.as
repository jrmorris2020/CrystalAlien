// ---- miners in a skirmish: a box of crystals for each ----
// A miner that is sent to a crystal works in two by two tiles with that crystal among them and comes back there. The original's took
// the next best crystals after every bite and wandered up to sixteen tiles, often enough over to the enemy. A box never grows: what
// it holds is all its miner has, so where a miner is sent matters. The same for both sides
ccRipe = 25;
ccBoxN = 2;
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
// what a box with this upper left tile is worth: its crystals, the fuller the better, and hardly anything for those that another
// miner of the side already has
function ccBoxWorth(L, D, x, y, taken)
{
   var v = 0;
   var k = 0;
   while(k < ccBoxN * ccBoxN)
   {
      var tx = x + k % ccBoxN;
      var ty = y + Math.floor(k / ccBoxN);
      var q = L.arena.baits[tx][ty];
      if(ccBoxHas(taken,tx,ty)){ v -= 1.5; }
      else if(q && D[tx][ty]){ v += 2 + min(q,100) / 1000; }
      k++;
   }
   return v;
}
function ccBoxHas(l, x, y)
{
   var i = l.length - 1;
   while(i > -1)
   {
      if(x >= l[i].x && x < l[i].x + ccBoxN && y >= l[i].y && y < l[i].y + ccBoxN){ return true; }
      i--;
   }
   return false;
}
// the best box that holds this tile; tx and ty are the tile itself, where the miner goes first
function ccBoxRound(L, side, x, y, taken)
{
   var D = L.ccD[side].d;
   var best = false;
   var bs = -9999;
   var k = 0;
   while(k < ccBoxN * ccBoxN)
   {
      var bx = x - k % ccBoxN;
      var by = y - Math.floor(k / ccBoxN);
      var v = ccBoxWorth(L,D,bx,by,taken);
      if(v > bs)
      {
         bs = v;
         best = {x:bx,y:by,tx:x,ty:y,v:v};
      }
      k++;
   }
   return best;
}
function ccBoxNew(L, side, x, y, taken)
{
   var best = ccBoxRound(L,side,x,y,taken);
   // the crystal that was tapped is another miner's: the best box near by
   if(!ccBoxHas(taken,x,y)){ return best; }
   var l = L.arena.baitList;
   var D = L.ccD[side].d;
   var i = l.length - 1;
   while(i > -1)
   {
      var tx = l[i].x;
      var ty = l[i].y;
      var d = Math.max(Math.abs(tx - x),Math.abs(ty - y));
      i--;
      if(d < 6 && D[tx][ty] && !ccBoxHas(taken,tx,ty))
      {
         var b = ccBoxRound(L,side,tx,ty,taken);
         b.v -= d;
         if(b.v > best.v){ best = b; }
      }
   }
   return best;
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
   var x = b.x;
   while(x < b.x + ccBoxN)
   {
      var y = b.y;
      while(y < b.y + ccBoxN)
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
// on to the next bite. When nothing in the box is ripe, the miner takes home what it has, or nibbles at what is growing until there
// is something to take home
function ccGraze(n)
{
   var u = n.parent;
   var L = u.parent;
   var t = ccBoxBest(L,u,ccRipe);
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
ccBoxB = false;
function ccBoxPic()
{
   var b = ccBoxB;
   if(b){ return b; }
   var n = ccBoxN;
   var w = n * 32;
   var h = n * 16;
   b = new flash.display.BitmapData(w,h,true,0x30FFD400);
   ccBoxB = b;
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
      if(b && l[i].active){ s += b.x + "," + b.y + ";"; }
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
         p.attachBitmap(ccBoxPic(),1,"never",false);
         p._xscale = p._yscale = a.tileSize / 32 * 100;
         p._x = (b.x - 1) * a.tileSize;
         p._y = (b.y - 1) * a.tileSize / 2;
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
