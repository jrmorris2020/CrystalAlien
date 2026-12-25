"""Guitar through a captured amplifier and a designed 4x12 speaker response."""
import json,os,numpy as np,torch,scipy.signal as ss
torch.set_grad_enabled(False);LIB=os.environ.get('LIB','/home/claude/work/lib/')+'x_NAM_models/'
class Nam:
    def __init__(s,f):
        m=json.load(open(LIB+f));w=torch.tensor(m['weights'],dtype=torch.float32);k=[0]
        def take(*sh): n=int(np.prod(sh));v=w[k[0]:k[0]+n].reshape(*sh);k[0]+=n;return v
        s.A=[]
        for c in m['config']['layers']:
            ch,ks=c['channels'],c['kernel_size'];a=dict(re=take(ch,c['input_size'],1),L=[],d=c['dilations'],k=ks)
            for d in c['dilations']: a['L'].append((take(ch,ch,ks),take(ch),take(ch,c['condition_size'],1),take(ch,ch,1),take(ch)))
            a['hr']=take(c['head_size'],ch,1);a['hb']=take(c['head_size']) if c['head_bias'] else None;s.A.append(a)
        s.scale=float(w[k[0]]);assert k[0]+1==len(w),(k,len(w))
    def __call__(s,x):
        """48 kHz, about -18 dBu guitar level"""
        F=torch.nn.functional;c=torch.tensor(np.asarray(x,np.float32))[None,None];y=c;H=None
        for a in s.A:
            y=F.conv1d(y,a['re']);h=torch.zeros_like(y) if H is None else H
            for (w,b,mi,w1,b1),d in zip(a['L'],a['d']):
                z=torch.tanh(F.conv1d(F.pad(y,((a['k']-1)*d,0)),w,b,dilation=d)+F.conv1d(c,mi));h=h+z;y=y+F.conv1d(z,w1,b1)
            H=F.conv1d(h,a['hr'],a['hb'])
        return (H[0,0]*s.scale).numpy()
def cab(sr=48000,n=2048,seed=5,dark=0):
    """close microphone on a 4x12: resonance near 110 Hz, dip in the low mids, presence at 2.5 to 3.5 kHz, steep fall above 5 kHz"""
    f=np.fft.rfftfreq(n*4,1/sr);p=np.array([[20,-30],[50,-14],[75,-4],[105,3.5],[140,2.5],[220,0],[420,-3.5],[650,-2.5],[1000,-.5],[1600,1.5],[2400,5],[3200,6-dark],[4000,3-dark],[4600,1-dark],[5400,-5-dark],[6500,-13-dark],[8000,-21],[11000,-34],[16000,-50],[24000,-60]])
    db=np.interp(np.log(np.maximum(f,10)),np.log(p[:,0]),p[:,1]);r=np.random.RandomState(seed);k=np.interp(np.log(np.maximum(f,10)),np.linspace(np.log(60),np.log(9000),46),r.randn(46));db+=k*1.3
    m=10**(db/20);c=np.fft.irfft(np.log(np.maximum(m,1e-5)));c[1:n*2]*=2;c[n*2+1:]=0;h=np.fft.irfft(np.exp(np.fft.rfft(c)))[:n];h*=np.hanning(2*n)[n:];d=int(.0011*sr);h[d:]+=.16*h[:-d].copy();return h/np.sqrt((h**2).sum())
def tight(x,sr=48000):
    """what a pedal before the amp does: less bass, more bite, so fast notes stay clear"""
    x=ss.sosfilt(ss.butter(2,130,'hp',fs=sr,output='sos'),x);b,a=ss.iirpeak(850,.9,fs=sr);return x+.9*ss.lfilter(b,a,x)
