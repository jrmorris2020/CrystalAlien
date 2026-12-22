#!/usr/bin/env python3
"""Rebuild mobile/CrystAlien.swf from original/game.swf: apply script edits, widen art to 866x400, expose original art for reuse.
Usage: FFDEC=/path/to/ffdec-cli.jar python3 build.py [test.swf]   (a file name builds a test copy with cheat hooks)"""
import zlib,struct,subprocess,os,re,shutil,sys
W=866;OX=133;HX=46;S=1.2;VX=46+int(150*S);VW=W-VX;K=W/600
HERE=os.path.dirname(os.path.abspath(__file__));TEST=os.path.abspath(sys.argv[1]) if len(sys.argv)>1 else None
os.chdir(HERE);ROOT=os.path.dirname(os.path.dirname(HERE));ORIG=ROOT+'/original/game.swf'
JAR=os.environ.get('FFDEC','ffdec/ffdec-cli.jar')  # JPEXS ffdec-cli.jar
# the original scripts are decompiled locally on the first build and never committed
if not os.path.isdir('out/game'): subprocess.run(['java','-Xmx3g','-jar',JAR,'-config','autoDeobfuscate=1','-format','script:as','-export','script','out/game',ORIG],check=True)
import importlib.util
spec=importlib.util.spec_from_file_location('edits',HERE+'/edits.py');ed=importlib.util.module_from_spec(spec);spec.loader.exec_module(ed)
shutil.rmtree('imp',ignore_errors=True);ed.run('out/game/scripts/frame_201','imp/scripts/frame_201',HERE+'/cc.as')
SOLO=True;OUT=TEST or ROOT+'/mobile/CrystAlien.swf'
ed.solo('imp/scripts/frame_201',HERE+'/solo.as',ROOT+'/original/dialogue.xml')
if TEST:
    p='imp/scripts/frame_201/DoAction_28.as';t=open(p).read()
    t=t.replace('   if(c == "state"){','   if(c == "win"){ g.level.win(); return 1; }\n   if(c == "lose"){ g.level.lose(); return 1; }\n   if(c == "cash"){ g.level.cash += a; return 1; }\n   if(c == "speed"){ g.level.construction.speed = a; return 1; }\n   if(c == "bld"){ var q = g.level.findBuilding("BA_" + panel.team); g.level.buildings.push(new Building(g.level,a + "_" + panel.team,q.tilePos.x + b,q.tilePos.y + d)); g.level.construction.doPrereq = true; return 1; }\n   if(c == "alert"){ g.level.ccAlert({friend:true,posX:9999,posY:9999}); return 1; }\n   if(c == "hq"){ var hq = g.level.findBuilding("BA_" + panel.team); hq.pain({dmg:a}); return hq.healthPerc + " active " + hq.active; }\n   if(c == "snd"){ return CC.snd; }\n   if(c == "hurt"){ var hb = g.level.findBuilding("BA_good"); var h0 = hb.health; hb.pain({dmg:20}); var r0 = h0 - hb.health; var eb = false; for(var z in g.level.units){ if(!g.level.units[z].friend){ eb = g.level.units[z]; } } h0 = eb.health; eb.pain({dmg:20}); return "ours -" + r0 + " theirs -" + (h0 - eb.health) + " diff " + g.level.ccDiff; }\n   if(c == "state"){',1);open(p,'w').write(t)

r=subprocess.run(['java','-Xmx3g','-jar',JAR,'-config','autoDeobfuscate=1','-importScript',ORIG,'tmp.swf','imp'],capture_output=True,text=True)
o=[l for l in (r.stdout+r.stderr).splitlines() if 'JAVA' not in l and l.strip()]
if any('rror' in l or 'xception' in l for l in o): print('\n'.join(o[-25:]));sys.exit(1)
d=open('tmp.swf','rb').read();b=zlib.decompress(d[8:]) if d[:3]==b'CWS' else d[8:]
class Bits:
    def __init__(s,b): s.v=''.join(f'{x:08b}' for x in b);s.p=0
    def u(s,n):
        r=int(s.v[s.p:s.p+n] or '0',2);s.p+=n;return r
    def s(s,n):
        r=s.u(n);return r-(1<<n) if n and r>>(n-1) else r
