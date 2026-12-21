"""Animais da Fazenda. Frente -Y, largura X e chão Z=0. Coordenadas em studs."""
import math
import bpy
from mathutils import Vector

INK = '241c2b'
MILK = 'fff6e0'
PINK = 'f28890'
GOLD = 'ffbb38'
CLOVE = '693c31'


class Figure:
    def __init__(self, name, body, head):
        self.name = name
        self.bones = {'Root': (None, (0, 0, 0)), 'Body': ('Root', body), 'Head': ('Body', head)}
        self.pieces = []
        self.meshes = []

    def bone(self, name, point, parent='Body'):
        self.bones[name] = (parent, point)

    def part(self, bone, color, pos, size, angles=(0, 0, 0), bevel=0, cylinder=False):
        """Cor por vértice. A mesma descrição alimenta as peças para prévia no Studio."""
        if cylinder:
            bpy.ops.mesh.primitive_cylinder_add(vertices=12, radius=.5, depth=1, location=pos)
        else:
            bpy.ops.mesh.primitive_cube_add(size=1, location=pos)
        obj = bpy.context.object
        obj.scale = size
        obj.rotation_euler = [math.radians(a) for a in angles]
        bpy.context.view_layer.update()
        # Guardar o referencial sem a escala antes de aplicar as transformações.
        self.pieces.append((bone, color, tuple(size), obj.matrix_world.normalized().copy(), cylinder))
        bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
        if bevel:
            modifier = obj.modifiers.new('Chanfro', 'BEVEL')
            modifier.width = bevel
            modifier.segments = 1
            bpy.ops.object.modifier_apply(modifier=modifier.name)
        self.paint(obj, bone, color)

    def paint(self, obj, bone, color):
        for face in obj.data.polygons:
            face.use_smooth = False
        attr = obj.data.color_attributes.new(name='Palette', type='BYTE_COLOR', domain='CORNER')
        rgb = tuple(c / 255 for c in bytes.fromhex(color))
        for sample in attr.data:
            sample.color_srgb = (*rgb, 1)
        group = obj.vertex_groups.new(name=bone)
        group.add(list(range(len(obj.data.vertices))), 1, 'REPLACE')
        self.meshes.append(obj)

    def finish(self):
        bpy.ops.object.select_all(action='DESELECT')
        for obj in self.meshes:
            obj.select_set(True)
        bpy.context.view_layer.objects.active = self.meshes[0]
        bpy.ops.object.join()
        mesh = bpy.context.object
        mesh.name = self.name
        mesh.data.name = self.name
        mat = bpy.data.materials.new(self.name + '_Palette')
        mat.use_nodes = True
        tree = mat.node_tree
        bsdf = next(n for n in tree.nodes if n.type == 'BSDF_PRINCIPLED')
        bsdf.inputs['Roughness'].default_value = .82
        paint = tree.nodes.new('ShaderNodeVertexColor')
        paint.layer_name = 'Palette'
        tree.links.new(paint.outputs['Color'], bsdf.inputs['Base Color'])
        mesh.data.materials.append(mat)
        return mesh

    def eyes(self, x, y, z, scale=1):
        for s in (-1, 1):
            self.part('Head', INK, (s*x, y, z), (.19*scale, .105, .275*scale))
            self.part('Head', 'ffffff', (s*x-.035*scale, y-.056, z+.07*scale), (.068*scale, .03, .079*scale))

    def legs(self, x, y, h, width, coat, hoof, sock=None):
        for side, suffix in ((-1, 'L'), (1, 'R')):
            for k, prefix in ((-1, 'Fore'), (1, 'Hind')):
                name = prefix + suffix
                xx, yy = side*x, k*y
                self.bone(name, (xx, yy, h))
                self.part(name, coat, (xx, yy, (h+.2)/2), (width, width, h-.2))
                if sock:
                    self.part(name, sock, (xx, yy, .42), (width+.02, width+.02, .34))
                self.part(name, hoof, (xx, yy-.026, .14), (width+.05, width+.12, .28))


