"""Parametric UV unwrapping and coat/roughness baking. No external bitmaps."""
def pack():
    density={'Mask':(504,278),'Leaflight':(405,192),'Barrel':(409,305),'Brush':(440,306),
       'Hood':(228,106),'Pinna':(226,188),'Shoulder':(176,206),'Haunch':(192,225),
       'Concha':(167,142),'Muzzle':(233,136),'Bib':(212,156),'Ruff':(96,99),
       'Brush fringe':(97,108),'Glint':(26,27),'Toe':(60,55),'Lichen':(63,47)}
    dims=[density.get(tag,(max(61,len(grid[0])*10),max(67,len(grid)*14))) for tag,grid,kind in patches]
    for scale in np.arange(1.2,.39,-.02):
        x=y=h=0
        boxes={}
        for i in sorted(range(len(dims)),key=lambda i:-dims[i][1]):
            w,l=[int(q*scale) for q in dims[i]]
            if x+w+12>2048:y+=h;x=h=0
            boxes[i]=x+6,y+6,w,l
            x+=w+12
            h=max(h,l+12)
        if y+h<=2048:return boxes
    raise RuntimeError('Atlas overflow')
boxes=pack()
atlas=np.full((2048,2048,3),45,dtype=np.uint8)
rough=np.full((2048,2048),178,dtype=np.uint8)
for i,(tag,grid,kind) in enumerate(patches):
    a,b,w,h=boxes[i]
    size=(w,h)
    col=np.array(grid)
    ny,nx=col.shape[:2]
    u,v=np.meshgrid(np.linspace(0,1,w),np.linspace(0,1,h))
    def fbm(s,x=1):
        block=noise.normal(0,1,(max(2,int(h/s)),max(2,int(w*x/s)))).astype('float32')
        return np.asarray(Image.fromarray(block).resize(size,Image.Resampling.BICUBIC))
    # Glancing feathered strokes are softer at the roots, shorter around face.
    brush=fbm(18,3)*.016+fbm(6,3)*.018+fbm(3,2)*.012
    if kind=='coat':
        v=np.clip(v+brush*.135,0,1)
    ux=u*(nx-1); vy=v*(ny-1)
    ix=ux.astype(int).clip(0,nx-2);iy=vy.astype(int).clip(0,ny-2)
    lo=mix(col[iy,ix],col[iy,ix+1],(ux-ix)[...,None])
    hi=mix(col[iy+1,ix],col[iy+1,ix+1],(ux-ix)[...,None])
    base=mix(lo,hi,(vy-iy)[...,None])
    grain=brush+fbm(17)*.034
    if CODE=='Golem' and kind=='coat' and tag not in ('Basalt','Knuckle'):
        # Wavy vertical growth lines and intermittent splits in chipped wood.
        growth=u*(13+2*nx)+.45*np.sin(7*v+u*30)+.11*np.sin(17*v+u*24)
        groove=np.exp(-((growth%1-.5)/.058)**2)
        grain+=.038*np.cos(growth*6.283)-groove*.18*np.clip(.7+fbm(25),0,1)
    if kind=='moss':
        grain=fbm(8)*.077+fbm(3)*.075+fbm(1.45)*.046
    if kind=='leaf':
        # ridges along the two faces, alternating lateral veins
        rib=np.exp(-((u*4%2-1)/.068)**2)
        veins=np.exp(-((np.mod(v*5-abs(u*4%2-1)*1.13,1)-.5)/.089)**2)
        grain+=rib*.146+veins*.047
    if kind in ('ink','shine','eye'):grain*=0
    if tag=='Leaflight':
        grain+=np.where((v>.519)&(v<.732),.056*np.sin(u*315)+.029*np.sin(u*431),0)
    tiles=(base*(1+grain[...,None])).clip(0,255).astype('uint8')
    roughness={'coat':.81,'moss':.92,'leaf':.64,'ink':.41,'eye':.206,'shine':.19}[kind]
    atlas[b-5:b+h+5,a-5:a+w+5]=np.pad(tiles,((5,5),(5,5),(0,0)),mode='edge')
    rough[b-5:b+h+5,a-5:a+w+5]=np.pad(((roughness+.29*grain).clip(.05,.99)*255).astype('uint8'),5,mode='edge')
layer=mesh.uv_layers.new(name=CODE+'_Atlas')
for f,(idx,coords,_) in zip(mesh.polygons,uv):
    a,b,w,h=boxes[idx]
    for li,(u,v) in zip(f.loop_indices,coords):
        if len(coords)==3 and v in (0,1):
            # very small end-cap fans occupy the padded row along the strip
            v+=(-1 if v==0 else 1)*(1-cos(tau*u))*1.5/h
        layer.data[li].uv=((a+.5+(w-1)*u)/2048,1-(b+.5+(h-1)*v)/2048)
nodes.remove(attr)
for i,(name,bitmap) in enumerate([('Base Color',atlas),('Roughness',rough)]):
    path=OUT/(NAME+'_'+name.replace(' ','')+'.png')
    Image.fromarray(bitmap).save(path)
    node=nodes.new('ShaderNodeTexImage')
    node.image=bpy.data.images.load(str(path))
    if i:node.image.colorspace_settings.name='Non-Color'
    node.image.pack()
    node.location=(-360,340-i*358)
    link(node.outputs[0],shader.inputs[name])
nodes.active=next(n for n in nodes if n.type=='TEX_IMAGE' and n.image.colorspace_settings.name=='sRGB')