def rdm(b):
    x=Bits(b[:32]);a=[1,1];r=None
    if x.u(1):k=x.u(5);a=[x.s(k)/65536,x.s(k)/65536]
    if x.u(1):k=x.u(5);r=[x.s(k)/65536,x.s(k)/65536]
    k=x.u(5);t=[x.s(k)/20,x.s(k)/20];return a,r,t,(x.p+7)//8
def sb(vs,mn=0):
    n=mn
    for v in vs:
        k=1
        while not -(1<<(k-1))<=v<(1<<(k-1)):k+=1
        n=max(n,k)
    return n
def bs(v,n): return format(v&((1<<n)-1),f'0{n}b') if n else ''
def pack(s): s+='0'*(-len(s)%8);return bytes(int(s[i:i+8],2) for i in range(0,len(s),8))
def wrm(a,r,t):
    s='';q=[round(x*65536) for x in a]
    n=sb(q);s+='1'+bs(n,5)+bs(q[0],n)+bs(q[1],n)
    if r:
        q=[round(x*65536) for x in r];n=sb(q);s+='1'+bs(n,5)+bs(q[0],n)+bs(q[1],n)
    else:s+='0'
    q=[round(x*20) for x in t];n=sb(q);s+=bs(n,5)+bs(q[0],n)+bs(q[1],n);return pack(s)
def tag(t,q): return struct.pack('<H',t<<6|63)+struct.pack('<I',len(q))+q if len(q)>=63 or t in(39,) else struct.pack('<H',t<<6|len(q))+q
def tags(b,o):
    while o<len(b):
        t=struct.unpack('<H',b[o:o+2])[0];o+=2;l=t&63;t>>=6
        if l==63:l=struct.unpack('<I',b[o:o+4])[0];o+=4
        yield t,b[o:o+l];o+=l
        if t==0:return
def rawtags(b,o):
    while o<len(b):
        s=o;t=struct.unpack('<H',b[o:o+2])[0];o+=2;l=t&63;t>>=6
        if l==63:l=struct.unpack('<I',b[o:o+4])[0];o+=4
        yield t,b[o:o+l],b[s:o+l];o+=l
        if t==0:return
def place(dep,ch,a=(1,1),t=(0,0),name=None,clip=None):
    f=2|4|(32 if name else 0)|(64 if clip else 0);q=bytes([f])+struct.pack('<HH',dep,ch)+wrm(a,None,t)
    if name:q+=name.encode()+b'\0'
    if clip:q+=struct.pack('<H',clip)
    return tag(26,q)
def sprite(i,body,frames=1): return tag(39,struct.pack('<HH',i,frames)+body+tag(0,b''))
SF=tag(1,b'')
def edit(i,w,h,size,col,align,font=683,var='message',multi=False):
    n=sb([-40,int(w*20),int(h*20)]);rc=pack(bs(n,5)+bs(-40,n)+bs(int(w*20),n)+bs(-40,n)+bs(int(h*20),n))
    fl=0x01|0x04|0x08|0x80|(0x60 if multi else 0);f2=0x01|0x10|0x20  # hasfont,color,readonly,hastext? ; outlines,noselect,layout
    fl=0x80|0x08|0x04|0x01|(0x60 if multi else 0)
    q=struct.pack('<H',i)+rc+bytes([fl,0x01|0x10|0x20])+struct.pack('<HH',font,int(size*20))+bytes(col)+bytes([align])+struct.pack('<HHHh',0,0,0,0 if not multi else -40)+var.encode()+b'\0'+b'\0'
    return tag(37,q)
