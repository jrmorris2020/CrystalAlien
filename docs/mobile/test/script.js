/* Scripts: the game's compiled ActionScript 2 is turned into JavaScript when it is first needed, block by block.
   Local variables and registers become JavaScript variables, everything else is looked up on the clip the script belongs to. */
(function(){
'use strict';
const P=window.Player,{u16,s16,u32,str}=P;
const G=P.G=Object.create(null); // _global with the built-in classes; filled in stage.js
const own=Object.prototype.hasOwnProperty;

// ---- values, by ActionScript's rules where they differ from JavaScript's ----
function numx(v){if(typeof v==='boolean')return v?1:0;if(typeof v==='string'){const t=v.trim();if(/^[+-]?0x[0-9a-f]+$/i.test(t))return parseInt(t,16);return /^[+-]?(\d+\.?\d*|\.\d+)(e[+-]?\d+)?$/i.test(t)?parseFloat(t):NaN}
 if(v instanceof Date)return +v;if(v&&typeof v==='object'&&!v.$node&&own.call(v,'valueOf'))return num(v.valueOf());return NaN}
const num=v=>typeof v==='number'?v:numx(v);
const numstr=n=>Number.isInteger(n)?String(n):String(+n.toPrecision(15));
function text(v){switch(typeof v){case 'string':return v;case 'number':return numstr(v);case 'undefined':return 'undefined';case 'boolean':return v?'true':'false';case 'function':return '[type Function]'}
 if(v===null)return 'null';if(v.$node)return v.$path();if(Array.isArray(v))return v.map(text).join(',');return own.call(v,'toString')?text(v.toString()):v instanceof Date?String(v):'[object Object]'}
function add(a,b){const x=typeof a,y=typeof b;if(x==='number'&&y==='number')return a+b;if(x==='string'||y==='string'||a&&a.$node||b&&b.$node)return text(a)+text(b);return num(a)+num(b)}
function eq(a,b){if(a===b)return true;if(a==null)return b==null;if(b==null)return false;const x=typeof a,y=typeof b;if(x===y)return x==='number'&&a!==a&&b!==b;if(x==='boolean')return eq(+a,b);if(y==='boolean')return eq(a,+b);
 if(x==='number'&&y==='string')return a===numx(b);if(x==='string'&&y==='number')return numx(a)===b;return false}
const lt=(a,b)=>typeof a==='number'&&typeof b==='number'?a<b:typeof a==='string'&&typeof b==='string'?a<b:num(a)<num(b);
const type=v=>v===null?'null':v&&v.$clip?'movieclip':typeof v;
// names in the order Flash hands them out: newest first, then a clip's children from the top down
function keys(o){if(o===null||typeof o!=='object'&&typeof o!=='function')return [];if(Array.isArray(o)){const r=[];for(let i=o.length-1;i>=0;i--)if(i in o)r.push(String(i));return r}
 let k=Object.keys(o);if(o.$node){k=k.filter(n=>n[0]!=='$'&&!(o[n]&&o[n].$node&&o[n].$p===o&&o[n].$n===n)).reverse();const c=o.$c;if(c)for(let i=c.length-1;i>=0;i--)if(c[i].$n)k.push(c[i].$n);return k}return k.reverse()}
const names=o=>keys(o).reverse(); // taken from the end, one by one
const callm=(o,k,a)=>{if(o==null)return;const f=k===undefined||k===''?o:o[k];if(typeof f==='function')return f.apply(o,a)};
const callf=(T,k,a)=>{const f=find(T,k);if(typeof f==='function')return f.apply(T,a)};
const make=(F,a)=>typeof F==='function'?new F(...a):undefined;
function find(T,n){n=text(n);if(/[.:/]/.test(n))return path(T,n);const v=T[n];return v!==undefined?v:G[n]}
function path(T,n){let o=T;if(n[0]==='/'){o=P.root;n=n.slice(1)}for(const k of n.split(/[.:/]/)){if(!k)continue;if(o==null)return;o=k==='_root'||k==='_level0'?P.root:k==='..'?o._parent:k==='this'?o:o[k]!==undefined?o[k]:o===T?G[k]:undefined}return o}
function put(T,n,v){n=text(n);const i=Math.max(n.lastIndexOf('.'),n.lastIndexOf(':'));if(i<0){T[n]=v;return}const o=path(T,n.slice(0,i));if(o!=null)o[n.slice(i+1)]=v}
const H=P.H={G,num,text,add,eq,lt,type,names,callm,callf,make,find,path,put,rnd:n=>{n=num(n)|0;return n>0?Math.floor(Math.random()*n):0},time:()=>P.time(),url:(u,t)=>P.url(text(u),text(t)),
 int:v=>{v=num(v);return v===v&&Math.abs(v)<1/0?Math.trunc(v)|0:0},is:(a,F)=>typeof F==='function'&&a!=null&&typeof a==='object'&&a instanceof F};
Object.assign(P,{num,text,keys});

// ---- decoding: only what can be reached, so that jumps into odd places are no trouble ----
function pool(p){const n=u16(p),o=[];p+=2;for(let i=0;i<n;i++){const s=str(p);o.push(s[0]);p=s[1]}return o}
function func(op,p){const f={reg:[],par:[]};let s=str(p);f.name=s[0];p=s[1];let n=u16(p);p+=2;if(op===0x8E){f.two=true;f.regs=P.B[p];f.fl=u16(p+1);p+=3;while(n--){const r=P.B[p];s=str(p+1);f.par.push([r,s[0]]);p=s[1]}}else while(n--){s=str(p);f.par.push([0,s[0]]);p=s[1]}f.len=u16(p);f.p=p+2;return f}
const V8=new DataView(new ArrayBuffer(8));
function pushes(i){const B=P.B,o=[];let p=i.a;const e=p+i.l;while(p<e){const t=B[p++];if(t===0){const s=str(p);o.push(s[0]);p=s[1]}else if(t===1){V8.setUint32(0,u32(p),true);o.push(V8.getFloat32(0,true));p+=4}else if(t===2)o.push(null);else if(t===3)o.push(undefined);else if(t===4)o.push({r:B[p++]});else if(t===5)o.push(!!B[p++]);
  else if(t===6){V8.setUint32(4,u32(p),true);V8.setUint32(0,u32(p+4),true);o.push(V8.getFloat64(0,true));p+=8}else if(t===7){o.push(u32(p)|0);p+=4}else if(t===8)o.push(i.pool[B[p++]]);else if(t===9){o.push(i.pool[u16(p)]);p+=2}else throw Error('push type '+t)}return o}
function decode(p0,e0,pl,b0){const ins=new Map(),work=[[p0,pl]],lead=new Set([p0]);while(work.length){let [p,pl]=work.pop();while(p>=0&&p!==e0&&p<P.B.length&&!ins.has(p)){const op=P.B[p];let n=p+1,l=0;if(op>=128){l=u16(n);n+=2}const i={op,a:n,l,n:n+l,pool:pl};ins.set(p,i);let stop=false;
   if(op===0x88)pl=pool(i.a);else if(op===0x99){i.t=i.n+s16(i.a);lead.add(i.t);work.push([i.t,pl]);stop=true}else if(op===0x9D){i.t=i.n+s16(i.a);lead.add(i.t);lead.add(i.n);work.push([i.t,pl])}
   else if(op===0x9B||op===0x8E){i.f=func(op,i.a);i.n=i.f.p+i.f.len}else if(op===0x3E||op===0)stop=true;if(stop)break;p=i.n}}
 return {ins,lead}}

// The original's scripts start with a scrambler: a little machine on variables with unprintable names that jumps about until it
// reaches the real code, which may lie in a tag of its own. It needs no outside values, so it is run here, once, and only the
// real code is left.
function peel(p0,e0,pl){const B=P.B,vars={},fns={},st=[],odd=n=>typeof n==='string'&&n.length>0&&n.charCodeAt(0)<32;let p=p0;
 for(let turns=0;turns<100000;turns++){if(p===e0||p<0||p>=B.length)return {p:e0,pl,st:[]};const op=B[p];let n=p+1,l=0;if(op>=128){l=u16(n);n+=2}const a=n;n+=l;const k=st.length,top=st[k-1],two=st[k-2];
  if(op===0x88)pl=pool(a);
  else if(op===0x96){const v=pushes({a,l,pool:pl});if(v.some(x=>x&&typeof x==='object'))break;st.push(...v)}
  else if(op===0x17&&k)st.pop();
  else if(op===0x12&&k)st[k-1]=!top;
  else if(op===0x1C&&odd(top)&&own.call(vars,top))st[k-1]=vars[top];
  else if((op===0x1D||op===0x3C)&&k>1&&odd(two)){vars[two]=top;st.length-=2}
  else if(k>1&&(op===0x0A||op===0x0B||op===0x0C||op===0x0D||op===0x3F||op===0x0E||op===0x0F||op===0x47||op===0x48||op===0x49||op===0x67)){const x=two,y=top;st.length-=2;st.push(op===0x0A?num(x)+num(y):op===0x0B?num(x)-num(y):op===0x0C?num(x)*num(y):op===0x0D?num(x)/num(y):op===0x3F?num(x)%num(y):op===0x0E?num(x)===num(y):op===0x0F?num(x)<num(y):op===0x47?add(x,y):op===0x48?lt(x,y):op===0x49?eq(x,y):lt(y,x))}
  else if(op===0x99){p=n+s16(a);continue}
  else if(op===0x9D&&k){st.pop();p=top?n+s16(a):n;continue}
  else if(op===0x9B){const f=func(op,a);if(!odd(f.name))break;fns[f.name]=f;p=f.p+f.len;continue}
  else if(op===0x3D&&k>1&&odd(top)&&fns[top]&&!num(two)){const f=fns[top],q=peel(f.p,f.p+f.len,pl);if(B[q.p]!==0x3E||!q.st.length)break;st.length-=2;st.push(q.st[q.st.length-1])}
  else break;p=n}
 return {p,pl,st}}

// ---- one function or frame script ----
// The twin of an online match (twin.js) runs the same scripts a second time, and its turns can be taken back. For it every place
// where a script changes something is compiled with a line before it that notes the old value. JR: whether that is wanted now
let JR=false;const MOVES={push:1,pop:1,shift:1,unshift:1,splice:1,reverse:1,sort:1,sortOn:1};P.moves=MOVES;P.loose=[];
const ident=n=>/^[A-Za-z_$][\w$]*$/.test(n),dot=n=>ident(n)?'.'+n:'['+JSON.stringify(n)+']',local=n=>'v_'+n.replace(/[^\w]/g,c=>'$'+c.charCodeAt(0));
function body(b0,e0,pl,f,up){ // f: the function's head, or null for a frame script
 const real=peel(b0,e0,pl),p0=real.p;pl=real.pl;const {ins,lead}=decode(p0,e0,pl,b0),vars=new Set();let nested=false;for(const i of ins.values())if(i.op===0x9B||i.op===0x8E)nested=true;
 if(f){for(const [r,n] of f.par)if(!r)vars.add(n);
}
 const N=new Map(),scopes=f?[...up,vars]:up;let temps=0,slots=0,regs=new Set(),mode='d',first=!!f; // first: a pass before the real one, which only collects what is declared with var
 const isLocal=n=>scopes.some(s=>s.has(n));
 function run(at,E){ // works out one block with a pretend stack; what is left over goes to the next block in s0, s1 ...
  // E: what is known about the stack at its start. Constants stay known, and the names of a "for in" stay together as one entry
  const out=[],st=[];
  const lit=v=>({x:v===undefined?'undefined':typeof v==='number'?(Object.is(v,-0)?'-0':v<0?'('+v+')':String(v)):JSON.stringify(v),k:typeof v==='number'?'n':typeof v==='string'?'s':typeof v==='boolean'?'b':'u',c:true,v});
  const temp=(x,k)=>{const t='t'+temps++;out.push(t+'='+x+';');return {x:t,k,l:null,t:true}};
  E.forEach((e,i)=>{slots=Math.max(slots,i+1);st.push(e&&e.c?lit(e.v):{x:'s'+i,l:['s'+i],it:e&&e.it})});if(at===p0&&!E.length)for(const v of real.st)st.push(lit(v));
  const pop=()=>{const e=st[st.length-1];if(e&&e.it){const t=temp(e.x+'.pop()');t.next=true;return t}return st.length?st.pop():mode==='S'?temp('S.pop()'):lit(undefined)};
  const settle=q=>{for(let i=0;i<st.length;i++){const e=st[i];if(!e.c&&!e.t&&q(e))st[i]=temp(e.x,e.k)}};
  const mem=()=>settle(e=>e.m),touch=n=>settle(e=>e.l&&e.l.includes(n));
  const push=(x,k,...of)=>{const l=[];let m=false;for(const e of of){if(!e)continue;if(e.m)m=true;if(e.l)l.push(...e.l)}st.push({x,k,m,l:l.length?l:null})};
  const n=e=>e.k==='n'?e.x:'$num('+e.x+')',s=e=>e.k==='s'?e.x:'$text('+e.x+')';
  const get=name=>{ // a variable by its name
   if(name==='this')return {x:f?'this':'$T'};if(name==='_root'||name==='_level0')return {x:'$R'};if(name==='_global')return {x:'$G'};if(name==='_parent')return {x:'$T._parent',m:true};if(name==='arguments'&&f)return {x:'arguments',m:true};if(name==='undefined')return lit(undefined);if(name==='NaN'||name==='Infinity')return {x:name,k:'n',t:true};
   if(isLocal(name))return {x:local(name),l:[local(name)],m:nested||!vars.has(name)};if(/[.:/]/.test(name))return {x:'$path($T,'+JSON.stringify(name)+')',m:true};
   if(own.call(P.builtin,name))return {x:'$G'+dot(name)};return {x:'($T'+dot(name)+'??$G'+dot(name)+')',m:true}};
  const setLocal=(v,e)=>{if(JR&&f&&!first&&![...vars].some(n=>local(n)===v))P.loose.push(v);touch(v);if(nested)mem();out.push(v+'='+e.x+';')};
  const set=(name,e)=>{if(isLocal(name))setLocal(local(name),e);else{mem();out.push(/[.:/]/.test(name)?'$put($T,'+JSON.stringify(name)+','+e.x+');':note('$T',dot(name),JSON.stringify(name))+'$T'+dot(name)+'='+e.x+';')}};
  const note=(o,k,q)=>JR?'$log('+o+','+q+','+o+k+');':''; // o: the object, k: the member as code, q: its name
  const call=x=>{mem();return temp(x)};
  const args=()=>{const c=pop();if(!c.c)throw Error('unknown number of arguments');const a=[];for(let i=0;i<(c.v|0);i++)a.push(pop().x);return a};
  const reg=r=>{regs.add(r);return 'r'+r};
  const sure=a=>a.x==='this'||a.x==='$T'||a.x==='$R',member=(a,b)=>{const o=a.x[0]==='!'?'('+a.x+')':a.x;return b.c&&typeof b.v==='string'&&ident(b.v)?o+(sure(a)?'.':'?.')+b.v:o+(sure(a)?'':'?.')+'['+b.x+']'};
  let p=at,term=null;
  for(;;){if(p!==at&&lead.has(p)){term=['go',p];break}const i=ins.get(p);if(!i){term=['ret'];break}let a,b,c;
   switch(i.op){
    case 0:term=['ret'];break;
    case 0x04:mem();out.push('$T.nextFrame();');break;case 0x05:mem();out.push('$T.prevFrame();');break;case 0x06:mem();out.push('$T.play();');break;case 0x07:mem();out.push('$T.stop();');break;case 0x09:out.push('$H.silence();');break;
    case 0x0A:b=pop();a=pop();push('('+n(a)+'+'+n(b)+')','n',a,b);break;
    case 0x0B:b=pop();a=pop();push('('+n(a)+'-'+n(b)+')','n',a,b);break;
    case 0x0C:b=pop();a=pop();push('('+n(a)+'*'+n(b)+')','n',a,b);break;
    case 0x0D:b=pop();a=pop();push('('+n(a)+'/'+n(b)+')','n',a,b);break;
    case 0x3F:b=pop();a=pop();push('('+n(a)+'%'+n(b)+')','n',a,b);break;
    case 0x0E:b=pop();a=pop();push('('+n(a)+'==='+n(b)+')','b',a,b);break;
    case 0x0F:b=pop();a=pop();push('('+n(a)+'<'+n(b)+')','b',a,b);break;
    case 0x10:b=pop();a=pop();push('!!('+a.x+'&&'+b.x+')','b',a,b);break;case 0x11:b=pop();a=pop();push('!!('+a.x+'||'+b.x+')','b',a,b);break;
    case 0x12:a=pop();push('!'+a.x,'b',a);if(a.end)st[st.length-1].end=-a.end;break;
    case 0x13:b=pop();a=pop();push('('+s(a)+'==='+s(b)+')','b',a,b);break;
    case 0x14:a=pop();push(s(a)+'.length','n',a);break;
    case 0x17:a=pop();break;
    case 0x18:a=pop();push('$int('+a.x+')','n',a);break;
    case 0x1C:a=pop();if(a.c)st.push(get(P.text(a.v)));else push('$find($T,'+a.x+')','',a,{m:true});break;
    case 0x1D:b=pop();a=pop();if(a.c)set(P.text(a.v),b);else{mem();out.push('$put($T,'+a.x+','+b.x+');')}break;
    case 0x21:b=pop();a=pop();push('('+s(a)+'+'+s(b)+')','s',a,b);break;
    case 0x22:b=pop();a=pop();push('$H.prop($T,'+a.x+','+b.x+')','',a,b,{m:true});break;
    case 0x23:c=pop();b=pop();a=pop();mem();out.push('$H.prop($T,'+a.x+','+b.x+','+c.x+');');break;
    case 0x26:pop();break;
    case 0x30:a=pop();st.push(temp('$H.rnd('+a.x+')','n'));break;
    case 0x34:push('$H.time()','n',{m:true});break;
    case 0x3A:b=pop();a=pop();mem();out.push(JR?'$o='+a.x+';$k='+b.x+';if($o!=null){$log($o,$k,$o[$k]);delete $o[$k];}':'$o='+a.x+';if($o!=null)delete $o['+b.x+'];');push('true','b');break;
    case 0x3B:a=pop();mem();out.push(a.c&&isLocal(a.v)?local(a.v)+'=undefined;':note('$T','['+a.x+']',a.x)+'delete $T['+a.x+'];');push('true','b');break;
    case 0x3C:b=pop();a=pop();if(!a.c){if(f)throw Error('var with a made-up name');mem();out.push(note('$T','['+a.x+']',a.x)+'$T['+a.x+']='+b.x+';');break}if(f){vars.add(P.text(a.v));setLocal(local(P.text(a.v)),b)}else{mem();const k=dot(P.text(a.v));out.push(note('$T',k,JSON.stringify(P.text(a.v)))+'$T'+k+'='+b.x+';')}break;
    case 0x41:a=pop();if(f&&a.c)vars.add(P.text(a.v));if(!f)out.push('if(!('+a.x+' in $T)){'+note('$T','['+a.x+']',a.x)+'$T['+a.x+']=undefined;}');break;
    case 0x3D:{a=pop();const v=args();if(a.c){const q=P.text(a.v),g=get(q);st.push(call(g.x[0]==='('?g.x+'?.call($T'+(v.length?','+v.join():'')+')':g.x+'?.('+v.join()+')'))}else st.push(call('$H.callf($T,'+a.x+',['+v+'])'));break}
    case 0x52:{b=pop();a=pop();const v=args();if(JR&&b.c&&own.call(MOVES,b.v)){st.push(call('$mut('+a.x+','+b.x+',['+v+'])'));break}st.push(call(b.c&&b.v!==undefined&&b.v!==''?member(a,b)+'?.('+v.join()+')':'$H.callm('+a.x+','+b.x+',['+v+'])'));break}
    case 0x40:{a=pop();const v=args(),q=a.c?P.text(a.v):null;st.push(q==='Object'&&!v.length?temp('{}'):q==='Array'&&!v.length?temp('[]'):call('$make('+(a.c?get(q).x:'$find($T,'+a.x+')')+',['+v+'])'));break}
    case 0x53:{b=pop();a=pop();const v=args();st.push(call('$make('+(b.c&&(b.v===undefined||b.v==='')?a.x:member(a,b))+',['+v+'])'));break}
    case 0x3E:a=pop();term=['ret',a.x];break;
    case 0x42:{const v=args();st.push(temp('['+v+']'));break}
    case 0x43:{const k=pop(),v=[];if(!k.c)throw Error('unknown number of members');for(let j=0;j<(k.v|0);j++){const x=pop(),q=pop();v.push('['+q.x+']:'+x.x)}st.push(temp('{'+v+'}'));break}
    case 0x44:a=pop();push('$H.type('+a.x+')','s',a);break;
    case 0x55:case 0x46:{a=pop();if(mode==='S')throw Error('for in, in a tangle');const k='s'+st.length;touch(k);out.push(k+'=$H.names('+(i.op===0x55?a.x:'$find($T,'+a.x+')')+');');slots=Math.max(slots,st.length+1);st.push({x:k,l:[k],it:true});break}
    case 0x47:b=pop();a=pop();if(a.k==='n'&&b.k==='n')push('('+a.x+'+'+b.x+')','n',a,b);else if(a.k==='s'||b.k==='s')push('('+s(a)+'+'+s(b)+')','s',a,b);else push('$add('+a.x+','+b.x+')','',a,b);break;
    case 0x48:b=pop();a=pop();push(a.k==='n'&&b.k==='n'?'('+a.x+'<'+b.x+')':'$lt('+a.x+','+b.x+')','b',a,b);break;
    case 0x67:b=pop();a=pop();push(a.k==='n'&&b.k==='n'?'('+a.x+'>'+b.x+')':'$lt('+b.x+','+a.x+')','b',a,b);break;
    case 0x49:b=pop();a=pop();if(a.c&&a.v==null)push('('+b.x+'==null)','b',b);else if(b.c&&b.v==null)push('('+a.x+'==null)','b',a);else push('$eq('+a.x+','+b.x+')','b',a,b);if(a.next||b.next)st[st.length-1].end=1;break;
    case 0x66:b=pop();a=pop();push('('+a.x+'==='+b.x+')','b',a,b);break;
    case 0x4A:a=pop();push(n(a),'n',a);break;case 0x4B:a=pop();push(s(a),'s',a);break;
    case 0x4C:a=pop();if(!a.c&&!a.t&&!/^[\w$]+$/.test(a.x))a=temp(a.x,a.k);st.push(a,Object.assign({},a));break;
    case 0x4D:b=pop();a=pop();st.push(b,a);break;
    case 0x4E:b=pop();a=pop();push(member(a,b),'',a,b,{m:true});break;
    case 0x4F:c=pop();b=pop();a=pop();mem();if(JR){const o=sure(a)?a.x:'$o',known=b.c&&typeof b.v==='string',k=known&&ident(b.v)?'.'+b.v:'['+(b.c?b.x:'$k')+']',q=b.c?b.x:'$k',w=known&&b.v==='length'?'$log('+o+',"length");':note(o,k,q),x=w+o+k+'='+c.x+';';
     out.push((sure(a)?'':'$o='+a.x+';')+(b.c?'':'$k='+b.x+';')+(sure(a)?x:'if($o!=null){'+x+'}'));break}{const k=b.c&&typeof b.v==='string'&&ident(b.v)?'.'+b.v:'['+b.x+']';out.push(sure(a)?a.x+k+'='+c.x+';':'$o='+a.x+';if($o!=null)$o'+k+'='+c.x+';')}break;
    case 0x50:a=pop();push('('+n(a)+'+1)','n',a);break;case 0x51:a=pop();push('('+n(a)+'-1)','n',a);break;
    case 0x54:b=pop();a=pop();push('$H.is('+a.x+','+b.x+')','b',a,b);break;
    case 0x60:b=pop();a=pop();push('('+n(a)+'&'+n(b)+')','n',a,b);break;case 0x61:b=pop();a=pop();push('('+n(a)+'|'+n(b)+')','n',a,b);break;case 0x62:b=pop();a=pop();push('('+n(a)+'^'+n(b)+')','n',a,b);break;
    case 0x63:b=pop();a=pop();push('('+n(a)+'<<'+n(b)+')','n',a,b);break;case 0x64:b=pop();a=pop();push('('+n(a)+'>>'+n(b)+')','n',a,b);break;case 0x65:b=pop();a=pop();push('('+n(a)+'>>>'+n(b)+')','n',a,b);break;
    case 0x81:mem();out.push('$T.$goto('+(u16(i.a)+1)+',false);');break;
    case 0x8C:mem();out.push('$T.gotoAndStop('+JSON.stringify(str(i.a)[0])+');');break;
    case 0x9F:{a=pop();const fl=P.B[i.a];mem();out.push('$T.gotoAnd'+(fl&1?'Play':'Stop')+'('+a.x+');');break}
    case 0x83:{const u=str(i.a),t=str(u[1]);out.push('$H.url('+JSON.stringify(u[0])+','+JSON.stringify(t[0])+');');break}
    case 0x9A:b=pop();a=pop();out.push('$H.url('+a.x+','+b.x+');');break;
    case 0x87:{const r=reg(P.B[i.a]);a=pop();touch(r);out.push(r+'='+a.x+';');st.push(a.c||a.t?a:{x:r,k:a.k,l:[r]});break}
    case 0x88:break;
    case 0x96:for(const v of pushes(i))st.push(v&&typeof v==='object'?{x:reg(v.r),l:['r'+v.r]}:lit(v));break;
    case 0x99:term=['go',i.t];break;
    case 0x9D:a=pop();if(a.c)term=['go',a.v?i.t:i.n];else term=i.t===i.n?['go',i.n]:['if',a.x,i.t,i.n,a.end];break;
    case 0x9B:case 0x8E:{const x=first?'0':fn(i.f,i.pool,scopes);if(i.f.name){if(f&&!isLocal(i.f.name))vars.add(i.f.name);set(i.f.name,{x})}else st.push(temp(x));break}
    default:throw Error('script instruction 0x'+i.op.toString(16));
   }
   if(term)break;p=i.n}
  if(term[0]==='if'&&!/^t\d+$/.test(term[1])&&st.length){const t=temp(term[1],'b');term[1]=t.x}
  if(term[0]==='ret')return {c:out.join(''),t:term};
  if(mode==='S'){for(const e of st)out.push('S.push('+e.x+');');return {c:out.join(''),t:term,E:[[],[]]}}
  for(let i=0;i<st.length;i++)if(!st[i].c&&!st[i].t&&st[i].x!=='s'+i)st[i]=temp(st[i].x);st.forEach((e,i)=>{if(e.x!=='s'+i)out.push('s'+i+'='+e.x+';')});slots=Math.max(slots,st.length);
  const left=st.map(e=>e.c?{c:true,v:e.v}:e.it?{it:true}:null),less=left.length&&left[left.length-1]&&left[left.length-1].it?left.slice(0,-1):left; // less: the names have run out
  return {c:out.join(''),t:term,E:[term[4]===1?less:left,term[4]===-1?less:left]}}
 // every block that can be reached, each with the depth of the pretend stack it starts at
 for(;;){N.clear();temps=slots=0;const work=[[p0,[]]];let clash=false;while(work.length&&!clash){let [p,E]=work.pop();const had=N.get(p);
   if(had){if(had.at.length!==E.length){clash=true;break}let news=false;const m=had.at.map((e,i)=>{const q=E[i];if(!e)return e;if(q&&e.c===q.c&&e.it===q.it&&Object.is(e.v,q.v))return e;if(e.it||q&&q.it)clash=true;news=true;return null});if(!news||clash)continue;E=m}
   const b=run(p,E);b.at=E;N.set(p,b);const t=b.t;if(t[0]==='go')work.push([t[1],b.E[0]]);else if(t[0]==='if')work.push([t[2],b.E[0]],[t[3],b.E[1]])}if(clash)mode='S';else if(first)first=false;else break}
 const code=shape(N,p0),d=[];
 for(let i=0;i<temps;i++)d.push('t'+i);for(let i=0;i<slots&&mode==='d';i++)d.push('s'+i);if(f)for(const v of vars)if(!f.par.some(q=>!q[0]&&q[1]===v))d.push(local(v));
 const pre=[];if(f){const R=[];if(f.two){let r=1;for(const [bit,x] of [[1,'this'],[4,'arguments'],[16,'undefined'],[64,'$R'],[128,'$T._parent'],[256,'$G']])if(f.fl&bit){R[r]=x;r++}}for(const r of regs){const q=f.par.findIndex(z=>z[0]===r);if(q>=0)continue;d.push('r'+r+(R[r]?'='+R[r]:''))}}else for(const r of regs)d.push('r'+r);
 d.push('$o');if(JR)d.push('$k');if(mode==='S')d.push('S=[]');return 'var '+d.join()+';'+code}
function fn(f,pl,up){const par=f.par.map(([r,n])=>r?'r'+r:local(n));return 'function('+par.join()+'){'+body(f.p,f.p+f.len,pl,f,up)+'}'}

// ---- from jumps to loops and ifs ----
function shape(N,entry){const post=[],seen=new Set([entry]),st=[[entry,0]],suc=n=>{const t=N.get(n).t;return t[0]==='go'?[t[1]]:t[0]==='if'?t[2]===t[3]?[t[2]]:[t[2],t[3]]:[]};
 while(st.length){const q=st[st.length-1],s=suc(q[0]);if(q[1]<s.length){const m=s[q[1]++];if(!seen.has(m)){seen.add(m);st.push([m,0])}}else{post.push(q[0]);st.pop()}}
 const ord=post.reverse(),no=new Map(ord.map((n,i)=>[n,i])),pre=new Map(ord.map(n=>[n,[]]));for(const n of ord)for(const m of suc(n))pre.get(m).push(n);
 const id=new Map([[entry,entry]]);const meet=(a,b)=>{while(a!==b){while(no.get(a)>no.get(b))a=id.get(a);while(no.get(b)>no.get(a))b=id.get(b)}return a};
 for(let ch=true;ch;){ch=false;for(const n of ord){if(n===entry)continue;let d;for(const q of pre.get(n))if(id.has(q))d=d===undefined?q:meet(d,q);if(id.get(n)!==d){id.set(n,d);ch=true}}}
 const dom=(a,b)=>{for(;;){if(a===b)return true;if(b===entry)return false;b=id.get(b)}},loop=new Set(),merge=new Set();let odd=false;
 for(const n of ord){let k=0;for(const q of pre.get(n))if(no.get(q)>=no.get(n)){if(dom(n,q))loop.add(n);else odd=true}else k++;if(k>1)merge.add(n)}
 if(odd){let o='var $p=0;$L:for(;;)switch($p){';for(const n of ord){const b=N.get(n),t=b.t;o+='case '+no.get(n)+':'+b.c+(t[0]==='ret'?'return '+(t[1]||'')+';':t[0]==='go'?'$p='+no.get(t[1])+';continue $L;':'$p='+t[1]+'?'+no.get(t[2])+':'+no.get(t[3])+';continue $L;')}return o+'}'}
 const kids=new Map(ord.map(n=>[n,[]]));for(const n of ord)if(n!==entry)kids.get(id.get(n)).push(n);
 const jump=(a,b)=>no.get(b)<=no.get(a)?'continue L'+no.get(b)+';':merge.has(b)?'break B'+no.get(b)+';':tree(b);
 function tree(n){const m=kids.get(n).filter(k=>merge.has(k)).sort((a,b)=>no.get(b)-no.get(a)),b=N.get(n),t=b.t;
  let o=b.c;if(t[0]==='ret')o+='return '+(t[1]||'')+';';else if(t[0]==='go')o+=jump(n,t[1]);else{const x=jump(n,t[2]),y=jump(n,t[3]);o+='if('+t[1]+'){'+x+'}else{'+y+'}'}
  for(let i=m.length-1;i>=0;i--)o='B'+no.get(m[i])+':{'+o+'}'+tree(m[i]);
  return loop.has(n)?'L'+no.get(n)+':for(;;){'+o+'}':o}
 return tree(entry)}

// a frame script or clip event as a function of its clip
const done=new Map(),head='var {G:$G,num:$num,text:$text,add:$add,eq:$eq,lt:$lt,find:$find,path:$path,put:$put,make:$make,int:$int}=$H,$R=$H.root;';
P.source=(p,l)=>body(p,p+l,[],null,[]);
P.noted=(p,l)=>{JR=true;try{return new Function('$H',head.replace('int:$int}','int:$int,log:$log,mut:$mut}')+'return function($T){'+body(p,p+l,[],null,[])+'}\n//# sourceURL=twin-'+p+'.js')}finally{JR=false}};
P.script=(p,l)=>{let f=done.get(p);if(!f){let src='';try{src=head+'return function($T){'+body(p,p+l,[],null,[])+'}\n//# sourceURL=script-'+p+'.js';f=new Function('$H',src)(H)}catch(e){fail('script at '+p,e);f=()=>{}}done.set(p,f)}return f};
const fail=P.fail;
P.builtin={};
})();
