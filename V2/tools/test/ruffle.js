// The file for FlashArch in Ruffle, the player inside FlashArch: node ruffle.js <file.swf> <steps.js ...>
//   EXE=/path/to/chromium  a browser that is there already      REN=webgl  another way of drawing (canvas is the safe one)
// A steps file exports async h => {...}; h has: g (the page), w (wait), cc (the game's commands and, in a test copy, the hooks of
// src/hooks.as), state, until, tap, drag (without letting go), down, move, up, shot. Points are those of the game, 866 by 400
const fs=require('fs'),path=require('path'),http=require('http'),PW=require('playwright');
const R=path.dirname(require.resolve('@ruffle-rs/ruffle/package.json')),[,,SWF,...ST]=process.argv,E=process.env;
const PAGE=`<body style="margin:0;background:#000"><div id=c style="width:866px;height:400px"></div><script src="ruffle.js"></script><script>addEventListener('load',()=>{const p=window.pl=RufflePlayer.newest().createPlayer();p.style.width='866px';p.style.height='400px';c.appendChild(p);p.load({url:'game.swf',allowScriptAccess:true,autoplay:'on',unmuteOverlay:'hidden',splashScreen:false,logLevel:'error',preferredRenderer:'${E.REN||'canvas'}'})})</script>`;
const T={'.wasm':'application/wasm','.js':'text/javascript','.swf':'application/x-shockwave-flash'};
(async()=>{
const s=http.createServer((q,r)=>{const u=q.url.split('?')[0];if(u==='/'){r.writeHead(200,{'content-type':'text/html'});return r.end(PAGE)}
 fs.readFile(u==='/game.swf'?SWF:path.join(R,path.basename(u)),(e,b)=>{if(e){r.writeHead(404);return r.end()}r.writeHead(200,{'content-type':T[path.extname(u)]||''});r.end(b)})}).listen(0);
const b=await PW.chromium.launch({executablePath:E.EXE,args:['--autoplay-policy=no-user-gesture-required']}),g=await(await b.newContext({viewport:{width:866,height:400}})).newPage(),seen=new Set();
g.on('console',m=>{const t=m.text().slice(0,300);if(m.type()==='error'&&!seen.has(t)){seen.add(t);console.log('LOG',t)}});g.on('pageerror',e=>console.log('ERR',e.message.slice(0,300)));
await g.goto('http://localhost:'+s.address().port+'/');const w=ms=>g.waitForTimeout(ms);
const h={g,w,cc:(...a)=>g.evaluate(a=>{try{return String(pl.cc(...a))}catch(e){return ''}},a),shot:n=>g.screenshot({path:n+'.png'}),
 down:async(x,y)=>{await g.mouse.move(x,y);await w(40);await g.mouse.down()},move:(x,y)=>g.mouse.move(x,y),up:()=>g.mouse.up(),
 tap:async(x,y,m=90)=>{await h.down(x,y);await w(m);await h.up();await w(300)},
 drag:async(x,y,x2,y2,n=10)=>{await h.down(x,y);await w(120);for(let i=1;i<=n;i++){await h.move(x+(x2-x)*i/n,y+(y2-y)*i/n);await w(50)}await w(200)},
 state:async()=>{const s=await h.cc('state'),o={s};for(const x of s.split(';')){const i=x.indexOf('=');o[x.slice(0,i)]=x.slice(i+1)}return o},
 until:async(f,ms=40000)=>{for(const t=Date.now();Date.now()-t<ms;){const s=await h.state();if(f(s))return s;await w(300)}console.log('TIMEOUT')}};
for(const f of ST)try{await require(path.resolve(f))(h)}catch(e){console.log('STEPERR',e.message.slice(0,400))}
await b.close();process.exit(0)})();
