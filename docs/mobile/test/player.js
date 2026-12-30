/* The browser player for CrystAlien Conflict. It reads the game file packed by src/web.py, turns its scripts into JavaScript
   and draws its timelines on a canvas. It knows what this one game uses and nothing else of Flash.
   Parts: reading, shapes and texts, scripts, timelines, drawing, sound, the scripts' own classes, input and clock. */
(function(){
'use strict';
const P=window.Player={errors:[]};
const fail=(w,e)=>{const t=w+': '+(e&&e.stack?String(e.stack).split('\n').slice(0,4).join(' | '):e);if(P.errors.length<40&&!P.errors.includes(t)){P.errors.push(t);console.error(t)}};

// ---- reading ----
function inflate(s,size){
 const o=new Uint8Array(size);let p=0,bit=0,nb=0,q=0;
 const bits=k=>{while(nb<k){bit|=(s[p++]|0)<<nb;nb+=8}const v=bit&((1<<k)-1);bit>>>=k;nb-=k;return v};
 const table=l=>{const c=new Uint16Array(16),nx=new Uint16Array(16),T=new Uint16Array(32768);for(let i=0;i<l.length;i++)c[l[i]]++;c[0]=0;for(let i=1,x=0;i<16;i++){x=(x+c[i-1])<<1;nx[i]=x}
  for(let i=0;i<l.length;i++){const n=l[i];if(!n)continue;let x=nx[n]++,r=0;for(let j=0;j<n;j++){r=r<<1|x&1;x>>=1}for(;r<32768;r+=1<<n)T[r]=i<<4|n}return T};
 const sym=T=>{while(nb<15){bit|=(s[p++]|0)<<nb;nb+=8}const e=T[bit&32767];bit>>>=e&15;nb-=e&15;return e>>4};
 const LB=[3,4,5,6,7,8,9,10,11,13,15,17,19,23,27,31,35,43,51,59,67,83,99,115,131,163,195,227,258],LX=[0,0,0,0,0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3,4,4,4,4,5,5,5,5,0],DB=[1,2,3,4,5,7,9,13,17,25,33,49,65,97,129,193,257,385,513,769,1025,1537,2049,3073,4097,6145,8193,12289,16385,24577],DX=[0,0,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,9,10,10,11,11,12,12,13,13];
 for(let last=0;!last;){last=bits(1);const t=bits(2);
  if(t===0){p-=nb>>3;bit=nb=0;const n=s[p]|s[p+1]<<8;p+=4;o.set(s.subarray(p,p+n),q);p+=n;q+=n;continue}
  let L,D;if(t===1){const l=new Uint8Array(288);l.fill(8,0,144);l.fill(9,144,256);l.fill(7,256,280);l.fill(8,280);L=table(l);D=table(new Uint8Array(30).fill(5))}
  else{const hl=bits(5)+257,hd=bits(5)+1,hc=bits(4)+4,cl=new Uint8Array(19);[16,17,18,0,8,7,9,6,10,5,11,4,12,3,13,2,14,1,15].slice(0,hc).forEach(i=>cl[i]=bits(3));const C=table(cl),l=new Uint8Array(hl+hd);
   for(let i=0;i<hl+hd;){const c=sym(C);if(c<16)l[i++]=c;else{let v=0,n;if(c===16){v=l[i-1];n=3+bits(2)}else n=c===17?3+bits(3):11+bits(7);while(n--)l[i++]=v}}L=table(l.subarray(0,hl));D=table(l.subarray(hl))}
  for(;;){const c=sym(L);if(c<256)o[q++]=c;else if(c===256)break;else{const n=LB[c-257]+bits(LX[c-257]),e=sym(D),d=DB[e]+bits(DX[e]);for(let i=0;i<n;i++,q++)o[q]=o[q-d]}}}
 return o}

let B,V; // the game's tags, and a view of them
const u16=p=>B[p]|B[p+1]<<8,s16=p=>u16(p)<<16>>16,u32=p=>(B[p]|B[p+1]<<8|B[p+2]<<16|B[p+3]<<24)>>>0,dec=new TextDecoder();
const str=p=>{let e=p;while(B[e])e++;return [dec.decode(B.subarray(p,e)),e+1]};
class Bits{constructor(p){this.p=p;this.b=0}
 u(n){let r=0;while(n>0){const k=Math.min(n,8-this.b);r=r*(1<<k)+(B[this.p]>>(8-this.b-k)&(1<<k)-1);this.b+=k;n-=k;if(this.b===8){this.b=0;this.p++}}return r}
 s(n){if(!n)return 0;const v=this.u(n);return v>=2**(n-1)?v-2**n:v}
 al(){if(this.b){this.b=0;this.p++}}
 b8(){this.al();return B[this.p++]}
 b16(){this.al();this.p+=2;return u16(this.p-2)}
 b32(){this.al();this.p+=4;return u32(this.p-4)}
 fx(){this.al();this.p+=4;return V.getInt32(this.p-4,true)/65536}
 rect(){this.al();const n=this.u(5),r=[this.s(n)/20,this.s(n)/20,this.s(n)/20,this.s(n)/20];this.al();return r} // left right top bottom
 mat(){this.al();let a=1,b=0,c=0,d=1,n;if(this.u(1)){n=this.u(5);a=this.s(n)/65536;d=this.s(n)/65536}if(this.u(1)){n=this.u(5);b=this.s(n)/65536;c=this.s(n)/65536}n=this.u(5);const e=this.s(n)/20,f=this.s(n)/20;this.al();return [a,b,c,d,e,f]}
 cx(al){this.al();const ad=this.u(1),mu=this.u(1),n=this.u(4),r=[1,1,1,1,0,0,0,0],k=al?4:3;if(mu)for(let i=0;i<k;i++)r[i]=this.s(n)/256;if(ad)for(let i=0;i<k;i++)r[4+i]=this.s(n);this.al();return r}
 rgb(){this.al();this.p+=3;return [B[this.p-3],B[this.p-2],B[this.p-1],255]}
 rgba(){this.al();this.p+=4;return [B[this.p-4],B[this.p-3],B[this.p-2],B[this.p-1]]}}
const defs=[],exportsBy=Object.create(null);
function* tags(p,e){while(p<e){const h=u16(p);p+=2;let l=h&63;if(l===63){l=u32(p);p+=4}yield [h>>6,p,l];p+=l;if(h>>6===0)break}}

// ---- pictures: sheets that the browser decodes itself, found by the picture's number ----
const canvas=(w,h)=>{const c=document.createElement('canvas');c.width=Math.max(1,w);c.height=Math.max(1,h);return c};
const pics=[],sheets=[],packs={},gone=canvas(1,1);
class Sheet{constructor(url,w,h,set){this.url=url;this.w=w;this.h=h;this.set=set;this.img=null;this.ok=false;this.used=false}
 // true once it can be drawn; the first call starts the decoding
 ready(){if(this.ok)return this.used=true;if(!this.url){P.want=this.set;return false}if(!this.img){const i=this.img=new Image();i.onload=()=>{const d=()=>{if(this.img!==i)return;this.ok=true;P.dirty=true;for(const f of this.wait||[])f();this.wait=null};i.decode?i.decode().then(d,d):d()};i.onerror=()=>fail('picture sheet',this.url);i.src=this.url}return false}
 then(f){if(this.ready())f();else(this.wait=this.wait||[]).push(f)}}
// without its data a pack only says what there is; the sheets wait for fillPack. set: 'fine' for the upscaled pictures, 'retro' for the 16-bit ones
function addPack(js,buf,base,set){const n=sheets.length,l=js.sheets.map(q=>new Sheet(null,q[2],q[3],set));sheets.push(...l);l.id=js.id;if(set)packs[set]=l;if(buf)fillPack(l,js,buf,base);
 for(const i in js.pics){const [s,x,y,w,h,full]=js.pics[i];pics[i]={s:sheets[s+n],x,y,w,h,full}}return l}
function fillPack(l,js,buf,base){if(l.id!==js.id)throw Error('pictures of another version');js.sheets.forEach(([at,n],i)=>{const s=l[i];if(s.url)return;s.url=URL.createObjectURL(new Blob([new Uint8Array(buf,base+at,n)],{type:'image/webp'}));if(s.wait)s.ready()})}
// Lets go of a set, sheet by sheet, once nothing on the screen shows it any more: unpacked, the large one can fill a quarter of a
// gigabyte. True when nothing is left; recall says that the set is wanted again and has to be loaded once more
function shed(set){let n=0;for(const s of packs[set])if(s.used){s.used=false;n++}else if(s.img!==gone){if(s.url)URL.revokeObjectURL(s.url);s.url=null;s.img=gone;s.ok=true}return !n}
function recall(set){for(const s of packs[set])if(s.img===gone){s.img=null;s.ok=false}}
const blit=(C,p,u,v,w,h,x,y,W,H)=>C.drawImage(p.s.img,p.x+u,p.y+v,w,h,x,y,W,H); // a piece of a picture
function readPack(buf){const v=new DataView(buf),n=v.getUint32(4,true);if(v.getUint32(0,true)!==0x31434143)throw Error('not a game pack');const js=JSON.parse(new TextDecoder().decode(new Uint8Array(buf,8,n)));if(js.rules)P.rules=js.rules;P.made=js.made||0;return [js,8+n]}

// ---- shapes ----
const mul=(m,n)=>[m[0]*n[0]+m[2]*n[1],m[1]*n[0]+m[3]*n[1],m[0]*n[2]+m[2]*n[3],m[1]*n[2]+m[3]*n[3],m[0]*n[4]+m[2]*n[5]+m[4],m[1]*n[4]+m[3]*n[5]+m[5]];
const inv=m=>{const d=m[0]*m[3]-m[1]*m[2];if(!d)return null;return [m[3]/d,-m[1]/d,-m[2]/d,m[0]/d,(m[2]*m[5]-m[3]*m[4])/d,(m[1]*m[4]-m[0]*m[5])/d]};
const dom=m=>{const d=new DOMMatrix();d.a=m[0];d.b=m[1];d.c=m[2];d.d=m[3];d.e=m[4];d.f=m[5];return d};
function gradient(r,v,t){const m=r.mat(),h=r.b8(),st=[];for(let i=0;i<(h&15);i++){const o=r.b8()/255;st.push([o,v>2?r.rgba():r.rgb()])}let fo=0;if(t===0x13){r.p+=2;fo=V.getInt16(r.p-2,true)/256}return {t:t===0x10?'lin':'rad',m,st,spread:h>>6,fo}}
function fillStyle(r,v){const t=r.b8();if(t===0)return {t:'rgb',c:v>2?r.rgba():r.rgb()};if(t===0x10||t===0x12||t===0x13)return gradient(r,v,t);
 const id=r.b16(),m=r.mat();return {t:'pic',id,m:[m[0]/20,m[1]/20,m[2]/20,m[3]/20,m[4],m[5]],rep:!(t&1),smooth:t<0x42}}
function lineStyle(r,v){const w=r.b16()/20;if(v<4)return {w,c:v>2?r.rgba():r.rgb(),cap:0,join:0};
 const f=r.b8(),g=r.b8(),join=f>>4&3,cap=f>>6;let lim=3;if(join===2)lim=r.b16()/256;const s={w,cap,join,lim,ns:!!(f&4&&f&2)};if(f&8)s.f=fillStyle(r,v);else s.c=r.rgba();return s}
// edges per fill and line, chained into closed outlines
function edges(r,nf,nl,styles){const out=[];let F=new Map(),Ls=new Map(),x=0,y=0,f0=0,f1=0,ln=0,fo=0,lo=0;
 const add=(M,k,e)=>{let l=M.get(k);if(!l)M.set(k,l=[]);l.push(e)};
 for(;;){if(r.u(1)){let e;if(r.u(1)){const n=r.u(4)+2;let dx=0,dy=0;if(r.u(1)){dx=r.s(n);dy=r.s(n)}else if(r.u(1))dy=r.s(n);else dx=r.s(n);e=[x,y,null,null,x+dx,y+dy]}
   else{const n=r.u(4)+2,cx=x+r.s(n),cy=y+r.s(n),ax=cx+r.s(n),ay=cy+r.s(n);e=[x,y,cx,cy,ax,ay]}
   x=e[4];y=e[5];if(f1)add(F,f1+fo,e);if(f0)add(F,f0+fo,[e[4],e[5],e[2],e[3],e[0],e[1]]);if(ln)add(Ls,ln+lo,e)}
  else{const fl=r.u(5);if(!fl)break;if(fl&1){const n=r.u(5);x=r.s(n);y=r.s(n)}if(fl&2)f0=r.u(nf);if(fl&4)f1=r.u(nf);if(fl&8)ln=r.u(nl);
   if(fl&16){out.push([F,Ls]);F=new Map();Ls=new Map();[fo,lo]=styles();r.al();nf=r.u(4);nl=r.u(4)}}}
 out.push([F,Ls]);return out}
const near=v=>v/20;
function trace(l,closed,p=new Path2D()){if(closed){const at=new Map();l.forEach((e,i)=>{const k=e[0]+','+e[1];(at.get(k)||at.set(k,[]).get(k)).push(i)});const used=new Uint8Array(l.length);
  for(let i=0;i<l.length;i++){if(used[i])continue;let e=l[i];used[i]=1;const sx=e[0],sy=e[1];p.moveTo(near(sx),near(sy));for(;;){if(e[2]===null)p.lineTo(near(e[4]),near(e[5]));else p.quadraticCurveTo(near(e[2]),near(e[3]),near(e[4]),near(e[5]));if(e[4]===sx&&e[5]===sy)break;const c=at.get(e[4]+','+e[5]);let j=-1;if(c)while(c.length){const q=c.pop();if(!used[q]){j=q;break}}if(j<0)break;used[j]=1;e=l[j]}p.closePath()}}
 else{let x,y;for(const e of l){if(e[0]!==x||e[1]!==y)p.moveTo(near(e[0]),near(e[1]));if(e[2]===null)p.lineTo(near(e[4]),near(e[5]));else p.quadraticCurveTo(near(e[2]),near(e[3]),near(e[4]),near(e[5]));x=e[4];y=e[5]}}
 return p}
function rectOf(l){ // four straight sides of an upright rectangle, or null
 if(l.length!==4||l.some(e=>e[2]!==null||e[0]!==e[4]&&e[1]!==e[5]))return null;const xs=l.map(e=>e[0]),ys=l.map(e=>e[1]),r=[Math.min(...xs),Math.min(...ys),Math.max(...xs),Math.max(...ys)];return r[0]<r[2]&&r[1]<r[3]?r.map(near):null}
// The nearest whole dot of the screen. Two things side by side work out the place where they meet each in its own way, and may differ in
// the last digit: exactly between two dots, as a phone's map is at every twentieth step, one would go up and the other down, with a line
// of light between them. So the border is a hair beside the middle
const dot=v=>Math.floor(v+.500001);
// a frame made of upright lines, its corners on whole dots of the screen
function snapped(l,m){const p=new Path2D(),a=x=>dot(m[0]*x+m[4]),b=y=>dot(m[3]*y+m[5]);trace(l,true,{moveTo:(x,y)=>p.moveTo(a(x),b(y)),lineTo:(x,y)=>p.lineTo(a(x),b(y)),closePath:()=>p.closePath()});return p}
function layers(E,FS,LS){const o=[];for(const [F,Ls] of E){for(const k of [...F.keys()].sort((a,b)=>a-b)){const s=FS[k-1];if(!s||s.t==='pic'&&s.id===65535)continue;const l=F.get(k),q=rectOf(l);o.push({f:s,rect:q,up:!q&&l.every(e=>e[2]===null&&(e[0]===e[4]||e[1]===e[5])),l,get path(){delete this.path;return this.path=q?(()=>{const p=new Path2D();p.rect(q[0],q[1],q[2]-q[0],q[3]-q[1]);return p})():trace(l,true)}})}
  for(const k of [...Ls.keys()].sort((a,b)=>a-b)){const s=LS[k-1];if(s){const l=Ls.get(k);o.push({s,get path(){delete this.path;return this.path=trace(l,false)}})}}}return o}
function shape(id){const d=defs[id];if(d.shape)return d.shape;const v={2:1,22:2,32:3,83:4}[d.c],r=new Bits(d.p+2),bd=r.rect();if(v===4){r.rect();r.b8()}const FS=[],LS=[];
 const styles=()=>{const at=[FS.length,LS.length];let n=r.b8();if(n===255&&v>1)n=r.b16();while(n--)FS.push(fillStyle(r,v));n=r.b8();if(n===255)n=r.b16();while(n--)LS.push(lineStyle(r,v));return at};styles();r.al();const nf=r.u(4),nl=r.u(4);
 return d.shape={b:bd,o:layers(edges(r,nf,nl,styles),FS,LS)}}
// shapes that change into one another: worked out for each step that is shown
function morph(id,ratio){const d=defs[id];if(!d.m){const r=new Bits(d.p+2),v=d.c===84?2:1,b0=r.rect(),b1=r.rect();if(v===2){r.rect();r.rect();r.b8()}const end=r.b32()+r.p,FS=[],LS=[];let n=r.b8();if(n===255)n=r.b16();
  const two=()=>{const t=r.b8();if(t===0)return {t,a:r.rgba(),b:r.rgba()};if(t<0x20){const a=r.mat(),b=r.mat(),h=r.b8(),st=[];for(let i=0;i<(h&15);i++)st.push([r.b8()/255,r.rgba(),r.b8()/255,r.rgba()]);const fo=[0,0].map(()=>t===0x13?(r.b16()<<16>>16)/256:0);return {t,a,b,st,fo,spread:h>>6}}const i=r.b16();return {t,id:i,a:r.mat(),b:r.mat()}};
  while(n--)FS.push(two());n=r.b8();if(n===255)n=r.b16();while(n--){const a=r.b16()/20,b=r.b16()/20;if(v===2){const f=r.b8();r.b8();if((f>>4&3)===2)r.b16();if(f&8){LS.push({a,b,f:two()});continue}}LS.push({a,b,ca:r.rgba(),cb:r.rgba()})}
  const rec=(p,flags)=>{const q=new Bits(p),o=[];let nf=q.u(4),nl=q.u(4);for(;;){if(q.u(1)){if(q.u(1)){const n=q.u(4)+2;let dx=0,dy=0;if(q.u(1)){dx=q.s(n);dy=q.s(n)}else if(q.u(1))dy=q.s(n);else dx=q.s(n);o.push([1,dx,dy])}else{const n=q.u(4)+2;o.push([2,q.s(n),q.s(n),q.s(n),q.s(n)])}}else{const f=q.u(5);if(!f)break;const c=[0,f];if(f&1){const n=q.u(5);c[2]=q.s(n);c[3]=q.s(n)}if(f&2)c[4]=q.u(nf);if(f&4)c[5]=q.u(nf);if(f&8)c[6]=q.u(nl);o.push(c)}}return o};
  r.al();d.m={b0,b1,FS,LS,A:rec(r.p),Z:rec(end),got:new Map()}}
 const m=d.m,had=m.got.get(ratio);if(had)return had;const k=ratio/65535,mix=(a,b)=>a+(b-a)*k,mixm=(a,b)=>a.map((v,i)=>mix(v,b[i])),mixc=(a,b)=>a.map((v,i)=>Math.round(mix(v,b[i])));
 const one=f=>f.t===0?{t:'rgb',c:mixc(f.a,f.b)}:f.t<0x20?{t:f.t===0x10?'lin':'rad',m:mixm(f.a,f.b),st:f.st.map(s=>[mix(s[0],s[2]),mixc(s[1],s[3])]),spread:f.spread,fo:mix(f.fo[0],f.fo[1])}:(q=>({t:'pic',id:f.id,m:[q[0]/20,q[1]/20,q[2]/20,q[3]/20,q[4],q[5]],rep:!(f.t&1),smooth:f.t<0x42}))(mixm(f.a,f.b));
 const FS=m.FS.map(one),LS=m.LS.map(l=>({w:mix(l.a,l.b),c:l.f?null:mixc(l.ca,l.cb),f:l.f&&one(l.f),cap:0,join:0})),F=new Map(),Ls=new Map(),add=(M,k,e)=>{let l=M.get(k);if(!l)M.set(k,l=[]);l.push(e)};
 let ax=0,ay=0,zx=0,zy=0,f0=0,f1=0,ln=0,i=0,j=0;while(i<m.A.length||j<m.Z.length){let a=m.A[i],z=m.Z[j];if(a&&a[0]===0){if(a[1]&1){ax=a[2];ay=a[3]}if(a[4]!==undefined)f0=a[4];if(a[5]!==undefined)f1=a[5];if(a[6]!==undefined)ln=a[6];i++;if(z&&z[0]===0){if(z[1]&1){zx=z[2];zy=z[3]}j++}continue}if(z&&z[0]===0){if(z[1]&1){zx=z[2];zy=z[3]}j++;continue}if(!a||!z)break;i++;j++;
  const full=(q,x,y)=>q[0]===2?[x+q[1],y+q[2],x+q[1]+q[3],y+q[2]+q[4]]:[x+q[1]/2,y+q[2]/2,x+q[1],y+q[2]],A=full(a,ax,ay),Z=full(z,zx,zy),line=a[0]===1&&z[0]===1,e=[mix(ax,zx),mix(ay,zy),line?null:mix(A[0],Z[0]),line?null:mix(A[1],Z[1]),mix(A[2],Z[2]),mix(A[3],Z[3])];
  ax=A[2];ay=A[3];zx=Z[2];zy=Z[3];if(f1)add(F,f1,e);if(f0)add(F,f0,[e[4],e[5],e[2],e[3],e[0],e[1]]);if(ln)add(Ls,ln,e)}
 const o={b:mixm(m.b0,m.b1),o:layers([[F,Ls]],FS,LS)};if(m.got.size>40)m.got.clear();m.got.set(ratio,o);return o}

// ---- fonts and texts ----
function font(id){const d=defs[id];if(d.font)return d.font;const f=B[d.p+2],k=d.c===75?20480:1024;let p=d.p+4;p+=1+B[p];const n=u16(p);p+=2;const base=p,wide=f&8,at=i=>wide?u32(base+4*i):u16(base+2*i),codes=base+at(n),F={g:[],map:new Map(),asc:.8,desc:.2,lead:0,k:1/k};
 for(let i=0;i<n;i++)F.g.push({p:base+at(i),adv:0});for(let i=0;i<n;i++)F.map.set(f&4?u16(codes+2*i):B[codes+i],F.g[i]);p=codes+(f&4?2:1)*n;
 if(f&128){F.asc=u16(p)/k;F.desc=u16(p+2)/k;F.lead=s16(p+4)/k;p+=6;for(let i=0;i<n;i++)F.g[i].adv=s16(p+2*i)/k}
 F.path=g=>{if(!g.path){const r=new Bits(g.p),nf=r.u(4),nl=r.u(4),E=edges(r,nf,nl);const l=[];for(const v of E[0][0].values())l.push(...v);const q=trace(l,true);g.path=new Path2D();g.path.addPath(q,new DOMMatrix([20/k,0,0,20/k,0,0]))}return g.path};return d.font=F}
function editDef(id){const d=defs[id];if(d.edit)return d.edit;const r=new Bits(d.p+2),b=r.rect(),f1=r.b8(),f2=r.b8(),e={b,wrap:!!(f1&64),multi:!!(f1&32),auto:!!(f2&64),html:!!(f2&2),c:[0,0,0,255],size:12,align:0,ml:0,mr:0,ind:0,lead:0,text:''};
 if(f1&1){e.font=r.b16();e.size=r.b16()/20}if(f1&4)e.c=r.rgba();if(f1&2)e.max=r.b16();if(f2&32){e.align=r.b8();e.ml=r.b16()/20;e.mr=r.b16()/20;e.ind=r.b16()/20;e.lead=(r.b16()<<16>>16)/20}
 let s=str(r.p);e.v=s[0];if(f1&128)e.text=str(s[1])[0];if(e.html)e.text=plain(e.text);return d.edit=e}
const plain=t=>String(t).replace(/<\/p>|<br\s*\/?>/gi,'\n').replace(/<[^>]*>/g,'').replace(/&lt;/g,'<').replace(/&gt;/g,'>').replace(/&quot;/g,'"').replace(/&apos;/g,"'").replace(/&nbsp;/g,' ').replace(/&amp;/g,'&').replace(/\n$/,'');
function layout(e,text){const F=font(e.font),z=e.size,W=e.b[1]-e.b[0]-4-e.ml-e.mr,lines=[],adv=c=>{const g=F.map.get(c);return g?g.adv*z:0};
 for(const para of String(text).split(/\r\n|\r|\n/)){if(!e.wrap||e.auto&&!e.wrap){lines.push(para);continue}
  let line='',w=0;for(const word of para.match(/[^ ]+ *| +/g)||[]){let ww=0,wt=0;for(const ch of word){const a=adv(ch.charCodeAt(0));ww+=a;if(ch!==' ')wt=ww}if(line&&w+wt>W+.05){lines.push(line);line='';w=0}line+=word;w+=ww}lines.push(line)}
 const lh=(F.asc+F.desc+F.lead)*z+e.lead,run=[];let y=e.b[2]+2+F.asc*z,tw=0;for(const t of lines){const s=t.replace(/ +$/,'');let w=0;for(const ch of s)w+=adv(ch.charCodeAt(0));tw=Math.max(tw,w);let x=e.b[0]+2+e.ml+(e.align===1?W-w:e.align===2?(W-w)/2:e.ind);for(const ch of t){const g=F.map.get(ch.charCodeAt(0));if(g){if(ch!==' ')run.push([F.path(g),x,y]);x+=g.adv*z}}y+=lh}
 return {run,w:tw,h:lines.length*lh,z}}
function staticText(id){const d=defs[id];if(d.txt)return d.txt;const r=new Bits(d.p+2),b=r.rect(),m=r.mat(),gb=r.b8(),ab=r.b8(),run=[];let F,z=1,c=[0,0,0,255],x=0,y=0;for(;;){const f=r.b8();if(!f)break;if(f&8)F=font(r.b16());if(f&4)c=d.c===33?r.rgba():r.rgb();if(f&1)x=(r.b16()<<16>>16)/20;if(f&2)y=(r.b16()<<16>>16)/20;if(f&8)z=r.b16()/20;let n=r.b8();while(n--){const g=F.g[r.u(gb)],a=r.s(ab)/20;run.push([F.path(g),x,y,z,c]);x+=a}r.al()}return d.txt={b,m,run}}
Object.assign(P,{inflate,readPack,addPack,fillPack,shed,recall,packs,blit,defs,exportsBy,pics,sheets,tags,Bits,shape,snapped,dot,morph,font,editDef,layout,staticText,mul,inv,dom,canvas,fail,plain,
 setTags(t){B=P.B=t;V=new DataView(t.buffer,t.byteOffset,t.byteLength)},u16,s16,u32,str});
})();
