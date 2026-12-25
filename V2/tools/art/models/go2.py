"""Renders the sheets for the game: every heading and pose at one dot per dot, with the flat shadow. python3 go2.py scout|skitter|ravager|leech"""
import sys,time,os;HERE=os.path.dirname(os.path.abspath(__file__));sys.path.insert(0,HERE)
from kit import *;import models2,post
from PIL import Image
OUT=HERE.rsplit('/V2/',1)[0]+'/V2/mobile/src/new';SS=4;TMP='/tmp/go2';os.makedirs(OUT,exist_ok=True);os.makedirs(TMP,exist_ok=True)
TONE=dict(ss=SS,contrast=1.2,sat=1.08,gain=1.0,unsharp=.75)
class Studio:
    def __init__(s,w,h,center,samples=14):
        sc=bpy.context.scene;s.sc=sc;sc.render.resolution_x=w*SS;sc.render.resolution_y=h*SS;s.n=samples;elev=38;d=400
        cd=bpy.data.cameras.new('cam');cd.type='ORTHO';cd.ortho_scale=max(w,h);cd.clip_end=2000;co=bpy.data.objects.new('cam',cd);sc.collection.objects.link(co)
        co.rotation_euler=(R(90-elev),0,0);co.location=(center[0],center[1]-d*math.cos(R(elev)),center[2]+d*math.sin(R(elev)));sc.camera=co
        e,a=R(37),R(36);dv=Vector((math.cos(e)*math.cos(a),math.cos(e)*math.sin(a),-math.sin(e)))
        ld=bpy.data.lights.new('sun','SUN');ld.energy=4.2;ld.angle=R(2);lo=bpy.data.objects.new('sun',ld);sc.collection.objects.link(lo);lo.rotation_euler=dv.to_track_quat('-Z','Y').to_euler()
        fd=bpy.data.lights.new('fill','SUN');fd.energy=1.3;fd.angle=R(40);fd.use_shadow=False;s.fo=bpy.data.objects.new('fill',fd);sc.collection.objects.link(s.fo);s.fo.rotation_euler=Vector((-.25,.55,-.8)).to_track_quat('-Z','Y').to_euler()
        w0=bpy.data.worlds.new('w');sc.world=w0;w0.use_nodes=True;s.bg=w0.node_tree.nodes.get('Background');s.bg.inputs[0].default_value=(.62,.64,.7,1);s.bg.inputs[1].default_value=.42
    def color(s,path): s.sc.cycles.samples=s.n;s.sc.render.filepath=path+'.png';bpy.ops.render.render(write_still=True)
    def shadow(s,path):
        objs=[o for o in s.sc.collection.objects if o.type in('MESH','CURVE')];bpy.ops.mesh.primitive_plane_add(size=2000,location=(0,0,-.05));g=bpy.context.object;g.is_shadow_catcher=True
        for o in objs: o.visible_camera=False
        s.fo.hide_render=True;s.bg.inputs[1].default_value=0;s.sc.cycles.samples=8;s.sc.render.filepath=path+'_s.png';bpy.ops.render.render(write_still=True)
        bpy.data.objects.remove(g);s.fo.hide_render=False;s.bg.inputs[1].default_value=.42
        for o in objs: o.visible_camera=True
def sprite(path,shadow):
    if not shadow: Image.new('RGBA',Image.open(path+'.png').size).save(path+'_s.png')
    return post.sprite(path,**TONE)
def heads(name,w,h,args,scale=1,lift=0,shadow=True,center=(0,0,0),only=range(16)):
    """sixteen headings, 0 away from us and on clockwise"""
    reset();r=root(0);r.scale=[scale]*3;getattr(models2,name)(*args);st=Studio(w,h,center);A=[];B=[]
    for k in only:
        r.rotation_euler=(0,0,R(90-22.5*k));r.location=(0,0,0);p=f'{TMP}/{name}_{args and args[0]}_{k}';bpy.context.view_layer.update();st.color(p)
        if shadow: r.location=(0,0,lift);bpy.context.view_layer.update();st.shadow(p)
        a,b=sprite(p,shadow);A.append(a);B.append(b)
    return A,B
def strip(L,fn):
    w,h=L[0].size;o=Image.new('RGBA',(w*len(L),h));[o.paste(i,(n*w,0)) for n,i in enumerate(L)];o.save(fn)
if __name__=='__main__':
    for n in sys.argv[1:]:
        t=time.time()
        if n in('scout','skitter'):
            sc={'scout':1,'skitter':.8}[n]
            for p,nm in((0,'straight'),(1,'left'),(2,'right')):
                a,b=heads(n,100,100,(p,),sc,shadow=p==0);strip(a,f'{OUT}/{n}_{nm}.png')
                if p==0: strip(b,f'{OUT}/{n}_shadow.png')
        if n=='ravager': a,b=heads(n,120,120,(),.86,lift=9);strip(a,f'{OUT}/ravager.png');strip(b,f'{OUT}/ravager_shadow.png')
        if n=='leech':
            A=[];B=[]
            for k,ar in enumerate(((2,0,True),(2,0,False),(3,0,False),(4,0,False),(4,1,False),(4,2,False))):
                reset();r=root(0);r.scale=[1.0]*3;models2.leech(*ar);st=Studio(220,220,(0,0,20/math.cos(R(38))));p=f'{TMP}/leech_{k}';st.color(p);sh=k<4
                if sh: st.shadow(p)
                a,b=sprite(p,sh);A.append(a)
                if sh: B.append(b)
            strip(A,f'{OUT}/leech.png');strip(B,f'{OUT}/leech_shadow.png')
        print(n,round(time.time()-t,1),'s',flush=True)
