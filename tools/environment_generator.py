"""Peças originais do morro e da Fazenda. Blender usa Z para cima e -Y para a frente."""
import math
import bpy

COLORS = {
    'Peach': 'eb9b61', 'Freckle': 'bb5738', 'Hair': '502c23',
    'Bark': '79462e', 'Wood': 'bb7440', 'Honey': 'edaa53', 'Cream': 'fff0c0',
    'Leaf': '6fb737', 'LeafLight': 'a6d939', 'LeafDark': '318844',
    'Roof': '284257', 'Slate': '3b5c70', 'Scarlet': 'd84136', 'Brick': '9c3029',
    'Canvas': '109d93', 'Coal': '24323f', 'Straw': 'ffd14a', 'Twine': '9f5723',
}


def material(name):
    if name in bpy.data.materials:
        return bpy.data.materials[name]
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    rgb = bytes.fromhex(COLORS[name])
    linear = [c / 3294.6 if c <= 10 else ((c / 255 + .055) / 1.055) ** 2.4 for c in rgb]
    m.diffuse_color = (*linear, 1)
    shader = next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
    shader.inputs['Base Color'].default_value = m.diffuse_color
    shader.inputs['Roughness'].default_value = .85
    return m


def block(name, color, location, size, rotation=(0, 0, 0)):
    bpy.ops.mesh.primitive_cube_add(size=1, location=location)
    obj = bpy.context.object
    obj.name = name
    obj.scale = size
    obj.rotation_euler = [math.radians(angle) for angle in rotation]
    obj.data.materials.append(material(color))
    for face in obj.data.polygons:
        face.use_smooth = False
    bpy.context.view_layer.update()


def oak():
    block('Trunk', 'Bark', (0, 0, 4), (2.6, 2.6, 8))
    for side in (-1, 1):
        block('Bough', 'Wood', (side * 2, 0, 6), (1.45, 1.45, 5), (0, side * 47, 0))
    block('Crown', 'LeafDark', (0, 0, 10), (10, 9, 6), (0, 0, 22))
    block('West', 'Leaf', (-3.7, -.8, 11), (7, 6, 6), (0, -9, -12))
    block('East', 'Leaf', (3.6, .4, 11.7), (6, 7, 6), (0, 12, -20))
    block('Bud', 'LeafLight', (.3, -.4, 14.5), (7.8, 7.3, 5.4), (3, -5, 8))


def fence():
    for x in (-9.4, 9.4):
        block('Post', 'Bark', (x, 0, 2.1), (1.2, 1.2, 4.2))
        block('Cap', 'Honey', (x, 0, 4.3), (1.32, 1.32, .3))
    for z in (1.35, 3.15):
        block('Rail', 'Wood', (0, 0, z), (18, .72, .85))


def hay():
    block('Bale', 'Straw', (0, 0, 1.7), (6, 4, 3.4))
    for x in (-1.8, 1.8):
        block('Tie', 'Twine', (x, 0, 1.75), (.32, 4.1, 3.5))


def stall():
    block('Base', 'Bark', (0, 0, .35), (17, 9, .7))
    block('Counter', 'Wood', (0, -3, 2.2), (16, 2.5, 3.2))
    block('Countertop', 'Honey', (0, -3, 3.9), (16.5, 3, .4))
    block('Back', 'Bark', (0, 3, 4.8), (15, 1, 8.4))
    for x in (-7.3, 7.3):
        block('Column', 'Honey', (x, -3, 5.6), (.85, .85, 10))
    for i in range(9):
        color = 'Canvas' if i % 2 == 0 else 'Cream'
        x = (i - 4) * 2
        block('Awning', color, (x, 0, 10.7), (2, 11, .6), (9, 0, 0))
        block('Trim', color, (x, -5.3, 9.4), (2, .42, 1.2))
    block('Header', 'Roof', (0, -4.3, 12), (16, .8, 3.4))


