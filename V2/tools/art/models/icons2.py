"""Build-menu icons of the new units: a close look at the model in front of the menu's own Mars."""
import sys,time,os;HERE=os.path.dirname(os.path.abspath(__file__));sys.path.insert(0,HERE)
from kit import *;import models2,numpy as np,cv2
from PIL import Image
N=HERE.rsplit('/V2/',1)[0]+'/V2/mobile/src/new/'
def bg(side):
    a=np.array(Image.open(N+f'icon_{side}.png')).astype(np.float32);h,w=a.shape[:2]
    for y in range(h-5,h):          # the dark specks along the foot of the picture
        r=a[y,3:w-3,:3];m=np.median(r,0);b=np.abs(r-m).sum(-1)>40;r[b]=m
    if side=='evil':
        for y in range(21,h-2): k=(y-20)/(h-22);a[y,2:w-2,:3]*=max(0,1-k)*.9+.1
    return a
def icon(name,args,side,rz,elev,center,width,out,scale=1,sun=(40,200),ss=8):
    reset();r=root(rz);r.scale=[scale]*3;getattr(models2,name)(*args);s=bpy.context.scene;s.render.resolution_x=50*ss;s.render.resolution_y=30*ss;s.cycles.samples=40
    cd=bpy.data.cameras.new('c');cd.type='ORTHO';cd.ortho_scale=width;cd.clip_end=3000;co=bpy.data.objects.new('c',cd);s.collection.objects.link(co);d=500
    co.rotation_euler=(R(90-elev),0,0);co.location=(center[0],center[1]-d*math.cos(R(elev)),center[2]+d*math.sin(R(elev)));s.camera=co
    e,a=R(sun[0]),R(sun[1]);dv=Vector((math.cos(e)*math.cos(a)*-1,math.cos(e)*.75,-math.sin(e)));ld=bpy.data.lights.new('s','SUN');ld.energy=4.4;ld.angle=R(4);lo=bpy.data.objects.new('s',ld);s.collection.objects.link(lo);lo.rotation_euler=dv.to_track_quat('-Z','Y').to_euler()
    w0=bpy.data.worlds.new('w');s.world=w0;w0.use_nodes=True;b=w0.node_tree.nodes.get('Background');b.inputs[0].default_value=(.75,.7,.68,1);b.inputs[1].default_value=.55
    s.render.filepath='/tmp/ic.png';bpy.ops.render.render(write_still=True)
    p=np.array(Image.open('/tmp/ic.png').convert('RGBA')).astype(np.float32)/255;al=p[...,3:];pre=p[...,:3]*al;box=lambda v:v.reshape(30,ss,50,ss,-1).mean((1,3));A=box(al);C=box(pre)/np.maximum(A,1e-4)
    m=(A>.05).astype(np.float32);bl=cv2.GaussianBlur(C*m,(0,0),1.0)/np.maximum(cv2.GaussianBlur(m,(0,0),1.0)[...,None],1e-3);C=np.clip(C+.9*(C-bl),0,1);g=(C@np.array([.299,.587,.114],np.float32))[...,None];C=np.clip((g+(C-g)*1.12-.5)*1.22+.5,0,1)
    B=bg(side);al=B[...,3:]/255;o=B[...,:3]/255;k=A.copy()
    # a thin light rim like the cut-out photographs of the original
    rim=cv2.dilate((A[...,0]>.5).astype(np.float32),np.ones((3,3)))[...,None]*(1-A);q=rim*.5*np.clip(cv2.GaussianBlur((B[...,:3]/255).mean(-1),(0,0),2)[...,None]*2.2-.25,0,1);o=o*(1-q)+np.array([.96,.93,.9])*q
    o=o*(1-k)+C*k;edge=np.zeros((30,50,1),np.float32);edge[0]=edge[-1]=1;edge[:,0]=edge[:,-1]=1;edge[1]=.45;edge[-2]=.4;edge[:,1]=np.maximum(edge[:,1],.4);edge[:,-2]=np.maximum(edge[:,-2],.4);o=o*(1-edge)+B[...,:3]/255*edge
    im=np.dstack([(np.clip(o,0,1)*255).round(),B[...,3]]).astype(np.uint8);im=im.copy();im[im[...,3]==0]=0;Image.fromarray(im).save(out);return Image.fromarray(im)
if __name__=='__main__':
    L=[icon('scout',(0,),'good',-56,12,(-1.2,0,22.4),36,N+'mug_US_good.png'),
       icon('skitter',(1,),'evil',-52,24,(0,0,10.5),37,N+'mug_US_evil.png'),
       icon('ravager',(),'evil',-58,26,(4,0,14),72,N+'mug_UR_evil.png'),
       icon('leech',(4,2),'evil',12,20,(0,0,43),122,N+'mug_BL_evil.png')]
    o=Image.new('RGB',(4*54,34),(60,60,60));[o.paste(i,(k*54+2,2),i) for k,i in enumerate(L)];o.resize((o.width*6,o.height*6),0).save('/tmp/ic2.png')
