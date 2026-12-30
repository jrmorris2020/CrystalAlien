// ---- what beats what in a skirmish ----
// In the original every shot does the same damage to everything, so the bigger army always won. Here soldiers beat Reapers and
// ClawTanks, Reapers beat Trikes, Trikes beat soldiers, and the ClawTank is a goliath of the late game that only soldiers can
// bring down cheaply. Missions keep the original's even damage.
// ccArms: how much of its damage a type does to each kind of target; what is not listed is 1
ccArms = {
   UA:{light:0.8},
   UE:{foot:2.5,medium:0.7,heavy:0.5},
   UR:{foot:0.7,light:1.7},
   UF:{foot:0.5,medium:1.3,build:1.25,gun:1.25}
};
ccArmKind = {UA:"foot",UB:"foot",US:"light",UE:"light",UR:"medium",UF:"heavy",UD:"miner"};
// the soldier's anti-tank grenade: it takes the place of one shot, against Reapers and ClawTanks within the soldier's own range,
// and the next one is ready after so many turns. It flies like a rocket, so it can be dodged
ccNade = {dmg:60,every:160,at:{medium:true,heavy:true}};
function ccArmOf(o)
{
   if(o.isBuilding){ return o.stats.weapon ? "gun" : "build"; }
   var k = ccArmKind[o.type.substr(0,2)];
   return k ? k : "air";
}
function ccArmPart(k, kind)
{
   var a = ccArms[k];
   if(!a){ return 1; }
   a = a[kind];
   return a == undefined ? 1 : a;
}
// what a shot that lands does before the difficulty has its say
function ccArmDmg(o, w)
{
   if(!ccSkOn){ return w.dmg; }
   var k = w.shooter.type.substr(0,2);
   if(k == "UA" && w.type == "rocket"){ return ccNade.dmg; }
   return w.dmg * ccArmPart(k,ccArmOf(o));
}
// what a unit fires at this target now
function ccArmGun(u, t)
{
   if(!ccSkOn || u.type.substr(0,2) != "UA" || !ccNade.at[ccArmOf(t)] || u.parent.count < u.ccNadeT){ return u.stats.weapon; }
   u.ccNadeT = u.parent.count + ccNade.every;
   return "rocket";
}
// whom a person's unit shoots when nobody tells it: what it is good against comes first
function ccArmThreat(u, e)
{
   var n = e.stats.threat;
   if(!ccSkOn || n < 2 || u.isBuilding){ return n; }
   return max(1,n * ccArmFit(u.type.substr(0,2),ccArmOf(e)));
}
// how good a type is against a kind, the grenade included, 1 is even
function ccArmFit(k, kind)
{
   if(k == "UA" && ccNade.at[kind]){ return 1 + ccNade.dmg / 25 * 30 / ccNade.every; }
   return ccArmPart(k,kind);
}
// the same against a whole group: ccArmCount tells how its health is spread over the kinds
function ccArmCount(foes)
{
   var c = {foot:0,light:0,medium:0,heavy:0,miner:0,air:0,gun:0,build:0,all:0};
   var i = 0;
   while(i < foes.length)
   {
      c[ccArmOf(foes[i])] += foes[i].health;
      c.all += foes[i].health;
      i++;
   }
   return c;
}
ccArmAll = ["foot","light","medium","heavy","miner","gun","build"];
function ccArmMix(k, c)
{
   if(!c || !c.all || !ccArms[k]){ return 1; }
   var s = c.air;
   var i = 0;
   while(i < 7)
   {
      var q = ccArmAll[i++];
      if(c[q]){ s += c[q] * ccArmFit(k,q); }
   }
   return s / c.all;
}
