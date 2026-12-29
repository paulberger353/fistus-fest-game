"""Erzeugt alle Requisiten in einer Datei. Aufruf: blender -b --python-exit-code 1 -P requisiten.py -- ZIELDATEI"""
import sys, os, math, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bau import *

ZIEL = sys.argv[sys.argv.index('--') + 1]
leeren()


def dreh(profil, col, n=10, mat='Farbe', b=None, m=(0, 0, 0), oben=True, unten=True):
    b = b or Bau()
    m = Vector(m)
    return b.loft([(m + Vector((0, 0, z)), r, r, None, 0, c if c else col) for z, r, c in [(*p, None)[:3] for p in profil]], col, n=n, mat=mat, oben=oben, unten=unten)


def flasche(name, glas, fluss, h=.30, r=.042):
    b = dreh([(.004, r * .9), (.012, r * .92), (h * .38, r * .92)], fluss, 10, 'Farbe')
    dreh([(0, r), (h * .56, r), (h * .70, r * .42), (h * .93, r * .36), (h * .935, r * .46), (h, r * .46)], glas, 10, 'Glas', b)
    b.loft([((0, 0, h * .16), r * 1.02, r * 1.02, None), ((0, 0, h * .44), r * 1.02, r * 1.02, None)], '#e9dfc4', n=10, oben=False, unten=False)
    b.objekt(name)

flasche('flasche_gruen', '#1f6b2c', '#2c5a1c')
flasche('flasche_braun', '#6b3510', '#4a240c')
b = dreh([(.004, .044), (.10, .044)], '#c46a12', 8)
dreh([(0, .050), (.17, .050), (.215, .020), (.29, .018), (.292, .024), (.31, .024)], '#e0c89a', 8, 'Glas', b)
b.objekt('schnaps')

b = dreh([(0, .030), (.110, .044), (.112, .047), (.120, .047)], '#c4161c', 12, oben=False)
dreh([(.006, .029), (.114, .043)], '#f3efe9', 12, b=b, oben=False)
dreh([(.090, .040), (.095, .040)], '#d99a2b', 12, b=b)
b.objekt('becher')

b = dreh([(0, .026), (.008, .033), (.112, .033), (.122, .027)], '#2456a8', 12)
dreh([(.120, .028), (.126, .028)], '#c9ced6', 12, b=b)
b.loft([((0, 0, .04), .0336, .0336, None), ((0, 0, .075), .0336, .0336, None)], '#e8ecf2', n=12, oben=False, unten=False)
b.objekt('dose')

b = dreh([(.006, .055), (.04, .072), (.07, .070)], '#1c7a4a', 10)
dreh([(0, .060), (.02, .062), (.055, .082), (.095, .070), (.125, .030), (.34, .028), (.345, .036), (.36, .036)], '#36c9a0', 10, 'Glas', b)
b.kasten((.085, 0, .135), (.018, .018, .11), '#1a1a22', rot=Matrix.Rotation(math.radians(38), 3, 'Y'))
b.objekt('bong')

b = dreh([(0, .075), (.030, .082), (.031, .066), (.012, .060)], '#1d1b22', 8)
random.seed(2)
for i in range(9):
    w = random.uniform(0, 6.28)
    r = Matrix.Rotation(w, 3, 'Z') @ Matrix.Rotation(math.radians(80), 3, 'X')
    b.kasten((math.cos(w) * .02, math.sin(w) * .02, .026 + i * .001), (.009, .009, .05), '#e7dcc6', rot=r)
b.objekt('aschenbecher')

b = Bau()
farben = ['#e2574c', '#4c9be2', '#f2c14e', '#6cc06a', '#d77fc4', '#f1ece2']
for i in range(46):
    w, d = random.uniform(0, 6.28), random.uniform(0, .13) ** 1.0
    b.kugel((math.cos(w) * d, math.sin(w) * d * .7, .006), .010, random.choice(farben), None, 7, 4, skal=(1, 1, .55))
b.objekt('pillen')