def cow():
    f = Figure('Cow', (0, 0, 1.9), (0, -1.23, 2.42))
    p = f.part
    p('Body', MILK, (0, .05, 1.92), (2.05, 3.12, 1.7), bevel=.2)
    f.legs(.68, 1.02, 1.38, .43, MILK, INK)
    for s in (-1, 1):
        p('Body', INK, (s*1.015, .61, 2.16), (.06, 1, .81), (0, 0, 0))
        p('Body', INK, (s*1.015, .18, 1.88), (.065, .54, .53))
        p('Body', INK, (s*1.015, -.83, 1.7), (.06, .55, .68))
        p('Head', INK, (s*1.03, -1.78, 2.94), (.7, .34, .36), (0, s*18, 0), .075)
        p('Head', PINK, (s*1.09, -1.96, 2.94), (.38, .06, .17), (0, s*18, 0))
        p('Head', 'f3cc86', (s*.57, -1.81, 3.35), (.26, .29, .52), (0, s*17, 0), .055)
    p('Body', INK, (.28, .63, 2.77), (1.04, 1.1, .05))
    p('Head', MILK, (0, -1.81, 2.51), (1.79, 1.46, 1.61), bevel=.16)
    p('Head', INK, (-.44, -2.54, 2.98), (.53, .04, .33))
    p('Head', PINK, (0, -2.48, 2.05), (1.64, .69, .78), bevel=.14)
    for s in (-1, 1):
        p('Head', '853e51', (s*.407, -2.833, 2.09), (.21, .06, .14))
    f.eyes(.51, -2.55, 2.69)
    p('Body', 'ca3530', (0, -1.39, 1.99), (1.98, .34, 1.79), bevel=.09)
    p('Body', GOLD, (0, -1.61, 1.16), (.41, .39, .5), bevel=.06)
    f.bone('Tail', (0, 1.53, 2.39))
    p('Tail', MILK, (0, 1.74, 1.92), (.13, .16, 1.12), (18, 0, 0))
    p('Tail', INK, (0, 1.94, 1.37), (.29, .27, .44), (18, 0, 0))
    return f