def wide(a,t): return [a[0]*K,a[1]],[t[0]*K-OX,t[1]]
def shift(dx,dy=0): return lambda a,t:(a,[t[0]+dx,t[1]+dy])
# (sprite, depth, original char or None): matrix edit
ART=60001
R={(4961,85):wide,(4961,86):wide,(4940,1):wide,(4940,2):wide,(4940,25):wide,(4940,29):wide,(4940,12):None,
 (4940,38):shift(HX-OX),(4940,55):shift(OX-HX),(4954,2):wide,(4827,1):wide,(4827,2):None,(4827,4):wide,
 (4566,1):wide,(4566,2):wide,(4974,1):wide,(4974,2):wide,(4569,1):lambda a,t:([a[0]*K/S,a[1]/S],[-HX/S,0]),(4569,18):lambda a,t:([a[0],a[1]*.645],[130,323.3])}
BAR=lambda a,t:([a[0]*1.5,a[1]],[t[0]-150,t[1]])
R[(4885,1)]=BAR
SWAP={(4569,26):60001,(4911,1):60003,(4935,1):60003}
TEXTPOS=(VX+VW/2-HX)/S-375
btn_text=None
seen={}
def fix(sid,q):
    global btn_text
    out=b''
    for t,p in tags(q,4):
        if t in(26,70):
            k0=1 if t==26 else 2;f=p[0];dep=struct.unpack('<H',p[k0:k0+2])[0];k=k0+2;ch=None
            if t==70 and p[1]&8: raise Exception('classname')
            if f&2:ch=struct.unpack('<H',p[k:k+2])[0];k+=2
            fn=R.get((sid,dep));sw=SWAP.get((sid,dep))
            if sid==4569 and ch==4536: fn=shift(TEXTPOS)
            if sid==4569 and ch==4528: fn=shift(TEXTPOS,-58)
            if sid==4944 and dep==3:btn_text=p
            np=p
            if sw and ch: np=np[:k-2]+struct.pack('<H',sw)+np[k:]
            if fn and f&4:
                a,r,tr,l=rdm(p[k:]);a,tr=fn(a,tr);np=np[:k]+wrm(a,r,tr)+p[k+l:];seen[(sid,dep)]=1
            p=np
        out+=tag(t,p)
    return q[:4]+out
n=b[0]>>3;ho=(5+4*n+7)//8;fps=b[ho:ho+4]
hdr=pack(bs(16,5)+bs(0,16)+bs(W*20,16)+bs(0,16)+bs(8000,16))+fps
out=[];lst=list(rawtags(b,ho+4))
# new sprites built only from original art
def mirror(ch,keep): return place(1,ch)
def newtags():
    N=[]
    A=lambda i,name,body,fr=1:(N.append(sprite(i,body,fr)),EX.append((i,name)))
    EX=[]
    k=VW/S/449;ky=1/S;hx=HX/S
    # sidebar art untouched; map frame stretched over the wider view; silver edge mirrored outwards under the notch
    A(60001,'cc_hudart',place(1,174,(150.5/600,325/400),(0,0),clip=2)+place(2,4512)+place(3,174,(150.5/600,8.6/400),(0,325),clip=4)+place(4,4512,(1,1),(0,400/S-400))+place(5,174,(VW/S/600,ky),(150,0),clip=6)+place(6,4512,(k,ky),(150-151*k,0))+place(7,174,(hx/600,ky),(-hx,0),clip=8)+place(8,4512,(60,ky),(-106,0))+SF)
    A(60003,'cc_side',place(1,174,(1,1),(0,0),clip=2)+place(2,4888)+place(3,174,(HX/600,1),(-HX,0),clip=4)+place(4,4888,(30,1),(-136,0))+SF)
    A(60004,'cc_panel',place(1,4964)+SF)
    A(60005,'cc_bg',place(1,4952,(K,1))+SF)
    A(60006,'cc_dim',place(1,4537 if 0 else 174,(K,1))+SF)
    f=btn_text
    A(60007,'cc_btn',place(1,4546)+tag(70,f)+SF+tag(26,bytes([1|2])+struct.pack('<HH',1,4544))+SF,2)
    A(60008,'cc_good',place(1,4890,(1,1),(-45,-170))+SF)
    A(60009,'cc_evil',place(1,4913,(1,1),(-555,-170))+SF)
    A(60010,'cc_chev',place(1,4877)+SF)
    i=60020
    for nm,w,h,s,c,al,fo,mu in [('l12',190,14,12,(0,0,0,255),0,683,0),('r12',90,14,12,(0,0,0,255),1,683,0),('c12',150,14,12,(0,0,0,255),2,683,0),('c14',400,18,14,(0,0,0,255),2,683,0),('c20',500,26,20,(0,0,0,255),2,683,0),('l14',260,18,14,(0,0,0,255),0,683,0),('r14',200,18,14,(0,0,0,255),1,683,0),('num',46,14,12,(255,255,255,255),1,683,0),('l12w',150,30,12,(0,0,0,255),0,683,1),('c12w',222,60,12,(60,60,60,255),2,683,1)]:
        N.append(edit(i,w,h,s,c,al,fo,multi=mu));A(i+1,'cc_t_'+nm,place(1,i,name='tf')+SF);i+=2
    q=struct.pack('<H',len(EX))+b''.join(struct.pack('<H',a)+nme.encode()+b'\0' for a,nme in EX);N.append(tag(56,q));return b''.join(N)
