/* The three sets of pictures, for the phone's page and the desktop's. The original's are part of the game. The upscaled and the
   16-bit ones are files of their own: they load when they are first switched on, and the game waits for them.
   A page gives P.sets.load(name, show, fresh), which fetches one; fresh means past everything the browser has kept. It also has
   #wait with a bar in it, and #say for one line of text. */
(function(){
'use strict';
const P=window.Player,$=s=>document.querySelector(s),NAME={fine:'upscaled',retro:'16-bit'},have={}; // have: 1 loaded, 2 on its way out
let set='',quiet=0;
const say=t=>{const e=$('#say');e.textContent=t;e.style.display='block';clearTimeout(quiet);quiet=setTimeout(()=>{e.style.display='none'},7000)};
// the game says which one it shows: 0 the original's, 1 the upscaled ones, 2 the 16-bit ones
P.host.ccArt=k=>{set=['','fine','retro'][k]||'';if(set&&have[set]!==1){P.recall(set);have[set]=0}P.dirty=true;clean()};
// only one of the two stays in memory
function clean(){const o=set==='fine'?'retro':'fine';if(!set||have[set]!==1||!have[o])return;have[o]=2;if(P.shed(o))have[o]=0;else setTimeout(clean,3000)}
async function get(s,show){if(have[s]===1||S.busy)return;S.busy=true;
 try{try{P.more(s,await S.load(s,show))}catch(e){P.more(s,await S.load(s,show,true))}have[s]=1;clean()}
 catch(e){P.fail('pictures: '+s,e);const r=P.root;if(r&&r.CC){r.ccArtLost();P.flush();say(/another version/.test(e)?'There is a new version of the game. Close it and open it again to get the '+NAME[s]+' pictures.':(navigator.onLine===false?'No connection: the ':'The ')+NAME[s]+' pictures could not be loaded, so you see the original ones.')}}
 P.want=false;P.dirty=true;S.busy=false}
const S=P.sets={load:null,busy:false, // busy: the game stands still
 // before the first picture: the set that was in use last time
 async start(show){let c={};try{c=(JSON.parse(localStorage.getItem('cactest:legocrystalien'))||{}).cc||{}}catch(e){}const s=c.px?'retro':c.hd?'fine':'';if(s)await get(s,show)},
 // after every drawing: P.want names a set of which something was missing
 ask(show){const s=P.want;if(!s||S.busy)return;P.want=false;if(s===set){$('#wait').style.display='flex';get(s,show).then(()=>{$('#wait').style.display='none'})}}};
})();
