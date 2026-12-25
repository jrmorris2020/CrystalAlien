"""Plays written parts with the soundfont and mixes them: every part alone through fluidsynth (dry), then equaliser, compressor, place in the room, one shared hall, master."""
import sys,os,re,subprocess,hashlib,json;HERE=os.path.dirname(os.path.abspath(__file__));sys.path.insert(0,HERE)
import numpy as np,mido,soundfile as sf,scipy.signal as ss,pedalboard as pb,pyloudnorm as pln
from concurrent.futures import ThreadPoolExecutor
SR=44100;SF2=os.environ.get('SF2',HERE+'/CrystAlien.sf2');W='/tmp/band/';os.makedirs(W,exist_ok=True)
N={'C':0,'D':2,'E':4,'F':5,'G':7,'A':9,'B':11}
def m(s): r=re.match(r'([A-G])([#b]?)(-?\d)$',s);return N[r[1]]+{'#':1,'b':-1,'':0}[r[2]]+12*(int(r[3])+1)
class Song:
    def __init__(s,name,bpm,bars,seed=7,beats=4): s.name=name;s.bpm=bpm;s.bars=bars;s.P={};s.rng=np.random.RandomState(seed);s.bb=beats;s.tempo=[(0,bpm)]
    def t(s,beat):
        """seconds at a beat; tempo changes in steps"""
        o=0;L=s.tempo+[(1e9,0)]
        for (b,v),(b2,_) in zip(L,L[1:]):
            if beat<=b: break
            o+=(min(beat,b2)-b)*60/v
        return o
    def part(s,name,prog,banks=(0,),drum=False,**k): p=Part(s,name,prog,banks,drum,k);s.P[name]=p;return p
