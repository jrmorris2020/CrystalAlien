// fog, towers, headquarters, build speed and pulses, one rule at a time with the commanders asleep: node rules.js [rules]
const {Sim}=require('./sim.js'),DIR=process.argv[2]||'/tmp/sim';let bad=0;
const mk=(map,seed=9)=>{const s=new Sim({level:41+map,team:'good',seed:3,dir:DIR,before:`ccNextSeed=${seed};ccSk.both=false;ccSk.map=${map};ccSk.lv=0`});
 s.run('globalThis.G={};G.L=game.level;G.U=function(t,x,y,s){var u=new Unit(game.level,t,x,y,0,s);game.level.units.push(u);return u};G.B=function(t,x,y,s){var b=new Building(game.level,t,x,y,s);game.level.buildings.push(b);return b};G.O=ccOrder;cbBrainRun=function(){};ccXCrates=function(){}');return s};
const ok=(n,c,x='')=>{if(!c)bad++;console.log(c?'ok  ':'BAD ',n,x)};
const fn=(s,f)=>(...a)=>s.run('('+f+')')(...a);
const open=(L,x,y,r=1)=>{for(let i=-r;i<=r;i++)for(let j=-r;j<=r;j++)if((L.arena.tiles[x+i]||[])[y+j]!==false||L.arena.baits[x+i][y+j])return false;return true};
const wipe=(s,L)=>{for(const u of L.units.slice())u.destroy(true);s.tick(2)};
{ // fog
 const s=mk(0),L=s.level;wipe(s,L);const shown=fn(s,'function(o){return ccShown(game.level,o)}'),spot=fn(s,'function(o){return ccSpot(game.level,"good",o)}'),clear=fn(s,'function(x,y){return ccClear(game.level,"good",x,y)}');
 let q;for(let x=5;x<L.arena.cols-3&&!q;x++)for(let y=4;y<L.arena.rows-3;y++)if(open(L,x,y,1)&&open(L,x-3,y,0)&&open(L,x+2,y,0)&&!clear(x,y)&&L.ccD.good.d[x][y]>9){q=[x,y];break}
 const [x,y]=q;const b=G.B('BB_evil',x,y,'evil');let e=G.U('US_good',x+2,y+1,'good');s.tick(50);ok('building seen',shown(b));e.destroy(true);s.tick(1300);ok('still shown after 57 s',shown(b));s.tick(120);ok('hidden in the dim',!shown(b));ok('the side still knows of it',spot(b));
 const m=G.U('UD_good',x-3,y,'good');m.ccBox=false;s.tick(30);let edge;for(let i=1;i<9;i++)if(!clear(x-3+i,y)&&clear(x-4+i,y)){edge=x-3+i;break}
 const f=G.U('UB_evil',edge,y,'evil');ok('enemy on the edge shows',!clear(edge,y)&&shown(f),edge-x+3+' tiles away');f.destroy(true);const f2=G.U('UB_evil',edge+2,y,'evil');ok('further in the dim it does not',!shown(f2));f2.destroy(true);m.destroy(true);b.destroy(true);s.tick(5);
}
{ // a shot out of ground never seen, by everything that shoots, at something that sees little
 const s=mk(0),L=s.level;wipe(s,L);const shown=fn(s,'function(o){return ccShown(game.level,o)}');let q;for(let x=5;x<L.arena.cols-4&&!q;x++)for(let y=4;y<L.arena.rows-4;y++)if(open(L,x,y,1)&&L.ccD.good.d[x][y]>9){q=[x,y];break}
 const [x,y]=q;const out=[];let hid=0,never=0,shots=0;s.run('G.F=[];G.fw=ccShot;ccShot=function(L,g,o){G.F.push([g,ccShown(L,g)]);G.fw(L,g,o);G.F[G.F.length-1].push(ccShown(L,g))}');
 for(const t of ['UA','UE','UF','UR','US'])for(const [dx,dy] of [[3,0],[3,1],[2,2],[-3,0],[0,3],[2,-2]]){if(L.arena.tiles[x+dx][y+dy]!==false)continue;const E=L.ccEye.good.seen,F=L.ccFog.good;for(const c of E)c&&c.fill(false);for(const c of F.at)c.fill(-99999);
  const v=G.U('UB_good',x,y,'good');for(const c of E)c&&c.fill(false);for(const c of F.at)c.fill(-99999);const g=G.U(t+'_evil',x+dx,y+dy,'evil');G.F.length=0;g.target=v;let n=0;while(!G.F.length&&n++<60){g.target=v;v.health=99;s.tick(1)}
  if(G.F.length){shots++;if(!G.F[0][1])never++;if(!G.F[0][2]||!shown(g))hid++}g.destroy(true);v.destroy(true);s.tick(2)}
 ok('whoever fires shows',shots>9&&!hid,shots+' shooters, '+never+' unseen until then, '+hid+' still hidden');
}
{ // map 5: crystals under troops, towers, headquarters
 const s=mk(4),L=s.level;wipe(s,L);const can=fn(s,'function(t,x,y){return ccCanPlace(game.level,"good",t+"_good",x,y)}'),mine=(x,y)=>L.ccD0.good.d[x][y]&&L.ccD0.good.d[x][y]<L.ccD0.evil.d[x][y]*.6;
 let n=0,wrong=0,plain=0;for(const o of L.arena.baitList.filter(o=>mine(o.x,o.y)&&!L.arena.tiles[o.x][o.y]&&!L.arena.tiles[o.x][o.y+1]).slice(0,40)){const a=G.U('UE_good',o.x,o.y,'good'),b=G.U('UE_good',o.x,o.y+1,'good');s.tick(1);n++;for(const t of ['BB','BD','BC','BA'])if(can(t,o.x,o.y))wrong++;a.destroy(true);b.destroy(true);s.tick(1)}
 ok('nothing goes on crystals under troops',n>20&&!wrong,n+' places');
 let q;for(let x=5;x<L.arena.cols-5&&!q;x++)for(let y=5;y<L.arena.rows-5;y++)if(open(L,x,y,2)&&open(L,x+1,y,1)&&mine(x,y)&&L.ccD0.good.d[x][y]>7){q=[x,y];break}
 const [x,y]=q;const a=G.U('UA_good',x,y,'good');s.tick(1);ok('on plain ground troops make room',can('BB',x,y));{const o=L.arena.baitList.find(o=>mine(o.x,o.y)&&!L.arena.tiles[o.x][o.y]);const c=G.U('UE_good',o.x,o.y,'good');s.tick(1);can('BB',x,y);c.setBlock(x,y);s.tick(1);ok('also for one who stood on crystals before',c.tilePos.x===x&&can('BB',x,y));c.destroy(true);s.tick(1)}ok('no tower out there',!can('BD',x,y));
 const T=G.B('BD_good',x,y,'good');s.tick(1);const at=[];for(let i=-3;i<=3;i++)for(let j=-3;j<=3;j++)if(can('BD',x+i,y+j))at.push(i+','+j);ok('a tower only touching another one',at.length>7&&at.every(p=>{const [i,j]=p.split(',').map(Number);return Math.abs(i)<=1&&Math.abs(j)<=2}),at.join(' '));T.destroy(true);
 const h=L.findBuilding('BA_good','good').stats;s.tick(1);let far=0,close=0;for(let i=1;i<=L.arena.cols;i++)for(let j=1;j<=L.arena.rows;j++)if(can('BD',i,j)){const gx=Math.max(h.topLeftX-i-1,i-h.topLeftX-h.width,0),gy=Math.max(h.topLeftY-j-2,j-h.topLeftY-h.height,0);Math.max(gx,gy)>1?far++:close++}ok('the first tower only at the headquarters',!far&&close>8,close+' places');
 // headquarters and fog
 G.B('BB_good',3,30,'good');for(const c of L.ccFog.good.at)c.fill(-99999);for(const c of L.ccEye.good.seen)c&&c.fill(true);const F=L.ccFog.good;const hx=x,hy=y;ok('no headquarters in the dim',!can('BA',hx,hy));
 for(let i=hx-1;i<=hx+2;i++)for(let j=hy-3;j<=hy+2;j++)F.at[i][j]=L.count;ok('allowed with one open tile all round',can('BA',hx,hy));const was=can('BA',hx,hy);F.at[hx-1][hy-3]=-99999;ok('one dim corner next to it is too much',was&&!can('BA',hx,hy));F.at[hx-1][hy-3]=L.count;L.ccEye.good.seen[hx+2][hy]=false;ok('black ground next to it too',!can('BA',hx,hy));
}
{ // build speed, both sidebars
 const turns=(plants,low,side)=>{const s=mk(0),L=s.level;wipe(s,L);const h=L.findBuilding('BA_'+side,side).stats;for(let i=0;i<plants;i++)G.B('BB_'+side,2+i*2,side=='good'?2:L.arena.rows-3,side);s.tick(3);L.cash=L.cashOppo=99999;const set=()=>{if(low){L.powerLow=true;L.powerLowOppo=true}};
  const type='BB_'+side;if(side==='good'){L.construction.ccDoBuild(L.construction.shortcuts[type]);let n=0;const it=L.construction.shortcuts[type];while(!(it.progress>=it.constructionTime)&&n++<600){set();s.run('game.level.construction.construct(game.level.construction.constructingBuilding)');L.count++}return n}
  const y=s.run('ccYardNew()');s.run('ccYardStart')(L,y,type);let n=0;while(!y.bDone&&n++<600){set();s.run('ccYardRun')(L,side,y);L.count++}return n+1};
 const T={};for(const sd of ['good','evil'])for(const p of [0,1,4,7])for(const low of [0,1])T[sd+p+(low?'low':'')]=turns(p,low,sd);
 for(const p of [0,1,4,7]){const want=800/(8*(1+.05*p));ok(p+' plants',Math.abs(T['good'+p]-want)<3&&Math.abs(T['evil'+p]-want)<3,`${T['good'+p]} ${T['evil'+p]} turns, wanted ${want.toFixed(1)}; low power ${T['good'+p+'low']} ${T['evil'+p+'low']}`)}
}
{ // the price is the price, however slow the work, for both sidebars
 const off=[];for(const t of ['BG','UK','BB','BE','UA','UF','UD'])for(const p of [1,3,6]){const s=mk(0),L=s.level;wipe(s,L);for(const sd of ['good','evil'])for(let i=0;i<p;i++)G.B('BB_'+sd,2+i*2,3,sd);const y=s.run('ccYardNew()'),e=L.construction.shortcuts[t+'_evil'],g=L.construction.shortcuts[t+'_good'],unit=g.isUnit;
  L.powerLow=L.powerLowOppo=false;L.cash=L.cashOppo=1e5;let q=0,n=0;while(q<e.constructionTime&&n++<9e3){q=s.run('ccYardStep')(L,'evil',y,t+'_evil',q);L.count++}g.inProgress=true;g.progress=0;g.isUnit=false;n=0;while(g.inProgress&&n++<9e3){s.run('game.level.construction').construct(g);L.count++}g.isUnit=unit;
  if(1e5-L.cashOppo!==e.cost||1e5-L.cash!==g.cost)off.push(`${t} with ${p} plants: ${1e5-L.cashOppo} and ${1e5-L.cash} instead of ${e.cost}`)}
 ok('everything costs its price',!off.length,off.join('; '));
}
{ // pulses
 const s=mk(0),L=s.level;wipe(s,L);const ev=(bf,bh)=>{const l=[];for(let i=0;i<bf;i++)l.push(G.B('BF_good',3,3,'good'));for(let i=0;i<bh;i++)l.push(G.B('BH_good',3,3,'good'));const r=s.run('ccPulseEvery(game.level,"good")');for(const b of l)b.destroy(true);s.tick(1);return (r/23).toFixed(1)};
 const t=[[1,1],[2,1],[3,1],[1,2],[3,5]].map(a=>ev(...a));ok('seconds between pulses',t.join()==='60.0,54.6,50.0,54.6,37.5',t.join(' '));ok('three Radar Stations at most',L.construction.shortcuts.BF_good.max===3);
}
console.log(bad?bad+' BAD':'all fine');
