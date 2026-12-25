import sys,os,glob,re,json,time;HERE=os.path.dirname(os.path.abspath(__file__));sys.path.insert(0,HERE)
import numpy as np,scipy.signal as ss,soundfile as sf
from smp import *;import sf2,amp
CACHE=HERE+'/pitch.json';PC=json.load(open(CACHE)) if os.path.exists(CACHE) else {}
F=sf2.Font('CrystAlien V2');V='VSCO-2-CE/';C='VCSL/';T0=time.time()
def cents(f,x,n,sr=SR):
    k=f+'|'+str(sr)
    if k not in PC: PC[k]=comb(x,n,sr,.04 if len(x)<1.15*sr else .15,.75 if len(x)<1.15*sr else 1.9)[0]
    return PC[k] if abs(PC[k])<70 else 0
def ranges(ns,lo=6,hi=7):
    ns=sorted(set(ns));o={}
    for i,n in enumerate(ns): o[n]=(max(0,n-lo) if i==0 else (ns[i-1]+n)//2+1,min(127,n+hi) if i==len(ns)-1 else (n+ns[i+1])//2)
    return o
def files(d,pat,octave):
    """(note, layer, take, path)"""
    o=[]
    for f in sorted(glob.glob(LIB+d+'/*.wav')):
        b=os.path.basename(f);m=re.search(pat,b)
        if m: o.append((note(b,octave),int(m.group(1)),int(m.group(2)) if m.lastindex>1 else 1,f[len(LIB):]))
    return o
LQ=[]
def multi(name,bank,prog,fl,layers,most,looped,env,stereo=False,gain=0,shift=(0,),every=1,eq=None,pan=0,sus=1.1,rate=32000):
    """layers: {file layer:(velocity from, to)}. One preset per take (bank+take). shift: extra banks that borrow the recording of a note next door, so that parts can be doubled without phasing"""
    ns=sorted({n for n,*_ in fl});ns=ns[::every];takes=sorted({t for n,l,t,f in fl if l in layers});SM={}
    R0=[]
    for n,l,t,f in fl:
        if n not in ns or l not in layers: continue
        x=load(f,rate,mono=not stereo);x=trim(x,rate,most=most if not looped else 7);x=tail(x,rate) if not looped else x
        if eq is not None: x=ss.sosfilt(ss.butter(2,eq,'hp',fs=rate,output='sos'),x,axis=0).astype(np.float32)
        c=cents(f,x,n,rate);lp=None
        if looped:
            L=min(most,len(x)/rate-.3)
            if L>sus+.8: x,lp,q=loop(x,rate,a=sus,b=L);LQ.append((round(q,2),name,n,l))
        SM[n,l,t]=(x,c,lp,rms(x));R0.append((l,SM[n,l,t][3]))
    med={l:np.median([r for k,r in R0 if k==l]) for l in layers};top=max(med.values())
    ID={}
    for (n,l,t),(x,c,lp,r) in SM.items():
        # every note of a layer equally loud, layers keep part of their distance
        g=(med[l]/top)**.35*.16/max(r,1e-5);x=x*g;pk=np.abs(x).max();x=x*min(1,.97/pk);ID[n,l,t]=F.sample(f'{name[:9]} {n} {l}{t}',x,rate,n,0,lp),c
    for bi,sh in enumerate(shift):
        for t in takes:
            Z=[]
            for l,(v0,v1) in layers.items():
                have=[n for n in ns if (n,l,t) in ID];tt=t
                if not have: have=[n for n in ns if (n,l,takes[0]) in ID];tt=takes[0]
                src={n:(l,tt) for n in have}
                for n in ns:
                    if n not in src and min(abs(n-h) for h in have)>4:
                        q=[(abs(l-l2),l2,t2) for (n2,l2,t2) in ID if n2==n]
                        if q: src[n]=min(q)[1:]
                for n,(k0,k1) in ranges(list(src)).items():
                    ids,c=ID[(n,)+src[n]];Z.append(dict(s=ids,key=(max(0,k0-sh),max(0,k1-sh)) if sh else (k0,k1),vel=(v0,v1),root=n,tune=-c+(-7 if sh>0 else 6 if sh<0 else 0),gain=gain,pan=pan,**env))
            i=F.inst(f'{name} {bi*len(takes)+takes.index(t)+1}',Z);F.presets.append((name,bank+bi*len(takes)+takes.index(t),prog,[(i,{})]))
    print(f'{name:20s} notes {len(ns)} ({min(ns)}-{max(ns)}) takes {len(takes)} samples {len(ID)} {round(time.time()-T0)} s',flush=True)
sus=dict(a=.03,r=.28);spi=dict(a=.001,r=.35)
lc=lambda f: f
# ---- strings ----
S=V+'Strings/'
multi('Violins Spiccato',0,0,files(S+'Violin Section/Spic',r'_v(\d)_rr(\d)',2),{1:(0,79),2:(80,127)},1.0,0,spi,eq=lc(150),shift=(0,2,-2))
multi('Violas Spiccato',0,1,files(S+'Viola Section/spic',r'_v(\d)_rr(\d)',2),{1:(0,79),2:(80,127)},1.0,0,spi,eq=lc(100),shift=(0,2,-2))
multi('Celli Spiccato',0,2,files(S+'Cello Section/spic',r'_v(\d)_RR(\d)',2),{1:(0,79),2:(80,127)},1.0,0,spi,eq=lc(55),shift=(0,2,-2))
multi('Basses Spiccato',0,3,files(S+'Solo Contrabass/Spic',r'_v(\d)_rr(\d)',2),{1:(0,79),3:(80,127)},1.1,0,spi,eq=lc(32),rate=24000,shift=(0,2,-2))
multi('Violins Sustain',0,4,files(S+'Violin Section/susVib',r'_v(\d)\.',2),{1:(0,79),2:(80,127)},2.4,1,sus,eq=lc(150),stereo=True)
multi('Violas Sustain',0,5,files(S+'Viola Section/susvib',r'_v(\d)_',2),{1:(0,79),3:(80,127)} if any('_v3' in f for *_,f in files(S+'Viola Section/susvib',r'_v(\d)_',2)) else {1:(0,79),2:(80,127)},2.4,1,sus,eq=lc(100))
multi('Celli Sustain',0,6,files(S+'Cello Section/susvib',r'_v(\d)_',2),{1:(0,79),3:(80,127)},2.4,1,sus,eq=lc(50))
multi('Basses Sustain',0,7,files(S+'Solo Contrabass/SusVib',r'_v(\d)_',2),{3:(0,127)},2.8,1,sus,eq=lc(30),rate=22050)
multi('Violins Tremolo',0,8,files(S+'Violin Section/Trem',r'_v(\d)',2),{2:(0,127)},2.3,1,sus,eq=lc(150),rate=26000)
multi('Violas Tremolo',0,9,files(S+'Viola Section/trem',r'_v(\d)',2),{2:(0,127)},2.3,1,sus,eq=lc(100),rate=26000)
multi('Celli Tremolo',0,10,files(S+'Cello Section/trem',r'_v(\d)',2),{2:(0,127)},2.3,1,sus,eq=lc(50),rate=26000)
# ---- brass; banks 1 and 2 are second and third players ----
B=V+'Brass/'
multi('Horns Sustain',0,16,files(B+'F Horn/sus',r'_v(\d)_',2),{1:(0,63),2:(64,99),3:(100,127)},2.3,1,dict(a=.02,r=.2),eq=lc(60),shift=(0,2,-2))
multi('Horns Staccato',0,17,files(B+'F Horn/stac',r'_v(\d)_rr(\d)',2),{2:(0,95),3:(96,127)},1.0,0,dict(a=.001,r=.25),eq=lc(60),shift=(0,2,-2))
multi('Trombones Sustain',0,18,files(B+'Tenor Trombone/sus',r'_v(\d)_',2),{2:(0,95),3:(96,127)},2.3,1,dict(a=.015,r=.18),eq=lc(45),shift=(0,2,-2))
multi('Trombones Staccato',0,19,files(B+'Tenor Trombone/stac',r'_v(\d)_rr(\d)',2),{2:(0,79),4:(80,127)},.9,0,dict(a=.001,r=.2),eq=lc(45),shift=(0,2,-2))
multi('Tuba Sustain',0,20,files(B+'Tuba/sus',r'_v(\d)_',2),{2:(0,89),3:(90,127)},2.3,1,dict(a=.02,r=.2),eq=lc(35),rate=22050)
multi('Trumpet Sustain',0,22,files(B+'Trumpet/sus',r'_v(\d)_',2),{1:(0,79),3:(80,127)},2.3,1,dict(a=.012,r=.18),eq=lc(140),shift=(0,2,-2))
multi('Trumpet Staccato',0,23,files(B+'Trumpet/stac',r'_v(\d)_rr(\d)',2),{2:(0,95),3:(96,127)},.8,0,dict(a=.001,r=.2),eq=lc(140),shift=(0,2,-2))
json.dump(PC,open(CACHE,'w'))
# ---- guitars: every chord is played string by string into the amplifier, twice, left and right ----
G='karoryfer.black-and-green-guitars/raw/Samples/green/';SA=48000;A5=amp.Nam('Helga B 5150 BlockLetter - Boosted.nam');AJ=amp.Nam("Tim R JCM2000 L2 G6 805'd.nam");CL,CR=amp.cab(seed=5),amp.cab(seed=11,dark=.8)
nm=lambda n: ['c','db','d','eb','e','f','gb','g','ab','a','bb','b'][n%12]+str(n//12)
def retune(x,c): f=2**(c/1200);return np.interp(np.arange(int(len(x)*f))/f,np.arange(len(x)),x).astype(np.float32)
def di(n,rr,kind='ord'):
    f=G+(f'ord/twang_{nm(n)}_f_rr{rr}.wav' if kind=='ord' else f'stac/staccato_{nm(n)}_rr{rr}.wav');x=load(f,SA);c=comb(x,n,SA,.1 if kind=='ord' else .03,1.6 if kind=='ord' else .5)[0];return retune(x,c if abs(c)<35 else 0)
def mixd(parts,length):
    o=np.zeros(int(length*SA))
    for x,d,g in parts:
        k=int(np.argmax(np.abs(x)>.05*np.abs(x).max()));x=x[max(0,k-60):];a=int(d*SA);x=x[:len(o)-a];o[a:a+len(x)]+=x*g
    return o
def rig(x,A,cab,drive):
    x=amp.tight(x);x=x/np.abs(x).max()*drive;y=A(np.concatenate([np.zeros(6000,np.float32),x]))[6000:];y=np.convolve(y,cab)[:len(x)];return ss.sosfilt(ss.butter(2,75,'hp',fs=SA,output='sos'),y)
GR=32000
def fin(y,peak=.9): y=ss.resample_poly(y,2,3,axis=0);return y/np.abs(y).max()*peak
Z=[];ZC=[[],[]];ZL=[]
for n in range(40,60,2):
    ch=[]
    for sd,(A,cb,r) in enumerate(((A5,CL,(1,2,3)),(AJ,CR,(4,3,2)))): ch.append(rig(mixd([(di(n,r[0]),0,1),(di(n+7,r[1]),.005+.003*sd,.9),(di(n+12,r[2]),.011-.002*sd,.75)],4.2),A,cb,.5))
    y=fin(np.stack([c/np.sqrt((c[SA//4:SA]**2).mean())*.1 for c in ch],1));x,lp,q=loop(y,GR,a=1.5,b=3.3,fade=.3);LQ.append((round(q,2),'Power',n,0));Z.append(dict(s=F.sample(f'Power {n}',x,GR,n,0,lp),key=((n-1 if n>40 else 28),n if n<58 else 64),a=.001,r=.09))
    for tk in(0,1):
        ch=[];e=np.exp(-np.arange(int(.5*SA))/(SA*.075));sos=ss.butter(2,1500,'lp',fs=SA,output='sos')
        for sd,(A,cb,r) in enumerate(((A5,CL,(1+tk,3)),(AJ,CR,(3+tk,1+tk)))):
            d=mixd([(di(n,r[0],'s'),0,1),(di(n+7,r[1],'s'),.003,.7)],.5);d=ss.sosfilt(sos,d)*e;ch.append(rig(d,A,cb,.62))
        y=fin(np.stack([c/np.abs(c).max() for c in ch],1));y=trim(y,GR,most=.42,fade=.12);ZC[tk].append(dict(s=F.sample(f'Chug{tk} {n}',y,GR,n),key=((n-1 if n>40 else 28),n if n<58 else 64),a=.001,r=.05))
for n in range(52,80,3):
    y=fin(rig(mixd([(di(n,1),0,1)],4.0),AJ,CR,.5));x,lp,q=loop(y,GR,a=1.5,b=3.6,fade=.3);LQ.append((round(q,2),'Lead',n,0));ZL.append(dict(s=F.sample(f'Lead {n}',x,GR,n,0,lp),key=((n-1 if n>52 else 45),n+1 if n<79 else 90),a=.001,r=.12))
ZG=[];ZM=[]
for n in (40,43,46,49):
    y=fin(np.stack([(lambda c:c/np.sqrt((c[SA//4:SA]**2).mean())*.1)(rig(mixd([(di(n,r),0,1)],3.2),A,cb,.5)) for A,cb,r in((A5,CL,1),(AJ,CR,3))],1));x,lp,q=loop(y,GR,a=1.3,b=2.7,fade=.3);ZG.append(dict(s=F.sample(f'Guitar {n}',x,GR,n,0,lp),key=(n-1 if n>40 else 28,n+1),vel=(0,107),a=.001,r=.09))
for n in (40,43,47,50,54,58):
    e=np.exp(-np.arange(int(.5*SA))/(SA*.075));y=fin(np.stack([(lambda c:c/np.abs(c).max())(rig(ss.sosfilt(ss.butter(2,1500,'lp',fs=SA,output='sos'),mixd([(di(n,r,'s'),0,1)],.5))*e,A,cb,.62)) for A,cb,r in((A5,CL,1),(AJ,CR,3))],1));y=trim(y,GR,most=.42,fade=.12);ZM.append(dict(s=F.sample(f'Mute {n}',y,GR,n),key=(n-1 if n>40 else 28,n+2 if n<58 else 72),vel=(108,127),a=.001,r=.05))
F.preset('Power Chords',0,24,[(F.inst('Power Chords',Z),{})]);F.preset('Chugs',0,25,[(F.inst('Chugs 1',ZC[0]),{})]);F.preset('Chugs',1,25,[(F.inst('Chugs 2',ZC[1]),{})]);F.preset('Lead Guitar',0,26,[(F.inst('Lead Guitar',ZL),{})]);print('guitars',round(time.time()-T0),'s',flush=True)
# ---- bass: clean low end under a driven top ----
G='karoryfer.growlybass/sustain/';ZB=[[],[]];names=['e2','gb2','a2','c3','eb3','gb3','a3','c4','eb4']
for tk in(0,1):
    ns=[note(k+'_',0) for k in names]
    for k,n in zip(names,ns):
        x=load(f'{G}{k}_ff_rr{tk+1}.wav',SA);x=retune(x,comb(x,n,SA,.1)[0]);x=x[int(np.argmax(np.abs(x)>.04*np.abs(x).max())):][:int(3.6*SA)];x=x/np.abs(x).max();lo=ss.sosfilt(ss.butter(2,260,'lp',fs=SA,output='sos'),x);lo=np.tanh(lo*2.2);hi=rig(ss.sosfilt(ss.butter(2,200,'hp',fs=SA,output='sos'),x),AJ,CR,.38);hi=hi/np.abs(hi).max()
        y=fin(lo/np.sqrt((lo[:SA]**2).mean())*.2+hi/np.sqrt((hi[:SA]**2).mean())*.085);y=y[int(np.argmax(np.abs(y)>.03)):];x,lp,q=loop(y,GR,a=1.4,b=min(3.2,len(y)/GR-.15),fade=.25);LQ.append((round(q,2),'Bass',n,0));r=ranges(ns,5,8)[n];ZB[tk].append(dict(s=F.sample(f'Bass{tk} {n}',x,GR,n,0,lp),key=r,a=.001,r=.06))
    F.preset('Driven Bass',tk,33,[(F.inst(f'Driven Bass {tk+1}',ZB[tk]),{})])
print('bass',round(time.time()-T0),'s',flush=True)
json.dump(PC,open(CACHE,'w'));print('weakest loops',sorted(LQ)[:12],flush=True)
exec(open(HERE+'/build_perc.py').read())
# ---- bank 0 in General MIDI order, so that any ordinary MIDI file finds the right instrument; every playing style on its own lives in banks 8 and up ----
def zones(name,bank=0): i=next(l[0][0] for n,b,pr,l in F.presets if n==name and b==bank);return F.insts[i][1]
def part(name,lo,hi,bank=0,**k):
    """the zones of one instrument between two keys, stretched to fill the range"""
    Z=[dict(z) for z in zones(name,bank) if z['key'][1]>=lo and z['key'][0]<=hi];m0=min(z['key'][0] for z in Z);m1=max(z['key'][1] for z in Z)
    for z in Z: a,b=z['key'];z['key']=(lo if a==m0 else max(a,lo),hi if b==m1 else min(b,hi));z.update(k)
    return Z
GM=json.load(open(HERE+'/gm_gain.json')) if os.path.exists(HERE+'/gm_gain.json') else {}
Q=[]
def gm(prog,name,Z,bank=0): Q.append((name,bank,prog,[(F.inst('GM '+name,Z),{})]))
at=lambda key,Z: [dict(z,key=(key,key)) for z in Z]
def hit1(name,k,bank=128): return [z for z in zones(name,bank) if z['key'][0]==k]
gm(29,'Lead Guitar',part('Lead Guitar',40,96));gm(30,'Distortion Guitar',ZG+ZM+[dict(z,vel=(0,107) if z['key'][0]<=72 else (0,127)) for z in part('Lead Guitar',51,96)]);gm(33,'Bass Guitar',part('Driven Bass',21,60));gm(34,'Bass Guitar Pick',part('Driven Bass',21,60))
gm(40,'Violins Violas Short',part('Violas Spiccato',40,59)+part('Violins Spiccato',60,96));gm(41,'Violas Short',part('Violas Spiccato',40,90));gm(42,'Celli Short',part('Celli Spiccato',30,84));gm(43,'Basses Short',part('Basses Spiccato',24,66))
gm(44,'Tremolo Strings',part('Celli Tremolo',28,49)+part('Violas Tremolo',50,61)+part('Violins Tremolo',62,96));S48=part('Basses Sustain',24,39)+part('Celli Sustain',40,55)+part('Violas Sustain',56,62)+part('Violins Sustain',63,96);gm(48,'Strings',S48);gm(49,'Strings 2',S48)
gm(47,'Timpani',zones('Timpani'));gm(56,'Trumpets',part('Trumpet Sustain',50,90));gm(57,'Trombones Tuba',part('Tuba Sustain',22,35)+part('Trombones Sustain',36,76));gm(58,'Tuba',part('Tuba Sustain',22,64));gm(60,'Horns',part('Horns Sustain',30,84));gm(61,'Brass Short',part('Trombones Staccato',28,54)+part('Horns Staccato',55,63)+part('Trumpet Staccato',64,90))
gm(92,'Wine Glasses',part('Mars Haze',30,66)+part('Wine Glasses',67,100));gm(98,'Crystal Bell',part('Crystal Bell',24,96));gm(108,'Kalimba',part('Kalimba',30,80)+part('Mbira',81,96) if 0 else part('Kalimba',30,96));gm(110,'Bowed Psaltery',part('Bowed Psaltery',55,100));gm(109,'Didgeridoo',part('Mars Drone',16,33)+part('Didgeridoo',34,60))
TK=((33,35),(36,36),(41,41),(43,43),(45,45),(47,47),(50,48),(52,38),(53,40),(55,37),(57,39));T=[]
for i,(k,src) in enumerate(TK):
    for z in hit1('War Drums',src): T.append(dict(z,key=(k if i else 24,TK[i+1][0]-1 if i<len(TK)-1 else 72),root=k))
gm(116,'War Drums',T);gm(14,'Hand Chimes',part('Hand Chimes',48,100))
K=[dict(z) for z in zones('Rig Kit',128)];have={z['key'][0] for z in K}
for k,nm_,src in((52,'Cymbals and Gongs',55),(58,'Hive Percussion',60),(59,'Cymbals and Gongs',59),(60,'Hive Percussion',46),(61,'Hive Percussion',45),(62,'Hive Percussion',39),(63,'Hive Percussion',36),(64,'Hive Percussion',38),(70,'Hive Percussion',54),(80,'Metal Works',37),(81,'Metal Works',36)):
    if k not in have: K+=[dict(z,key=(k,k),root=k) for z in hit1(nm_,src)]
F.presets=[(n,b+8 if b<128 else b,pr,l) for n,b,pr,l in F.presets if not(b==128 and pr==0)]+Q+[('Rig Kit',128,0,[(F.inst('Rig Kit full',K),{})])]
# levels: the recordings themselves are made quieter or louder until all instruments sit well together (players disagree about a soundfont's own volume setting)
LV={}
for nm_,bk,pg,L in F.presets:
    for i,_ in L:
        for z in F.insts[i][1]:
            for s_ in z['s']:
                if nm_ in FAMILY: LV.setdefault(s_,GM.get(FAMILY[nm_],0))
for k,q in enumerate(F.samples):
    if LV.get(k): q['x']=np.round(q['x']*10**(LV[k]/20)).astype('<i2')
print('without a level:',sorted({q['name'][:9] for k,q in enumerate(F.samples) if k not in LV}))
json.dump({f'{b-8 if b<128 else b}:{pg}':GM.get(FAMILY[n],0) for n,b,pg,_ in F.presets if n in FAMILY and b>=8},open(HERE+'/levels.json','w'))
n=F.write(HERE+'/CrystAlien.sf2');json.dump(PC,open(CACHE,'w'));print('SF2',round(n/1e6,1),'MB',len(F.presets),'presets',len(F.samples),'samples',round(time.time()-T0),'s')
