// ---- the computer commander ----
// It sees only what its own side has explored, pays for everything, and acts only through ccOrder, like a person.
// Its memory is numbers, text and ids, so a match can be saved and replayed. Lunatic's extras are match settings.
cbLv = [
   {eco:46,fix:0.5,mil:46,air:120,bGap:230,uGap:210,mine:2,eyes:0,dig:0,wave0:9000,waveGap:3600,wave:1800,grow:900,raid:0,keep:0.25,aim:0,near:0.8,flee:0,back:0,odds:0,counter:0,spread:0,tow:1,hold:0,siege:0,early:0,plans:[4,5]},
   {eco:23,fix:0.75,mil:23,air:80,bGap:70,uGap:85,mine:3,eyes:1,dig:1,wave0:7600,waveGap:2300,wave:3600,grow:1500,raid:4200,keep:0.2,aim:0,near:0.8,flee:0,back:0.3,odds:0,counter:0.5,spread:0,tow:2,hold:0.45,siege:1.6,early:0,plans:[4,5]},
   {eco:9,fix:0.93,mil:8,air:24,bGap:0,uGap:0,dance:1,mine:4,eyes:2,dig:2,wave0:3600,waveGap:1000,wave:3600,grow:3800,raid:4000,keep:0.12,aim:1,near:0.8,dI:20,dR:8,dN:0.55,dK:0.5,wD:12,wH:12,wK:6,wS:0,flee:1,back:0.5,odds:1.15,counter:1,spread:1,tow:3,hold:0.75,siege:1.5,early:2800,fear:1,watch:13,few:900,drop:5000,dropGap:4500,plans:[0,1,2,3]},
   {eco:9,fix:0.93,mil:8,air:24,bGap:0,uGap:0,dance:1,mine:4,eyes:2,dig:2,wave0:3200,waveGap:700,wave:3600,grow:3800,raid:3600,keep:0.1,aim:1,near:0.8,dI:20,dR:8,dN:0.55,dK:0.5,wD:12,wH:12,wK:6,wS:0,flee:1,back:0.5,odds:1.15,counter:1,spread:1,tow:3,hold:0.75,siege:1.5,early:2400,fear:1,watch:13,few:900,drop:5000,dropGap:4500,plans:[0,1,2,3]},
   // the same two again for the story missions, where the army is given
   {eco:9,fix:0.93,mil:8,air:24,bGap:0,uGap:0,dance:0,mine:4,eyes:2,dig:2,wave0:3700,waveGap:1000,wave:3600,grow:1800,raid:3300,keep:0.12,aim:1,near:0.8,dI:20,dR:8,dN:0.55,dK:0.5,wD:12,wH:12,wK:6,wS:0,flee:1,back:0.5,odds:1.15,counter:1,spread:1,tow:3,plans:[0,1,2,3]},
   {eco:9,fix:0.93,mil:8,air:24,bGap:0,uGap:0,dance:1,mine:4,eyes:2,dig:2,wave0:3000,waveGap:700,wave:3600,grow:1800,raid:2700,keep:0.1,aim:1,near:0.8,dI:20,dR:8,dN:0.55,dK:0.5,wD:12,wH:12,wK:6,wS:0,flee:1,back:0.5,odds:1.15,counter:1,spread:1,tow:3,plans:[0,1,2,3]}
];
// what to own, in order; the first thing missing comes next, so losses are rebuilt in the same order
cbPlans = [
   ["BB1","UD2","BC1","UD3","BE1","BF1","UF2","UD4","UF4","BB2","UA5","UF5","UE3","BD1","UG2","BB3","BG1","UC2","BD2","BH1","BB4","BD4"],
   ["BB1","UD2","BC1","UD3","BE1","UD4","BF1","UF5","BB2","UA5","UE3","BD1","UG2","BB3","BG1","UC2","BD2","BH1","BB4","BD4"],
   ["BB1","UD2","BC1","BE1","BF1","UF1","UD3","UF3","UD4","UF5","BB2","UA5","UE3","BD1","UG2","BB3","BG1","UC2","BD2","BH1","BB4","BD4"],
   ["BB1","UD2","BC1","UD3","BE1","BF1","UF2","UD4","UF4","BB2","UF5","UG3","UA5","BB3","BG1","UC3","BD1","UE2","BD2","BH1","BB4","BD4"],
   // the slower, tower-minded builds of the lower levels
   ["BB1","UD2","BC1","UD3","BE1","UE2","UD4","BB2","BD1","BF1","UF1","BG1","BD2","BB3","UG2","BH1","BD4","BB4","BD6","BB5"],
   ["BB1","UD2","BC1","UD3","BF1","UG1","UD4","BB2","BD1","BE1","UG3","UF1","BG1","BD2","BB3","BH1","BD4","BB4","BD6","BB5"]
];
// the same for a skirmish, where the scout, the Reaper, the driller and the Switch Fighter are to be had. Each is a way to play,
// and ccMaps says which ones suit a map. Those of Hard and Lunatic come out of thousands of matches against every trick that was
// found (V2/tools/test/tricks). Things that cannot be had yet are in them on purpose: the look ahead stops at the fourth missing
// thing, so they keep the money together for what comes before them
cbPlansX = [
   // long roads: ClawTanks, or Reapers that lead to them, crystals, ClawTanks, wings
   ["BB1","UR3","BC1","UD3","BE1","US2","BF1","BG1","BL1","UF1","UA6","UF2","UC1","UG2","--","UD4","UE1","UE5","BD1","UD2","BB2","UC3","BD2","BB3","BC3","BB4","UP2","BH1","BD4","BL2","UF3"],
   ["BB1","UR3","BC1","UD3","BE1","US2","UE3","BF1","BG1","BL1","UF1","UA6","UC1","UG2","--","UD4","UP2","UE5","BD1","UD2","BH1","BB2","UC3","BD2","BB4","BD4","BL2","UF3"],
   ["BB1","UR3","BC1","UD3","US2","BE1","--","BF1","BG1","BL1","UF1","UA6","UF2","UC1","UG2","UP2","UE1","UE5","BD1","UD2","BB2","UC3","BD2","BB3","BH1","BB4","BD4","BL2","UF3"],
   ["BB1","UR3","BC1","UD3","BE1","US2","UE3","BF1","BG1","BL1","UF1","UA6","UC1","UG2","--","UP2","UF2","UD4","UE5","BD1","UD2","BB2","UC3","BD2","BB3","BH1","BB4","BD4","BL2","UF3"],
   // the slower, tower-minded two of the lower levels
   ["BB1","UD2","BC1","US1","UD3","BE1","UE2","UD4","BB2","BD1","UR1","BF1","UR3","BG1","BL1","BD2","BB3","UG2","UP1","BH1","BD4","BB4","BD6","BB5","UF1","UF2","UF3"],
   ["BB1","UD2","BC1","US1","UD3","BF1","UG1","UD4","BB2","BD1","BE1","UG3","UR1","UR3","BG1","BL1","BD2","BB3","UP1","BH1","BD4","BB4","BD6","BB5","UF1","UF2","UF3"],
   // short roads: four soldiers before the factory, because they come at once and hold the middle; then Reapers, crystals,
   // ClawTanks, or Trikes and wings
   ["BB1","BC1","UD3","UA4","!!","BE1","--","UR3","UA5","UE3","US1","BF1","UR5","BG1","BL1","UF1","UA6","UF2","UG2","UD4","UE5","BD1","UD2","BB2","UC3","BD2","BB3","BH1","BB4","BD4","UP2","BL2","UF3"],
   ["BB1","BC1","UD3","UA4","!!","BE1","--","UR3","UA5","UE3","US1","BF1","BG1","BL1","UF1","UA6","UF2","UF3","UG2","UD4","UP2","UE5","BD1","UD2","BB2","UC3","BD2","BB3","BH1","BB4","BD4","BL2"],
   ["BB1","BC1","UD3","UA4","!!","BE1","--","UR2","US1","BF1","UR3","BG1","BL1","UF1","UA6","UG2","UD4","UP2","UE2","UE5","BD1","UD2","BB2","UC3","BD2","BB3","BH1","BB4","BD4","BL2","UF3"],
   ["BB1","BC1","UD3","UA4","!!","BE1","--","UE3","UR3","UA5","US1","UE5","BF1","UG3","UD4","UR5","BG1","BL1","UF1","UA6","UF2","UP2","UG4","UC3","BD1","UD2","BB2","BD2","BB3","BH1","BB4","BD4","BL2","UF3"],
   // roads in between: all four miners and three or four soldiers first; then ClawTanks, crystals, or ClawTanks with more infantry
   ["BB1","BC1","UD4","UA3","!!","BE1","--","UR2","US1","BF1","UR3","BG1","BL1","UF1","UA6","UF2","UG2","UP2","UE2","UE5","BD1","UD2","BB2","UC3","BD2","BB3","BH1","BB4","BD4","BL2","UF3"],
   ["BB1","BC1","UD4","UA3","!!","BE1","--","UR2","US1","BF1","BG1","BL1","UF1","UA6","UF2","UF3","UG2","UP2","UE4","BD1","UD2","BB2","UC3","BD2","BB3","BH1","BB4","BD4","BL2"],
   ["BB1","BC1","UD4","UA4","!!","BE1","--","UR2","US1","BF1","UR3","BG1","BL1","UF1","UA6","UG2","UP2","UE2","UE5","BD1","UD2","BB2","UC3","BD2","BB3","BH1","BB4","BD4","BL2","UF3"],
   // the big map: a second headquarters with two more miners in the first minutes, usually at the crystals in the middle. Right
   // after the factory, after three ClawTanks, after an early attack with them, or right after the first soldiers
   ["BB1","BC1","UD3","UA4","!!","BE1","BF1","BA2","UD6","--","UR2","US1","UR3","BG1","UF1","UA6","UF2","BB2","BL1","BD2","UE5","UC3","BL2","UP2","UG2","BD4","BB3","BH1","UF3"],
   ["BB1","BC1","UD3","UA4","!!","BE1","BF1","--","UR2","US1","UD4","UR3","BA2","UD6","UG2","UE3","BG1","UF1","UA6","BB2","BL1","UC3","UP2","BD2","BL2","UE5","BH1","BB3","BD4","UF3"],
   ["BB1","BC1","UD3","UA3","!!","BE1","BF1","UR3","US1","UE3","UR5","UD4","UA5","BA2","UD6","BG1","UF1","UA6","BB2","BL1","BD2","UE5","UC3","BL2","UP2","UG2","BD4","BB3","BH1","UF3"],
   ["BB1","BC1","UD3","UA4","!!","BA2","UD5","BE1","BF1","BG1","UF1","UA6","UF2","--","UR2","US1","UD6","BL1","UF3","BB2","BL2","BD2","UE5","UC3","UP2","UG2","BD4","BB3","BH1"],
   // a Lunatic that gets nothing for free (fair in ccMaps) has ways, tastes and habits of its own, found by tools/test/tricks/lunatic.js.
   // Map 3: four miners and soldiers, two Reapers, then ClawTanks. The third one has the first one's list and other habits
   ["BB1","BC1","UD4","UA4","!!","BE1","--","UR2","US1","BF1","UR3","BG1","BL1","UF1","UA6","UF2","UG2","UP2","UE2","UE5","BD1","UD2","BB2","UC3","BD2","BB3","BH1","BB4","BD4","BL2","UF3"],
   ["BB1","BC1","UD4","UA5","!!","BE1","--","UR2","US1","BF1","UR3","BG1","BL1","UF1","UA6","UG2","UP2","UE2","UE5","BD1","UD2","BB2","UC3","BD2","BB3","BH1","BB4","BD4","BL2","UF3"],
   ["BB1","BC1","UD4","UA4","!!","BE1","--","UR2","US1","BF1","UR3","BG1","BL1","UF1","UA6","UF2","UG2","UP2","UE2","UE5","BD1","UD2","BB2","UC3","BD2","BB3","BH1","BB4","BD4","BL2","UF3"],
   // map 4: crystals at home for both and a pass between the bases, so four miners pay from the start. Then the Technology Centre
   // and a driller first, five ClawTanks first, or the driller before the ClawTanks
   ["BB1","BC1","UD4","UA4","!!","BE1","--","UR2","US1","BF1","BG1","BL1","UF1","UA6","UF2","UG2","UP2","UE2","UE5","BD1","UD2","BB2","BH1","UF3"],
   ["BB1","BC1","UD4","UA5","!!","BE1","--","UR2","US1","BF1","UR3","BG1","BL1","UF1","UA6","UG2","UP2","UE2","UE5","BD1","UD2","BB2","UC3","BD2","BB3","BH1","BB4","BD4","BL2","UF3"],
   ["BB1","BC1","UD4","UA3","!!","BE1","BF1","BL1","UR3","US1","UE3","BL2","BB2","BG1","UF1","UA6","UG2","UP2","UE5","BD2","BB3","UC3","BH1","UF3"],
   // map 5: the army first, the second headquarters when it stands: Reapers and ClawTanks, Trikes, or ClawTanks first. With the
   // headquarters first an early rush of ten fighters won two matches in three
   ["BB1","BC1","UD4","UA5","!!","BE1","BF1","UR3","UE3","UR5","!!","BA2","UD6","BG1","UF1","UA6","BL1","US1","BB2","BD2","BL2","UE5","UC3","UP2","UG2","BD4","BB3","BH1","UF3"],
   ["BB1","BC1","UD4","UA5","!!","BE1","UR3","UE4","!!","BF1","US1","UR5","!!","BA2","UD6","UA6","BB2","BG1","BL1","UF1","BD2","UE5","UC3","BL2","UP2","UG2","BD4","BB3","BH1","UF3"],
   ["BB1","BC1","UD4","UA4","!!","BE1","BF1","UR3","BG1","UF1","UA6","UF2","US1","!!","BA2","UD6","BB2","BL1","BD2","UE5","UC3","BL2","UP2","UG2","BD4","BB3","BH1","UF3"]
];
// how much each of them likes what, once its list is done
cbTaste = [
   {UF:10,UA:8,UE:5,UG:6,UR:14,UC:6,UP:7},
   {UF:14,UA:8,UE:6,UG:6,UR:13,UC:10,UP:1},
   {UF:14,UA:8,UE:5,UG:6,UR:9,UC:6,UP:7},
   {UF:10,UA:8,UE:6,UG:12,UR:9,UC:6,UP:12},
   {UF:9,UA:9,UE:8,UG:6,UR:8,UC:5,UP:5},
   {UF:9,UA:9,UE:5,UG:9,UR:8,UC:6,UP:6},
   {UF:10,UA:8,UE:6,UG:6,UR:14,UC:6,UP:7},
   {UF:10,UA:8,UE:6,UG:6,UR:12,UC:6,UP:7},
   {UF:14,UA:8,UE:6,UG:6,UR:9,UC:6,UP:7},
   {UF:10,UA:8,UE:10,UG:12,UR:9,UC:6,UP:12},
   {UF:14,UA:8,UE:6,UG:6,UR:9,UC:6,UP:7},
   {UF:14,UA:8,UE:6,UG:6,UR:9,UC:10,UP:7},
   {UF:14,UA:8,UE:6,UG:6,UR:9,UC:6,UP:7},
   {UF:14,UA:8,UE:6,UG:6,UR:9,UC:6,UP:7},
   {UF:12,UA:8,UE:6,UG:8,UR:9,UC:9,UP:9},
   {UF:14,UA:8,UE:8,UG:6,UR:9,UC:6,UP:7},
   {UF:14,UA:8,UE:6,UG:6,UR:9,UC:6,UP:7},
   {UF:14,UA:8,UE:6,UG:6,UR:0,UC:8,UP:7},
   {UF:14,UA:8,UE:6,UG:6,UR:0,UC:8,UP:7},
   {UF:15,UA:1,UE:6,UG:6,UR:2,UC:6,UP:7},
   {UF:14,UA:8,UE:6,UG:6,UR:0,UC:8,UP:7},
   {UF:14,UA:8,UE:6,UG:6,UR:0,UC:8,UP:7},
   {UF:14,UA:8,UE:6,UG:6,UR:0,UC:8,UP:7},
   {UF:15,UA:1,UE:6,UG:6,UR:2,UC:6,UP:7},
   {UF:14,UA:8,UE:6,UG:6,UR:0,UC:8,UP:7},
   {UF:15,UA:1,UE:6,UG:6,UR:2,UC:6,UP:7}
];
// habits that belong to one of these ways to play, as changes to Hard's. They get the number of the way in cbLv
cbOwn = [];
cbOwn[15] = {wave0:3000,early:2600,waveGap:600};
cbOwn[16] = {drop:9000,ferry:true};
cbOwn[17] = cbOwn[18] = {wD:13,raid:6325,hold:0.58};
cbOwn[19] = cbOwn[24] = cbOwn[25] = {wave:3347,few:932,waveGap:950,counter:0.86,dK:0.44,fear:1.24,dN:0.52,odds:1.09};
cbOwn[20] = {wD:13,raid:6325,hold:0.58,waveGap:950};
cbOwn[21] = {wD:13,raid:6325,hold:0.58};
cbOwn[22] = {wD:13,raid:6325,hold:0.58,few:932,waveGap:950};
cbOwn[23] = {wave0:3000,early:2600,wave:3347,few:932,waveGap:600,counter:0.86,dK:0.44,fear:1.24,dN:0.52,odds:1.09};
function cbHabits()
{
   var i = 0;
   while(i < cbOwn.length)
   {
      if(cbOwn[i])
      {
         var o = new Object();
         for(var k in cbLv[2]){ o[k] = cbLv[2][k]; }
         for(var k in cbOwn[i]){ o[k] = cbOwn[i][k]; }
         cbLv[i] = o;
      }
      i++;
   }
}
cbHabits();
cbDisc = [[],[[0,0]],[[0,0],[1,0],[-1,0],[0,1],[0,-1]],[],[]];
cbRing = [];
function cbDiscs()
{
   var r = 3;
   while(r <= 4)
   {
      var m = r == 3 ? 4 : 10;
      var l = new Array();
      var i = -3;
      while(i <= 3)
      {
         var j = -3;
         while(j <= 3)
         {
            if(i * i + j * j <= m){ l.push([i,j]); }
            j++;
         }
         i++;
      }
      cbDisc[r] = l;
      r++;
   }
   // tiles around a point, nearest first
   cbRing = new Array();
   i = -5;
   while(i <= 5)
   {
      j = -5;
      while(j <= 5)
      {
         cbRing.push({x:i,y:j,d:i * i + j * j});
         j++;
      }
      i++;
   }
   cbRing.sortOn("d",Array.NUMERIC);
}
cbDiscs();
function cbBrainNew(L, side, lv, full)
{
   var B = {s:side,f:side == "good" ? "evil" : "good",lv:lv,how:lv,n:ccRnd(40),yard:false,seen:false,todo:new Array(),g:new Array(),gn:1,last:0,waves:0,raidT:0,plan:0,bT:0,uT:0,spot:false,at:-9999,top:new Object(),hot:-9999,shutT:-9999,war:0,fear:0,fail:0,warX:1,warY:1,ax:0,ay:0,strikeT:0,hx:1,hy:1,ex:1,ey:1,fx:1,fy:1,df:false,dh:false,job:false};
   if(full)
   {
      B.yard = ccYardNew();
      // the two higher levels pick from what suits the map, Lunatic from its own where it does not cheat
      var M = L.ccSkirmish ? ccMaps[L.level - 41] : false;
      var pl = lv > 1 && M ? (lv > 2 && M.fair ? M.fair : M.ways) : cbLv[lv].plans;
      B.plan = pl[ccRnd(pl.length)];
      if(M && cbOwn[B.plan]){ B.how = B.plan; }
   }
   L.ccB[side] = B;
   return B;
}
// fog for the computer, opened by its own units and buildings just as yours is
function cbFog(L, B)
{
   B.seen = new Array();
   var i = 0;
   while(i <= L.arena.cols + 1)
   {
      B.seen[i] = new Array();
      i++;
   }
}
function cbSee(B, x, y, spread)
{
   var l = cbDisc[spread];
   var i = l.length - 1;
   while(i >= 0)
   {
      B.seen[x + l[i][0]][y + l[i][1]] = true;
      i--;
   }
}
function cbSees(L, B, o)
{
   if(L.ccFog){ return ccSpot(L,B.s,o); }
   if(!B.seen || B.sat){ return true; }
   if(o.isBuilding){ return B.seen[o.stats.topLeftX][o.stats.topLeftY] || B.seen[o.stats.topLeftX][o.stats.topLeftY + 1]; }
   return B.seen[o.tilePos.x][o.tilePos.y];
}
// ---- distance fields over the bare terrain ----
function cbFieldNew(L, x, y)
{
   var F = {x:x,y:y,q:[x,y],i:0,d:new Array(),done:false};
   var i = 0;
   while(i <= L.arena.cols + 1)
   {
      F.d[i] = new Array();
      i++;
   }
   F.d[x][y] = 1;
   return F;
}
function cbFieldRun(L, F, n)
{
   var t = L.arena.tiles;
   var q = F.q;
   while(n > 0 && F.i < q.length)
   {
      var x = q[F.i];
      var y = q[F.i + 1];
      F.i += 2;
      n--;
      var v = F.d[x][y] + 1;
      var i = -1;
      while(i <= 1)
      {
         var c = F.d[x + i];
         var tc = t[x + i];
         var j = -1;
         while(j <= 1)
         {
            if(!c[y + j] && tc[y + j] !== true && tc[y + j] !== undefined)
            {
               c[y + j] = v;
               q.push(x + i,y + j);
            }
            j++;
         }
         i++;
      }
   }
   if(F.i >= q.length)
   {
      F.done = true;
      F.q = [];
      F.i = 0;
   }
}
// walk n steps down a field from x,y
function cbDescend(F, x, y, n)
{
   var p = {x:x,y:y};
   while(n > 0)
   {
      var b = F.d[p.x][p.y];
      if(!b || b <= 1){ return p; }
      var bx = p.x;
      var by = p.y;
      var i = -1;
      while(i <= 1)
      {
         var j = -1;
         while(j <= 1)
         {
            var v = F.d[p.x + i][p.y + j];
            if(v && v < b)
            {
               b = v;
               bx = p.x + i;
               by = p.y + j;
            }
            j++;
         }
         i++;
      }
      if(bx == p.x && by == p.y){ return p; }
      p.x = bx;
      p.y = by;
      n--;
   }
   return p;
}
// where the garrison waits: on the way to the enemy, on open ground, clear of the crystals and the loading area
function cbFront(L, B, far, G)
{
   var a = L.arena;
   var best = -9999;
   var p = {x:B.hx,y:B.hy};
   var n = 0;
   while(n < far)
   {
      p = cbDescend(B.df,p.x,p.y,1);
      n++;
      if(n >= (G ? 1 : 4))
      {
         var k = 0;
         while(k < 25)
         {
            var x = p.x + cbRing[k].x;
            var y = p.y + cbRing[k].y;
            if(a.tiles[x][y] === false && !a.baits[x][y])
            {
               var s = - Math.abs(n - 6) * 1.2 - k * 0.12;
               var j = 0;
               while(j < 21)
               {
                  var tx = x + cbRing[j].x;
                  var ty = y + cbRing[j].y;
                  if(a.tiles[tx][ty] === true || a.tiles[tx][ty] == undefined){ s -= 1; }
                  else if(a.baits[tx][ty]){ s -= 1.3; }
                  j++;
               }
               var h = max(Math.abs(x - B.hx),Math.abs(y - B.hy));
               if(h < 3){ s -= (3 - h) * 6; }
               if(G){ s -= 40 * cbHot(G,(x - 0.5) * 96,(y - 0.5) * 96,390); }
               if(s > best)
               {
                  best = s;
                  B.fx = x;
                  B.fy = y;
               }
            }
            k++;
         }
      }
   }
}
// a person sees where a shot comes from: whoever is hit by a turret out of sight knows of it from then on
function cbFelt(o, g)
{
   var B = o.parent.ccB[o.team];
   if(B.seen && g.isBuilding && g.team != o.team){ cbSee(B,g.stats.topLeftX,g.stats.topLeftY,1); }
}
// ---- enemy turrets: what they reach is theirs, until there is enough to break them ----
// those this side knows of
function cbGuns(L, B)
{
   var o = new Array();
   var i = 0;
   while(i < L.buildings.length)
   {
      var b = L.buildings[i];
      if(b.active && b.team == B.f && b.stats.weapon && cbSees(L,B,b)){ o.push(b); }
      i++;
   }
   // and those it does not know to be gone
   i = L.ccFog ? L.ccFog[B.s].gh.length - 1 : -1;
   while(i > -1)
   {
      b = L.ccFog[B.s].gh[i];
      if(b.stats.weapon){ o.push(b); }
      i--;
   }
   return o;
}
// those that reach the road to that place: they have to be fought on the way there
function cbRoad(L, B, guns, e)
{
   var o = new Array();
   var gx = e.isBuilding ? Math.ceil(e.stats.dockX / 96) : e.tilePos.x;
   var gy = e.isBuilding ? Math.ceil(e.stats.dockY / 96) : e.tilePos.y;
   var p = {x:B.hx,y:B.hy};
   var n = guns.length ? 0 : 99;
   while(n < 40)
   {
      p = cbDescend(B.df,p.x,p.y,2);
      n++;
      var i = 0;
      while(i < guns.length)
      {
         var dx = guns[i].posX - (p.x - 0.5) * 96;
         var dy = guns[i].posY - (p.y - 0.5) * 96;
         if(dx * dx + dy * dy < 108900)
         {
            var j = o.length - 1;
            while(j >= 0 && o[j] != guns[i]){ j--; }
            if(j < 0){ o.push(guns[i]); }
         }
         i++;
      }
      if(B.df.d[p.x][p.y] <= 4 || Math.abs(p.x - gx) < 4 && Math.abs(p.y - gy) < 4){ n = 99; }
   }
   return o;
}
// how many of them reach this spot
function cbHot(G, x, y, r)
{
   var n = 0;
   var i = 0;
   while(i < G.length)
   {
      var dx = G[i].posX - x;
      var dy = G[i].posY - y;
      if(dx * dx + dy * dy < r * r){ n++; }
      i++;
   }
   return n;
}
// ---- numbers about units ----
function cbDps(o)
{
   var c = o.stats.maxWeaponCharge;
   if(!o.stats.weapon){ return 0; }
   return (o.stats.weapon == "both" ? 50 : 25) / (c * 1.5 + 0.5);
}
function cbAir(o){ return o.stats.flying && !(o.nav.landerPerc >= 75); }
function cbWorth(o){ return o.stats.cost * o.health / o.stats.maxHealth; }
// commanded units shoot what is dangerous and nearly dead first
function cbThreat(u, e)
{
   var s = e.stats;
   var P = cbLv[u.parent.ccB[u.team].how];
   if(!P.aim){ return s.threat; }
   if(s.weapon){ return 20 + P.wD * cbDps(e) * (ccSkOn ? ccArmFit(e.type.substr(0,2),ccArmOf(u)) * ccArmFit(u.type.substr(0,2),ccArmOf(e)) : 1) + P.wH * (1 - e.health / s.maxHealth) + (e.health <= 50 ? P.wK : 0) - P.wS * e.health / 1000; }
   if((s.repair || s.carrier) && u.parent.count - e.ccNear < 60){ return 70; }
   if(s.repair){ return 26; }
   if(e.ccId == u.ccAim){ return 12; }
   return s.threat;
}
// turrets are worth more than that: they shoot first, from further away than most, and are repaired in the middle of the fight
cbFort = 1;
function cbStrength(l, foes)
{
   // firepower that can reach this enemy times staying power
   var air = 0;
   var all = 0;
   var i = 0;
   while(i < foes.length)
   {
      all += foes[i].health;
      if(cbAir(foes[i])){ air += foes[i].health; }
      i++;
   }
   var fr = all ? air / all : 0;
   var mix = ccSkOn ? ccArmCount(foes) : false;
   var d = 0;
   var h = 0;
   var t = 0;
   i = 0;
   while(i < l.length)
   {
      var x = cbDps(l[i]);
      if(l[i].stats.weapon == "laser"){ x *= 1 - fr; }
      if(mix && x){ x *= ccArmMix(l[i].type.substr(0,2),mix); }
      if(l[i].stats.boomerang){ x = 2; }
      d += x;
      if(x)
      {
         h += l[i].health;
         if(l[i].isBuilding && l[i].parent.ccSkirmish){ t += l[i].health; }
      }
      i++;
   }
   return t ? d * h * (1 + cbFort * t / h) : d * h;
}
// ---- one turn ----
function cbBrainRun(L, B)
{
   B.n++;
   if(B.yard){ ccYardRun(L,B.s,B.yard); }
   cbTodo(L,B);
   if(B.job)
   {
      cbFieldRun(L,B.job,60);
      if(B.job.done){ B.job = false; }
   }
   if(B.spot && !B.spot.done){ cbSpotRun(L,B,B.spot,24); }
   else if(B.ore && !B.ore.done){ cbSpotRun(L,B,B.ore,12); }
   else if(B.site && !B.site.done){ cbSpotRun(L,B,B.site,24); }
   var P = cbLv[B.how];
   if(B.m)
   {
      cmTurn(L,B,P);
      return undefined;
   }
   if(B.yard && B.n % P.eco == 1){ cbEco(L,B,P); }
   if(B.n % P.mil == 3){ cbMil(L,B,P); }
   if(B.n % P.air == 6){ cbWing(L,B,P); }
}
// movement orders wait in line, one path per turn, so big groups never stall the game
function cbTodo(L, B)
{
   var n = 1;
   while(n > 0 && B.todo.length)
   {
      var o = B.todo.shift();
      if(L.ccAll[o.u[0]].active)
      {
         ccOrder(L,B.s,o.k,o);
         n--;
      }
   }
}
function cbGo(B, u, x, y)
{
   // tile centre; aircraft keep below the top edge as they do for the player
   if(u.stats.flying){ y = max(y,Math.ceil(u.stats.maxAltitude * 2 / 48)); }
   var i = B.todo.length - 1;
   while(i >= 0)
   {
      if(B.todo[i].u[0] == u.ccId){ B.todo.splice(i,1); }
      i--;
   }
   u.ccDX = x;
   u.ccDY = y;
   B.todo.push({k:"move",u:[u.ccId],g:0,x:(x - 0.5) * 96,y:(y - 0.5) * 96});
}
function cbHit(B, u, g)
{
   B.todo.push({k:"attack",u:[u.ccId],g:g.ccId,x:0,y:0});
}
// ---- economy ----
function cbCount(L, side)
{
   var C = {miners:new Array()};
   var i = 0;
   var k;
   while(i < L.units.length)
   {
      var u = L.units[i];
      if(u.active && u.team == side && !u.stats.pickup)
      {
         k = u.type.substr(0,2);
         C[k] = C[k] ? C[k] + 1 : 1;
         if(u.stats.miner){ C.miners.push(u); }
      }
      i++;
   }
   i = 0;
   while(i < L.buildings.length)
   {
      u = L.buildings[i];
      if(u.active && u.team == side)
      {
         k = u.type.substr(0,2);
         C[k] = C[k] ? C[k] + 1 : 1;
      }
      i++;
   }
   return C;
}
function cbEco(L, B, P)
{
   var y = B.yard;
   var C = cbCount(L,B.s);
   if(ccBig){ cbBases(L,B,P); }
   B.sat = C.BH && !ccLowPower(L,B.s);
   cbMiners(L,B,P,C);
   cbMend(L,B,P);
   var cash = ccCash(L,B.s);
   var mine = B.s == L.parent.team;
   var spare = mine ? L.powerCharge - L.powerDrain : L.powerChargeOppo - L.powerDrainOppo;
   // finished building: put it down
   if(y.b.length && y.bDone)
   {
      if(B.spot.done && B.spot.n == y.b)
      {
         if(B.spot.s > -9999 && ccCanPlace(L,B.s,y.b,B.spot.x,B.spot.y))
         {
            ccOrder(L,B.s,"place",{n:y.b,x:B.spot.x,y:B.spot.y});
            B.bT = L.count + P.bGap;
            if(y.b.substr(0,2) == "BA"){ cbSiteEnd(B,0); }
         }
         else if(y.b.substr(0,2) == "BA")
         {
            // nobody of ours stands there yet
            cbSiteWait(L,B,y.b);
         }
         else if(y.b.substr(0,2) == "BL" && !(B.spot.s > -9999))
         {
            // the field was taken meanwhile: give the driller back and look again later
            ccOrder(L,B.s,"scrap",{n:y.b});
            B.oreT = L.count + 1500;
         }
         else if(!(B.spot.s > -9999))
         {
            // no room anywhere: after a few looks it goes back, so that the yard is free for something else
            B.fail++;
            if(B.fail > 3)
            {
               ccOrder(L,B.s,"scrap",{n:y.b});
               B.fail = 0;
               B.bT = L.count + 700;
            }
         }
         if(y.b.substr(0,2) != "BA" || !y.bDone || !B.site){ B.spot = false; }
         B.ore = false;
      }
      if(!B.spot && y.bDone){ B.spot = cbSpotNew(L,B,y.b); }
   }
   if(B.war > L.count && cash < cbPoor && !y.bDone && (y.b.substr(0,2) == "BL" || y.b.substr(0,2) == "BH" || y.b.substr(0,2) == "BG" && y.bp < ccTech.time * cbNoBack))
   {
      // not now: the money is needed for the defence
      ccOrder(L,B.s,"unbuild",{n:y.b});
      B.spot = false;
      B.ore = false;
   }
   if(ccSkOn && P.hold && !C.UD && cbBroke(L,B,C)){ return undefined; }
   var want = cbWant(L,B,P,C,spare);
   B.want = want.b + "," + want.u;
   if(!y.b.length && L.count >= B.bT && want.b.length)
   {
      var bc = L.construction.shortcuts[want.b + "_" + B.s].cost;
      if(cash >= bc * 0.35)
      {
         ccOrder(L,B.s,"build",{n:want.b + "_" + B.s});
         B.spot = want.b == "BA" ? B.site : cbSpotNew(L,B,want.b + "_" + B.s);
      }
   }
   if(!y.u.length && L.count >= B.uT && want.u.length)
   {
      var uc = L.construction.shortcuts[want.u + "_" + B.s].cost;
      // keep money back for a building the plan needs first
      var hold = want.first && !y.b.length ? L.construction.shortcuts[want.b + "_" + B.s].cost : 0;
      if(cash - hold >= uc * 0.35)
      {
         ccOrder(L,B.s,"build",{n:want.u + "_" + B.s});
         B.uT = L.count + P.uGap + L.construction.shortcuts[want.u + "_" + B.s].constructionTime / 8;
      }
   }
}
// no miner left: the next one comes before everything else. Where the money does not reach, half paid orders give theirs back,
// and if that is not enough, something that can be done without is sold. True as long as nothing else may be bought
cbSpare = ["BH","BG","BF","BD","BE"];
function cbBroke(L, B, C)
{
   var y = B.yard;
   var k = "UD_" + B.s;
   var st = L.construction.shortcuts[k];
   if(!y.u.length){ ccOrder(L,B.s,"build",{n:k}); }
   else if(y.u != k)
   {
      ccOrder(L,B.s,"unbuild",{n:y.u});
      return true;
   }
   if(ccCash(L,B.s) >= st.cost * (1 - (y.u == k ? y.up / st.constructionTime : 0))){ return false; }
   if(y.b.length)
   {
      if(y.b.substr(0,2) == "BA"){ cbSiteEnd(B,L.count + 460); }
      ccOrder(L,B.s,y.bDone ? "scrap" : "unbuild",{n:y.b});
      B.spot = false;
      B.ore = false;
      return true;
   }
   if(L.count - B.soldT < 240){ return true; }
   B.soldT = L.count;
   var i = 0;
   while(i < cbSpare.length)
   {
      if(C[cbSpare[i]])
      {
         var j = L.buildings.length - 1;
         while(j > -1)
         {
            var b = L.buildings[j];
            if(b.active && b.team == B.s && b.type.substr(0,2) == cbSpare[i])
            {
               ccOrder(L,B.s,"sell",{g:b.ccId});
               return true;
            }
            j--;
         }
      }
      i++;
   }
   return true;
}
// repairs, with the same wrench and the same bill as yours
function cbMend(L, B, P)
{
   var cash = ccCash(L,B.s);
   var i = 0;
   while(i < L.buildings.length)
   {
      var b = L.buildings[i];
      if(b.ccSpent && b.active && b.team == B.s){ ccOrder(L,B.s,"sell",{g:b.ccId}); }
      else if(b.active && b.team == B.s && !b.repairing && b.health < b.stats.maxHealth * P.fix && cash > (b.stats.isHQ ? 50 : 400))
      {
         ccOrder(L,B.s,"repair",{g:b.ccId});
      }
      i++;
   }
}
// the Technology Centre is only called off while less than this much of it is done: after that it is seen through
cbNoBack = 0.2;
// with this much money there is no need to choose between guns and growth
cbPoor = 4000;
// in a skirmish it turns back that much sooner than in a mission: a lost fight costs less when most of the army comes home
cbSoon = 1.5;
// raids of a side that is behind: when its army is worth less than this part (less) of what it knows of the other's, up to so many
// fast machines (n) go for miners again after so many turns (gap), at even odds (odds) instead of good ones
cbDare = {less:0.75,n:4,gap:600,odds:0.9};
// from then on (turns) the superweapon does not wait for spare money any more: somebody has to open these walls
cbLate = 13000;
// so many turrets are built in answer to an army that is only bigger, and to one that overruns the base
cbAnswer = [3,6];
function cbWant(L, B, P, C, spare)
{
   var W = {b:"",u:"",first:false};
   var y = B.yard;
   var plan = ccSkOn ? cbPlansX[B.plan] : cbPlans[B.plan];
   var i = 0;
   var look = 0;
   // "--" in a plan: nothing that is not on the list is bought before all in front of it stands, unless the base is attacked
   var q = plan.length;
   while(q > 0 && plan[q] != "--"){ q--; }
   var save = false;
   var poor = ccCash(L,B.s) < cbPoor;
   var war = poor && B.war > L.count;
   // three turrets are answer enough to an army that is only bigger; after that it is growth that catches up with it
   var fear = war || poor && B.fear > L.count && !(cbAnswer[0] && C.BD >= cbAnswer[0]);
   var fresh = false;
   while(i < plan.length && look < 4)
   {
      var k = plan[i].substr(0,2);
      // "!!": what stands in front of it comes first, all of it
      if(k == "!!" && look){ break; }
      var n = Number(plan[i].substr(2));
      if(k == "UD"){ n = min(n,P.mine + (ccBig ? ccBigMine[1] * (C.BA - 1) : 0)); }
      if(ccSkOn && ccXMore[k]){ n = min(n,ccXMost(L,B.s,k + "_" + B.s)); }
      if(k == "US"){ n = B.eyes > 5 ? 0 : min(n,P.eyes); }
      if(k == "BL" && n > (C.BL ? C.BL : 0) && !cbOreReady(L,B,C)){ n = 0; }
      if(k == "BA" && n > C.BA && y.b.substr(0,2) != k && (!ccBig || !cbSiteReady(L,B))){ n = 0; }
      var have = C[k] ? C[k] : 0;
      if(y.b.substr(0,2) == k || y.u.substr(0,2) == k){ have++; }
      var top = B.top[k] ? B.top[k] : 0;
      if(have > top)
      {
         top = have;
         B.top[k] = have;
      }
      // the base is being overrun: only guns, fighters and what they need
      if(fear && (k == "BL" || k == "BA" || k == "BG" || k == "BH" || k == "US") || war && k == "UD" && have > 1){ n = 0; }
      if(have < n && P.hold && k.charAt(0) == "U" && k != "UD" && top >= n)
      {
         // fighters that were there and fell are bought again, but nothing waits for them
         if(!W.u.length && ccMay(L,B.s,k + "_" + B.s)){ W.u = k; }
      }
      else if(have < n)
      {
         look++;
         if(i < q){ save = L.count < 9000 && !(L.count - B.hot < 300) && !fear; }
         if(k.charAt(0) == "B")
         {
            if(!W.b.length && ccMay(L,B.s,k + "_" + B.s))
            {
               W.b = k;
               W.first = P.hold ? !fresh && !(L.count - B.hot < 300) : !W.u.length;
            }
         }
         else if(!fresh && ccMay(L,B.s,k + "_" + B.s))
         {
            fresh = true;
            if(!W.u.length){ W.u = k; }
         }
      }
      i++;
   }
   if(fear && !W.b.length && (C.BD ? C.BD : 0) < cbAnswer[war ? 1 : 0] && ccMay(L,B.s,"BD_" + B.s)){ W.b = "BD"; }
   if(ccBig && !fear && C.BC && C.BE && y.b.substr(0,2) != "BD" && cbBare(L,B) && ccMay(L,B.s,"BD_" + B.s)){ W.b = "BD"; }
   // turrets shut the road: the superweapon opens it, before anything else is bought
   var ram = L.count - B.shutT < 900;
   if(ram && !fear && L.ccSuper && C.BB && !C.BH && y.b.substr(0,2) != "BG" && y.b.substr(0,2) != "BH")
   {
      k = C.BG ? "BH" : "BG";
      if(ccMay(L,B.s,k + "_" + B.s))
      {
         W.b = k;
         W.first = true;
      }
   }
   // never let the lights go out
   if(W.b.length && W.b != "BB")
   {
      var st = L.construction.shortcuts[W.b + "_" + B.s];
      if(spare + st.power < 60 && (C.BB ? C.BB : 0) < 8){ W.b = "BB"; }
   }
   if(spare < 50 && C.BB && C.BB < 8 && y.b.substr(0,2) != "BB"){ W.b = "BB"; }
   // behind, or without anything on the list to buy: the most useful fighter that can be had right now
   if(!W.u.length && !save || fear && C.UD > 1)
   {
      var nu = cbNextUnit(L,B,P,C);
      if(nu.length){ W.u = nu; }
   }
   if(B.lift && !fear && !W.first)
   {
      // a transport, and soldiers to fill it
      k = C.UH ? "UA" : "UH";
      if(ccMay(L,B.s,k + "_" + B.s) && (C[k] ? C[k] : 0) < ccXMost(L,B.s,k + "_" + B.s)){ W.u = k; }
   }
   if(L.ccSuper && C.BH && B.lv > 0 && !C.UKwait && L.count - B.strikeT > (B.lv > 2 ? 1400 : B.lv > 1 ? 2100 : 3600) && ccCash(L,B.s) > (ram || L.count > cbLate ? 1100 : 4200) && y.u.substr(0,2) != "UK"){ W.u = "UK"; }
   return W;
}
// the next fighting unit: the most useful one the side can still add
cbKinds = ["UF","UC","UE","UG","UA","UR","UP"];
function cbNextUnit(L, B, P, C)
{
   var foe = {air:0,armor:0,foot:0,light:0,medium:0,heavy:0};
   var i = 0;
   if(P.counter)
   {
      while(i < L.units.length)
      {
         var e = L.units[i];
         if(e.active && e.team == B.f && e.stats.weapon && cbSees(L,B,e))
         {
            if(e.stats.flying){ foe.air += e.stats.cost; }
            else if(ccSkOn){ foe[ccArmOf(e)] += e.stats.cost; }
            else if(e.stats.obstruct){ foe.armor += e.stats.cost; }
            else { foe.foot += e.stats.cost; }
         }
         i++;
      }
   }
   var tot = 1500 + foe.air + foe.armor + foe.foot + foe.light + foe.medium + foe.heavy;
   var a = foe.air / tot * P.counter;
   var m = foe.armor / tot * P.counter;
   var w = {UF:10 + 6 * a + 4 * m,UC:5 + 6 * a + 2 * m,UE:5 - 4 * a,UG:6 + 3 * m - 2 * a,UA:9 - 5 * a};
   if(ccSkOn)
   {
      // what this way of playing likes, and what answers the enemy's army: Trikes for soldiers, Reapers for Trikes, soldiers for
      // Reapers and ClawTanks (arms.as), rockets for wings
      var f = foe.foot / tot * P.counter;
      var l = foe.light / tot * P.counter;
      var h = foe.heavy / tot * P.counter;
      m = foe.medium / tot * P.counter;
      var g = B.taste ? B.taste : cbTaste[B.plan];
      w = {UF:g.UF + 6 * a + 5 * m + 3 * l - 3 * f,UC:g.UC + 6 * a + 2 * m + 4 * h,UE:g.UE + 12 * f - 5 * m - 5 * h - 4 * a,UG:g.UG + 2 * m + 4 * h - 2 * a,UA:g.UA + 9 * m + 12 * h - 4 * l - 5 * a,UR:g.UR + 9 * l - 3 * f - 4 * h - 6 * a,UP:g.UP + 3 * a + 2 * m + 3 * h};
   }
   var best = "";
   var bs = 0;
   // always in this order: the players do not agree on the order of "for in", and it settles ties
   i = 0;
   while(i < cbKinds.length)
   {
      var k = cbKinds[i++];
      if(w[k] == undefined){ continue; }
      var t = k + "_" + B.s;
      var mx = ccXMost(L,B.s,t);
      var have = C[k] ? C[k] : 0;
      if(have < mx && ccMay(L,B.s,t))
      {
         var s = w[k] * (1 - have / (mx + 1));
         if(s > bs)
         {
            bs = s;
            best = k;
         }
      }
   }
   return best;
}
function cbMiners(L, B, P, C)
{
   var i = 0;
   C.guns = P.hold ? cbGuns(L,B) : new Array();
   while(i < C.miners.length)
   {
      var u = C.miners[i];
      var n = u.nav;
      var danger = P.flee && u.ccHurtT && L.count - u.ccHurtT < 60;
      if(danger && !n.headingHome && u.cargo > 20)
      {
         ccOrder(L,B.s,"home",{u:[u.ccId]});
      }
      else if(C.guns.length && !n.headingHome && !(u.ccWaitT > L.count) && (cbHot(C.guns,u.posX,u.posY,340) || u.ccDX && cbHot(C.guns,(u.ccDX - 0.5) * 96,(u.ccDY - 0.5) * 96,340)))
      {
         // the crystals there belong to a turret now
         p = cbOre(L,B,u,C);
         if(p && !cbHot(C.guns,(p.x - 0.5) * 96,(p.y - 0.5) * 96,340)){ cbGo(B,u,p.x,p.y); }
         u.ccWaitT = L.count + 90;
      }
      else if((n.stuck > 8 || !n.npath && !(n.path.length > 1) && !n.progress && !(n.headingHome && n.lastFed)) && !(u.ccWaitT > L.count))
      {
         var p = cbOre(L,B,u,C);
         if(p){ cbGo(B,u,p.x,p.y); }
         u.ccWaitT = L.count + 90;
      }
      i++;
   }
}
// a full box of crystals near home that no other miner of ours works in
cbBox = 2.5;
function cbOre(L, B, u, C)
{
   var P = B.lv ? cbLv[B.how] : cbLv[1];
   var l = L.arena.baitList;
   var b = L.arena.baits;
   var best = false;
   var bs = -9999;
   var taken = new Array();
   var i = 0;
   while(i < C.miners.length)
   {
      if(C.miners[i] != u && C.miners[i].ccBox){ taken.push(C.miners[i].ccBox); }
      i++;
   }
   i = 0;
   while(i < l.length)
   {
      var x = l[i].x;
      var y = l[i].y;
      var d = B.dh.d[x][y];
      if(d && b[x][y] > 12)
      {
         var v = min(50,b[x][y]) / 10 - d * 1.5 - (Math.abs(x - u.tilePos.x) + Math.abs(y - u.tilePos.y)) * 0.15 + ccRnd(3);
         // what its box holds matters more than the one tile
         if(ccSkOn){ v += ccBoxRound(L,u.team,x,y,taken).v * cbBox; }
         else
         {
            var k = 1;
            while(k < 13)
            {
               var n = b[x + cbRing[k].x][y + cbRing[k].y];
               if(n > 12){ v += min(50,n) / 28; }
               k++;
            }
         }
         if(L.arena.tiles[x][y]){ v -= 12; }
         if(C.guns.length && cbHot(C.guns,(x - 0.5) * 96,(y - 0.5) * 96,340)){ v -= 500; }
         k = 0;
         while(k < C.miners.length)
         {
            var m = C.miners[k];
            if(m != u && Math.abs(m.ccDX - x) <= 1 && Math.abs(m.ccDY - y) <= 1){ v -= 5; }
            k++;
         }
         if(v > bs)
         {
            bs = v;
            best = {x:x,y:y};
         }
      }
      i++;
   }
   return best;
}
// ---- where to put a building ----
function cbSpotNew(L, B, type)
{
   var S = {n:type,i:0,x:0,y:0,s:-9999,done:false,ax:B.hx,ay:B.hy,r:9,hx:B.hx,hy:B.hy};
   if(type.substr(0,2) == "BD")
   {
      // towers cover the way in first, then the generators, the crystals and the headquarters
      var n = 0;
      var c = {x:0,y:0,n:0};
      var i = 0;
      while(i < L.buildings.length)
      {
         var b = L.buildings[i];
         if(b.active && b.team == B.s)
         {
            if(b.stats.weapon){ n++; }
            if(b.type.substr(0,2) == "BB")
            {
               c.x += b.stats.topLeftX;
               c.y += b.stats.topLeftY;
               c.n++;
            }
         }
         i++;
      }
      var w = n % 4;
      if(w == 0 || w == 3 && !c.n)
      {
         S.ax = B.fx;
         S.ay = B.fy;
      }
      if(w == 1 && c.n)
      {
         S.ax = Math.round(c.x / c.n);
         S.ay = Math.round(c.y / c.n);
      }
      if(w == 3)
      {
         S.ax = Math.round((B.fx + B.hx) / 2);
         S.ay = Math.round((B.fy + B.hy) / 2);
      }
      if(B.war > L.count || B.fear > L.count)
      {
         // in the attackers' way to the headquarters
         var tx = B.war > L.count ? B.warX : B.fx;
         var ty = B.war > L.count ? B.warY : B.fy;
         var q = 3 / max(3,Math.max(Math.abs(tx - B.hx),Math.abs(ty - B.hy)));
         S.ax = Math.round(B.hx + (tx - B.hx) * q);
         S.ay = Math.round(B.hy + (ty - B.hy) * q);
      }
      else if(ccBig){ cbSiteGun(L,B,S); }
   }
   return S;
}
// is there ground for a driller? Looked for ahead of the order, and again later when there was none
function cbOreReady(L, B, C)
{
   var n = C.BL ? C.BL : 0;
   if(n > cbLv[B.how].dig - 1 || B.oreT > L.count){ return false; }
   if(!B.ore){ B.ore = cbSpotNew(L,B,"BL_" + B.s); }
   if(!B.ore.done){ return false; }
   if(B.ore.s > -9999){ return true; }
   B.ore = false;
   B.oreT = L.count + 700;
   return false;
}
// a driller's place: rich ground, known, and nearer to us than to them
function cbOreRun(L, B, S, n)
{
   var l = L.arena.baitList;
   while(n > 0)
   {
      if(S.i >= l.length * 6)
      {
         S.done = true;
         return undefined;
      }
      var o = l[Math.floor(S.i / 6)];
      var x = o.x - S.i % 2;
      var y = o.y - S.i % 3;
      S.i++;
      n--;
      var c = ccXOre(L,B.s,x,y);
      if(c >= ccXOres && !ccBeyond(L,B.s,S.n,x - ccFoot.BL[0],y - ccFoot.BL[1]) && ccXOpen(L,x,y))
      {
         var d = B.dh.d[x][y + 2];
         var e = B.df.d[x][y + 2];
         if(d && d < e * 1.2)
         {
            var s = c * 4 - d + min(e - d,10) * 0.6 + ccRnd(10) / 10;
            if(s > S.s)
            {
               S.s = s;
               S.x = x - ccFoot.BL[0];
               S.y = y - ccFoot.BL[1];
            }
         }
      }
   }
}
function cbSpotRun(L, B, S, n)
{
   var side = 2 * S.r + 1;
   var k = S.n.substr(0,2);
   if(k == "BL")
   {
      cbOreRun(L,B,S,n);
      return undefined;
   }
   if(k == "BA")
   {
      cbSiteRun(L,B,S,n);
      return undefined;
   }
   var f = ccFoot[k];
   var a = L.arena;
   var U = cfUsed(L);
   while(n > 0)
   {
      if(S.i >= side * side)
      {
         S.done = true;
         return undefined;
      }
      var x = S.hx - S.r + S.i % side;
      var y = S.hy - S.r + Math.floor(S.i / side);
      S.i++;
      n--;
      if(x >= 1 && y >= 1 && x <= a.cols && y <= a.rows && !U[x][y] && ccCanPlace(L,B.s,S.n,x,y))
      {
         var cx = x + f[0] + f[2] / 2;
         var cy = y + f[1] + f[3] / 2;
         var d = Math.sqrt((cx - S.ax) * (cx - S.ax) + (cy - S.ay) * (cy - S.ay));
         var hd = Math.sqrt((cx - S.hx) * (cx - S.hx) + (cy - S.hy) * (cy - S.hy));
         var s;
         if(k == "BD"){ s = - d * 2 - Math.abs(hd - 4) * 0.3; }
         else
         {
            // behind the headquarters, close but not on top of the loading area
            var fd = Math.sqrt((cx - B.fx) * (cx - B.fx) + (cy - B.fy) * (cy - B.fy));
            s = fd * 0.7 - hd * 1.3;
         }
         // towers begin at the headquarters on the big map: close to it, but not where the miners drive in
         if(hd < 2.6 && !(ccBig && k == "BD")){ s -= 8; }
         if(ccBig && k == "BD" && cy > S.hy - 1 && cy < S.hy + 4 && Math.abs(cx - S.hx) < 2.1){ s -= 12; }
         // leave lanes: count what is already around it
         var j = 0;
         var c = 0;
         while(j < f[2] + 2)
         {
            if(U[x + f[0] - 1 + j][y + f[1] - 1]){ c++; }
            if(U[x + f[0] - 1 + j][y + f[1] + f[3]]){ c += 2; }
            j++;
         }
         s -= c * 0.45;
         s += ccRnd(10) / 10;
         if(s > S.s)
         {
            S.s = s;
            S.x = x;
            S.y = y;
         }
      }
   }
}
// ---- fighting groups ----
// everyone: units by group; foes: enemies this side can see
function cbLook(L, B)
{
   var V = {eyes:new Array(),def:new Array(),pool:new Array(),wing:new Array(),foes:new Array(),marks:new Array(),by:new Object(),home:new Array(),guns:new Array(),dig:new Array()};
   var i = 0;
   while(i < L.units.length)
   {
      var u = L.units[i];
      if(u.active && !u.stats.pickup)
      {
         // enemies: those in sight, and those it remembers, where they were (soft.as)
         if(L.ccFog && u.team != B.s){ u = ccSoftSee(L,B.s,u); }
         if(u.team == B.s)
         {
            if(u.ccC && u.stats.weapon)
            {
               if(u.stats.boomerang){ V.wing.push(u); }
               else if(u.type.substr(0,2) == "US"){ V.eyes.push(u); }
               else if(u.ccG)
               {
                  if(!V.by["g" + u.ccG]){ V.by["g" + u.ccG] = new Array(); }
                  V.by["g" + u.ccG].push(u);
               }
               else if(!u.ccPost){ V.pool.push(u); }
            }
            if(u.ccPost){ V.def.push(u); }
            if(u.stats.miner){ V.dig.push(u); }
         }
         else if(u && (L.ccFog || cbSees(L,B,u)))
         {
            if(u.stats.weapon || u.stats.repair || u.stats.carrier && cbLv[B.how].hold){ V.foes.push(u); }
            else { V.marks.push(u); }
         }
      }
      i++;
   }
   i = 0;
   while(i < L.buildings.length)
   {
      u = L.buildings[i];
      if(u.active)
      {
         if(u.team == B.s)
         {
            V.home.push(u);
            if(u.stats.weapon){ V.guns.push(u); }
         }
         else if(cbSees(L,B,u))
         {
            if(u.stats.weapon){ V.foes.push(u); }
            V.marks.push(u);
         }
      }
      i++;
   }
   i = L.ccFog ? L.ccFog[B.s].gh.length - 1 : -1;
   while(i > -1)
   {
      u = L.ccFog[B.s].gh[i];
      if(u.stats.weapon){ V.foes.push(u); }
      V.marks.push(u);
      i--;
   }
   return V;
}
function cbNear(l, x, y, r)
{
   var o = new Array();
   var i = 0;
   while(i < l.length)
   {
      var dx = l[i].posX - x;
      var dy = l[i].posY - y;
      if(dx * dx + dy * dy < r * r){ o.push(l[i]); }
      i++;
   }
   return o;
}
function cbCentre(l)
{
   var c = {x:0,y:0};
   var i = 0;
   while(i < l.length)
   {
      c.x += l[i].posX;
      c.y += l[i].posY;
      i++;
   }
   c.x /= max(1,l.length);
   c.y /= max(1,l.length);
   // the middle unit, so the centre is always real ground
   var best = l[0];
   var bd = 999999999;
   i = 0;
   while(i < l.length)
   {
      var d = (l[i].posX - c.x) * (l[i].posX - c.x) + (l[i].posY - c.y) * (l[i].posY - c.y);
      if(d < bd)
      {
         bd = d;
         best = l[i];
      }
      i++;
   }
   return {x:best.posX,y:best.posY,tx:best.tilePos.x,ty:best.tilePos.y};
}
function cbSum(l)
{
   var n = 0;
   var i = 0;
   while(i < l.length)
   {
      n += cbWorth(l[i]);
      i++;
   }
   return n;
}
// spread a group over free tiles round a point, out of reach of the turrets G
function cbPost(L, B, us, x, y, tol, G)
{
   var used = new Object();
   var i = 0;
   var k = 0;
   while(i < us.length && k < cbRing.length)
   {
      var r = cbRing[k];
      var tx = x + r.x;
      var ty = y + r.y;
      var t = L.arena.tiles[tx][ty];
      k++;
      if(tx >= 1 && ty >= 1 && tx <= L.arena.cols && ty <= L.arena.rows && !(t === true) && !t.isBuilding && !(G.length && cbHot(G,(tx - 0.5) * 96,(ty - 0.5) * 96,350)))
      {
         var u = us[i];
         i++;
         var dx = Math.abs(u.tilePos.x - tx);
         var dy = Math.abs(u.tilePos.y - ty);
         if(dx > tol || dy > tol || G.length && dx + dy > 0 && cbHot(G,u.posX,u.posY,350))
         {
            if(!(u.ccDX == tx && u.ccDY == ty && (u.nav.path.length > 1 || u.nav.npath) && !(u.nav.stuck > 2))){ cbGo(B,u,tx,ty); }
         }
      }
   }
}
// map 5: everybody starts with a transport, so for this many turns the first soldiers wait between the buildings behind the
// headquarters and not in front of it: engineers may come down there. Unless a second headquarters is due, which they have to hold
cbDoor = 3000;
function cbAtDoor(L, B, V, guns)
{
   var l = new Array();
   var i = 0;
   while(i < V.home.length)
   {
      if(!V.home[i].stats.isHQ){ l.push(V.home[i]); }
      i++;
   }
   var c = l.length ? cbCentre(l) : {x:(B.fx - 0.5) * 96,y:(B.fy - 0.5) * 96};
   cbPost(L,B,V.pool,Math.ceil(c.x / 96),Math.ceil(c.y / 96),1,guns);
}
function cbMil(L, B, P)
{
   var V = cbLook(L,B);
   // 1. home under attack? And the garrison does not wait where turrets reach it
   var alarm = cbIntruders(L,B,V);
   var i = 0;
   var guns = P.hold ? cbGuns(L,B) : new Array();
   // one or two of them are no reason to drop everything: a few units see to those that shoot at something, the rest carries on
   var few = false;
   var grab = 0;
   if(P.hold && alarm.length)
   {
      // engineers take whole buildings: everyone in reach shoots them and their transports first
      i = 0;
      while(i < alarm.length)
      {
         if(alarm[i].stats.repair || alarm[i].stats.carrier)
         {
            alarm[i].ccNear = L.count;
            grab++;
         }
         i++;
      }
      // with their friends close behind them
      var ac = cbCentre(alarm);
      var ag = cbNear(V.foes,ac.x,ac.y,600);
      few = cbSum(ag) - grab * 500 < cbLone || cbStrength(ag,V.pool) * 8 < cbStrength(V.pool,ag);
      if(few){ alarm = cbBiting(L,B,V,alarm,guns); }
      else { cbPress(L,B,V,alarm); }
   }
   if(alarm.length && !few){ B.hot = L.count; }
   if(P.fear && B.n % 48 < P.mil){ cbFear(L,B,P,V); }
   if(cbHot(guns,(B.fx - 0.5) * 96,(B.fy - 0.5) * 96,390) || B.fOut && B.n % 240 < P.mil)
   {
      cbAhead(L,B,guns);
      B.fOut = guns.length > 0;
   }
   // 2. groups already out
   i = B.g.length - 1;
   while(i >= 0)
   {
      var G = B.g[i];
      var us = V.by["g" + G.id];
      if(!us.length)
      {
         B.g.splice(i,1);
      }
      else { cbGroup(L,B,P,V,G,us); }
      i--;
   }
   if(ccBig)
   {
      cbSettle(L,B,V);
      if(P.drop){ cbDrop(L,B,P,V); }
   }
   // a serious attack at home outweighs one of ours that has not landed yet
   if(P.back && alarm.length && !few && cbStrength(alarm,V.pool) > cbStrength(V.pool,alarm) * 1.3 + 200)
   {
      i = 0;
      while(i < B.g.length)
      {
         if(B.g[i].k == "main" && (B.g[i].st == "march" || B.g[i].st == "pull")){ cbState(B.g[i],L,"back"); }
         i++;
      }
   }
   // 3. the garrison: fight intruders, otherwise wait at the front of the base
   if(V.pool.length)
   {
      if(few && alarm.length)
      {
         cbEngage(L,B,P,cbSquad(V,alarm,1 + grab),alarm,false);
      }
      if(alarm.length && !few)
      {
         cbDefend(L,B,P,V,alarm,guns);
      }
      else if(cbSiege(L,B,P,V,guns))
      {
      }
      else if(!(B.n % 5) || P.mil > 20)
      {
         if(ccBig && P.hold && L.count < cbDoor && !(B.site && B.siteC)){ cbAtDoor(L,B,V,guns); }
         else { cbPost(L,B,V.pool,B.fx,B.fy,3,guns); }
      }
   }
   if(!alarm.length || few){ cbLaunch(L,B,P,V,guns); }
   if(V.eyes.length){ cbScouts(L,B,P,V); }
   if(L.ccCaught.length){ cbTrapHelp(L,B); }
}
// so many dollars of them count as somebody alone
cbLone = 500;
// those of them that reach a building or a miner of ours and do not stand under turrets of their own
function cbBiting(L, B, V, alarm, guns)
{
   var o = new Array();
   var i = 0;
   while(i < alarm.length)
   {
      var e = alarm[i];
      var r = e.stats.weaponRange ? e.stats.weaponRange + 50 : 200;
      var hit = e.ccNear == L.count || cbNear(V.home,e.posX,e.posY,r).length > 0;
      var j = L.units.length - 1;
      while(j >= 0 && !hit)
      {
         var u = L.units[j];
         if(u.active && u.team == B.s && u.stats.miner && Math.abs(u.posX - e.posX) < r && Math.abs(u.posY - e.posY) < r){ hit = true; }
         j--;
      }
      if(hit && !cbHot(guns,e.posX,e.posY,330)){ o.push(e); }
      i++;
   }
   return o;
}
// the nearest units that are enough for them, four times over, n at least; they are taken out of the garrison for this turn
function cbSquad(V, alarm, n)
{
   var c = cbCentre(alarm);
   var need = cbStrength(alarm,V.pool) * 4;
   var us = new Array();
   while(V.pool.length && (us.length < n || cbStrength(us,alarm) < need))
   {
      var b = 0;
      var bd = 999999999;
      var i = 0;
      while(i < V.pool.length)
      {
         var u = V.pool[i];
         var d = (u.posX - c.x) * (u.posX - c.x) + (u.posY - c.y) * (u.posY - c.y);
         if(d < bd)
         {
            bd = d;
            b = i;
         }
         i++;
      }
      us.push(V.pool[b]);
      V.pool.splice(b,1);
   }
   return us;
}
// does the attack outweigh what stands against it? Then the yard works for the defence alone for a while
function cbPress(L, B, V, alarm)
{
   var c = cbCentre(alarm);
   var g = cbNear(V.foes,c.x,c.y,640);
   // turrets of theirs do not come any closer
   var i = g.length - 1;
   while(i >= 0)
   {
      if(g[i].isBuilding){ g.splice(i,1); }
      i--;
   }
   var us = V.pool.concat(cbNear(V.guns,c.x,c.y,420));
   if(cbStrength(g,us) > cbStrength(us,g) * 0.7)
   {
      B.war = L.count + 160;
      B.warX = c.tx;
      B.warY = c.ty;
   }
}
// their fighters, as far as they are known, against everything we have: when we are behind, guns and fighters come before growth
function cbFear(L, B, P, V)
{
   var a = new Array();
   var i = V.foes.length - 1;
   while(i >= 0)
   {
      if(V.foes[i].isUnit && V.foes[i].stats.weapon){ a.push(V.foes[i]); }
      i--;
   }
   var sum = cbSum(a);
   if(ccBig && sum > 1500)
   {
      // the way is long on the big map: a scout that sees more fighters than we have, wherever they are, sees them early enough
      var own = cbSum(V.pool);
      i = B.g.length - 1;
      while(i >= 0)
      {
         if(V.by["g" + B.g[i].id]){ own += cbSum(V.by["g" + B.g[i].id]); }
         i--;
      }
      if(sum > own){ B.fear = max(B.fear,L.count + 460); }
   }
   if(sum < P.few){ return undefined; }
   var c = cbCentre(a);
   if(B.dh.d[c.tx][c.ty] > P.watch){ return undefined; }
   var us = V.pool.concat(V.guns);
   i = B.g.length - 1;
   while(i >= 0)
   {
      var g = V.by["g" + B.g[i].id];
      if(g.length){ us = us.concat(g); }
      i--;
   }
   if(cbStrength(a,us) > cbStrength(us,a) * P.fear){ B.fear = L.count + 240; }
}
// intruders: together or not at all. When they are too many, the garrison waits for the next ones out of the factory,
// but round the headquarters it always fights
function cbDefend(L, B, P, V, alarm, guns)
{
   var us = V.pool;
   if(P.hold)
   {
      var c = cbCentre(alarm);
      var g = cbNear(V.foes,c.x,c.y,640);
      var ours = us.concat(cbNear(V.guns,c.x,c.y,420));
      var hx = (B.hx - 0.5) * 96;
      var hy = (B.hy - 0.5) * 96;
      // under their own turrets it takes more
      var odds = cbHot(guns,c.x,c.y,330) ? P.siege : P.hold;
      if(distance(c.x,c.y,hx,hy) > 560 && cbStrength(ours,g) < cbStrength(g,ours) * odds)
      {
         if(!(B.n % 5) || P.mil > 20)
         {
            var far = distance(c.x,c.y,(B.fx - 0.5) * 96,(B.fy - 0.5) * 96) > 640;
            cbPost(L,B,us,far ? B.fx : B.hx,far ? B.fy : B.hy,3,guns);
         }
         return undefined;
      }
   }
   cbEngage(L,B,P,us,alarm,false);
}
// a turret that reaches our buildings or the crystals nearest to us: take it down with everybody at once, or leave it alone
function cbSiege(L, B, P, V, guns)
{
   if(!P.siege || !guns.length){ return false; }
   var best = false;
   var bs = 0;
   var i = 0;
   while(i < guns.length)
   {
      var e = guns[i];
      i++;
      var x = Math.ceil(e.stats.dockX / 96);
      var y = Math.ceil(e.stats.dockY / 96);
      var d = B.dh.d[x][y];
      if(d && d <= B.df.d[x][y] || cbNear(V.home,e.posX,e.posY,460).length)
      {
         var g = cbNear(V.foes,e.posX,e.posY,460);
         var his = cbStrength(g,V.pool);
         var r = his ? cbStrength(V.pool,g) / his : 9;
         if(e.ccId == B.sg){ r *= 1.7; }
         if(r > bs)
         {
            bs = r;
            best = e;
         }
      }
   }
   if(!best || bs < P.siege)
   {
      B.sg = 0;
      return false;
   }
   B.sg = best.ccId;
   cbEngage(L,B,P,V.pool,cbNear(V.foes,best.posX,best.posY,460),best);
   return true;
}
// ---- scouts: open the map, fetch crates, keep out of trouble ----
function cbScouts(L, B, P, V)
{
   var i = 0;
   while(i < V.eyes.length)
   {
      var u = V.eyes[i];
      i++;
      if(!u.ccSc)
      {
         u.ccSc = true;
         B.eyes = B.eyes ? B.eyes + 1 : 1;
      }
      // a gun close by: run for home, and do not come back to that place for a while
      var g = cbNear(V.foes,u.posX,u.posY,420);
      if(g.length)
      {
         if(!(u.ccRunT > L.count))
         {
            u.ccRunT = L.count + 60;
            B.badX = g[0].tilePos.x;
            B.badY = g[0].tilePos.y;
            B.badT = L.count + 900;
            var p = cbDescend(B.dh,u.tilePos.x,u.tilePos.y,7);
            cbGo(B,u,p.x,p.y);
            u.ccWaitT = L.count + 60;
            u.ccCr = 0;
            u.ccTr = false;
         }
         continue;
      }
      if(ccSkOn && cbTrapRun(L,B,V,u)){ continue; }
      var c = cbCrate(L,B,V,u);
      if(c)
      {
         if(u.ccCr != c.ccId || u.nav.stuck > 2 || !(u.nav.path.length > 1) && !u.nav.npath && !(u.ccWaitT > L.count))
         {
            u.ccCr = c.ccId;
            u.ccWaitT = L.count + 40;
            cbGo(B,u,c.tilePos.x,c.tilePos.y);
         }
         continue;
      }
      u.ccCr = 0;
      if((u.nav.path.length > 1 || u.nav.npath) && !(u.nav.stuck > 2) || u.ccWaitT > L.count){ continue; }
      p = cbUnseen(L,B,u);
      if(!p && L.ccXM.length)
      {
         // nothing left to find: wait where the next crate may come down
         p = L.ccXM[ccRnd(L.ccXM.length)];
         p = {x:p[0],y:p[1]};
         u.ccWaitT = L.count + 200;
      }
      if(p && !cbBad(L,B,p)){ cbGo(B,u,p.x,p.y); }
   }
}
function cbBad(L, B, p){ return B.badT > L.count && Math.abs(p.x - B.badX) < 7 && Math.abs(p.y - B.badY) < 7; }
// the nearest crate this side has seen that no other scout is after
function cbCrate(L, B, V, u)
{
   var best = false;
   var bd = 9999;
   var i = L.units.length - 1;
   while(i > -1)
   {
      var c = L.units[i];
      i--;
      if(c.active && c.stats.pickup && cbSees(L,B,c) && !cbBad(L,B,c.tilePos))
      {
         var j = V.eyes.length - 1;
         while(j > -1)
         {
            if(V.eyes[j] != u && V.eyes[j].ccCr == c.ccId){ j = -9; }
            j--;
         }
         var d = Math.abs(c.tilePos.x - u.tilePos.x) + Math.abs(c.tilePos.y - u.tilePos.y);
         if(j > -9 && d < bd)
         {
            bd = d;
            best = c;
         }
      }
   }
   return best;
}
// unknown ground worth a trip: near, with more of it round it
function cbUnseen(L, B, u)
{
   var a = L.arena;
   var best = false;
   var bs = -9999;
   var n = B.seen ? 26 : 0;
   while(n > 0)
   {
      n--;
      var x = 1 + ccRnd(a.cols);
      var y = 1 + ccRnd(a.rows);
      if(B.dh.d[x][y] && !(L.ccFog ? ccClear(L,B.s,x,y) : B.seen[x][y]) && !a.tiles[x][y] && !cbBad(L,B,{x:x,y:y}))
      {
         var s = - max(Math.abs(x - u.tilePos.x),Math.abs(y - u.tilePos.y));
         var k = 1;
         while(k < 25)
         {
            if(B.seen[x + cbRing[k].x] && !B.seen[x + cbRing[k].x][y + cbRing[k].y]){ s += 0.6; }
            k += 2;
         }
         if(s > bs)
         {
            bs = s;
            best = {x:x,y:y};
         }
      }
   }
   return best;
}
// enemies close enough to our buildings or miners to hurt them
function cbIntruders(L, B, V)
{
   var o = new Array();
   var own = cbLv[B.how].hold ? V.home.concat(V.dig) : V.home;
   var i = 0;
   while(i < V.foes.length)
   {
      var e = V.foes[i];
      if(e.isUnit)
      {
         var j = 0;
         while(j < own.length)
         {
            var dx = e.posX - own[j].posX;
            var dy = e.posY - own[j].posY;
            if(dx * dx + dy * dy < 260000)
            {
               o.push(e);
               j = own.length;
            }
            j++;
         }
      }
      i++;
   }
   return o;
}
// close in on the enemy until everyone has something in range; units fire by themselves
function cbEngage(L, B, P, us, foes, mark, F)
{
   // how much of their fire is rockets, which can be dodged
   var rock = 0;
   var i = 0;
   if(P.dance)
   {
      var all = 0;
      while(i < foes.length)
      {
         var w = cbDps(foes[i]);
         all += w;
         if(foes[i].stats.weapon == "rocket"){ rock += w; }
         i++;
      }
      rock = all ? rock / all : 0;
      i = 0;
   }
   while(i < us.length)
   {
      var u = us[i];
      var r = u.stats.weaponRange;
      var best = false;
      var bs = -999999;
      var j = 0;
      var free = true;
      while(j < foes.length)
      {
         var e = foes[j];
         if(!(u.stats.weapon == "laser" && cbAir(e)))
         {
            var d = distance(u.posX,u.posY,e.posX,e.posY);
            if(d < r - 10){ free = false; }
            var s = - d + 60 * cbDps(e) * (ccSkOn ? ccArmFit(u.type.substr(0,2),ccArmOf(e)) : 1) + (e.stats.repair ? 120 : 0);
            if(s > bs)
            {
               bs = s;
               best = e;
            }
         }
         j++;
      }
      if(!best && mark)
      {
         best = mark;
         free = distance(u.posX,u.posY,mark.posX,mark.posY) > r - 10;
      }
      u.ccAim = mark ? mark.ccId : 0;
      if(free && best){ cbApproach(L,B,u,best,F); }
      else if(!free && best && P.dance && rock > P.dK && L.count > (u.ccStepT ? u.ccStepT : 0))
      {
         cbDance(L,B,u,best,r);
      }
      else if(!free && !P.dance && (u.nav.path.length > 2 || u.nav.npath) && !u.target)
      {
         // in range: stop here
         cbGo(B,u,u.nav.nextX,u.nav.nextY);
      }
      i++;
   }
}
// rockets fly to where the target was, so keep moving while firing
function cbDance(L, B, u, e, r)
{
   var P = cbLv[B.how];
   u.ccStepT = L.count + P.dI + ccRnd(14);
   var k = 1 + ccRnd(P.dR);
   var n = 0;
   while(n < 7)
   {
      var x = u.tilePos.x + cbRing[k].x;
      var y = u.tilePos.y + cbRing[k].y;
      var t = L.arena.tiles[x][y];
      if(x >= 1 && y >= 1 && x <= L.arena.cols && y <= L.arena.rows && !t)
      {
         var d = distance((x - 0.5) * 96,(y - 0.5) * 96,e.posX,e.posY);
         if(d < r - 25 && d > r * P.dN)
         {
            cbGo(B,u,x,y);
            return undefined;
         }
      }
      k = 1 + (k + 5) % P.dR;
      n++;
   }
}
// move to firing distance, not into the enemy's lap
function cbApproach(L, B, u, e, F)
{
   if(u.ccWaitT > L.count && !(u.nav.stuck > 2)){ return undefined; }
   u.ccWaitT = L.count + 45;
   if(F && !u.stats.flying)
   {
      // near as the crow flies but far on foot: there is rock in between, so keep to the route
      var far = F.d[u.tilePos.x][u.tilePos.y];
      var ex = e.isBuilding ? Math.ceil(e.stats.dockX / 96) : e.tilePos.x;
      var ey = e.isBuilding ? Math.ceil(e.stats.dockY / 96) : e.tilePos.y;
      if(Math.abs(ex - F.x) < 5 && Math.abs(ey - F.y) < 5 && far > max(Math.abs(u.tilePos.x - F.x),Math.abs(u.tilePos.y - F.y)) * 1.6 + 3)
      {
         var q = cbDescend(F,u.tilePos.x,u.tilePos.y,7);
         cbGo(B,u,q.x,q.y);
         return undefined;
      }
   }
   var d = distance(u.posX,u.posY,e.posX,e.posY);
   var r = u.stats.weaponRange * cbLv[B.how].near;
   var k = d > r ? r / d : 1;
   var x = Math.ceil((e.posX + (u.posX - e.posX) * k) / 96);
   var y = Math.ceil((e.posY + (u.posY - e.posY) * k) / 96);
   var i = 0;
   while(i < 14)
   {
      var tx = x + cbRing[i].x;
      var ty = y + cbRing[i].y;
      var t = L.arena.tiles[tx][ty];
      if(tx >= 1 && ty >= 1 && tx <= L.arena.cols && ty <= L.arena.rows && (!t || t == u))
      {
         cbGo(B,u,tx,ty);
         return undefined;
      }
      i++;
   }
   cbHit(B,u,e);
}
// what is worth hitting: value against the guns that cover it
function cbPick(L, B, P, V, us, kind)
{
   var c = cbCentre(us);
   var best = false;
   var bs = -999999;
   var i = 0;
   var fly = cbAllFly(us);
   while(i < V.marks.length)
   {
      var e = V.marks[i];
      var k = e.type.substr(0,2);
      var v = 0;
      if(e.ccId == B.no || !fly && !cbFoot(B,e)){ v = 0; }
      else if(kind == "raid" || kind == "drop"){ v = e.stats.miner ? e.ccHeld ? 90 : 60 : k == "BL" ? 30 : k == "BB" ? 22 : 0; }
      else
      {
         v = e.stats.miner ? 26 : k == "BA" ? 34 : k == "BB" ? 26 : k == "BD" ? 16 : k == "BE" ? 28 : k == "BC" ? 24 : k == "BG" ? 24 : k == "BL" ? 30 : k == "BF" ? 20 : k == "BH" ? 24 : 8;
      }
      if(v)
      {
         var g = cbNear(V.foes,e.posX,e.posY,kind == "raid" ? 480 : 640);
         var need = cbStrength(g,us);
         var have = cbStrength(us,g);
         var odds = need ? have / need : 9;
         v += min(12,odds * 5);
         if(kind == "raid" && odds < (B.low ? cbDare.odds : 1.6)){ v = -9999; }
         if(odds < 1){ v -= (1 - odds) * 60; }
         if(k == "BA" && (odds > 1.7 || B.rich)){ v += 60; }
         v -= distance(c.x,c.y,e.posX,e.posY) / 160;
         v += ccRnd(6);
         if(v > bs)
         {
            bs = v;
            best = e;
            B.odds = odds;
         }
      }
      i++;
   }
   // nothing soft in sight: the fighters themselves, weakest corner first
   i = 0;
   while(!V.marks.length && kind != "raid" && i < V.foes.length)
   {
      e = V.foes[i];
      if(e.ccId == B.no || !fly && !cbFoot(B,e))
      {
         i++;
         continue;
      }
      g = cbNear(V.foes,e.posX,e.posY,640);
      need = cbStrength(g,us);
      odds = need ? cbStrength(us,g) / need : 9;
      v = min(20,odds * 6) - distance(c.x,c.y,e.posX,e.posY) / 100 + ccRnd(4);
      if(v > bs)
      {
         bs = v;
         best = e;
         B.odds = odds;
      }
      i++;
   }
   return best;
}
// a point to fly over on the way, so the group stays clear of whatever can shoot it down
function cbVia(L, V, c, e)
{
   var guns = new Array();
   var i = 0;
   while(i < V.foes.length)
   {
      if(V.foes[i].stats.weapon && V.foes[i].stats.weapon != "laser"){ guns.push(V.foes[i]); }
      i++;
   }
   var best = {x:c.tx,y:c.ty};
   var bs = cbRisk(guns,c.x,c.y,e.posX,e.posY);
   var gx = 0;
   while(gx < 5)
   {
      var gy = 0;
      while(gy < 5)
      {
         var x = 1 + Math.round(gx * (L.arena.cols - 1) / 4);
         var y = 2 + Math.round(gy * (L.arena.rows - 2) / 4);
         var px = (x - 0.5) * 96;
         var py = (y - 0.5) * 96;
         var s = cbRisk(guns,c.x,c.y,px,py) + cbRisk(guns,px,py,e.posX,e.posY);
         if(s < bs)
         {
            bs = s;
            best.x = x;
            best.y = y;
         }
         gy++;
      }
      gx++;
   }
   return best;
}
// length of a straight flight, with every tile inside a gun's reach counted many times over
function cbRisk(guns, x0, y0, x1, y1)
{
   var d = distance(x0,y0,x1,y1);
   var n = Math.ceil(d / 96);
   var s = n;
   var i = 0;
   while(i <= n)
   {
      var x = x0 + (x1 - x0) * i / max(1,n);
      var y = y0 + (y1 - y0) * i / max(1,n);
      var j = 0;
      while(j < guns.length)
      {
         var dx = guns[j].posX - x;
         var dy = guns[j].posY - y;
         if(dx * dx + dy * dy < 122500){ s += 6 * cbDps(guns[j]); }
         j++;
      }
      i++;
   }
   return s;
}
// can this be reached on foot from home?
function cbFoot(B, e)
{
   var d = B.dh.d;
   if(e.isUnit){ return e.stats.flying || d[e.tilePos.x][e.tilePos.y] ? true : false; }
   return d[Math.ceil(e.stats.dockX / 96)][Math.ceil(e.stats.dockY / 96)] ? true : false;
}
function cbLaunch(L, B, P, V, guns)
{
   var t = L.count;
   // a few fast units to hunt miners
   B.low = ccSkOn && P.odds && cbDare.n && cbSum(V.pool) < cbDare.less * cbSum(V.foes);
   if(P.raid && t > (B.low ? 2800 : P.raid) && t > B.raidT && cbGroups(B,"raid") < 1)
   {
      var r = new Array();
      var i = 0;
      while(i < V.pool.length && r.length < (B.low ? cbDare.n : 3))
      {
         if(V.pool[i].type.substr(0,2) == "UE" || B.low && V.pool[i].type.substr(0,2) == "UC"){ r.push(V.pool[i]); }
         i++;
      }
      if(r.length >= 2)
      {
         cbStartGroup(L,B,V,"raid",r);
         B.raidT = t + (B.low ? cbDare.gap : 1700) + ccRnd(900);
         return undefined;
      }
   }
   // more money than it can spend: time to finish it, with a second army and nobody left behind
   B.rich = ccSkOn && ccCash(L,B.s) > 9000;
   var soon = t < P.wave0;
   if(soon && !(P.early && t > P.early) || cbGroups(B,"main") > (B.rich ? 1 : 0)){ return undefined; }
   var need = P.wave + min(P.grow * B.waves,9000);
   var val = cbSum(V.pool);
   var go = t > B.last + P.waveGap && (val >= need || t > B.last + P.waveGap * 3 && val > need * 0.6);
   if(P.odds)
   {
      // look before leaping: a good chance now is worth more than a big army later
      B.odds = 0;
      var e = val > (soon ? 2600 : 2200) ? cbPick(L,B,P,V,V.pool,"main") : false;
      var shut = false;
      if(e && !cbAllFly(V.pool))
      {
         var w = cbRoad(L,B,guns,e);
         if(w.length)
         {
            B.odds = min(B.odds,cbStrength(V.pool,w) / cbStrength(w,V.pool));
            shut = B.odds < 0.9;
         }
      }
      if(shut){ B.shutT = t; }
      if(e){ go = B.odds > P.odds * 1.6 && t > B.last + 500 || go && B.odds > P.odds || val > 13500 && !shut; }
   }
   if(B.rich && val > 3500 && !shut){ go = true; }
   // machines mend at home, so an army that is still hurt waits for that, unless there is no time to lose
   if(go && ccSkOn && t < B.last + P.waveGap * 4 && !B.rich && cbHurt(V.pool) > 0.2){ go = false; }
   // before the first big attack only an open goal counts
   if(soon){ go = B.odds > P.odds * 2.6; }
   if(!go){ return undefined; }
   // some of the slow foot soldiers stay behind as a garrison
   var l = new Array();
   var keep = B.rich ? 0 : val * P.keep;
   i = 0;
   while(i < V.pool.length)
   {
      var u = V.pool[i];
      if(u.type.substr(0,2) == "UA" && keep > 0){ keep -= cbWorth(u); }
      else { l.push(u); }
      i++;
   }
   if(l.length < 3){ return undefined; }
   cbStartGroup(L,B,V,"main",l);
   // so many more than all they are known to have: this one goes for the end and does not turn back
   if(ccSkOn && P.odds && val > 9000 && val > cbSum(V.foes) * 2){ B.g[B.g.length - 1].sure = true; }
   B.waves++;
   B.last = t;
}
// how much of the health of these machines is missing, 0 to 1
function cbHurt(l)
{
   var h = 0;
   var m = 0;
   var i = l.length - 1;
   while(i >= 0)
   {
      if(l[i].stats.repairable && l[i].stats.mechanical)
      {
         h += l[i].health;
         m += l[i].stats.maxHealth;
      }
      i--;
   }
   return m ? 1 - h / m : 0;
}
function cbGroups(B, k)
{
   var n = 0;
   var i = 0;
   while(i < B.g.length)
   {
      if(B.g[i].k == k){ n++; }
      i++;
   }
   return n;
}
function cbStartGroup(L, B, V, k, us)
{
   var G = {id:B.gn,k:k,st:"plan",t:L.count,x:B.fx,y:B.fy,mk:0,n:us.length,f:false,wx:B.fx,wy:B.fy,t0:L.count};
   B.gn++;
   var i = 0;
   while(i < us.length)
   {
      us[i].ccG = G.id;
      i++;
   }
   B.g.push(G);
}
function cbAllFly(us)
{
   var i = 0;
   while(i < us.length)
   {
      if(!us[i].stats.flying){ return false; }
      i++;
   }
   return true;
}
function cbState(G, L, s)
{
   G.st = s;
   G.t = L.count;
}
// turrets do not come after anybody, so there is no hurry to fight them before there is enough for it
function cbUphill(us, near)
{
   var i = near.length - 1;
   while(i >= 0 && !near[i].isBuilding){ i--; }
   return i >= 0 && !cbAllFly(us) && cbStrength(us,near) < cbStrength(near,us);
}
function cbGroup(L, B, P, V, G, us)
{
   if(G.k == "site" || G.k == "drop")
   {
      if(G.k == "site"){ cbEscort(L,B,P,V,G,us); }
      else { cbDropRun(L,B,P,V,G,us); }
      return undefined;
   }
   var c = cbCentre(us);
   var near = cbNear(V.foes,c.x,c.y,G.st == "fight" ? 780 : 580);
   var mark = G.mk ? ccSoftAt(L,B.s,G.mk) : false;
   if(!mark.active){ mark = false; }
   var dt = L.count - G.t;
   var i;
   if(G.st == "plan")
   {
      B.no = G.no;
      var e = cbPick(L,B,P,V,us,G.bold ? "drop" : G.k);
      B.no = 0;
      if(e)
      {
         G.mk = e.ccId;
         G.x = e.isBuilding ? Math.ceil(e.stats.dockX / 96) : e.tilePos.x;
         G.y = e.isBuilding ? Math.ceil(e.stats.dockY / 96) : e.tilePos.y;
      }
      else
      {
         // nothing found yet: go and look around the enemy base
         G.mk = 0;
         G.x = B.ex;
         G.y = B.ey;
         var o = B.lost ? cbUnseen(L,B,us[0]) : false;
         if(o)
         {
            G.x = o.x;
            G.y = o.y;
         }
         if(G.k == "raid")
         {
            o = cbFoeOre(L,B);
            if(o)
            {
               G.x = o.x;
               G.y = o.y;
            }
         }
      }
      if(e && cbAllFly(us))
      {
         // aircraft need no route on the ground, only a way round the guns
         var via = cbVia(L,V,c,e);
         G.wx = via.x;
         G.wy = via.y;
         G.air = true;
         cbState(G,L,"fly");
         return undefined;
      }
      if(!B.job)
      {
         G.f = cbFieldNew(L,G.x,G.y);
         B.job = G.f;
         cbState(G,L,"route");
      }
      return undefined;
   }
   if(G.st == "fly")
   {
      var here = 0;
      i = 0;
      while(i < us.length)
      {
         if(Math.abs(us[i].tilePos.x - G.wx) <= 2 && Math.abs(us[i].tilePos.y - G.wy) <= 2){ here++; }
         i++;
      }
      if(!mark){ cbState(G,L,"plan"); }
      else if(here >= us.length * 0.7 || dt > 500){ cbState(G,L,"fight"); }
      else if(dt % 40 < P.mil){ cbPost(L,B,us,G.wx,G.wy,1); }
      return undefined;
   }
   if(G.st == "route")
   {
      if(G.f.done)
      {
         G.wx = c.tx;
         G.wy = c.ty;
         cbStep(L,B,V,G,us,c);
         cbState(G,L,"march");
      }
      else if(!B.job){ cbState(G,L,"plan"); }
      return undefined;
   }
   var tight = 0;
   i = 0;
   while(i < us.length)
   {
      if(distance(us[i].posX,us[i].posY,c.x,c.y) < 440){ tight++; }
      i++;
   }
   var close = tight >= us.length * 0.7;
   if(G.st == "march")
   {
      if(P.hold && !G.bold && !G.sure && cbUphill(us,near))
      {
         cbState(G,L,"back");
         return undefined;
      }
      if(near.length)
      {
         // contact: a loose column pulls together first, a tight one goes straight in
         cbState(G,L,close || !P.aim ? "fight" : "pull");
         G.wx = c.tx;
         G.wy = c.ty;
      }
      else
      {
         var ok = 0;
         i = 0;
         while(i < us.length)
         {
            if(Math.abs(us[i].tilePos.x - G.wx) <= 3 && Math.abs(us[i].tilePos.y - G.wy) <= 3){ ok++; }
            i++;
         }
         if(mark && close && distance(mark.posX,mark.posY,c.x,c.y) < 430)
         {
            cbState(G,L,"fight");
         }
         else if(ok >= us.length * (G.last ? 0.85 : 0.7) || dt > (G.last ? 420 : 330))
         {
            var left = G.f.d[G.wx][G.wy];
            if(!left || left <= 3)
            {
               // arrived: pick something new here
               cbState(G,L,mark ? "fight" : "plan");
               G.look = G.look ? G.look + 1 : 1;
               if(G.look > 4){ cbState(G,L,"back"); }
            }
            else
            {
               cbStep(L,B,V,G,us,c);
               cbState(G,L,"march");
            }
         }
         else if(dt % 40 < P.mil){ cbPost(L,B,us,G.wx,G.wy,2); }
         return undefined;
      }
   }
   if(G.st == "pull")
   {
      if(close || dt > 200 || !near.length){ cbState(G,L,near.length ? "fight" : "march"); }
      else
      {
         if(dt % 40 < P.mil){ cbPost(L,B,us,G.wx,G.wy,2); }
         return undefined;
      }
   }
   if(G.st == "fight")
   {
      // nobody hurt for a good while means nobody can reach: try something else
      var hp = mark ? mark.health : 0;
      i = 0;
      while(i < near.length)
      {
         hp += near[i].health;
         i++;
      }
      if(hp != G.hp)
      {
         G.hp = hp;
         G.ht = L.count;
      }
      else if(L.count - G.ht > 500)
      {
         G.ht = L.count;
         G.no = G.mk;
         cbState(G,L,"plan");
         return undefined;
      }
      // a long fight that does not even scratch what it is about: something is in the way, so go for something else
      if(ccSkOn && mark && !(G.fk == mark.ccId))
      {
         G.fk = mark.ccId;
         G.fh = mark.health;
         G.ft = L.count;
      }
      else if(ccSkOn && mark && L.count - G.ft > 1100)
      {
         G.fk = 0;
         if(mark.health > G.fh * 0.8)
         {
            G.no = G.mk;
            cbState(G,L,"plan");
            return undefined;
         }
      }
      var mine = cbStrength(us,near);
      var his = cbStrength(near,us);
      if(P.back && !B.brave && !G.sure && !G.bold && his > 0 && mine < his * (ccSkOn ? P.back * cbSoon : P.back) && !(mark.stats.isHQ && mark.health < 900))
      {
         cbState(G,L,"back");
         return undefined;
      }
      if(!near.length && !mark)
      {
         // finished here: anything else close by?
         var m = cbPick(L,B,P,V,us,G.k);
         if(m && distance(c.x,c.y,m.posX,m.posY) < 1100)
         {
            G.mk = m.ccId;
            mark = m;
         }
         else
         {
            cbState(G,L,cbSum(us) > 1500 ? "plan" : "back");
            return undefined;
         }
      }
      // aircraft go for the target and nothing else; everyone shoots at whatever is in range anyway
      cbEngage(L,B,P,us,G.air && mark ? new Array() : near,mark,G.f);
      return undefined;
   }
   if(G.st == "back")
   {
      if(Math.abs(c.tx - B.fx) <= 4 && Math.abs(c.ty - B.fy) <= 4 || dt > 1500)
      {
         i = 0;
         while(i < us.length)
         {
            us[i].ccG = 0;
            i++;
         }
         return undefined;
      }
      if(dt % 80 < P.mil)
      {
         // home the way they came, a few tiles at a time
         i = 0;
         while(i < us.length)
         {
            var p = cbDescend(B.dh,us[i].tilePos.x,us[i].tilePos.y,8);
            if(B.dh.d[p.x][p.y] < 7 || us[i].stats.flying)
            {
               p.x = B.fx + ccRnd(3) - 1;
               p.y = B.fy + ccRnd(3) - 1;
            }
            cbGo(B,us[i],p.x,p.y);
            i++;
         }
      }
   }
}
// next stop on the way: up to six tiles on, stopping short of guns already seen so everyone goes in together
function cbStep(L, B, V, G, us, c)
{
   var p = {x:G.wx,y:G.wy};
   if(!G.f.d[p.x][p.y])
   {
      p.x = c.tx;
      p.y = c.ty;
   }
   var was = G.last;
   G.last = false;
   var n = 0;
   while(n < 6)
   {
      var q = cbDescend(G.f,p.x,p.y,1);
      if(q.x == p.x && q.y == p.y){ break; }
      if(!was && n > 0 && cbNear(V.foes,(q.x - 0.5) * 96,(q.y - 0.5) * 96,560).length)
      {
         G.last = true;
         break;
      }
      p = q;
      n++;
   }
   G.wx = p.x;
   G.wy = p.y;
   cbPost(L,B,us,p.x,p.y,1);
}
function cbFoeOre(L, B)
{
   var l = L.arena.baitList;
   var best = false;
   var bs = 9999;
   var i = 0;
   while(i < l.length)
   {
      var d = B.df.d[l[i].x][l[i].y];
      if(d && d + ccRnd(4) < bs)
      {
         bs = d;
         best = l[i];
      }
      i++;
   }
   return best;
}
// ---- strike fighters: hit what is worth it and badly covered, together ----
function cbWing(L, B, P)
{
   var V = cbLook(L,B);
   var ready = new Array();
   var i = 0;
   while(i < V.wing.length)
   {
      var u = V.wing[i];
      if(!u.target && u.weaponPayload >= u.stats.maxWeaponPayload && u.stats.home.active){ ready.push(u); }
      i++;
   }
   if(ready.length && ready.length >= min(V.wing.length,B.lv > 1 ? 4 : 2) && !(B.m && L.count < (B.wT ? B.wT : 0) + B.m.a))
   {
      var st = ready[0].stats;
      var dmg = ready.length * st.maxWeaponPayload * 25;
      var best = false;
      var bs = 300;
      // with money to burn, losing a fighter matters less, and they never sit idle for long
      var care = B.care ? B.care : 1;
      if(B.care && L.count > (B.wT ? B.wT : 0) + 1200){ bs = -99999; }
      var all = V.marks.concat(V.foes);
      var guns = P.hold ? cbGuns(L,B) : new Array();
      var from = cbCentre(ready);
      i = 0;
      while(i < all.length)
      {
         var e = all[i];
         if(i >= V.marks.length && (e.isBuilding || e.stats.flying || e.nav.path.length > 1 || e.nav.npath))
         {
            i++;
            continue;
         }
         var k = e.type.substr(0,2);
         var g = cbNear(V.foes,e.posX,e.posY,520);
         var aa = 0;
         var j = 0;
         while(j < g.length)
         {
            if(g[j].stats.weapon != "laser"){ aa += cbDps(g[j]); }
            j++;
         }
         var frac = min(1,dmg / e.health);
         var v = e.stats.cost * (0.4 * frac + (frac >= 1 ? 0.8 : 0));
         if(e.stats.miner){ v *= 1.6; }
         if(k == "BB"){ v *= 1.7; }
         if(k == "BA"){ v = frac >= 1 ? 90000 : 1500 * frac; }
         // the turrets under the way there and back
         j = guns.length - 1;
         while(j >= 0)
         {
            if(cbOver(guns[j],from.x,from.y,e.posX,e.posY) < 320){ aa += 4; }
            j--;
         }
         v -= min(ready.length,aa * 45 / st.maxHealth) * (st.cost + 100) * care;
         if(v > bs)
         {
            bs = v;
            best = e;
         }
         i++;
      }
      if(best)
      {
         B.wT = L.count;
         i = 0;
         while(i < ready.length)
         {
            cbHit(B,ready[i],best);
            i++;
         }
      }
   }
   cbStrikeThink(L,B,P,V);
}
// how close a straight flight passes by something
function cbOver(o, x0, y0, x1, y1)
{
   var dx = x1 - x0;
   var dy = y1 - y0;
   var q = dx * dx + dy * dy;
   var k = q ? ((o.posX - x0) * dx + (o.posY - y0) * dy) / q : 0;
   k = limit(k,0,1);
   return distance(o.posX,o.posY,x0 + dx * k,y0 + dy * k);
}
function cbStrikeThink(L, B, P, V)
{
   var y = B.yard;
   if(!y || y.u.substr(0,2) != "UK" || !y.uDone){ return undefined; }
   var best = cbCluster(V);
   if(best)
   {
      ccOrder(L,B.s,"strike",{x:best.posX,y:best.posY});
      B.strikeT = L.count;
   }
}
// the enemy building with the most worth round it
function cbCluster(V)
{
   var best = false;
   var bs = 0;
   var i = 0;
   while(i < V.marks.length)
   {
      var e = V.marks[i];
      if(e.isBuilding)
      {
         var v = 0;
         var j = 0;
         var all = [V.marks,V.foes];
         while(j < 2)
         {
            var l = all[j];
            var q = 0;
            while(q < l.length)
            {
               if(!(j == 1 && l[q].isBuilding))
               {
                  var d = distance(e.posX,e.posY,l[q].posX,l[q].posY);
                  if(d < 400)
                  {
                     var h = (1 - d / 400) * 1000;
                     v += l[q].stats.cost * (h >= l[q].health ? 1 : 0.5 * h / l[q].health);
                  }
               }
               q++;
            }
            j++;
         }
         if(v > bs)
         {
            bs = v;
            best = e;
         }
      }
      i++;
   }
   return bs > 1500 ? best : false;
}
