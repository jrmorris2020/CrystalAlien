// ---- skirmish extras: the expansion's machines for both sides, a scout, supply crates ----
// ccSkOn is on during a skirmish and off in every story mission, so the missions keep their numbers and their build menu.
// Both sides always get the same numbers; the four new types differ in looks and sound only.
ccSkOn = false;
// what a type is like in a skirmish, where that is not what the original says
ccXU = {
   // the scout: first unit on the field, fast and frail
   US:{max:2,threat:3,spread:4,maxHealth:75,size:24,vibrate:5,speed:10,weapon:"laser",maxWeaponCharge:30,weaponRange:200,cost:300,repairable:false,obstruct:false,carriable:true},
   // the Reaper and its twin: lasers instead of rockets and no passenger, so its job is soldiers
   UR:{max:5,threat:7,spread:3,maxHealth:500,size:70,vibrate:20,speed:5,weapon:"laser",maxWeaponCharge:8,weaponRange:250,cost:900,repairable:true,obstruct:true,carrier:false},
   // the Switch Fighter: cheaper, and it stays in the air while it fights
   UP:{max:2,cost:1200},
   // the ClawTank: a goliath of the late game. It needs a Technology Centre, and only soldiers bring it down cheaply (arms.as)
   UF:{max:3,maxHealth:1500,maxWeaponCharge:4,cost:2400},
   // soldiers: enough of them to stop an attack of machines
   UA:{max:7},
   // the Trike and the Explorer: worth their money now
   UE:{cost:450,speed:8},
   UC:{speed:6},
   // the fighter: cheaper, and it lives through its strike. Two at first, more with a Technology Centre (ccXMore)
   UG:{max:2,maxHealth:300,cost:1000},
   // the transport: quicker, tougher and cheaper, and a landing strip is all it needs (ccXNeed)
   UH:{speed:8,maxHealth:400,cost:800},
   // the engineer takes two places in it
   UB:{seats:2}
};
ccXB = {
   BL:{max:2,width:2,height:3,threat:1,isThreat:true,cost:3000,power:0,maxHealth:3000,refinery:true,revenue:100,revenueCount:300},
   // turrets: cheaper and tougher, so that a base can hold out while it rebuilds
   BD:{maxHealth:900,cost:1200},
   // the step into the second age (tech.as)
   BG:{cost:2500,maxHealth:1200},
   // more than one Radar Station: each further one makes the satellite's pulse a little more frequent (soft.as)
   BF:{max:3}
};
// where they come from, and what has to stand before they can be ordered
ccXHome = {US:"BC",UR:"BE",UP:"BF",UH:"BF"};
ccXNeed = {US:["BC"],UR:["BE"],BL:["BA","BE","BF","BG"],UF:["BE","BF","BG"],UP:["BF","BG"],UG:["BF"],UH:["BF"]};
// how many more of them a side may have once that building stands
ccXMore = {UG:["BG",2],UR:["BG",1],UA:["BG",3]};
// a driller earns by the crystals under its six tiles; this many at least. And it may not narrow a road: this many tiles of
// open ground across it, itself included
ccXOres = 2;
ccXRoad = 4;
// supply crates that come down in the middle of the map: how many lie there at most, turns between them, money in each
ccXCrate = {most:2,every:1840,cash:500};
function ccXUnit(s)
{
   var k = s.type.substr(0,2);
   var n = ccXU[k];
   for(var i in n){ s[i] = n[i]; }
   var h = ccXHome[k];
   if(ccBig)
   {
      // the first transport is there before any landing strip
      if(s.miner || k == "UH"){ s.home = ccHome(s.parent.parent,s.parent.team); }
   }
   if(h)
   {
      h = s.parent.parent.findBuilding(h + "_" + s.team,s.parent.team);
      if(h || !(ccBig && k == "UH")){ s.home = h; }
   }
   if(s.type == "UR_evil"){ s.altitude = 20; }
}
function ccXBuild(s)
{
   var k = s.type.substr(0,2);
   var n = ccXB[k];
   for(var i in n){ s[i] = n[i]; }
   if(ccBig)
   {
      n = ccBigB[k];
      for(var i in n){ s[i] = n[i]; }
   }
   if(k == "BL"){ s.children = ["UA_" + s.type.substr(3),"UB_" + s.type.substr(3)]; }
}
// ---- what a side may order: its own things, and those of a captured building ----
function ccXNeeds(k){ return ccBig && ccBigNeed[k] ? ccBigNeed[k] : ccXNeed[k]; }
function ccXMay(L, side, type)
{
   var n = ccXNeeds(type.substr(0,2));
   var i = 0;
   while(i < n.length)
   {
      if(!L.findBuilding(n[i] + type.substr(2),side)){ return false; }
      i++;
   }
   return true;
}
// the most of a type a side may have now
function ccXMost(L, side, type)
{
   var n = L.construction.shortcuts[type].max;
   var m = ccSkOn ? ccXMore[type.substr(0,2)] : false;
   return m && L.findBuilding(m[0] + type.substr(2),side) ? n + m[1] : n;
}
function ccXMenu(C)
{
   var L = C.parent;
   var t = L.parent.team;
   for(var k in ccXNeed)
   {
      C.shortcuts[k + "_good"].active = ccXMay(L,t,k + "_good");
      C.shortcuts[k + "_evil"].active = ccXMay(L,t,k + "_evil");
   }
   for(var k in ccXMore)
   {
      C.shortcuts[k + "_good"].ccUp = ccXMost(L,t,k + "_good") - C.shortcuts[k + "_good"].max;
      C.shortcuts[k + "_evil"].ccUp = ccXMost(L,t,k + "_evil") - C.shortcuts[k + "_evil"].max;
   }
   if(!ccBig){ return undefined; }
   for(var k in ccBigNeed)
   {
      C.shortcuts[k + "_good"].active = ccXMay(L,t,k + "_good");
      C.shortcuts[k + "_evil"].active = ccXMay(L,t,k + "_evil");
   }
}
// ---- places in a transport ----
function ccSeats(u){ return u.stats.seats ? u.stats.seats : 1; }
function ccAboard(t)
{
   var n = 0;
   var i = t.stats.contents.length - 1;
   while(i > -1)
   {
      n += ccSeats(t.stats.contents[i]);
      i--;
   }
   return n;
}
function ccFits(t, u){ return ccAboard(t) + ccSeats(u) <= t.stats.capacity; }
// a small bar to the right of our transport, dark grey and filled up with yellow from below; only while somebody is in it
function ccLoadBar(u, up)
{
   var n = u.friend ? ccAboard(u) : 0;
   if(n != u.ccLd)
   {
      u.ccLd = n;
      u.ccBar.removeMovieClip();
      u.ccBar = undefined;
      if(!n){ return undefined; }
      var m = u.MC.createEmptyMovieClip("seats",5);
      var h = Math.round(30 * min(1,n / u.stats.capacity));
      m.beginFill(0x333333,100);
      m.moveTo(0,0); m.lineTo(8,0); m.lineTo(8,34); m.lineTo(0,34); m.lineTo(0,0);
      m.endFill();
      m.beginFill(0xFFD800,100);
      m.moveTo(2,32 - h); m.lineTo(6,32 - h); m.lineTo(6,32); m.lineTo(2,32); m.lineTo(2,32 - h);
      m.endFill();
      m._x = u.stats.size2 + 24;
      u.ccBar = m;
   }
   if(n){ u.ccBar._y = Math.round(- up - 27); }
}
// ---- the driller ----
// the tiles a side has seen, or false when it sees everything, with the clear-skies cheat. A satellite uncovers no ground (soft.as)
function ccXSeen(L, side)
{
   var e = L.ccEye[side].seen;
   if(!e || !L.ccB[side] && L.parent.parent.cheatShroud){ return false; }
   return e;
}
// how many of the six tiles from x0,y0 on hold crystals; 0 where it cannot stand or where the side has not been yet
function ccXOre(L, side, x0, y0)
{
   var a = L.arena;
   var U = cfUsed(L);
   var e = ccXSeen(L,side);
   var n = 0;
   var i = x0;
   while(i < x0 + 2)
   {
      var j = y0;
      while(j < y0 + 3)
      {
         if(i < 1 || j < 1 || i > a.cols || j > a.rows || (a.tiles[i][j] || typeof U[i][j] == "object") && !(ccBig && U[i][j].isUnit && !U[i][j].ccHeld && U[i][j].team == side) || e && !e[i][j]){ return 0; }
         if(a.baits[i][j]){ n++; }
         j++;
      }
      i++;
   }
   return n;
}
// open tiles in a row through x,y, going by the rock alone: across for a road up and down, and the other way round
function ccXWide(a, x, y, dx, dy)
{
   var n = 1;
   var k = 1;
   while(k < ccXRoad && a.tiles[x + dx * k][y + dy * k] !== true && a.tiles[x + dx * k][y + dy * k] != undefined)
   {
      n++;
      k++;
   }
   k = 1;
   while(k < ccXRoad && a.tiles[x - dx * k][y - dy * k] !== true && a.tiles[x - dx * k][y - dy * k] != undefined)
   {
      n++;
      k++;
   }
   return n;
}
// would a driller there leave room to pass? Only its left column and upper two rows stand in the way
function ccXOpen(L, x0, y0)
{
   var a = L.arena;
   return ccXWide(a,x0,y0,1,0) >= ccXRoad && ccXWide(a,x0,y0 + 1,1,0) >= ccXRoad && ccXWide(a,x0,y0,0,1) >= ccXRoad;
}
// a full field of six brings what it did in the original, a smaller one its share. On some maps more than so many (dig in ccMaps)
// bring nothing more: where only one side has a place for a full field
function ccXPay(ore)
{
   var n = ccMaps[ccSk.map].dig;
   return Math.round(100 * (n ? min(ore,n) : ore) / 6);
}
function ccXRevenue(b)
{
   if(!ccSkOn){ return b.stats.revenue; }
   if(ccBig){ return ccDrill(b); }
   if(b.ccOre == undefined)
   {
      var a = b.parent.arena.baits;
      var s = b.stats;
      b.ccOre = 0;
      var i = 0;
      while(i < 6)
      {
         if(a[s.topLeftX + i % 2][s.topLeftY + Math.floor(i / 2)]){ b.ccOre++; }
         i++;
      }
   }
   return ccXPay(b.ccOre);
}
// ---- crates ----
// open ground about as far from one headquarters as from the other
function ccXMiddle(L, g, e)
{
   var a = L.arena;
   var tol = 2;
   var l = new Array();
   while(l.length < 12 && tol < 9)
   {
      l = new Array();
      var x = 2;
      while(x < a.cols)
      {
         var y = 2;
         while(y < a.rows)
         {
            var p = g.d[x][y];
            var q = e.d[x][y];
            if(p && q && Math.abs(p - q) <= tol && min(p,q) > 5 && !a.baits[x][y]){ l.push([x,y]); }
            y++;
         }
         x++;
      }
      tol++;
   }
   return l;
}
function ccXCrates(L)
{
   if(L.count < L.ccXT){ return undefined; }
   L.ccXT = L.count + ccXCrate.every;
   var n = 0;
   var i = L.units.length - 1;
   while(i > -1)
   {
      if(L.units[i].stats.pickup && L.units[i].active){ n++; }
      i--;
   }
   if(n < ccXCrate.most){ ccXDrop(L); }
}
function ccXDrop(L)
{
   var l = L.ccXM;
   var n = 0;
   while(n < 10 && l.length)
   {
      var p = l[ccRnd(l.length)];
      var ok = !L.arena.tiles[p[0]][p[1]];
      var i = L.units.length - 1;
      while(i > -1 && ok)
      {
         var u = L.units[i];
         if(u.active && Math.abs(u.tilePos.x - p[0]) < 3 && Math.abs(u.tilePos.y - p[1]) < 3){ ok = false; }
         i--;
      }
      if(ok)
      {
         L.units.push(new Unit(L,"UI_good",p[0],p[1],0,"good",0,"still",ccXCrate.cash));
         return undefined;
      }
      n++;
   }
}
// whoever steps on it gets the money
function ccXGift(u, n)
{
   var L = u.parent;
   ccPay(L,u.team,- n);
   if(ccTwo){ ccNote("gift",u.ccId); }
   else if(u.team == L.parent.team && !L.ccB[u.team])
   {
      if(!L.arena.onDisplay(u)){ L.parent.sfx.play("INT_collect"); }
   }
}
// ---- setting a match up ----
function ccXSetup(L, g, e)
{
   L.ccXM = ccXMiddle(L,g,e);
   L.ccXT = ccXCrate.every;
}
// ---- sounds: the new types borrow those of their own side, one for what they do and one for everything else ----
ccXSay = {US_good:["UA_good","UB_good"],US_evil:["UA_evil","UB_evil"],UR_good:["UE_good","UR_good"],UR_evil:["UA_evil","UF_evil"],BL_evil:["BL_good","BL_good"]};
function ccXSound(n)
{
   var a = ccSkOn ? ccXSay[n.substr(0,7)] : false;
   return a ? a[n.indexOf("_action") > 0 ? 0 : 1] + n.substr(7) : n;
}
