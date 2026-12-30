// ---- drawing and route finding, reworked so the player has far less to do ----
// Flash games run in Ruffle, which draws the whole picture again every frame. The original kept about two thousand still
// pieces on the map and worked many of them out again every turn. Here still things are painted once, moving things are
// touched only when they change, and nothing outside the view is drawn. The rules and the look are the original's.
cfTab = false;
cfPics = new Object();
cfBlack = new flash.display.BitmapData(8,8,false,0);
cfArt = new Object();
// pictures packed inside the file, unpacked once
function cfPic(n)
{
   if(!cfArt[n]){ cfArt[n] = flash.display.BitmapData.loadBitmap(n); }
   return cfArt[n];
}
// ---- three sets of pictures: the original's, the same ones upscaled to twice the size, and in 16-bit at about half of it ----
// units, buildings and films have complete further versions; in the menus and the sidebar every picture is a little clip that
// holds all three and shows the one that _global.ccSet asks for: 1, 2 or 3
function cfFine(n){ return ccSet == 2 ? n + "_hd" : ccSet == 3 ? n + "_px" : n; }
function cfSwap(m, f)
{
   if(m.ccW)
   {
      m.gotoAndStop(f);
      return undefined;
   }
   for(var k in m)
   {
      var c = m[k];
      if(typeof c == "movieclip" && c._parent == m){ cfSwap(c,f); }
   }
}
// changes everything that is on the screen to set 0, 1 or 2
function cfArtSet(k)
{
   var f = k + 1;
   _global.ccSet = f;
   // by hand, since the scripts keep things of the same names on the main timeline
   cfSwap(panel.MC,f);
   cfSwap(panel.game.MC,f);
   cfSwap(ccL,f);
   var L = panel.game.level;
   if(!L.arena.ccG){ return undefined; }
   L.arena.ccG.fit();
   L.arena.ccG.look();
   var i = L.units.length - 1;
   while(i > -1)
   {
      if(L.units[i].active)
      {
         L.units[i].ccDress();
         L.units[i].draw();
      }
      i--;
   }
   i = L.buildings.length - 1;
   while(i > -1)
   {
      if(L.buildings[i].active)
      {
         L.buildings[i].ccDress();
         L.buildings[i].draw();
      }
      i--;
   }
}
// a character of the map data as a number
function cfCode(c)
{
   if(!cfTab)
   {
      cfTab = new Object();
      var q = ccAscii();
      var n = q.length - 1;
      while(n > -1)
      {
         cfTab["c" + q[n]] = n;
         n--;
      }
   }
   return cfTab["c" + c];
}
// ---- a whole map as the radar shows it: 8 x 8 dots a tile ----
function cfMapPic(n)
{
   if(cfPics["m" + n]){ return cfPics["m" + n]; }
   var D = ccGameData();
   var s = D["map" + n];
   var cols = cfCode(s[0]);
   var rows = cfCode(s[1]);
   var o = new flash.display.BitmapData(cols * 8,rows * 8,false,12868654);
   var src = cfPic("cc_mini");
   var r = new flash.geom.Rectangle(0,0,8,8);
   var p = new flash.geom.Point(0,0);
   var i = cols * rows - 1;
   while(i > -1)
   {
      var id = cfCode(s[i + 2]);
      if(id)
      {
         var k = cfCode(D.tiles[id]) & 16 ? 50 : id - 1;
         r.x = k % 10 * 8;
         r.y = Math.floor(k / 10) * 8;
         p.x = i % cols * 8;
         p.y = Math.floor(i / cols) * 8;
         o.copyPixels(src,r,p);
      }
      i--;
   }
   cfPics["m" + n] = o;
   return o;
}
// ---- the ground: rocks, crystals and scorch marks in one picture per block of 6 x 8 tiles, painted when first seen ----
function CfGround(A)
{
   this.A = A;
   this.MC = A.tileMC;
   this.n = Math.ceil(A.cols / 6);
   this.m = Math.ceil(A.rows / 8);
   this.b = new Array();
   this.t = new Array();
   this.s = new Array();
   this.p = new flash.geom.Point(0,0);
   // the sheet of tiles in use, and its scale; blocks painted from another one are forgotten
   this.fit = function()
   {
      this.free();
      var K = ccSet == 2 ? 2 : ccSet == 3 ? 0.5 : 1;
      this.K = K;
      this.src = cfPic(cfFine(this.A.ccSnow ? "cc_snow" : "cc_tiles"));
      this.r = new Array();
      var i = 0;
      while(i < 54)
      {
         this.r[i] = new flash.geom.Rectangle(i % 10 * 96 * K,Math.floor(i / 10) * 48 * K,96 * K,48 * K);
         i++;
      }
   };
   // a tile joins its block; it is painted with the block, or at once when the block is already there
   this.add = function(t)
   {
      var k = Math.floor((t.x - 1) / 6) + Math.floor((t.y - 1) / 8) * this.n;
      t.ccK = k;
      if(!this.t[k]){ this.t[k] = new Array(); }
      this.t[k].push(t);
   };
   this.cell = function(t)
   {
      var o = this.b[t.ccK];
      if(!o){ return undefined; }
      this.p.x = (t.x - 1) % 6 * 96 * this.K;
      this.p.y = (t.y - 1) % 8 * 48 * this.K;
      o.copyPixels(this.src,this.r[t.bait ? 49 + t.ccF : t.id - 1],this.p);
   };
   // the crystals of a tile are gone for good
   this.bare = function(t)
   {
      var l = this.t[t.ccK];
      var i = l.length - 1;
      while(i > -1)
      {
         if(l[i] == t){ l.splice(i,1); }
         i--;
      }
      var o = this.b[t.ccK];
      if(o){ o.fillRect(new flash.geom.Rectangle((t.x - 1) % 6 * 96 * this.K,(t.y - 1) % 8 * 48 * this.K,96 * this.K,48 * this.K),0); }
   };
   this.stamp = function(o, k, z)
   {
      var q = cfPic(cfFine(z.big ? "cc_scorch2" : "cc_scorch"));
      this.p.x = Math.floor((z.x - k % this.n * 576) * this.K);
      this.p.y = Math.floor((z.y - Math.floor(k / this.n) * 384) * this.K);
      o.copyPixels(q,q.rectangle,this.p,null,null,true);
   };
   this.make = function(k)
   {
      var bx = k % this.n;
      var by = Math.floor(k / this.n);
      var o = new flash.display.BitmapData(min(6,this.A.cols - bx * 6) * 96 * this.K,min(8,this.A.rows - by * 8) * 48 * this.K,true,0);
      this.b[k] = o;
      var l = this.t[k];
      var i = l.length - 1;
      while(i > -1)
      {
         this.cell(l[i]);
         i--;
      }
      l = this.s[k];
      i = 0;
      while(i < l.length)
      {
         this.stamp(o,k,l[i]);
         i++;
      }
      var c = this.MC.createEmptyMovieClip("g" + k,k + 1);
      c.attachBitmap(o,1,"auto",this.K > 1);
      c._xscale = 100 / this.K;
      c._yscale = 100 / this.K;
      c._x = bx * 576;
      c._y = by * 384;
   };
   // blocks in or near the view that are not there yet
   this.look = function()
   {
      var A = this.A;
      var x1 = min(this.n - 1,Math.floor((A.viewWidth - A.ccX + 60) / 576));
      var y1 = min(this.m - 1,Math.floor((A.viewHeight - A.ccY + 60) / 384));
      var y = max(0,Math.floor((- A.ccY - 60) / 384));
      while(y <= y1)
      {
         var x = max(0,Math.floor((- A.ccX - 60) / 576));
         while(x <= x1)
         {
            var k = x + y * this.n;
            if(!this.b[k] && (this.t[k] || this.s[k])){ this.make(k); }
            x++;
         }
         y++;
      }
   };
   // a burn mark, in map pixels; it can lie across several blocks
   this.scorch = function(x, y, big)
   {
      var z = {x:Math.round(x) - (big ? 250 : 25),y:Math.round(y) - (big ? 150 : 15),big:big};
      var x1 = min(this.n - 1,Math.floor((z.x + (big ? 499 : 49)) / 576));
      var y1 = min(this.m - 1,Math.floor((z.y + (big ? 299 : 29)) / 384));
      var j = max(0,Math.floor(z.y / 384));
      while(j <= y1)
      {
         var i = max(0,Math.floor(z.x / 576));
         while(i <= x1)
         {
            var k = i + j * this.n;
            if(!this.s[k]){ this.s[k] = new Array(); }
            this.s[k].push(z);
            if(this.b[k]){ this.stamp(this.b[k],k,z); }
            i++;
         }
         j++;
      }
   };
   this.free = function()
   {
      for(var i in this.b){ this.b[i].dispose(); }
      this.b = new Array();
   };
   this.fit();
}
// ---- the radar's picture and blips ----
function cfRadarPic(R)
{
   var p = R.MC.createEmptyMovieClip("pic",1);
   var b = cfMapPic(ccMapOf(R.parent.parent.level));
   if(ccBig)
   {
      // one of its own, since crystals leave it
      R.ccPic = new flash.display.BitmapData(b.width,b.height,false,0);
      R.ccPic.copyPixels(b,new flash.geom.Rectangle(0,0,b.width,b.height),new flash.geom.Point(0,0));
      b = R.ccPic;
   }
   p.attachBitmap(b,1,"auto",true);
   p._x = R.marginX;
   p._y = R.marginY;
   p._xscale = R.tileSize / 8 * 100;
   p._yscale = R.tileSize / 8 * 100;
   R.MCblips = R.MC.createEmptyMovieClip("blips",2);
   R.n = 0;
}
function cfRadarBare(R, t){ R.ccPic.fillRect(new flash.geom.Rectangle((t.x - 1) * 8,(t.y - 1) * 8,8,8),12868654); }
function cfRadarRun(R)
{
   var A = R.parent;
   var L = A.parent;
   if(R.active != R.prevActive)
   {
      if(R.active || R.prevActive)
      {
         L.parent.sfx.play(R.active ? "INT_radaronline" : "INT_radaroffline");
         R.flash.gotoAndPlay("flash");
      }
      R.MC._visible = R.active ? true : false;
      R.prevActive = R.active ? true : false;
   }
   if(!R.active){ return undefined; }
   var al = L.ccAl;
   if(al && L.count - al.t < 90 && !((L.count - al.t) % 16))
   {
      var pu = R.MC.attachMovie("pulse","ccpulse",20);
      pu._xscale = 45;
      pu._yscale = 45;
      pu._x = al.x * R.scaler + R.marginX;
      pu._y = al.y * R.scaler + R.marginY;
   }
   R.MCportal._x = - A.posX * R.scaler + R.marginX;
   R.MCportal._y = - A.posY * 2 * R.scaler + R.marginY;
   // the dots move less than a pixel a turn, so every third turn is plenty
   R.n++;
   if(R.n % 3 != 1){ return undefined; }
   var g = R.MCblips;
   g.clear();
   cfBlips(g,R,L,"good",16777215);
   cfBlips(g,R,L,"evil",0);
   if(ccSkOn){ cfBlipCrates(g,R,L); }
}
function cfBlips(g, R, L, team, col)
{
   var s = R.scaler;
   var mx = R.marginX;
   var my = R.marginY;
   var ts = R.tileSize;
   var l = L.units;
   var i = l.length - 1;
   var x;
   var y;
   g.beginFill(col,100);
   while(i > -1)
   {
      var o = l[i];
      if(o.team == team && o.active && o.posX > 0 && !(ccSkOn && o.stats.pickup) && ccShown(L,o))
      {
         x = o.posX * s + mx - 1;
         y = o.posY * s + my - 1;
         g.moveTo(x,y);
         g.lineTo(x + 2,y);
         g.lineTo(x + 2,y + 2);
         g.lineTo(x,y + 2);
         g.lineTo(x,y);
      }
      i--;
   }
   l = L.buildings;
   i = l.length - 1;
   while(i > -1)
   {
      o = l[i];
      if(o.team == team && o.active && o.posX > 0 && ccShown(L,o))
      {
         var w = ts * o.stats.width;
         var h = ts * (o.stats.height - 1);
         x = o.posX * s + mx - w / 2;
         y = o.posY * s + my - h / 2;
         g.moveTo(x,y);
         g.lineTo(x + w,y);
         g.lineTo(x + w,y + h);
         g.lineTo(x,y + h);
         g.lineTo(x,y);
      }
      i--;
   }
   g.endFill();
}
// supply crates belong to nobody: larger dots in gold
function cfBlipCrates(g, R, L)
{
   var i = L.units.length - 1;
   while(i > -1)
   {
      var o = L.units[i];
      if(o.stats.pickup && o.active && ccShown(L,o))
      {
         var x = o.posX * R.scaler + R.marginX - 2;
         var y = o.posY * R.scaler + R.marginY - 2;
         g.beginFill(16763904,100);
         g.moveTo(x,y);
         g.lineTo(x + 4,y);
         g.lineTo(x + 4,y + 4);
         g.lineTo(x,y + 4);
         g.lineTo(x,y);
         g.endFill();
      }
      i--;
   }
}
// ---- a laser beam: the original drew a line through a glow filter; the same bright line in a soft band needs none ----
function cfBeam(m, x, y, tx, ty, col)
{
   m.lineStyle(15,col,18);
   m.moveTo(x,y);
   m.lineTo(tx,ty);
   m.lineStyle(12,col,20);
   m.moveTo(x,y);
   m.lineTo(tx,ty);
   m.lineStyle(9,col,22);
   m.moveTo(x,y);
   m.lineTo(tx,ty);
   m.lineStyle(3,col,100);
   m.moveTo(x,y);
   m.lineTo(tx,ty);
}
// ---- dashed lines from a unit to where it is going: kept and moved instead of made anew every turn ----
function cfLine(C, x, y, tx, ty)
{
   var k = C.ccLn;
   var l = C.ccLp[k];
   if(!l)
   {
      l = C.drawMC.attachMovie("dashedline","l" + k,10 + k);
      C.ccLp[k] = l;
   }
   l._visible = true;
   l._x = x;
   l._y = y;
   l._xscale = tx - x;
   l._yscale = ty - y;
   C.ccLn = k + 1;
}
function cfLines(C)
{
   if(!C.ccLp)
   {
      C.ccLp = new Array();
      C.ccLn = 0;
      C.ccLw = 0;
      C.drawMC = C.parent.arena.tileMC.createEmptyMovieClip("draw",9999998);
   }
   var i = C.ccLn;
   while(i < C.ccLw)
   {
      C.ccLp[i]._visible = false;
      i++;
   }
   C.ccLw = C.ccLn;
   C.ccLn = 0;
}
// the line and mark of a rally point
function cfRally(C, b, r)
{
   if(!r)
   {
      if(C.ccRo)
      {
         C.ccRo = false;
         C.ccRl._visible = false;
         C.ccRm._visible = false;
      }
      return undefined;
   }
   if(!C.ccRl)
   {
      C.ccRl = C.drawMC.attachMovie("dashedline","ccrl",9001);
      C.ccRm = C.drawMC.attachMovie("marker","ccrm",9002);
   }
   C.ccRo = true;
   C.ccRl._visible = true;
   C.ccRm._visible = true;
   C.ccRl._x = b.posX;
   C.ccRl._y = b.posY / 2;
   C.ccRl._xscale = r.x - b.posX;
   C.ccRl._yscale = (r.y - b.posY) / 2;
   C.ccRm._x = r.x;
   C.ccRm._y = r.y / 2;
}
// ---- the same list again while nothing in it is gone ----
function cfAlive(l)
{
   var i = l.length - 1;
   while(i > -1)
   {
      if(!l[i].active){ break; }
      i--;
   }
   if(i < 0){ return l; }
   var o = new Array();
   i = 0;
   while(i < l.length)
   {
      if(l[i].active){ o.push(l[i]); }
      i++;
   }
   return o;
}
// is this spot of the map, in map pixels, within m pixels of the view
function cfNear(a, x, y, m)
{
   x += a.ccX;
   y += a.ccY;
   return x > - m && y > - m && x < a.viewWidth + m && y < a.viewHeight + m;
}
// changing the player's picture quality makes it set up its drawing again, so only when it really changes
cfQ = "";
function cfQuality(q)
{
   if(q != cfQ)
   {
      cfQ = q;
      _quality = q;
   }
}
// ---- picking units ----
// the unit under a point: of several, the one nearest to it
function cfHit(L, x, y)
{
   var best = false;
   var bd = 99999999;
   var l = L.units;
   var i = l.length - 1;
   while(i > -1)
   {
      var u = l[i];
      i--;
      if(u.active && u.checkForHit(x,y) && ccShown(L,u))
      {
         var dx = u.posX - x;
         var dy = u.posY - u.stats.altitudeT2 - u.stats.size2 - y;
         var d = dx * dx + dy * dy;
         if(d < bd)
         {
            bd = d;
            best = u;
         }
      }
   }
   return best;
}
// a near miss counts: the closest unit within r points of the screen, else the ground in front of a building, which
// belongs to it as well. The control then stands on what was found; false when there was nothing
function cfSnap(C, r, friends)
{
   var L = C.parent;
   var sx = C.posX;
   var sy = C.posY;
   var best = false;
   var bd = 9999;
   var l = L.units;
   var i = l.length - 1;
   while(i > -1 && !C.advancedCursorState)
   {
      var u = l[i];
      i--;
      if(u.active && !u.stats.pickup && (!u.friend || friends) && ccShown(L,u))
      {
         var d = distance(u.posX,u.posY - u.stats.altitudeT2 - u.stats.size2,sx,sy) - u.stats.size;
         if(d < r / L.arena.ccZ && d < bd)
         {
            best = u;
            bd = d;
         }
      }
   }
   if(best)
   {
      C.posX = best.posX;
      C.posY = best.posY - best.stats.altitudeT2 - best.stats.size2;
   }
   l = L.buildings;
   i = l.length - 1;
   while(i > -1 && !best)
   {
      var b = l[i];
      var t = b.stats;
      i--;
      if(b.active && (!b.friend || friends) && ccShown(L,b) && sx > (t.topLeftX - 1) * 96 && sx < (t.topLeftX + t.width - 1) * 96 && sy > (t.topLeftY - 1) * 96 && sy < (t.topLeftY + t.height - 1) * 96)
      {
         best = b;
         C.posY = (t.topLeftY + t.height - 2) * 96 - 10;
      }
   }
   if(!best){ return false; }
   C.tilePos = L.arena.translatePos(C.posX,C.posY);
   C.doCursor();
   if(C.activeTarget){ return best; }
   C.posX = sx;
   C.posY = sy;
   C.tilePos = L.arena.translatePos(sx,sy);
   C.doCursor();
   return false;
}
// everybody whose body touches the box. A mixed box leaves the miners at work, unless all are asked for.
function cfBox(C, all)
{
   var L = C.parent;
   var x1 = min(C.posX,C.pressX);
   var x2 = max(C.posX,C.pressX);
   var y1 = min(C.posY,C.pressY);
   var y2 = max(C.posY,C.pressY);
   var a = new Array();
   var others = 0;
   var n = 0;
   var l = L.units;
   var i = l.length - 1;
   while(i > -1)
   {
      var u = l[i];
      var s = u.stats;
      i--;
      if(u.active && u.posX > 0 && u.team == L.parent.team && !s.pickup)
      {
         var y = u.posY - s.altitudeT2 - s.size2;
         if(u.posX + s.size2 > x1 && u.posX - s.size2 < x2 && y + s.size2 > y1 && y - s.size2 < y2)
         {
            a.push(u);
            if(!s.miner){ others++; }
         }
      }
   }
   i = a.length - 1;
   while(i > -1)
   {
      if((all || !others || !a[i].stats.miner) && !a[i].selected)
      {
         a[i].selected = true;
         n++;
      }
      i--;
   }
   if(n){ L.parent.sfx.play("INT_cursor_select"); }
}
// how to let go of a selection is said in the training missions, and elsewhere until the player has done it three times
// ---- which tiles are taken, worked out only in turns when somebody asks ----
function cfUsed(L)
{
   var a = L.arena;
   if(a.ccU){ return a.useds; }
   a.ccU = true;
   a.ccUn = a.ccUn ? a.ccUn + 1 : 1;
   var U = new Array();
   var T = a.tiles;
   var i = 0;
   while(i < T.length)
   {
      U[i] = T[i].slice();
      i++;
   }
   var l = a.baitList;
   i = l.length - 1;
   while(i > -1)
   {
      U[l[i].x][l[i].y] = true;
      i--;
   }
   i = 0;
   while(i < L.units.length)
   {
      var u = L.units[i];
      if(u.active && !u.stats.altitude)
      {
         // the crystals under it count as well, or a building could be put on both
         var w = U[u.tilePos.x][u.tilePos.y];
         u.ccOre = w === true || w.isUnit && w.ccOreN == a.ccUn && w.ccOre ? true : false;
         u.ccOreN = a.ccUn;
         U[u.tilePos.x][u.tilePos.y] = u;
      }
      i++;
   }
   i = 0;
   while(i < L.buildings.length)
   {
      var b = L.buildings[i];
      if(b.active)
      {
         var s = b.stats;
         var x = s.topLeftX;
         while(x < s.topLeftX + s.width)
         {
            U[x][s.topLeftY + s.height - 1] = b;
            x++;
         }
         var y = s.topLeftY;
         while(y < s.topLeftY + s.height - 1)
         {
            U[s.topLeftX + s.width - 1][y] = b;
            y++;
         }
      }
      i++;
   }
   a.useds = U;
   return U;
}
