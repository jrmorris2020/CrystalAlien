// Everything the desktop's mouse and keys can do in a battle, one after the other, each checked in the game's own state:
//   node desk.js <folder with the test copy's game.bin> hands.js       MOUSE=classic  only what the original's one-button way does
module.exports=async h=>{const {w,ev,cc,ok,get,set}=h,CL=process.env.MOUSE==='classic';
await h.skirmish('good',0,0,11);await w(800);if(CL)await ev(()=>{Player.root.CC.classic=true});await cc('clear');await cc('cash',90000);
const {L,unit,sel,spots,make,field}=h,site=()=>L('L.construction.buildingSite?L.construction.buildingSite.type:""'),tool=()=>get('game.level.control.advancedCursorState'),cur=()=>L('C.cursorMC._currentframe+":"+C.cursorState');
await field();const base=await L('on(L.findBuilding("BA_good","good"))'),mine=await h.apart(4),ground=mine[3];let sp=await spots();
// ---- picking ----
const a=await make('UA_good',mine[0]),b=await make('UA_good',mine[1]),r=await make('UF_good',mine[2]);let p=await unit(a.id);
await h.at(p.x,p.y);await w(150);ok('the pointer over a unit of ours says select',(await cur()).endsWith('select'),await cur());
await h.click(p.x,p.y);ok('left click selects a unit',await sel()==='UA_good',await sel());
if(!CL){await h.click(ground.x,ground.y);ok('left click on the ground lets go',await sel()==='',await sel())}
await h.key('Space',600);p=await unit(a.id);await h.click(p.x,p.y);p=await unit(b.id);await h.hold('Shift');await h.click(p.x,p.y);await h.let('Shift');ok('Shift and click adds one',await sel()==='UA_good UA_good',await sel());
await w(600);await h.hold('Shift');await h.click(p.x,p.y);await h.let('Shift');ok('Shift and click takes it out again',await sel()==='UA_good',await sel());
await h.key('Escape');ok('Escape lets go',await sel()==='');
p=await unit(a.id);await h.dbl(p.x,p.y);ok('double click takes all of a kind',await sel()==='UA_good UA_good',await sel());await h.key('Space');ok('Space lets go',await sel()==='');
await h.hold('Control');await h.click(p.x,p.y);await h.let('Control');ok('Ctrl and click takes all of a kind',await sel()==='UA_good UA_good',await sel());await h.middle(300,300);ok('the middle button lets go',await sel()==='');
{const l=[await unit(a.id),await unit(b.id),await unit(r.id)],x0=Math.min(...l.map(u=>u.x))-25,y0=Math.min(...l.map(u=>u.y))-25,x1=Math.max(...l.map(u=>u.x))+25,y1=Math.max(...l.map(u=>u.y))+30;await h.drag(x0,y0,x1,y1);const s=(await sel()).split(' ').sort().join(' ');ok('a box takes everybody in it',/^UA_good UA_good( UD_good)? UF_good$/.test(s),s);await h.key('Space')}
// ---- orders ----
const order=async(x,y)=>CL?(await h.click(x,y),await w(500)):h.right(x,y);
p=await unit(a.id);await h.click(p.x,p.y);let to=sp.find(s=>Math.hypot(s.x-p.x,s.y-p.y)>90&&Math.hypot(s.x-p.x,s.y-p.y)<220)||ground;await order(to.x,to.y);await w(1500);{const q=await unit(a.id);ok((CL?'left':'right')+' click on the ground sends it there',Math.hypot(q.px-p.px,q.py-p.py)>20&&await sel()===(CL?'UA_good':'UA_good'),Math.round(Math.hypot(q.px-p.px,q.py-p.py)))}
if(CL){await h.dbl(ground.x,ground.y);ok('double click on the ground lets go',await sel()==='',await sel());p=await unit(a.id);await h.click(p.x,p.y);await h.right(ground.x,ground.y);ok('right click lets go',await sel()==='',await sel())}
const foe=await make('UE_evil',(await h.apart(2))[1]);p=await unit(a.id);await h.click(p.x,p.y);{const f=await unit(foe.id);await h.at(f.x,f.y);await w(150);ok('the pointer over an enemy says attack',(await cur()).endsWith('target'),await cur());await order(f.x,f.y);ok('and a click attacks it',(await unit(a.id)).t===foe.id)}await h.key('Space');
await L(`L.units.filter(u=>u.ccId===${foe.id})[0].destroy()`);
// ---- groups ----
await field();
await h.key('a');ok('A takes the fighters in view',!/UD|UX/.test(await sel())&&/UF/.test(await sel()),await sel());await h.key('Space');
await h.key('t');ok('T takes those on foot',/^UA_good/.test(await sel())&&!/UF/.test(await sel()),await sel());
await h.hold('q');await h.key('3');await h.let('q');await h.key('Space');await h.key('3');ok('Q and a number sets a squad, the number takes it',/^UA_good/.test(await sel()),await sel());
await cc('cam',20,5);await w(1500);const c0=await get('game.level.camera.posX');await h.key('3',60);await h.key('3',1500);ok('the number twice goes there',Math.abs(await get('game.level.camera.posX')-c0)>200,c0+' '+await get('game.level.camera.posX'));await h.key('Space');
await cc('cam',20,5);await w(1500);await h.key('h',1500);{const q=await L('on(L.findBuilding("BA_good","good"))');ok('H goes home',q.x>150&&q.x<712&&q.y>0&&q.y<400,Math.round(q.x)+','+Math.round(q.y))}
// ---- moving the map ----
const cam=async()=>[+await get('game.level.camera.posX'),+await get('game.level.camera.posY')];await cc('cam',10,10);await w(1500);let c1=await cam();
await h.hold('ArrowRight');await w(700);await h.let('ArrowRight');await w(300);let c2=await cam();ok('arrow keys move the map',c2[0]>c1[0]+50,c1+' > '+c2);
c1=await cam();await h.at(300,398);await w(900);c2=await cam();ok('the lower edge moves it down',c2[1]>c1[1]+50,c1+' > '+c2);await h.at(400,200);await w(500);c1=await cam();await w(500);c2=await cam();ok('away from the edge it stands still',c1.join()===c2.join());
c1=await cam();await h.at(155,200);await w(1200);c2=await cam();ok('beside the sidebar it moves left',c2[0]<c1[0]-30,c1+' > '+c2);await h.at(400,200);await w(400);
c1=await cam();await h.at(711,200);await w(900);c2=await cam();ok('the right edge moves it right',c2[0]>c1[0]+50,c1+' > '+c2);await h.at(400,200);await w(400);
c1=await cam();await cc('out',1,0);await w(1000);c2=await cam();await w(2500);const c3=await cam();await w(500);ok('out of the window it goes on for two seconds',c2[0]>c1[0]+50&&c3.join()===(await cam()).join(),c1+' > '+c2+' > '+c3);await h.at(401,201);await w(300);
// ---- wheel ----
let z=+await get('game.level.arena.ccZ');await h.wheel(2);let z2=+await get('game.level.arena.ccZ');ok('the wheel zooms in on the map',z2>z*1.15,z+' > '+z2);await h.wheel(-4);ok('and out',+await get('game.level.arena.ccZ')<z2/1.3,await get('game.level.arena.ccZ'));z=+await get('game.level.arena.ccZ');await h.key('+');z2=+await get('game.level.arena.ccZ');await h.key('-');ok('so do the + and - keys',z2>z&&Math.abs(+await get('game.level.arena.ccZ')-z)<.001,z+' > '+z2);await ev(()=>{const a=Player.root.panel.game.level.arena;a.ccPan(0,0,1/a.ccZ,400,200)});
// ---- building ----
await h.key('h',1500);await cc('speed',400);await w(300);const icon=async t=>{const s=await h.state(),m=s.opts.split(' ').find(o=>o.startsWith(t));return m?m.split(':')[1].split(',').map(Number):null};
let i=await icon('BB_good');await h.at(...i);await w(400);ok('an icon under the pointer shows its name and price',await get('game.level.arena.radar.stats._visible')==='true'&&await get('game.level.construction.overOption.type')==='BB_good');await h.click(...i);await w(1500);ok('a click on an icon builds it',await L('L.construction.constructingBuilding.type+":"+(L.construction.constructingBuilding.progress==L.construction.constructingBuilding.constructionTime)')==='BB_good:true');
await h.click(...i);ok('a click on the finished one takes it into the hand',await site()==='BB_good',await site());
await h.right(ground.x,ground.y);ok('right click puts it back',await site()==='');await h.click(...i);await h.key('Escape');ok('so does Escape',await site()==='');
const money=async()=>+await get('game.level.cash');let m0=await money();await h.click(...i);await h.key('Delete');await w(300);ok('Delete gives a building in hand back for its price',await site()===''&&await money()>m0+500,m0+' > '+await money());
await h.click(...i);await w(1500);const fits=()=>L(`(()=>{const c=L.construction,S=c.buildingSite;for(let ty=1;ty<A.rows;ty++)for(let tx=1;tx<A.cols;tx++){const x=((tx-.5)*96+A.MC._x)*A.ccZ+150,y=((ty-.5)*48+A.MC._y)*A.ccZ;if(x<200||x>645||y<65||y>335)continue;if(S.fits(L,"good",tx,ty))return {x,y,tx,ty}}return null})()`);
await h.click(...i);let f=await fits(),nb=await L('L.buildings.filter(b=>b.team==="good").length');await h.at(f.x,f.y);await w(200);await h.click(f.x,f.y);await w(400);ok('a click on the map puts it down',await L('L.buildings.filter(b=>b.team==="good").length')===nb+1&&await site()==='',JSON.stringify(f));
await h.click(...i);await w(1500);nb=await L('L.buildings.filter(b=>b.team==="good").length');{await h.at(...i);await h.down();await w(120);await h.at(300,200,4);await w(120);f=await fits();await h.at(f.x,f.y,4);await w(150);await h.up();await w(500)}ok('dragged from its icon it is put down where the button comes up',await L('L.buildings.filter(b=>b.team==="good").length')===nb+1,JSON.stringify(f));
// ---- the icons' right click ----
await cc('speed',1);await w(200);i=await icon('BB_good');await h.click(...i);await h.click(...i);await h.click(...i);let q0=await L('L.construction.qB.length');ok('more clicks line up in the queue',q0===2,q0);await h.right(...i);ok('right click on an icon takes one back',await L('L.construction.qB.length')===q0-1);await h.right(...i);await h.right(...i);await w(300);ok('and at last the one being built',await L('!L.construction.constructingBuilding'),await L('L.construction.constructingBuilding.type'));
// ---- tools ----
await h.key('s');ok('S is the sell tool',await tool()==='sell');await h.key('s');ok('and off again',await tool()==='false');await h.key('r');ok('R is the repair tool',await tool()==='repair');await h.right(ground.x,ground.y);ok('right click puts it away',await tool()==='false');
await h.click(97,14);ok('the dollar in the panel sells',await tool()==='sell',await tool());await h.click(130,14);ok('the wrench repairs',await tool()==='repair',await tool());await h.key('Space');
{const s=await L('on(L.buildings.filter(b=>b.type==="BB_good"&&b.active).pop())'),n=await L('L.buildings.filter(b=>b.active&&b.team==="good").length');await h.key('s');await h.click(s.x,s.y);await w(600);ok('a building is sold',await L('L.buildings.filter(b=>b.active&&b.team==="good").length')===n-1);await h.key('Space')}
// ---- rally ----
{const t=await spots(3);await cc('mb','BC_good',t[0].tx,t[0].ty);await w(400);const b=await L('on(L.buildings.filter(b=>b.type==="BC_good").pop())');await h.click(b.x,b.y);ok('left click selects a building',await sel()==='BC_good',await sel());const g2=(await spots(30)).pop();await order(g2.x,g2.y);ok((CL?'left':'right')+' click sets where its troops go',await L('!!(L.ccRally.good.BC_good||L.ccRally.good.BC)'),await L('JSON.stringify(L.ccRally)'));await h.key('Space')}
// ---- miners ----
await h.key('m',600);ok('M finds a miner with nothing to do, if there is one',/^(UD_good)?$/.test(await sel()),await sel());await h.key('Space');
};
