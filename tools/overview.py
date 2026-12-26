"""Offline geometry review. Reads the serialized place dump. Includes the embedded BFX2 skin at rest."""
import bpy, json, os, math
from mathutils import Vector, Matrix
bpy.ops.wm.read_factory_settings(use_empty=True)
sc=bpy.context.scene
sc.render.engine='CYCLES'
sc.cycles.samples=int(os.getenv("MAP_SAMPLES",10))
sc.cycles.use_denoising=False
sc.cycles.max_bounces=2
sc.cycles.diffuse_bounces=1
sc.cycles.sample_clamp_indirect=1.5
sc.view_settings.view_transform="AgX"
sc.view_settings.look="AgX - Medium High Contrast"
sc.render.resolution_percentage=int(os.getenv("MAP_SCALE",100))
sc.render.resolution_x=1800
sc.render.resolution_y=1180
world=sc.world=bpy.data.worlds.new("Sky")
world.use_nodes=True
world.node_tree.nodes["Background"].inputs[0].default_value=(.42,.63,.95,1)
world.node_tree.nodes["Background"].inputs[1].default_value=.85
bpy.ops.object.light_add(type='SUN',rotation=(.45,-.52,-.65))
sun=bpy.context.object.data
sun.energy=3
sun.angle=.18
sun.color=(1,.92,.78)
shape={}
for k,make in [
    ('Ball',lambda:bpy.ops.mesh.primitive_uv_sphere_add(segments=16,ring_count=10,radius=.5)),
    ('Block',lambda:bpy.ops.mesh.primitive_cube_add(size=1)),
    ('Cylinder',lambda:bpy.ops.mesh.primitive_cylinder_add(vertices=64,radius=.5,depth=1))]:
    make()
    ob=bpy.context.object
    shape[k]=ob.data
    if k=='Cylinder':ob.data.transform(Matrix.Rotation(math.pi/2,4,'Y'))
    bpy.data.objects.remove(ob,do_unlink=True)
wedge=shape['WedgePart']=bpy.data.meshes.new("Wedge")
wedge.from_pydata([(.5*x,.5*y,.5*z) for x in (-1,1) for y,z in [(-1,-1),(-1,1),(1,1)]],[],
                  [(0,1,2),(5,4,3),(0,3,4,1),(1,4,5,2),(2,5,3,0)])
transform=Matrix(((1,0,0,0),(0,0,-1,0),(0,1,0,0),(0,0,0,1)))
meshes={}
for name,kind,cf,sz,col,material,alpha,motion,caption in json.load(open('build/parts.json')):
    key=(kind,*col,material,alpha)
    if key not in meshes:
        mesh=meshes[key]=shape[kind].copy()
        mat=bpy.data.materials.new(name)
        mat.use_nodes=True
        bs=mat.node_tree.nodes.get('Principled BSDF')
        color=[pow(v,2.2) for v in col]+[1]
        bs.inputs['Base Color'].default_value=color
        bs.inputs['Alpha'].default_value=1-alpha
        if material=='Neon':
            bs.inputs['Emission Color'].default_value=color
            bs.inputs['Emission Strength'].default_value=1.35
        mesh.materials.append(mat)
    obj=bpy.data.objects.new(name,meshes[key])
    sc.collection.objects.link(obj)
    m=Matrix([cf[x:x+3] for x in [3,6,9]]).to_4x4()
    m.translation=Vector(cf[:3])
    obj['motion']=motion
    obj.matrix_world=transform@m@Matrix.Diagonal(Vector(sz+[1]))
    if caption:
        data=bpy.data.curves.new(caption,'FONT')
        data.body=caption
        data.align_x=data.align_y='CENTER'
        data.size=min(sz[1]*.97,sz[0]/(.79*len(caption)))
        data.extrude=.01
        tag=bpy.data.objects.new("Sign • "+caption,data)
        sc.collection.objects.link(tag)
        tag.matrix_world=transform@m@Matrix.Translation((0,0,sz[2]*.5+.03))
        label=bpy.data.materials.new('Ink • '+caption)
        label.use_nodes=True
        bs=label.node_tree.nodes.get('Principled BSDF')
        ink={'SHOP':(.32,1,.05,1),'SELL':(1,.08,.04,1),'FUSE':(.05,.93,1,1)}.get(caption,(1,.88,.57,1))
        bs.inputs['Base Color'].default_value=ink
        bs.inputs['Emission Color'].default_value=ink
        bs.inputs['Emission Strength'].default_value=.65
        data.materials.append(label)
