// Two ends of one online connection without any network, in virtual time: for tests in node that must not wait.
//
//   const {a,b,tick,set,cut,sleep}=require('./fakenet')({delay:60,jitter:20,loss:.05,seed:1})
//   a.on('msg',o=>...); b.send({x:1}); b.fast({y:2}); tick(43)
//
// a (the host) and b (the guest) offer what P.net offers in the browser (design/online.md): send, fast, on, close, state, detail, rtt, via.
// They start open; with {open:false} call a.host() and b.join(a.code) first. What resends, orders, measures and switches is the same
// code as in the game: the class Carry of V2/mobile/play/net.js. Only the wires are made up.
//   tick(ms)          lets time pass; everything that falls due happens in order of time, on both sides. now() tells the time
//   set({delay,...})  changes the line. delay: ms one way, jitter: up to so many more, loss: 0 to 1, relay: ms more by the detour (60)
//   cut('direct')     that way is dead from now on, without a word. Also 'relay' and 'all'; cut('') mends everything
//   sleep(a,true)     that phone is put away: nothing runs there and what is sent to it is lost. sleep(a,false) wakes it
//   stats()           packets and letters sent so far, by either side and way
// The same seed gives the same course of events every time.
const fs=require('fs'),path=require('path'),win={Player:{fail(w,e){throw e instanceof Error?e:Error(w+': '+e)}}};
new Function('window',fs.readFileSync(process.env.NET||path.resolve(__dirname,'../../mobile/play/net.js'),'utf8'))(win);
const {Carry}=win.Player.net,BEAT=40;
module.exports=function(opt){
 const line=Object.assign({delay:40,jitter:0,loss:0,relay:60,direct:true,open:true,seed:1},opt);let t=1000,no=0,seed=line.seed*7919%2147483647||1,dead='';
 const rnd=()=>(seed=seed*16807%2147483647)/2147483647,heap=[],less=(x,y)=>x.t<y.t||x.t===y.t&&x.n<y.n;
 function at(time,who,f){const e={t:time,n:no++,who,f};let i=heap.push(e)-1;while(i){const p=i-1>>1;if(!less(e,heap[p]))break;heap[i]=heap[p];i=p}heap[i]=e}
 function pop(){const top=heap[0],e=heap.pop();if(heap.length){let i=0;for(;;){let c=2*i+1;if(c>=heap.length)break;if(c+1<heap.length&&less(heap[c+1],heap[c]))c++;if(!less(heap[c],e))break;heap[i]=heap[c];i=c}heap[i]=e}return top}
 class End{
  constructor(name){Object.assign(this,{name,ears:{},state:'',detail:'',code:'',carry:null,asleep:false,held:[],sent:{direct:0,relay:0,letters:0},test:{}})}
  say(s,d=''){if(s===this.state&&d===this.detail)return;this.state=s;this.detail=d;if(this.ears.state)this.ears.state(s,d)}
  start(){const c=this.carry=new Carry({now:()=>t,soon:f=>at(t,this,f),later:(f,ms)=>at(t+ms,this,f)},{state:(s,d)=>{if(c===this.carry)this.say(s,d)},msg:o=>this.ears.msg&&this.ears.msg(o),fast:o=>this.ears.fast&&this.ears.fast(o),own(){}});
   this.ways={relay:this.way('relay',4000,30)};c.add(this.ways.relay);if(line.direct){this.ways.direct=this.way('direct',1000,250);c.add(this.ways.direct)}
   const beat=()=>{if(c!==this.carry||c.state==='closed')return;c.beat();at(t+BEAT,this,beat)};at(t+BEAT,this,beat)}
  way(name,max,rate){return {name,direct:name==='direct',max,rate,put:s=>{this.sent[name]++;this.sent.letters+=s.length;if(dead===name||dead==='all'||rnd()<line.loss)return;const o=this.other,c=o.carry;
   at(t+line.delay+(name==='relay'?line.relay:0)+rnd()*line.jitter,null,()=>{if(!o.asleep&&c&&c===o.carry&&dead!==name&&dead!=='all')c.input(o.ways[name],s)})}}}
  can(){return true}
  host(code){this.close();this.code=code||String(1e6+Math.floor(rnd()*1e6)).slice(1);this.say('opening');at(t+100,this,()=>{if(this.state==='opening')this.say('waiting')})}
  join(code){this.close();this.say('joining');const o=this.other;at(t+3*line.delay+200,this,()=>{if(this.state!=='joining')return;if(o.state==='waiting'&&o.code===code){o.start();this.start()}else at(t+3000,this,()=>{if(this.state==='joining')this.say('closed',o.code===code&&o.carry?'full':'nocode')})})}
  close(){const c=this.carry;if(c){c.close();this.carry=null;this.say('closed','')}else if(this.state&&this.state!=='closed')this.say('closed','')}
  send(o){return !this.asleep&&!!this.carry&&this.carry.send(o)}fast(o){return !this.asleep&&!!this.carry&&this.carry.fast(o)}on(k,f){this.ears[k]=f}
  get rtt(){const w=this.carry&&this.carry.way;return w?Math.round(w.rtt):0}get via(){const w=this.carry&&this.carry.way;return w?w.name:''}
 }
 const a=new End('a'),b=new End('b');a.other=b;b.other=a;
 function tick(ms){const end=t+ms;while(heap.length&&heap[0].t<=end){const e=pop();t=Math.max(t,e.t);if(e.who&&e.who.asleep)e.who.held.push(e.f);else e.f()}t=end}
 const o={a,b,tick,now:()=>t,set:x=>{Object.assign(line,x)},cut:x=>{dead=x||''},sleep(who,on){who.asleep=!!on;if(!on){for(const f of who.held.splice(0))at(t,who,f);if(who.carry)at(t,who,()=>who.carry&&who.carry.wake())}},stats:()=>({a:Object.assign({},a.sent),b:Object.assign({},b.sent)})};
 if(line.open){a.code=b.code='123456';a.start();b.start();for(let i=0;i<200&&!(a.state==='open'&&b.state==='open'&&a.via&&b.via);i++)tick(25)}
 return o}
