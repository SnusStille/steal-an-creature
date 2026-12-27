import bpy
from mathutils import Vector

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
