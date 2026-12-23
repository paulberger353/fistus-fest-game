"""Krawatte, Fundstücke, Fistus' Köpfe je Stufe und was es nur in seinem Kopf gibt.
Maße der Köpfe und Kleidung wie an der stehenden Figur. Aufruf: blender -b --python-exit-code 1 -P rausch.py -- ZIELDATEI"""
import sys, os, math, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from figuren import *

ZIEL = sys.argv[sys.argv.index('--') + 1]
leeren()
ROT, NAHT, DUNKELROT = '#c2141c', '#8a0d14', '#6e0a10'


def ring(b, m, r, dick, col, u=X, v=Y, n=16, g=1.0, mat='Farbe'):
    """Reifen um m in der Ebene u, v; g staucht ihn entlang v."""
    m = Vector(m)
    for i in range(n):
        w = [2 * math.pi * (i + k) / n for k in (0, 1)]
        p = [m + u * math.cos(a) * r + v * math.sin(a) * r * g for a in w]
        d = (p[1] - p[0]).normalized()
        q = d.orthogonal().normalized()
        b.loft([(p[0], dick, dick, None), (p[1], dick, dick, None)], col, q, d.cross(q), n=6, mat=mat)
    return b


# ---------- Krawatte, eine Spitze hoch und zwölf Glieder ----------
b = Bau()
b.kasten((0, 0, .5), (1, .16, 1.04), ROT)
b.kasten((0, -.09, .5), (.05, .03, .60), NAHT)
b.objekt('krawatte_glied')
b = Bau()
b.kasten((0, 0, .5), (.95, .42, 1), ROT, spitz=(1.45, 1.1), ch=.3)
b.kasten((0, -.24, .5), (.07, .04, .9), NAHT, spitz=(1, 1))
b.kasten((0, 0, .04), (1.05, .46, .08), DUNKELROT)
b.objekt('krawatte_knoten')
# Der Kopf klappt an der Querfalte auf, der Drehpunkt liegt im Ursprung
b = Bau()
b.loft([((0, 0, 0), .56, .10, None, 0), ((0, 0, .42), .72, .10, None, 0), ((0, 0, 1.15), .02, .06, None, 0)], ROT)
b.kasten((0, -.105, .45), (.045, .03, .55), NAHT, spitz=(.5, 1))
b.kasten((0, -.02, .005), (1.0, .16, .03), DUNKELROT)
b.objekt('krawatte_kopf')
b = Bau()
b.loft([((0, 0, -.42), .47, .10, None, 0), ((0, 0, 0), .56, .10, None, 0)], ROT)
b.kasten((0, -.02, -.005), (1.0, .17, .05), '#3a0d12')
b.objekt('krawatte_kiefer')
b = Bau()
for v in (1, -1):
    b.kasten((v * .27, -.11, .32), (.30, .05, .05), DUNKELROT, rot=rot('y', v * 14))
    b.kasten((v * .27, -.10, .37), (.26, .05, .07), '#d8323a', rot=rot('y', v * 14))
b.objekt('krawatte_lider')
for name, r, weiss in (('krawatte_augen', .15, '#e8d27a'), ('krawatte_augen_rot', .23, '#f0d8c8')):
    b = Bau()
    for v in (1, -1):
        m = Vector((v * .27, -.10, .34))
        b.kugel(m, r, weiss, None, 10, 6, skal=(1, .6, 1))
        b.kugel(m + Vector((-v * .02, -r * .52, 0)), r * .34, '#17090a', None, 6, 4, skal=(.55, .5, 1.5))
        b.kasten(m + Vector((0, -r * .2, r * .82)), (r * 2.2, r * 1.1, r * .4), ROT, rot=rot('y', v * -18))
        if name.endswith('rot'):
            for i in range(7):
                w = i * .9
                d = Vector((math.cos(w), 0, math.sin(w)))
                b.kasten(m + d * r * .66 + Vector((0, -r * .42, 0)), (r * .5, .02, r * .07), '#c4161c', rot=Matrix.Rotation(-w, 3, 'Y'))
    b.objekt(name)

