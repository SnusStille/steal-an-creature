"""Portable armature interchange and compact local Roblox payload. No keys required."""
def pick(ob):
    select(ob)
    rig.select_set(True)
def fbx(path,anim=False):
    bpy.ops.export_scene.fbx(filepath=str(path),use_selection=True,
        global_scale=1, apply_unit_scale=True,apply_scale_options='FBX_SCALE_UNITS',
        object_types={'ARMATURE'} if anim else {'ARMATURE','MESH'},
        axis_forward='-Z',axis_up='Y',use_mesh_modifiers=True,
        use_triangles=True,colors_type='NONE',add_leaf_bones=False,armature_nodetype='NULL',
        bake_anim=anim,bake_anim_use_all_actions=False,bake_anim_use_nla_strips=False,
        bake_anim_step=1.0,bake_anim_simplify_factor=0.0,path_mode='RELATIVE')
def glb(path):
    bpy.ops.export_scene.gltf(filepath=str(path),export_format='GLB',use_selection=True,
        export_yup=True,export_skins=True,export_animations=True,export_animation_mode='ACTIONS',
        export_rest_position_armature=True,export_vertex_color='NONE',export_frame_range=False,
        export_image_format='AUTO')
choose('Idle')
for ob in (ground,cam,*[o for o in sc.objects if o.type=='LIGHT']):ob.hide_set(True)
select(fox)
for screen in bpy.data.screens:
    for area in screen.areas:
        if area.type=='VIEW_3D':
            sv=area.spaces.active
            sv.overlay.show_overlays=False
            sv.shading.type='SOLID'
            sv.shading.color_type='TEXTURE'
            sv.region_3d.view_distance=9
            sv.region_3d.view_location=(0,.38,1.98)
            sv.region_3d.view_rotation=cam.rotation_euler.to_quaternion()
for img in bpy.data.images:
    if img.packed_file:img.filepath='//'+Path(img.filepath).name
sc.render.resolution_x=sc.render.resolution_y=1400
sc.cycles.samples=48
sc.render.filepath='//previews/hero.png'
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(OUT/(NAME+'.blend')),compress=True)
pick(fox)
glb(OUT/(NAME+'.glb'))
choose('Idle')
arm.pose_position='REST'
fbx(OUT/(NAME+'.fbx'))
arm.pose_position='POSE'
for key in actions:
    choose(key)
    select(rig)
    fbx(OUT/'clips'/(key+'.fbx'),True)
choose('Idle')
# Simplify the smallest foliage and narrow stacks of rings most aggressively.
arm.pose_position='REST'
lod=fox.copy()
lod.data=mesh.copy()
sc.collection.objects.link(lod)
lod.name=CODE+"_Travel"
select(lod)
lod.modifiers.clear()
hold=lod.vertex_groups.new(name="Preserve")
for tag,start,end in components:
    if tag in ('Leaflight','Glint','Truffle','Smile','Closed lid','Hood','Mask','Lash'):
        hold.add(list(range(start,end)),1,'REPLACE')
dec=lod.modifiers.new('Travel','DECIMATE')
dec.ratio=.52 if CODE=="Bushfox" else min(.82,8200/sum(len(f)-2 for f in faces))
dec.vertex_group=hold.name
dec.vertex_group_factor=18
dec.invert_vertex_group=True
dec.use_collapse_triangulate=True
bpy.ops.object.modifier_apply(modifier=dec.name)
lod.vertex_groups.remove(lod.vertex_groups['Preserve'])
lod.modifiers.new(RIG_NAME,'ARMATURE').object=rig
pick(lod)
fbx(OUT/(NAME+'_Roblox.fbx'))
arm.pose_position='POSE'
# Packed little endian records. Convert Blender right-handed Z-up to Roblox -Z forward.
basis=Matrix(((-1,0,0),(0,0,1),(0,1,0)))
def game(p):return basis@V(p)
def runtime(obj,path):
    mesh=obj.data
    mesh.calc_loop_triangles()
    ids=list(joints)
    limits=np.array([game(v.co)[:] for v in mesh.vertices])
    center=V((limits.min(axis=0)+limits.max(axis=0))*.5)
    buf=bytearray(b'BFX2')
    def put(fmt,*v):buf.extend(struct.pack('<'+fmt,*v))
    def label(s):
        data=s.encode()
        put('B',len(data))
        buf.extend(data)
    def xyz(v):put('hhh',*(round(x*4096) for x in v))
    put('HHBB',len(mesh.vertices),len(mesh.loop_triangles),len(joints),len(clips))
    xyz(center)
    for name,p in joints.items():
        label(name)
        put('B',ids.index(parents[name])+1 if parents[name] else 0)
        xyz(game(p)-center)
    tint=mesh.color_attributes['Coat']
    for v in mesh.vertices:
        xyz(game(v.co)-center)
        put('BBB',*(int(round(min(1,max(0,c))**(1/2.2)*255)) for c in tint.data[v.index].color[:3]))
        influences=sorted([(slot.weight,ids.index(obj.vertex_groups[slot.group].name)+1)
                           for slot in v.groups if slot.weight>1e-5],reverse=True)[:2]
        assert influences
        first= influences[0]
        second=influences[1] if len(influences)>1 else (0,0)
        put('BBB',first[1],second[1],round(first[0]*255/(first[0]+second[0])))
    for tri in mesh.loop_triangles:put('HHHB',*(v+1 for v in tri.vertices),int(mesh.polygons[tri.polygon_index].use_smooth))
    for key,count in clips.items():
        label(key)
        put('B',count//2+1)
        for f in range(0,count+1,2):
            transforms=motion(key,f/count)
            for name in ids:
                offset,quat=transforms[name]
                xyz(game(offset))
                q=(basis@quat.to_matrix()@basis.transposed()).to_quaternion()
                put('hhhh',*(round(x*32767) for x in (q.x,q.y,q.z,q.w)))
    path.write_bytes(buf)
    print("EXPORT",obj.name,len(mesh.vertices),len(mesh.loop_triangles),len(buf))
runtime(lod,OUT/(CODE+'.bfx'))
bpy.data.objects.remove(lod,do_unlink=True)
choose('Idle')
sc.render.resolution_x=sc.render.resolution_y=res
sc.cycles.samples=int(os.getenv("SAMPLES",4))
