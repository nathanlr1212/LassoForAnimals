"""Laço inicial de corda velha e estação de treino de madeira."""
import math
import bpy
from mathutils import Matrix, Vector
from animal_generator import Figure, GOLD, MILK, INK


def prop(name):
    result = Figure(name, (0, 0, 0), (0, 0, 0))
    result.bones = {'Root': (None, (0, 0, 0))}
    return result


def cord(figure, points, color, thickness, closed=False):
    curve = bpy.data.curves.new('RopePath', type='CURVE')
    curve.dimensions = '3D'
    curve.bevel_depth = thickness
    curve.bevel_resolution = 1
    curve.use_fill_caps = True
    spline = curve.splines.new('POLY')
    spline.points.add(len(points)-1)
    for p, xyz in zip(spline.points, points):
        p.co = (*xyz, 1)
    spline.use_cyclic_u = closed
    obj = bpy.data.objects.new('Rope', curve)
    bpy.context.collection.objects.link(obj)
    bpy.ops.object.select_all(action='DESELECT')
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.convert(target='MESH')
    figure.paint(bpy.context.object, 'Root', color)
    # Cápsulas curtas para representar a mesma linha central com cilindros do Studio.
    for a, b in zip(points, points[1:] + (points[:1] if closed else [])):
        delta = Vector(b)-Vector(a)
        frame = Matrix.Translation((Vector(a)+Vector(b))*.5) @ delta.to_track_quat('Z', 'Y').to_matrix().to_4x4()
        figure.pieces.append(('Root', color, (thickness*2, thickness*2, delta.length+.027), frame, True))


CORDS = {
    'OldRope': ('bc6b32','e59b47','73371d','ffbb38'),
    'Leather': ('613015','bc5025','411e26','ffc032'),
    'Reinforced': ('a83315','fa7627','6c2318','fff7d9'),
    'Iron': ('566380','afc4e3','193654','37d9ed'),
    'Gold': ('ea800e','ffe119','904020','ef2442'),
    'Crystal': ('4d59e2','21e6fa','253884','fdfaff'),
    'Cosmic': ('5626ce','cb44ff','201147','61ffdd'),
}
TARGETS = {
    'WoodDummy': ('be7339','79432b','efab48','cc3f32'),
    'StrawDummy': ('ffca21','b75b21','ffe871','049f81'),
    'StoneDummy': ('96a1b0','4b5672','6a7692','fa6622'),
    'IronDummy': ('55677e','263449','9edbef','14aada'),
    'GoldDummy': ('ffc924','873e10','fff65a','c72b45'),
    'CrystalDummy': ('22edff','275bcd','acffff','ab28e8'),
}


def lasso(name='OldRope'):
    f = prop(name)
    tan, light, dark, trim = CORDS[name]
    level = list(CORDS).index(name)
    f.part('Root', dark, (0, 0, .44), (.296, .296, .88), cylinder=True)
    for z in (.071, .744):
        f.part('Root', trim, (0, 0, z), (.333, .333, .12), cylinder=True)
    for i in range(3):
        points = [(-.49 + .54*math.cos(j*math.tau/16), .127*i,
                   .92+.645*math.sin(j*math.tau/16)) for j in range(16)]
        cord(f, points, tan if i == 1 else light, .068, True)
    loop = [(.42+.92*math.sin(t)-.34*math.cos(t), -.068, 1.96-1.125*math.cos(t))
            for t in (math.tau*i/28 for i in range(29))]
    cord(f, loop, light, .075 + .005*level)
    if level:
        for i in range(1,level+1):
            angle = i*math.tau/max(level,2)
            f.part('Root', trim, (.19*math.cos(angle), .19*math.sin(angle), .39),
                   (.093,.113,.45), (0,0,math.degrees(angle)))
        for t in range(2,27, max(3,9-level)):
            pos = loop[t]
            if level<=3:
                f.part('Root', trim, pos, (.22,.24,.22), (0, 15*t, 0))
            else:
                f.part('Root', trim if t%2 else tan, pos, (.24,.24,.24), (0,45,0))
        if level==4:
            f.part('Root',trim,(0,-.229,1.03),(.28,.12,.28),(0,45,0))
        if level>=5:
            for s in (-1,1):
                f.part('Root', light, (s*.248,0,1.04), (.15,.24,.55),(0,s*31,0))
        if level==6:
            for i in (6,14,21):
                for turn in (0,90):
                    f.part('Root',trim,loop[i],(.11,.14,.48),(0,turn,0))
    cord(f, [(.08, -.068, .84), (.33, -.09, .65), (.42, -.1, .35)], tan, .064)
    for z in (.845, .959, 1.073):
        f.part('Root', dark, (.039, -.024, z), (.45, .4, .115), cylinder=True)
    return f


