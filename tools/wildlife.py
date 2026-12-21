"""Fauna original em blocos. Os eixos e o formato dos rigs seguem animal_generator."""
from animal_generator import Figure, MILK, INK, GOLD

WHITE, DARK = 'fffdf3', '111a37'
PINK, RED, JADE, BLUE = 'ff7896', 'fe2b43', '00dfa5', '0077ee'


def face(f, front, height, spread=.4, scale=1.15):
    f.eyes(spread, front-.015, height, scale)


def pair(f, bone, color, x, y, z, size, roll=0, pitch=0):
    for s in (-1, 1):
        f.part(bone, color, (s*x, y, z), size, (pitch, s*roll, 0))


def runner(name, coat, muzzle, feet, ear=.67, tail=.45):
    """Quadrúpede pequeno com articulações altas e espaço para o focinho."""
    f = Figure(name, (0, 0, 1.26), (0, -.87, 1.65))
    p = f.part
    p('Body', coat, (0, .11, 1.28), (1.51, 2.16, 1.29))
    f.legs(.5, .68, .9, .36, coat, feet)
    p('Head', coat, (0, -1.18, 1.87), (1.69, 1.22, 1.39))
    p('Head', muzzle, (0, -1.87, 1.56), (.96, .56, .53))
    p('Head', DARK, (0, -2.16, 1.7), (.35, .14, .19))
    face(f, -1.81, 2.04, .47)
    if ear:
        pair(f, 'Head', coat, .64, -1.04, 2.46+ear*.38, (.53, .43, ear), 15)
        pair(f, 'Head', PINK, .66, -1.274, 2.46+ear*.39, (.3, .07, ear*.63), 15)
    f.bone('Tail', (0, 1.14, 1.6))
    if tail:
        p('Tail', coat, (0, 1.66, 1.86), (tail, 1.42, tail), (29, 0, 0))
        p('Tail', muzzle, (0, 2.23, 2.21), (tail+.04, .58, tail+.04), (29, 0, 0))
    return f


def lizard():
    f = Figure('Lizard', (0, 0, .65), (0, -.72, .8))
    p = f.part
    green = '68dc18'
    p('Body', green, (0, .16, .67), (1.34, 2.21, .74))
    p('Body', 'ffda28', (0, .16, .405), (1.4, 2.26, .22))
    f.legs(.74, .69, .61, .35, green, '1f9960')
    p('Head', green, (0, -1.24, .97), (1.65, 1.17, .91))
    p('Head', 'e5fa66', (0, -1.49, .695), (1.69, .86, .38))
    pair(f, 'Head', 'a0fe30', .51, -1.49, 1.43, (.52, .69, .5))
    face(f, -1.85, 1.416, .51, 1.23)
    p('Head', RED, (.14, -2.13, .78), (.18, .58, .08))
    for i in range(4):
        p('Body', 'ff8121', (0, -.53+i*.46, 1.11), (.32, .31, .49-i*.07))
    f.bone('Tail', (0, 1.15, .69))
    p('Tail', green, (0, 1.76, .58), (.69, 1.25, .53), (-8, 0, 0))
    p('Tail', 'd7f125', (.21, 2.76, .49), (.31, 1.09, .31), (0, 0, -22))
    return f


def scorpion():
    f = Figure('Scorpion', (0, 0, .68), (0, -.59, .91))
    p = f.part
    purple, copper = '6d32ae', 'ff6432'
    p('Body', purple, (0, .13, .75), (1.56, 2.11, .85))
    for i in range(3):
        p('Body', '993ada', (0, .24+i*.36, 1.19), (1.39, .17, .14))
    p('Head', '492580', (0, -.85, .93), (1.54, 1.07, 1.06))
    face(f, -1.39, 1.12)
    for sign,side in [(-1,'L'),(1,'R')]:
        for i in range(4):
            y = -.66+i*.47
            joint = 'Hind'+side+str(i)
            f.bone(joint, (sign*.73, y, .7))
            p(joint, purple, (sign*.91, y, .52), (.86, .24, .28))
            p(joint, DARK, (sign*1.27, y, .29), (.26, .23, .58))
        claw = 'Fore'+side
        f.bone(claw, (sign*.63, -.61, .77))
        p(claw, purple, (sign*1.23, -1.23, .85), (.4, 1.59, .41), (0, 0, sign*34))
        p(claw, copper, (sign*1.67, -1.98, 1.05), (.97, .91, .88))
        for d in (-1,1):
            p(claw, 'ff9928', (sign*1.67+d*.31, -2.56, 1.18), (.29, .63, .5))
    f.bone('Tail', (0, 1.06, .85))
    for i,(y,z) in enumerate([(1.37,1.06),(1.65,1.64),(1.6,2.23),(1.25,2.73),(.69,2.86)]):
        p('Tail', purple if i%2==0 else '992cdf', (0,y,z), (.66, .74, .69))
    p('Tail', copper, (0,.23,2.61), (.4,.45,.8), (22,0,0))
    return f


