"""From the large render to a sprite in the game's own manner: hard edges, strong contrast, one-dot black outline, flat shadow."""
import numpy as np,cv2
from PIL import Image
def sprite(path,ss=8,contrast=1.28,sat=1.25,gain=1.08,outline=True,unsharp=.9,cut=.5):
    a=np.array(Image.open(path+'.png').convert('RGBA')).astype(np.float32)/255;h,w=a.shape[0]//ss,a.shape[1]//ss
    al=a[...,3:4];pre=a[...,:3]*al
    box=lambda v: v.reshape(h,ss,w,ss,-1).mean((1,3))
    A=box(al)[...,0];P=box(pre);c=P/np.maximum(A[...,None],1e-4)
    if unsharp:
        m=(A>.02).astype(np.float32);bl=cv2.GaussianBlur(c*m[...,None],(0,0),1.1)/np.maximum(cv2.GaussianBlur(m,(0,0),1.1)[...,None],1e-3);c=c+unsharp*(c-bl)
    g=c@np.array([.299,.587,.114],np.float32);c=g[...,None]+(c-g[...,None])*sat;c=np.clip((c-.5)*contrast+.5,0,1)*gain;c=np.clip(c,0,1)
    M=A>=cut;o=np.zeros((h,w,4),np.uint8);o[M,:3]=(c[M]*255).round();o[M,3]=255
    if outline:
        k=np.array([[0,1,0],[1,1,1],[0,1,0]],np.uint8);E=cv2.dilate(M.astype(np.uint8),k).astype(bool)&~M;o[E]=(0,0,0,255)
    s=np.array(Image.open(path+'_s.png').convert('RGBA')).astype(np.float32)/255;S=box(s[...,3:4])[...,0]>=.42;q=np.zeros((h,w,4),np.uint8);q[S]=(0,0,0,128)
    return Image.fromarray(o),Image.fromarray(q)
def join(o,q): r=q.copy();r.alpha_composite(o);return r
