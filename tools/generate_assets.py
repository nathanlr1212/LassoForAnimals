"""Executar em processo Blender separado. Exporta glTF e a montagem nativa para o Studio."""
import argparse
import json
from pathlib import Path
import sys

import bpy
from mathutils import Matrix, Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
import biome_generator
from environment_generator import COLORS, MODELS, block

COLORS.update(biome_generator.COLORS)
MODELS.update({key: (lambda f=fn: f(block)) for key, fn in biome_generator.MODELS.items()})

# De Blender (X,Y,Z) para Roblox (X,Z,-Y). Uma unidade de desenho por stud.
BASIS = Matrix(((1, 0, 0), (0, 0, 1), (0, -1, 0)))


def recipe(objects):
    lines = []
    for obj in objects:
        position, rotation, size = obj.matrix_world.decompose()
        r = BASIS @ rotation.to_matrix() @ BASIS.transposed()
        values = [size.x, size.z, size.y, *(BASIS @ position), *[n for row in r for n in row]]
        nums = ', '.join(f'{round(v, 6):g}' for v in values)
        lines.append(f'\t\t{{"{obj.name}", "{obj.active_material.name}", {nums}}},')
    return lines


def bounds(objects):
    points = [obj.matrix_world @ Vector(p) for obj in objects for p in obj.bound_box]
    lo = Vector(min(p[i] for p in points) for i in range(3))
    hi = Vector(max(p[i] for p in points) for i in range(3))
    return lo, hi


def preview(path, low, high):
    scene = bpy.context.scene
    center = (low + high) / 2
    distance = (high - low).length
    bpy.ops.object.camera_add(location=center + Vector((.72, -1.4, .72)) * distance)
    cam = bpy.context.object
    cam.rotation_euler = (center - cam.location).to_track_quat('-Z', 'Y').to_euler()
    cam.data.type = 'ORTHO'
    cam.data.ortho_scale = distance * 1.16
    scene.camera = cam
    scene.world = bpy.data.worlds.new('Sky')
    scene.world.use_nodes = True
    sky = next(n for n in scene.world.node_tree.nodes if n.type == 'BACKGROUND')
    sky.inputs['Color'].default_value = (.54, .68, .87, 1)
    sky.inputs['Strength'].default_value = .85
    bpy.ops.object.light_add(type='SUN')
    bpy.context.object.rotation_euler = (.7, -.45, -.3)
    bpy.context.object.data.energy = 2.8
    scene.render.engine = 'CYCLES'
    scene.cycles.samples = 8
    scene.render.resolution_x = scene.render.resolution_y = 512
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = 'PNG'
    scene.render.filepath = str(path)
    bpy.ops.render.render(write_still=True)
    assert path.is_file() and path.stat().st_size > 100


