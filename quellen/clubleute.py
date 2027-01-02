"""Die besonderen Gäste im Club: Leopold von Schnöselburg, Vivi Vibes und der Bärtige vom Sofa (Pflichtenheft, Kapitel 12 und 21).
Aufruf: blender -b --python-exit-code 1 -P clubleute.py -- ORDNER [NAME,NAME]"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
WAHL = sys.argv[sys.argv.index('--') + 2].split(',') if len(sys.argv) > sys.argv.index('--') + 2 else None
del sys.argv[sys.argv.index('--') + 2:]
from figuren import *


def armband(b, s, d, r, hoch, col):
    """Ring um den Unterarm, d Meter von der Schulter"""
    v = 1 if s == 'Left' else -1
    x = v * (.19 * b.sx + d)
    b.loft([((x - v * hoch / 2, 0, 1.45), r, r * 1.04, s + 'LowerArm'), ((x + v * hoch / 2, 0, 1.45), r * .98, r * 1.02, s + 'LowerArm')], col, Z, Y, n=10)
    return x


# ---------- Leopold ----------

def leopold_extra(b):
    """Polohemd mit hochgestelltem Kragen, Wappen, dicke Uhr, Siegelring, Schlüssel am Gürtel."""
    g, rosa, innen = 'UpperChest', farbe('#e89ab0'), farbe('#f7c6d2')
    # Der Kragen steht bis zu den Ohren, vorn klafft er auseinander
    n = 16
    winkel = [math.radians(28 + (360 - 56) * i / (n - 1)) for i in range(n)]
    ring = lambda r, z, w: [Vector((math.sin(a) * r, .012 - math.cos(a) * r * .95, z + w * (.5 + .5 * math.cos(a)))) for a in winkel]
    for i in range(n - 1):
        for r0, r1, z0, z1, col in ((.086, .108, 1.478, 1.580, rosa), (.084, .101, 1.478, 1.580, innen)):
            u, o = ring(r0, z0, 0), ring(r1, z1, -.018)
            m = (u[i] + u[i + 1] + o[i] + o[i + 1]) / 4
            aus = Vector((m.x, m.y - .012, 0)).normalized() * (1 if col is rosa else -1)
            b.plaettchen([u[i], u[i + 1], o[i + 1], o[i]], aus, col, g)
    # Obere Kante hell abgesetzt
    o = ring(.1085, 1.578, -.018)
    for a, c in zip(o, o[1:]):
        d = c - a
        b.kasten((a + c) / 2, (d.length * 1.1, .010, .010), '#f0ead8', g, rot=rot('z', math.degrees(math.atan2(d.y, d.x))))
    # Knopfleiste, zwei Knöpfe offen
    b.band([(1.32, 0, .004), (1.38, 0, .004), (1.44, 0, .004)], .032, .006, ton('#e89ab0', .82))
    for z in (1.335, 1.37):
        b.punkt(z, 0, .007, farbe('#f2efe8'), 6, .010)
    # Wappen: goldener Hirsch, grob
    b.platte(1.345, 34, (.040, .046, .006), farbe('#24314f'), 0, .004)
    b.platte(1.338, 34, (.018, .014, .006), farbe('#e0b84a'), 0, .008)
    for v in (-1, 1):
        b.platte(1.355, 34 + v * 3.2, (.005, .022, .006), farbe('#e0b84a'), v * 24, .008)
    # Uhr links, Freundschaftsbändchen aus dem Segelurlaub rechts
    x = armband(b, 'Left', .455, .040, .022, '#e0b84a')
    b.loft([((x, -.004, 1.488), .020, .020, 'LeftLowerArm'), ((x, -.004, 1.502), .019, .019, 'LeftLowerArm')], '#e0b84a', X, Y, n=10)
    b.loft([((x, -.004, 1.500), .015, .015, 'LeftLowerArm'), ((x, -.004, 1.5045), .014, .014, 'LeftLowerArm')], '#24314f', X, Y, n=10)
    armband(b, 'Right', .458, .0385, .008, '#c0342a')
    armband(b, 'Right', .440, .0390, .008, '#24314f')
    # Autoschlüssel hängt gut sichtbar heraus
    q = b.auf(.900, 50, .024)
    b.ring(q + Vector((0, 0, .026)), rot('x', 90), .014, .003, '#c9ced6', 'Hips', 8)
    b.kasten(q, (.030, .012, .044), '#17171d', 'Hips', rot=rot('z', 40), spitz=(.8, .9))
    b.kasten(q + Vector((.002, -.007, .006)), (.012, .006, .012), '#c9ced6', 'Hips', rot=rot('z', 40))


def leopold_kopf(b, vorn, ar):
    """Sonnenbrille in den gegelten Haaren, Grübchen im Kinn."""
    g, c = 'Head', '#17171d'
    R = rot('x', 38)
    m = Vector((0, -.088, 1.908))
    for v in (1, -1):
        # Gläser mit Rahmen, oben auf den Haaren
        um = [m + R @ Vector((v * x, .012 * abs(x / .08) ** 2, z)) for x, z in ((.012, .012), (.030, .021), (.060, .021), (.080, .014), (.084, -.002), (.076, -.018), (.056, -.026), (.034, -.024), (.017, -.010))]
        glieder(b, um + um[:2], [.0042] * 11, R @ Y, c, g, 5, kappen=(False, False))
        b.klasse = fein.GLAS
        b.plaettchen(um, R @ -Y, '#3a2848', g)
        b.klasse = None
        strich(b, [m + R @ Vector((v * .040 + x, -.0015, z)) for x, z in ((-.010, -.014), (.008, .013))], .006, R @ -Y, '#8a6a9a', g, spitz=False)
        glieder(b, [um[3], (v * .108, -.050, 1.892), (v * .121, .030, 1.858), (v * .118, .062, 1.836)], [.0038] * 4, Z, '#c9a45a', g, 5)
    glieder(b, [m + R @ Vector((x, -.002, z)) for x, z in ((-.013, .010), (0, .014), (.013, .010))], [.0036] * 3, R @ Y, '#c9a45a', g, 5)
    b.kasten((0, vorn + .006, 1.592), (.006, .008, .016), ton(b.p['haut'], .74), g)


# ---------- Vivi ----------

def vivi_extra(b):
    """Silberne Jacke mit Nähten, Halsband, Umhängetäschchen, Leuchtstreifen an den Ärmeln."""
    g = 'UpperChest'
    b.loft([((0, .004, 1.530), .066, .062, g), ((0, .005, 1.546), .065, .061, g)], '#17171d')
    b.kasten((0, -.062, 1.530), (.018, .008, .020), '#ff5fb0', g, rot=rot('y', 45))
    # Kragen der Jacke steht ab
    for v in (1, -1):
        b.band([(1.33, v * 25, .030), (1.42, v * 32, .030), (1.480, v * 58, .024), (1.505, v * 100, .022), (1.512, v * 150, .022)], .052, .010, ton('#c9ced6', .80))
        b.band([(1.34, v * 48, .026), (1.12, v * 50, .026)], .010, .004, farbe('#ff5fb0'))
    # Aufdruck auf dem Shirt: ein Daumen nach oben, grob
    b.platte(1.245, 2, (.040, .040, .006), farbe('#ff5fb0'), 0, .004)
    b.platte(1.282, 6, (.016, .040, .006), farbe('#ff5fb0'), -14, .004)
    b.platte(1.245, -10, (.014, .046, .006), farbe('#f2efe8'), 0, .004)
    for s, v in (('Left', 1), ('Right', -1)):
        for d in (.13, .36):
            x = v * (.19 * b.sx + d)
            k = .058 if d < .2 else .047
            b.loft([((x - v * .006, 0, 1.45), k, k * 1.05, s + ('UpperArm' if d < .2 else 'LowerArm')), ((x + v * .006, 0, 1.45), k, k * 1.05, s + ('UpperArm' if d < .2 else 'LowerArm'))], '#ff5fb0' if d < .2 else '#4ac8e0', Z, Y, n=8)
    # Handytasche quer über der Brust
    c = '#ff5fb0'
    b.band([(1.488, -100, .026), (1.440, -58, .032), (1.32, -20, .030), (1.18, 18, .030), (1.06, 52, .034), (.99, 74, .038)], .014, .005, ton(c, .7))
    q = b.auf(.935, 80, .040)
    b.kasten(q, (.036, .110, .120), c, 'Hips', spitz=(.8, .92))
    b.kasten(q + Vector((.020, 0, .010)), (.008, .040, .040), '#f2efe8', 'Hips', rot=rot('x', 45))


def vivi_kopf(b, vorn, ar):
    """Wimpern, Glitzer unter den Augen, Knopf im Ohr, zwei Haarspangen."""
    g = 'Head'
    for v in (1, -1):
        for i in range(4):
            b.zacke((v * (.030 + i * .012), vorn - .020, 1.772 + .002 * (i % 2)), (v * (i - .8) * .35, -1, .7), .0035, .015, '#17171d', g, 3)
        for i in range(3):
            b.kasten((v * (.036 + i * .014), vorn - .002 + i * .003, 1.712 + (i % 2) * .008), (.007, .004, .007), ('#fff2c0', '#8ae8ff', '#ffd0ea')[i], g, rot=rot('y', 45))
        b.kasten((v * .098, -.076, 1.822 - .012 * (v < 0)), (.012, .040, .012), ('#4ac8e0', '#f0d050')[v > 0], g, rot=rot('x', 24, 'z', -v * 30))
    b.kugel((.120, .006, 1.722), .012, '#f2efe8', g, 6, 4)


# ---------- Der Bärtige ----------

def baertiger_extra(b):
    """Grobstrickpulli mit Brandlöchern und Krümeln, eine Kippe hinter keinem Ohr mehr."""
    wolle = b.p['fest']
    for v in (1, -1):
        b.zopf([b.auf(1.40 - i * .055, v * 22, .018) for i in range(8)], farbe(wolle), ton(wolle, 1.45), wolle, .9, .028)
    b.loft([((0, .006, 1.482), .088, .082, 'UpperChest'), ((0, .010, 1.530), .080, .076, 'UpperChest')], ton(wolle, .70))
    random.seed(5)
    for i in range(7):
        b.punkt(random.uniform(1.06, 1.36), random.uniform(-40, 40), random.uniform(.004, .008), farbe(('#e0c070', '#15100c')[i % 2]), 5, .012)


def baertiger_kopf(b, vorn, ar):
    """Dicke Strickmütze bis über die Ohren, der Bart wuchert bis auf die Brust."""
    g, c, bart = 'Head', '#8a3a30', b.p['bartfarbe']
    b.loft([((0, .018, 1.782), .134, .134, g, .3), ((0, .016, 1.826), .133, .133, g, .3), ((0, .016, 1.880), .118, .118, g, .3), ((0, .018, 1.924), .086, .086, g, .3), ((0, .022, 1.948), .040, .042, g, .3)], c, n=16)
    b.loft([((0, .018, 1.776), .143, .143, g, .3), ((0, .017, 1.822), .143, .143, g, .3)], ton(c, 1.6), n=16)
    for i in range(16):
        a = math.tau * (i + .5) / 16
        b.kasten((math.sin(a) * .143, .018 - math.cos(a) * .143, 1.799), (.010, .008, .046), ton(c, 1.1), g, rot=rot('z', math.degrees(a)))
    random.seed(8)
    # Fransen, die unter der Mütze heraushängen
    for i in range(15):
        a = math.radians(-105 + 210 * i / 14)
        q = Vector((math.sin(a) * .118, .024 + math.cos(a) * .112, 1.785))
        b.zacke(q, (math.sin(a) * .25, math.cos(a) * .25, -1), .020, .16 + random.uniform(-.03, .05), ton(bart, (1.0, 1.4, .75)[i % 3]), g, 4)
    for i in range(22):
        t = i / 21 - .5
        q = Vector((t * .17, vorn + .030 + abs(t) * .11, 1.628 - .012 * (i % 2)))
        b.zacke(q, (t * .5, -.42, -1), .018, .100 + .040 * (1 - abs(t) * 2) + random.uniform(-.012, .012), ton(bart, (1.0, 1.35, .75)[i % 3]), g, 4)
    for v in (1, -1):
        for i in range(3):
            b.zacke((v * (.010 + i * .013), vorn - .012, 1.668 - i * .003), (v * .9, -.25, -.7), .010, .034, ton(bart, (1.3, 1.0, .8)[i]), g, 4)


LEUTE = (
    N('leopold', 'm', 'dünn', '#e8b898', 'zurueck', '#c79a55', 'shirt', 'kurz', '#c9b48a', nr=6, fest='#e89ab0', muster='fest', saum=.90, schultern=1.02, unterteil='hochwasser', beinenden={1: .13, -1: .13}, strumpf='#e8b898', guertel='#6b4a2e', schnalle='#c9a45a',
      schuh='#6b4a2e', braue='#a07a40', nase=1.2, adamsapfel=True, hals=.010, extra=leopold_extra, kopf_extra=leopold_kopf, gesicht=dict(iris='#46607a', lid={1: .34, -1: .22}, blick={1: (0, -.004), -1: (0, -.004)}, braue_w={1: -12, -1: 6}, braue_z={1: .014, -1: .002}, mund='schief')),
    N('vivi', 'f', 'dünn', '#b87a58', 'lang', '#ff5fb0', 'jacke', 'lang', '#1c1c24', nr=3, fest='#c9ced6', muster='fest', unten='#2a2438', saum=1.02, ohrringe='#f0c24a', braue='#7a2a58', schuh='#f2efe8', schuhakzent='#ff5fb0', extra=vivi_extra, kopf_extra=vivi_kopf,
      gesicht=dict(auge={1: 1.10, -1: 1.10}, iris='#3fa89a', lid={1: .84, -1: .84}, blick={1: (0, .001), -1: (0, .001)}, braue_w={1: -10, -1: -10}, braue_z={1: .008, -1: .008}, mund='laecheln')),
    N('baertiger', 'm', 'normal', '#d99a78', 'kranz', '#3a2218', 'strick', 'lang', '#7a6a58', nr=4, fest='#7a5a3a', muster='fest', locker=True, bauch=.55, schultern=1.08, bart='voll', bartfarbe='#3a2218', nase=1.35, nasenfarbe='#c86a50', schuh='#4a342a', extra=baertiger_extra, kopf_extra=baertiger_kopf,
      gesicht=dict(lid={1: .02, -1: .02}, mund='offen')),
)

if __name__ == '__main__':
    for p in LEUTE:
        if not WAHL or p['name'] in WAHL:
            gast(p)
