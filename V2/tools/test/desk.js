// The desktop version with a real mouse and real keys: node desk.js <folder with game.bin, or -> <steps.js ...>
//   SIZE=1920x1080  the window            DPR=2  dots per point      E=firefox  another engine      HEAD=1  with a window
//   PW=/path/to/playwright  another Playwright      CHROME=/usr/bin/google-chrome  another Chrome       GPU=1  let it use the graphics chip
//   SAVE=save.json  what is in localStorage at the start
// It serves the folders as the website does: V2/pc as /pc/, V2/mobile as /mobile/, site as /site/. The folder's .bin files stand in
// for those of the release. A steps file exports async h => {...}. All places are in the game's own points (712 x 400). h has:
//   g the page, w wait, ev run in the page, cc the game's commands and hooks, state, until, mission, skirmish
//   at, click, dbl, right, middle, drag, down, up, wheel, key, hold, let, shot, ok (a check with a name), log
// and in a battle: L a look into the level (P g L C A and on(unit) are at hand), unit by its number, sel what is selected,
//   spots free ground in view, make a unit there, built buildings near the base, field the emptiest part of the map, apart n places
//   far from each other
const fs=require('fs'),path=require('path'),http=require('http'),PW=require(process.env.PW||'playwright');
const V2=path.resolve(__dirname,'../..'),MAP={'/pc/':V2+'/pc/','/mobile/':V2+'/mobile/','/site/':path.resolve(V2,'../site')+'/'},T={'.js':'text/javascript','.html':'text/html','.bin':'application/octet-stream','.png':'image/png','.jpg':'image/jpeg','.webmanifest':'application/manifest+json'};
const [,,PACK,...ST]=process.argv,[SW,SH]=(process.env.SIZE||'1920x1080').split('x').map(Number);
(async()=>{let dead=false;const s=http.createServer((q,r)=>{if(dead)return q.socket.destroy();let u=decodeURIComponent(q.url.split('?')[0]);if(u.endsWith('/'))u+='index.html';const m=u.match(/\/(game|fine|retro)\.bin$/),k=Object.keys(MAP).find(k=>u.startsWith(k)),f=m&&PACK!=='-'?path.join(PACK,m[1]+'.bin'):k?MAP[k]+u.slice(k.length):null;
 if(!f){r.writeHead(404);return r.end()}fs.readFile(f,(e,b)=>{if(e){r.writeHead(404);return r.end()}r.writeHead(200,{'content-type':T[path.extname(f)]||'','cache-control':'no-store'});r.end(b)})}).listen(0);
const E=process.env.E||'chromium',o={headless:!process.env.HEAD};if(process.env.CHROME)o.executablePath=process.env.CHROME;if(E==='chromium')o.args=process.env.GPU?[]:['--autoplay-policy=user-gesture-required'];
const b=await PW[E].launch(o),c=await b.newContext({viewport:{width:SW,height:SH},deviceScaleFactor:+(process.env.DPR||1)}),g=await c.newPage(),seen=new Set(),note=t=>{if(!seen.has(t)){seen.add(t);console.log('LOG',t.slice(0,500))}};
g.on('pageerror',e=>note('ERR '+e.message+' '+(e.stack||'').split('\n').slice(0,4).join(' ')));g.on('console',m=>note(m.text()));g.on('crash',()=>console.log('CRASH'));g.on('requestfailed',q=>note('FAILED '+q.url()));
const url='http://localhost:'+s.address().port+'/pc/';if(process.env.SAVE){const d=JSON.parse(fs.readFileSync(process.env.SAVE));await c.addInitScript(d=>{if(!localStorage.getItem('test'))for(const k in d)localStorage.setItem(k,d[k]);localStorage.setItem('test','1')},d)}
let size=[SW,SH];const k=()=>Math.min(size[0]/712,size[1]/400),X=x=>(size[0]-712*k())/2+x*k(),Y=y=>(size[1]-400*k())/2+y*k(),w=ms=>g.waitForTimeout(ms),ev=(f,...a)=>g.evaluate(f,...a);let bad=0,good=0;
const h={g,c,b,w,ev,X,Y,url,cut:v=>{dead=v},cc:(...a)=>ev(a=>{const r=Player.calls.cc?Player.calls.cc(...a):'none';return String(r)},a),get:p=>h.cc('get',p),set:(p,v)=>h.cc('set',p,v),
 start:async()=>{await g.goto(url);await g.waitForSelector('#cover.ready',{timeout:60000});await g.mouse.click(size[0]/2,size[1]*.85);await h.until(s=>s.mode==='splash',30000)},
 resize:async(x,y)=>{size=[x,y];await g.setViewportSize({width:x,height:y});await w(300)},
 at:async(x,y,n=1)=>{await g.mouse.move(X(x),Y(y),{steps:n})},down:b=>g.mouse.down({button:b||'left'}),up:b=>g.mouse.up({button:b||'left'}),
 click:async(x,y,z=250,m=40)=>{await h.at(x,y);await g.mouse.down();await w(m);await g.mouse.up();await w(z)},dbl:async(x,y,z=250)=>{await h.at(x,y);for(let i=0;i<2;i++){await g.mouse.down();await w(30);await g.mouse.up();await w(60)}await w(z)},
 right:async(x,y,z=250)=>{await h.at(x,y);await g.mouse.down({button:'right'});await w(30);await g.mouse.up({button:'right'});await w(z)},middle:async(x,y,z=250)=>{await h.at(x,y);await g.mouse.down({button:'middle'});await w(30);await g.mouse.up({button:'middle'});await w(z)},
 drag:async(x,y,x2,y2,n=10,ms=25)=>{await h.at(x,y);await g.mouse.down();await w(50);for(let i=1;i<=n;i++){await h.at(x+(x2-x)*i/n,y+(y2-y)*i/n);await w(ms)}await g.mouse.up();await w(250)},
 wheel:async(d,z=200)=>{await g.mouse.wheel(0,-100*d);await w(z)},key:async(k,z=200)=>{await g.keyboard.press(k,{delay:20});await w(z)},hold:k=>g.keyboard.down(k),let:k=>g.keyboard.up(k),
 shot:n=>g.screenshot({path:n+'.png'}),log:(...a)=>console.log(...a),ok:(n,v,t='')=>{v?good++:bad++;console.log((v?'ok   ':'BAD  ')+n+(t!==''?'  '+t:''))},
 state:async()=>{const s=await h.cc('state'),o={s};for(const x of s.split(';')){const i=x.indexOf('=');o[x.slice(0,i)]=x.slice(i+1)}return o},until:async(f,ms=30000)=>{for(const t=Date.now();Date.now()-t<ms;){const s=await h.state();if(f(s))return s;await w(150)}console.log('TIMEOUT')},
 mission:async(n,d=1,seed=5)=>{await h.cc('mis',n,d);await h.until(s=>s.state==='movie'||s.mode==='battle');await w(400);await h.cc('skip',seed);await h.cc('freeze',false);return h.until(s=>s.mode==='battle')},
 skirmish:async(side='good',map=1,lv=1,seed=7)=>{await h.cc('sk',side,map,lv,undefined,seed);return h.until(s=>s.mode==='battle')},
 L:f=>ev(f=>{const P=Player,g=P.root.panel.game,L=g.level,C=L.control,A=L.arena,on=u=>({id:u.ccId,type:u.type,x:(u.posX+A.MC._x)*A.ccZ+150,y:(u.posY/2+A.MC._y-(u.isUnit?(u.stats.altitude||0)+u.stats.size2/2:0))*A.ccZ,sel:!!u.selected,friend:u.friend,px:u.posX,py:u.posY,hp:u.health,path:u.nav&&u.nav.path?u.nav.path.length:0,t:u.target?u.target.ccId:0});return new Function('P','g','L','C','A','on','return '+f)(P,g,L,C,A,on)},f),
 unit:id=>h.L(`(u=>u?on(u):null)(L.units.filter(u=>u.ccId===${id}&&u.active)[0])`),sel:()=>h.L('C.selected.map(u=>u.type).join(" ")'),
 spots:(n=40,near=140)=>h.L(`(()=>{const r=[],B=L.buildings.concat(L.units).filter(u=>u.active);for(let ty=1;ty<A.rows;ty++)for(let tx=1;tx<A.cols;tx++){const x=((tx-.5)*96+A.MC._x)*A.ccZ+150,y=((ty-.5)*48+A.MC._y)*A.ccZ;if(x<205||x>650||y<60||y>340||A.tiles[tx][ty]||B.some(b=>Math.abs(b.posX-(tx-.5)*96)<${near}&&Math.abs(b.posY-(ty-.5)*96)<${near}))continue;r.push({tx,ty,x,y})}return r.slice(0,${n})})()`),
 make:async(type,p,a=.5)=>{await h.cc('mk',type,p.tx,p.ty,a);await w(120);return h.L('on(L.units[L.units.length-1])')},
 field:async()=>{const o=await h.L('(()=>{let b=-1,r;for(let y=5;y<A.rows-4;y++)for(let x=4;x<A.cols-3;x++){let n=0;for(let i=-2;i<3;i++)for(let j=-4;j<5;j++)if(!A.tiles[x+i][y+j])n++;if(n>b){b=n;r={x,y}}}return r})()');await h.at(430,200);await h.cc('cam',o.x,o.y);await w(1500)},
 built:async(...l)=>{for(const t of l){const p=await h.L(`(()=>{const b=L.findBuilding("BA_"+g.team,g.team),X=Math.ceil(b.posX/96),Y=Math.ceil(b.posY/96);let r,m=1e9;for(let y=1;y<A.rows;y++)for(let x=1;x<A.cols;x++){const d=Math.hypot(x-X,y-Y);if(d<m&&P.root.ccCanPlace(L,g.team,"${t}",x,y)){m=d;r={x,y}}}return r})()`);if(p)await h.cc('mb',t,p.x,p.y);await w(150)}await w(500)},
 apart:async(n)=>{const sp=await h.spots(),far=(p,l)=>Math.min(...l.map(q=>Math.hypot(p.x-q.x,p.y-q.y))),r=[sp[0]];while(r.length<n)r.push(sp.slice().sort((p,q)=>far(q,r)-far(p,r))[0]);return r}};
await h.start();for(const f of ST){console.log('--- '+path.basename(f));try{await require(path.resolve(f))(h)}catch(e){bad++;console.log('STEPERR',(e.stack||e.message).slice(0,600))}}
if(good+bad)console.log(good+' good, '+bad+' bad');await b.close();s.close();process.exit(bad?1:0)})().catch(e=>{console.log('ERR',e.message);process.exit(2)});
