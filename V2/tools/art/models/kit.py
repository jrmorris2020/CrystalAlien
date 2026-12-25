"""Small modelling kit for sprites in the look of the game: 1 unit = 1 dot at 1x."""
import bpy,bmesh,math,random,os
from mathutils import Vector,Matrix,Euler
R=math.radians
def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True);M.clear();s=bpy.context.scene
    s.render.engine='CYCLES';s.cycles.device='CPU';s.cycles.samples=48;s.cycles.use_denoising=False;s.cycles.max_bounces=3;s.render.film_transparent=True
    s.view_settings.view_transform='Standard';s.view_settings.look='None';s.render.image_settings.file_format='PNG';s.render.image_settings.color_mode='RGBA'
    s.cycles.pixel_filter_type='BOX';s.cycles.filter_width=1.0;s.render.threads_mode='AUTO'
M={}
def mat(name,col,rough=.45,metal=0,emit=0,ramp=None):
    """ramp: colours from the middle of the visible form to its rim, for clear orange or glowing parts"""
    if name in M: return M[name]
    m=bpy.data.materials.new(name);m.use_nodes=True;n=m.node_tree.nodes;l=m.node_tree.links;b=n.get('Principled BSDF')
    c=[((v/255)/12.92 if v/255<=.04045 else ((v/255+.055)/1.055)**2.4) for v in col]+[1]
    b.inputs['Base Color'].default_value=c;b.inputs['Roughness'].default_value=rough;b.inputs['Metallic'].default_value=metal
    if emit: b.inputs['Emission Color'].default_value=c;b.inputs['Emission Strength'].default_value=emit
    if ramp:
        w=n.new('ShaderNodeLayerWeight');w.inputs[0].default_value=.5;r=n.new('ShaderNodeValToRGB');e=r.color_ramp
        while len(e.elements)<len(ramp): e.elements.new(.5)
        for k,(p,q) in enumerate(ramp): e.elements[k].position=p;e.elements[k].color=[((v/255)/12.92 if v/255<=.04045 else ((v/255+.055)/1.055)**2.4) for v in q]+[1]
        l.new(w.outputs['Facing'],r.inputs[0]);l.new(r.outputs[0],b.inputs['Base Color']);l.new(r.outputs[0],b.inputs['Emission Color']);b.inputs['Emission Strength'].default_value=emit or .55
    M[name]=m;return m
def C(k):
    T=dict(white=((244,244,240),.4),grey=((150,154,160),.45),dark=((62,64,68),.5),black=((17,17,20),.35),steel=((186,190,196),.28,.6),orange=((255,138,18),.4),gold=((255,176,24),.35),blue=((28,98,196),.4),red=((196,22,16),.4),
           olive=((134,138,26),.5),lime=((150,190,46),.45),green=((22,92,44),.5),moss=((58,74,24),.6),shell=((26,28,26),.3),bone=((92,96,88),.5),dirt=((146,74,42),.9),dirt2=((112,54,32),.95),yellow=((250,214,40),.4),tan=((196,120,60),.7))
    if k in T: a=T[k];return mat(k,a[0],a[1],a[2] if len(a)>2 else 0)
    G=dict(cyan=((90,232,255),2.2),glow=((190,255,60),2.0),hot=((255,214,90),2.4),redlight=((255,40,24),1.8),greenlight=((60,255,130),1.8))
    if k in G: return mat(k,G[k][0],.4,0,G[k][1])
    if k=='dome': return mat(k,(255,140,20),.18,0,.5,[(0,(255,196,70)),(.2,(214,112,20)),(.55,(140,58,8)),(1,(58,18,4))])
    if k=='wheel': return mat(k,(240,146,26),.35,0,.22,[(0,(255,200,64)),(.35,(240,142,24)),(.75,(196,96,12)),(1,(110,48,6))])
    if k=='tread': return mat(k,(150,72,10),.6)
    if k=='maw': return mat(k,(170,255,40),.4,0,1.4,[(0,(250,255,170)),(.3,(170,240,40)),(.7,(70,130,10)),(1,(20,40,4))])
    if k=='crystal': return mat(k,(150,255,60),.12,0,.9,[(0,(240,255,170)),(.35,(160,240,50)),(.8,(60,150,20)),(1,(20,70,10))])
    raise KeyError(k)
