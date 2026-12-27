def linear(v):return (max(0,min(1,v/255))**2.2)
mesh=bpy.data.meshes.new(NAME)
mesh.from_pydata(verts,[],faces)
mesh.update()
fox=bpy.data.objects.new(NAME,mesh)
sc.collection.objects.link(fox)
for i,f in enumerate(mesh.polygons):f.use_smooth=uv[i][2]
vcol=mesh.color_attributes.new(name="Coat",type='FLOAT_COLOR',domain='POINT')
for co,col in zip(vcol.data,cols):co.color=(*map(linear,col),1)
mat=bpy.data.materials.new(RIG_NAME+' | surface')
mat.use_nodes=True
mesh.materials.append(mat)
nodes=mat.node_tree.nodes; link=mat.node_tree.links.new
shader=nodes.get('Principled BSDF')
shader.inputs['Roughness'].default_value=.73
shader.inputs['Specular IOR Level'].default_value=.19
attr=nodes.new('ShaderNodeAttribute');attr.attribute_name='Coat'
attr.location=(-450,300)
link(attr.outputs[0],shader.inputs['Base Color'])
def select(ob):
    bpy.ops.object.select_all(action='DESELECT')
    bpy.context.view_layer.objects.active=ob
    ob.select_set(True)
select(fox)
print(NAME,len(verts),'vertices',len(components),'sweeps',sum(len(f)-2 for f in faces),'triangles')
if os.getenv('BAKE'):exec((LIB/'bake.py').read_text())
if CODE in ("Sporeling","Golem","Griffin","Antler","Stalker"):
    emission=nodes.new("ShaderNodeAttribute")
    glow=mesh.color_attributes.new(name="Lumen",type="FLOAT_COLOR",domain="POINT")
    for v in glow.data:v.color=(0,0,0,1)
    for tag,start,end in components:
        if tag in ("Lamella","Phosphor","Rune","Glint"):
            for j in range(start,end):glow.data[j].color=(.01,.92,.79,1) if CODE=="Sporeling" else (.16,.64,.027,1) if CODE=="Golem" else (*map(linear,cols[j]),1)
    emission.attribute_name='Lumen'
    link(emission.outputs[0],shader.inputs['Emission Color'])
    shader.inputs['Emission Strength'].default_value=1.55
if os.getenv('RIG'):exec((Path(__file__).parent/'rig.py').read_text())
def aim(o,p):o.rotation_euler=(V(p)-o.location).to_track_quat('-Z','Y').to_euler()
sc.render.engine='CYCLES'
sc.cycles.samples=int(os.getenv("SAMPLES",4))
sc.cycles.use_denoising=False
sc.cycles.max_bounces=3
sc.cycles.diffuse_bounces=2
sc.view_settings.view_transform="AgX"
sc.view_settings.look="AgX - Medium High Contrast"
world=sc.world=bpy.data.worlds.new("Cloud")
world.use_nodes=True
world.node_tree.nodes["Background"].inputs[0].default_value=(.82,.9,1,1)
world.node_tree.nodes["Background"].inputs[1].default_value=.76
def light(pos,rgb,power,size):
    bpy.ops.object.light_add(type='AREA',location=pos)
    o=bpy.context.object
    o.data.shape='DISK'
    o.data.size=size
    o.data.energy=power
    o.data.color=rgb
    aim(o,(0,0,1.9))
light((-4,-5,7.1),(1,.88,.72),540,4.8)
light((3,4,6),(.98,1,.75),690,3.8)
light((3,-4,4),(.77,.85,1),182,3.5)
bpy.ops.mesh.primitive_plane_add(size=200,location=(0,0,.005))
ground=bpy.context.object
ground.name="Seamless • render only"
ma=bpy.data.materials.new("Plaster")
ma.diffuse_color=(.36,.41,.42,1)
ground.data.materials.append(ma)
bpy.ops.object.camera_add()
cam=sc.camera=bpy.context.object
cam.data.type='ORTHO'
cam.data.clip_end=500
sc.render.resolution_percentage=100
views={'hero':((-6.9,-10,1.67),(0,.409,2.08),5.77),'front':((0,-10,.6),(0,0,2.12),4.86),
       'side':((-10,0,1.26),(0,.883,2.06),6.84),'back':((0,10,1.39),(0,.64,2),5.14),
       'face':((-2.5,-10,.53),(0,-1.03,2.96),2.93)}
if CODE=='Sporeling':
    views={'hero':((-6.3,-10,.6),(0,0,1.77),5.47),'front':((0,-10,1.37),(0,0,1.79),5.39),
      'side':((-10,0,1.5),(0,-.10,1.74),5.92),'back':((0,10,1.6),(0,0,1.66),5.16),
      'face':((-2.5,-10,.4),(0,-.94,1.94),3.94)}
if CODE=='Golem':
    views={'hero':((-5,-10,1.78),(0,0,2.31),5.58),'front':((0,-10,.66),(0,0,2.31),5.27),
      'side':((-10,0,.71),(0,-.1,2.3),5.3),'back':((0,10,1.71),(0,0,2.31),5.28),
      'face':((-2.5,-10,.6),(0,-.4,3.44),2.96)}
if CODE in ('Griffin','Antler','Stalker'):
    # Fit the rack and spread pinions separately in each projection.
    for key,delta in dict(hero=(-7,-10,1.8),side=(-10,0,1.1),front=(0,-10,.62),back=(0,10,1.46)).items():
        rot=V(delta).to_track_quat('Z','Y')
        coords=np.array(verts)@np.array(rot.to_matrix())
        low,high=coords.min(0),coords.max(0)
        views[key]=(delta,rot@V((low+high)*.5),float(max((high-low)[:2]))*1.14)
    views['face']=((-4,-10,.64),(0,faceY,N),2.63)
def view(key):
    delta,p,width=views[key]
    cam.location=V(delta)+V(p)
    aim(cam,p)
    cam.data.ortho_scale=width
view('hero')
res=int(os.getenv('RES',612))
sc.render.resolution_x=sc.render.resolution_y=res
select(fox)
if os.getenv("EXPORT"):exec((LIB/'export.py').read_text())
for key in os.getenv('VIEWS','hero front side back').split():
    view(key)
    if os.getenv("RIG"):choose("Idle",91 if CODE=='Bushfox' and key=="hero" else 0)
    sc.render.filepath=str((OUT/'previews' if os.getenv("DELIVER") else TEMP)/(key+'.png'))
    bpy.ops.render.render(write_still=True)
if os.getenv("POSES"):
    for pose,frame in [('Walk',8),('Sleep',26),('Run',4),('Run',10),('Excited',8),('Idle',78),(globals().get('ABILITY','Fleet' if CODE=='Bushfox' else 'Bloom' if CODE=='Golem' else 'Shell'),24),('Hatch',10),('Evolve',34)]:
        choose(pose,frame)
        view('hero' if pose!='Run' else 'side')
        cam.data.ortho_scale=7.6
        sc.render.filepath=str(TEMP/(pose+str(frame)+'.png'))
        bpy.ops.render.render(write_still=True)
