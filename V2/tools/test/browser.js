// The browser version in Safari's engine at iPhone size: node browser.js <folder with game.bin, or -> <steps.js ...>
//   PAGE=/index.html  the real page (it takes fingers); without it a bare page with the player only
//   PW=/path/to/node_modules/playwright-core  another Playwright. 1.22.2 brings the engine of Safari 15.4
//   E=chromium  another engine      DPR=3  dots per point      PLAY=/tmp/old  another copy of the play folder, to compare
// A steps file exports async h => {...}; h has: g (the page), w (wait), ev (run in the page), cc (the game's commands and, in a test
// copy, the hooks of src/hooks.as), state, until, mission, tap, drag (a mouse), f.tap, f.drag, f.down, f.move, f.up (fingers), shot, cut (server off)
const fs=require('fs'),path=require('path'),http=require('http'),PW=require(process.env.PW||'playwright');
const MOB=path.resolve(__dirname,'../../mobile'),SITE=path.resolve(__dirname,'../../../site'),T={'.js':'text/javascript','.html':'text/html','.bin':'application/octet-stream','.webmanifest':'application/manifest+json','.png':'image/png','.jpg':'image/jpeg'};
const [,,PACK,...ST]=process.argv,PG=process.env.PAGE||'/test.html';
(async()=>{let dead=false;const s=http.createServer((q,r)=>{if(dead)return q.socket.destroy();let u=decodeURIComponent(q.url.split('?')[0]);if(u.endsWith('/'))u+='index.html';
 const f=u==='/test.html'?__dirname+'/page.html':/^\/(game|fine|retro)\.bin$/.test(u)&&PACK!=='-'?path.join(PACK,u):u.startsWith('/site/')?SITE+u.slice(5):path.join(process.env.PLAY||path.join(MOB,'play'),u);fs.readFile(f,(e,b)=>{if(e){r.writeHead(404);return r.end()}r.writeHead(200,{'content-type':T[path.extname(f)]||'','cache-control':'no-store'});r.end(b)})}).listen(0);
const E=process.env.E||'webkit',b=await PW[E].launch(),c=await b.newContext({viewport:{width:844,height:390},deviceScaleFactor:+(process.env.DPR||2),hasTouch:true}),g=await c.newPage(),seen=new Set(),note=t=>{if(!seen.has(t)){seen.add(t);console.log('LOG',t.slice(0,400))}};
g.on('pageerror',e=>note('ERR '+e.message+' '+(e.stack||'').split('\n').slice(0,3).join(' ')));g.on('console',m=>note(m.text()));g.on('crash',()=>console.log('CRASH'));await g.goto('http://localhost:'+s.address().port+PG);
const w=ms=>g.waitForTimeout(ms),ev=(f,...a)=>g.evaluate(f,...a),k=390/400,ox=(844-866*k)/2,X=x=>ox+x*k,Y=y=>y*k;
if(PG==='/test.html')await ev(()=>window.ready);else{await g.waitForSelector('#cover.ready',{timeout:60000});await g.touchscreen.tap(422,320);await w(400);
 await ev(()=>{window.P=Player;window.cc=(...a)=>String(Player.calls.cc?Player.calls.cc(...a):'none');window.T=(type,l,c)=>{const e=new Event(type,{bubbles:true,cancelable:true}),mk=p=>({identifier:p[0],clientX:p[1],clientY:p[2]});e.touches=l.map(mk);e.changedTouches=c.map(mk);document.body.dispatchEvent(e)}})}
const S=[],h={g,c,w,ev,X,Y,cut:v=>{dead=v},cc:(...a)=>ev(a=>window.cc(...a),a),shot:n=>g.screenshot({path:n+'.png'}),
 tap:async(x,y,m=70,z=400)=>{await g.mouse.move(X(x),Y(y));await g.mouse.down();await w(m);await g.mouse.up();await w(z)},drag:async(x,y,x2,y2,n=12,ms=30)=>{await g.mouse.move(X(x),Y(y));await g.mouse.down();await w(50);for(let i=1;i<=n;i++){await g.mouse.move(X(x+(x2-x)*i/n),Y(y+(y2-y)*i/n));await w(ms)}await g.mouse.up();await w(200)},
 f:{down:async(id,x,y)=>{S.push([id,X(x),Y(y)]);await ev(([s,c])=>T('touchstart',s,c),[S,[S[S.length-1]]])},move:async l=>{const c=l.map(([id,x,y])=>{const p=S.find(q=>q[0]===id);p[1]=X(x);p[2]=Y(y);return p});await ev(([s,c])=>T('touchmove',s,c),[S,c])},up:async id=>{const p=S.splice(S.findIndex(q=>q[0]===id),1);await ev(([s,c])=>T('touchend',s,c),[S,p])},
  tap:async(x,y,ms=70)=>{await h.f.down(1,x,y);await w(ms);await h.f.up(1);await w(350)},drag:async(x,y,x2,y2,hold=60,n=12)=>{await h.f.down(1,x,y);await w(hold);for(let i=1;i<=n;i++){await h.f.move([[1,x+(x2-x)*i/n,y+(y2-y)*i/n]]);await w(25)}await w(60);await h.f.up(1);await w(200)}},
 state:async()=>{const s=await h.cc('state'),o={s};for(const x of s.split(';')){const i=x.indexOf('=');o[x.slice(0,i)]=x.slice(i+1)}return o},until:async(f,ms=30000)=>{for(const t=Date.now();Date.now()-t<ms;){const s=await h.state();if(f(s))return s;await w(200)}console.log('TIMEOUT')},
 mission:async(n,d=1,seed=5)=>{await h.cc('mis',n,d);await h.until(s=>s.state==='movie'||s.mode==='battle');await w(400);await h.cc('skip',seed);await h.cc('freeze',false);return h.until(s=>s.mode==='battle')}};
for(const f of ST){try{await require(path.resolve(f))(h)}catch(e){console.log('STEPERR',e.message.slice(0,400))}}await b.close();s.close();process.exit(0)})()
