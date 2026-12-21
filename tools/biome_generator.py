"""Marcos laterais originais para os sete trechos depois da Fazenda."""
import math

COLORS = {
    'Cactus': '239071', 'Bud': '7ccd54', 'Bloom': 'ff5273',
    'Pumpkin': 'e75628', 'Rind': 'fa8b31', 'Glow': 'fff378',
    'Steel': '45658c', 'Alloy': 'a4c3ca', 'Energy': '36ffea',
    'Moss': '468e50', 'Emerald': '00c286', 'Stone': '809977',
    'Petal': 'fa83b7', 'Pink': 'ffb7ce', 'Cherry': 'e65897',
    'Reef': 'fb5379', 'Salmon': 'ff966d', 'Azure': '729fea',
    'Pine': '187478', 'Fir': '095566', 'Snow': 'effdff',
}


def cactus(b):
    b('Stem', 'Cactus', (0, 0, 7), (3.5, 3.6, 14))
    b('Tip', 'Bud', (0, 0, 14.5), (3, 3.1, 1.1))
    for s, h, length in [(-1, 5, 7), (1, 8, 4)]:
        b('Arm', 'Cactus', (s*3, 0, h), (4.3, 2.6, 2.7))
        b('Branch', 'Cactus', (s*4.7, 0, h+length*.45), (2.6, 2.7, length))
        b('Bud', 'Bud', (s*4.7, 0, h+length-.18), (2.3, 2.5, .9))
    for i in range(4):
        b('Rib', 'Bud', (0, -1.84, 2.4+i*3), (.49, .22, 1.86))
    b('Flower', 'Bloom', (.7, 0, 15.7), (2.55, 1.36, 1.5), (0, 12, 0))
    b('Petals', 'Bloom', (.7, 0, 15.7), (1.36, 2.55, 1.5), (0, 12, 0))
    b('Stamen', 'Straw', (.7, 0, 16.5), (.94, .94, .9))


def pumpkin(b):
    b('Core', 'Rind', (0, 0, 4.55), (7.5, 9.5, 9.1))
    for s in (-1, 1):
        b('Side', 'Pumpkin', (s*4.3, 0, 4.4), (3.48, 8, 7.7), (0, -s*6, 0))
        b('Lobe', 'Rind', (s*5.93, 0, 4.27), (2, 5.2, 5.1))
        b('Eye', 'Coal', (s*2, -4.84, 5.9), (1.89, .4, 1.62), (0, -s*18, 0))
        b('Light', 'Glow', (s*2, -5.07, 5.86), (.91, .24, .96), (0, -s*18, 0))
        b('Grin', 'Coal', (s*2.62, -4.89, 3.52), (1.8, .39, 1.09), (0, -s*29, 0))
    b('Smile', 'Coal', (0, -4.92, 3), (4.31, .45, 1.24))
    b('Tooth', 'Straw', (-.92, -5.2, 3.36), (.75, .16, .6))
    b('Stem', 'Moss', (.17, 0, 10), (1.75, 2, 3.5), (0, 21, 0))
    b('Leaf', 'Bud', (-1.91, 0, 9.62), (3.6, 2, .62), (0, 20, 0))


def dynamo(b):
    b('Foot', 'Steel', (0, 0, 1), (11, 7, 2))
    b('Frame', 'Alloy', (0, 0, 3.12), (7, 3.1, 2.25))
    b('Shaft', 'Steel', (0, 0, 9.1), (3.4, 3.4, 11))
    for i in range(10):
        angle = i*36
        x = math.sin(math.radians(angle))
        z = math.cos(math.radians(angle))
        b('Tooth', 'Alloy', (x*6, 0, 10.4+z*6), (2.18, 2.8, 3), (0, angle, 0))
        b('Ring', 'Steel', (x*4.17, 0, 10.4+z*4.17), (3.5, 3.4, 2.51), (0, angle, 0))
    b('Halo', 'Energy', (0, 0, 10.4), (5.35, 3.55, 5.35), (0, 45, 0))
    b('Socket', 'Coal', (0, 0, 10.4), (3.86, 3.73, 3.86), (0, 45, 0))
    b('Core', 'Energy', (0, 0, 10.4), (1.89, 3.98, 1.89), (0, 45, 0))