ROOT=[None]
def root(rotz=0,loc=(0,0,0)):
    e=bpy.data.objects.new('root',None);bpy.context.scene.collection.objects.link(e);e.rotation_euler=(0,0,R(rotz));e.location=loc;ROOT[0]=e;return e
def put(me,loc,rot,m,bev=0,smooth=False,scale=(1,1,1),par=None):
    o=bpy.data.objects.new('o',me);bpy.context.scene.collection.objects.link(o);o.location=loc;o.rotation_euler=[R(a) for a in rot];o.scale=scale
    if m: me.materials.append(C(m) if isinstance(m,str) else m)
    if bev: b=o.modifiers.new('b','BEVEL');b.width=bev;b.segments=2;b.limit_method='ANGLE'
    if smooth: me.shade_smooth()
    o.parent=par or ROOT[0];return o
def mesh(fn):
    me=bpy.data.meshes.new('m');bm=bmesh.new();fn(bm);bm.normal_update();bm.to_mesh(me);bm.free();return me
def box(loc,size,m,rot=(0,0,0),bev=.5,top=None,shift=(0,0)):
    """top: size of the upper face as a share of the lower one (slopes)"""
    def f(bm):
        bmesh.ops.create_cube(bm,size=1);tx,ty=(top if isinstance(top,tuple) else (top,top)) if top is not None else (1,1)
        for v in bm.verts:
            u=v.co.z>0;v.co=Vector((v.co.x*size[0]*(tx if u else 1)+(shift[0] if u else 0),v.co.y*size[1]*(ty if u else 1)+(shift[1] if u else 0),v.co.z*size[2]))
    return put(mesh(f),loc,rot,m,bev)
def cyl(loc,r,h,m,rot=(0,0,0),r2=None,n=24,bev=.3):
    return put(mesh(lambda bm: bmesh.ops.create_cone(bm,cap_ends=True,segments=n,radius1=r,radius2=r if r2 is None else r2,depth=h)),loc,rot,m,bev,n>8)
def sph(loc,r,m,scale=(1,1,1),rot=(0,0,0),n=24,cut=None):
    def f(bm):
        bmesh.ops.create_uvsphere(bm,u_segments=n,v_segments=n//2,radius=r)
        if cut is not None: bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],plane_co=(0,0,cut*r),plane_no=(0,0,-1),clear_outer=True);bmesh.ops.holes_fill(bm,edges=[e for e in bm.edges if e.is_boundary])
    return put(mesh(f),loc,rot,m,0,True,scale)
def tor(loc,r,t,m,rot=(0,0,0),n=32,scale=(1,1,1)):
    def f(bm):
        k=10;V=[[bm.verts.new(((r+t*math.cos(b))*math.cos(a),(r+t*math.cos(b))*math.sin(a),t*math.sin(b))) for b in [2*math.pi*j/k for j in range(k)]] for a in [2*math.pi*i/n for i in range(n)]]
        for i in range(n):
            for j in range(k): bm.faces.new((V[i][j],V[(i+1)%n][j],V[(i+1)%n][(j+1)%k],V[i][(j+1)%k]))
    return put(mesh(f),loc,rot,m,0,True,scale)
def tube(pts,r,m,r1=None,n=10,kind='BEZIER'):
    """a smooth hose, horn or limb through the points, from radius r to r1"""
    c=bpy.data.curves.new('c','CURVE');c.dimensions='3D';c.bevel_depth=1;c.bevel_resolution=3;c.use_fill_caps=True;c.resolution_u=n
    s=c.splines.new('BEZIER' if kind=='BEZIER' else 'POLY');P=s.bezier_points if kind=='BEZIER' else s.points;P.add(len(pts)-1);r1=r if r1 is None else r1
    for i,(p,q) in enumerate(zip(P,pts)):
        if kind=='BEZIER': p.co=q;p.handle_left_type=p.handle_right_type='AUTO'
        else: p.co=tuple(q)+(1,)
        p.radius=r+(r1-r)*i/(len(pts)-1)
    o=bpy.data.objects.new('c',c);bpy.context.scene.collection.objects.link(o);c.materials.append(C(m) if isinstance(m,str) else m);o.parent=ROOT[0];return o
def rod(a,b,r,m,r1=None):
    return tube([a,b],r,m,r1,1,'POLY')
