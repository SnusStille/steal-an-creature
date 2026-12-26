"""Small review reel. Run with blender -b assets/sporeling/SporelingFrog.blend -P ..."""
import bpy,math,os
from pathlib import Path
from mathutils import Vector
sc=bpy.context.scene
rig=bpy.data.objects['Dew']
cam=sc.camera
base=Path(__file__).resolve().parents[2]/'build/frogreel'
base.mkdir(exist_ok=True,parents=True)
sc.render.resolution_x=544
sc.render.resolution_y=484
sc.render.resolution_percentage=100
sc.cycles.samples=4
sc.cycles.max_bounces=2
sc.render.image_settings.file_format='PNG'
cam.data.ortho_scale=6.44
frames=[]
for name,cycles in [('Idle',1),('Walk',1),('Run',2),('Excited',1),('Shell',1),('Evolve',1)]:
    act=bpy.data.actions[name]
    for _ in range(cycles):
        for i in range(1,int(act.frame_range[1]),2):frames.append((act,i))
for j,(act,i) in enumerate(frames):
    rig.animation_data.action=act
    sc.frame_set(i)
    p=j/(len(frames)-1)
    angle=.58+math.tau*(p-math.sin(math.tau*p)/math.tau)
    center=Vector((0,0,1.98))
    cam.location=center+Vector((-12*math.sin(angle),-12*math.cos(angle),1.81+math.sin(2*angle)*.83))
    cam.rotation_euler=(center-cam.location).to_track_quat('-Z','Y').to_euler()
    sc.render.filepath=str(base/f'{j:04d}.png')
    bpy.ops.render.render(write_still=True)
