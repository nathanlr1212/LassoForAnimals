"""Renderiza os 15 FBXs reimportados, com as três ações na mesma escala."""
from pathlib import Path
import bpy
from mathutils import Vector

if not bpy.app.background:
    raise RuntimeError("Abrir em sessão Blender isolada com -b.")

root = Path(__file__).resolve().parents[1] / 'assets'
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.render.fps = 24
scene.view_settings.view_transform = 'Standard'

for row, (clip, frame) in enumerate((('Idle', 13), ('Walk', 7), ('Capture', 13))):
    for name, x in zip(('Chicken', 'Pig', 'Sheep', 'Cow', 'Horse'), (-9, -5.8, -1.8, 3, 8.5)):
        fbx = root / 'exports' / 'animals' / (name + '_' + clip + '.fbx')
        before = set(scene.objects)
        bpy.ops.import_scene.fbx(filepath=str(fbx), use_anim=True, anim_offset=1)
        objects = set(scene.objects) - before
        mesh, = [o for o in objects if o.type == 'MESH']
        mat = mesh.data.materials[0]
        shader = next(n for n in mat.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
        vertex = mat.node_tree.nodes.new('ShaderNodeVertexColor')
        vertex.layer_name = mesh.data.color_attributes[0].name
        mat.node_tree.links.new(vertex.outputs['Color'], shader.inputs['Base Color'])
        # Fixar a pose que o importador calculou antes de montar a linha de inspeção.
        scene.frame_set(frame)
        deps = bpy.context.evaluated_depsgraph_get()
        posed = mesh.evaluated_get(deps)
        snapshot = bpy.data.objects.new(name + '_' + clip, bpy.data.meshes.new_from_object(posed))
        snapshot.matrix_world = posed.matrix_world
        scene.collection.objects.link(snapshot)
        for obj in objects:
            bpy.data.objects.remove(obj, do_unlink=True)
        snapshot.rotation_euler.z += .65
        snapshot.location += Vector((x, 0, (1-row)*6.6))

bpy.ops.object.camera_add(location=(0, -39, 10))
camera = bpy.context.object
camera.rotation_euler = (Vector((0, 0, 2.6)) - camera.location).to_track_quat('-Z', 'Y').to_euler()
camera.data.type = 'ORTHO'
camera.data.ortho_scale = 25
scene.camera = camera
scene.world = bpy.data.worlds.new('Sky')
scene.world.use_nodes = True
sky = next(n for n in scene.world.node_tree.nodes if n.type == 'BACKGROUND')
sky.inputs['Color'].default_value = (.48, .66, .91, 1)
bpy.ops.object.light_add(type='SUN')
bpy.context.object.rotation_euler = (.8, -.48, -.45)
bpy.context.object.data.energy = 3.25
scene.render.engine = 'CYCLES'
scene.cycles.samples = 5
scene.render.resolution_x = 1200
scene.render.resolution_y = 960
scene.render.resolution_percentage = 100
scene.render.image_settings.file_format = 'PNG'
scene.render.filepath = str(root / 'previews' / 'animals' / 'Poses.png')
bpy.ops.render.render(write_still=True)