def wheel(loc,r,w,rot=(90,0,0),ribs=16):
    """clear orange tyre with ribs, pale spoked hub"""
    cyl(loc,r,w,'wheel',rot,n=28,bev=1.0);E=Euler([R(a) for a in rot]).to_matrix()
    for i in range(ribs):
        a=2*math.pi*i/ribs;v=E@Vector((math.cos(a)*(r-.1),math.sin(a)*(r-.1),0));q=(E@Matrix.Rotation(a,3,'Z')).to_euler();o=box(Vector(loc)+v,(1.0,1.5,w*.94),'tread',bev=0);o.rotation_euler=q
    cyl(loc,r*.66,w+.7,'white',rot,n=20,bev=.2);cyl(loc,r*.5,w+1.1,'black',rot,n=16,bev=.1)
    for i in range(3):
        a=math.pi*i/3;o=box(loc,(r*1.1,1.3,w+1.6),'white',bev=0);o.rotation_euler=(E@Matrix.Rotation(a,3,'Z')).to_euler()
    cyl(loc,r*.2,w+2.4,'steel',rot,n=10,bev=.1)
def studs(x0,y0,z,nx,ny,step,m,r=None):
    for i in range(nx):
        for j in range(ny): cyl((x0+i*step,y0+j*step,z+.6),r or step*.3,1.6,m,n=12,bev=.15)
def rocks(n,rx,ry,m=('dirt','dirt2'),seed=1,size=(2.5,5.5),z=0):
    g=random.Random(seed)
    for i in range(n):
        a=2*math.pi*i/n+g.uniform(-.2,.2);k=g.uniform(.85,1.12);s=g.uniform(*size)
        def f(bm):
            bmesh.ops.create_icosphere(bm,subdivisions=1,radius=s)
            for v in bm.verts: v.co*=g.uniform(.72,1.15);v.co.z*=.7
        put(mesh(f),(rx*k*math.cos(a),ry*k*math.sin(a),z+s*.12),(g.uniform(0,40),g.uniform(0,40),g.uniform(0,360)),g.choice(m))
def shot(path,w,h,ss=8,elev=38,center=(0,0,0),sun=(37,36),samples=48,ground=True):  # center in the turned picture
    """object without background to <path>.png, its shadow on flat ground to <path>_s.png; ss dots per 1x dot"""
    s=bpy.context.scene;s.render.resolution_x=w*ss;s.render.resolution_y=h*ss;s.cycles.samples=samples
    cd=bpy.data.cameras.new('cam');cd.type='ORTHO';cd.ortho_scale=max(w,h);cd.clip_end=2000;co=bpy.data.objects.new('cam',cd);s.collection.objects.link(co);d=400
    co.rotation_euler=(R(90-elev),0,0);co.location=(center[0],center[1]-d*math.cos(R(elev)),center[2]+d*math.sin(R(elev)));s.camera=co
    # light from the lower left of the picture: the shadow falls to the right and away
    e,a=R(sun[0]),R(sun[1]);dv=Vector((math.cos(e)*math.cos(a),math.cos(e)*math.sin(a),-math.sin(e)))
    ld=bpy.data.lights.new('sun','SUN');ld.energy=4.2;ld.angle=R(2);lo=bpy.data.objects.new('sun',ld);s.collection.objects.link(lo);lo.rotation_euler=dv.to_track_quat('-Z','Y').to_euler()
    fd=bpy.data.lights.new('fill','SUN');fd.energy=1.3;fd.angle=R(40);fd.use_shadow=False;fo=bpy.data.objects.new('fill',fd);s.collection.objects.link(fo);fo.rotation_euler=Vector((-.25,.55,-.8)).to_track_quat('-Z','Y').to_euler()
    w0=bpy.data.worlds.new('w');s.world=w0;w0.use_nodes=True;b=w0.node_tree.nodes.get('Background');b.inputs[0].default_value=(.62,.64,.7,1);b.inputs[1].default_value=.42
    s.render.filepath=path+'.png';bpy.ops.render.render(write_still=True)
    if ground:
        objs=[o for o in s.collection.objects if o.type in('MESH','CURVE')];bpy.ops.mesh.primitive_plane_add(size=2000,location=(0,0,-.05));g=bpy.context.object;g.is_shadow_catcher=True
        for o in objs: o.visible_camera=False
        fo.hide_render=True;b.inputs[1].default_value=0;s.cycles.samples=16;s.render.filepath=path+'_s.png';bpy.ops.render.render(write_still=True)
        bpy.data.objects.remove(g)
        for o in objs: o.visible_camera=True