class Part:
    def __init__(p,song,name,prog,banks,drum,k): p.s=song;p.name=name;p.prog=prog;p.banks=banks;p.drum=drum;p.ev=[];p.wr=[];p.cc=[];p.k=k;p.i=0
    def n(p,beat,dur,pitch,vel=90,all=0,hum=1):
        """one note at an absolute beat. all: every bank plays (a section); otherwise the banks take turns (different recordings of the same note)"""
        r=p.s.rng;pitch=m(pitch) if isinstance(pitch,str) else pitch;p.wr.append((beat,dur,pitch,vel))   # as written, for the MIDI file
        for j,b in enumerate(p.banks if all else [p.banks[p.i%len(p.banks)]]):
            dt=r.normal(0,.005)*hum+(abs(r.normal(0,.008))*(j>0)+j*.004 if all else 0);v=int(np.clip(vel+r.normal(0,3.2)*hum,1,127));a=max(0,p.s.t(beat)+dt+p.k.get('late',0));e=p.s.t(beat+dur)+r.normal(0,.006)*hum;p.ev.append((a,max(a+.03,e),pitch,v,p.banks.index(b)))
        p.i+=1
    def seq(p,bar,txt,vel=90,up=0,leg=1.0,all=0,beat=0,swell=None):
        """'E3:1.5 G3:.5 -:1' one after another; chords with +, accents with ! (louder) and . (short). leg: how far a note is held"""
        b=bar*p.s.bb+beat;tot=sum(float(re.match(r'\d*\.?\d*',w.split(':')[1])[0]) for w in txt.replace('|',' ').split());b0=b
        for w in txt.replace('|',' ').split():
            q,d=w.split(':');v=vel;l=leg
            if d[-1]=='.' and d.count('.')==2: d=d[:-1];l=.5
            d=float(d)
            if q[-1]=='!': q=q[:-1];v=min(127,vel+16)
            if q[-1]=='.': q=q[:-1];l=.5
            if swell: v+=int(np.interp((b-b0)/tot,np.linspace(0,1,len(swell)),swell))
            if q!='-':
                for x in q.split('+'): p.n(b,d*l,m(x)+up,v,all)
            b+=d
        return p
    def grid(p,bar,pitch,txt,vel=100,step=.25,dur=.2,gh=58,all=0):
        """drum line: X accent, x normal, o soft, . nothing; one sign per step"""
        for i,c in enumerate(txt.replace('|','').replace(' ','')):
            if c in 'Xxo': p.n(bar*p.s.bb+i*step,dur,pitch,{'X':min(127,vel+18),'x':vel,'o':gh}[c],all)
        return p
    def exp(p,bar,pts):
        """volume over time on the player's side: [(beats from the bar, 0..1), ...]"""
        p.cc.append([(bar*p.s.bb+b,v) for b,v in pts]);return p
    def midi(p,path):
        f=mido.MidiFile(ticks_per_beat=960);T=mido.MidiTrack();f.tracks.append(T);T.append(mido.MetaMessage('set_tempo',tempo=500000));q=lambda s:int(round(s*1920));E=[]
        for c,b in enumerate(p.banks):
            ch=9 if p.drum else c if c<9 else c+1
            if not p.drum: E.append((0,0,mido.Message('control_change',channel=ch,control=0,value=b+8)))
            E.append((0,1,mido.Message('program_change',channel=ch,program=p.prog)));E.append((0,2,mido.Message('control_change',channel=ch,control=7,value=127)));E.append((0,3,mido.Message('control_change',channel=ch,control=10,value=64)))
            val=lambda v:int(np.clip(127*max(0,v)**.6,0,127))
            for G in sorted(p.cc):   # inside one curve the volume glides, between curves it stays
                for (b0,v0),(b1,v1) in zip(G,G[1:]):
                    k=max(1,int((b1-b0)*6))
                    for i in range(k): E.append((q(p.s.t(b0+(b1-b0)*i/k)),4,mido.Message('control_change',channel=ch,control=11,value=val(v0+(v1-v0)*i/k))))
                E.append((q(p.s.t(G[-1][0])),4,mido.Message('control_change',channel=ch,control=11,value=val(G[-1][1]))))
        L={};cut=0
        for x in sorted(p.ev):   # the same key struck again: let go of it just before, or its own release would silence the new note
            k=(x[4],int(x[2]));y=list(x)
            if k in L and L[k][1]>y[0]-.008: L[k][1]=max(L[k][0]+.02,y[0]-.008);cut+=1
            L[k]=y;p.__dict__.setdefault('_o',[]).append(y)
        O=p._o;p._o=[];p.cut=cut
        for a,e,n,v,c in O: ch=9 if p.drum else c;E.append((q(a),6,mido.Message('note_on',channel=ch,note=int(n),velocity=v)));E.append((q(e),5,mido.Message('note_off',channel=ch,note=int(n))))
        E.sort(key=lambda x:(x[0],x[1]));t=0
        for a,_,g in E: T.append(g.copy(time=a-t));t=a
        T.append(mido.MetaMessage('end_of_track',time=1920*4));f.save(path)
    def play(p):
        h=W+p.name.replace(' ','_');p.midi(h+'.mid');k=hashlib.md5(open(h+'.mid','rb').read()+str(os.path.getmtime(SF2)).encode()).hexdigest()
        if not(os.path.exists(h+'.wav') and os.path.exists(h+'.key') and open(h+'.key').read()==k):
            subprocess.run(['fluidsynth','-ni','-q','-R0','-C0','-g','.5','-o','synth.midi-bank-select=gs','-o','synth.polyphony=512','-O','float','-r',str(SR),'-F',h+'.wav',SF2,h+'.mid'],capture_output=True);open(h+'.key','w').write(k)
        x,_=sf.read(h+'.wav',dtype='float32',always_2d=True);return x
