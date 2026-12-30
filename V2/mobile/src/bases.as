// ---- skirmish map 5: a larger battle with rules of its own ----
// ccBig is on there and off everywhere else. Both sides start with a transport, may found more home bases and build next to
// their troops, and the crystals at home run out. A side has lost when its last base falls.
ccBig = false;
// what is different from the other skirmish maps (extras.as)
ccBigB = {BA:{max:3,maxHealth:4500}};
ccBigNeed = {BA:["BA","BC"]};
// miners: so many with one base, and so many more for every further one
ccBigMine = [4,2];
// Building ground is measured from the two first bases for the whole match, as on the other maps, so nobody can creep forward from
// base to base. It ends just short of the crystals in the middle
ccBigOurs = 0.85;
// towers stand side by side: each one touches another tower of its side. A line of them begins at a headquarters, with at most so
// many free tiles between
ccTowerGap = 1;
// a tile of crystals grows back until it has given so much: those at home, and those in the middle. There are few of them, so each
// one is worth having
ccBigOre = [900,2400];
// ---- bases ----
// steps on foot from every base; L.ccD keeps the steps to the nearest one of each side, L.ccD0 those to the first ones
function ccBases(L)
{
   var i = 0;
   var l = L.arena.baitList;
   L.ccBase = new Array();
   L.ccMain = new Object();
   L.ccD0 = new Object();
   for(var s in L.ccD)
   {
      var F = L.ccD[s];
      L.ccD0[s] = F;
      L.ccD[s] = {x:F.x,y:F.y,d:ccCopy(F.d)};
   }
   while(i < l.length)
   {
      var g = L.ccD0.good.d[l[i].x][l[i].y];
      var e = L.ccD0.evil.d[l[i].x][l[i].y];
      l[i].ccLeft = ccBigOre[min(g,e) > max(g,e) * 0.75 ? 1 : 0];
      i++;
   }
   i = 0;
   while(i < L.buildings.length)
   {
      if(L.buildings[i].stats.isHQ){ ccBaseNew(L,L.buildings[i],L.ccD0[L.buildings[i].team]); }
      i++;
   }
}
function ccCopy(d)
{
   var o = new Array();
   var i = 0;
   while(i < d.length)
   {
      o[i] = d[i].slice();
      i++;
   }
   return o;
}
function ccBaseNew(L, b, F)
{
   if(!F)
   {
      F = cbFieldNew(L,b.stats.dockPos.x,b.stats.dockPos.y);
      cbFieldRun(L,F,5000);
   }
   L.ccBase.push({id:b.ccId,s:b.team,f:F,x:b.stats.dockPos.x,y:b.stats.dockPos.y,first:F == L.ccD0[b.team]});
   ccBaseSum(L,b.team);
   // new miners come from the newest one until another is tapped
   L.ccMain[b.team] = b.ccId;
}
function ccBaseSum(L, side)
{
   var d = L.ccD[side].d;
   var l = new Array();
   var i = 0;
   while(i < L.ccBase.length)
   {
      if(L.ccBase[i].s == side){ l.push(L.ccBase[i].f.d); }
      i++;
   }
   if(!l.length){ return undefined; }
   var x = 1;
   while(x <= L.arena.cols)
   {
      var y = 1;
      while(y <= L.arena.rows)
      {
         var v = l[0][x][y];
         i = 1;
         while(i < l.length)
         {
            if(l[i][x][y] < v){ v = l[i][x][y]; }
            i++;
         }
         d[x][y] = v;
         y++;
      }
      x++;
   }
   L.construction.shortcuts["UD_" + side].max = ccBigMine[0] + ccBigMine[1] * (l.length - 1);
}
// a base has fallen: true if its side has another one and goes on
function ccBaseGone(L, b)
{
   var i = L.ccBase.length - 1;
   var n = 0;
   while(i > -1)
   {
      if(L.ccBase[i].id == b.ccId){ L.ccBase.splice(i,1); }
      else if(L.ccBase[i].s == b.team){ n++; }
      i--;
   }
   if(!n || !L.active){ return n > 0; }
   ccBaseSum(L,b.team);
   ccSay(L,b.team,"","int_cc_basegone");
   return true;
}
// where new miners come out: the base that was tapped last, or the newest
function ccHome(L, side)
{
   var b = L.ccAll[L.ccMain[side]];
   return b.active && b.team == side ? b : L.findBuilding("BA_" + side,side);
}
// a miner unloads at the base nearest to it
function ccNear(u)
{
   var L = u.parent;
   var x = u.nav.nextX;
   var y = u.nav.nextY;
   var bd = 99999;
   var i = 0;
   while(i < L.ccBase.length)
   {
      var o = L.ccBase[i];
      if(o.s == u.team && o.f.d[x][y] < bd && L.ccAll[o.id].active)
      {
         bd = o.f.d[x][y];
         u.stats.home = L.ccAll[o.id];
      }
      i++;
   }
}
// ---- crystals that run out ----
// one tile's growth in a turn. A tile that has given everything is open ground from then on
function ccOreTurn(A, t, v, g)
{
   // on the screen of an online match: gone when the twin has said so for a second (roll.as)
   if(ccMir)
   {
      t.ccN = t.ccOf.ccGone ? t.ccN + 1 : 0;
      if(t.ccN < 23){ return true; }
   }
   if(v < 100 && t.ccLeft > 0 && !ccMir)
   {
      A.baits[t.x][t.y] = v + g;
      t.ccLeft -= g;
      return true;
   }
   if(v >= 1 && !ccMir){ return true; }
   // the last crumbs
   if(!ccMir){ A.baits[t.x][t.y] = 0; }
   t.ccGone = true;
   A.ccG.bare(t);
   cfRadarBare(A.radar,t);
   return false;
}
// a driller lives off the six tiles under it, and is of no more use when they are empty
function ccDrill(b)
{
   var a = b.parent.arena.baits;
   var s = b.stats;
   var n = 0;
   var i = 0;
   while(i < 6)
   {
      var c = a[s.topLeftX + i % 2];
      var y = s.topLeftY + Math.floor(i / 2);
      if(c[y] >= 1)
      {
         c[y] = max(0,c[y] - 100 / 6);
         n++;
      }
      i++;
   }
   if(!n && !b.ccSpent)
   {
      b.ccSpent = true;
      ccSay(b.parent,b.team,"INT_powerwarning","int_cc_drilled");
   }
   return ccXPay(n);
}
// is there nothing left in a miner's box, and nothing that could still grow?
function ccDry(L, b)
{
   var l = L.arena.baitList;
   var i = l.length - 1;
   while(i > -1)
   {
      if(l[i].x >= b.x && l[i].x < b.x + ccBoxN && l[i].y >= b.y && l[i].y < b.y + ccBoxN){ return false; }
      i--;
   }
   return true;
}
// such a miner brings home what it has and waits there for an order
function ccSpent(n)
{
   var u = n.parent;
   var L = u.parent;
   if(u.cargo > 0)
   {
      n.returnHome();
      return undefined;
   }
   u.ccBox = false;
   n.lastFed = false;
   n.feeding = false;
   ccSay(L,u.team,"INT_powerwarning","int_cc_spent");
}
// ---- building ground ----
// one of our fighters or engineers is near enough: the building lies in the four by four tiles round a two by two he stands in
function ccTroops(L, side, x0, y0, w, h)
{
   var a = L.arena;
   if(a.ccTrT != L.count)
   {
      a.ccTrT = L.count;
      a.ccTr = {good:new Array(),evil:new Array()};
      var i = 0;
      while(i < L.units.length)
      {
         var u = L.units[i];
         if(u.active && !u.stats.miner && !u.stats.flying && !u.stats.pickup && !(u.posX < 0)){ a.ccTr[u.team].push(u.tilePos.x,u.tilePos.y); }
         i++;
      }
   }
   var l = a.ccTr[side];
   var k = l.length - 2;
   while(k > -1)
   {
      if(x0 >= l[k] - 2 && x0 + w <= l[k] + 3 && y0 >= l[k + 1] - 2 && y0 + h <= l[k + 1] + 3){ return true; }
      k -= 2;
   }
   return false;
}
// may a tower stand on these tiles: next to another one, corners too, or at a headquarters
function ccTower(L, side, x0, y0, w, h)
{
   var i = L.buildings.length - 1;
   while(i > -1)
   {
      var b = L.buildings[i];
      var s = b.stats;
      i--;
      if(b.active && b.team == side && (s.weapon || s.isHQ))
      {
         var g = s.weapon ? 0 : ccTowerGap;
         if(x0 <= s.topLeftX + s.width + g && x0 + w >= s.topLeftX - g && y0 <= s.topLeftY + s.height + g && y0 + h >= s.topLeftY - g){ return true; }
      }
   }
   return false;
}
// what a new headquarters asks of its place, said when it is finished, when its icon is tapped and when it is picked up. The conditions
// are those of ccCanPlace: free ground, ccBeyond, ccFogBy, and ccFar for the troops or buildings beside it
function ccBaseLine(o){ return ccBig && o.isHQ ? "int_cc_base" : ""; }
function ccBaseSay(L, o)
{
   if(!ccBaseLine(o).length){ return false; }
   ccLong(L.parent.hud,dialogue("int_cc_base"));
   return true;
}
// a line too long for the usual second and a half and the usual two rows: it stands a row higher and stays for eight seconds, or until
// the next one comes (hud.draw, showMessage)
function ccLong(H, s)
{
   var m = H.MC.messageUp;
   H.showMessage(s);
   H.ccUp = true;
   H.ccTill = getTimer() + 8000;
   m._y -= 24;
   m.gotoAndStop(20);
   m.message.message = s.toUpperCase();
}
// a new headquarters keeps one tile away from fog of any kind: all of its ground and the ring round it is open
function ccFogBy(L, side, x0, y0, w, h)
{
   if(!L.ccFog || !L.ccB[side] && L.parent.parent.cheatShroud){ return false; }
   var x = max(1,x0 - 1);
   while(x <= x0 + w && x <= L.arena.cols)
   {
      var y = max(1,y0 - 1);
      while(y <= y0 + h && y <= L.arena.rows)
      {
         if(!ccClear(L,side,x,y)){ return true; }
         y++;
      }
      x++;
   }
   return false;
}
// our own troops make room for a building: whoever stands under it, or is on the way there, goes to the nearest open tile beside it
function ccAside(L, b)
{
   var s = b.stats;
   var x1 = s.topLeftX;
   var y1 = s.topLeftY;
   var x2 = x1 + s.width - 1;
   var y2 = y1 + s.height - 1;
   var taken = new Object();
   var i = 0;
   while(i < L.units.length)
   {
      var u = L.units[i];
      i++;
      if(u.active && !u.ccHeld && u.team == b.team && !u.stats.flying && !u.stats.pickup && !(u.posX < 0))
      {
         var p = u.nav.npath ? u.nav.npath : u.nav.path;
         p = p.length > 1 ? p[p.length - 1] : u.tilePos;
         if(p.x >= x1 && p.x <= x2 && p.y >= y1 && p.y <= y2)
         {
            var j = 0;
            while(j < cbRing.length)
            {
               var x = p.x + cbRing[j].x;
               var y = p.y + cbRing[j].y;
               j++;
               if((x < x1 || x > x2 || y < y1 || y > y2) && L.arena.tiles[x][y] === false && L.ccD[u.team].d[x][y] && !taken[x + "_" + y])
               {
                  taken[x + "_" + y] = true;
                  u.nav.voyage((x - 0.5) * 96,(y - 0.5) * 96,false,false);
                  u.nav.ccGo = u.nav.npath ? true : false;
                  break;
               }
            }
         }
      }
   }
}
// ---- the computer and its bases ----
// Now and then: which bases stand, and which of the enemy's it knows of. The first ones are marked on the map before the match,
// the others have to be seen
function cbBases(L, B, P)
{
   var mine = new Array();
   var his = new Array();
   var k = "";
   var i = 0;
   while(i < L.ccBase.length)
   {
      var o = L.ccBase[i];
      i++;
      if(o.s == B.s){ mine.push(o); }
      else
      {
         if(!B.kb[o.id] && (o.first || cbSees(L,B,L.ccAll[o.id]))){ B.kb[o.id] = true; }
         if(!B.kb[o.id]){ continue; }
         his.push(o);
      }
      k += o.id + " ";
   }
   // before a new one is ordered, the garrison takes its place, and stays until two turrets stand there
   var S = B.site && B.siteC ? B.site : false;
   if(S){ k += "site"; }
   var out = B.nb > 1 && cbBare(L,B);
   if(out){ k += "out"; }
   if(k == B.bk || !mine.length){ return undefined; }
   B.bk = k;
   B.hx = mine[0].x;
   B.hy = mine[0].y;
   // none known, and still there is somebody: the fighters go and look for them
   B.lost = !his.length;
   if(his.length)
   {
      B.df = cbUnion(L,his);
      var bd = 99999;
      i = 0;
      while(i < his.length)
      {
         var d = B.dh.d[his[i].x][his[i].y];
         if(d < bd)
         {
            bd = d;
            B.ex = his[i].x;
            B.ey = his[i].y;
         }
         i++;
      }
   }
   // the one nearest to the enemy
   bd = 99999;
   i = 0;
   while(i < mine.length)
   {
      d = B.df.d[mine[i].x][mine[i].y];
      if(d < bd)
      {
         bd = d;
         B.out = mine[i];
      }
      i++;
   }
   B.nb = mine.length;
   B.ahead = S && B.df.d[S.x][S.y + 1] < bd ? {x:S.x,y:S.y + 1} : out ? B.out : mine[0];
   cbAhead(L,B,false);
}
// steps to the nearest one of some bases
function cbUnion(L, l)
{
   var F = {x:l[0].x,y:l[0].y,d:ccCopy(l[0].f.d)};
   var i = 1;
   while(i < l.length)
   {
      var x = 1;
      while(x <= L.arena.cols)
      {
         var y = 1;
         while(y <= L.arena.rows)
         {
            if(l[i].f.d[x][y] < F.d[x][y]){ F.d[x][y] = l[i].f.d[x][y]; }
            y++;
         }
         x++;
      }
      i++;
   }
   return F;
}
// where the garrison waits: in front of the headquarters, or round a base out in the open
function cbAhead(L, B, G)
{
   if(!ccBig || !B.ahead || B.ahead.x == B.hx && B.ahead.y == B.hy)
   {
      cbFront(L,B,9,G);
      return undefined;
   }
   // round a base out in the open: close to it, on the enemy's side, not on the crystals and not in the miners' way
   var a = L.arena;
   var bs = -9999;
   var k = 0;
   while(k < 69)
   {
      var x = B.ahead.x + cbRing[k].x;
      var y = B.ahead.y + cbRing[k].y;
      if(a.tiles[x][y] !== true && a.tiles[x][y] != undefined && !a.baits[x][y] && B.dh.d[x][y] && !(cbRing[k].y > 0 && Math.abs(cbRing[k].x) < 2) && cbRing[k].d > 3)
      {
         var s = - B.df.d[x][y] - cbRing[k].d * 0.2;
         if(G){ s -= 40 * cbHot(G,(x - 0.5) * 96,(y - 0.5) * 96,390); }
         if(s > bs)
         {
            bs = s;
            B.fx = x;
            B.fy = y;
         }
      }
      k++;
   }
}
// that base has less than two turrets
function cbBare(L, B)
{
   if(!(B.nb > 1)){ return false; }
   var n = 0;
   var i = L.buildings.length - 1;
   while(i > -1)
   {
      var b = L.buildings[i];
      if(b.active && b.team == B.s && b.stats.weapon && Math.abs(b.stats.topLeftX - B.out.x) < 7 && Math.abs(b.stats.topLeftY - B.out.y) < 7){ n++; }
      i--;
   }
   return n < 2;
}
function cbSiteGun(L, B, S)
{
   if(!cbBare(L,B)){ return undefined; }
   S.hx = B.out.x;
   S.hy = B.out.y;
   // on the side the enemy comes from
   var p = cbDescend(B.df,S.hx,S.hy,3);
   S.ax = p.x;
   S.ay = p.y;
   S.r = 6;
}
// ---- where another base pays ----
function cbSiteReady(L, B)
{
   if(B.siteT > L.count){ return false; }
   if(!B.site){ B.site = cbSpotNew(L,B,"BA_" + B.s); }
   if(!B.site.done){ return false; }
   if(!(B.site.s > -9999))
   {
      cbSiteEnd(B,L.count + 1400);
      return false;
   }
   // the garrison goes there first (cbHeld), and only when it holds the place is there anything to pay
   if(!B.siteC){ B.siteC = L.count; }
   if(L.count - B.siteC > 2300 && !(L.count - B.siteH < 200))
   {
      cbSiteEnd(B,L.count + 1400);
      return false;
   }
   return L.count - B.siteH < 200;
}
// do we hold the place for the new base: three of ours there at least, and nobody who could drive them off
function cbHeld(L, B, V)
{
   if(!B.site || !B.siteC){ return undefined; }
   var x = (B.site.x - 0.5) * 96;
   var y = (B.site.y - 0.5) * 96;
   var us = cbNear(V.pool,x,y,760);
   var g = cbNear(V.foes,x,y,860);
   if(us.length > 2 && cbStrength(us,g) > cbStrength(g,us) * 1.3){ B.siteH = L.count; }
}
// near many crystals that are far from the bases it has, on its own side of the border, out of reach of known turrets
cbSiteMin = 6;
function cbSiteRun(L, B, S, n)
{
   var a = L.arena;
   var U = cfUsed(L);
   var l = a.baitList;
   var D = L.ccD[B.s].d;
   while(n > 0)
   {
      if(S.i >= a.cols * a.rows)
      {
         S.done = true;
         if(S.s < cbSiteMin){ S.s = -9999; }
         return undefined;
      }
      var x = 1 + S.i % a.cols;
      var y = 1 + Math.floor(S.i / a.cols);
      S.i++;
      n--;
      // free ground, with a lane on both sides
      var i = x - 1;
      var ok = D[x][y + 1] ? true : false;
      while(ok && i < x + 3)
      {
         var j = y - 2;
         while(j < y + 2)
         {
            if(a.tiles[i][j] !== false && !a.tiles[i][j].isUnit || i > x - 1 && i < x + 2 && (U[i][j] && (!U[i][j].isUnit || U[i][j].ccOre))){ ok = false; }
            j++;
         }
         i++;
      }
      if(!ok || ccBeyond(L,B.s,S.n,x,y)){ continue; }
      var s = - D[x][y + 1] * 0.1 + ccRnd(10) / 10;
      i = l.length - 1;
      while(i > -1)
      {
         var o = l[i];
         i--;
         var d = max(Math.abs(o.x - x - 0.5),Math.abs(o.y - y - 1));
         if(d < 9){ s += (9 - d) * min(1000,o.ccLeft + a.baits[o.x][o.y]) / 1000 * (D[o.x][o.y] > 9 ? 0.5 : 0.05); }
      }
      if(s > S.s && !cbHot(cbGuns(L,B),(x - 0.5) * 96,(y - 0.5) * 96,480))
      {
         S.s = s;
         S.x = x;
         S.y = y;
      }
   }
}
// the building waits in the yard until somebody of ours stands where it is to go
function cbSiteWait(L, B, type)
{
   if(!B.siteW){ B.siteW = L.count; }
   // no place any more, or nobody gets there: the money comes back, and it is tried again later
   if(!B.site || L.count - B.siteW > 1800 || B.siteN > 3)
   {
      ccOrder(L,B.s,"scrap",{n:type});
      cbSiteEnd(B,L.count + 2600);
   }
}
function cbSiteEnd(B, t)
{
   B.site = false;
   B.siteT = t;
   B.siteW = 0;
   B.siteN = 0;
   B.siteC = 0;
   B.siteH = -9999;
}
// two of the garrison go ahead: called with the units that are free
function cbSettle(L, B, V)
{
   cbHeld(L,B,V);
   if(!B.site || B.yard.b.substr(0,2) != "BA" || cbGroups(B,"site") || !V.pool.length){ return undefined; }
   var F = L.ccD[B.s].d;
   var n = 0;
   var us = new Array();
   while(n < 2)
   {
      var best = -1;
      var bs = 99999;
      var i = 0;
      while(i < V.pool.length)
      {
         var u = V.pool[i];
         if(!u.stats.flying)
         {
            var s = (Math.abs(u.tilePos.x - B.site.x) + Math.abs(u.tilePos.y - B.site.y) + 4) / u.stats.speed;
            if(s < bs)
            {
               bs = s;
               best = i;
            }
         }
         i++;
      }
      if(best > -1)
      {
         us.push(V.pool[best]);
         V.pool.splice(best,1);
      }
      n++;
   }
   if(us.length)
   {
      cbStartGroup(L,B,V,"site",us);
      B.siteN = B.siteN ? B.siteN + 1 : 1;
   }
}
// they walk there, defend themselves, and are free again when the base stands or nobody wants it any more
function cbEscort(L, B, P, V, G, us)
{
   if(!B.site || B.yard.b.substr(0,2) != "BA")
   {
      var i = 0;
      while(i < us.length)
      {
         us[i].ccG = 0;
         i++;
      }
      return undefined;
   }
   var c = cbCentre(us);
   var near = cbNear(V.foes,c.x,c.y,560);
   if(near.length && cbStrength(near,us) > cbStrength(us,near) * 1.5)
   {
      // too many of them: not there, not now
      cbSiteEnd(B,L.count + 1800);
      return undefined;
   }
   if(near.length){ cbEngage(L,B,P,us,near,false); }
   else if((L.count - G.t) % 40 < P.mil && cbLight(L,B,us,B.site.x,B.site.y)){ return undefined; }
   else if((L.count - G.t) % 40 < P.mil){ cbPost(L,B,us,B.site.x,B.site.y,0); }
}
// the ground for a headquarters has to be free of fog: everybody goes to look at a part of it that is not
function cbLight(L, B, us, x, y)
{
   var f = ccFoot.BA;
   var l = new Array();
   var i = x + f[0] - 1;
   while(i <= x + f[0] + f[2])
   {
      var j = y + f[1] - 1;
      while(j <= y + f[1] + f[3])
      {
         // twenty seconds more, or it would be dim again when it is needed
         if(i > 0 && j > 0 && i <= L.arena.cols && j <= L.arena.rows && !(ccClear(L,B.s,i,j) && L.ccFog[B.s].at[i][j] > L.count - ccSoftT + 460)){ l.push({x:i,y:j}); }
         j++;
      }
      i++;
   }
   if(!l.length){ return false; }
   var n = 0;
   while(n < us.length)
   {
      var u = us[n];
      var p = false;
      var bd = 99999;
      i = 0;
      while(i < l.length)
      {
         var d = Math.abs(l[i].x - u.tilePos.x) + Math.abs(l[i].y - u.tilePos.y);
         if(d < bd)
         {
            bd = d;
            p = l[i];
         }
         i++;
      }
      // onto it, or as near as there is ground
      i = 0;
      while(i < 25)
      {
         var tx = p.x + cbRing[i].x;
         var ty = p.y + cbRing[i].y;
         if(L.arena.tiles[tx][ty] === false && B.dh.d[tx][ty]){ break; }
         i++;
      }
      if(i < 25 && !(u.ccDX == tx && u.ccDY == ty && u.nav.path.length > 1)){ cbGo(B,u,tx,ty); }
      // what this one will see is off the list for the next
      i = l.length - 1;
      while(i > -1)
      {
         if(l.length > 1 && Math.abs(l[i].x - p.x) + Math.abs(l[i].y - p.y) < 3){ l.splice(i,1); }
         i--;
      }
      n++;
   }
   return true;
}
// ---- drops: soldiers flown round the front to where it hurts ----
// with the transport it starts with; only the way to play that lives from it (ferry) buys another one
cbLoad = [4,5];
function cbDrop(L, B, P, V)
{
   B.lift = false;
   if(L.count < (B.dropT ? B.dropT : P.drop) || cbGroups(B,"drop") || B.fear > L.count || B.war > L.count || B.site && B.siteC){ return undefined; }
   var t = false;
   var i = L.units.length - 1;
   while(i > -1)
   {
      var u = L.units[i];
      if(u.active && u.team == B.s && u.stats.carrier && !u.stats.contents.length){ t = u; }
      i--;
   }
   if(!t && !P.ferry){ return undefined; }
   // cbWant orders what is missing
   B.lift = true;
   if(!t){ return undefined; }
   var l = new Array();
   i = 0;
   while(i < V.pool.length && l.length < cbLoad[1])
   {
      if(V.pool[i].type.substr(0,2) == "UA"){ l.push(V.pool[i]); }
      i++;
   }
   if(l.length < cbLoad[0]){ return undefined; }
   var p = cbDropSpot(L,B,V);
   if(!p)
   {
      B.lift = false;
      B.dropT = L.count + 500;
      return undefined;
   }
   i = V.pool.length - 1;
   while(i > -1)
   {
      if(V.pool[i].type.substr(0,2) == "UA"){ V.pool.splice(i,1); }
      i--;
   }
   B.lift = false;
   cbStartGroup(L,B,V,"drop",l);
   var G = B.g[B.g.length - 1];
   G.tr = t.ccId;
   G.st = "load";
   G.x = p.x;
   G.y = p.y;
}
function cbDropRun(L, B, P, V, G, us)
{
   var t = L.ccAll[G.tr];
   var dt = L.count - G.t;
   var i = 0;
   if(!t.active)
   {
      // shot down before they were in: back to the others
      while(i < us.length)
      {
         us[i].ccG = 0;
         i++;
      }
      B.dropT = L.count + 3000;
      return undefined;
   }
   var n = t.stats.contents.length;
   if(G.st == "load")
   {
      var out = 0;
      while(i < us.length)
      {
         if(!(us[i].posX < 0))
         {
            out++;
            if(dt % 80 < P.mil){ ccOrder(L,B.s,"use",{u:[us[i].ccId],g:t.ccId,x:0,y:0}); }
         }
         i++;
      }
      if(n && (!out || dt > 700))
      {
         i = 0;
         while(i < us.length)
         {
            if(!(us[i].posX < 0)){ us[i].ccG = 0; }
            i++;
         }
         var p = cbDropSpot(L,B,V);
         if(p)
         {
            G.x = p.x;
            G.y = p.y;
         }
         p = cbVia(L,V,{x:t.posX,y:t.posY,tx:t.tilePos.x,ty:t.tilePos.y},{posX:(G.x - 0.5) * 96,posY:(G.y - 0.5) * 96});
         G.wx = p.x;
         G.wy = p.y;
         cbGo(B,t,G.wx,G.wy);
         cbState(G,L,"via");
      }
      else if(!n && dt > 900)
      {
         i = 0;
         while(i < us.length)
         {
            us[i].ccG = 0;
            i++;
         }
         B.dropT = L.count + 1500;
      }
      return undefined;
   }
   if(G.st == "via")
   {
      if(Math.abs(t.tilePos.x - G.wx) < 3 && Math.abs(t.tilePos.y - G.wy) < 3 || dt > 600)
      {
         cbGo(B,t,G.x,G.y);
         cbState(G,L,"fly");
      }
      return undefined;
   }
   if(!n)
   {
      // they are out: from here on it is a raid without a way back, and the transport goes home
      G.k = "raid";
      G.bold = true;
      G.mk = 0;
      cbState(G,L,"plan");
      B.dropT = L.count + P.dropGap;
      if(t.stats.home.active){ cbGo(B,t,t.stats.home.stats.dockPos.x,t.stats.home.stats.dockPos.y); }
   }
   else if(t.nav.landerPerc == 100){ ccOrder(L,B.s,"deploy",{g:t.ccId}); }
   else if(dt > 500)
   {
      // it cannot come down there: a little further on
      G.x = limit(G.x + ccRnd(5) - 2,2,L.arena.cols - 1);
      G.y = limit(G.y + ccRnd(5) - 2,2,L.arena.rows - 1);
      cbGo(B,t,G.x,G.y);
      G.t = L.count - 380;
   }
}
// next to something soft that no turret covers, or to the crystals nearest to their headquarters as long as nothing is known
function cbDropSpot(L, B, V)
{
   var best = false;
   var bs = 26;
   var i = 0;
   while(i < V.marks.length)
   {
      var e = V.marks[i];
      var k = e.type.substr(0,2);
      var v = e.stats.miner ? 40 : k == "BB" ? 36 : k == "BL" ? 34 : k == "BG" || k == "BH" ? 24 : k == "BE" || k == "BC" ? 18 : 6;
      i++;
      var g = cbNear(V.foes,e.posX,e.posY,460);
      var j = g.length - 1;
      while(j > -1)
      {
         v -= g[j].isBuilding ? 22 : g[j].stats.cost / 60;
         j--;
      }
      v += ccRnd(8);
      if(v > bs)
      {
         var p = cbLandAt(L,B,e.tilePos.x,e.tilePos.y);
         if(p)
         {
            bs = v;
            best = p;
         }
      }
   }
   if(best || V.marks.length){ return best; }
   var o = cbFoeOre(L,B);
   return o ? cbLandAt(L,B,o.x,o.y) : false;
}
function cbLandAt(L, B, x, y)
{
   var k = 4;
   while(k < 69)
   {
      var tx = x + cbRing[k].x;
      var ty = y + cbRing[k].y;
      if(L.arena.tiles[tx][ty] === false && B.df.d[tx][ty]){ return {x:tx,y:ty}; }
      k++;
   }
   return false;
}
