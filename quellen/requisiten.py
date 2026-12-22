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

exportieren(ZIEL)
print('REQUISITEN', len(bpy.data.objects))