def fennec():
    f = runner('Fennec', 'ffb344', MILK, '783a25', 1.53, .77)
    pair(f, 'Head', MILK, .77, -1.63, 1.58, (.36, .47, .47), 25)
    pair(f, 'Head', '783a25', .84, -1.04, 3.83, (.43, .45, .31), 15)
    f.part('Body', '00b6cb', (0,-.72,1.4), (1.62,.37,1.22))
    f.part('Body', GOLD, (0,-1,.89), (.39,.25,.39), (0,45,0))
    return f


def camel():
    f = Figure('Camel', (0,0,2.17), (0,-1.52,3.89))
    p = f.part
    tan, toast = 'e79135','984227'
    f.legs(.61, 1.11, 1.99, .43, tan, toast)
    p('Body', tan, (0,0,2.47), (1.91,3.59,1.48))
    for s in (-1,1):
        p('Body', tan, (0,s*.78,3.28), (1.48,1.38,.99))
        p('Body', toast, (0,s*.78,3.84), (1.01,.87,.36))
    p('Body', RED, (0,0,2.57), (2.04,1.67,1.35))
    for y in (-.56,0,.56):
        p('Body', GOLD, (0,y,2.53), (2.11,.23,1.37))
    p('Body', tan, (0,-1.82,3.39), (1.04,1.06,2.22), (23,0,0))
    p('Head', tan, (0,-2.25,4.51), (1.41,1.53,1.18))
    p('Head', 'ffce71', (0,-3,4.24), (1.29,.93,.67))
    pair(f,'Head',toast,.32,-3.47,4.32,(.18,.064,.128))
    pair(f,'Head',tan,.49,-2.03,5.16,(.31,.32,.5),16)
    face(f,-3.025,4.71,.46,1.08)
    f.bone('Tail', (0,1.71,2.87))
    p('Tail', toast, (0,1.99,2.32), (.26,.37,1.36), (16,0,0))
    p('Tail', DARK, (0,2.2,1.62), (.4,.39,.43))
    return f


def cobra():
    f = Figure('Cobra', (0,0,.55), (0,-.68,2.81))
    p = f.part
    green, lime = '008a7e','75df48'
    p('Body', green, (0,.12,.35), (2.66,2.47,.7))
    p('Body', lime, (.33,.26,.81), (2.09,2.25,.45))
    p('Body', green, (0,-.52,1.94), (1.09,1.05,2.51))
    for i in range(5):
        p('Body', GOLD, (0,-1.07,.99+i*.37), (.85,.13,.29))
    for s in (-1,1):
        joint = 'Wing'+('L' if s<0 else 'R')
        f.bone(joint,(s*.42,-.48,2.25))
        p(joint, green, (s*.89,-.47,2.64), (1.11,.49,1.9), (0,18*s,0))
        p(joint, GOLD, (s*1.1,-.74,2.87), (.59,.09,.81), (0,18*s,0))
        p(joint, DARK, (s*1.13,-.799,2.84), (.29,.07,.45))
    p('Head', lime, (0,-1.11,3.22), (1.83,1.47,1.19))
    face(f,-1.86,3.45,.52,1.36)
    p('Head', GOLD, (0,-1.53,2.88), (1.79,.95,.35))
    pair(f,'Head',WHITE,.52,-1.94,2.65,(.16,.16,.45))
    p('Head',RED,(0,-2.21,2.77),(.17,.63,.11))
    f.bone('Tail', (1,.42,.71))
    p('Tail', green, (1.66,.93,.62), (1.47,.6,.52), (0,0,29))
    p('Tail', GOLD, (2.34,1.26,.92), (.53,.45,.68), (0,-19,0))
    return f


REGIONS = {'Desert': [lizard, scorpion, fennec, camel, cobra]}