MT=pln.Meter(SR);LEVEL=json.load(open(HERE+'/levels.json')) if os.path.exists(HERE+'/levels.json') else {}
def loud(x):
    """how loud the part is while it plays: loudness of its louder stretches (400 ms windows, ear-weighted)"""
    y=x.copy()
    for f in MT._filters.values(): y=ss.lfilter(f.b,f.a,y,axis=0)
    e=np.add.reduceat((y**2).sum(1),np.arange(0,len(y),SR//5))/(SR//5);e=(e[:-1]+e[1:])/2;e=e[e>e.max()*1e-3];return -.691+10*np.log10(np.percentile(e,85)+1e-12)
def eq(*b):
    P=[]
    for q in b: P.append(pb.HighpassFilter(q[1]) if q[0]=='hp' else pb.LowpassFilter(q[1]) if q[0]=='lp' else pb.LowShelfFilter(q[1],q[2],.7) if q[0]=='ls' else pb.HighShelfFilter(q[1],q[2],.7) if q[0]=='hs' else pb.PeakFilter(q[0],q[1],q[2]))
    return pb.Pedalboard(P)
def hall(rt=(2.6,2.2,1.7,.9),pre=.024,seed=3,L=3.2):
    """a hall made from noise: every band dies away at its own speed, a few early echoes from the walls"""
    n=int(L*SR);r=np.random.RandomState(seed);t=np.arange(n)/SR;o=np.zeros((n,2));B=((40,260),(260,1300),(1300,4800),(4800,13000))
    for c in(0,1):
        x=r.randn(n)
        for (a,b),q,g in zip(B,rt,(1.0,1.0,.8,.45)): o[:,c]+=ss.sosfilt(ss.butter(2,(a,b),'bp',fs=SR,output='sos'),x)*np.exp(-6.9*t/q)*g
    o*=(1-np.exp(-t/.018))[:,None];o/=np.sqrt((o**2).sum(0));k=int(pre*SR);h=np.zeros((n+k,2));h[k:]=o
    for d,g,p in((.011,.32,-.6),(.017,.28,.7),(.023,.24,-.2),(.031,.2,.5),(.041,.17,-.8),(.053,.12,.3)): i=int(d*SR);h[i,0]+=g*(1-p)/2;h[i,1]+=g*(1+p)/2
    return h
def place(x,pan,width):
    M=(x[:,0]+x[:,1])/2;S=(x[:,0]-x[:,1])/2*width;a=(pan+1)*np.pi/4;return np.stack([(M+S)*np.cos(a)*1.414,(M-S)*np.sin(a)*1.414],1)
def env(song,pts,n):
    """gain over time: [(bar, dB), ...]"""
    t=np.array([song.t(b*song.bb) for b,_ in pts]);return 10**(np.interp(np.arange(n)/SR,t,[d for _,d in pts])/20)
def mix(song,tail=3.0,stems=None,quiet=False):
    n=int((song.t(song.bars*song.bb)+tail)*SR)
    with ThreadPoolExecutor(2) as X: R=dict(zip(song.P,X.map(lambda p:p.play(),song.P.values())))
    dry=np.zeros((n,2));wet=np.zeros((n,2));info={}
    for name,p in song.P.items():
        k=p.k;x=np.zeros((n,2),np.float32);r=R[name][:n];x[:len(r)]=r
        x*=10**(-LEVEL.get(f'{128 if p.drum else p.banks[0]}:{p.prog}',0)/20)   # the soundfont's own balance is undone here, the mix has its own
        if k.get('eq'): x=eq(*k['eq'])(x.T.astype(np.float32),SR).T
        if k.get('comp'): x=pb.Pedalboard([pb.Compressor(*k['comp'])])(x.T.astype(np.float32),SR).T
        if k.get('drive'): d=k['drive'];x=np.tanh(x*d/np.percentile(np.abs(x),99.9))
        l=loud(x);x=x*10**((k.get('lufs',-22)-l)/20)
        if k.get('gain'): x=x*env(song,k['gain'],n)[:,None]
        x=place(x,k.get('pan',0),k.get('width',1));dry+=x;wet+=x*10**(k.get('send',-12)/20);info[name]=(round(l,1),round(float(np.abs(x).max()),2))
        if stems is not None: stems[name]=x.astype(np.float16)
    H=hall();w=np.stack([ss.fftconvolve(wet[:,c],H[:,c])[:n] for c in(0,1)],1);w=eq(('hp',140),(320,-2.5,.8))(w.T.astype(np.float32),SR).T
    if stems is not None: stems['_hall']=w.astype(np.float16)
    if not quiet: print(info)
    return dry+w
def master(x,lufs=-12.0,peak=-1.0,tilt=()):
    """gentle glue, tone, then loudness with a limiter that looks ahead"""
    x=pb.Pedalboard([pb.HighpassFilter(28),pb.Compressor(-16,1.6,30,220)])(x.T.astype(np.float32),SR).T
    if tilt: x=eq(*tilt)(x.T.astype(np.float32),SR).T
    for _ in range(4):
        g=lufs-MT.integrated_loudness(x);y=x*10**(g/20);y=limit(y,10**(peak/20));e=lufs-MT.integrated_loudness(y)
        if abs(e)<.15: break
        x=x*10**(e*.9/20)
    return y
def limit(x,c,look=.004,rel=.09):
    k=int(look*SR);os4=ss.resample_poly(x,4,1,axis=0);p=np.abs(os4).max(1);p=p[:len(x)*4].reshape(-1,4).max(1);g=np.minimum(1,c/np.maximum(p,1e-9))
    from scipy.ndimage import minimum_filter1d,uniform_filter1d
    g=minimum_filter1d(g,2*k+1);o=np.empty_like(g);a=np.exp(-1/(rel*SR));v=1.0
    gl=g.tolist();ol=[0]*len(gl)
    for i,q in enumerate(gl):
        v=q if q<v else q+(v-q)*a if q>v else v;v=min(v,q);ol[i]=v
    g=uniform_filter1d(np.array(ol),2*k+1);return x*g[:,None]
