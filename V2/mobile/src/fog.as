// The fog of war: one picture per block of 6 x 8 tiles, and only tiles whose edges changed are painted again.
// The original set all tiles anew, twice, whenever a unit saw one more of them. In a skirmish it also closes again (soft.as).
function Shroud(parent)
{
   this.parent = parent;
   this.cols = this.parent.cols;
   this.rows = this.parent.rows;
   this.tiles = new Array();
   this.codes = new Array();
   this.todo = new Array();
   this.active = true;
   this.all = false;
   this.count = 0;
   this.n = Math.ceil(this.cols / 6);
   this.src = cfPic("cc_fog");
   this.p = new flash.geom.Point(0,0);
   this.r = new Array();
   this.b = new Array();
   this.c = new Array();
   this.left = new Array();
   this.handle = function()
   {
      this.count++;
      var on = this.active && !this.all;
      if(on != this.shown)
      {
         this.shown = on;
         this.MC._visible = on;
         this.parent.radar.MCshroud._visible = on;
      }
      if(ccSkOn){ ccSoftDraw(this.parent.parent); }
      if(this.todo.length){ this.update(); }
      if(this.blur && (this.count < 3 || !(this.count % 4)))
      {
         this.blur = false;
         var R = this.parent.radar;
         R.shroudBitmap.applyFilter(R.raw,R.raw.rectangle,R.zero,R.blurFilter);
      }
   };
   // the four letters of the original's fog pictures: is there open ground up right, down right, down left, up left
   this.update = function()
   {
      var l = this.todo;
      var t = this.tiles;
      var mark = new Object();
      var i = l.length - 1;
      this.todo = new Array();
      this.blur = true;
      // the radar's picture: first what has closed, then what is open there and round it
      while(i > -1)
      {
         if(!t[l[i].x][l[i].y]){ this.spot(l[i].x,l[i].y,4278190080); }
         i--;
      }
      i = l.length - 1;
      while(i > -1)
      {
         var tx = l[i].x;
         var ty = l[i].y;
         i--;
         if(t[tx][ty]){ this.spot(tx,ty,0); }
         else
         {
            var qx = tx - 1;
            while(qx <= tx + 1)
            {
               var qy = ty - 1;
               while(qy <= ty + 1)
               {
                  if(t[qx][qy]){ this.spot(qx,qy,0); }
                  qy++;
               }
               qx++;
            }
         }
         var x = max(1,tx - 1);
         while(x <= tx + 1 && x <= this.cols)
         {
            var y = max(1,ty - 1);
            while(y <= ty + 1 && y <= this.rows)
            {
               var k = x * 64 + y;
               if(!mark[k])
               {
                  mark[k] = true;
                  var c = t[x];
                  var v = 15;
                  if(!c[y])
                  {
                     var e = t[x + 1];
                     var w = t[x - 1];
                     v = (c[y - 1] || e[y - 1] || e[y] ? 8 : 0) + (e[y] || e[y + 1] || c[y + 1] ? 4 : 0) + (c[y + 1] || w[y + 1] || w[y] ? 2 : 0) + (w[y] || w[y - 1] || c[y - 1] ? 1 : 0);
                  }
                  if(v != this.codes[x][y])
                  {
                     this.paint(x,y,v,this.codes[x][y]);
                     this.codes[x][y] = v;
                  }
               }
               y++;
            }
            x++;
         }
      }
   };
   this.spot = function(x, y, c)
   {
      var R = this.parent.radar;
      var s = R.tileSize;
      if(x > 0 && y > 0 && x <= this.cols && y <= this.rows)
      {
         R.raw.fillRect(new flash.geom.Rectangle((x - 1.5) * s + R.marginX,(y - 1.5) * s + R.marginY,s * 2,s * 2),c);
      }
   };
   this.open = function(x, y)
   {
      var c = this.tiles[x];
      if(!c || c[y] || y < 0 || y > this.rows + 1){ return undefined; }
      c[y] = true;
      this.todo.push({x:x,y:y});
   };
   this.cover = function(x, y)
   {
      if(!this.tiles[x][y]){ return undefined; }
      this.tiles[x][y] = false;
      this.todo.push({x:x,y:y});
   };
   this.paint = function(x, y, v, old)
   {
      var bx = Math.floor((x - 1) / 6);
      var by = Math.floor((y - 1) / 8);
      var k = bx + by * this.n;
      var o = this.b[k];
      if(!o)
      {
         // until now this block was plain black, or all of it in the open
         o = new flash.display.BitmapData(min(6,this.cols - bx * 6) * 48,min(8,this.rows - by * 8) * 24,true,this.left[k] ? 4278190080 : 0);
         this.b[k] = o;
         this.c[k].attachBitmap(o,1,"auto",true);
         this.c[k]._xscale = 200;
         this.c[k]._yscale = 200;
         this.c[k]._visible = true;
      }
      this.p.x = (x - 1 - bx * 6) * 48;
      this.p.y = (y - 1 - by * 8) * 24;
      o.copyPixels(this.src,this.r[v],this.p);
      if(v == 15)
      {
         this.left[k]--;
         if(!this.left[k])
         {
            // all of it is in the open
            this.c[k]._visible = false;
            o.dispose();
            this.b[k] = false;
         }
      }
      else if(old == 15){ this.left[k]++; }
   };
   this.reset = function()
   {
      this.MC = this.parent.MC.createEmptyMovieClip("shroud",9999900);
      var i = 0;
      while(i < 16)
      {
         this.r[i] = new flash.geom.Rectangle(i % 4 * 48,Math.floor(i / 4) * 24,48,24);
         i++;
      }
      i = 0;
      while(i <= this.cols + 1)
      {
         this.tiles[i] = new Array();
         this.codes[i] = new Array();
         var j = 1;
         while(j <= this.rows)
         {
            this.codes[i][j] = 0;
            j++;
         }
         i++;
      }
      var m = Math.ceil(this.rows / 8);
      i = 0;
      while(i < this.n * m)
      {
         var bx = i % this.n;
         var by = Math.floor(i / this.n);
         var w = min(6,this.cols - bx * 6);
         var h = min(8,this.rows - by * 8);
         var c = this.MC.createEmptyMovieClip("b" + i,i + 1);
         c._x = bx * 576;
         c._y = by * 384;
         // plain black until something in it has been seen: one tiny picture, stretched
         c.attachBitmap(cfBlack,1,"auto",false);
         c._xscale = w * 1200;
         c._yscale = h * 600;
         this.c[i] = c;
         this.left[i] = w * h;
         i++;
      }
      var R = this.parent.radar;
      R.raw = new flash.display.BitmapData(R.MCwidth,R.MCheight,true,4278190080);
      R.zero = new flash.geom.Point(0,0);
      this.blur = true;
   };
   this.clear = function()
   {
      this.all = true;
   };
   // is this tile still in the dark, with no open ground next to it
   this.dark = function(x, y)
   {
      return this.active && !this.all && this.codes[x][y] === 0;
   };
   this.reveal = function(x, y, spread)
   {
      if(!spread){ return undefined; }
      var l = cbDisc[spread];
      var i = l.length - 1;
      while(i > -1)
      {
         var c = this.tiles[x + l[i][0]];
         var j = y + l[i][1];
         if(c && !c[j] && j > -1 && j < this.rows + 2)
         {
            c[j] = true;
            this.todo.push({x:x + l[i][0],y:j});
         }
         i--;
      }
   };
   this.free = function()
   {
      for(var i in this.b)
      {
         if(this.b[i]){ this.b[i].dispose(); }
      }
      this.parent.radar.raw.dispose();
      this.parent.radar.shroudBitmap.dispose();
      this.parent.radar.tileBitmap.dispose();
   };
   this.reset();
}