def ruin(b):
    for s in (-1, 1):
        x = s*6
        b('Pedestal', 'Stone', (x, 0, 1.32), (6, 6, 2.64))
        for i in range(3):
            b('Masonry', 'Stone', (x, 0, 4.5+3.87*i), (4.4, 4.45, 3.81), (0, 0, 7*s*i))
        b('Capital', 'Moss', (x, 0, 14.21), (5.68, 5.69, 1.45))
        b('Tendril', 'Emerald', (x+s*.85, -3, 11.08), (.57, .61, 8.25))
        b('Leaf', 'LeafLight', (x+s*1.29, -3.25, 8.74), (2.34, .46, 1.28), (0, -s*43, 0))
    b('Lintel', 'Stone', (0, 0, 16.11), (19.7, 5.7, 2.5))
    b('Moss', 'Leaf', (0, 0, 17.88), (20, 5.9, 1.29))
    b('Keystone', 'Moss', (0, -2.89, 15.58), (4.66, 2.04, 4.66), (0, 45, 0))
    b('Gem', 'Emerald', (0, -4, 15.58), (2.62, .51, 2.62), (0, 45, 0))


def cherry(b):
    b('Trunk', 'Hair', (0, 0, 4.8), (3.2, 3, 9.6))
    for s in (-1, 1):
        b('Branch', 'Bark', (s*3, 0, 9+s), (2, 2, 9), (0, 54*s, 0))
        b('Bough', 'Cherry', (s*6, 0, 12+s), (9, 9, 4.3), (0, 0, s*19))
        b('Flowers', 'Petal', (s*6, 0, 14.5+s), (8.8, 8.55, 3.61), (0, 0, s*18))
        b('Tuft', 'Pink', (s*9, -3.43, 14.57+s), (3.82, 4.27, 3.33), (0, 0, s*28))
    b('Crown', 'Petal', (-.5, -1, 16.18), (11.14, 11.4, 6.79), (0, 0, 21))
    b('Blossom', 'Pink', (-.5, -1, 19.57), (8.74, 9, 3.2), (0, 0, 23))
    b('Petals', 'Pink', (-2, -6.67, 15), (5.42, 4, 3.86), (0, 0, -18))


def coral(b):
    b('Bed', 'Azure', (0, 0, 1.18), (10, 6.7, 2.36), (0, 0, 23))
    b('Body', 'Reef', (0, 0, 5.46), (2.6, 2.7, 9.17))
    b('Branch', 'Reef', (0, 0, 6), (13.7, 1.8, 1.8))
    for i, (x, h) in enumerate([(-6, 12), (-3.3, 8), (0, 15), (3.3, 11), (6, 14)]):
        b('Tube', 'Salmon' if i%2 else 'Reef', (x, 0, (h+6)/2), (1.8, 1.91, h-5))
        b('Polyp', 'Salmon' if not i%2 else 'Reef', (x, 0, h+.37), (2.31, 2.35, 1.96))
    for i in (0, 1, 2):
        b('Fan', 'Bloom', (i*2-2, -2.8, 3.18), (1.6, 1.3, 4.2), (0, 25*(i-1), 0))


def fir(b):
    b('Trunk', 'Bark', (0, 0, 3.1), (3.1, 3.1, 6.2))
    for i, w in enumerate([14, 10.7, 7.4, 4.1]):
        turn = (0, 0, i*31)
        b('Needles', 'Pine' if i%2 else 'Fir', (0, 0, 6+i*4), (w, w, 4.79), turn)
        b('Snow', 'Snow', (0, 0, 8+i*4), (w+.14, w+.14, 1.68), turn)
    b('Peak', 'Snow', (0, 0, 21.1), (2.3, 2.3, 2.58))


MODELS = {'Cactus': cactus, 'Pumpkin': pumpkin, 'Dynamo': dynamo, 'Ruin': ruin,
          'Cherry': cherry, 'Coral': coral, 'Fir': fir}