# ---------- Fundstücke, Maße wie an der Figur ----------
b = Bau()
b.kasten((0, .012, 1.888), (.34, .34, .022), '#b8431a')
b.loft([((0, .012, 1.90 + z), r, r, None, 0, c) for z, r, c in ((0, .125, '#e2561f'), (.10, .100, '#f2efe8'), (.17, .080, '#e2561f'), (.25, .058, '#f2efe8'), (.31, .040, '#e2561f'), (.41, .018, '#e2561f'))], '#e2561f', n=12)
b.objekt('pylon')
b = Bau()
ring(b, (0, .010, 1.895), .118, .016, '#d8c8d0', n=14)
for i in range(14):
    w = 2 * math.pi * i / 14
    b.kugel((math.cos(w) * .122, .010 + math.sin(w) * .122, 1.905), .019, ('#f4f0ea', '#f2c4d0')[i % 2], None, 6, 4)
schleier = [(1.93, .085, .02), (1.90, .135, .05), (1.70, .175, .09), (1.45, .24, .13), (1.10, .30, .17)]
halb = [[Vector((math.cos(w) * r * (1 + .06 * math.sin(w * 9)), y + math.sin(w) * r, z)) for w in [math.pi * i / 16 for i in range(17)]] for z, r, y in schleier]
for a, c in zip(halb, halb[1:]):
    for i in range(16):
        p = [b._punkt(q, None) for q in (a[i], a[i + 1], c[i + 1], c[i])]
        b._flaeche(p, '#f4f0ea', 'Glas')
        b._flaeche([b._punkt(q, None) for q in (c[i], c[i + 1], a[i + 1], a[i])], '#f4f0ea', 'Glas')
b.objekt('brautschleier')
b = Bau()
b.loft([((0, -.150, 1.748), .100, .055, None, .35), ((0, -.112, 1.748), .104, .060, None, .35)], '#2f8fa8', X, Z, oben=False, unten=False)
b.loft([((0, -.152, 1.748), .088, .043, None, .35), ((0, -.149, 1.748), .088, .043, None, .35)], '#9fd0d8', X, Z, mat='Glas')
ring(b, (0, .012, 1.752), .134, .010, '#1f6a80', g=1.0)
b.kasten((0, -.155, 1.715), (.030, .02, .035), '#2f8fa8', spitz=(.4, 1))
b.loft([((.150, -.03, 1.70), .011, .011, None), ((.165, .02, 1.95), .011, .011, None), ((.150, .06, 2.03), .012, .012, None)], '#f0c24a', n=8)
b.objekt('taucherbrille')
b = Bau()
ring(b, (0, -.020, 1.50), .185, .026, '#ece8de', Vector((1, 0, 0)), Vector((0, .93, .36)), n=18, g=1.12)
for v in (1, -1):
    b.kasten((v * .05, .185, 1.585), (.035, .05, .035), '#9aa1ab')
b.objekt('klobrille')
# Ein Flügel um den Ursprung, der Arm läuft entlang x
b = Bau()
ring(b, (-.028, 0, 0), .072, .034, '#f29a1e', Y, Z, n=12)
ring(b, (.028, 0, 0), .072, .034, '#f7b04a', Y, Z, n=12)
b.kasten((0, -.02, .112), (.016, .016, .03), '#fff0d8')
b.objekt('schwimmfluegel')

# ---------- Fistus' Köpfe je Stufe (Kapitel 21) ----------
STUFEN = (dict(auge='#f2e9e4', auge_r=.032, ringe='#a44d57', nase='#d98a70', luecke=(), zacken=16, saat=2, pulver=False, braue_w=2),
          dict(auge='#f0c9c4', auge_r=.034, ringe='#8d3947', nase='#d96553', luecke=(2,), zacken=20, saat=3, pulver=False, braue_w=-3),
          dict(auge='#e99a98', auge_r=.037, ringe='#7c3b58', nase='#d96553', luecke=(2, 12, 14), zacken=26, saat=5, pulver=True, braue_w=-8),
          dict(auge='#e7797e', auge_r=.042, ringe='#5c283f', nase='#d77060', luecke=(1, 2, 4, 12, 14), zacken=30, saat=6, pulver=True, braue_w=-16))
