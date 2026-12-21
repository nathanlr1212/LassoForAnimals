"""Rig rígido, ações cíclicas e verificação de importação do FBX."""
import math
from pathlib import Path
import bpy
from mathutils import Vector

CLIPS = {'Idle': 48, 'Walk': 24, 'Capture': 24}


def rig_animal(figure, mesh):
    bpy.ops.object.select_all(action='DESELECT')
    data = bpy.data.armatures.new(figure.name + 'Skeleton')
    arm = bpy.data.objects.new(figure.name + 'Rig', data)
    bpy.context.collection.objects.link(arm)
    bpy.context.view_layer.objects.active = arm
    arm.select_set(True)
    bpy.ops.object.mode_set(mode='EDIT')
    for name, (parent, head) in figure.bones.items():
        bone = data.edit_bones.new(name)
        bone.head = head
        # Eixo local Y orientado para cima. X gira as pernas no plano YZ.
        bone.tail = Vector(head) + Vector((0, 0, .32))
        if parent:
            bone.parent = data.edit_bones[parent]
    bpy.ops.object.mode_set(mode='OBJECT')
    mesh.parent = arm
    mesh.modifiers.new('Rig', 'ARMATURE').object = arm
    assert all(len(v.groups) == 1 and v.groups[0].weight == 1 for v in mesh.data.vertices)
    arm.animation_data_create()
    return arm


def pose(name, clip, phase, scale):
    """Um passo por perna e ciclo. Os pés ficam parados no Idle."""
    wave = math.sin(phase)
    bob = (1-math.cos(phase)) / 2
    x = y = z = lift = 0
    if name == 'Head':
        x = {'Idle': .055*wave, 'Walk': .086*math.sin(2*phase), 'Capture': -.32*bob}[clip]
        y = .085*wave if clip == 'Idle' else 0
    elif name == 'Body':
        if clip == 'Capture':
            lift = .34*scale*bob
        elif clip == 'Walk':
            lift = .018*scale*(1-math.cos(2*phase))
        else:
            lift = .025*scale*bob
    elif name.startswith(('Fore', 'Hind')):
        diagonal = 1 if name in ('ForeL', 'HindR') else -1
        if clip == 'Walk':
            x = .39*diagonal*wave
            lift = .16*scale*max(diagonal*math.cos(phase), 0)
        elif clip == 'Capture':
            x = (.51 if name.startswith('Fore') else -.44)*bob
            lift = .07*scale*bob
        elif clip == 'Idle':
            lift = -.025*scale*bob
    elif name == 'Tail':
        y = wave * (.23 if clip == 'Idle' else .4)
        x = -.19*bob
    elif name.startswith('Wing'):
        z = (1 if name.endswith('L') else -1) * (.9 if clip == 'Capture' else .15)*bob
    return (x, y, z), (0, lift, 0)


def animate(arm, scale):
    actions = {}
    for clip, frames in CLIPS.items():
        action = bpy.data.actions.new(clip)
        action.use_fake_user = True
        arm.animation_data.action = action
        for frame in range(1, frames+2, 2):
            phase = (frame-1)/frames * math.tau
            for bone in arm.pose.bones:
                bone.rotation_mode = 'XYZ'
                bone.rotation_euler, bone.location = pose(bone.name, clip, phase, scale)
                bone.keyframe_insert('rotation_euler', frame=frame, group=bone.name)
                bone.keyframe_insert('location', frame=frame, group=bone.name)
        actions[clip] = action
    return actions


def sample(mesh):
    deps = bpy.context.evaluated_depsgraph_get()
    posed = mesh.evaluated_get(deps)
    return [posed.matrix_world @ v.co for v in posed.data.vertices]


def validate_clip(mesh, start, end, label):
    scene = bpy.context.scene
    scene.frame_set(start)
    first = sample(mesh)
    scene.frame_set(end)
    last = sample(mesh)
    closure = max((a-b).length for a, b in zip(first, last))
    assert closure < .002, (label, 'emenda', closure)
    moved = 0
    for frame in range(start, end, 3):
        scene.frame_set(frame)
        pts = sample(mesh)
        assert all(math.isfinite(p.length) for p in pts)
        moved = max(moved, max((a-b).length for a, b in zip(first, pts)))
    assert moved > .01, (label, 'sem movimento')
    scene.frame_set(start)


def activate(arm, action, end):
    scene = bpy.context.scene
    arm.animation_data.action = action
    scene.frame_start, scene.frame_end = 1, end
    scene.frame_set(1)


def export_clips(arm, mesh, actions, destination):
    files = {}
    for clip, frames in CLIPS.items():
        activate(arm, actions[clip], frames+1)
        validate_clip(mesh, 1, frames+1, clip)
        path = Path(destination) / (mesh.name + '_' + clip + '.fbx')
        bpy.ops.object.select_all(action='DESELECT')
        arm.select_set(True)
        mesh.select_set(True)
        bpy.context.view_layer.objects.active = arm
        bpy.ops.export_scene.fbx(filepath=str(path), use_selection=True, object_types={'ARMATURE', 'MESH'},
            apply_scale_options='FBX_SCALE_UNITS', add_leaf_bones=False,
            use_triangles=True, colors_type='SRGB', prioritize_active_color=True,
            bake_anim=True, bake_anim_use_nla_strips=False, bake_anim_use_all_actions=False,
            bake_anim_step=1, bake_anim_simplify_factor=0, axis_forward='-Z', axis_up='Y')
        assert path.is_file() and path.stat().st_size > 1000
        files[clip] = path
    activate(arm, actions['Idle'], CLIPS['Idle']+1)
    return files


def check_import(files, bones, original_size):
    for clip, path in files.items():
        bpy.ops.wm.read_factory_settings(use_empty=True)
        scene = bpy.context.scene
        scene.render.fps = 24
        bpy.ops.import_scene.fbx(filepath=str(path), use_anim=True, anim_offset=1)
        arm, = [o for o in scene.objects if o.type == 'ARMATURE']
        mesh, = [o for o in scene.objects if o.type == 'MESH']
        assert set(bones) == {b.name for b in arm.data.bones}
        assert len(mesh.data.color_attributes) > 0
        assert all(len(v.groups) == 1 for v in mesh.data.vertices)
        action = arm.animation_data.action
        start, end = (round(n) for n in action.frame_range)
        assert end-start == CLIPS[clip], (path, start, end)
        validate_clip(mesh, start, end, path.name)
        if clip == 'Idle':
            points = sample(mesh)
            size = [max(p[i] for p in points)-min(p[i] for p in points) for i in range(3)]
            assert max(abs(a-b) for a, b in zip(size, original_size)) < .003, (size, original_size)
            assert abs(min(v.z for v in points)) < .001
        print('FBX OK', path.name, len(bones), 'ossos', end-start, 'frames')
