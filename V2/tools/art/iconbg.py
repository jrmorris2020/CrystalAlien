"""The empty backgrounds of the build icons, put together from the pieces that show behind the pictured things."""
import numpy as np
from PIL import Image
def clean(a,c,side):
    h,w=a.shape[:2];f=a[...,:3].astype(np.float32);sat=f.max(-1)-f.min(-1);edge=np.zeros((h,w),bool);edge[:, :3]=edge[:, -3:]=True;edge[:2]=True;edge[-3:]=True
    good=(sat>70)&(c>=3)&~((f.sum(-1)<110)&(np.arange(h)[:,None]<20))
    if side=='evil': good&=~((f[...,0]>190)&(f[...,1]>190)&(f[...,2]<90))
    xs=(np.arange(w)-24.5)/24.5;best=None
    for k in np.arange(0,6.1,.5):   # how much the bands bend
        v=np.arange(h)[:,None]+k*xs[None]**2*-1.0;b=np.round(v).astype(int);e=0;n=0
        for q in np.unique(b):
            m=(b==q)&good&~edge
            if m.sum()>4: s=f[m];e+=np.abs(s-np.median(s,0)).sum();n+=m.sum()
        e/=max(n,1)
        if best is None or e<best[0]: best=(e,k)
    k=best[1];v=np.arange(h)[:,None]-k*xs[None]**2;o=f.copy();V=np.arange(-8,h+1,.5);G=[]
    for q in V:
        m=(np.abs(v-q)<.75)&good&~edge;G.append(np.median(f[m],0) if m.sum()>2 else np.full(3,np.nan))
    G=np.array(G);ok=~np.isnan(G[:,0]);G=np.stack([np.interp(V,V[ok],G[ok,j]) for j in range(3)],-1);M=np.stack([np.interp(v,V,G[:,j]) for j in range(3)],-1)
    keep=np.abs(f-M).sum(-1)<46;o[~keep&~edge]=M[~keep&~edge]
    # borders: the odd wrong dot is replaced by its mirror image
    bad=edge&(c<c.max()*.45);mir=f[:, ::-1];mc=c[:, ::-1];o[bad&(mc>c)]=mir[bad&(mc>c)];print(side,'bend',k,'left alone',round(float(keep.mean()),2));return np.dstack([o.round().clip(0,255).astype(np.uint8),a[...,3]])
if __name__=='__main__':
    import sys
