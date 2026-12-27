"""Six original Emerald Forest card renders. The last three are editable bust studies."""
import bpy, math, sys, os
from mathutils import Vector as V, Matrix
sys.path.insert(0, os.path.abspath("art"))
from skin_reader import read_skin

bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
sc.render.engine="CYCLES"
sc.cycles.samples=int(os.getenv("SAMPLES",12))
sc.cycles.max_bounces=3
sc.cycles.use_denoising=False
sc.render.film_transparent=True
sc.render.image_settings.color_mode="RGBA"
sc.render.resolution_x=560
sc.render.resolution_y=480
sc.render.resolution_percentage=int(os.getenv("SCALE",100))
sc.view_settings.view_transform="AgX"
sc.view_settings.look="AgX - Medium High Contrast"
sc.world=bpy.data.worlds.new("Sky")
sc.world.color=(.64,.77,.96)
mats={}
def mat(code):
    if code not in mats:
        col=tuple((x/255)**2.2 for x in bytes.fromhex(code[:6]))+(1,)
        m=bpy.data.materials.new(code)
        m.use_nodes=True
        bs=m.node_tree.nodes["Principled BSDF"]
        bs.inputs["Base Color"].default_value=col
        bs.inputs["Roughness"].default_value=.16 if code.endswith("*") else .68
        if code.endswith("+"):
            bs.inputs["Emission Color"].default_value=col
            bs.inputs["Emission Strength"].default_value=2.3
        mats[code]=m
    return mats[code]
def add(name,mesh):
    o=bpy.data.objects.new(name,mesh)
    collection.objects.link(o)
    return o
def solid(name, rows, color):
    n=len(rows[0])
    faces=[]
    for j in range(len(rows)-1):
        for i in range(n):
            a=j*n+i;b=j*n+(i+1)%n
            faces.append((a,b,b+n,a+n))
    faces.extend([tuple(reversed(range(n))),tuple(range((len(rows)-1)*n,len(rows)*n))])
    m=bpy.data.meshes.new(name)
    m.from_pydata([p for ring in rows for p in ring],[],faces)
    m.materials.append(mat(color))
    m.update()
    return add(name,m)
def leaf(a,b,width,color,curve=0,depth=.46,name="Quill"):
    a,b=V(a),V(b)
    spine=(b-a).normalized()
    x=spine.cross(V((0,-1,.1))).normalized()
    y=spine.cross(x)
    rows=[]
    for t,w in [(0,.2),(.27,.93),(.53,1),(.8,.52),(1,.016)]:
        c=a.lerp(b,t)+x*(curve*math.sin(math.pi*t))
        rows.append([c+(x*math.cos(ang)+y*math.sin(ang)*depth)*w*width for ang in [i*math.pi/3 for i in range(6)]])
    return solid(name,rows,color)
