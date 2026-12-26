"""Offline geometry review. Reads the serialized place dump. No creature models."""
import bpy, json, os, math
from mathutils import Vector, Matrix
bpy.ops.wm.read_factory_settings(use_empty=True)
sc=bpy.context.scene
sc.render.engine='CYCLES'
sc.cycles.samples=10
sc.cycles.use_denoising=False
sc.view_settings.view_transform="AgX"
sc.view_settings.look="AgX - Medium High Contrast"
sc.render.resolution_percentage=100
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
for name,kind,cf,sz,col,material in json.load(open('build/parts.json')):
    key=(kind,*col,material)
    if key not in meshes:
        mesh=meshes[key]=shape[kind].copy()
        mat=bpy.data.materials.new(name)
        mat.use_nodes=True
        bs=mat.node_tree.nodes.get('Principled BSDF')
        color=[pow(v,2.2) for v in col]+[1]
        bs.inputs['Base Color'].default_value=color
        if material=='Neon':
            bs.inputs['Emission Color'].default_value=color
            bs.inputs['Emission Strength'].default_value=1.35
        mesh.materials.append(mat)
    obj=bpy.data.objects.new(name,meshes[key])
    sc.collection.objects.link(obj)
    m=Matrix([cf[x:x+3] for x in [3,6,9]]).to_4x4()
    m.translation=Vector(cf[:3])
    obj.matrix_world=transform@m@Matrix.Diagonal(Vector(sz+[1]))
bpy.ops.object.camera_add()
cam=sc.camera=bpy.context.object
cam.data.type="ORTHO"
cam.data.clip_end=1600
def render(title,target,offset,scale):
    cam.location=Vector(target)+Vector(offset)
    cam.rotation_euler=(-Vector(offset)).to_track_quat('-Z','Y').to_euler()
    cam.data.ortho_scale=scale
    sc.render.filepath=os.path.abspath('docs/'+title+'.png')
    bpy.ops.render.render(write_still=True)
render("Archipelago",(0,77,2),(0,-390,480),396)
render("Forest",(0,142,11),(34,-139,122),154)