SCHWEISS = (0, 0, 4, 9)
STOPPELN = (0, 60, 120, 160)
ADERN = (3, 5, 9, 14)
# Pupille in Anteilen des Augapfels, seine linke und rechte
PUPILLE = ((.36, .36), (.46, .46), (.60, .60), (.82, .66))
for i, s in enumerate(STUFEN):
    b = Bau()
    p = dict(FISTUS, **s)
    kopf(b, dict(p, joint=False, stoppeln=False))
    zufall = random.Random(3)
    n = 0
    while n < STOPPELN[i]:
        x, z = zufall.uniform(-.088, .088), zufall.uniform(1.582, 1.672)
        if abs(x) < .056 and 1.610 < z < 1.655:
            continue
        y = (-.095 if z > 1.61 else -.074) + max(0, abs(x) - .066)
        b.kasten((x, y, z), (.0038, .010, .0042), '#5b4030')
        n += 1
    ar = p['auge_r']
    for v, gross in ((1, PUPILLE[i][0]), (-1, PUPILLE[i][1])):
        m = Vector((v * .050, -.102, 1.752))
        dx, dz = p['blick'][v]
        # Iris oliv, in Stufe 4 bleibt fast nur Pupille
        b.kugel(m + Vector((dx, -ar * .80, dz)), ar * max(.62, gross + .06), '#5c3d24', None, 10, 6, skal=(1, .52, 1))
        b.kugel(m + Vector((dx, -ar * .92, dz)), ar * gross, '#141014', None, 10, 6, skal=(1, .55, 1))
        for j in range(ADERN[i]):
            w = 2 * math.pi * (j + .3 * v) / ADERN[i] + .4
            r = ar * .84
            q = m + Vector((math.cos(w) * r, -math.sqrt(ar * ar - r * r) - .0006, math.sin(w) * r))
            b.kasten(q, (ar * .34, .0016, ar * .055), '#c4303a', rot=Matrix.Rotation(-w, 3, 'Y') @ Matrix.Rotation(-.55, 3, 'Z'))
        if i == 0:
            # Müde: Das Oberlid hängt über einem Drittel
            b.kasten(m + Vector((0, -ar * .42, ar * .68)), (ar * 2.1, ar * 1.25, ar * .76), '#c98a72', spitz=(.8, .8))
    for j in range(SCHWEISS[i]):
        x = (-.07, .06, -.095, .088, .02, -.04, .1, -.1, .045)[j]
        b.kugel((x, -.112 if abs(x) < .08 else -.075, (1.80, 1.79, 1.71, 1.69, 1.815, 1.70, 1.76, 1.65, 1.68)[j]), .007, '#d8ecf4', None, 6, 4, skal=(1, .7, 1.7))
    b.objekt('kopf_stufe_%d' % (i + 1))
# Der Joint im Mundwinkel, in Szenen immer dabei
b = Bau()
d = Vector((.55, -.8, .10)).normalized()
a = Vector((.034, -.114, 1.634))
r = d.to_track_quat('Z', 'Y').to_matrix()
b.loft([(a, .0045, .0045, None), (a + d * .085, .0085, .0085, None)], '#efe9da', r @ X, r @ Y, n=6)
b.loft([(a + d * .085, .0088, .0088, None), (a + d * .097, .006, .006, None)], '#ff7a1a', r @ X, r @ Y, n=6, mat='Leuchten')
b.objekt('joint_mund')

# ---------- Trugbilder ----------
b = Bau()
b.loft([((0, -.012, 1.575), .062, .058, None, .3), ((0, -.012, 1.615), .092, .092, None, .3), ((0, 0, 1.68), .104, .108, None, .3),
        ((0, .004, 1.76), .110, .112, None, .3), ((0, .008, 1.83), .104, .108, None, .3), ((0, .012, 1.875), .080, .084, None, .3)], '#d99a78')
b.loft([((0, .01, 1.47), .058, .060, None), ((0, .008, 1.60), .054, .058, None)], '#d99a78')
for v in (1, -1):
    b.kasten((v * .114, .012, 1.725), (.026, .046, .070), '#d99a78', rot=rot('z', v * 18), spitz=(.9, .8))
b.loft([((0, .034, 1.755), .115, .092, None, .3), ((0, .026, 1.83), .114, .102, None, .3), ((0, .020, 1.890), .088, .090, None, .3)], '#2d2018')
b.objekt('kopf_glatt')
b = Bau()
for v in (1, -1):
    b.kugel((v * .055, 0, 0), .030, '#ffd84a', None, 8, 6, mat='Leuchten', skal=(1.15, .5, .8))
    b.kugel((v * .055, -.012, 0), .011, '#1a0508', None, 6, 4, skal=(.6, .6, 1.8))
b.objekt('augenpaar')
b = Bau()
b.kasten((0, 0, 0), (.07, .05, .008), '#ffffff', rot=rot('x', 12), spitz=(.8, 1))
b.objekt('konfetti')

exportieren(ZIEL)
print('RAUSCH', len(bpy.data.objects))