def generate_region(root, module_dir, region, bounds, preview):
    import json
    from farm_assets import build_one
    manifest = root / 'manifest.json'
    data = json.loads(manifest.read_text(encoding='utf-8')) if manifest.exists() else {'assets': []}
    records = {item['name']: item for item in data['assets']}
    for create in REGIONS[region]:
        name = create.__name__.title().replace('_','')
        item = build_one(root, module_dir, name, 'animals', create, bounds, preview)
        item.update(version=1, biome=region)
        records[name] = item
        data['assets'] = list(records.values())
        manifest.write_text(json.dumps(data, indent=2, ensure_ascii=False) + '\n', encoding='utf-8')

def bird(name, coat, accent, beak, bill=.58, neck=0, bat=False):
    f = Figure(name, (0,0,1.07), (0,-.46,1.68+neck))
    p = f.part
    p('Body',coat,(0,.12,1.1),(1.48,1.51,1.41))
    p('Body',accent,(0,-.62,1.06),(1.18,.19,1.04))
    if neck:
        p('Body',coat,(0,-.49,1.75+neck/2),(.51,.56,neck+.92))
    p('Head',coat,(0,-.57,2.08+neck),(1.42,1.21,1.21))
    face(f,-1.196,2.23+neck,.412)
    p('Head',beak,(0,-1.12-bill/2,1.922+neck),(.71,bill,.36))
    f.bone('Tail',(0,.79,1.21))
    p('Tail',coat,(0,1.24,1.4),(.96,1.06,.4),(19,0,0))
    for s,side in [(-1,'L'),(1,'R')]:
        j = 'Hind'+side
        f.bone(j,(s*.36,0,.64))
        p(j,beak,(s*.36,0,.343),(.18,.16,.56))
        p(j,beak,(s*.36,-.13,.12),(.43,.67,.24))
        wing = 'Wing'+side
        f.bone(wing,(s*.68,0,1.54))
        if bat:
            for i in range(4):
                p(wing,accent if i%2 else coat,(s*(.87+.51*i),.1,1.78+i*.15),
                  (.57,.58,1.21-.13*i),(0,24*s,0))
            p(wing,coat,(s*1.72,.06,2.47),(2.41,.59,.28),(0,-9*s,0))
        else:
            p(wing,coat,(s*.82,.23,1.22),(.43,1.53,.91),(19,0,0))
            p(wing,accent,(s*.94,.56,1.22),(.27,1.14,.41),(19,0,0))
    return f


def bat():
    f=bird('Bat','492375','af34dd',PINK,.26,bat=True)
    pair(f,'Head','512378',.48,-.46,2.92,(.46,.45,.79),15)
    pair(f,'Head',WHITE,.2,-1.32,1.66,(.122,.14,.33))
    pair(f,'Head',PINK,.53,-.71,2.96,(.24,.08,.48),15)
    return f


def ghost_cat():
    f=runner('GhostCat','a0f9ee',WHITE,'9063ff',.83,0)
    p=f.part
    for s in (-1,1):
        for i in range(2):
            p('Head','5766da',(s*.82,-1.89,1.67+i*.18),(.69,.09,.07),(0,s*(9-i*17),0))
    for i in range(4):
        p('Tail', ['80f6ff','40cdec','8e8aff','c88fff'][i],(.19*i,1.42+.21*i,1.64+.41*i),
          (.72-i*.119,.69,.63),(-16,11,0))
    p('Body','8338e5',(0,-.73,1.36),(1.6,.35,1.39))
    p('Body',JADE,(0,-.96,.92),(.45,.3,.45),(0,45,0))
    return f


def raven():
    f=bird('Raven','282349','4a4791','f19e31',.91)
    f.part('Head','121227',(0,-1.98,1.84),(.69,.33,.49))
    pair(f,'Head','676096',.41,-1.21,2.49,(.57,.14,.141),-16)
    f.part('Head',DARK,(.12,-.24,2.68),(.42,.92,.27),(25,0,0))
    f.part('Tail','463f69',(0,1.83,1.53),(.48,.85,.22),(16,0,0))
    return f


def wolf():
    f=runner('Wolf','627293',WHITE,DARK,.81,.69)
    for i in range(3):
        pair(f,'Body','344363',.79,-.64+i*.34,1.57,(.46,.62,1.2-i*.23),22)
    pair(f,'Head','2e3254',.54,-1.84,2.29,(.55,.14,.12),-19)
    pair(f,'Head',WHITE,.36,-2.05,1.32,(.13,.12,.35))
    f.part('Body',RED,(0,-.33,1.36),(1.74,.23,1.28))
    return f


