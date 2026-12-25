"""Loading, tuning, trimming and looping recordings."""
import numpy as np,soundfile as sf,librosa,re,glob,os,scipy.signal as ss
LIB=os.environ.get('LIB','/home/claude/work/lib/');SR=44100;NN={n:i for i,n in enumerate(['c','db','d','eb','e','f','gb','g','ab','a','bb','b'])};NN.update({'c#':1,'d#':3,'f#':6,'g#':8,'a#':10})
def load(f,sr=SR,mono=True):
    p=f if f[0]=='/' else LIB+f
    try: x,r=sf.read(p,always_2d=True,dtype='float32')
    except sf.LibsndfileError:   # a few files carry a damaged header: read past it
        import subprocess,io;w=subprocess.run(['ffmpeg','-v','error','-i',p,'-f','wav','-c:a','pcm_f32le','-'],capture_output=True).stdout
        if len(w)<1000:
            alt=[g for g in sorted(glob.glob(re.sub(r'_rr\d',r'_rr?',p))) if g!=p]
            for g in alt:
                try: x,r=sf.read(g,always_2d=True,dtype='float32');break
                except sf.LibsndfileError: continue
        else: x,r=sf.read(io.BytesIO(w),always_2d=True,dtype='float32')
    x=x.mean(1,keepdims=True) if mono else (np.repeat(x,2,1) if x.shape[1]==1 else x[:,:2])
    if r!=sr: x=ss.resample_poly(x,*(lambda g:(sr//g,r//g))(np.gcd(sr,r)),axis=0).astype(np.float32)
    return x[:,0] if mono else x
def note(t,octave=1):
    """midi number from a name such as A#1; octave: 1 where C4 is middle C"""
    m=re.search(r'(?:^|_)([A-Ga-g][#b]?)(-?\d)(?:_|\.|$)',t);return NN[m.group(1).lower()]+12*(int(m.group(2))+octave)
def pitch(x,guess,sr=SR,span=14):
    """true pitch as a midi number with cents; looks within span semitones of the guess"""
    y=x if x.ndim==1 else x.mean(1);k=np.argmax(np.abs(y)>.25*np.abs(y).max());y=y[k+int(.04*sr):k+int(.04*sr)+int(1.2*sr)]
    if len(y)<4096: y=np.pad(y,(0,4096-len(y)))
    lo,hi=librosa.midi_to_hz(guess-span),librosa.midi_to_hz(guess+span);fl=int(max(2048,2**np.ceil(np.log2(sr/lo*4))));f,v,p=librosa.pyin(y,fmin=lo,fmax=min(hi,sr/4),sr=sr,frame_length=fl,hop_length=fl//16,max_transition_rate=6)
    ok=np.isfinite(f)&(p>.2)
    return float(librosa.hz_to_midi(np.median(f[ok]))) if ok.sum()>=2 else None
def trim(x,sr=SR,thr=.012,pre=.002,most=None,fade=.05):
    """from just before the sound starts, at most so many seconds, with a short fade at the end"""
    m=np.abs(x) if x.ndim==1 else np.abs(x).max(1);k=max(0,int(np.argmax(m>thr*m.max()))-int(pre*sr));x=x[k:]
    if most: x=x[:int(most*sr)]
    n=min(len(x),int(fade*sr));x=x.copy();w=np.linspace(1,0,n)**1.5;x[-n:]*=w if x.ndim==1 else w[:,None];h=min(len(x),48);w=np.linspace(0,1,h);x[:h]*=w if x.ndim==1 else w[:,None];return x
def tail(x,sr=SR,db=-52):
    """cut where the sound has died away"""
    m=np.abs(x) if x.ndim==1 else np.abs(x).max(1);e=np.convolve(m,np.ones(1024)/1024,'same');k=np.flatnonzero(e>e.max()*10**(db/20));return x[:min(len(x),k[-1]+2048)] if len(k) else x
def loop(x,sr=SR,a=1.1,b=None,fade=.22):
    """a seamless loop: finds two places that match, blends the way into the second with the way into the first. Gives sound and loop points"""
    m=x if x.ndim==1 else x.mean(1);n=len(m);b=int((b or n/sr-.12)*sr);b=min(b,n-64);a=int(a*sr);w=int(fade*sr);k=2048;best=(-9,a);ref=m[b-k:b]
    for s in range(max(a,w+k),min(a+int(.5*sr),b-int(.5*sr)),7):
        q=m[s-k:s];c=float((q*ref).sum()/np.sqrt((q*q).sum()*(ref*ref).sum()+1e-12))
        if c>best[0]: best=(c,s)
    s=best[1];x=x[:b+8].copy();t=np.linspace(0,1,w);t=t if x.ndim==1 else t[:,None];c=max(0,best[0]);g=1/np.sqrt((1-t)**2+t**2+2*c*t*(1-t));x[b-w:b]=(x[b-w:b]*(1-t)+x[s-w:s]*t)*g;x[b:b+8]=x[s:s+8];return x,(s,b),best[0]
def norm(x,peak=.9): return x*(peak/max(1e-6,float(np.abs(x).max())))
def rms(x): m=x if x.ndim==1 else x.mean(1);e=np.sqrt(np.convolve(m**2,np.ones(4410)/4410,'same'));return float(np.percentile(e,95))
def comb(x,n,sr=SR,a=.05,b=1.6,span=75,H=10):
    """how many cents a recording lies off note n: the offset at which all overtones together are strongest"""
    y=x if x.ndim==1 else x.mean(1);k=int(np.argmax(np.abs(y)>.25*np.abs(y).max()));y=y[k+int(a*sr):k+int(b*sr)]
    if len(y)<int(.12*sr): y=x if x.ndim==1 else x.mean(1);y=y[k+int(.02*sr):]
    N=1<<19;s=np.abs(np.fft.rfft(y*np.hanning(len(y)),N));f0=440*2**((n-69)/12);d=np.arange(-span,span+1);t=np.zeros(len(d));wd=sr/len(y)*1.2
    for h in range(1,H+1):
        if f0*h*1.05>sr*.45: break
        w=max(1,int(wd/2/sr*N));c=np.cumsum(np.concatenate([[0],s**2]));j=np.round(f0*h*2**(d/1200)*N/sr).astype(int);e=np.sqrt((c[j+w+1]-c[j-w])/(2*w+1));t+=np.log(e/np.median(e)+1e-9)*e.max()**.5
    j=int(np.argmax(t));return float(d[j]),float(t[j]-np.median(t))

# which General MIDI instrument sets the level of each playing style (levels in gm_gain.json)
FAMILY={'Violins Spiccato':'0:40','Violas Spiccato':'0:40','Celli Spiccato':'0:42','Basses Spiccato':'0:43','Violins Sustain':'0:48','Violas Sustain':'0:48','Celli Sustain':'0:48','Basses Sustain':'0:48','Violins Tremolo':'0:44','Violas Tremolo':'0:44','Celli Tremolo':'0:44','Horns Sustain':'0:60','Horns Staccato':'0:60','Trombones Sustain':'0:57','Trombones Staccato':'0:57','Tuba Sustain':'0:57','Trumpet Sustain':'0:56','Trumpet Staccato':'0:56','Power Chords':'0:30','Chugs':'0:30','Lead Guitar':'0:30','Distortion Guitar':'0:30','Driven Bass':'0:34','Timpani':'0:47','Timpani Roll':'0:47','Rig Kit':'128:0','Metal Works':'128:0','Cymbals and Gongs':'128:0','Hive Percussion':'128:0','Mars Effects':'128:0','War Drums':'0:116','Mars War Kit':'0:116','Kalimba':'0:108','Mbira':'0:108','Hand Chimes':'0:108','Didgeridoo':'0:109','Didgeridoo Growl':'0:109','Didgeridoo Calls':'0:109','Mars Drone':'0:109','Wine Glasses':'0:92','Bowed Psaltery':'0:92','Mars Haze':'0:92','Crystal Bell':'0:92','Mars Wind':'0:92'}