def ranch_cow():
    f = Figure('Cow', (0, 0, 1.83), (0, -1.27, 2.38))
    p = f.part
    white, black, dark = 'fffdf2', '151b38', '090e25'
    pink, blush, red, gold = 'ff6590', 'ff98ab', 'f31d2f', 'ffae00'
    p('Body', white, (0, .05, 1.87), (2.27, 2.98, 1.96))
    f.legs(.77, .992, 1.27, .56, white, black)
    # Manchas em degraus, com contorno legível de perfil na estrada.
    for s in (-1, 1):
        p('Body', black, (s*1.134, .72, 2.31), (.042, 1.14, 1.07))
        p('Body', black, (s*1.134, .44, 1.62), (.042, .58, .33))
        p('Body', black, (s*1.134, -.57, 1.42), (.042, .49, .56))
    p('Body', black, (.57, .72, 2.85), (1.17, 1.14, .046))
    p('Body', black, (-.72, .72, 2.85), (.86, .56, .046))
    p('Body', black, (-.39, 1.537, 1.85), (.66, .048, .83))
    f.bone('Tail', (0, 1.51, 2.34))
    p('Tail', white, (0, 1.69, 1.99), (.18, .21, .94), (15, 0, 0))
    p('Tail', black, (0, 1.88, 1.38), (.38, .42, .61), (15, 0, 0))
    # Lenço e sino de duas larguras com badalo.
    p('Body', red, (0, -1.19, 1.83), (2.36, .53, 1.8))
    p('Body', 'ab1124', (0, -1.22, 1.02), (2.39, .54, .17))
    p('Body', red, (1.28, -1.21, 1.41), (.42, .44, .47), (0, 35, 0))
    p('Body', red, (1.53, -.93, 1.23), (.29, .71, .35), (-22, 10, 0))
    p('Body', gold, (0, -1.73, 1.05), (.5, .45, .6))
    p('Body', 'ffdc25', (0, -1.73, .81), (.71, .56, .18))
    p('Body', '6a2e0a', (0, -1.73, .64), (.21, .19, .2))
    p('Body', 'fff583', (-.14, -1.962, 1.08), (.084, .035, .21))
    # Cara cúbica com mecha assimétrica, olhos em pixels e focinho rosa.
    p('Head', white, (0, -1.86, 2.49), (2.14, 1.61, 1.86))
    p('Head', black, (-.62, -2.666, 2.92), (.9, .049, 1.01))
    p('Head', black, (-.95, -1.85, 2.91), (.28, 1.63, 1.02))
    p('Head', black, (-.13, -2.67, 3.22), (.34, .052, .39))
    p('Head', blush, (0, -2.72, 1.97), (1.91, .64, .79))
    p('Head', pink, (0, -2.76, 1.66), (1.93, .62, .2))
    for s in (-1, 1):
        p('Head', black, (s*1.28, -1.71, 2.98), (.7, .46, .49))
        p('Head', pink, (s*1.35, -1.95, 2.97), (.5, .04, .27))
        p('Head', 'fff2ad', (s*1.02, -2, 3.47), (.32, .33, .51))
        p('Head', 'ffcf56', (s*1.13, -2, 3.79), (.25, .32, .26))
        p('Head', 'b42855', (s*.48, -3.05, 2.016), (.28, .06, .21))
        p('Head', dark, (s*.612, -2.71, 2.74), (.319, .112, .389))
        p('Head', 'ffffff', (s*.612-.06, -2.774, 2.831), (.121, .032, .122))
        p('Head', pink, (s*.843, -2.712, 2.483), (.29, .073, .107))
    # Aba em degraus, fita de gorgurão e raminho de trigo.
    p('Head', gold, (0, -1.85, 3.46), (1.72, 2.14, .17))
    p('Head', 'ffdd46', (0, -1.86, 3.5), (1.69, 2.12, .115))
    p('Head', 'ffbd17', (0, -1.85, 3.83), (1.38, 1.45, .58))
    p('Head', red, (0, -1.85, 3.686), (1.414, 1.483, .23))
    p('Head', 'ffdb4b', (0, -1.85, 4.15), (1.18, 1.27, .095))
    p('Head', '40843b', (.72, -2.25, 4.051), (.092, .1, .82), (0, 21, 0))
    for i in range(3):
        p('Head', 'ffd131' if i!=1 else 'ff9412', (.78+i*.072, -2.25, 4.14+i*.144),
          (.29, .186, .14), (0, 29 if i!=1 else -17, 0))
    return f


def pig():
    f = Figure('Pig', (0, 0, 1.24), (0, -.84, 1.43))
    p = f.part
    coat, rose = 'ff94b1', 'f6336f'
    p('Body', coat, (0, .06, 1.25), (1.89, 2.37, 1.55))
    f.legs(.59, .72, .91, .4, coat, '83474e')
    p('Head', coat, (0, -1.21, 1.51), (1.69, 1.31, 1.42))
    for s in (-1, 1):
        p('Head', rose, (s*.56, -1.19, 2.26), (.47, .32, .57), (13, s*24, 0))
        p('Head', 'ff8b89', (s*.59, -1.871, 1.42), (.25, .05, .14))
    p('Head', rose, (0, -1.875, 1.36), (.95, .67, .39), (90, 0, 0), cylinder=True)
    for s in (-1, 1):
        p('Head', '8f4250', (s*.19, -2.08, 1.37), (.118, .06, .19))
    f.eyes(.451, -1.89, 1.78, 1.14)
    # Costuras da jardineira e botões de latão.
    p('Body', '1854b4', (0, .64, 1.24), (1.98, .84, 1.61))
    for s in (-1, 1):
        p('Body', '288af5', (s*.97, -.21, 1.49), (.08, 1.48, .22), (17, 0, 0))
        p('Body', '288af5', (s*1.003, .66, 1.12), (.063, .58, .58))
        p('Body', 'ffd214', (s*1.036, .35, 1.61), (.08, .211, .211))
    p('Head', 'ffce0c', (.77, -1.414, 2.25), (.23, .105, .29), (0, 19, 0))
    p('Head', 'de7000', (.77, -1.482, 2.31), (.075, .05, .075))
    f.bone('Tail', (0, 1.17, 1.47))
    p('Tail', rose, (0, 1.38, 1.47), (.105, .45, .105))
    # Espiral curta no plano XZ, afunilando na ponta.
    prev = Vector((0, 1.57, 1.47))
    for i in range(1, 12):
        angle = i * .72
        radius = .255 - .015*i
        point = Vector((radius*math.sin(angle), 1.57, 1.725-radius*math.cos(angle)))
        delta = point - prev
        p('Tail', rose, tuple((point+prev)*.5), (delta.length+.036, .11-.003*i, .092),
          (0, -math.degrees(math.atan2(delta.z, delta.x)), 0))
        prev = point
    return f


