// Loads the game's own player into node, without a page, for tests of the online match: world(file) gives its Player object with the
// scripts of that game.bin read in.
const fs=require('fs'),path=require('path'),vm=require('vm'),PLAY=path.resolve(__dirname,'../../mobile/play');
module.exports=function world(bin,files=['player.js','script.js','stage.js','twin.js','roll.js']){
  const w={performance,setTimeout,clearTimeout,setInterval,clearInterval,console,DataView,Uint8Array,Uint16Array,Int32Array,Float32Array,Float64Array,ArrayBuffer,TextDecoder,TextEncoder,URL,crypto:globalThis.crypto,location:{search:'',hash:'',href:'http://localhost/'},navigator:{userAgent:'node'},
    localStorage:{getItem:()=>null,setItem(){}},document:{createElement:()=>({getContext:()=>null,style:{}}),addEventListener(){},body:{}},addEventListener(){},requestAnimationFrame(){return 0}};
  w.window=w;w.self=w;w.globalThis=w;vm.createContext(w);
  for(const f of files){const p=path.join(PLAY,f);if(fs.existsSync(p))vm.runInContext(fs.readFileSync(p,'utf8'),w,{filename:f})}
  const P=w.Player;if(bin){const b=fs.readFileSync(bin),buf=new Uint8Array(b).buffer,[js,at]=P.readPack(buf);P.setTags(P.inflate(new Uint8Array(buf,at+js.tags[0],js.tags[1]),js.tags[2]))}
  return P};
