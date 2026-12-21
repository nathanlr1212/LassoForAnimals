"""Variação de arte para aprovação. Não altera os modelos usados em produção."""
import json
from pathlib import Path
import sys
import bpy

sys.path.insert(0, str(Path(__file__).resolve().parent))
from animal_generator import cow, ranch_cow
from mathutils import Vector
from environment_generator import block
from farm_assets import build_one
from generate_assets import bounds, preview


def compare(root):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.view_settings.view_transform = 'Standard'
    for offset, create in [(-3.42, cow), (3.42, ranch_cow)]:
        model = create().finish()
        model.rotation_euler.z = .635
        model.location.x = offset-.28
        block('Grass', 'Leaf', (offset, 0, -.16), (6.36, 6.22, .32))
        block('Soil', 'Bark', (offset, 0, -.49), (6.34, 6.2, .34))
        for s in (-1, 1):
            block('Fence', 'Wood', (offset+s*2.47, 2.7, .8), (.33, .36, 1.6))
            block('Cap', 'Honey', (offset+s*2.47, 2.7, 1.65), (.37, .41, .15))
            for i in range(2):
                block('Grass', 'LeafLight', (offset+s*2.53+s*.21*i, -1.64+.1*i, .18),
                      (.115, .14, .5-.12*i), (0, s*(23 if i else -17), 0))
        for h in (.55, 1.14):
            block('Rail', 'Honey', (offset, 2.81, h), (5.15, .18, .24))
    bpy.ops.object.camera_add(location=(0, -29, 10.5))
    cam = bpy.context.object
    cam.rotation_euler = (Vector((0, 0, 1.68))-cam.location).to_track_quat('-Z', 'Y').to_euler()
    cam.data.type = 'ORTHO'
    cam.data.ortho_scale = 14.56
    scene.camera = cam
    scene.world = bpy.data.worlds.new('Sky')
    scene.world.use_nodes = True
    sky = next(n for n in scene.world.node_tree.nodes if n.type == 'BACKGROUND')
    sky.inputs['Color'].default_value = (.54, .79, 1, 1)
    sky.inputs['Strength'].default_value = .87
    bpy.ops.object.light_add(type='SUN')
    bpy.context.object.rotation_euler = (.78, -.53, -.12)
    bpy.context.object.data.energy = 2.4
    bpy.context.object.data.angle = .22
    scene.render.engine = 'CYCLES'
    scene.cycles.samples = 8
    scene.render.resolution_x, scene.render.resolution_y = 1152, 528
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = 'PNG'
    scene.render.filepath = str(root / 'Comparacao.png')
    bpy.ops.render.render(write_still=True)


if __name__ == '__main__':
    if not bpy.app.background:
        raise RuntimeError('Executar em um processo Blender separado com -b.')
    root = Path(__file__).resolve().parents[1] / 'assets' / 'studies' / 'Fazenda'
    def vivid_preview(path, lo, hi):
        bpy.context.scene.view_settings.view_transform = 'Standard'
        preview(path, lo, hi)

    info = build_one(root, root/'recipes', 'Cow', 'animals', ranch_cow, bounds, vivid_preview)
    info['importStatus'] = 'study'
    (root/'manifest.json').write_text(json.dumps({'assets': [info]}, indent=2) + '\n', encoding='utf-8')
    compare(root)
