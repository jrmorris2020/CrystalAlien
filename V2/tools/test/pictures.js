// The three sets of pictures in the real page, with taps or the mouse: the button in OPTIONS, a reload, a file that is missing or of
// another version, no connection, an update, a slow line, and the ground of a running match after every change.
//   node pictures.js <folder with the .bin files of a test copy> [pc] [ABC: only these cases]
//   E=webkit  another engine      PW=/path/to/playwright  another Playwright      ALL=1  says what was seen, not only where it is wrong
const fs=require('fs'),path=require('path'),http=require('http'),PW=require(process.env.PW||'playwright');
const V2=path.resolve(__dirname,'../..'),T={'.js':'text/javascript','.html':'text/html','.bin':'application/octet-stream','.webmanifest':'application/manifest+json','.png':'image/png','.jpg':'image/jpeg'};
const A=process.argv.slice(3),PACK=process.argv[2],PC=A.includes('pc'),ONLY=A.find(x=>x!=='pc'),E=process.env.E||'chromium',J=JSON.stringify;
const DIR=PC?'/pc/':'/mobile/play/',MAP={'/pc/':V2+'/pc/','/mobile/':V2+'/mobile/','/site/':path.resolve(V2,'../site')+'/'};
// the window, the game's own size, and where OPTIONS and IMAGES are in it
const [SW,SH,W,OPT,IMG]=PC?[1424,800,712,[640,381],[220,214]]:[844,390,866,[695,373],[287,246]],K=SH/400,OX=(SW-W*K)/2;
// the same file with another number, as after an update
const other=f=>{const b=fs.readFileSync(f),i=b.indexOf('"id"'),j=b.indexOf('"',i+5)+1;if(i<0||j-i>8)throw Error('no number in '+f);b.write('0000000000',j);return b};
let bad=0;
(async()=>{const b=await PW[E].launch(),jobs=[];
 const test=(letter,name,f,worker)=>{if(!ONLY||ONLY.includes(letter))jobs.push(async()=>{const out=['--- '+letter+' '+name],ok=(n,v,t='')=>{if(!v)bad++;out.push((v?'ok   ':'BAD  ')+n+(v&&!process.env.ALL?'':'  '+t))};
  // dead: no answer to anything; no: files that are missing; slow: ms until a set comes; old: a set of another version; V: the version in sw.js
  const S={dead:false,no:null,slow:0,old:false,V:'one'},got=[];
  const s=http.createServer((q,r)=>{if(S.dead)return q.socket.destroy();let u=decodeURIComponent(q.url.split('?')[0]);if(u.endsWith('/'))u+='index.html';const n=path.basename(u),bin=/\.bin$/.test(n),k=Object.keys(MAP).find(k=>u.startsWith(k));if(bin)got.push(n);
   if(!k||S.no&&S.no.test(n)){r.writeHead(404);return r.end()}
   let d;try{const F=bin?path.join(PACK,n):MAP[k]+u.slice(k.length);d=S.old&&n==='retro.bin'?other(F):fs.readFileSync(F)}catch(e){r.writeHead(404);return r.end()}if(n==='sw.js')d=Buffer.from(String(d).replace(/const V='[^']*'/,`const V='mobile-${S.V}'`));
   setTimeout(()=>{r.writeHead(200,{'content-type':T[path.extname(n)]||'','content-length':d.length,'cache-control':'no-cache'});r.end(d)},/fine|retro/.test(n)?S.slow:0)}).listen(0);
  const c=await b.newContext(Object.assign({viewport:{width:SW,height:SH},deviceScaleFactor:PC?1:2,hasTouch:!PC},E==='chromium'?{isMobile:!PC,serviceWorkers:worker?'allow':'block'}:{})),g=await c.newPage(),er=[];g.on('pageerror',e=>er.push(e.message));
  const w=ms=>g.waitForTimeout(ms),press=async([x,y],ms=300)=>{if(PC){await g.mouse.move(OX+x*K,y*K);await g.mouse.down();await w(40);await g.mouse.up()}else await g.touchscreen.tap(OX+x*K,y*K);await w(ms)};
  const h={S,got,g,c,w,ok,cc:(...a)=>g.evaluate(a=>String(Player.calls.cc(...a)),a),images:ms=>press(IMG,ms),
   // set: 1 original, 2 upscaled, 3 16-bit; n: how many sheets of the other two are in memory
   see:()=>g.evaluate(()=>{const P=Player,C=P.root.CC,e=document.querySelector('#say'),n={};for(const k in P.packs)n[k]=P.packs[k].filter(s=>s.url).length;return {set:P.G.ccSet,saved:C.px?3:C.hd?2:1,n,says:e.style.display==='block'?e.textContent:'',waits:document.querySelector('#wait').style.display==='flex',busy:P.sets.busy,errors:P.errors.filter(e=>!/pictures: /.test(e)).slice(-3).map(String)}}),
   // waits until it is as it should be, and says so
   is:async(n,f,ms=15000)=>{let v;for(const t=Date.now();;){v=await h.see();if(f(v))break;if(Date.now()-t>ms){ok(n,false,J(v)+' loaded: '+got.join(' '));return false}await w(100)}ok(n,!v.errors.length,J(v));return true},
   open:async()=>{await g.goto('http://localhost:'+s.address().port+DIR);await g.waitForSelector('#cover.ready',{timeout:60000});await (PC?g.mouse.click(SW/2,SH*.85):g.touchscreen.tap(SW/2,SH*.82));for(let i=0;i<60&&await g.evaluate(()=>Player.root.ccMode!=='splash');i++)await w(100);await w(300)},
   options:async()=>{for(let i=0;i<12&&!await g.evaluate(()=>Player.root.ccScreen==='options');i++)await press(OPT,700)},
   offline:async v=>{S.dead=v;await c.setOffline(v)}};
  try{await f(h)}catch(e){ok('ran to the end',false,String(e.message).slice(0,300))}if(er.length)ok('no errors in the page',false,er.join(' | '));await c.close();s.closeAllConnections&&s.closeAllConnections();s.close();console.log(out.join('\n'))})};
 const shows=(set,more)=>v=>v.set===set&&v.saved===set&&!v.waits&&!v.busy&&(!more||more(v)),plain=v=>!v.says,part=/16-bit pictures could not be loaded/;

 test('A','the button in OPTIONS',async h=>{await h.open();await h.options();await h.is('starts with the original, nothing else is loaded',shows(1,()=>h.got.join()==='game.bin'));
  await h.images();await h.is('first press: 16-bit, without the large file',shows(3,v=>v.n.retro&&h.got.join()==='game.bin,retro.bin'));
  await h.images();await h.is('second press: upscaled',shows(2,v=>v.n.fine));await h.is('and the 16-bit set is let go',v=>v.n.retro===0);
  await h.images();await h.is('third press: the original',shows(1));await h.images();await h.is('fourth press: 16-bit again',shows(3,v=>v.n.retro));await h.is('and the upscaled set is let go',v=>v.n.fine===0,20000);
  for(let i=0;i<7;i++)await h.images(200);await h.is('seven quick presses leave nothing hanging',v=>v.set===v.saved&&!v.waits&&!v.busy&&!v.says)});
 test('B','after a reload',async h=>{for(const [set,name,f] of [[3,'16-bit','retro.bin'],[2,'upscaled','fine.bin']]){await h.open();await h.options();await h.images();await h.is(name,shows(set));const n=h.got.length;await h.open();await h.is('still there, and loaded before the first picture',shows(set,()=>h.got.slice(n).join()==='game.bin,'+f))}});
 test('C','a file that is missing',async h=>{h.S.no=/retro/;await h.open();await h.options();await h.images();await h.is('one line says so, the original stays',shows(1,v=>part.test(v.says)));h.S.no=null;await h.images();await h.is('the next press works',shows(3))});
 test('D','a file of another version',async h=>{h.S.old=true;await h.open();await h.options();await h.images();await h.is('asks for a new start, after a second try',shows(1,v=>/new version/.test(v.says)&&h.got.filter(x=>x==='retro.bin').length===2))});
 test('E','no connection',async h=>{await h.open();await h.options();await h.offline(true);await h.images();await h.is('one line says so',shows(1,v=>/^No connection/.test(v.says)));await h.offline(false);await h.images();await h.is('and with one again: 16-bit',shows(3));
  await h.offline(true);await h.images();await h.is('upscaled cannot be had',shows(1,v=>/upscaled/.test(v.says)));await h.images();await h.is('16-bit is still in memory',shows(3))});
 const worker=async h=>{await h.g.evaluate(()=>navigator.serviceWorker.ready);await h.w(2500)};
 if(!PC&&E==='chromium'){
  test('F','offline after one visit',async h=>{await h.open();await worker(h);await h.offline(true);await h.open();await h.options();await h.images();await h.is('16-bit is there',shows(3,plain));await h.open();await h.is('after a reload too',shows(3,plain));await h.options();await h.images();await h.is('upscaled was never loaded',shows(1,v=>/upscaled/.test(v.says)))},true);
  test('G','an update',async h=>{await h.open();await worker(h);await h.options();await h.images();await h.is('16-bit',shows(3));await h.images();await h.is('upscaled',shows(2));h.S.V='two';await h.g.evaluate(async()=>{(await navigator.serviceWorker.getRegistration()).update()});
   let l='';for(let i=0;i<40&&l!=='{"mobile-two":["fine.bin","game.bin","retro.bin"]}';i++){await h.w(250);l=await h.g.evaluate(async()=>{const o={};for(const k of await caches.keys())o[k]=(await(await caches.open(k)).keys()).map(r=>r.url.split('/').pop().split('?')[0]).filter(x=>/bin/.test(x)).sort();return JSON.stringify(o)})}
   h.ok('the new version keeps both sets, the old one is gone',l==='{"mobile-two":["fine.bin","game.bin","retro.bin"]}',l);await h.offline(true);await h.open();await h.is('and starts offline with the set that was in use',shows(2,plain))},true)}
 test('H','a slow line',async h=>{h.S.slow=2500;await h.open();await h.options();await h.images(400);await h.is('the bar shows, the game waits',v=>v.waits&&v.busy);await h.images();await h.images();await h.is('presses meanwhile leave nothing hanging',v=>v.set===v.saved&&!v.waits&&!v.busy&&!v.says)});
 // rocks, pools and crystals are painted into the ground when it is first seen; a set that had been let go of is not there yet
 test('R','a match that is running',async h=>{await h.open();await h.cc('sk','good',0,1,undefined,5);for(let i=0;i<80&&!/mode=battle/.test(await h.cc('state'));i++)await h.w(150);await h.cc('clear');await h.cc('cam',20,10);await h.w(1500);
  const ground=()=>h.g.evaluate(()=>{const G=Player.root.panel.game.level.arena.ccG;let n=0;for(const k in G.b){const b=G.b[k];if(!b||!b.$x)continue;const d=b.$x.getImageData(0,0,b.$w,b.$h).data;for(let i=3;i<d.length;i+=4)if(d[i]>100)n++}return Math.round(n/G.K/G.K/1000)}),turn=()=>h.cc('get','game.level.count');
  await h.cc('hd',2);await h.w(1500);await h.cc('hd',0);await h.w(500);const n0=await ground();h.ok('there is something on the ground',n0>100,n0);
  for(const [k,ms,name] of [[2,0,'16-bit'],[1,4500,'upscaled'],[0,0,'the original'],[2,0,'16-bit, let go of before'],[1,8000,'upscaled again'],[2,4500,'16-bit straight after it'],[1,0,'upscaled straight after that'],[0,0,'the original at the end']]){await h.cc('hd',k);await h.is(name,shows(k+1,plain));const a=+await turn();await h.w(Math.max(ms,700));const n=await ground(),z=+await turn();h.ok('  the same ground, and it goes on',Math.abs(n-n0)<n0*.06&&z>a,n+' of '+n0+', turns '+a+' to '+z)}});
 // four at a time
 await Promise.all([0,1,2,3].map(async()=>{for(let j;j=jobs.shift();)await j()}));
 console.log(bad?bad+' BAD':'all well');await b.close();process.exit(bad?1:0)})().catch(e=>{console.log('BAD ',e.stack||e);process.exit(1)});