def tall(name,coat,muzzle,mane):
    f=Figure(name,(0,0,2.01),(0,-1.48,3.28))
    f.legs(.68,1.08,1.76,.41,coat,DARK,muzzle)
    p=f.part
    p('Body',coat,(0,.12,2.21),(1.92,3.18,1.53))
    p('Body',coat,(0,-1.31,3.03),(1.2,1.12,1.94),(23,0,0))
    p('Head',coat,(0,-1.92,3.8),(1.52,1.58,1.41))
    p('Head',muzzle,(0,-2.74,3.39),(1.36,1.04,.84))
    pair(f,'Head',DARK,.39,-3.28,3.51,(.18,.114,.16))
    pair(f,'Head',coat,.56,-1.76,4.52,(.33,.42,.62),16)
    face(f,-2.73,3.99,.45,1.14)
    f.bone('Tail',(0,1.64,2.53))
    p('Tail',mane,(0,2.11,2.16),(.53,1.12,.68),(-41,0,0))
    return f


def spectral_horse():
    f=tall('SpectralHorse','413176','7966d9',JADE)
    for i in range(6):
        f.part('Body',JADE if i%2 else '65fafa',(0,-1.11+i*.24,4.26-i*.26),
               (.66,.81,.92),(37,0,0))
    for i in range(3):
        pair(f,'Body','99fff1',.976,-.52+i*.6,2.23,(.15,.24,1.18),(i-1)*7)
    f.part('Tail','61f4ff',(0,2.69,1.76),(.67,1.18,.61),(-12,0,0))
    f.part('Head',JADE,(0,-2.55,4.47),(.64,.37,.62),(0,45,0))
    return f


def machine(f, light):
    p=f.part
    for s in (-1,1):
        p('Head','192842',(s*.463,-1.927,2.1),(.72,.16,.43))
        p('Head',light,(s*.463,-2.025,2.1),(.47,.09,.175))
        p('Body','1c2d44',(s*.79,.21,1.3),(.19,.96,.65))
        for i in range(3):
            p('Body',light,(s*.9,-.09+i*.31,1.31),(.12,.16,.36))
    return f


def robot_mouse():
    f=machine(runner('RobotMouse','b3cced','68749e',DARK,0,0),PINK)
    pair(f,'Head','829bec',.773,-1.09,2.57,(.97,.32,.97))
    pair(f,'Head',PINK,.78,-1.29,2.61,(.62,.11,.62))
    f.part('Tail','566493',(0,1.93,1.67),(.13,1.82,.14))
    f.part('Tail',PINK,(0,2.85,1.67),(.34,.4,.33))
    return f


def robot_cat():
    f=machine(runner('RobotCat','3653fd','daeafb','424e85',.82,.27),JADE)
    f.part('Head',JADE,(0,-1.83,2.43),(.37,.16,.33),(0,45,0))
    pair(f,'Head','76fbff',.91,-1.899,1.67,(.68,.08,.11),9)
    f.part('Tail',JADE,(0,2.48,2.42),(.33,.31,.33))
    return f


def robot_dog():
    f=machine(runner('RobotDog','ff9222','fffdfa','223351',0,.26),'ffdf08')
    pair(f,'Head','384761',.91,-1.19,1.98,(.48,.91,1.37),-9)
    pair(f,'Head','c2cfdb',1.19,-1.23,2.14,(.15,.63,.59))
    f.part('Body','4e557a',(0,.4,2),(.86,1.22,.32))
    f.part('Body','ff561f',(0,.42,2.33),(.53,.56,.38))
    return f


def mech_spider():
    f=Figure('MechSpider',(0,0,1.11),(0,-.93,1.22))
    p=f.part
    p('Body','41256a',(0,.54,1.34),(2.05,2.12,1.48))
    p('Body','d944e2',(0,.6,2.12),(1.74,1.32,.25))
    p('Head',DARK,(0,-.79,1.22),(1.91,1.16,1.29))
    for i in range(4):
        p('Head',RED if i in (1,2) else GOLD,(-.66+.44*i,-1.43,1.29),(.28,.12,.41))
        for s,side in [(-1,'L'),(1,'R')]:
            joint='Hind'+side+str(i)
            y=-1.17+i*.81
            f.bone(joint,(s*.76,y,1.33))
            p(joint,'6e5398',(s*1.59,y,1.66),(1.81,.39,.33),(0,-25*s,0))
            p(joint,'de47fa',(s*2.46,y,2.03),(.49,.46,.49))
            p(joint,'334268',(s*2.61,y,1.02),(.31,.32,2.04))
    pair(f,'Head','ccdeff',.51,-1.51,.77,(.24,.39,.6))
    return f