def ball(center,radius,color,tilt=0,name="Mask",smooth=False):
    rot=Matrix.Rotation(tilt,3,'Y')
    n=24 if smooth else 15
    rows=[]
    for i in range(n//2+1):
        ang=math.pi*(i/(n//2)-.5)
        z=math.sin(ang); d=max(.003,math.cos(ang))
        rows.append([V(center)+rot @ V((radius[0]*d*math.cos(t*math.tau/n),radius[1]*d*math.sin(t*math.tau/n),radius[2]*z)) for t in range(n)])
    ob=solid(name,rows,color)
    if smooth:
        for poly in ob.data.polygons:poly.use_smooth=True
    return ob
def branch(points,radii,color):
    rows=[]
    for i,p in enumerate(points):
        tangent=V(points[min(i+1,len(points)-1)])-V(points[max(i-1,0)])
        align=tangent.to_track_quat("Z","Y")
        rows.append([V(p)+align@V((math.cos(a)*radii[i],math.sin(a)*radii[i],0)) for a in [j*math.tau/8 for j in range(8)]])
    solid("Antler",rows,color)
def portrait(k):
    bird=k==4
    stag=k==5
    main,shade,cream,fire,iris={
        4:("FFF2C9","744333","FFF7E4","F6BA22","20AA63*"),
        5:("B87542","593624","F7D493","1BE2B5+","28DCC7*"),
        6:("214942","112330","49975E","29FBD0+","28EAC5*")
    }[k]
    leaves=["0D5640","218147","5AA737","BCDE37"] if k!=6 else ["102E2E","205339","357A3E","88B934"]
    ball((0,.17,-.55),(1.05,.82,1.35),shade,name="Mantle")
    ball((0,0,.28),(1.16,.94,1.1),main,name="Crown")
    ball((0,-.52,-.04),(.98,.65,.76),main,name="Cheeks")
    for d in (-1,1):
        for j in range(6):
            a=j*.34-.74
            leaf((d*.69,.03,.13-j*.16),(d*(1.16+.76*math.cos(a)),.3,.04-1.6*math.sin(a)-.49*j/5),.38,leaves[(8-j)%4],.12*d)
        for j in range(4):
            leaf((d*.49,-.41,-.49-j*.2),(d*(1.44-j*.11),-.56,-1.08-j*.29),.3,leaves[(j+1)%4],-.1*d)
        for j in range(3):
            leaf((d*.57,-.72,.05-j*.24),(d*(1.43-j*.08),-.62,-.13-.36*j),.206,cream if bird or j==1 else main,.12*d)
        if bird:
            for j in range(6):
                leaf((d*(.59+.14*j),.29,-.46-j*.09),(d*(1.67+.29*j),.58,2.14-.44*j),.34,leaves[(7-j//2)%4],d*-.22,name="Primary")
                leaf((d*(.77+.13*j),.05,-.49-j*.13),(d*(1.66+.16*j),.22,1.06-.35*j),.26,leaves[(6-j//2)%4],d*-.1)
            for j in range(3):
                leaf((.4*d,-.51,.79),(d*(1.21+j*.2),-.06,1.88-j*.25),.26,leaves[3-j],.15*d)
        else:
            leaf((d*.67,0,.61),(d*2.03,-.05,1.55),.47,shade,.03)
            leaf((d*.72,-.16,.61),(d*1.86,-.18,1.42),.29,leaves[2],.03)
            if stag:
                pts=[(.51,.89),(.78,1.72),(1.57,1.87),(2.14,2.34),(2.31,2.93)]
                leaf((d*2.15,.11,2.38),(d*2.10,.03,2.93),.16,leaves[2])
                leaf((d*2.26,.11,2.81),(d*2.47,.05,3.28),.162,fire,depth=.98)
                leaf((d*1.67,.17,1.96),(d*2.12,.07,1.77),.13,leaves[1])
                leaf((d*.94,-1,.61),(d*1.29,-1.01,.81),.054,shade,-.03*d)
                branch([(d*x,.11,z) for x,z in pts],[.21,.17,.14,.105,.024],shade)
                for x,z,bend,h in [(.78,1.65,-.33,1.09),(1.43,1.82,-.12,.87),(2.12,2.33,.75,.22)]:
                    branch([(d*x,.1,z),(d*(x+bend*.54),.12,z+h*.62),(d*(x+bend),.06,z+h)],[.132,.087,.015],main)
                    leaf((d*(x+bend),.06,z+h-.14),(d*(x+bend+.05),.06,z+h+.45),.138,fire,depth=.98)
                    leaf((d*(x+bend*.55),.1,z+h*.6),(d*(x+bend*.55+.39),.08,z+h*.6+.32),.143,leaves[2])
            else:
                branch([(d*.61,0,1.04),(d*.91,.02,1.55),(d*.83,.14,2.17),(d*1.35,.2,2.81)],[.26,.28,.18,.01],"04C682*")
                leaf((d*.59,-.193,1.02),(d*.88,-.11,2.2),.081,fire,.14*d)
                for n in range(2):
                    leaf((d*.54,-.84,-n*.2),(d*1.09,-.74,-.29-n*.2),.058,fire,.07*d)
        # Recessed orbital rim, iris, pupil, paired corneal reflections and brow.
        if k==6:
            for j in range(2):
                leaf((d*(.88+j*.16),-.61,-.94-j*.10),(d*(.34+j*.12),-.73,-1.61-j*.21),.074,fire,.11*d)
        ball((d*.565,-.929,.37),(.41,.172,.475 if k!=6 else .361),shade,-d*.24)
        ball((d*.565,-1.003,.37),(.37,.159,.424 if k!=6 else .321),"111725*",-d*.24,smooth=True)
        ball((d*.56,-1.092,.365),(.323,.115,.35 if k!=6 else .251),iris,-d*.24,smooth=True)
        ball((d*.54,-1.172,.414),(.181 if k!=6 else .09,.064,.253 if k!=6 else .225),"071421*",-d*.14,smooth=True)
        ball((d*.54-.071,-1.224,.542),(.081,.04,.084),"FFFFFF+",smooth=True)
        ball((d*.54+.096,-1.222,.308),(.036,.024,.036),"FFFFFF+",smooth=True)
        leaf((d*.12,-1.075,.49 if k==6 else .63),(d*1.17,-.807,1.04),.19,main if bird else leaves[2],-.092*d)
        leaf((d*.22,-1.164,.49 if k==6 else .66),(d*1.13,-1.006,.913),.061,shade)
        for j in range(3):
            leaf((d*(.09+j*.18),-.77,-.51),(d*(.09+j*.26),-.82,-1.86+j*.21),.23,cream if bird else leaves[3-j],.03)
    if bird:
        branch([(0,-.95,.36),(0,-1.31,.16),(0,-1.66,-.08),(0,-1.68,-.46)],[.21,.37,.242,.02],fire)
    else:
        ball((0,-1.008,-.199),(.49,.59,.49) if stag else (.55,.53,.42),cream)
        ball((0,-1.555,-.17) if stag else (0,-1.45,-.094),(.298,.158,.17),"201C25*",smooth=True)
        for d in (-1,1):
            leaf((0,-1.56 if stag else -1.46,-.39),(.29*d,-1.49 if stag else -1.414,-.319),.032,shade,-.049*d)
    for j in range(-1,2):
        leaf((.11*j,-.58,.89),(.64*j,-.19,1.87-.32*abs(j)),.217,leaves[3-abs(j)],.13*j)
    leaf((0,-1.01,.54),(0,-.73,1.43),.208,shade,depth=.59)
    leaf((0,-1.072,.624),(0,-.84,1.31),.145,fire if not bird else "1FE596*",depth=.59)
for loc,energy,sz,col in [((-3,-4,6),520,4,(1,.86,.61)),((4,-4,2),265,4,(.62,.86,1)),((1,2,4),651,3,(.8,1,.93))]:
    bpy.ops.object.light_add(type="AREA",location=loc)
    ob=bpy.context.object
    ob.data.energy=energy
    ob.data.color=col
    ob.data.size=sz
    ob.rotation_euler=(-V(loc)).to_track_quat('-Z','Y').to_euler()
bpy.ops.object.camera_add()
cam=sc.camera=bpy.context.object
cam.data.type="ORTHO"
for i,name in enumerate(("Sporeling","Bushfox","Golem","Flora Griffin","Ancient Antler","Emerald Stalker"),1):
    collection=bpy.data.collections.new(name)
    sc.collection.children.link(collection)
    if i<=3:
        ob=add(name,read_skin(name))
        ob.rotation_euler[2]=math.pi
    else:
        portrait(i)
    bpy.context.view_layer.update()
    rot=V((.47 if i<=3 else .22,1,-.18 if i<=3 else -.06)).to_track_quat('-Z','Y')
    verts=[rot.inverted() @ (o.matrix_world @ v.co) for o in collection.objects for v in o.data.vertices]
    lo=V([min(p[k] for p in verts) for k in range(3)])
    hi=V([max(p[k] for p in verts) for k in range(3)])
    cam.rotation_euler=rot.to_euler()
    cam.location=rot @ ((lo+hi)/2+V((0,0,12)))
    cam.data.ortho_scale=max((hi-lo).x,(hi-lo).y*7/6)*1.045
    sc.render.filepath=os.path.abspath(os.getenv("DEST","assets/portraits")+f"/{i}.png")
    bpy.ops.render.render(write_still=True)
    collection.hide_render=True
    collection.hide_viewport=True
if os.getenv("SAVE_BUSTS"):
    for i,group in enumerate(sc.collection.children):
        group.hide_render=group.hide_viewport=False
        for o in group.objects:o.location.x+=(i-2.5)*6.8
    cam.location=(0,-45,6)
    cam.rotation_euler=V((0,45,-6)).to_track_quat('-Z','Y').to_euler()
    cam.data.ortho_scale=42
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath('assets/portraits/Forest.blend'),compress=True)