def sheep():
    f = Figure('Sheep', (0, 0, 1.38), (0, -.9, 1.82))
    p = f.part
    face = '583d51'
    f.legs(.55, .76, 1.15, .36, face, INK)
    p('Body', MILK, (0, .08, 1.56), (1.77, 2.31, 1.54))
    for s in (-1, 1):
        for i, y in enumerate((-.65, .1, .85)):
            p('Body', 'fff7e4' if i != 1 else 'f9eacd', (s*.62, y, 1.59), (.93+.025*i, 1.03, 1.35+.035*i), (0, s*6, 0))
        p('Head', face, (s*.88, -1.23, 1.99), (.64, .31, .39), (0, s*30, 0))
    p('Head', face, (0, -1.36, 1.81), (1.41, 1.05, 1.22))
    p('Head', '7a6260', (0, -1.85, 1.55), (.86, .32, .46))
    p('Head', PINK, (0, -2.022, 1.61), (.21, .054, .13))
    f.eyes(.404, -1.90, 1.96, 1.17)
    p('Body', '00b6bc', (0, -.875, 1.41), (2.04, .25, 1.2))
    p('Body', 'ffd327', (0, -1.14, .92), (.33, .39, .42))
    # Flor de campo com pétalas cúbicas e folhas.
    for x,z in [(.24,0),(-.24,0),(0,.24),(0,-.24)]:
        p('Head', 'ff3667', (.53+x, -1.99, 2.47+z), (.25, .13, .25))
    p('Head', 'ffcc14', (.53, -2.08, 2.47), (.26, .155, .26))
    p('Head', '5fcb24', (.72, -1.79, 2.7), (.45, .36, .21), (0, -44, 0))
    for i in (-1, 0, 1):
        p('Head', MILK, (i*.411, -1.42, 2.34+.08*(i == 0)), (.7, 1.05+.056*(i == 0), .57))
    f.bone('Tail', (0, 1.16, 1.8))
    p('Tail', MILK, (0, 1.36, 1.71), (.68, .57, .66))
    return f