def robot_dragon():
    f=tall('RobotDragon','2371c7','88a1c7',DARK)
    p=f.part
    for s,side in [(-1,'L'),(1,'R')]:
        joint='Wing'+side
        f.bone(joint,(s*.79,.22,2.67))
        for i in range(3):
            p(joint,'31eced' if i==1 else '19336e',(s*(1.39+.66*i),.48+i*.29,3.07+i*.51),
              (1.04,1.97-i*.26,.32),(0,-37*s,0))
        p(joint,'f79c17',(s*2.61,1.22,4.17),(.94,.92,.48),(0,-37*s,0))
    pair(f,'Head',GOLD,.57,-1.34,4.83,(.33,.44,1.18),13,37)
    p('Head',JADE,(0,-2.81,4.26),(1.21,.17,.16))
    p('Tail','24fefb',(0,2.97,1.79),(.34,1.57,.32))
    return f


REGIONS.update({'Haunted':[bat, ghost_cat, raven, wolf, spectral_horse],
                'Robotic':[robot_mouse, robot_cat, robot_dog, mech_spider, robot_dragon]})

def toucan():
    f=bird('Toucan',DARK,'ffda37','ff7817',1.53)
    f.part('Head',GOLD,(0,-1.91,2.14),(.72,1.52,.28))
    f.part('Head',DARK,(0,-2.58,1.94),(.77,.42,.72))
    pair(f,'Head','00f5ff',.57,-1.21,2.47,(.36,.11,.12),15)
    f.part('Tail',RED,(0,1.68,1.49),(.79,.56,.36))
    return f


def monkey():
    f=runner('Monkey','9c4720','ffbf70','6a3121',0,0)
    pair(f,'Head','ac5622',.96,-1.14,2.04,(.73,.49,.79))
    pair(f,'Head','ffba8c',1,-1.42,2.05,(.48,.13,.56))
    pair(f,'Head','ffbe66',.43,-1.8,2.03,(.69,.1,.7))
    for i,(y,z) in enumerate([(1.4,1.7),(1.84,1.9),(2.15,2.31),(2.14,2.84),(1.69,3),(1.43,2.71)]):
        f.part('Tail','884222' if i<5 else GOLD,(0,y,z),(.33,.56,.52))
    f.part('Head','542d26',(0,-1.07,2.59),(.52,.72,.44),(24,0,0))
    return f


def heavy(name, coat, chest, nose):
    f=Figure(name,(0,0,1.94),(0,-1.04,2.43))
    p=f.part
    p('Body',coat,(0,.16,1.87),(2.51,2.74,2.07))
    p('Body',chest,(0,-1.16,1.69),(1.79,.38,1.61))
    f.legs(.94,.92,1.55,.73,coat,nose)
    p('Head',coat,(0,-1.36,2.88),(2.31,1.84,1.98))
    p('Head',chest,(0,-2.38,2.54),(1.45,.68,.79))
    p('Head',nose,(0,-2.72,2.71),(.82,.21,.33))
    face(f,-2.306,3.18,.56,1.39)
    f.bone('Tail',(0,1.45,1.87))
    p('Tail',coat,(0,1.56,1.9),(.52,.47,.45))
    return f


def gorilla():
    f=heavy('Gorilla','302646','8290ae',DARK)
    pair(f,'Head',DARK,.56,-2.34,3.53,(1,.22,.29),-14)
    pair(f,'Head','54496c',1.22,-1.24,3.11,(.53,.34,.73))
    pair(f,'Body','473562',1.46,-.72,2.19,(1.13,1.52,1.45))
    for sign,j in [(-1,'ForeL'),(1,'ForeR')]:
        f.part(j,'302646',(sign*1.66,-1.14,1.14),(1,1.19,1.72))
        f.part(j,'726789',(sign*1.66,-1.41,.46),(1.12,1.43,.91))
    return f


def panther():
    f=runner('Panther','2a2140','634575',DARK,.47,.31)
    pair(f,'Head','7cfa31',.47,-1.89,2.17,(.41,.05,.13),-14)
    pair(f,'Body','4e3963',.764,.14,1.26,(.044,.66,.41))
    pair(f,'Body','50407d',.764,.83,1.63,(.044,.42,.42))
    pair(f,'Head',WHITE,.31,-2.07,1.31,(.13,.11,.32))
    f.part('Tail','291835',(0,2.52,2.65),(.31,.34,.83))
    return f


