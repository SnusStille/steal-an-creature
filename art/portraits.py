"""Six original Emerald Forest card renders. Each uses the same mesh as the game."""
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
def add(name,mesh):
    o=bpy.data.objects.new(name,mesh)
    collection.objects.link(o)
    return o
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
    code=("Sporeling","Bushfox","Golem","Griffin","Antler","Stalker")[i-1]
    ob=add(name,read_skin(code))
    ob.rotation_euler[2]=math.pi
    bpy.context.view_layer.update()
    rot=V((.47 if i<=3 else .68,1,-.18 if i<=3 else -.135)).to_track_quat('-Z','Y')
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
if os.getenv("SAVE_CARDS"):
    for i,group in enumerate(sc.collection.children):
        group.hide_render=group.hide_viewport=False
        for o in group.objects:o.location.x+=(i-2.5)*6.8
    cam.location=(0,-45,6)
    cam.rotation_euler=V((0,45,-6)).to_track_quat('-Z','Y').to_euler()
    cam.data.ortho_scale=42
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath('assets/portraits/Forest.blend'),compress=True)
