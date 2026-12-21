"""Folha de inspeção do modelo de cada espécie, agrupada por região e raridade."""
import sys
from pathlib import Path
import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
from wildlife import REGIONS
from generate_assets import bounds

if not bpy.app.background:
    raise RuntimeError('Use um processo em segundo plano com -b.')
root = Path(__file__).resolve().parents[1] / 'assets'
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.view_settings.view_transform = 'Standard'
groups = [['Chicken','Pig','Sheep','Cow','Horse']]
groups.extend([[f.__name__.title().replace('_','') for f in row] for row in REGIONS.values()])
for i, row in enumerate(groups):
    for j, name in enumerate(row):
        path = root/'exports'/'animals'/(name+'_Idle.fbx')
        before = set(scene.objects)
        bpy.ops.import_scene.fbx(filepath=str(path), use_anim=False)
        parts = set(scene.objects)-before
        mesh, = [o for o in parts if o.type=='MESH']
        material = mesh.data.materials[0]
        tree = material.node_tree
        shader = next(n for n in tree.nodes if n.type=='BSDF_PRINCIPLED')
        color = tree.nodes.new('ShaderNodeVertexColor')
        color.layer_name = mesh.data.color_attributes[0].name
        tree.links.new(color.outputs['Color'], shader.inputs['Base Color'])
        deps = bpy.context.evaluated_depsgraph_get()
        posed = mesh.evaluated_get(deps)
        snapshot = bpy.data.objects.new(name, bpy.data.meshes.new_from_object(posed))
        snapshot.matrix_world = posed.matrix_world
        scene.collection.objects.link(snapshot)
        for item in parts:
            bpy.data.objects.remove(item, do_unlink=True)
        snapshot.rotation_euler.z -= .705
        bpy.context.view_layer.update()
        low,high = bounds([snapshot])
        snapshot.scale *= 5.04/max(high-low)
        bpy.context.view_layer.update()
        low,high = bounds([snapshot])
        snapshot.location += Vector(((j-2)*6.4,0,(3.5-i)*6.15))-(low+high)/2
bpy.ops.object.camera_add(location=(0,-52,16))
cam=bpy.context.object
cam.rotation_euler=(-cam.location).to_track_quat('-Z','Y').to_euler()
cam.data.type='ORTHO'
cam.data.ortho_scale=47.4
scene.camera=cam
scene.world=bpy.data.worlds.new('Sky')
scene.world.use_nodes=True
sky=next(n for n in scene.world.node_tree.nodes if n.type=='BACKGROUND')
sky.inputs['Color'].default_value=(.49,.71,.93,1)
sky.inputs['Strength'].default_value=.84
bpy.ops.object.light_add(type='SUN')
bpy.context.object.rotation_euler=(.77,-.55,-.14)
bpy.context.object.data.energy=2.36
bpy.context.object.data.angle=.18
scene.render.engine='CYCLES'
scene.cycles.samples=4
scene.render.resolution_x,scene.render.resolution_y=1080,1620
scene.render.resolution_percentage=100
scene.render.image_settings.file_format='PNG'
scene.render.filepath=str(root/'previews'/'animals'/'Catalog.png')
bpy.ops.render.render(write_still=True)
print('Conferência',len(groups)*5,'espécies')