def tiger():
    f=runner('Tiger','ff8021',WHITE,'fff4ce',.49,.43)
    for i in range(3):
        pair(f,'Body',DARK,.76,-.53+i*.68,1.54,(.05,.27,.8 if i%2==0 else 1.13))
        f.part('Body',DARK,(0,-.53+i*.68,1.93),(1.54,.27,.061))
        f.part('Tail',DARK,(0,1.34+i*.33,1.68+i*.19),(.46,.13,.45),(29,0,0))
    pair(f,'Head',WHITE,.75,-1.61,1.54,(.53,.42,.57),31)
    pair(f,'Head',DARK,.76,-1.82,2.15,(.21,.084,.14),21)
    f.part('Head',DARK,(0,-1.81,2.41),(.27,.09,.33))
    return f


def fish(name, coat, fin):
    f=Figure(name,(0,0,.9),(0,-1.16,1.08))
    p=f.part
    p('Body',coat,(0,.23,.94),(1.66,2.73,1.62))
    p('Body',WHITE,(0,.07,.21),(1.42,2.74,.42))
    p('Head',coat,(0,-1.33,1.02),(1.69,1.29,1.44))
    face(f,-2,1.26,.54,1.08)
    pair(f,'Head',INK,.83,-1.53,1.29,(.14,.31,.29))
    for s,side in [(-1,'L'),(1,'R')]:
        joint='Wing'+side
        f.bone(joint,(s*.77,-.57,.94))
        p(joint,fin,(s*1.23,-.13,.89),(1.11,1.06,.24),(0,s*19,s*29))
    f.bone('Tail',(0,1.48,1.01))
    p('Tail',coat,(0,1.86,1.07),(.84,1.08,.92))
    for s in (-1,1):
        p('Tail',fin,(0,2.57,1.2+s*.55),(.35,1.04,.68),(s*39,0,0))
    p('Head',INK,(0,-2.012,.78),(.73,.14,.09))
    return f


def koi():
    f=fish('Koi',WHITE,'ff9028')
    f.part('Head',RED,(0,-1.43,1.748),(.89,.88,.09))
    pair(f,'Body','ff4323',.828,.38,1.03,(.064,1.06,1.17))
    f.part('Body',RED,(0,.41,1.75),(1.69,1.06,.085))
    f.part('Body',GOLD,(0,.69,1.98),(.16,1.24,.61),(19,0,0))
    pair(f,'Head',GOLD,.48,-2.22,.69,(.12,.77,.12),23,17)
    return f


def panda():
    f=heavy('Panda',WHITE,WHITE,DARK)
    pair(f,'Head',DARK,.55,-2.29,3.11,(.76,.11,.84),-26)
    pair(f,'Head',DARK,.94,-1.34,3.92,(.81,.74,.71),14)
    f.part('Body',DARK,(0,-.68,1.95),(2.63,.92,2.14))
    for s,j in [(-1,'ForeL'),(1,'ForeR')]:
        f.part(j,DARK,(s*.94,-.92,.92),(.81,.81,1.43))
    f.part('Head','60ba1b',(.69,-2.74,2.35),(.16,.17,1.48),(0,59,0))
    f.part('Head','9def2d',(1.21,-2.74,2.94),(.53,.18,.33),(0,34,0))
    return f


def crane():
    f=bird('Crane',WHITE,DARK,GOLD,1.24,.98)
    f.part('Head',RED,(0,-.59,3.69),(.94,.89,.32))
    f.part('Head',DARK,(0,-2.35,2.9),(.5,.28,.21))
    pair(f,'Head',DARK,.57,-.94,3.06,(.37,.74,.36))
    f.part('Tail',DARK,(0,1.75,1.66),(.88,.79,.44),(21,0,0))
    return f


def kitsune():
    f=runner('Kitsune','fff3d5',WHITE,RED,1.03,.56)
    for i in (-2,-1,1,2):
        f.part('Tail',WHITE,(i*.58,1.94,2.03-abs(i)*.11),(.59,1.79,.59),(32,0,-i*21))
        f.part('Tail',RED,(i*.76,2.38,2.49-abs(i)*.11),(.57,.61,.57),(32,0,-i*21))
    pair(f,'Head',RED,.58,-1.87,1.812,(.49,.067,.12),-16)
    f.part('Head',RED,(0,-1.84,2.31),(.25,.13,.25),(0,45,0))
    f.part('Body',GOLD,(0,-.72,1.48),(1.61,.21,1.12))
    return f