def dummy(name='WoodDummy'):
    f = prop(name)
    oak, grain, rope, red = TARGETS[name]
    p = f.part
    p('Root', grain, (0, 0, .215), (3.3, 2.6, .43), bevel=.087)
    p('Root', oak, (0, 0, .51), (2.95, 2.24, .19))
    p('Root', grain, (0, 0, 2.39), (.59, .55, 4))
    p('Root', oak, (0, 0, 3.43), (5.4, .56, .55), bevel=.075)
    for s in (-1, 1):
        p('Root', grain, (s*.63, 0, 1.118), (.39, .44, 1.76), (0, -s*42, 0))
        for x in (1.99, 2.24):
            p('Root', rope, (s*x, 0, 3.43), (.174, .63, .64))
    p('Root', oak, (0, 0, 3.18), (1.99, 1.22, 2.28), bevel=.158)
    p('Root', red, (0, 0, 4.19), (2.04, 1.27, .32), bevel=.059)
    p('Root', 'e6a763' if name=='WoodDummy' else oak, (0, 0, 5.05), (1.61, 1.35, 1.43), bevel=.124)
    for s in (-1, 1):
        p('Root', INK, (.34*s, -.68, 5.12), (.133, .06, .25))
    p('Root', grain, (0, -.68, 4.77), (.42, .074, .088))
    p('Root', grain, (0, 0, 5.77), (2.25, 2.25, .18), cylinder=True)
    p('Root', oak, (0, 0, 6.11), (1.59, 1.59, .6), cylinder=True)
    p('Root', red, (0, 0, 5.96), (1.61, 1.61, .2), cylinder=True)
    if name=='StrawDummy':
        for s in (-1,1):
            for angle in (-25,0,25):
                p('Root',rope,(s*2.84,0,3.43),(.96,.23,.18),(0,angle,0))
            p('Root',grain,(s*.78,-.43,5.15),(.22,.41,.74))
    elif name=='StoneDummy':
        for s in (-1,1):
            p('Root',grain,(s*1.68,0,3.61),(1.01,1.04,1.16))
        p('Root',grain,(0,-.73,5.43),(1.55,.18,.21))
    elif name=='IronDummy':
        for s in (-1,1):
            p('Root',grain,(s*2.22,0,3.51),(1.19,.91,1.16))
            p('Root',rope,(s*2.22,-.53,3.51),(.38,.19,.38))
        p('Root',grain,(0,-.76,5.12),(1.46,.23,.49))
        p('Root',rope,(0,-.89,5.12),(1.11,.15,.16))
    elif name=='GoldDummy':
        for s in (-1,0,1):
            p('Root',oak,(s*.52,0,6.55),(.46,.61,.69),(0,45,0))
            p('Root',red,(s*.52,-.36,6.55),(.19,.13,.22),(0,45,0))
        p('Root',rope,(0,-.8,5.48),(1.84,.26,.18))
    elif name=='CrystalDummy':
        for s in (-1,1):
            for i in range(3):
                p('Root',rope if i==1 else oak,(s*(1.56+i*.45),0,4.02),(.42,.44,1.52-.27*i),(0,21*s,0))
        p('Root',red,(0,-.72,5.55),(.38,.19,.38),(0,45,0))
    for i, color in enumerate((red, MILK, red, GOLD)):
        diameter = 1.74-i*.45
        p('Root', color, (0, -.637-.065*i, 3.065), (diameter, diameter, .091), (90, 0, 0), cylinder=True)
    return f
