// Browsers as players, for the online tests (net.js, lobby.js): one after the other, side by side, of different kinds.
//   const H=await require('./players')({page:'/net.html',pack:'/tmp/t'});  const p=await H.open('chromium');  await p.ev((a,b)=>a+b,1,2)
// Kinds: chromium, webkit, firefox (through Playwright, as far as it has them), or the path of a browser: /usr/bin/firefox,
// /usr/lib/x86_64-linux-gnu/webkit2gtk-4.0/MiniBrowser. Those open the page by themselves and fetch what they are to do from the server,
// so a phone in the same network can take part too: open H.url with ?as=phone and use H.join('phone').
// pack: the folder with the phone's .bin files; desk: with the desktop's. H.open(kind,query,true) opens the desktop's page.
// A player has ev (run in the page), until (wait for something in the page), shot (a picture of the game's canvas), close (the tab is
// closed), kill (the browser is gone without a word), and through Playwright offline(true) and page.
const fs=require('fs'),os=require('os'),path=require('path'),http=require('http'),{spawn}=require('child_process');
const MOB=path.resolve(__dirname,'../../mobile'),SITE=path.resolve(__dirname,'../../../site'),PLAY=process.env.PLAY||path.join(MOB,'play'),T={'.js':'text/javascript','.html':'text/html','.bin':'application/octet-stream','.webmanifest':'application/manifest+json','.png':'image/png','.jpg':'image/jpeg'};
const wait=ms=>new Promise(r=>setTimeout(r,ms));
// the part that runs in a browser Playwright does not know
const REMOTE='<script>(async()=>{const me=new URLSearchParams(location.search).get("as");if(!me)return;for(;;){let q;try{q=await(await fetch("/remote/"+me)).json()}catch(e){await new Promise(r=>setTimeout(r,300));continue}if(!q.n)continue;let a;try{a={n:q.n,v:await (0,eval)("("+q.f+")")(...q.a)}}catch(e){a={n:q.n,e:String(e&&e.stack||e)}}fetch("/remote/"+me,{method:"POST",body:JSON.stringify(a)})}})()</script>';
const BARE='<!doctype html><meta charset=utf-8><title>net</title><body><script>window.E=[];window.Player={fail(w,e){E.push(w+": "+(e&&e.stack||e))}};addEventListener("error",e=>E.push("ERR "+e.message))</script><script src="net.js"></script>';
module.exports=async function(opt){const far=new Map(),open=[];let lan=opt.lan?'0.0.0.0':'127.0.0.1',PW=null;
 const box=n=>{if(!far.has(n))far.set(n,{jobs:[],asks:[],done:new Map(),n:0});return far.get(n)};
 const s=http.createServer((q,r)=>{let u=decodeURIComponent(q.url.split('?')[0]);
  if(u.startsWith('/remote/')){const b=box(u.slice(8));if(q.method==='POST'){let d='';q.on('data',c=>d+=c);q.on('end',()=>{const a=JSON.parse(d),f=b.done.get(a.n);b.done.delete(a.n);if(f)a.e?f[1](Error(a.e)):f[0](a.v);r.end()});return}
   b.seen=Date.now();if(b.jobs.length)r.end(JSON.stringify(b.jobs.shift()));else{const e=[r,setTimeout(()=>{b.asks=b.asks.filter(x=>x!==e);r.end('{}')},20000)];b.asks.push(e);r.on('close',()=>{clearTimeout(e[1]);b.asks=b.asks.filter(x=>x!==e)})}return}
  if(u==='/net.html'){r.writeHead(200,{'content-type':'text/html'});return r.end(BARE+REMOTE)}
  if(u.endsWith('/'))u+='index.html';if(u.startsWith('/mobile/play/'))u=u.slice(12);
  // the game's own cache would answer the questions below with old ones
  if(u==='/sw.js'){r.writeHead(404);return r.end()}
  // the desktop's page may ask for the phone's files too (web.py): here each gets the ones of its own folder
  const m=u.match(/^\/(pc\/)?((game|fine|retro)\.bin)$/),own=m&&(m[1]||/\/pc\//.test(q.headers.referer||''))?opt.desk:opt.pack;
  const f=m&&own?path.join(own,m[2]):u.startsWith('/site/')?SITE+u.slice(5):u.startsWith('/pc/')?path.resolve(MOB,'../pc')+u.slice(3):path.join(PLAY,u);
  // the page of the game lies two folders down on the real site
  fs.readFile(f,(e,b)=>{if(e){r.writeHead(404);return r.end()}if(u.endsWith('.html'))b=Buffer.from(String(b).replace('</body>',REMOTE+'</body>'));r.writeHead(200,{'content-type':T[path.extname(f)]||'','cache-control':'no-store'});r.end(b)})});
 await new Promise(r=>s.listen(opt.port||0,lan,r));const base='http://localhost:'+s.address().port,url=base+(opt.page||'/net.html');
 const common=p=>Object.assign(p,{wait,async until(f,ms=15000,...a){const t=Date.now();for(;;){const v=await p.ev(f,...a);if(v)return v;if(Date.now()-t>ms)return false;await wait(60)}},
  async shot(name){const d=await p.ev(()=>{const c=document.querySelector('canvas');return c?c.toDataURL('image/png'):''});if(d)fs.writeFileSync(name+'.png',Buffer.from(d.split(',')[1],'base64'))}});
 const H={url,open:null,players:open,wait,async close(){for(const p of open)await p.kill().catch(()=>{});s.closeAllConnections&&s.closeAllConnections();s.close();for(const k in H.pw||{})await H.pw[k].close().catch(()=>{})},
  join(name){const b=box(name);return common({kind:name,ev:(f,...a)=>new Promise((ok,no)=>{const n=++b.n;b.done.set(n,[ok,no]);const j={n,f:String(f),a},e=b.asks.shift();if(e){clearTimeout(e[1]);e[0].end(JSON.stringify(j))}else b.jobs.push(j)}),close:async()=>{},kill:async()=>{}})}};
 let no=0;H.pw={};
 // desk: the desktop's page instead of the phone's; device: what Playwright is to pretend to be instead of what goes with that page
 H.open=async function(kind='chromium',query='',desk=false,device=null){let p;const url=desk?base+'/pc/index.html':H.url;
  if(kind.startsWith('/')){const name='p'+ ++no,dir=fs.mkdtempSync(path.join(os.tmpdir(),'player-')),u=url+'?as='+name+(query?'&'+query:''),env=Object.assign({},process.env,{HOME:dir,XDG_RUNTIME_DIR:dir,NO_PROXY:'localhost,127.0.0.1',no_proxy:'localhost,127.0.0.1'});for(const k of ['http_proxy','https_proxy','HTTP_PROXY','HTTPS_PROXY','ALL_PROXY','all_proxy'])delete env[k];fs.chmodSync(dir,0o700);
   const ff=/firefox/.test(kind);if(ff)fs.writeFileSync(path.join(dir,'user.js'),['"media.peerconnection.ice.obfuscate_host_addresses",false','"browser.shell.checkDefaultBrowser",false','"datareporting.policy.dataSubmissionEnabled",false','"media.autoplay.default",0','"network.proxy.type",0','"browser.aboutwelcome.enabled",false'].map(x=>'user_pref('+x+');').join('\n'));
   const c=ff?spawn(kind,['--headless','--no-remote','--profile',dir,u],{env,stdio:'ignore',detached:true}):spawn('xvfb-run',['-a','-s','-screen 0 1200x800x24',kind,'--geometry=880x520',u],{env:Object.assign(env,{LIBGL_ALWAYS_SOFTWARE:'1'}),stdio:'ignore',detached:true});
   p=H.join(name);p.kind=kind.split('/').pop();p.kill=async()=>{try{process.kill(-c.pid,'SIGKILL')}catch(e){}};p.close=p.kill;const b=box(name);for(let i=0;i<400&&!b.seen;i++)await wait(100);if(!b.seen)throw Error(kind+' did not open the page')}
  else{PW=PW||require(process.env.PW||'playwright');const b=H.pw[kind]||(H.pw[kind]=await PW[kind].launch(kind==='chromium'?{args:['--disable-features=WebRtcHideLocalIpsWithMdns']}:{})),c=await b.newContext(Object.assign({viewport:desk?{width:1068,height:600}:{width:844,height:390},deviceScaleFactor:1},device||(desk?{}:opt.context))),g=await c.newPage();
   p=common({kind,page:g,context:c,logs:[],ev:(f,...a)=>g.evaluate(([f,a])=>(0,eval)('('+f+')')(...a),[String(f),a]),close:()=>g.close({runBeforeUnload:false}),kill:()=>c.close(),offline:v=>c.setOffline(v)});g.on('console',m=>p.logs.push(m.text()));g.on('pageerror',e=>p.logs.push('ERR '+e.message));await g.goto(url+(query?(query[0]==='#'?'':'?')+query:''))}
  open.push(p);return p};
 return H};