def newsounds(q):
    # the five new effects join the game's own soundFX clip as extra labelled frames, laid out like the originals
    d=b'';n=struct.unpack('<H',q[2:4])[0];assert q[-2:]==b'\0\0';x=q[4:-2]
    for i,(nm,f) in enumerate([('CC_klaxon','01'),('CC_redalert','02'),('CC_power','03'),('CC_victory','08'),('CC_medal','09')]):
        m=open('sounds/'+f+'.mp3','rb').read();assert m[0]==0xff
        fr=k=0
        while k<len(m):
            br=[0,8,16,24,32,40,48,56,64,80,96,112,128,144,160][m[k+2]>>4];assert m[k]==0xff and (m[k+2]>>2)&3==0
            k+=72*br*1000//22050+(m[k+2]>>1&1);fr+=1
        assert k==len(m)
        d+=tag(14,struct.pack('<HBI',60100+i,0x2A,fr*576)+b'\0\0'+m)
        x+=tag(43,nm.encode()+b'\0')+tag(12,b'\x06\0')+tag(15,struct.pack('<HB',60100+i,0))+tag(1,b'')*9+tag(12,b'\x81\x02\0\0\0\0')+tag(1,b'');n+=10
    return d,q[:2]+struct.pack('<H',n)+x+b'\0\0'
E2=[]
need=[4512,4888,4964,4952,4546,4544,4944,4890,4913,4877,174,4966]
fixed=[(t,fix(struct.unpack('<H',q[:2])[0],q) if t==39 and struct.unpack('<H',q[:2])[0] in {s for s,_ in list(R)+list(SWAP)}|{4944} else q,raw) for t,q,raw in lst]
# replaced art must be defined before its first user, so wrap definitions go right after their last source shape
def idof(t,q): return struct.unpack('<H',q[:2])[0] if t in(2,6,7,10,11,14,20,21,22,32,33,34,35,36,37,39,46,48,75,83,84) else None
NT=newtags();parts=list(tags(NT,0))
buf=b''
early={60001:4512,60003:4888}
emitted=set();body=b''
P={struct.unpack('<H',q[:2])[0]:(t,q) for t,q in parts if t==39 or t==37}
frames=0;lastdef=max(i for i,(t,q,_) in enumerate(fixed) if idof(t,q))
for i,(t,q,raw) in enumerate(fixed):
    if t==9:raw=tag(9,b'\0\0\0')
    if t==39 and q[:2]==struct.pack('<H',164):
        d,q=newsounds(q);raw=d+tag(39,q);body+=raw;continue
    body+=raw if t!=39 or q==lst[i][1] else tag(t,q)
    for nid,src in early.items():
        if idof(t,q)==src:body+=tag(*P[nid]);emitted.add(nid)
    if i==lastdef:
        for tt,qq in parts:
            if tt in(39,37) and struct.unpack('<H',qq[:2])[0] in emitted:continue
            body+=tag(tt,qq)
b=hdr+body
open(OUT,'wb').write(b'CWS'+bytes([8])+struct.pack('<I',len(b)+8)+zlib.compress(b,9))
miss=[k for k,v in R.items() if v and k not in seen]
print('built',len(b),'unmatched',miss)