def eastern_dragon():
    f=tall('EasternDragon','00a19a','ffe987','fc3449')
    for i in range(5):
        f.part('Body',GOLD,(0,-.89+i*.54,3.04),(.52,.4,.61),(31,0,0))
    pair(f,'Head',RED,.82,-1.97,3.91,(.39,1.42,1.24),15,27)
    pair(f,'Head',GOLD,.59,-1.48,4.88,(.26,.39,1.33),19,24)
    pair(f,'Head',GOLD,.83,-1.14,5.06,(.61,.39,.19),15)
    pair(f,'Head',WHITE,1.09,-3.07,3.39,(1.47,.16,.13),-15)
    f.part('Tail','00a19a',(0,2.89,2.13),(.63,1.31,.66),(31,0,0))
    pair(f,'Tail',RED,.26,3.38,2.72,(.36,.82,1.14),22,18)
    return f


REGIONS.update({'Jungle':[toucan,monkey,gorilla,panther,tiger],
                'Sakura':[koi,panda,crane,kitsune,eastern_dragon]})

def crab():
    f=Figure('Crab',(0,0,.61),(0,-.53,.91))
    p=f.part
    p('Body','ed3325',(0,.11,.78),(2.46,1.78,1.02))
    p('Head','ff7024',(0,-.81,.8),(1.86,.48,.79))
    p('Head','ffd89a',(0,-1.05,.56),(1.44,.13,.32))
    pair(f,'Head',RED,.64,-.68,1.49,(.24,.22,.74))
    pair(f,'Head',WHITE,.64,-.69,1.89,(.57,.59,.55))
    face(f,-1,1.89,.64)
    for s,side in [(-1,'L'),(1,'R')]:
        for i in range(4):
            j='Hind'+side+str(i)
            y=-.56+i*.48
            f.bone(j,(s*.99,y,.74))
            p(j,'f6561a',(s*1.43,y,.69),(.81,.21,.24),(0,13*s,0))
            p(j,'ce3027',(s*1.83,y,.35),(.23,.24,.7))
        j='Fore'+side
        f.bone(j,(s*.94,-.47,.87))
        p(j,RED,(s*1.61,-.93,1.29),(.52,.59,1.64),(0,48*s,0))
        p(j,'ff542c',(s*2.24,-1.28,1.82),(1.23,.78,.91))
        for d in (-1,1):
            p(j,RED,(s*2.24+.34*d,-1.26,2.39),(.38,.59,.73),(0,-11*d,0))
    return f


def octopus():
    f=Figure('Octopus',(0,0,.67),(0,-.22,1.64))
    p=f.part
    p('Body','ab31b7',(0,.14,.69),(1.84,1.71,.81))
    p('Head','e553ca',(0,.04,1.83),(2.42,2.11,2.07))
    p('Head','fa7bce',(0,.04,2.97),(1.74,1.56,.33))
    face(f,-1.041,1.88,.69,1.44)
    p('Head','fa9dd7',(0,-1.17,1.48),(.61,.48,.53))
    p('Head','6c2156',(0,-1.41,1.5),(.31,.07,.22))
    for s,side in [(-1,'L'),(1,'R')]:
        for i in range(4):
            j='Hind'+side+str(i)
            y=1.22-i*.78
            x=(.74 if i in (0,3) else 1.43)*s
            f.bone(j,(x*.54,y*.55,.64))
            p(j,'df43bd',(x,y,.44),(.94,.79,.82))
            p(j,'fc76cf',(x+s*.49,y,.24),(.77,.67,.48))
            p(j,'ffd8eb',(x+s*.69,y-.36,.21),(.25,.11,.19))
    return f


def dolphin():
    f=fish('Dolphin','378af1','1759b4')
    f.part('Head','5cc3ff',(0,-2.34,.89),(.79,1.04,.37))
    f.part('Head',WHITE,(0,-2.38,.64),(.78,1.04,.16))
    f.part('Body','006be6',(0,.86,2.01),(.39,.91,.91),(32,0,0))
    f.part('Body','b5efff',(0,-.76,1.52),(1.71,.43,.52))
    return f


