// ---- the second age: what the Technology Centre is for in a skirmish ----
// It is the big step of a match. It costs as much as two ClawTanks and keeps the yard busy for about a minute, in which no turret
// and no power plant can be built: that minute is the enemy's chance. Once it stands it opens jet troopers, Switch Fighters, drillers
// and the satellite (ccXNeed), lets a side have more troops (ccXMore), and doubles the speed at which machines mend at home.
// All of that lasts as long as it stands. A side that has had one builds the next for half the price in half the time.
// Machines of both sides mend themselves at home from the first minute, Technology Centre or not: whoever loses a fight and pulls
// back what is left has something to fight on with, close to home, where the winner has not. Not on the road: an army that healed
// between two fights made matches shorter and helped whoever was ahead already.
// time: turns of work at the yard's normal speed of 8, 23 turns a second; again: price and time of every further one;
// heal: part of its health a machine gets back every second, and with the Centre (more), after so many turns without a hit
// (quiet), at most so far from a building of its side that is no turret (home; a tile is 96)
ccTech = {time:11000,again:0.5,heal:0.02,more:0.04,quiet:184,home:480,quick:1.4};
function ccTechSetup(L)
{
   L.ccAge = {good:false,evil:false};
   L.construction.shortcuts.BG_good.constructionTime = ccTech.time;
   L.construction.shortcuts.BG_evil.constructionTime = ccTech.time;
}
function ccTechRun(L)
{
   if(L.count % 23 != 5){ return undefined; }
   var up = {good:ccTechOn(L,"good"),evil:ccTechOn(L,"evil")};
   var i = L.units.length - 1;
   while(i > -1)
   {
      var u = L.units[i];
      if(u.active && u.stats.repairable && u.stats.mechanical && u.health < u.stats.maxHealth && !(L.count - u.ccHurtT < ccTech.quiet) && ccTechHome(L,u)){ ccTechMend(u,up[u.team] ? ccTech.more : ccTech.heal); }
      i--;
   }
}
// does its own Technology Centre stand, with the lights on? The first one makes the next ones cheaper
function ccTechOn(L, side)
{
   if(!ccHas(L,side,"BG")){ return false; }
   if(!L.ccAge[side])
   {
      L.ccAge[side] = true;
      var st = L.construction.shortcuts["BG_" + side];
      st.cost = Math.round(st.cost * ccTech.again);
      st.constructionTime = Math.round(st.constructionTime * ccTech.again);
   }
   return !ccLowPower(L,side);
}
function ccTechHome(L, u)
{
   var i = L.buildings.length - 1;
   while(i > -1)
   {
      var b = L.buildings[i];
      if(b.active && b.team == u.team && !b.stats.weapon && distance(u.posX,u.posY,b.posX,b.posY) < ccTech.home){ return true; }
      i--;
   }
   return false;
}
// fighting machines drive faster there too (quick), so a beaten army gets away and the one at home is where it is needed first
function ccTechPace(u, inc)
{
   if(!ccSkOn || !(ccTech.quick > 1) || !u.stats.weapon || !u.stats.mechanical || u.stats.flying || !ccTechHome(u.parent,u)){ return inc; }
   return 100 / Math.round(100 / (inc * ccTech.quick));
}
function ccTechMend(u, part)
{
   var m = u.stats.maxHealth;
   u.health = min(m,u.health + m * part);
   u.healthPerc = Math.ceil(u.health / m * 100);
   if(u.healthPerc > 25 && u.MCsprite.unit.smoke){ u.MCsprite.unit.smoke.removeMovieClip(); }
}
