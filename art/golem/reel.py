"""Render a continuous inspection of the exported rig without translating the root."""
import bpy, math
from mathutils import Vector
from pathlib import Path
out=Path(__file__).resolve().parents[2]/'build/golem-reel'
out.mkdir(parents=True,exist_ok=True)
sc=bpy.context.scene
rig=bpy.data.objects['Heartwood']
cam=sc.camera
sc.render.resolution_x=sc.render.resolution_y=480
sc.render.resolution_percentage=100
sc.cycles.samples=4
sc.cycles.max_bounces=2
sc.render.image_settings.file_format='PNG'
cam.data.ortho_scale=6.45
frames=[]
for key,cycles in [('Idle',1),('Walk',2),('Run',2),('Bloom',1),('Excited',1)]:
    action=bpy.data.actions[key]
    start=66 if key=='Idle' else 0
    frames.extend([(action,i+1) for i in range(start,int(action.frame_range[1])-1,2)]*cycles)
for j,(act,i) in enumerate(frames):
    rig.animation_data.action=act
    sc.frame_set(i)
    p=j/(len(frames)-1)
    angle=.58+.79*math.sin(math.tau*p)
    center=Vector((0,-.08,2.38))
    cam.location=center+Vector((-12*math.sin(angle),-12*math.cos(angle),1.85+math.sin(2*angle)*.42))
    cam.rotation_euler=(center-cam.location).to_track_quat('-Z','Y').to_euler()
    sc.render.filepath=str(out/f'{j:04d}.png')
    bpy.ops.render.render(write_still=True)
print('Rendered',len(frames),'frames')