def horse():
    f = Figure('Horse', (0, 0, 2.36), (0, -1.55, 3.51))
    p = f.part
    coat, mane = 'd26924', '392039'
    f.legs(.58, 1.08, 1.99, .38, coat, INK, MILK)
    p('Body', coat, (0, .09, 2.38), (1.77, 3.12, 1.53))
    p('Body', coat, (0, -1.38, 3.23), (1.13, 1.08, 2.07), (27, 0, 0))
    for i in range(5):
        p('Body', mane, (0, -.54-.182*i, 3+.316*i), (.52+.042*i, .78, .63), (22, 0, 0))
    p('Head', coat, (0, -2.05, 3.87), (1.29, 1.43, 1.31), (13, 0, 0))
    p('Head', MILK, (0, -2.75, 3.94), (.28, .19, .79), (13, 0, 0))
    p('Head', 'e6a371', (0, -2.79, 3.43), (1.25, .89, .83), (13, 0, 0))
    for s in (-1, 1):
        p('Head', mane, (s*.31, -3.23, 3.47), (.15, .12, .12))
        p('Head', coat, (s*.426, -1.87, 4.59), (.31, .35, .74), (-12, s*12, 0))
    f.eyes(.409, -2.789, 3.96, 1.11)
    p('Body', '1468b2', (0, .27, 3.19), (1.9, 1.59, .28))
    p('Body', '713b21', (0, .27, 3.39), (1.57, 1.29, .25))
    for s in (-1, 1):
        p('Body', 'ffbf19', (s*.92, .27, 2.78), (.18, 1.65, .94))
        p('Body', '0085d3', (s*.96, .27, 2.87), (.15, 1.54, .92))
        p('Body', '753d26', (s*1.03, .29, 2.59), (.13, .28, 1.21))
        p('Body', 'ffca3b', (s*1.06, .29, 2.02), (.12, .53, .22))
        p('Head', 'ef272a', (s*.666, -2.19, 3.89), (.11, 1.51, .18), (12, 0, 0))
        p('Head', 'ffbb03', (s*.726, -2.39, 3.84), (.08, .25, .25))
    p('Head', mane, (-.13, -2.37, 4.46), (.82, .86, .35), (17, -12, 0))
    f.bone('Tail', (0, 1.56, 2.79))
    p('Tail', mane, (0, 1.97, 2.25), (.53, .57, 1.45), (31, 0, 0))
    p('Tail', mane, (.06, 2.36, 1.38), (.62, .57, 1.16), (8, -8, 0))
    return f


def chicken():
    f = Figure('Chicken', (0, 0, .88), (0, -.42, 1.3))
    p = f.part
    red = 'ff142a'
    p('Body', MILK, (0, .068, .934), (1.24, 1.4, .98))
    for s, side in ((-1, 'L'), (1, 'R')):
        f.bone('Hind'+side, (s*.238, 0, .57))
        p('Hind'+side, GOLD, (s*.238, 0, .302), (.15, .15, .55))
        p('Hind'+side, 'f79223', (s*.238, -.082, .095), (.34, .51, .19))
        f.bone('Wing'+side, (s*.584, -.22, 1.16))
        p('Wing'+side, 'eed6a1', (s*.59, .08, .913), (.34, .9, .61), (-14, 0, 0))
    p('Head', MILK, (0, -.501, 1.532), (1.03, .93, 1.01))
    f.eyes(.309, -.982, 1.645, .94)
    p('Body', '00b878', (0, -.423, 1.19), (1.31, .22, .26))
    p('Body', '07854d', (.579, -.51, 1.113), (.25, .2, .21), (0, 24, 0))
    p('Body', '00ce84', (.699, -.44, .97), (.184, .29, .34), (-17, -16, 0))
    for s, side in ((-1, 'L'), (1, 'R')):
        p('Wing'+side, 'ffa90c', (s*.756, .04, .94), (.08, .39, .16), (0, 0, 0))
        p('Head', 'ff795d', (s*.408, -.976, 1.47), (.15, .066, .085))
    p('Head', 'ff941e', (0, -1.098, 1.45), (.43, .41, .24), (6, 0, 0))
    p('Head', red, (0, -.982, 1.209), (.253, .215, .305))
    for i in (-1, 0, 1):
        p('Head', red, (0, -.48+.224*i, 2.062+.083*(i == 0)), (.215+.024*(i == 0), .274, .356))
    f.bone('Tail', (0, .624, 1.017))
    for s in (-1, 1):
        p('Tail', 'ffe6b4', (s*.152, .82, 1.245), (.264, .336, .745), (-33, s*18, 0))
    return f


ANIMALS = {'Cow': ranch_cow, 'Chicken': chicken, 'Pig': pig, 'Sheep': sheep, 'Horse': horse}
