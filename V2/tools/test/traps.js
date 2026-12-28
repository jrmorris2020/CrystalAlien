// the rules of the bear trap, the soft fog and the pulse, one by one on map 1 with the commanders asleep: node traps.js [rules]
const {Sim}=require('./sim.js'),DIR=process.argv[2]||'/tmp/sim';
const mk=(seed=9)=>{const s=new Sim({level:41,team:'good',seed:3,dir:DIR,before:`ccNextSeed=${seed};ccSk.both=false;ccSk.map=0;ccSk.lv=0`});
 s.run('globalThis.G={};G.L=game.level;G.U=function(t,x,y,s){var u=new Unit(game.level,t,x,y,0,s);game.level.units.push(u);return u};G.O=ccOrder;G.cb=cbBrainRun;cbBrainRun=function(){};ccXCrates=function(){}');return s};
let A=0; // turns until a trap is live
const ok=(n,c,x='')=>console.log(c?'ok  ':'BAD ',n,x);
const G=()=>globalThis.G;
const free=(L,x,y)=>!L.arena.tiles[x][y]&&!L.units.some(u=>u.tilePos.x==x&&u.tilePos.y==y);
let s=mk(),L=s.level;A=s.run('ccTrap.arm');const baits=L.arena.baitList;
// a crystal with free ground all round, far from everything
const spot=(L,dx=3)=>L.arena.baitList.find(b=>{for(let i=-dx;i<=dx;i++)for(let j=-1;j<=1;j++)if(b.x+i<2||b.x+i>L.arena.cols-1||!free(L,b.x+i,b.y+j))return false;return true});
const b=spot(L);console.log('spot',b.x,b.y);
let sc=G().U('US_good',b.x,b.y,'good');G().O(L,'good','deploy',{u:[],g:sc.ccId});s.tick(66);ok('not yet after 66 turns',L.ccTraps.length===0);s.tick(8);ok('set after three seconds',L.ccTraps.length===1);
G().O(L,'good','move',{u:[sc.ccId],x:5*96,y:5*96});
if(A>150){const e=G().U('UD_evil',b.x-2,b.y,'evil');e.ccBox=false;G().O(L,'evil','move',{u:[e.ccId],x:(b.x-.5)*96,y:(b.y-.5)*96});let k=0;while((e.tilePos.x!==b.x||e.tilePos.y!==b.y)&&k++<140)s.tick(1);ok('not live yet: a miner drives over it',k<140&&!e.ccHeld&&L.ccTraps.length===1,'after '+k);e.destroy(true)}
while(L.count-L.ccTraps[0].t<A)s.tick(1);
let foe=G().U('UD_evil',b.x-3,b.y,'evil');foe.ccBox=false;
const go=(u,x,y,side='evil')=>G().O(L,side,'move',{u:[u.ccId],x:(x-.5)*96,y:(y-.5)*96});
go(foe,b.x,b.y);let n=0;while(!foe.ccHeld&&n++<600)s.tick(1);ok('miner caught',!!foe.ccHeld,'after '+n+' at '+foe.tilePos.x+','+foe.tilePos.y);
const h0=foe.health,p0=foe.posX;go(foe,b.x-3,b.y);s.tick(200);ok('stays although told to go',foe.posX===p0);ok('unhurt',foe.health===h0);ok('trap used up',L.ccTraps.length===0);s.tick(34);ok('free after ten seconds',!foe.ccHeld&&!L.ccCaught.length);n=0;while(foe.posX===p0&&n++<100)s.tick(1);ok('and carries out the order',foe.posX!==p0,'after '+n);
// engineer
let en;s=mk(10);L=s.level;const c=spot(L);sc=G().U('US_good',c.x,c.y,'good');G().O(L,'good','deploy',{u:[],g:sc.ccId});s.tick(75+A);sc.destroy(true);foe=G().U('UF_evil',c.x-3,c.y,'evil');en=G().U('UB_evil',c.x-3,c.y+1,'evil');go(foe,c.x,c.y);n=0;while(!foe.ccHeld&&n++<600)s.tick(1);ok('tank caught',!!foe.ccHeld);
G().O(L,'evil','use',{u:[en.ccId],g:foe.ccId});n=0;while(foe.ccHeld&&n++<300)s.tick(1);ok('engineer frees it',n<220,'after '+n);s.tick(150);ok('engineer still there',en.active,'at '+en.tilePos.x+','+en.tilePos.y+' target '+!!en.target);
// damaged one: freed and mended
sc=G().U('US_good',c.x,c.y,'good');if(!en.active)en=G().U('UB_evil',c.x-3,c.y+1,'evil');G().O(L,'good','deploy',{u:[],g:sc.ccId});s.tick(75+A);sc.destroy(true);go(foe,c.x-3,c.y);s.tick(200);foe.health=300;foe.healthPerc=48;go(foe,c.x,c.y);n=0;while(!foe.ccHeld&&n++<600)s.tick(1);const id=en.ccId;G().O(L,'evil','use',{u:[id],g:foe.ccId});n=0;while(en.active&&n++<400)s.tick(1);ok('damaged: freed, then mended and engineer used up',!foe.ccHeld&&foe.health===foe.stats.maxHealth,'after '+n+' hp '+foe.health);
// scout finds, soldier shoots; scouts and foot do not spring it
s=mk(11);L=s.level;const d=spot(L);sc=G().U('US_good',d.x,d.y,'good');G().O(L,'good','deploy',{u:[],g:sc.ccId});s.tick(75+A);sc.destroy(true);let t=L.ccTraps[0];let so=G().U('UA_evil',d.x-3,d.y,'evil');go(so,d.x,d.y);s.tick(200);ok('soldier walks over it',L.ccTraps.length===1&&!so.ccHeld);ok('not seen by a soldier',!t.seen);
let es=G().U('US_evil',d.x-3,d.y,'evil');go(es,d.x-1,d.y);s.tick(40);ok('scout finds it',t.seen);n=0;while(L.ccTraps.length&&n++<400)s.tick(1);ok('soldier shoots it',n<300,'after '+n);
// three traps, a wrong place, expiry
sc=G().U('US_good',d.x,d.y,'good');es.destroy(true);so.destroy(true);for(const q of[[0,0],[1,0],[-1,0]]){go(sc,d.x+q[0],d.y+q[1],'good');s.tick(60);G().O(L,'good','deploy',{u:[],g:sc.ccId});s.tick(90)}ok('two at most',L.ccTraps.length===2,L.ccTraps.map(q=>q.x).join());
const age=L.ccTraps[0].t;while(L.ccTraps.length&&L.count<age+s.run('ccTrap.life')+200)s.tick(1);ok('falls apart',L.ccTraps.length===0,'after '+(L.count-age));
let far;for(let x=2;x<L.arena.cols&&!far;x++)for(let y=2;y<L.arena.rows;y++){let near=false;for(let i=-2;i<3;i++)for(let j=-2;j<3;j++)if((L.arena.baits[x+i]||[])[y+j])near=true;if(!near&&free(L,x,y)){far=[x,y];break}}
sc=G().U('US_good',far[0],far[1],'good');G().O(L,'good','deploy',{u:[],g:sc.ccId});s.tick(100);ok('not away from crystals',L.ccTraps.length===0);
// fog
s=mk(12);L=s.level;foe=G().U('UF_evil',10,10,'evil');const me=G().U('UF_good',10,12,'good');s.tick(5);const spotF=o=>s.run('(function(o){return ccSpot(game.level,"good",o)})')(o);ok('sees next to it',spotF(foe));go(me,3,3,'good');G().O(L,'good','attack',{u:[me.ccId],g:foe.ccId});me.destroy(true);s.tick(1200);ok('still clear after 52 s',spotF(foe));s.tick(300);ok('hidden after 65 s',!spotF(foe));
let bb=s.run('(function(){var b=new Building(game.level,"BB_evil",11,11,"evil");game.level.buildings.push(b);return b})')();s.tick(100);ok('new building not known',!spotF(bb));let me2=G().U('UA_good',10,13,'good');s.tick(60);ok('known once seen',spotF(bb));me2.destroy(true);s.tick(1500);ok('still known in the dim',spotF(bb));bb.destroy(true);ok('believed in when gone',L.ccFog.good.gh.length===1);s.tick(50);ok('still',L.ccFog.good.gh.length===1);
let sat=s.run('(function(){var h=game.level.findBuilding("BA_good","good");for(var i=0;i<4;i++){game.level.buildings.push(new Building(game.level,"BB_good",3+i*2,20,"good"))}var b=new Building(game.level,"BH_good",15,20,"good");game.level.buildings.push(b);return b})')();s.tick(8);ok('pulse at once',!!L.ccFog.good.ring);s.tick(60);ok('pulse clears it up',L.ccFog.good.gh.length===0);ok('bubble for the tank',L.ccFog.good.bub.some(q=>Math.abs(q.x-foe.posX)<200));ok('tank still hidden',!spotF(foe));const nx=L.ccFog.good.next-L.count;let r=0,last=null;for(let i=0;i<4200;i++){s.tick(1);const g=L.ccFog.good.ring;if(g&&g!==last){last=g;r++}}ok('a pulse a minute',r===3,r);