def barn():
    block('Walls', 'Scarlet', (0, 0, 10), (32, 36, 20))
    block('Base', 'Brick', (0, 0, 1.1), (32.4, 36.4, 2.2))
    block('Gable', 'Scarlet', (0, 0, 20), (21.4, 35.9, 21.4), (0, 45, 0))
    for sign in (-1, 1):
        block('Roof', 'Roof', (sign * 8.5, 0, 27.4), (25, 39, 1.4), (0, sign * 45, 0))
        block('Bargeboard', 'Cream', (sign * 8.5, -19.55, 27.4), (25, .6, 1.4), (0, sign * 45, 0))
        for y in (-17.6, 17.6):
            block('Corner', 'Cream', (sign * 15.7, y, 10), (1, 1, 20))
        for y in (-9, 0, 9):
            block('SideWindow', 'Cream', (sign * 16, y, 11), (.6, 5.4, 5.4))
            block('Glass', 'Slate', (sign * 16.3, y, 11), (.3, 4.2, 4.2))
        block('Door', 'Brick', (sign * 4, -18.35, 7.5), (7.9, .65, 15))
        block('Frame', 'Cream', (sign * 8, -18.8, 7.5), (.9, .6, 15))
        block('Brace', 'Cream', (0, -18.85 + sign * .04, 7.5), (.8, .45, 20.2), (0, sign * 47, 0))
    block('Lintel', 'Cream', (0, -18.8, 15.4), (18, .65, 1.1))
    block('Loft', 'Cream', (0, -18.1, 23), (7, .65, 7))
    block('Opening', 'Coal', (0, -18.5, 23), (5.5, .35, 5.5))
    block('Ridge', 'Slate', (0, 0, 35.7), (2, 40, 1.7))


def vendor():
    """Balconista em repouso com as mãos apoiadas no balcão da barraca."""
    block('Vest', 'Canvas', (0, 0, 3.28), (2.18, 1.36, 2.28))
    block('Belt', 'Bark', (0, 0, 2.38), (2.28, 1.46, .3))
    block('Buckle', 'Straw', (0, -.76, 2.38), (.55, .14, .35))
    for side in (-1, 1):
        x = side * .58
        block('Boot', 'Bark', (x, -.17, .33), (1.04, 1.58, .66))
        block('Leg', 'Roof', (x, 0, 1.39), (.96, 1.14, 1.8))
        block('Sleeve', 'Cream', (side * 1.49, -.26, 3.72), (.88, 1.42, 1.08), (12, 0, 0))
        block('Cuff', 'Canvas', (side * 1.49, -1.1, 3.65), (.9, .47, .88))
        block('Hand', 'Peach', (side * 1.49, -1.65, 3.81), (.73, .85, .74))
        block('Button', 'Straw', (x, -.71, 3.39), (.2, .1, .19))
    block('Scarf', 'Scarlet', (0, 0, 4.34), (2.08, 1.65, .51))
    block('Knot', 'Scarlet', (.36, -.92, 4.09), (.65, .28, .65), (0, 30, 0))
    block('Head', 'Peach', (0, 0, 5.52), (2.57, 2.16, 1.99))
    block('Hair', 'Hair', (0, .71, 5.68), (2.81, 1.28, 1.98))
    for side in (-1, 1):
        x = side * .61
        block('Ear', 'Peach', (side * 1.34, -.13, 5.37), (.36, .58, .53))
        block('Eye', 'Coal', (x, -1.1, 5.49), (.23, .11, .39))
        block('Glint', 'Cream', (x - .045, -1.167, 5.59), (.093, .032, .092))
        block('Cheek', 'Freckle', (side * .89, -1.09, 5.16), (.33, .072, .12))
        block('Brow', 'Hair', (x, -1.117, 5.91), (.48, .1, .115), (0, side * -9, 0))
        block('Smile', 'Hair', (side * .24, -1.113, 4.98), (.19, .09, .105), (0, -side * 35, 0))
    block('Mouth', 'Hair', (0, -1.11, 4.93), (.36, .1, .11))
    block('Brim', 'Honey', (0, 0, 6.47), (4.06, 3.55, .28))
    block('Crown', 'Honey', (0, 0, 6.99), (2.88, 2.46, 1.06))
    block('Band', 'Canvas', (0, 0, 6.85), (2.94, 2.53, .39))
    block('Emblem', 'Straw', (0, -1.29, 6.85), (.48, .12, .48), (0, 45, 0))


MODELS = {'Oak': oak, 'Fence': fence, 'Hay': hay, 'Stall': stall, 'Barn': barn, 'Vendor': vendor}