b = Bau()
b.zacke((0, 0, 0), (0, 0, 1), .07, .035, '#f7f6f2', n=9)
for i in range(4):
    b.kasten((.12 + i * .022, 0, .003), (.010, .12, .006), '#f7f6f2', rot=Matrix.Rotation(.3, 3, 'Z'), spitz=(.4, .95))
b.objekt('pulver')

b = Bau()
for i, (x, y, s) in enumerate(((0, 0, 1), (.05, .02, .8), (.02, -.05, .65))):
    dreh([(0, .016 * s), (.05 * s, .012 * s)], '#e8d9bd', 7, b=b, m=(x, y, 0))
    dreh([(.045 * s, .040 * s), (.055 * s, .042 * s), (.085 * s, .026 * s), (.098 * s, .006)], '#7a3d1e', 8, b=b, m=(x, y, 0))
b.objekt('pilze')

b = Bau()
for i in range(7):
    b.kasten((0, -.36 + i * .12, .74), (1.9, .116, .05), ('#5b3320', '#643a25', '#55301e')[i % 3])
for x in (-.85, .85):
    for y in (-.34, .34):
        b.kasten((x, y, .36), (.08, .08, .72), '#40241a')
b.kasten((0, -.40, .66), (1.75, .03, .10), '#40241a')
b.objekt('tisch')

def box(name, h):
    b = Bau()
    b.kasten((0, 0, h / 2), (.62, .55, h), '#1c1a26', ch=.06)
    n = int(h / .55)
    for i in range(n):
        z = .32 + i * .56
        for r, t, c in ((.225, 0, '#3a3650'), (.19, .012, '#0f0e16'), (.10, .03, '#4b4468')):
            m = Vector((0, -.276 - t, z))
            b.loft([(m, r, r, None), (m + Vector((0, -.012, 0)), r * .92, r * .92, None)], c, X, Z, n=14)
        b.loft([(Vector((0, -.30, z)), .235, .235, None), (Vector((0, -.301, z)), .222, .222, None)], '#c23bff', X, Z, n=14, mat='Leuchten', oben=False, unten=False)
    b.objekt(name)
box('box_hoch', 2.3)
box('box_kurz', 1.2)

b = Bau()
R, N = .55, 20
for i in range(1, 13):
    t0, t1 = math.pi * (i - .5) / 13, math.pi * (i + .5) / 13
    tm = (t0 + t1) / 2
    k = max(6, int(N * math.sin(tm)))
    for j in range(k):
        a = 2 * math.pi * j / k
        n = Vector((math.sin(tm) * math.cos(a), math.sin(tm) * math.sin(a), math.cos(tm)))
        r = n.to_track_quat('Z', 'Y').to_matrix()
        g = random.choice(('#dfe6f5', '#b8c4e0', '#9aa6cc', '#ffffff', '#c9a8e8', '#8fd8e0'))
        b.kasten(n * R, (.145, .125, .03), g, rot=r, mat='Spiegel')
b.kugel((0, 0, 0), R * .985, '#4a4660', None, 20, 13)
b.objekt('discokugel')

b = Bau()
b.kasten((0, 0, .55), (3.4, .9, 1.1), '#221a33', ch=.04)
b.kasten((0, -.02, 1.13), (3.5, 1.0, .07), '#33264d')
for i in range(12):
    b.kasten((-1.5 + i * .273, -.462, .55), (.05, .02, .85), ('#ff3fae', '#35e0d0')[i % 2], mat='Leuchten')
for x in (-.85, .85):
    b.kasten((x, 0, 1.20), (.62, .56, .08), '#15131c')
    b.loft([((x, 0, 1.24), .22, .22, None), ((x, 0, 1.26), .22, .22, None)], '#2b2838', n=16)
    b.loft([((x, 0, 1.262), .07, .07, None), ((x, 0, 1.268), .07, .07, None)], '#ff9a3c', n=10, mat='Leuchten')
