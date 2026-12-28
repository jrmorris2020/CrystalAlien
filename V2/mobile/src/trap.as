// ---- the bear trap, in a skirmish only ----
// A Scout sets it beside crystals: it has to stand still there for three seconds. The first enemy vehicle that drives onto that one
// tile is held for ten seconds, unhurt; it can still shoot. It takes a guess where the enemy will drive, and when: it is live
// fifteen seconds after it was set and gone thirty seconds later. It can be answered: an
// enemy Scout close by uncovers it, soldiers then shoot it, and an engineer next to the vehicle sets it free at once.
// all in turns, 23 a second. lay: what the Scout needs; arm: from then until the trap is live; life: from then until it falls apart;
// hold: how long the vehicle is held; most: traps of one side; look: tiles at which a Scout finds it
ccTrap = {lay:69,arm:345,hold:230,life:1035,most:2,health:100,look:2.5};
// drives by itself, but not a Scout: it is the one that finds traps
function ccWheels(u)
{
   var k = u.type.substr(0,2);
   return !u.stats.flying && !u.stats.pickup && k != "UA" && k != "UB" && k != "UC" && k != "US";
}
function ccTrapFits(L, side, x, y)
{
   var a = L.arena;
   var i = L.ccTraps.length - 1;
   if(a.tiles[x][y] === true || a.tiles[x][y].isBuilding){ return false; }
   while(i > -1)
   {
      if(L.ccTraps[i].s == side && L.ccTraps[i].x == x && L.ccTraps[i].y == y){ return false; }
      i--;
   }
   i = -1;
   while(i < 2)
   {
      if(a.baits[x + i][y - 1] || a.baits[x + i][y] || a.baits[x + i][y + 1]){ return true; }
      i++;
   }
   return false;
}
// no further than the tile it is driving to
function ccHalt(n)
{
   delete n.npath;
   if(!n.progress){ n.path = new Array(); }
   else if(n.path.length > 2){ n.path.splice(2,n.path.length - 2); }
}
// the order: the Scout stops where it is and begins
function ccTrapOrder(L, u, me)
{
   var n = u.nav;
   ccHalt(n);
   u.target = false;
   u.ccLay = 1;
   if(me){ u.ordered = true; }
}
function ccTraps(L)
{
   var i = 0;
   var j;
   var u;
   var t;
   while(i < L.units.length)
   {
      u = L.units[i];
      i++;
      if(u.ccLay && u.active){ ccTrapLay(L,u); }
   }
   i = L.ccTraps.length - 1;
   while(i > -1)
   {
      t = L.ccTraps[i];
      if(L.count - t.t > ccTrap.life || L.arena.tiles[t.x][t.y].isBuilding || !t.active){ ccTrapOff(L,i); }
      else if((L.count + i) % 6 == 0){ ccTrapWatch(L,t); }
      i--;
   }
   i = L.ccCaught.length - 1;
   while(i > -1)
   {
      u = L.ccCaught[i];
      if(!u.active || !u.ccHeld){ L.ccCaught.splice(i,1); }
      else if(L.count >= u.ccHeld){ ccTrapFree(L,u); }
      else if((L.count + i) % 4 == 0)
      {
         j = L.units.length - 1;
         while(j > -1)
         {
            var e = L.units[j];
            j--;
            if(e.active && e.team == u.team && e.stats.repair && !(e.posX < 0) && Math.abs(e.tilePos.x - u.tilePos.x) < 2 && Math.abs(e.tilePos.y - u.tilePos.y) < 2)
            {
               ccTrapFree(L,u);
               u.makeNoise("INT_repair");
               u.hilite = true;
               // it walks on only if there is something to mend
               if(e.target == u && !(u.health < u.stats.maxHealth))
               {
                  e.target = false;
                  ccHalt(e.nav);
               }
               j = -1;
            }
         }
      }
      i--;
   }
}
function ccTrapLay(L, u)
{
   var n = u.nav;
   var me = u.team == L.parent.team && !L.ccB[u.team];
   if(n.npath || n.progress || n.path.length > 1)
   {
      u.ccLay = 1;
      return undefined;
   }
   if(!ccTrapFits(L,u.team,u.tilePos.x,u.tilePos.y))
   {
      u.ccLay = 0;
      if(me)
      {
         L.parent.sfx.play("INT_invalid");
         L.parent.hud.showMessage(dialogue("int_cc_trap_no"));
      }
      return undefined;
   }
   u.ccLay++;
   if(u.ccLay % 12 < 3){ u.hilite = true; }
   if(u.ccLay <= ccTrap.lay){ return undefined; }
   u.ccLay = 0;
   // a third one takes the place of the oldest
   var c = 0;
   var old = -1;
   var i = L.ccTraps.length - 1;
   while(i > -1)
   {
      if(L.ccTraps[i].s == u.team)
      {
         c++;
         old = i;
      }
      i--;
   }
   if(c >= ccTrap.most){ ccTrapOff(L,old); }
   var t = {s:u.team,team:u.team,x:u.tilePos.x,y:u.tilePos.y,t:L.count,health:ccTrap.health,seen:false,active:true,posX:(u.tilePos.x - 0.5) * 96,posY:(u.tilePos.y - 0.5) * 96,stats:{size:0,altitudeT2:0},parent:L,pain:ccTrapPain};
   L.ccTraps.push(t);
   ccTrapPic(L,t);
   if(me)
   {
      L.parent.sfx.play("INT_constructioncomplete_unit");
      // when it is live and when it is gone, the first three times
      if(CC.trs > 2){ return undefined; }
      CC.trs = CC.trs ? CC.trs + 1 : 1;
      ccSave();
      L.parent.hud.showMessage(dialogue("int_cc_trap_set").split("#").join(Math.round(ccTrap.arm / 23)).split("*").join(Math.round(ccTrap.life / 23)));
   }
}
// found by an enemy Scout close by, and then shot at by soldiers who have nothing better to do
function ccTrapWatch(L, t)
{
   var i = L.units.length - 1;
   while(i > -1)
   {
      var u = L.units[i];
      i--;
      if(u.active && u.team != t.s && !u.stats.pickup && !(u.posX < 0))
      {
         var k = u.type.substr(0,2);
         if(k == "US" && !t.seen && distance(u.posX,u.posY,t.posX,t.posY) < ccTrap.look * 96)
         {
            t.seen = true;
            if(u.team == L.parent.team && !L.ccB[u.team])
            {
               L.parent.sfx.play("INT_warning");
               L.parent.hud.showMessage(dialogue("int_cc_trap_seen"));
            }
         }
         if(k == "UA" && t.seen && t.active && !u.target && !u.weaponCharge && distance(u.posX,u.posY,t.posX,t.posY) < u.stats.weaponRange){ u.shoot(t); }
      }
   }
   ccTrapShow(L,t);
}
function ccTrapPain(w)
{
   this.health -= w.dmg;
   if(this.health <= 0 && this.active)
   {
      this.active = false;
      this.parent.explode(this.posX,this.posY,true);
   }
}
function ccTrapOff(L, i)
{
   L.ccTraps[i].active = false;
   L.ccTraps[i].MC.removeMovieClip();
   L.ccTraps.splice(i,1);
}
// a vehicle has arrived on a tile
function ccTrapStep(u)
{
   var L = u.parent;
   if(!ccWheels(u)){ return undefined; }
   var i = L.ccTraps.length - 1;
   while(i > -1)
   {
      var t = L.ccTraps[i];
      if(t.active && L.count - t.t >= ccTrap.arm && t.s != u.team && t.x == u.tilePos.x && t.y == u.tilePos.y)
      {
         ccTrapOff(L,i);
         u.ccHeld = L.count + ccTrap.hold;
         L.ccCaught.push(u);
         u.MC.attachMovie("cc_trap_shut","trap",60);
         // whoever set it sees what is in it
         ccStamp(L,t.s,t.x,t.y,1);
         var m = L.parent.team;
         if(!L.ccB[m])
         {
            var mine = t.s == m;
            L.ccAl = {x:u.posX,y:u.posY,t:L.count};
            L.parent.sfx.play(mine ? "INT_cursor_target" : "INT_warning");
            L.parent.hud.showMessage(dialogue(mine ? u.stats.miner ? "int_cc_trap_miner" : "int_cc_trap_hit" : u.stats.miner ? "int_cc_trapped_miner" : "int_cc_trapped"));
         }
         return undefined;
      }
      i--;
   }
}
// asked by the vehicle before it moves, looks for crystals or unloads
function ccHeld(u)
{
   return u.ccHeld > u.parent.count;
}
function ccTrapFree(L, u)
{
   u.ccHeld = 0;
   u.MC.trap.removeMovieClip();
   var i = L.ccCaught.length - 1;
   while(i > -1)
   {
      if(L.ccCaught[i] == u){ L.ccCaught.splice(i,1); }
      i--;
   }
}
// ---- what the player sees of it: his own, and those his Scouts have found ----
function ccTrapPic(L, t)
{
   var A = L.arena;
   if(!A.ccTrapMC){ A.ccTrapMC = A.MC.createEmptyMovieClip("traps",-2); }
   t.MC = A.ccTrapMC.attachMovie("cc_trap","t" + L.uniqid,L.uniqid++);
   t.MC._x = t.posX;
   t.MC._y = t.posY / 2;
   ccTrapShow(L,t);
}
function ccTrapShow(L, t)
{
   t.MC._visible = t.s == L.parent.team || t.seen || L.arena.shroud.all;
   // faint until it is live, and paler again in the last ten seconds
   var n = L.count - t.t;
   t.MC._alpha = n < ccTrap.arm ? 35 : n > ccTrap.life - 230 ? 60 : 100;
}
// the first three times a Scout is picked, a line says what it can do
function ccTrapHint(L, u)
{
   if(!ccSkOn || u.type.substr(0,2) != "US" || !u.selected || CC.trp > 2){ return undefined; }
   CC.trp = CC.trp ? CC.trp + 1 : 1;
   ccSave();
   L.parent.hud.showMessage(dialogue("int_cc_trap"));
}
// ---- the computer's traps ----
// where an enemy miner was seen at work: a crystal next to it, or the ground on its way
function cbTrapSpot(L, B, V, u)
{
   var best = false;
   var bs = -9999;
   var i = 0;
   while(i < V.marks.length)
   {
      var e = V.marks[i];
      i++;
      if(e.stats.miner && !cbBad(L,B,e.tilePos) && !cbNear(V.foes,e.posX,e.posY,420).length)
      {
         var k = 0;
         while(k < 9)
         {
            var x = e.tilePos.x + cbRing[k].x;
            var y = e.tilePos.y + cbRing[k].y;
            k++;
            if(L.arena.baits[x][y] && B.dh.d[x][y] && !L.arena.tiles[x][y] && ccTrapFits(L,B.s,x,y))
            {
               var s = - max(Math.abs(x - u.tilePos.x),Math.abs(y - u.tilePos.y)) + ccRnd(4);
               if(s > bs)
               {
                  bs = s;
                  best = {x:x,y:y};
               }
            }
         }
      }
   }
   return bs > -14 ? best : false;
}
// true while the Scout is busy with it
function cbTrapRun(L, B, V, u)
{
   if(u.ccLay){ return true; }
   var p = u.ccTr;
   if(p)
   {
      if(u.tilePos.x == p.x && u.tilePos.y == p.y && !u.nav.progress && !(u.nav.path.length > 1) && !u.nav.npath)
      {
         ccOrder(L,B.s,"deploy",{u:[],g:u.ccId});
         u.ccTr = false;
         u.ccWaitT = L.count + 10;
         return true;
      }
      if(L.count < p.t){ return true; }
      u.ccTr = false;
   }
   if(cbLv[B.how].eyes < 2 || L.count < (B.trT ? B.trT : 1800)){ return false; }
   p = cbTrapSpot(L,B,V,u);
   B.trT = L.count + (p ? 1100 + ccRnd(700) : 160);
   if(!p){ return false; }
   p.t = L.count + 420;
   u.ccTr = p;
   cbGo(B,u,p.x,p.y);
   return true;
}
// a vehicle of its own in a trap: an engineer that has nothing else to do goes and opens it
function cbTrapHelp(L, B)
{
   var i = L.ccCaught.length - 1;
   while(i > -1)
   {
      var u = L.ccCaught[i];
      i--;
      if(u.team == B.s && u.ccHeld && u.ccHelp != u.ccHeld)
      {
         var j = L.units.length - 1;
         while(j > -1)
         {
            var e = L.units[j];
            j--;
            if(e.active && e.team == B.s && e.stats.repair && !e.target && !(e.posX < 0) && !e.ccG && distance(e.posX,e.posY,u.posX,u.posY) < 900)
            {
               u.ccHelp = u.ccHeld;
               ccOrder(L,B.s,"use",{u:[e.ccId],g:u.ccId});
               j = -1;
            }
         }
      }
   }
}