def shark():
    f=fish('Shark','4f7396','375692')
    f.part('Body','42547c',(0,.43,2.23),(.32,1.08,1.36),(24,0,0))
    f.part('Head',DARK,(0,-2.02,.71),(1.53,.21,.64))
    for i in range(5):
        f.part('Head',WHITE,(-.53+i*.27,-2.15,.94 if i%2 else .56),(.19,.12,.27))
    for i in range(3):
        pair(f,'Body',DARK,.851,-.65+i*.27,1.04,(.08,.087,.69),0,-17)
    return f


def whale():
    f=fish('Whale','2150b2','49b1f6')
    f.part('Head','2150b2',(0,-1.28,1.42),(2.37,1.37,1.46))
    f.part('Body','2150b2',(0,.37,1.36),(2.37,2.07,1.52))
    f.part('Head',WHITE,(0,-1.47,.53),(2.32,1.19,.71))
    f.part('Head',DARK,(0,-2.091,.82),(1.42,.089,.12))
    pair(f,'Head','67cfff',.78,-2.02,1.1,(.39,.14,.14))
    f.part('Head','48c6ef',(0,-.91,2.56),(.23,.23,.99))
    pair(f,'Head','4ddfff',.39,-.91,3.13,(.73,.28,.26),-21)
    pair(f,'Head','97efff',.72,-.91,2.78,(.23,.19,.36))
    return f


def penguin():
    f=bird('Penguin','182e54',WHITE,'ff9215',.5)
    pair(f,'Head',WHITE,.39,-1.16,2.13,(.61,.13,.89),10)
    f.part('Body',RED,(0,-.04,1.58),(1.77,1.54,.26))
    f.part('Body',RED,(.49,-.81,1.27),(.38,.19,.91),(0,-14,0))
    f.part('Body',GOLD,(.54,-.93,1.05),(.39,.11,.16))
    return f


def seal():
    f=fish('Seal','969bbe','61658a')
    f.part('Head',MILK,(0,-1.98,.89),(1.22,.33,.54))
    f.part('Head',DARK,(0,-2.17,1.07),(.42,.19,.21))
    for i in range(2):
        pair(f,'Head',DARK,.81,-2.07,.74+i*.14,(.76,.081,.052),18-i*26)
    pair(f,'Body','666f97',.83,.32,1.3,(.08,.56,.44))
    return f


def reindeer():
    f=tall('Reindeer','a6502b','f6dca4','6f3822')
    p=f.part
    p('Head','ff2027',(0,-3.37,3.51),(.59,.43,.46))
    for s in (-1,1):
        p('Head','ffb53d',(s*.89,-1.64,5.01),(.24,.31,1.68),(0,29*s,0))
        p('Head','ffe494',(s*1.28,-1.66,5.21),(1.16,.32,.22))
        p('Head','ffe494',(s*1.77,-1.66,5.54),(.21,.33,.76))
        for i in range(3):
            p('Body',MILK,(s*.96,.12+i*.5,2.42+i%2*.22),(.08,.23,.23))
    p('Body','00b268',(0,-1.59,3.56),(1.35,1.26,.33))
    return f


def polar_bear():
    f=heavy('PolarBear',WHITE,'abdef9',DARK)
    pair(f,'Head',WHITE,.79,-1.44,3.84,(.59,.53,.71),9)
    pair(f,'Head','4982ba',.79,-1.74,3.94,(.34,.11,.35))
    f.part('Body','0083cf',(0,-.82,2.03),(2.66,.53,1.84))
    f.part('Body','0fd6ff',(1.27,-.67,1.55),(.36,1.39,.41),(19,0,0))
    return f


def mammoth():
    f=heavy('Mammoth','914225','6b3024','421f29')
    p=f.part
    pair(f,'Head','733522',1.39,-1.15,2.77,(1.2,.69,1.69),14)
    pair(f,'Head','f0875b',1.59,-1.49,2.77,(.76,.19,1.16),14)
    p('Head','a45525',(0,-2.75,2.14),(.67,.71,1.81))
    p('Head','804125',(0,-3.21,1.34),(.62,1.24,.61))
    p('Head','b87143',(0,-3.74,1.53),(.69,.39,.74))
    for i in range(4):
        p('Head','6e3422',(-.87+i*.58,-2.06,3.92),(.63,.83,.66-i%2*.22))
    pair(f,'Head','ffedb9',.89,-2.69,2.08,(.39,1.21,.44),0,-8)
    pair(f,'Head',WHITE,.89,-3.46,2.42,(.34,1.05,.35),0,-43)
    return f


REGIONS.update({'Ocean':[crab,octopus,dolphin,shark,whale],
                'Snow':[penguin,seal,reindeer,polar_bear,mammoth]})