# Render the same quantized vertex colors as the runtime path. Output is a
# geometry reconstruction, not a capture of Roblox lighting or skinning.
def read_skin(species):
    import struct, io
    file=io.BytesIO(open(f'assets/{species.lower()}/{species}.bfx','rb').read())
    def read(fmt):
        fmt='<'+fmt
        return struct.unpack(fmt,file.read(struct.calcsize(fmt)))
    magic,nv,nt,nb,na,x,y,z=read('4sHHBBhhh')
    assert magic==b'BFX2'
    for i in range(nb):
        file.read(read('B')[0]+7)
    vertices=[]
    colors=[]
    faces=[]
    smooth=[]
    for i in range(nv):
        a,b,c,red,green,blue,*_=read('hhhBBBBBB')
        vertices.append(Vector((x+a,-z-c,y+b))/4096)
        colors.append([(chan/255)**2.2 for chan in (red,green,blue)]+[1])
    for i in range(nt):
        a,b,c,s=read('HHHB')
        if (vertices[b-1]-vertices[a-1]).cross(vertices[c-1]-vertices[a-1]).length>1e-8:
            faces.append((a-1,b-1,c-1))
            smooth.append(s)
    mesh=bpy.data.meshes.new(f"BFX2 • {species}")
    mesh.from_pydata(vertices,[],faces)
    mesh.update()
    col=mesh.color_attributes.new(name="Coat",type='FLOAT_COLOR',domain='POINT')
    for i,c in enumerate(colors):col.data[i].color=c
    for i,poly in enumerate(mesh.polygons):poly.use_smooth=smooth[i]
    mat=bpy.data.materials.new(f'{species} • native colors')
    mat.use_nodes=True
    attr=mat.node_tree.nodes.new('ShaderNodeAttribute')
    attr.attribute_name='Coat'
    mat.node_tree.links.new(attr.outputs[0],mat.node_tree.nodes['Principled BSDF'].inputs['Base Color'])
    mesh.materials.append(mat)
    return mesh
fox=read_skin('Bushfox')
frog=read_skin('Sporeling')
golem=read_skin('Golem')
for name,loc,heading,size in [('Heartwood',(35,126,1.2),-.43,1.18),('FrogPool',(11,111,1.2),-.46,1.18),('Guide',(8,-12,1.2),-.84,1.04),('Burrow',(-24,131,1.2),.42,1.18)]:
    o=bpy.data.objects.new(name,golem if name=='Heartwood' else frog if name=='FrogPool' else fox)
    sc.collection.objects.link(o)
    o.location=loc
    o.rotation_euler[2]=math.pi+heading
    o.scale=(size,)*3

# The forest lamp in World.luau is offset to the front of the Heartwood dais.
bpy.ops.object.light_add(type="POINT",location=(32,120.5,7.75))
lantern=bpy.context.object
lantern.data.energy=2650
lantern.data.shadow_soft_size=2.5
lantern.data.color=(1,.87,.67)
bpy.ops.object.camera_add()
cam=sc.camera=bpy.context.object
cam.data.type="ORTHO"
cam.data.clip_end=1600
def render(title,target,offset,scale):
    if title not in os.getenv("MAPS","Entrance Deck Facility").split():return
    # Match the warm pool of light at the mouth of the den.
    if title=="Pond":
        bpy.ops.object.light_add(type="POINT",location=(14,105,8))
        key=bpy.context.object
        key.data.energy=2700
        key.data.shadow_soft_size=2.2
        key.data.color=(1,.87,.67)
    for o in sc.objects:
        o.hide_render = title in ('Facility','Forest') and o.get('motion')=='Roof'
    cam.location=Vector(target)+Vector(offset)
    cam.rotation_euler=(-Vector(offset)).to_track_quat('-Z','Y').to_euler()
    cam.data.ortho_scale=scale
    sc.render.filepath=os.path.abspath(os.getenv('MAP_OUT','docs')+'/'+title+'.png')
    bpy.ops.render.render(write_still=True)
    if title=='Pond':bpy.data.objects.remove(key,do_unlink=True)
render("Facility",(0,389,14),(740,-325,650),965)
render("Deck",(0,7,7),(48,-187,193),284)
render("Forest",(0,145,3),(4,-28,130),167)
cam.data.type="PERSP"
cam.data.lens=25
render("Entrance",(0,89,22),(0,-89,-7),170)
render("Court",(0,89,20),(6,-123,15),160)
cam.data.lens=28
render("Paddocks",(56,-5,2),(-29,-26,25),70)
render("Wildwood",(2,156,10),(9,-35,0),62)
for j,place in enumerate(["Wood","Crystal","Jungle","Ice","Lava","Sky","Void"]):
    render(place,(0,145+112*j,11),(-3,-34,-4),64)
cam.data.lens=40
render("Market",(27,-6.5,4.2),(-59,-24,19),60)
render("Fuse",(27,-18,5.4),(-32,-13,8),32)
render("Gym",(-25,-13,4.2),(59,-23,18),54)
render("Grove",(35,126,3.8),(-4,-13,2.1),10)
render("Pond",(11,111,3.3),(-1,-12,2.65),10)
if os.getenv("SAVE_WORLD"):
    for obj in sc.objects:obj.hide_render=False
    cam.data.lens=25
    cam.location=Vector((0,0,15))
    cam.rotation_euler=Vector((0,89,7)).to_track_quat('-Z','Y').to_euler()
    bpy.context.preferences.filepaths.save_version=0
    sc.render.filepath="//ARK07.png"
    bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(os.getenv("SAVE_WORLD")),compress=True)
