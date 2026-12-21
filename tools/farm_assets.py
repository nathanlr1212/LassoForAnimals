"""Pipeline da fase 2. As peças de prévia ficam no servidor, sem IDs externos."""
import json
from pathlib import Path
import bpy
from mathutils import Matrix
from animal_generator import ANIMALS
from animal_rig import CLIPS, animate, check_import, export_clips, rig_animal

BASIS = Matrix(((1, 0, 0), (0, 0, 1), (0, -1, 0)))


def numbers(values):
    return ', '.join(f'{v:.7g}' if abs(v) > 1e-7 else '0' for v in values)


def write_recipe(figure, category, destination):
    out = ['-- Gerado pelo Blender para montagem local. Frente +Z, chão Y=0.',
           'return {', f'\tCategory = "{category}",', '\tJoints = {']
    for key, (parent, pos) in figure.bones.items():
        xyz = (pos[0], pos[2], -pos[1])
        out.append(f'\t\t{{"{key}", "{parent or ""}", Vector3.new({numbers(xyz)})}},')
    out.append('\t},')
    out.append('\tParts = {')
    for bone, color, size, matrix, cylinder in figure.pieces:
        r = BASIS @ matrix.to_3x3() @ BASIS.transposed()
        dims = (size[0], size[2], size[1])
        if cylinder:
            # Os cilindros do Studio têm comprimento no eixo X, os do Blender no eixo Z.
            r = r @ Matrix.Rotation(1.5707963267948966, 3, 'Z')
            dims = (size[2], size[0], size[1])
        nums = [*dims, *(BASIS @ matrix.translation), *[v for row in r for v in row]]
        shape = 'true' if cylinder else 'false'
        out.append(f'\t\t{{"{bone}", "{color}", {shape}, {numbers(nums)}}},')
    out.extend(['\t},', '}', ''])
    destination.mkdir(parents=True, exist_ok=True)
    (destination / (figure.name + '.luau')).write_text('\n'.join(out), encoding='utf-8')


def build_one(root, module_dir, name, category, create, bounds, preview):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.preferences.filepaths.save_version = 0
    scene = bpy.context.scene
    scene.render.fps = 24
    if category == 'animals':
        scene.view_settings.view_transform = 'Standard'
    scene.unit_settings.system = 'NONE'
    for kind in ('blender', 'exports', 'previews'):
        (root / kind / category).mkdir(parents=True, exist_ok=True)
    folder = root / 'exports' / category
    blend = root / 'blender' / category / (name + '.blend')
    png = root / 'previews' / category / (name + '.png')
    figure = create()
    mesh = figure.finish()
    bpy.context.view_layer.update()
    lo, hi = bounds([mesh])
    assert abs(lo.z) < .001, (name, lo.z)
    mesh.data.calc_loop_triangles()
    triangles = len(mesh.data.loop_triangles)
    mats = [m.name for m in mesh.data.materials]
    clips = {}
    if category == 'animals':
        assert 200 <= triangles <= 1500, (name, triangles)
        arm = rig_animal(figure, mesh)
        actions = animate(arm, hi.z/3)
        clips = export_clips(arm, mesh, actions, folder)
        primary = clips['Idle']
    else:
        primary = folder / (name + '.glb')
        bpy.ops.export_scene.gltf(filepath=str(primary), export_format='GLB', use_selection=True,
                                  export_animations=False, export_yup=True, export_vertex_color='ACTIVE')
    bpy.ops.wm.save_as_mainfile(filepath=str(blend))
    preview(png, lo, hi)
    if clips:
        check_import(clips, figure.bones, hi-lo)
    else:
        bpy.ops.wm.read_factory_settings(use_empty=True)
        bpy.ops.import_scene.gltf(filepath=str(primary))
        restored = [obj for obj in bpy.context.scene.objects if obj.type == 'MESH']
        low, high = bounds(restored)
        assert (lo-low).length < .002 and (hi-high).length < .002
        assert any(obj.data.color_attributes for obj in restored)
    write_recipe(figure, category, module_dir)
    print('VALIDADO', name, triangles, 'triângulos')
    return {
        'name': name, 'category': category, 'version': 2 if category == 'animals' else 1, 'blenderVersion': bpy.app.version_string,
        'blend': blend.relative_to(root).as_posix(), 'export': primary.relative_to(root).as_posix(),
        'preview': png.relative_to(root).as_posix(), 'studsPerUnit': 1,
        'sizeXYZStuds': [round(n, 5) for n in (hi.x-lo.x, hi.z-lo.z, hi.y-lo.y)],
        'triangles': triangles, 'materials': mats, 'colors': 'Palette', 'bones': list(figure.bones) if clips else [],
        'animations': [{'name': key, 'export': path.relative_to(root).as_posix(),
                        'fps': 24, 'frames': CLIPS[key]} for key, path in clips.items()],
        'importStatus': 'local_parts_only', 'blenderRoundTrip': True,
    }


def generate_farm(root: Path, module_dir: Path, only, bounds, preview):
    catalog = {key: ('animals', create) for key, create in ANIMALS.items()}
    if not only or only not in catalog:
        from lasso_generator import lasso, dummy, CORDS, TARGETS
        from functools import partial
        catalog.update({'OldRope': ('lassos', lasso), 'WoodDummy': ('training', dummy)})
        if only:
            if only in CORDS:
                catalog[only] = ('lassos',partial(lasso,only))
            elif only in TARGETS:
                catalog[only] = ('training',partial(dummy,only))
    manifest = root / 'manifest.json'
    data = json.loads(manifest.read_text(encoding='utf-8')) if manifest.is_file() else {'assets': []}
    records = {item['name']: item for item in data['assets']}
    for name in ([only] if only else catalog):
        category, create = catalog[name]
        records[name] = build_one(root, module_dir, name, category, create, bounds, preview)
        data['assets'] = list(records.values())
        manifest.write_text(json.dumps(data, indent=2, ensure_ascii=False) + '\n', encoding='utf-8')