def generate(root, module, selected=None):
    folders = {k: root / k / 'environment' for k in ('blender', 'exports', 'previews')}
    for folder in folders.values():
        folder.mkdir(parents=True, exist_ok=True)
    manifest_path = root / 'manifest.json'
    manifest = json.loads(manifest_path.read_text(encoding='utf-8')) if manifest_path.exists() else {'assets': []}
    records = {a['name']: a for a in manifest['assets']}
    lines = ['-- Gerado por tools/generate_assets.py. Medidas em studs, frente local +Z.',
             '-- Nome, material, tamanho XYZ, posição XYZ e matriz de rotação 3x3.',
             'return {', '\tColors = {']
    lines.extend(f'\t\t{k} = Color3.fromHex("{v}"),' for k, v in COLORS.items())
    lines.append('\t},')
    for name, build in MODELS.items():
        bpy.ops.wm.read_factory_settings(use_empty=True)
        bpy.context.preferences.filepaths.save_version = 0
        bpy.context.scene.unit_settings.system = 'NONE'
        build()
        objects = list(bpy.context.scene.objects)
        low, high = bounds(objects)
        assert abs(low.z) < .0001, (name, low)
        lines.extend([f'\t{name} = {{', *recipe(objects), '\t},'])
        if selected and name not in selected:
            continue
        bpy.ops.object.select_all(action='SELECT')
        bpy.context.view_layer.objects.active = objects[0]
        bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
        blend = folders['blender'] / (name + '.blend')
        glb = folders['exports'] / (name + '.glb')
        png = folders['previews'] / (name + '.png')
        bpy.ops.wm.save_as_mainfile(filepath=str(blend))
        bpy.ops.export_scene.gltf(filepath=str(glb), export_format='GLB', use_selection=True,
                                  export_animations=False, export_yup=True)
        preview(png, low, high)
        # Validação independente da cena original. Confere limites e materiais após reimportação.
        colors = sorted({o.active_material.name for o in objects})
        bpy.ops.wm.read_factory_settings(use_empty=True)
        bpy.ops.import_scene.gltf(filepath=str(glb))
        meshes = [o for o in bpy.context.scene.objects if o.type == 'MESH']
        assert len(meshes) == len(objects) and sorted({o.active_material.name for o in meshes}) == colors
        lo, hi = bounds(meshes)
        assert (lo - low).length < .001 and (hi - high).length < .001, name
        records[name] = {
            **records.get(name, {}), 'name': name, 'category': 'environment', 'version': 1,
            'blenderVersion': bpy.app.version_string, 'blend': blend.relative_to(root).as_posix(),
            'export': glb.relative_to(root).as_posix(), 'preview': png.relative_to(root).as_posix(),
            'studsPerUnit': 1, 'sizeXYZStuds': [round(n, 4) for n in (hi.x-lo.x, hi.z-lo.z, hi.y-lo.y)],
            'materials': colors, 'animations': [], 'triangles': sum(len(o.data.polygons) for o in meshes),
            'importStatus': 'local_parts_only', 'glbRoundTrip': True,
        }
        print(f'VALIDADO {name}: {len(meshes)} blocos')
    manifest['assets'] = list(records.values())
    manifest_path.write_text(json.dumps(manifest, indent=2, ensure_ascii=False) + '\n', encoding='utf-8')
    module.parent.mkdir(parents=True, exist_ok=True)
    module.write_text('\n'.join([*lines, '}', '']), encoding='utf-8')


if __name__ == '__main__':
    if not bpy.app.background:
        raise RuntimeError('Use blender -b em processo separado para preservar a cena aberta.')
    parser = argparse.ArgumentParser()
    parser.add_argument('--output', type=Path, default=Path('assets'))
    parser.add_argument('--module', type=Path, default=Path('src/server/EnvironmentData.luau'))
    parser.add_argument('--set', choices=['environment', 'farm', 'biomes', 'wildlife', 'gear', 'all'], default='environment')
    parser.add_argument('--region', help='Região do conjunto wildlife')
    parser.add_argument('--only', help='Gerar só o item indicado do conjunto escolhido')
    args = parser.parse_args(sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else [])
    if args.region and args.set != 'wildlife':
        parser.error('--region exige --set wildlife')
    if args.only and (args.set in ('all','wildlife') or (args.set == 'environment' and args.only not in MODELS)
                      or (args.set == 'biomes' and args.only not in biome_generator.MODELS)):
        parser.error('Escolha um item válido de um único conjunto')
    if args.set in ('environment', 'biomes', 'all'):
        selected = biome_generator.MODELS.keys() if args.set == 'biomes' else None
        generate(args.output.resolve(), args.module.resolve(), {args.only} if args.only else selected)
    if args.set in ('wildlife', 'all'):
        from wildlife import generate_region, REGIONS
        for region in ([args.region] if args.region else REGIONS):
            generate_region(args.output.resolve(), args.module.resolve().parent / 'FarmData', region, bounds, preview)
    if args.set in ('gear','all'):
        from lasso_generator import CORDS,TARGETS
        from farm_assets import generate_farm
        names = list(CORDS)[1:] + list(TARGETS)[1:]
        if args.only and args.only not in names:
            parser.error('Equipamento desconhecido')
        for name in ([args.only] if args.only else names):
            generate_farm(args.output.resolve(), args.module.resolve().parent / 'FarmData', name, bounds, preview)
    if args.set in ('farm', 'all'):
        from farm_assets import generate_farm
        generate_farm(args.output.resolve(), args.module.resolve().parent / 'FarmData', args.only, bounds, preview)
