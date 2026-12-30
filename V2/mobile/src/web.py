#!/usr/bin/env python3
"""Packs V2/mobile/CrystAlien.swf for the browser player in V2/mobile/play, or with --pc the desktop's pc.swf for V2/pc. Run it
after build.py. A game file and a folder of one's own may follow: web.py [--pc] [game.swf] [folder].
The game itself stays as it is; pictures move into sheets that Safari decodes by itself, sounds stay MP3.
  game.bin  everything but the other two sets of pictures, which load when they are switched on:
  fine.bin  the upscaled ones                         retro.bin the 16-bit ones
Layout: 'CAC1', length of the directory, directory (JSON), then the parts it points at. The game's directory also lists what is in the
other two, and their numbers ("id"), so that the page never mixes files of two versions."""
import zlib,struct,sys,os,io,json,collections,hashlib
from concurrent.futures import ThreadPoolExecutor
import numpy as np
from PIL import Image
HERE=os.path.dirname(os.path.abspath(__file__));ARG=[a for a in sys.argv[1:] if a!='--pc'];DESK='--pc' in sys.argv
SWF=ARG[0] if ARG else HERE+('/pc.swf' if DESK else '/../CrystAlien.swf');OUT=ARG[1] if len(ARG)>1 else HERE+('/../../pc' if DESK else '/../play')
sys.path.insert(0,HERE);sys.dont_write_bytecode=True;import art
d=open(SWF,'rb').read();b=zlib.decompress(d[8:]) if d[:3]==b'CWS' else d[8:]
r=art.Bits(b);n=r.u(5);size=[r.u(n)//20 for _ in range(4)][1::2]   # the stage
u16=lambda p:struct.unpack_from('<H',b,p)[0];u32=lambda p:struct.unpack_from('<I',b,p)[0]
START=(5+4*(b[0]>>3)+7)//8+4
def tags(p,e):
    while p<e:
        h=u16(p);q=p;p+=2;c=h>>6;l=h&63
        if l==63: l=u32(p);p+=4
        yield c,p,l,q;p+=l
        if c==0: break
L=[(c,b[p:p+l]) for c,p,l,_ in tags(START,len(b))];PIC={art.H(q,0):(c,q) for c,q in L if c in art.PIC};exp={n:i for c,q in L if c==56 for i,n in art.exports(q)};jt=next((q for c,q in L if c==8),b'')
owner=art.owners(L)
for i in PIC: assert i in owner,f'nothing seems to use picture {i}'
def picture(i): return art.read(*PIC[i],jt)
# ---- sheets ----
def pack(ids,W=1024,H=1024):
    """shelves, one group after the other, so that what is drawn together lies together"""
    sheets=[];pos={};cur=None
    def new(w,h): nonlocal cur;cur=dict(w=w,h=h,x=0,y=0,row=0,items=[]);sheets.append(cur)
    for i,a in ids:
        h,w=a.shape[:2];w2,h2=w+2,h+2
        if w2>W or h2>H: new(w2,h2);cur['items'].append((i,a,1,1));pos[i]=(len(sheets)-1,1,1,w,h);cur=None;continue
        if cur is None: new(W,H)
        if cur['x']+w2>W: cur['x']=0;cur['y']+=cur['row'];cur['row']=0
        if cur['y']+h2>H: new(W,H)
        x,y=cur['x']+1,cur['y']+1;cur['items'].append((i,a,x,y));pos[i]=(len(sheets)-1,x,y,w,h);cur['x']+=w2;cur['row']=max(cur['row'],h2)
    out=[]
    for s in sheets:
        h=max(y+a.shape[0]+1 for _,a,_,y in s['items']);w=max(x+a.shape[1]+1 for _,a,x,_ in s['items']);o=np.zeros((h,w,4),np.uint8)
        for i,a,x,y in s['items']:
            ah,aw=a.shape[:2];o[y:y+ah,x:x+aw]=a
            if a[...,3].min()==255: # a full picture gets its edge repeated, so that nothing shines through a seam
                o[y-1,x:x+aw]=a[0];o[y+ah,x:x+aw]=a[-1];o[y-1:y+ah+1,x-1]=o[y-1:y+ah+1,x];o[y-1:y+ah+1,x+aw]=o[y-1:y+ah+1,x+aw-1]
        out.append(o)
    return out,pos
POOL=ThreadPoolExecutor(os.cpu_count())   # the sheets are packed side by side: the encoder does not hold Python up
def webp(o,lossy):
    f=io.BytesIO();im=Image.fromarray(o if o[...,3].min()<255 else o[...,:3])
    im.save(f,'WEBP',**(dict(quality=88,alpha_quality=100,method=5) if lossy else dict(lossless=True,quality=70,method=4)));return f.getvalue()
def blob(js,parts):
    h=json.dumps(js,separators=(',',':')).encode();h+=b' '*(-len(h)%4);return b'CAC1'+struct.pack('<I',len(h))+h+b''.join(parts)
sizes={};more={}
def rules():
    """a name for everything that can decide a match, the same for phone and desktop. Two players meet online only when theirs agree"""
    import glob
    f=glob.glob(HERE+'/*.as')+glob.glob(HERE+'/pc/*.as')+glob.glob(HERE+'/../play/*.js')+[HERE+'/'+n for n in('edits.py','build.py','target.py','map4.py','map5.py')]
    return hashlib.sha256(b''.join(open(x,'rb').read() for x in sorted(f) if os.path.exists(x) and os.path.basename(x) not in('main.js','sw.js','sets.js'))).hexdigest()[:8]
# the game's own part last: its directory also lists what is in the others
for n,name in((2,'retro'),(1,'fine'),(0,'game')):
    groups=collections.OrderedDict()
    for i,(k,key) in owner.items():
        if k==n: groups.setdefault(art.family(key) if n==2 else key,[]).append(i)
    parts=[];at=0;sh=[];pos={};ids=[]
    # photos and paintings were JPEG before and stay lossy, drawn sprites stay exact
    for lossy in(False,True):
        part=[(i,picture(i)) for g in groups.values() for i in g if (PIC[i][0] in(6,21,35))==lossy];sheets,q=pack(part);ids+=part
        full={i for i,a in part if a[...,3].min()==255}
        for i,v in q.items(): pos[i]=(v[0]+len(sh),)+v[1:]+((1,) if i in full else ()) # 1: nothing see-through in it
        for o,z in zip(sheets,POOL.map(lambda o:webp(o,lossy),sheets)): sh.append([at,len(z),o.shape[1],o.shape[0]]);parts.append(z);at+=len(z)
        if part: print(name,'lossy' if lossy else 'exact',len(part),'%.1f million dots'%(sum(a.shape[0]*a.shape[1] for _,a in part)/1e6),'%.1f MB'%(sum(x[1] for x in sh[-len(sheets):])/1e6))
    js={'sheets':sh,'pics':{str(i):v for i,v in pos.items()}};dots=sum(a.shape[0]*a.shape[1] for _,a in ids)
    if not n:
        # the file without its pictures and sounds; the sounds become parts of their own
        keep=[];s={}
        for c,p,l,q in tags(START,len(b)):
            if c in art.PIC or c in(8,24,69,17): continue # 253 stays: the scrambled scripts jump into it
            if c==14:
                f=b[p+2];k=u32(p+3);z=b[p+9:p+l];assert f>>4==2,'only MP3';s[str(u16(p))]=[at,len(z),[5512,11025,22050,44100][f>>2&3],k,struct.unpack_from('<h',b,p+7)[0]];parts.append(z);at+=len(z);continue
            keep.append(b[q:p+l])
        raw=b''.join(keep);z=zlib.compress(raw,9)[2:-4];js.update(tags=[at,len(z),len(raw)],snd=s,exp=exp,rate=u16(START-4)/256,size=size,rules=rules(),**more);parts.append(z);at+=len(z)
    else: js['id']=hashlib.sha256(json.dumps(js).encode()+b''.join(parts)).hexdigest()[:10];more[name]=js
    r=blob(js,parts);open(f'{OUT}/{name}.bin','wb').write(r);sizes[name]=len(r);print(name,'pictures',len(ids),'%.1f million dots'%(dots/1e6),'sheets',len(sh),'%.1f MB'%(len(r)/1e6))
# the page shows how far loading is, and browsers fetch everything anew when a number changes: the phone's in sw.js, the desktop's
# behind each file's name in its page
import re
PLAY=HERE+'/../play';DESKTOP=HERE+'/../../pc';same=lambda a,b:os.path.realpath(a)==os.path.realpath(b)
def mark(f): return hashlib.sha256(open(f,'rb').read()).hexdigest()[:10]
def scripts(page): return re.findall(r'<script src="([^"?]+)',page)
if same(OUT,PLAY):
    m=open(PLAY+'/main.js').read();m=re.sub(r"/\*GAME\*/\d+",f"/*GAME*/{sizes['game']}",m);m=re.sub(r"/\*FINE\*/\d+",f"/*FINE*/{sizes['fine']}",m);m=re.sub(r"/\*RETRO\*/\d+",f"/*RETRO*/{sizes['retro']}",m);open(PLAY+'/main.js','w').write(m)
    l=scripts(open(PLAY+'/index.html').read());w=open(PLAY+'/sw.js').read();h=hashlib.sha256()
    for f in l: assert f"'{f}'" in w,f'sw.js does not keep {f}: without a connection the game would not start'
    for f in('index.html',*l,'game.bin','fine.bin','retro.bin'): h.update(open(f'{PLAY}/{f}','rb').read())
    w=re.sub(r"const V='mobile-\w+'",f"const V='mobile-{h.hexdigest()[:10]}'",w);open(PLAY+'/sw.js','w').write(w)
if same(OUT,PLAY) or same(OUT,DESKTOP):
    # both games show the same pictures: where the files are alike, the desktop's page takes the phone's
    page=open(DESKTOP+'/index.html').read();files=json.loads(re.search(r'/\*FILES\*/(.*?)/\*END\*/',page)[1])
    for f in('game','fine','retro'):
        o,t=f'{DESKTOP}/{f}.bin',f'{PLAY}/{f}.bin';twin=f!='game' and os.path.exists(t)
        if same(OUT,DESKTOP):
            if twin and mark(o)==mark(t): os.remove(o)
            u=o if os.path.exists(o) else t;files[f]=[('' if u==o else '../mobile/play/')+f'{f}.bin?v={mark(u)}',os.path.getsize(u)]
        elif files[f][0].startswith('../') and not files[f][0].endswith(mark(t)): print(f'the desktop used the {f}.bin that was here before: build it again (build.py --pc, web.py --pc)')
    if same(OUT,DESKTOP):
        page=re.sub(r'/\*FILES\*/.*?/\*END\*/',lambda m:'/*FILES*/'+json.dumps(files)+'/*END*/',page)
        for f in scripts(page): page=re.sub(re.escape(f'src="{f}')+r'(\?v=\w+)?"',f'src="{f}?v={mark(DESKTOP+"/"+f)}"',page)
        open(DESKTOP+'/index.html','w').write(page)
