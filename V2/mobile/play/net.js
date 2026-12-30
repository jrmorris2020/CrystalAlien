/* Online: finds the other player and carries messages between the two. It knows nothing of the game. design/online.md says what it
   offers. There is no server of our own. It uses services that ask for no account, looked up on 30 December 2026:

   Meeting place and detour: public message brokers (MQTT 3.1.1 over secure web sockets).
     broker.emqx.io           EMQX. "Prototyping, learning, and testing", names no limits      emqx.com/en/mqtt/public-mqtt5-broker
     mqtt.eclipseprojects.io  Eclipse's sandbox. Not for commercial use. The one on port 443   iot.eclipse.org/projects/sandboxes
     test.mosquitto.org       Mosquitto's own. "Do not abuse or rely upon it"                  test.mosquitto.org
   None of them promises to be up, so both players connect to all three; one that answers is enough, and what comes twice is dropped.
   broker.hivemq.com is left out: its terms forbid programs that other people depend on.
   Direct way: WebRTC. The STUN servers of Cloudflare ("free and unlimited") and Google only tell a browser its own address. A relay of
   WebRTC's own kind (TURN) is not to be had without an account. Where there is no direct way, as on many phones away from home, the
   brokers go on carrying everything.

   How two players meet: one waits under a code of six digits, the other types it in. Both work out the name of the place and the key
   from it. What the services see are random names, encrypted bytes and the players' internet addresses, nothing of the game. */
