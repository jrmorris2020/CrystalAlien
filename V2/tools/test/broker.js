// A small MQTT 3.1.1 broker over web sockets, for tests without the internet: QoS 0, no wildcards, nothing kept, nothing to install.
//   const b=await require('./broker')(port);   b.url goes into Player.net.test.brokers
//   b.drop() cuts everybody off, b.deaf=true lets nobody in, b.hold=true swallows everything without a word (a dead line), b.close() ends it
//   b.seen holds what passed through as [place, bytes], b.heads what the browsers said about themselves, b.n the number of messages
// By itself: node broker.js 9001
const http=require('http'),crypto=require('crypto');
const text=(b,p)=>{const n=b.readUInt16BE(p);return [b.toString('utf8',p+2,p+2+n),p+2+n]};
module.exports=(port=0)=>new Promise(ok=>{const all=new Set(),B={seen:[],heads:[],n:0,deaf:false,hold:false,all,drop(){for(const c of all)c.sock.destroy()},close(){B.drop();s.close()}};
 const s=http.createServer((q,r)=>{r.writeHead(426);r.end()});
 s.on('upgrade',(q,sock)=>{if(B.deaf)return sock.destroy();B.heads.push(q.headers);const c={sock,subs:new Set(),id:'',on:false};all.add(c);sock.setNoDelay(true);sock.on('error',()=>{});sock.on('close',()=>all.delete(c));
  if(!/\bmqtt\b/.test(q.headers['sec-websocket-protocol']||''))return sock.end('HTTP/1.1 400 Bad Request\r\n\r\n');
  sock.write('HTTP/1.1 101 Switching Protocols\r\nUpgrade: websocket\r\nConnection: Upgrade\r\nSec-WebSocket-Protocol: mqtt\r\nSec-WebSocket-Accept: '+crypto.createHash('sha1').update(q.headers['sec-websocket-key']+'258EAFA5-E914-47DA-95CA-C5AB0DC85B11').digest('base64')+'\r\n\r\n');
  const frame=(op,d)=>{const n=d.length,h=n<126?Buffer.from([128|op,n]):n<65536?Buffer.from([128|op,126,n>>8,n&255]):null;if(!h)throw Error('too long');if(!sock.destroyed)sock.write(Buffer.concat([h,d]))};
  c.put=(type,...parts)=>{const b=Buffer.concat(parts.map(p=>Buffer.from(p))),h=[type];let n=b.length;do{h.push(n&127|(n>127?128:0));n>>=7}while(n);frame(2,Buffer.concat([Buffer.from(h),b]))};
  const bad=w=>{console.log('broker: '+w);sock.destroy()};let raw=Buffer.alloc(0),mq=Buffer.alloc(0);
  sock.on('data',d=>{raw=Buffer.concat([raw,d]);for(;;){if(raw.length<2)return;const op=raw[0]&15;let n=raw[1]&127,p=2;if(!(raw[1]&128))return bad('a frame without its mask');if(n===126){if(raw.length<4)return;n=raw.readUInt16BE(2);p=4}else if(n===127){if(raw.length<10)return;n=Number(raw.readBigUInt64BE(2));p=10}
    if(raw.length<p+4+n)return;const m=raw.subarray(p,p+4),b=Buffer.from(raw.subarray(p+4,p+4+n));for(let i=0;i<n;i++)b[i]^=m[i&3];raw=raw.subarray(p+4+n);if(op===8){frame(8,b.subarray(0,2));return sock.end()}if(op===9){frame(10,b);continue}if(op===10)continue;if(op===1)return bad('text instead of bytes');mq=Buffer.concat([mq,b]);if(!mqtt())return}});
  function mqtt(){for(;;){let n=0,k=0,p=1,x;do{if(p>=mq.length)return true;x=mq[p++];n|=(x&127)<<7*k++}while(x&128);if(mq.length<p+n)return true;const h=mq[0],b=mq.subarray(p,p+n);mq=mq.subarray(p+n);if(!one(h,b))return false}}
  function one(h,b){if(B.hold)return true;const k=h>>4;if(!c.on&&k!==1){bad('something before CONNECT');return false}
   if(k===1){let [name,p]=text(b,0);if(name!=='MQTT'||b[p]!==4||b[p+1]!==2){bad('CONNECT '+b.toString('hex'));return false}[c.id]=text(b,p+4);if(!/^[0-9a-zA-Z]{1,23}$/.test(c.id)){bad('client id '+c.id);return false}c.on=true;c.put(0x20,[0,0])}
   else if(k===3){const [at,p]=text(b,0),d=b.subarray(p);if(h!==0x30){bad('PUBLISH '+h);return false}B.n++;if(B.seen.length<20000)B.seen.push([at,Buffer.from(d)]);for(const o of all)if(o.subs.has(at))o.put(0x30,b)}
   else if(h===0x82){const [at,p]=text(b,2);c.subs.add(at);c.put(0x90,[b[0],b[1],b[p]])}
   else if(h===0xA2){c.subs.delete(text(b,2)[0]);c.put(0xB0,[b[0],b[1]])}
   else if(h===0xC0)c.put(0xD0);else if(h===0xE0){sock.end();return false}else{bad('packet '+h);return false}return true}});
 s.listen(port,'127.0.0.1',()=>{B.port=s.address().port;B.url='ws://127.0.0.1:'+B.port+'/mqtt';ok(B)})});
if(require.main===module)module.exports(+process.argv[2]||9001).then(b=>console.log('broker at '+b.url));