b.kasten((0, 0, 1.21), (.60, .56, .10), '#1d1a28')
for i in range(12):
    b.kasten((-.2 + (i % 4) * .13, -.16 + (i // 4) * .15, 1.27), (.03, .03, .03), random.choice(('#35e0d0', '#ff3fae', '#ffd34d')), mat='Leuchten')
b.objekt('djpult')

b = Bau()
b.kasten((0, .05, .22), (2.1, .85, .34), '#4a3a44', ch=.1)
b.kasten((0, .42, .58), (2.1, .26, .75), '#54424e', ch=.2)
for v in (1, -1):
    b.kasten((v * 1.05, .03, .40), (.24, .92, .62), '#4f3e49', ch=.25)
    b.kasten((v * .47, -.03, .44), (.92, .74, .16), '#5d4a56', ch=.12, spitz=(.94, .92))
b.objekt('sofa')

b = dreh([(0, .10), (.03, .10), (.04, .025), (.30, .025)], '#6b4a2a', 8)
dreh([(.27, .20), (.52, .11)], '#ffb347', 10, 'Leuchten', b, oben=False, unten=False)
b.objekt('lampe')

b = dreh([(0, .19), (.05, .205), (.10, .19), (.27, .195), (.29, .205), (.33, .205), (.35, .195), (.52, .19), (.57, .205), (.60, .19)], '#8c93a3', 14)
b.objekt('fass')

# Einfache Körper als Platzhalter bis zur endgültigen Grafik
flasche('flasche_radler', '#8a6a1c', '#c9a63a')
flasche('flasche_alkoholfrei', '#2a4f8a', '#3a6a9a')
flasche('gin', '#3a8a9c', '#bfe6ea', .27, .046)
b = dreh([(.004, .044), (.09, .044)], '#8a9a3a', 10)
dreh([(0, .048), (.12, .048), (.135, .038), (.15, .038)], '#cfe0c0', 10, 'Glas', b)
b.objekt('einmachglas')

for name, glas, h, r in (('flasche_gruen', '#1f6b2c', .30, .042), ('flasche_braun', '#6b3510', .30, .042), ('flasche_radler', '#8a6a1c', .30, .042), ('flasche_alkoholfrei', '#2a4f8a', .30, .042),
                         ('schnaps', '#e0c89a', .31, .050), ('gin', '#3a8a9c', .27, .046), ('einmachglas', '#cfe0c0', .15, .048)):
    # ohne Boden: untere Kante gezackt. Zacken: nur noch der Hals mit einem Kranz aus Spitzen
    b = dreh([(h * .20, r), (h * .56, r), (h * .70, r * .42), (h * .93, r * .36), (h, r * .46)], glas, 10, 'Glas', unten=False)
    for i in range(8):
        w = i * math.tau / 8
        b.zacke((math.cos(w) * r * .92, math.sin(w) * r * .92, h * .21), (0, 0, -1), r * .34, h * (.10 if i % 2 else .16), glas, n=3, mat='Glas')
    b.objekt(name + '_ohne_boden')
    b = dreh([(h * .66, r * .60), (h * .72, r * .42), (h * .93, r * .36), (h, r * .46)], glas, 10, 'Glas', unten=False)
    for i in range(6):
        w = i * math.tau / 6
        b.zacke((math.cos(w) * r * .52, math.sin(w) * r * .52, h * .67), (math.cos(w) * .3, math.sin(w) * .3, -1), r * .30, h * (.12 if i % 2 else .22), glas, n=3, mat='Glas')
    b.objekt(name + '_zacken')

b = dreh([(0, .034), (.006, .034), (.01, .006), (.07, .006), (.09, .036), (.15, .032)], '#dff0e8', 10, 'Glas', oben=False)
dreh([(.092, .034), (.13, .030)], '#e8d87a', 10, b=b)
b.kasten((.012, 0, .145), (.03, .02, .02), '#3f9a4a')
b.objekt('hugo')

b = dreh([(0, .004), (.075, .008), (.085, .005)], '#efe8d8', 6)
b.kasten((0, 0, .088), (.008, .008, .008), '#ff6a1c', mat='Leuchten')
b.objekt('joint')
b = Bau()
b.kasten((0, 0, .03), (.05, .012, .06), '#dfe8f0', spitz=(.8, .3), mat='Glas')
b.kasten((0, 0, .015), (.04, .010, .026), '#f7f6f2')
b.objekt('tuetchen')
b = dreh([(0, .010), (.04, .008)], '#e8d9bd', 7)
dreh([(.035, .030), (.045, .032), (.070, .018), (.080, .004)], '#7a3d1e', 8, b=b)
b.objekt('pilz')
b = Bau()
b.kugel((0, 0, .008), .014, '#d77fc4', None, 8, 5, skal=(1, 1, .55))
b.objekt('pille')

b = Bau()
b.loft([((0, 0, 0), .11, .13, None), ((0, 0, .02), .10, .12, None)], '#d9a441', n=3)
for x, y in ((.02, .03), (-.03, -.02), (.0, -.05)):
    b.kasten((x, y, .024), (.03, .03, .01), '#b3261e')
b.objekt('pizza')
b = Bau()
b.kasten((0, 0, .05), (.15, .07, .10), '#d8b078', spitz=(1, .7), ch=.2)
b.kasten((0, 0, .105), (.13, .04, .03), '#7a4a24')
b.kasten((.02, .01, .118), (.07, .03, .02), '#6cb04a')
b.objekt('doener')
b = Bau()
b.kasten((0, 0, .02), (.15, .09, .04), '#f2efe8', spitz=(1.15, 1.2))
for i in range(10):
    b.kasten((-.06 + i * .013, (i % 3 - 1) * .02, .05), (.011, .07, .011), '#e8c04a', rot=Matrix.Rotation(i * .7, 3, 'Z'))
b.objekt('pommes')
b = Bau()
b.kasten((0, 0, .02), (.18, .035, .035), '#8a4a24', ch=.3)
b.kasten((.02, 0, .038), (.05, .03, .003), '#3a2a22')
b.objekt('bratwurst')
b = dreh([(0, .045), (.23, .060)], '#8a5a3a', 12)
dreh([(.23, .062), (.26, .058)], '#f2d24a', 12, b=b)
b.kasten((.01, 0, .27), (.008, .008, .09), '#ff5fa0')
b.objekt('shake')

b = Bau()
b.kasten((0, 0, .02), (.40, .30, .04), '#b3201c')
for v in (1, -1):
    b.kasten((0, v * .14, .14), (.40, .02, .24), '#c42a22')
    b.kasten((v * .19, 0, .14), (.02, .30, .24), '#c42a22')
for i in range(20):
    dreh([(.05, .026), (.22, .026), (.27, .012), (.30, .012)], '#1f6b2c' if i % 3 else '#6b3510', 6, b=b, m=(-.145 + (i % 5) * .072, -.10 + (i // 5) * .067, 0))
b.objekt('bierkasten')


def messer():
    """Blondie: helles Holz mit drei Nieten, blanke Klinge mit Schliff. Schneide nach -Y, 0,30 lang"""
    b = Bau()
    hell, dunkel, stahl, glanz = '#dcb47c', '#b98a50', '#dfe6ee', '#ffffff'
    # Geschwungener Griff, die Maserung läuft als dunkle Streifen durch
    lage = [(0, .0085, .0125, 0), (.006, .0115, .0165, 0), (.028, .0120, .0150, .001), (.055, .0115, .0168, -.001), (.082, .0112, .0142, .001), (.104, .0118, .0158, 0), (.110, .0112, .0152, 0)]
    b.loft([((0, y, z), rx, ry, None, .45, hell if i % 2 else '#d4a86c') for i, (z, rx, ry, y) in enumerate(lage)], hell)
    for v in (1, -1):
        for y, z0, z1 in ((.0062, .010, .052), (-.0050, .030, .096), (.0040, .064, .102)):
            b.plaettchen([(v * .0126, y, z0), (v * .0126, y + .0022, (z0 + z1) / 2), (v * .0126, y + .0006, z1), (v * .0126, y - .0016, (z0 + z1) / 2)], (v, 0, 0), dunkel)
        for z in (.022, .055, .088):
            b.loft([((v * .0110, 0, z), .0042, .0042, None), ((v * .0132, 0, z), .0034, .0034, None)], '#c9a04a', Y, Z, n=7, mat='Spiegel')
    # Kropf
    b.loft([((0, 0, .109), .0105, .0170, None, .3), ((0, -.001, .116), .0090, .0205, None, .3), ((0, -.002, .121), .0030, .0225, None, .3)], '#b8c0ca', mat='Spiegel')
    # Klinge: gerader Rücken, bauchige Schneide, der Schliff ist heller
    ruecken = lambda t: .0215 - .020 * max(0, (t - .55) / .45) ** 2
    schneide = lambda t: -.0245 + .0262 * max(0, (t - .35) / .65) ** 2.2
    n, reihen = 10, []
    for i in range(n):
        t = i / n
        z, d, o, u = .119 + .186 * t, .0016 * (1 - .5 * t), ruecken(t), schneide(t)
        mitte = u + (o - u) * .34
        reihen.append([b._punkt(q, None) for q in ((d, o, z), (d, mitte, z), (0, u, z), (-d, mitte, z), (-d, o, z))])
    spitze = b._punkt((0, .0016, .305), None)
    farben = (stahl, glanz, glanz, stahl, '#aeb8c4')
    for r, q in zip(reihen, reihen[1:]):
        for j in range(5):
            k = (j + 1) % 5
            b._flaeche([r[j], q[j], q[k], r[k]], farben[j], 'Spiegel')
    for j in range(5):
        b._flaeche([reihen[-1][j], spitze, reihen[-1][(j + 1) % 5]], farben[j], 'Spiegel')
    b._flaeche(reihen[0], stahl, 'Spiegel')
    b.objekt('messer')


messer()
b = dreh([(0, .15), (.02, .15), (.03, .014), (1.40, .012), (1.41, .022), (1.56, .034), (1.60, .020)], '#4a4d58', 8)
b.objekt('mikrofonstaender')
b = dreh([(0, .15), (.004, .15)], '#1a1a20', 16)
dreh([(.004, .05), (.006, .05)], '#ff3fae', 12, b=b)
b.objekt('schallplatte')
b = dreh([(0, .010), (.02, .034), (.055, .042), (.085, .022)], '#ffe27a', 10, 'Leuchten')
dreh([(.085, .022), (.12, .020)], '#9aa0a8', 10, b=b)
b.objekt('gluehbirne')

b = dreh([(0, .18), (.03, .18), (.031, .10), (.19, .10), (.191, .18), (.22, .18)], '#d98a1c', 12)
b.objekt('kabeltrommel')
b = dreh([(0, .020), (.12, .020), (.13, .024), (.55, .022)], '#17171c', 8)
b.objekt('schlagstock')
b = dreh([(0, .035), (.30, .030)], '#f2f0e0', 8)
dreh([(.30, .030), (.70, .050)], '#a8c86a', 8, b=b)
dreh([(.70, .050), (1.40, .080)], '#3f8a3a', 5, b=b)
b.objekt('lauch')
b = Bau()
b.kasten((0, 0, .08), (.08, .010, .16), '#17171c')
b.kasten((0, -.006, .08), (.07, .002, .14), '#7ad0ff', mat='Leuchten')
b.objekt('handy')

for name, haut, etikett in (('ketchup', '#c41f14', '#f2ead8'), ('senf', '#e0ab20', '#7a2a18')):
    b = dreh([(0, .030), (.006, .036), (.05, .037), (.085, .031), (.12, .036), (.145, .034), (.160, .016)], haut, 10)
    dreh([(.158, .020), (.172, .019), (.176, .012), (.215, .004)], '#f4efe4' if name == 'ketchup' else '#b8301c', 8, b=b)
    b.loft([((0, 0, .022), .0385, .0385, None), ((0, 0, .062), .0385, .0385, None)], etikett, n=10, oben=False, unten=False)
    b.objekt(name)

exportieren(ZIEL)
print('REQUISITEN', len(bpy.data.objects))