(function(){
'use strict';
const P=window.Player,U8=Uint8Array,BROKERS=['wss://broker.emqx.io:8084/mqtt','wss://mqtt.eclipseprojects.io:443/mqtt','wss://test.mosquitto.org:8081/mqtt'],
 STUN=['stun:stun.cloudflare.com:3478','stun:stun.l.google.com:19302'];
// for tests, all off: delay, jitter (ms) and loss (0 to 1) for whatever goes out, relay: never direct, mute: 'direct', 'relay' or 'all' is
// dead without a word, brokers and stun: other addresses
const T={};
const fail=(w,e)=>P.fail?P.fail(w,e):console.error(w,e);

// ---- time. It runs on while a phone sleeps, which performance.now does not do everywhere ----
let ahead=0,lastP=performance.now(),lastW=Date.now();
const clock={now(){const p=performance.now(),w=Date.now(),d=w-lastW-(p-lastP);if(d>1000)ahead+=d;lastP=p;lastW=w;return p+ahead},soon:f=>{Promise.resolve().then(f)},later:(f,ms)=>{setTimeout(f,ms)}};

// ---- carrying: what is sent arrives once and in order, whatever way it takes ----
// A way is {name, direct, max: letters a packet may have, rate: packets a second, put(text)}. It may lose, double and reorder.
// A packet is an object with some of these:  a: everything up to this number has come   b: these beyond it have come too
//   m: [number, message, bits: 1 for the connection itself, 2 a piece of a long text, 4 more pieces follow]   f: what may get lost
//   p: my clock, please answer   q: [your clock, how long I kept it]   x: good-bye, 1: for good, 2: the page is going away
const BEAT=40,LOST=3000,GIVEUP=60000,GONE=5000,lim=(v,a,b)=>v<a?a:v>b?b:v;
class Carry{
 constructor(clock,tell){Object.assign(this,{clock,tell,state:'',ways:[],way:null,out:[],no:0,got:0,early:new Map(),long:'',fasts:[],due:0,going:false,left:0});this.heard=this.beaten=this.woke=clock.now()}
 // ---- ways ----
 add(w){const t=this.clock.now();Object.assign(w,{rtt:0,dev:0,n:0,heard:t,gap:400,asked:-1e9,mute:0,sure:t,q:null,tokens:w.rate,at:t});this.ways.push(w);this.beat()}
 drop(w){const i=this.ways.indexOf(w);if(i<0)return;this.ways.splice(i,1);if(this.way===w)this.take(null)}
 take(w){if(w===this.way)return;this.way=w;for(const o of this.out)if(o.n)o.t=-1e9;if(this.tell.way)this.tell.way(w)} // what was on its way may be lost with the old one
 // how often to ask: a way that never answered less and less, spare ones seldom while the chosen one is well
 every(w){if(this.state==='lost')return 700;if(w.n<3)return Math.min(5000,250*Math.pow(1.5,Math.max(0,w.mute-3)));return w.direct?250:w===this.way?1000:this.way&&this.fresh(this.way,this.clock.now())?5000:500}
 // how long silence means nothing yet: that depends on how much usually comes
 fresh(w,t){return t-w.heard<lim(120+5*w.gap,300,1500)&&t-w.sure<w.rtt+3.5*(w.direct?250:1000)+150}
 able(w,t){return w.n>=(w.direct?3:1)&&t-w.heard<(w.direct?2000:w===this.way?3000:11000)&&t-w.sure<(w.direct?3000:w===this.way?5000:16000)}
 score(w){return w.rtt+(w.direct?0:25)}
 best(t,not){let b=null;for(const w of this.ways)if(w!==not&&this.able(w,t)&&(!b||this.score(w)<this.score(b)))b=w;return b}
 choose(t){const b=this.best(t),c=this.way;if(b===c)return;if(!b)return this.take(null);if(!c||!this.able(c,t)||b.direct||this.score(b)+10<this.score(c)*.8)this.take(b)}
 // the chosen way; while it is silent a second one as well, and all of them while none is known to work
 use(t){const w=this.way;if(!w||this.state!=='open')return this.ways.slice();if(this.fresh(w,t))return [w];const o=this.best(t,w);return o&&this.fresh(o,t)?[w,o]:[w,...this.ways.filter(x=>x!==w)]}
 room(w,t){w.tokens=Math.min(w.rate,w.tokens+(t-w.at)*w.rate/1000);w.at=t;return w.tokens>=1}
 // ---- sending ----
 send(o,own){if(this.state==='closed')return false;const j=JSON.stringify(o),k=own?1:0,l=700;if(j.length<=l)this.line(j,k);else for(let i=0;i<j.length;i+=l)this.line(JSON.stringify(j.slice(i,i+l)),k|2|(i+l<j.length?4:0));
  if(!this.going){this.going=true;this.clock.soon(()=>{this.going=false;this.flush()})}return true}
 line(j,k){this.out.push({s:++this.no,j:k?j+','+k:j,t:-1e9,n:0})}
 fast(o){if(this.state!=='open')return false;this.fasts.push(JSON.stringify(o));this.flush();return true}
 patience(){const w=this.way;return w?lim(w.rtt+4*w.dev+BEAT+30,120,1500):400}
 flush(){if(this.state==='closed')return;const t=this.clock.now(),use=this.use(t).filter(w=>this.room(w,t));if(!use.length||this.way&&!use.includes(this.way)){if(!this.ways.length)this.fasts.length=0;return}
  const max=Math.min(...use.map(w=>w.max)),wait=this.patience(),fs=this.fasts.slice(-8);this.fasts.length=0;let list=[],size=60,sent=0;for(const f of fs)size+=f.length;
  const go=()=>{for(const w of use)if(this.room(w,t))this.put(w,t,list,sent?[]:fs);sent++;list=[];size=60;return sent<8&&this.room(use[0],t)};let ok=true;
  for(let i=0;i<this.out.length&&i<256&&ok;i++){const o=this.out[i];if(o.n&&t-o.t<Math.min(2000,wait*Math.pow(1.6,o.n-1)))continue;if(size+o.j.length>max&&(list.length||!sent&&fs.length))ok=go();if(ok){list.push(o);size+=o.j.length+12;o.t=t;o.n++}}
  if(ok&&(list.length||!sent&&fs.length||this.due&&t>=this.due&&!sent))go()}
 put(w,t,list,fs){let s='{"a":'+this.got;if(this.early.size)s+=',"b":['+[...this.early.keys()].slice(0,40)+']';if(list.length)s+=',"m":['+list.map(o=>'['+o.s+','+o.j+']')+']';if(fs.length)s+=',"f":['+fs+']';
  if(w.q){s+=',"q":['+w.q[0]+','+Math.round(t-w.q[1])+']';w.q=null}if(t-w.asked>=this.every(w)){s+=',"p":'+Math.round(t);w.asked=t;w.mute++}if(w===this.way||!this.way)this.due=0;w.tokens--;w.put(s+'}')}
 // ---- receiving ----
 input(w,s){if(this.state==='closed')return;let k;try{k=JSON.parse(s)}catch(e){return}if(!k||typeof k!=='object')return;const t=this.clock.now();w.gap+=(Math.min(2000,t-w.heard)-w.gap)*.1;w.heard=t;
  if(k.x===1)return this.end('left');if(k.x){this.left=t;if(this.state==='open')this.go('lost');return}
  this.heard=t;this.left=0;if(k.p!==undefined)w.q=[k.p,t];
  if(k.q){const r=Math.max(0,t-k.q[0]-k.q[1]);if(!w.n){w.rtt=r;w.dev=r/4}else{w.dev+=(Math.abs(r-w.rtt)-w.dev)*.25;w.rtt+=(r-w.rtt)*(w.n<8?.3:.125)}w.n++;w.mute=0;w.sure=Math.max(w.sure,k.q[0])}
  this.go('open');if(k.a!==undefined)this.acked(k.a,k.b||[],t);
  if(k.m){for(const [n,o,h] of k.m)if(n>this.got&&n<this.got+2000&&!this.early.has(n))this.early.set(n,[o,h|0]);if(!this.due)this.due=t+BEAT/2;while(this.early.has(this.got+1)){const [o,h]=this.early.get(++this.got);this.early.delete(this.got);this.unpack(o,h);if(this.state==='closed')return}}
  if(k.f)for(const o of k.f)this.hand('fast',o);
  // timers hardly run on a page nobody looks at, but what comes in still wakes it
  if(t-this.beaten>3*BEAT)this.beat()}
 unpack(o,h){if(h&2){this.long+=o;if(h&4)return;o=JSON.parse(this.long);this.long=''}this.hand(h&1?'own':'msg',o)}
 hand(k,o){try{this.tell[k](o)}catch(e){fail('online '+k,e)}}
 // what was sent before something that has arrived, and has not arrived itself, is most likely lost
 acked(a,b,t){this.out=this.out.filter(o=>o.s>a&&!b.includes(o.s));if(!b.length)return;const top=Math.max(...b),w=this.way,r=w?w.rtt+2*w.dev+15:200;let again=false;for(const o of this.out){if(o.s>top)break;if(o.n&&t-o.t>r){o.t=-1e9;again=true}}if(again)this.flush()}
 // ---- the state ----
 go(s,d){if(this.state===s||this.state==='closed')return;this.state=s;this.tell.state(s,d||'')}
 end(d){this.go('closed',d)}
 beat(){if(this.state==='closed')return;const t=this.clock.now();if(t-this.beaten>1500)this.woke=t;this.beaten=t;const quiet=t-this.heard;
  if(this.state==='open'&&quiet>LOST)this.go('lost');if(this.left&&t-this.left>GONE)return this.end('left');if(this.state==='lost'&&quiet>GIVEUP&&t-this.woke>2500)return this.end('lost');
  this.choose(t);this.flush();for(const w of this.ways)if((w.q||t-w.asked>=this.every(w))&&this.room(w,t))this.put(w,t,[],[])}
 wake(){for(const w of this.ways)w.asked=-1e9;this.beat()}
 // good-bye is said three times, because nobody will answer it
 close(){if(this.state==='closed')return;const l=this.ways.slice(),bye=()=>{for(const w of l)w.put('{"x":1}')};bye();this.end('');this.clock.later(bye,80);this.clock.later(bye,250)}
}

// ---- web sockets, opened inside a closed-off frame. A browser tells every service on which site its page lives; from in there it says "null" ----
const inner=function(){const S={},last={},tell=(n,k,d)=>parent.postMessage([n,k,d],'*'),up=n=>S[n]&&S[n].readyState===1;
 onmessage=e=>{const [n,k,d]=e.data;if(k==='open'){let q;try{q=S[n]=new WebSocket(d,'mqtt')}catch(x){return tell(n,'close')}q.binaryType='arraybuffer';q.onopen=()=>tell(n,'open');q.onmessage=m=>tell(n,'data',m.data);q.onclose=()=>{delete S[n];delete last[n];tell(n,'close')}}
  else if(k==='send'){if(up(n))S[n].send(d)}else if(k==='last')last[n]=d;else if(k==='close'&&S[n])S[n].close()};
 // the last words have to be ready: a page that is being closed has no time to encrypt anything
 addEventListener('pagehide',()=>{for(const n in last)if(up(n))S[n].send(last[n])});tell(0,'ready')};
let box=null,ready=false,count=0;const socks=new Map(),waiting=[];
function frame(){if(box)return;box=document.createElement('iframe');box.setAttribute('sandbox','allow-scripts');box.style.display='none';box.srcdoc='<!doctype html><script>('+inner+')()<\/script>';
 addEventListener('message',e=>{if(!box||e.source!==box.contentWindow||!Array.isArray(e.data))return;const [n,k,d]=e.data;if(k==='ready'){ready=true;for(const m of waiting.splice(0))box.contentWindow.postMessage(m,'*');return}const f=socks.get(n);if(k==='close')socks.delete(n);if(f)f(k,d)});document.body.appendChild(box)}
function socket(url,f){frame();const n=++count,say=(k,d)=>{const m=[n,k,d];ready?box.contentWindow.postMessage(m,'*'):waiting.push(m)};socks.set(n,f);say('open',url);return {send:d=>say('send',d),last:d=>say('last',d),close(){socks.delete(n);say('close')}}}

// ---- a broker: the few parts of MQTT that are needed ----
const enc=new TextEncoder(),dec=new TextDecoder(),rnd=n=>crypto.getRandomValues(new U8(n)),name=n=>Array.from(rnd(n),b=>'abcdefghijklmnopqrstuvwxyz234567'[b&31]).join('');
const str=s=>{const b=enc.encode(s);return [b.length>>8,b.length&255,...b]};
function tag(type,...parts){let n=0;for(const p of parts)n+=p.length;const h=[type];let l=n;do{h.push(l&127|(l>127?128:0));l>>=7}while(l);const o=new U8(h.length+n);o.set(h);let at=h.length;for(const p of parts){o.set(p,at);at+=p.length}return o}
const KEEP=180;
class Broker{
 constructor(url,tell){Object.assign(this,{url,tell,inbox:'',up:false,joined:false,tries:0,id:1,dead:false});this.open()}
 open(){this.redo=0;this.buf=new U8(0);this.sent=this.since=clock.now();this.asked=0;const s=this.s=socket(this.url,(k,d)=>{if(s!==this.s)return;if(k==='open')this.put(tag(0x10,str('MQTT'),[4,2,0,KEEP],str(name(20))));else if(k==='data')this.read(new U8(d));else this.lost()})}
 put(d){this.sent=clock.now();this.s.send(d)}
 lost(){if(this.dead)return;const was=this.up,s=this.s;this.up=this.joined=false;this.s=null;if(s)s.close();this.redo=clock.now()+Math.min(15000,400*Math.pow(2,this.tries++))*(.7+.6*Math.random());if(was)this.tell.down(this)}
 // the one place this side listens at
 listen(at){if(this.joined&&this.inbox)this.put(tag(0xA2,this.no(),str(this.inbox)));this.inbox=at;this.up=false;if(this.joined)this.ask()}
 no(){this.id=this.id%60000+1;return [this.id>>8,this.id&255]}
 ask(){const n=this.no();this.want=n[0]<<8|n[1];this.put(tag(0x82,n,str(this.inbox),[0]))}
 post(at,d){if(this.joined)this.put(tag(0x30,str(at),d))}
 last(at,d){if(this.s)this.s.last(tag(0x30,str(at),d))}
 read(d){const b=new U8(this.buf.length+d.length);b.set(this.buf);b.set(d,this.buf.length);let p=0;for(;;){let n=0,k=0,q=p+1,c;do{if(q>=b.length||k>3){this.buf=b.subarray(p);return}c=b[q++];n|=(c&127)<<7*k++}while(c&128);if(q+n>b.length){this.buf=b.subarray(p);return}this.got(b[p],b.subarray(q,q+n));if(!this.s)return;p=q+n}}
 got(h,b){this.asked=0;const k=h>>4;
  if(k===2){if(b[1])return this.lost();this.joined=true;if(this.inbox)this.ask()}
  else if(k===9){if((b[0]<<8|b[1])!==this.want)return;if(b[2]>2)return this.lost();this.tries=0;this.up=true;this.tell.up(this)}
  else if(k===3){const n=b[0]<<8|b[1],q=2+n+(h&6?2:0);if(dec.decode(b.subarray(2,2+n))===this.inbox)this.tell.mail(this,b.slice(q))}}
 tick(t){if(this.dead)return;if(!this.s){if(t>=this.redo)this.open()}else if(!this.up){if(t-this.since>8000&&t-this.sent>4000)this.lost()}else if(this.asked){if(t-this.asked>this.wait)this.lost()}else if(t-this.sent>25000)this.check(8000)}
 // is anybody still at the other end? After a sleep of the phone a socket may look open and be dead
 check(ms){if(!this.up){this.tries=0;if(!this.s)this.redo=0;return}this.wait=ms;this.asked=clock.now();this.put(tag(0xC0))}
 close(){if(this.dead)return;if(this.joined)this.put(tag(0xE0));this.dead=true;this.up=this.joined=false;if(this.s)this.s.close();this.s=null}
}

// ---- secrets ----
const S=window.crypto&&crypto.subtle,aes=b=>S.importKey('raw',b,'AES-GCM',false,['encrypt','decrypt']),hex=b=>Array.from(b,x=>(x+256).toString(16).slice(1)).join('');
async function secrets(code){const k=await S.importKey('raw',enc.encode(code),'PBKDF2',false,['deriveBits']),b=new U8(await S.deriveBits({name:'PBKDF2',hash:'SHA-256',salt:enc.encode('meet-1'),iterations:100000},k,384));return {place:'m1/'+hex(b.subarray(0,16))+'/',key:await aes(b.subarray(16))}}
// a sealed letter: what key it is for (0: the code's, 1: the pair's own), 12 random bytes, the rest
async function seal(kind,key,s){const iv=rnd(12),d=new U8(await S.encrypt({name:'AES-GCM',iv},key,enc.encode(s))),o=new U8(13+d.length);o[0]=kind;o.set(iv,1);o.set(d,13);return o}
const unseal=async(key,d)=>dec.decode(await S.decrypt({name:'AES-GCM',iv:d.subarray(1,13)},key,d.subarray(13)));

// what the test switches do to everything that goes out
function shake(kind,f){if(T.mute&&(T.mute===kind||T.mute==='all')||T.loss&&Math.random()<T.loss)return;const d=(T.delay||0)+Math.random()*(T.jitter||0);d?setTimeout(f,d):f()}

// ---- the direct way ----
// The host makes the offers, the guest only answers and may ask for a new one. Every try has a number and a connection of its own
class Direct{
 constructor(room){Object.assign(this,{room,n:0,tries:0,at:0,pc:null,dc:null,way:null,since:0,till:0})}
 say(o){o.n=this.n;this.room.carry.send(o,true)}
 make(){this.stop();const stun=T.stun||STUN,pc=this.pc=new RTCPeerConnection({iceServers:stun.length?[{urls:stun}]:[]}),dc=this.dc=pc.createDataChannel('d',{negotiated:true,id:1,ordered:false,maxRetransmits:0});this.late=[];this.till=clock.now()+15000;
  pc.onicecandidate=e=>{if(pc===this.pc&&e.candidate)this.say({c:e.candidate.toJSON()})};
  pc.onconnectionstatechange=()=>{if(pc===this.pc&&pc.connectionState==='failed')this.fail()};
  dc.onopen=()=>{if(dc!==this.dc)return;this.since=clock.now();this.till=0;const w=this.way={name:'direct',direct:true,max:1000,rate:250,put:s=>shake('direct',()=>{if(dc.readyState==='open'&&dc.bufferedAmount<1e5)dc.send(s)})};dc.onmessage=e=>{if(w===this.way&&T.mute!=='direct'&&T.mute!=='all')this.room.carry.input(w,e.data)};this.room.carry.add(w)};
  dc.onclose=()=>{if(dc===this.dc)this.fail()};return pc}
 async offer(){this.n++;const pc=this.make(),d=await pc.createOffer();if(pc!==this.pc)return;await pc.setLocalDescription(d);if(pc===this.pc)this.say({d:{type:'offer',sdp:d.sdp}})}
 async hear(o){if(o.again){if(this.room.host&&!(this.till>clock.now())){this.tries=0;this.soon(200)}return}
  if(o.d&&!this.room.host){if(o.n<=this.n)return;this.n=o.n;const pc=this.make();await this.know(pc,o.d);const d=await pc.createAnswer();if(pc!==this.pc)return;await pc.setLocalDescription(d);if(pc===this.pc)this.say({d:{type:'answer',sdp:d.sdp}});return}
  if(o.n!==this.n||!this.pc)return;if(o.d)await this.know(this.pc,o.d);else if(o.c){if(this.late)this.late.push(o.c);else this.pc.addIceCandidate(o.c).catch(()=>{})}}
 async know(pc,d){await pc.setRemoteDescription(d);if(pc!==this.pc)return;const l=this.late||[];this.late=null;for(const c of l)pc.addIceCandidate(c).catch(()=>{})}
 stop(){const pc=this.pc,dc=this.dc,w=this.way;this.pc=this.dc=this.way=null;if(w)this.room.carry.drop(w);if(dc)try{dc.close()}catch(e){}if(pc)try{pc.close()}catch(e){}}
 // the longer it does not work, the less often it is tried. One that has worked for a while is worth a new try at once
 fail(){if(this.room.over)return;const had=this.way;if(had&&clock.now()-this.since>10000)this.tries=0;this.stop();this.till=0;if(this.room.host)this.soon([200,3000,8000,20000,45000,90000][this.tries]||180000);else if(had)this.say({again:1});this.tries++}
 soon(ms){this.at=clock.now()+ms}
 tick(t){if(this.room.over||this.room.carry.state!=='open')return;const run=p=>p.catch(e=>{fail('online direct',e);this.fail()});if(this.room.host&&this.at&&t>=this.at){this.at=0;run(this.offer())}else if(this.till&&t>this.till)this.fail();else if(this.way&&t-this.way.heard>LOST&&t-this.way.asked<1000)this.fail()}
 wake(){this.tries=0;if(!this.way&&!this.till){if(this.room.host)this.soon(200);else this.say({again:1})}}
}

// ---- a meeting, from the code to the good-bye ----
let room=null,state='',detail='';const ears={};
function say(r,s,d=''){if(r!==room||s===state&&d===detail)return;state=s;detail=d;if(ears.state)try{ears.state(s,d)}catch(e){fail('online state',e)}}
class Room{
 // patient: a guest that came by a link. The host has just sent it and may still be in another app, so keep looking for ten minutes
 constructor(host,code,patient){Object.assign(this,{host,code,patient:!!patient,phase:'',me:name(16),brokers:[],guest:'',carry:null,direct:null,over:false,first:0,since:clock.now(),dry:0,box:''});this.timer=setInterval(()=>this.tick(),BEAT)}
 async start(){say(this,this.host?'opening':'joining');if(navigator.onLine===false)return this.end('offline');
  if(this.host&&!this.code){this.pick=true;this.code=six()}await this.learn();if(this.over)return;
  const tell={up:b=>this.up(b),down:b=>this.down(b),mail:(b,d)=>{this.mail(b,d).catch(e=>fail('online mail',e))}};for(const u of T.brokers||BROKERS)this.brokers.push(new Broker(u,tell));this.go(this.host&&!this.pick?'wait':'ask')}
 async learn(){const s=await secrets(this.code);this.place=s.place;this.key=s.key}
 // ask: is the code free, or who waits under it?   wait: for a guest   pair: both have met
 go(p){this.phase=p;this.first=0;for(const b of this.brokers)b.listen(this.place+(p==='wait'?'0':this.me))}
 up(b){if(!this.first)this.first=clock.now();this.dry=0;if(this.phase==='wait'&&!this.carry)say(this,'waiting');if(this.phase==='ask')this.knock(b);if(this.carry)this.addWay(b)}
 down(b){if(b.way&&this.carry)this.carry.drop(b.way);b.way=null}
 knock(b){this.post(b,'0',{k:this.host?'who':'hi',id:this.me});this.knocked=clock.now()}
 post(b,to,m){seal(0,this.key,JSON.stringify(m)).then(d=>shake('relay',()=>{if(!this.over)b.post(this.place+to,d)}))}
 async mail(b,d){if(d.length<30||T.mute==='relay'||T.mute==='all')return;
  if(d[0]===1){const c=this.carry;if(!c)return;let s;try{s=await unseal(this.pair,d)}catch(e){return}if(b.way&&c===this.carry)c.input(b.way,s);return}
  let m;try{m=JSON.parse(await unseal(this.key,d))}catch(e){return}if(this.over||!m)return;
  if(this.host){
   if(m.k==='taken'&&this.phase==='ask'){this.phase='';this.code=six();await this.learn();if(!this.over)this.go('ask')}
   else if(m.k==='who'&&this.phase==='wait')this.post(b,m.id,{k:'taken'});
   else if(m.k==='hi'&&this.phase==='wait'){if(!this.guest)await this.meet(m.id,rnd(32));if(this.guest===m.id)for(const x of this.brokers)this.post(x,m.id,{k:'yes',s:this.raw});else if(this.guest)this.post(b,m.id,{k:'no'})}}
  else if(this.phase==='ask'){if(m.k==='no')this.end('full');else if(m.k==='yes'&&typeof m.s==='string'){this.phase='pair';await this.meet('0',Uint8Array.from(atob(m.s),c=>c.charCodeAt(0)))}}}
 // both have the pair's own key now; from here on carry does the talking
 async meet(id,raw){this.guest=id;this.raw=btoa(String.fromCharCode(...raw));this.pair=await aes(raw);if(this.over)return;this.met=clock.now();
  const c=this.carry=new Carry(clock,{state:(s,d)=>{if(c!==this.carry)return;if(s==='closed')this.end(d);else{if(s==='open'&&!this.direct&&window.RTCPeerConnection&&!T.relay){this.direct=new Direct(this);this.direct.soon(0)}say(this,s,d)}},msg:o=>{if(ears.msg)ears.msg(o)},fast:o=>{if(ears.fast)ears.fast(o)},own:o=>{if(this.direct)this.direct.hear(o).catch(e=>{fail('online direct',e);this.direct.fail()})}});
  for(const b of this.brokers)if(b.up)this.addWay(b)}
 addWay(b){const to=this.place+this.guest,key=this.pair;if(b.way)this.carry.drop(b.way);const w=b.way={name:'relay',url:b.url,direct:false,max:4000,rate:30,put:s=>{seal(1,key,s).then(d=>shake('relay',()=>b.post(to,d)))}};seal(1,key,'{"x":2}').then(d=>{if(b.way===w)b.last(to,d)});this.carry.add(w)}
 tick(){if(this.over)return;const t=clock.now();for(const b of this.brokers)b.tick(t);const any=this.brokers.some(b=>b.up);
  if(this.carry){this.carry.beat();if(this.over)return;if(this.direct)this.direct.tick(t);
   // a guest that knocked and was never heard of again makes room for the next one
   if(!this.carry.state&&t-this.met>8000){if(!this.host)return this.end('nocode');this.carry=null;this.guest='';for(const b of this.brokers)b.way=null}return}
  if(!this.phase)return;
  const been=this.first?t-this.first:0;
  if(!any){if(!this.dry)this.dry=t;const dry=t-this.dry;if(this.phase==='wait'&&dry>3000)say(this,'opening');if(this.phase==='wait'||this.patient&&been?dry>GIVEUP:t-this.since>12000&&dry>3000)this.end(navigator.onLine===false?'offline':'services');return}
  if(this.phase!=='ask')return;if(this.host){if(been>900)this.go('wait')}else if(been>(this.patient?600000:7500))this.end('nocode');else if(t-this.knocked>(been<10000?700:2500))for(const b of this.brokers)if(b.up)this.knock(b)}
 wake(){for(const b of this.brokers)b.check(1800);if(this.carry){this.carry.wake();if(this.direct)this.direct.wake()}}
 end(d){if(this.over)return;this.over=true;clearInterval(this.timer);
  // the good-byes still have to go out
  setTimeout(()=>{if(this.direct)this.direct.stop();for(const b of this.brokers)b.close()},this.carry?500:0);say(this,'closed',d);if(room===this)room=null}
 close(){if(this.over)return;if(this.carry)this.carry.close();this.end('')}
}
const six=()=>{const b=rnd(4);return String(1e6+((b[0]<<24|b[1]<<16|b[2]<<8|b[3])>>>0)%1e6).slice(1)};

// ---- when the page is left and entered again, and when the phone changes its network ----
if(window.addEventListener){const wake=()=>{if(room)room.wake()};let hid=0;addEventListener('online',wake);addEventListener('pageshow',wake);document.addEventListener('visibilitychange',()=>{const t=clock.now();if(document.hidden)hid=t;else if(t-hid>1500)wake()});
 if(navigator.connection&&navigator.connection.addEventListener)navigator.connection.addEventListener('change',wake);
 addEventListener('pagehide',()=>{const d=room&&room.direct&&room.direct.dc;if(d&&d.readyState==='open')try{d.send('{"x":2}')}catch(e){}})}

// ---- what the game sees ----
const begin=r=>{const o=room;room=r;state=detail='';if(o)o.close();if(r)r.start().catch(e=>{fail('online',e);r.end('services')})};
P.net={test:T,Carry,
 can:()=>!!(window.WebSocket&&S&&window.document),
 host(code){begin(new Room(true,/^\d{6}$/.test(code)?String(code):''))},
 join(code,patient){begin(new Room(false,String(code),patient))},
 close(){if(room)room.close()},
 send:o=>!!(room&&room.carry&&room.carry.send(o)),fast:o=>!!(room&&room.carry&&room.carry.fast(o)),
 on(what,f){ears[what]=f},
 get state(){return state},get detail(){return detail},get code(){return room?room.code:''},
 get rtt(){const w=room&&room.carry&&room.carry.way;return w?Math.round(w.rtt):0},get via(){const w=room&&room.carry&&room.carry.way;return w?w.name:''},
 // for tests and for looking into trouble: every way with its times
 info:()=>room?{state,phase:room.phase,brokers:room.brokers.map(b=>b.url+(b.up?' up':' down')),ways:room.carry?room.carry.ways.map(w=>({name:w.name,url:w.url||'',used:w===room.carry.way,rtt:Math.round(w.rtt),heard:Math.round(clock.now()-w.heard)})):[],open:room.carry?room.carry.out.length:0}:{state}};
})();
