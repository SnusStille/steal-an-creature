"""Re-open the actual deliveries in fresh Blender scenes."""
import bpy, os
from pathlib import Path
code=os.environ["SPECIES"]
name={"Griffin":"FloraGriffin","Antler":"AncientAntler","Stalker":"EmeraldStalker"}[code]
out=Path(__file__).resolve().parents[2]/'assets'/code.lower()
def inspect_mesh():
    ob=next(o for o in bpy.context.scene.objects if o.type=='MESH' and o.vertex_groups)
    bones=next(o.data.bones for o in bpy.context.scene.objects if o.type=='ARMATURE')
    assert len(bones)==(29 if code=="Griffin" else 25) and len(ob.data.uv_layers)>0
    assert all(v.groups and abs(sum(g.weight for g in v.groups)-1)<.01 for v in ob.data.vertices)
    assert all(len(v.groups)<=4 for v in ob.data.vertices)
    assert ob.data.materials and len(ob.data.materials)==1
    print('CHECK',ob.name,sum(len(p.vertices)-2 for p in ob.data.polygons),'triangles',len(bones),'joints',len(bpy.data.actions),'actions')
bpy.ops.wm.open_mainfile(filepath=str(out/(name+'.blend')))
inspect_mesh()
assert len(bpy.data.actions)==10 and len([i for i in bpy.data.images if i.packed_file])>=2
for path in sorted(out.glob('*.fbx'))+[out/(name+'.glb')]:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    if path.suffix=='.glb':
        bpy.ops.import_scene.gltf(filepath=str(path))
        assert len(bpy.data.actions)==10
    else:bpy.ops.import_scene.fbx(filepath=str(path))
    inspect_mesh()
    assert any(n.type=='TEX_IMAGE' and n.image and n.image.size[0]==2048 and n.image.size[1]==2048 for m in bpy.data.materials if m.use_nodes for n in m.node_tree.nodes)
assert len(list((out/'clips').glob('*.fbx')))==10
for path in sorted((out/'clips').glob('*.fbx')):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.fbx(filepath=str(path))
    a=bpy.data.actions[0]
    assert len(a.fcurves)>50 and a.frame_range[1]>a.frame_range[0]
    assert any(max(p.co.y for p in c.keyframe_points)-min(p.co.y for p in c.keyframe_points)>.01 for c in a.fcurves)
    print("CHECK",path.stem,len(a.fcurves),"curves",a.frame_range[:])
