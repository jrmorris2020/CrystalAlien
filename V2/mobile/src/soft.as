// ---- soft fog and the satellite's pulse, in a skirmish only ----
// The black fog says where a side has never been (fog.as, ccEye). On top of that every tile remembers when it was last looked at.
// After about a minute out of sight it goes dim: the ground stays drawn, enemy troops and buildings in it vanish. A satellite no
// longer lifts the fog: it sends a pulse that says where things are at that moment. A person has to remember what stood where; the
// computer goes by the same knowledge at every skill (ccSpot, kn).
// The rules here use turns and tiles only; everything that draws is at the end and changes nothing.
// turns until ground out of sight goes dim, and turns between two pulses: 1380 are a minute
ccSoftT = 1380;
ccPulseT = 1380;
// every Radar Station and every Satellite Uplink after the first one makes pulses that much more frequent
ccPulseMore = 0.1;
// whoever fires at somebody is seen by him for so long, wherever he stands or drives
ccShotT = 115;
// how fast the ring spreads, in map units a turn, and how long a bubble lasts
ccPulseV = 110;
ccBubbleT = 69;
// the computer remembers an army it lost sight of for so long
ccSoftMem = 4140;
ccSoftDisc = [];
function ccSoftDiscs()
{
   var r = 1;
   while(r <= 5)
   {
      var l = new Array();
      var i = - r;
      while(i <= r)
      {
         var j = - r;
         while(j <= r)
         {
            if(i * i + j * j <= r * r + 1){ l.push([i,j]); }
            j++;
         }
         i++;
      }
      ccSoftDisc[r] = l;
      r++;
   }
   ccSoftDisc[1] = [[0,0]];
}
ccSoftDiscs();
// at: the turn each tile was last looked at; kn: enemy buildings this side knows of; gh: those of them that are gone, which it does
// not know yet; mem: enemy troops where they were last seen, for the computer; bub: where a pulse has just found somebody
function ccSoftNew(L)
{
   var a = ["good","evil"];
   var s = 0;
   L.ccFog = new Object();
   while(s < 2)
   {
      var F = {at:new Array(),dk:new Array(),kn:new Object(),gh:new Array(),mem:new Object(),bub:new Array(),todo:new Array(),last:-99999,ring:false,sat:false};
      var i = 0;
      while(i <= L.arena.cols + 1)
      {
         F.at[i] = new Array();
         F.dk[i] = new Array();
         var j = 0;
         while(j <= L.arena.rows + 1)
         {
            F.at[i][j] = -99999;
            F.dk[i][j] = 2;
            j++;
         }
         i++;
      }
      L.ccFog[a[s]] = F;
      s++;
   }
}
// ground a unit or building keeps in the open once it has been explored: as far as it can shoot, at least three tiles, a scout five
function ccSoftEye(o)
{
   if(o.type.substr(0,2) == "US"){ return 5; }
   return o.stats.weapon ? max(3,Math.floor(o.stats.weaponRange / 96 + 1)) : o.isBuilding ? 4 : 3;
}
function ccStamp(L, side, x, y, r)
{
   var F = L.ccFog[side];
   if(!F){ return undefined; }
   var l = ccSoftDisc[r];
   var i = l.length - 1;
   while(i > -1)
   {
      var tx = x + l[i][0];
      var ty = y + l[i][1];
      i--;
      if(tx >= 0 && ty >= 0 && tx <= L.arena.cols + 1 && ty <= L.arena.rows + 1)
      {
         F.at[tx][ty] = L.count;
         if(F.dk[tx][ty])
         {
            F.dk[tx][ty] = 0;
            F.todo.push(tx,ty);
         }
      }
   }
}
// explored, and looked at within the last minute
function ccClear(L, side, x, y)
{
   return L.ccFog[side].at[x][y] > L.count - ccSoftT && L.ccEye[side].seen[x][y] ? true : false;
}
function ccClearB(L, side, b)
{
   var s = b.stats;
   var x = s.topLeftX;
   while(x < s.topLeftX + s.width)
   {
      var y = s.topLeftY;
      while(y < s.topLeftY + s.height - 1)
      {
         if(ccClear(L,side,x,y)){ return true; }
         y++;
      }
      x++;
   }
   return false;
}
// one of the tiles round this one is in the open. The soft edge of the fog runs over them, and nobody may hide in it
function ccClearN(L, side, x, y)
{
   var i = 0;
   while(i < 9)
   {
      if(ccClear(L,side,x + cbRing[i].x,y + cbRing[i].y)){ return true; }
      i++;
   }
   return false;
}
// does this side know that it is there: troops in the open, at its edge or just after a shot, buildings once seen
function ccSpot(L, side, o)
{
   if(!L.ccFog || o.team == side && !o.stats.pickup){ return true; }
   if(o.isBuilding){ return L.ccFog[side].kn[o.ccId] ? true : false; }
   return o.ccShotT > L.count || ccClearN(L,side,o.tilePos.x,o.tilePos.y);
}
// what is drawn for whoever plays on this device, with the clear-skies cheat and the end of a match. Only for drawing and
// touch: buildings are hidden as soon as all of their ground is dim
function ccShown(L, o)
{
   if(!L.ccFog || o.friend && !o.stats.pickup || L.arena.shroud.all){ return true; }
   return o.isBuilding ? ccClearB(L,L.parent.team,o) : ccSpot(L,L.parent.team,o);
}
// a shot gives away where it came from at the moment it is fired, out of ground nobody has ever seen too
function ccShot(L, g, o)
{
   if(!L.ccFog || !g.stats || !o.stats || g.team == o.team){ return undefined; }
   g.ccShotT = L.count + ccShotT;
   ccShotAt(L,g);
}
function ccShotAt(L, g)
{
   var side = g.team == "good" ? "evil" : "good";
   var F = L.ccFog[side];
   var x = g.isBuilding ? g.stats.topLeftX : g.tilePos.x;
   var y = g.isBuilding ? g.stats.topLeftY : g.tilePos.y;
   var t = L.count - ccSoftT + ccShotT;
   if(g.isBuilding){ F.kn[g.ccId] = true; }
   if(F.at[x][y] > t && L.ccEye[side].seen[x][y]){ return undefined; }
   if(!(F.at[x][y] > t)){ F.at[x][y] = t; }
   if(F.dk[x][y])
   {
      F.dk[x][y] = 0;
      F.todo.push(x,y);
   }
   cbSee(L.ccEye[side],x,y,2);
   if(side == L.parent.team){ L.arena.shroud.reveal(x,y,2); }
}
// a building falls: whoever knew of it and cannot see it goes on believing in it. A person is not told, the computer is misled
function ccSoftLost(b)
{
   var L = b.parent;
   if(!L.ccFog || !L.active){ return undefined; }
   for(var s in L.ccFog)
   {
      var F = L.ccFog[s];
      if(s != b.team && F.kn[b.ccId] && !ccClearB(L,s,b))
      {
         F.gh.push({gone:true,isBuilding:true,active:true,ccId:b.ccId,type:b.type,team:b.team,stats:b.stats,posX:b.posX,posY:b.posY,tilePos:b.tilePos,health:b.health,healthPerc:b.healthPerc});
      }
      delete F.kn[b.ccId];
   }
}
function ccSoft(L)
{
   if(!L.ccFog){ return undefined; }
   var i = L.count % 46;
   var l = L.units;
   var s;
   var F;
   var o;
   // who stands still keeps looking; and an order to chase somebody ends where he is out of sight
   while(i < l.length)
   {
      o = l[i];
      if(o.active && !(o.posX < 0) && !o.stats.pickup)
      {
         ccStamp(L,o.team,o.tilePos.x,o.tilePos.y,ccSoftEye(o));
         if(o.target.isUnit && o.target.team != o.team && !ccSpot(L,o.team,o.target)){ o.target = false; }
      }
      i += 46;
   }
   l = L.buildings;
   i = L.count % 23;
   while(i < l.length)
   {
      o = l[i];
      if(o.active)
      {
         ccStamp(L,o.team,o.stats.topLeftX,o.stats.topLeftY,ccSoftEye(o));
         for(s in L.ccFog)
         {
            if(s != o.team && !L.ccFog[s].kn[o.ccId] && ccClearB(L,s,o)){ L.ccFog[s].kn[o.ccId] = true; }
         }
      }
      i += 23;
   }
   for(s in L.ccFog)
   {
      F = L.ccFog[s];
      if(L.count % 6 == 0)
      {
         i = F.gh.length - 1;
         while(i > -1)
         {
            if(ccClearB(L,s,F.gh[i])){ F.gh.splice(i,1); }
            i--;
         }
         F.sat = ccHas(L,s,"BH") && !ccLowPower(L,s);
         if(F.sat && L.count >= F.last + ccPulseEvery(L,s)){ ccPulse(L,s,F); }
      }
      if(F.ring){ ccPulseRun(L,s,F); }
      while(F.bub.length && L.count - F.bub[0].t > ccBubbleT){ F.bub.shift(); }
   }
}
// ---- the pulse: a ring that runs out from the satellite. What it passes gives its place away at that moment, and no more ----
function ccPulseEvery(L, side){ return Math.round(ccPulseT / (1 + ccPulseMore * (max(1,ccCount(L,side,"BF")) + ccCount(L,side,"BH") - 2))); }
function ccPulse(L, side, F)
{
   var h = L.findBuilding("BH_" + side,side);
   F.ring = {x:h.posX,y:h.posY,t:L.count};
   F.last = L.count;
   if(side == L.parent.team && !L.ccB[side]){ L.parent.sfx.play("INT_radaronline"); }
}
function ccPulseRun(L, side, F)
{
   var R = F.ring;
   var r1 = (L.count - R.t) * ccPulseV;
   var r0 = r1 - ccPulseV;
   var l = L.units;
   var i = l.length - 1;
   var d;
   while(i > -1)
   {
      var o = l[i];
      i--;
      if(o.active && o.team != side && !o.stats.pickup && !(o.posX < 0))
      {
         d = distance(o.posX,o.posY,R.x,R.y);
         if(d >= r0 && d < r1)
         {
            F.bub.push({x:o.posX,y:o.posY,t:L.count});
            // the computer: an army it knows about has moved. Strangers are only a bubble to it, as they are to a person
            if(F.mem[o.ccId]){ ccSoftKeep(L,F,o); }
         }
      }
   }
   l = L.buildings;
   i = l.length - 1;
   while(i > -1)
   {
      o = l[i];
      i--;
      if(o.active && o.team != side)
      {
         d = distance(o.posX,o.posY,R.x,R.y);
         // the fog hides it: a mark as large as the building
         if(d >= r0 && d < r1 && !ccClearB(L,side,o)){ F.bub.push({x:o.posX,y:o.posY,t:L.count,b:o.stats}); }
         if(d < r1){ F.kn[o.ccId] = true; }
      }
   }
   i = F.gh.length - 1;
   while(i > -1)
   {
      if(distance(F.gh[i].posX,F.gh[i].posY,R.x,R.y) < r1){ F.gh.splice(i,1); }
      i--;
   }
   if(r1 > distance(0,0,L.arena.cols * 96,L.arena.rows * 96)){ F.ring = false; }
}
// ---- what the computer remembers of troops out of its sight: where they were, not where they are ----
function ccSoftKeep(L, F, u)
{
   var m = F.mem[u.ccId];
   if(!m)
   {
      m = {old:true,isUnit:true,ccId:u.ccId,type:u.type,team:u.team,stats:u.stats,nav:u.nav};
      F.mem[u.ccId] = m;
   }
   m.t = L.count;
   m.active = true;
   m.posX = u.posX;
   m.posY = u.posY;
   m.tilePos = {x:u.tilePos.x,y:u.tilePos.y};
   m.health = u.health;
   m.healthPerc = u.healthPerc;
}
// the unit itself while it is in sight, else what is remembered of it, or false. For buildings the one that is believed to stand
function ccSoftSee(L, side, u)
{
   var F = L.ccFog[side];
   if(ccSpot(L,side,u))
   {
      if(u.isUnit){ ccSoftKeep(L,F,u); }
      return u;
   }
   var m = u.isUnit ? F.mem[u.ccId] : false;
   if(!m){ return false; }
   if(L.count - m.t > ccSoftMem || ccClear(L,side,m.tilePos.x,m.tilePos.y))
   {
      delete F.mem[u.ccId];
      return false;
   }
   return m;
}
function ccSoftAt(L, side, id)
{
   var o = L.ccAll[id];
   if(!L.ccFog){ return o; }
   if(o.active){ return ccSoftSee(L,side,o); }
   var g = L.ccFog[side].gh;
   var i = g.length - 1;
   while(i > -1)
   {
      if(g[i].ccId == id){ return g[i]; }
      i--;
   }
   return false;
}
// ---- the debug mode's change of sides ----
function ccSoftSwap(L)
{
   for(var s in L.ccFog)
   {
      var F = L.ccFog[s];
      F.todo = new Array();
      var x = 0;
      while(x < F.dk.length)
      {
         var y = 0;
         while(y < F.dk[x].length)
         {
            F.dk[x][y] = 2;
            y++;
         }
         x++;
      }
   }
   var V = L.ccSoftV;
   if(V){ V.pic.fillRect(V.pic.rectangle,ccSoftCol[2]); }
}
// ---- pictures: nothing below touches the match ----
// one dot of colour for every tile, stretched over the whole map with soft edges; the radar shows the same picture
ccSoftCol = [0,0x440A0C18,0x8E0A0C18];
function ccSoftView(L)
{
   var A = L.arena;
   var R = A.radar;
   var V = {sw:0,sky:A.MC.createEmptyMovieClip("softsky",9999920),dim:A.MC.createEmptyMovieClip("softdim",9999880),rdim:R.MC.createEmptyMovieClip("softdim",8),rsky:R.MC.createEmptyMovieClip("softsky",12)};
   V.pic = new flash.display.BitmapData(A.cols + 2,A.rows + 2,true,ccSoftCol[2]);
   V.dot = new flash.geom.Rectangle(0,0,1,1);
   V.dim.attachBitmap(V.pic,1,"auto",true);
   V.dim._x = - A.tileSize;
   V.dim._y = - A.tileSize / 2;
   V.dim._xscale = A.tileSize * 100;
   V.dim._yscale = A.tileSize * 50;
   V.rdim.attachBitmap(V.pic,1,"auto",true);
   V.rdim._x = R.marginX - R.tileSize;
   V.rdim._y = R.marginY - R.tileSize;
   V.rdim._xscale = R.tileSize * 100;
   V.rdim._yscale = R.tileSize * 100;
   V.on = true;
   V.sh = true;
   V.busy = false;
   L.ccSoftV = V;
   return V;
}
function ccSoftDraw(L)
{
   if(!L.ccFog){ return undefined; }
   var V = L.ccSoftV ? L.ccSoftV : ccSoftView(L);
   var F = L.ccFog[L.parent.team];
   var A = L.arena;
   var on = !A.shroud.all;
   // where no explored ground on the screen is dim, the layer costs nothing
   var sh = on && ccDimNear(A,F);
   if(sh != V.sh)
   {
      V.sh = sh;
      V.dim._visible = sh;
   }
   if(on != V.on)
   {
      V.on = on;
      V.rdim._visible = on;
   }
   if(!on)
   {
      if(V.busy){ ccSkyClear(V); }
      return undefined;
   }
   // back in the open at once; into the dark a few tiles a turn, every tile within two seconds, with a half step before it
   while(F.todo.length)
   {
      V.dot.y = F.todo.pop();
      V.dot.x = F.todo.pop();
      V.pic.fillRect(V.dot,0);
   }
   var w = A.cols + 2;
   var n = Math.ceil(w * (A.rows + 2) / 46);
   while(n > 0)
   {
      var x = V.sw % w;
      var y = Math.floor(V.sw / w);
      V.sw = V.sw + 1 < w * (A.rows + 2) ? V.sw + 1 : 0;
      n--;
      var age = L.count - F.at[x][y];
      var v = age >= ccSoftT ? 2 : age > ccSoftT - 92 ? 1 : 0;
      if(v != F.dk[x][y])
      {
         F.dk[x][y] = v;
         V.dot.x = x;
         V.dot.y = y;
         V.pic.fillRect(V.dot,ccSoftCol[v]);
      }
   }
   if(F.ring || F.bub.length){ ccSkyDraw(L,V,F); }
   else if(V.busy){ ccSkyClear(V); }
}
function ccDimNear(A, F)
{
   var x = max(0,Math.floor(- A.ccX / 96));
   var x1 = min(A.cols + 1,Math.floor((A.viewWidth - A.ccX) / 96) + 2);
   var y0 = max(0,Math.floor(- A.ccY / 48));
   var y1 = min(A.rows + 1,Math.floor((A.viewHeight - A.ccY) / 48) + 2);
   while(x <= x1)
   {
      var c = F.dk[x];
      var e = A.shroud.tiles[x];
      var y = y0;
      while(y <= y1)
      {
         if(c[y] && e[y]){ return true; }
         y++;
      }
      x++;
   }
   return false;
}
function ccSkyClear(V)
{
   V.sky.clear();
   V.rsky.clear();
   V.busy = false;
}
// the ring and the bubbles, over the black as well
function ccSkyDraw(L, V, F)
{
   var A = L.arena;
   var R = A.radar;
   var g = V.sky;
   var q = V.rsky;
   var rad = R.active && L.count % 2;
   var i;
   V.busy = true;
   g.clear();
   if(rad || !R.active){ q.clear(); }
   if(F.ring)
   {
      var r = (L.count - F.ring.t) * ccPulseV;
      var n = 72;
      var px = F.ring.x + r;
      var py = F.ring.y / 2;
      i = 1;
      while(i <= n)
      {
         var x = F.ring.x + r * Math.cos(i / n * 6.283185);
         var y = (F.ring.y + r * Math.sin(i / n * 6.283185)) / 2;
         if(cfNear(A,(x + px) / 2,(y + py) / 2,220))
         {
            g.lineStyle(9,0x7FD8FF,30);
            g.moveTo(px,py);
            g.lineTo(x,y);
            g.lineStyle(3,0xE8FAFF,85);
            g.moveTo(px,py);
            g.lineTo(x,y);
         }
         if(rad && x > 0 && y > 0 && x < A.cols * 96 && y < A.rows * 48 && px > 0 && py > 0 && px < A.cols * 96 && py < A.rows * 48)
         {
            q.lineStyle(1,0xE8FAFF,90);
            q.moveTo(px * R.scaler + R.marginX,py * 2 * R.scaler + R.marginY);
            q.lineTo(x * R.scaler + R.marginX,y * 2 * R.scaler + R.marginY);
         }
         px = x;
         py = y;
         i++;
      }
      g.lineStyle();
      q.lineStyle();
   }
   i = F.bub.length - 1;
   while(i > -1)
   {
      var b = F.bub[i];
      i--;
      var k = b.b;
      var al = 1 - (L.count - b.t) / ccBubbleT;
      if(k)
      {
         if(cfNear(A,b.x,b.y / 2,280)){ ccMark(g,(k.topLeftX - 1) * 96,(k.topLeftY - 1) * 48,k.width * 96,k.height * 48,al * 75); }
      }
      else if(cfNear(A,b.x,b.y / 2,60)){ ccBubble(g,b.x,b.y / 2,32,19,al * 75); }
      if(rad)
      {
         var wx = k ? k.width * R.tileSize : 4;
         var wy = k ? k.height * R.tileSize : 4;
         x = k ? (k.topLeftX - 1) * R.tileSize + R.marginX : b.x * R.scaler + R.marginX - 2;
         y = k ? (k.topLeftY - 1) * R.tileSize + R.marginY : b.y * R.scaler + R.marginY - 2;
         q.beginFill(0xFF2A1A,40 + al * 60);
         q.moveTo(x,y);
         q.lineTo(x + wx,y);
         q.lineTo(x + wx,y + wy);
         q.lineTo(x,y + wy);
         q.lineTo(x,y);
         q.endFill();
      }
   }
}
function ccMark(g, x, y, w, h, al)
{
   g.lineStyle(3,0xFF8A70,al);
   g.beginFill(0xFF2A1A,al * 0.75);
   g.moveTo(x,y);
   g.lineTo(x + w,y);
   g.lineTo(x + w,y + h);
   g.lineTo(x,y + h);
   g.lineTo(x,y);
   g.endFill();
   g.lineStyle();
}
function ccBubble(g, x, y, w, h, al)
{
   var k = 0.4142;
   var c = 0.7071;
   g.lineStyle(3,0xFF8A70,al);
   g.beginFill(0xFF2A1A,al * 0.75);
   g.moveTo(x + w,y);
   g.curveTo(x + w,y + h * k,x + w * c,y + h * c);
   g.curveTo(x + w * k,y + h,x,y + h);
   g.curveTo(x - w * k,y + h,x - w * c,y + h * c);
   g.curveTo(x - w,y + h * k,x - w,y);
   g.curveTo(x - w,y - h * k,x - w * c,y - h * c);
   g.curveTo(x - w * k,y - h,x,y - h);
   g.curveTo(x + w * k,y - h,x + w * c,y - h * c);
   g.curveTo(x + w,y - h * k,x + w,y);
   g.endFill();
   g.lineStyle();
}
