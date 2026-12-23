"""Der Imbisswagen vom Vorplatz: alter Kastenwagen, Verkauf nach -x, Fahrerhaus nach +y (im Spiel -z).
Aufruf: blender -b --python-exit-code 1 -P imbiss.py -- ZIELDATEI"""
import sys, os, math, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bau import *
from mathutils.geometry import delaunay_2d_cdt

ZIEL = sys.argv[sys.argv.index('--') + 1]
leeren()
random.seed(7)

LACK, STREIFEN, THEKE = '#85443a', '#d2c4a4', '#8f6a42'
# Unter dem Lack kommt erst der alte Anstrich, dann der Rost
ALT, ROST, TIEF, LOCH = '#7d6f5c', '#a2562a', '#5a2f1c', '#1d1216'
FETT, SCHMUTZ = '#5b3524', '#6b4032'
STAHL, DUNKEL, GUMMI = '#8d8f90', '#1c1920', '#1b1a1f'
B, C = 1.2, 1.12  # halbe Breite von Kasten und Fahrerhaus


def ton(c, n, zufall):
    """Drei Töne je Material, dazu leichte Unterschiede zwischen Nachbarflächen"""
    r, g, b, a = c
    if n.z > .6:
        f = (1.12, 1.12, 1.12)
    elif n.z < -.6:
        f = (.70, .66, .76)
    else:
        f = (1, 1, 1)
    return (min(r * f[0] * zufall, 1), min(g * f[1] * zufall, 1), min(b * f[2] * zufall, 1), a)


def fleck(mitte, normale, c):
    w = random.Random(round(mitte.x * 53) * 7919 + round(mitte.y * 53) * 104729 + round(mitte.z * 53) * 1299709)
    return ton(c, normale, w.uniform(.96, 1.04))


class Bleche:
    """Ebene Bleche mit eingeschnittenen Flecken. Alles liegt in einer Ebene, darum flimmert nichts."""

    def __init__(self):
        self.v, self.f, self.c, self.m = [], [], [], []

    def blech(self, o, u, v, umriss, col, flecken=(), loecher=(), beulen=(), innen=None, mat='Farbe'):
        """umriss und flecken in (u, v), gegen den Uhrzeigersinn, u x v zeigt nach außen. Spätere Flecken liegen oben."""
        o, u, v = Vector(o), Vector(u).normalized(), Vector(v).normalized()
        n = u.cross(v)
        teile = [umriss] + [list(l) for l in loecher] + [p for p, _ in flecken]
        for x, y, r, _ in beulen:
            teile += [[(x + math.cos(w * math.tau / k) * q, y + math.sin(w * math.tau / k) * q) for w in range(k)] for q, k in ((r, 9), (r * .55, 6))]
        punkte, ringe = [], []
        for t in teile:
            if sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(t, t[1:] + t[:1])) < 0:
                t = t[::-1]
            ringe.append(list(range(len(punkte), len(punkte) + len(t))))
            punkte += [Vector(q) for q in t]
        pv, _, pf, _, _, ids = delaunay_2d_cdt(punkte, [], ringe, 0, 1e-4, True)
        def raum(q):
            tief = sum(t * max(0.0, 1 - ((q.x - x) ** 2 + (q.y - y) ** 2) / (r * r)) for x, y, r, t in beulen)
            return o + u * q.x + v * q.y - n * tief
        nl = 1 + len(loecher)
        # Was nebeneinander liegt und dieselbe Farbe hat, wird wieder zusammengefasst: das spart ein Drittel
        bm = bmesh.new()
        ecken = [bm.verts.new(raum(q)) for q in pv]
        toene = []
        for f, wer in zip(pf, ids):
            if 0 not in wer or any(1 <= i < nl for i in wer):
                continue
            oben = max([i for i in wer if nl <= i < nl + len(flecken)], default=0)
            if oben not in toene:
                toene.append(oben)
            bm.faces.new([ecken[i] for i in f]).material_index = toene.index(oben)
        bm.normal_update()
        bmesh.ops.dissolve_limit(bm, angle_limit=.01, verts=bm.verts, edges=bm.edges, delimit={'MATERIAL'})
        bmesh.ops.triangulate(bm, faces=bm.faces)
        bm.verts.index_update()
        start = len(self.v)
        self.v += [x.co.copy() for x in bm.verts]
        zufall = [random.uniform(.97, 1.03) for _ in teile]
        for f in bm.faces:
            if f.calc_area() < 1e-6:
                continue
            oben = toene[f.material_index]
            self.f.append([start + x.index for x in f.verts])
            self.c.append(ton(farbe(flecken[oben - nl][1] if oben else col), n, zufall[oben]))
            self.m.append(mat)
        bm.free()
        if innen:
            self.blech(o - n * .03, -u, v, [(-x, y) for x, y in umriss], innen, loecher=[[(-x, y) for x, y in l] for l in loecher])

    def objekt(self, name):
        me = bpy.data.meshes.new(name)
        me.from_pydata(self.v, [], self.f)
        namen = list(dict.fromkeys(self.m))
        for n in namen:
            me.materials.append(material(n))
        ca = me.color_attributes.new('Farbe', 'FLOAT_COLOR', 'CORNER')
        for p, c, m in zip(me.polygons, self.c, self.m):
            p.material_index = namen.index(m)
            for li in p.loop_indices:
                ca.data[li].color = c
        ob = bpy.data.objects.new(name, me)
        bpy.context.scene.collection.objects.link(ob)
        return ob


# --- Formen der Flecken -----------------------------------------------------

def klecks(x, y, r, sx=1.0, sy=1.0, n=9, unruhe=.35):
    s = random.uniform(0, 1)
    return [(x + math.cos((i + s) * math.tau / n) * r * sx * (q := random.uniform(1 - unruhe, 1 + unruhe)), y + math.sin((i + s) * math.tau / n) * r * sy * q) for i in range(n)]


def rost(x, y, r, sx=1.0, sy=1.0, loch=False):
    aus = [(klecks(x, y, r * 1.3, sx, sy, 8), ALT), (klecks(x, y, r, sx, sy, 8), ROST), (klecks(x + r * .1, y - r * .1, r * .55, sx, sy, 6), TIEF)]
    if loch:
        aus.append((klecks(x, y - r * .05, r * .28, sx, sy, 5), LOCH))
    return aus


def laeufer(x, y, b, l, col=SCHMUTZ):
    return [([(x - b, y), (x - b * .7, y - l * .45), (x - b * .15, y - l), (x + b * .2, y - l * .93), (x + b * .55, y - l * .5), (x + b, y)], col)]


def rostkante(punkte, tief, dichte=.185, quer=None):
    """Zerfressener Rand entlang einer Linie, in das Blech hinein: alter Anstrich, Rost, tiefer Rost"""
    aus = []
    for anteil, col in ((.95, ALT), (.72, ROST), (.30, TIEF)):
        rein, raus = [], []
        for (ax, ay), (bx, by) in zip(punkte, punkte[1:]):
            l = math.hypot(bx - ax, by - ay)
            nx, ny = quer or (-(by - ay) / l, (bx - ax) / l)
            k = max(1, round(l / dichte))
            for i in range(k):
                t = (i + random.uniform(.1, .9)) / k
                d = tief * anteil * random.choice((.3, .5, .9, 1.4))
                raus.append((ax + (bx - ax) * i / k - nx * .004, ay + (by - ay) * i / k - ny * .004))
                rein.append((ax + (bx - ax) * t + nx * d, ay + (by - ay) * t + ny * d))
        e = punkte[-1]
        raus.append((e[0], e[1]))
        aus.append((raus + rein[::-1], col))
    return aus


def bogen(x, y, r, unten, n=9):
    """Radlauf von links nach rechts über die Mitte"""
    a = math.asin((unten - y) / r)
    return [(x - math.cos(a + (math.pi - 2 * a) * i / n) * r, y + math.sin(a + (math.pi - 2 * a) * i / n) * r) for i in range(n + 1)]


def recht(a, b, c, d):
    return [(a, b), (c, b), (c, d), (a, d)]


def strich(ax, ay, bx, by, b=.008):
    l = math.hypot(bx - ax, by - ay)
    nx, ny = -(by - ay) / l * b, (bx - ax) / l * b
    return [(ax - nx, ay - ny), (bx - nx, by - ny), (bx + nx, by + ny), (ax + nx, ay + ny)]


b, p = Bau(), Bleche()
UNTEN, RINNE, DACH = .42, 2.5, 2.78
KLAPPE = (-1.55, 1.15, 1.12, 2.1)  # Ausschnitt in u (= -y) und z


def rohr(a, e, r, col, n=8, mat='Farbe', r2=None):
    a, e = Vector(a), Vector(e)
    d = (e - a).normalized()
    u = d.orthogonal().normalized()
    b.loft([(a, r, r, None), (e, r2 or r, r2 or r, None)], col, u, d.cross(u), n=n, mat=mat)


def scheibe(x0, x1, y, z, r, col, n=14, mat='Farbe'):
    b.loft([((x0, y, z), r, r, None), ((x1, y, z), r, r, None)], col, Y, Z, n=n, mat=mat, unten=False)


def dreh2(m, profil, col, n=8, mat='Farbe'):
    m = Vector(m)
    b.loft([(m + Z * z, r, r, None, 0, c or col) for z, r, c in [(*q, None)[:3] for q in profil]], col, n=n, mat=mat)


# --- Kasten: Verkaufsseite ----------------------------------------------------

def seitenumriss(u0, u1, rad, oben):
    return [(u0, UNTEN)] + bogen(rad, .38, .5, UNTEN) + [(u1, UNTEN), (u1, oben), (u0, oben)]

k0, k1, kz0, kz1 = KLAPPE
RAD = 1.55
f = [(recht(-2.5, .90, 2.5, 1.05), STREIFEN), (recht(-2.5, .845, 2.5, .868), STREIFEN)]
# Verblichene und nachlackierte Stellen
f += [(klecks(-2.05, 2.25, .22, 1.6, .7), '#93564a'), (klecks(1.8, 2.28, .2, 2.6, .8), '#93564a'), (recht(-2.46, .47, -1.9, .80), '#7a3a34')]
# Fett läuft unter der Theke herunter
for x, w, l in ((-1.35, .05, .42), (-1.05, .03, .3), (-.72, .07, .6), (-.5, .03, .38), (-.1, .05, .52), (.18, .025, .3), (.55, .06, .46), (.8, .03, .33)):
    f += laeufer(x, 1.12, w, l, FETT)
    f += laeufer(x + .01, 1.12, w * .45, l * .8, '#3e241c')
f += laeufer(-.72, .62, .05, .19, '#8a6a2c')
f += rostkante([(-2.5, UNTEN), (RAD - .5, UNTEN)], .11)
f += rostkante(bogen(RAD, .38, .5, UNTEN), .10, .16)
f += rostkante([(RAD + .5, UNTEN), (2.5, UNTEN)], .15)
f += rostkante([(2.5, UNTEN), (2.5, 1.3)], .07)
f += rostkante([(2.5, RINNE), (-2.5, RINNE)], .06, .14)
f += rostkante([(k0, kz0), (k0, kz1)], .05, .1)
f += rostkante([(k1, kz1), (k1, kz0)], .06, .1)
f += rostkante([(k1, kz1), (k0, kz1)][::-1], .05, .12)
f += rost(-2.2, .68, .09, 1.3, 1) + rost(-.3, .62, .08, 1.8, .8, True) + rost(.72, .74, .07) + rost(2.3, 1.02, .08, .8, 1.3, True) + rost(-1.8, 1.0, .06, 1.6, .8) + rost(.35, .97, .05, 2.2, .7) + rost(-2.38, 1.7, .07, .7, 1.6)
f += rost(1.32, 2.3, .06, 1.7, .8) + rost(-1.0, 2.29, .045, 2.0, .8)
for x, y, l in ((-2.2, .60, .16), (2.3, .92, .3), (-2.38, 1.6, .4), (1.32, 2.25, .24), (-1.8, .96, .2), (2.05, 2.44, .3), (-1.0, 2.26, .1), (-2.1, 2.44, .22), (.35, .93, .16)):
    f += laeufer(x, y, .022, l, '#8a4a26')
p.blech((-B, 0, 0), -Y, Z, seitenumriss(-2.5, 2.5, RAD, RINNE), LACK, f, [recht(*[k0, kz0, k1, kz1])], [(-1.95, .72, .3, .045), (.35, .66, .26, .035), (2.28, 1.12, .2, .03)])

# Rückseite zur Mauer, einfacher
f = [(recht(-2.5, .90, 2.5, 1.05), STREIFEN)] + rostkante([(-2.5, UNTEN), (-RAD - .5, UNTEN)], .12) + rostkante(bogen(-RAD, .38, .5, UNTEN), .11, .13) + rostkante([(-RAD + .5, UNTEN), (2.5, UNTEN)], .1, .2)
f += rost(-2.2, 1.5, .12, 1, 1.5, True) + rost(.8, 1.9, .1) + rost(1.9, .7, .1)
p.blech((B, 0, 0), Y, Z, seitenumriss(-2.5, 2.5, -RAD, RINNE), LACK, f)
for y in (-1.9, -1.1, -.3, .5, 1.3, 2.1):
    b.kasten((B + .012, y, 1.72), (.03, .10, 1.2), '#7a3d35')

# Heck mit zwei Türen
heck = [(-B, UNTEN), (B, UNTEN), (B, RINNE), (1.05, DACH), (-1.05, DACH), (-B, RINNE)]
f = [(recht(-1.2, .90, 1.2, 1.05), STREIFEN)]
f += [(klecks(.5, 1.25, .2, 1.4, .7), '#93564a')]
f += rostkante([(-B, UNTEN), (B, UNTEN)], .14) + rostkante([(-B, RINNE), (-B, UNTEN)], .06, .16) + rostkante([(B, UNTEN), (B, RINNE)], .06, .18)
f += [(recht(-.95, 1.45, -.12, 2.15), '#2a2430'), (recht(.12, 1.45, .95, 2.15), '#2a2430')]
f += [(recht(-.90, 1.50, -.17, 2.10), '#26364a'), (recht(.17, 1.50, .90, 2.10), '#9a7a50')]
f += [([(-.85, 1.54), (-.62, 1.54), (-.35, 2.06), (-.58, 2.06)], '#4a6480')]
f += [(strich(.17, 1.5, .55, 2.1, .03), '#c9b48a'), (strich(.9, 1.55, .3, 2.08, .03), '#c9b48a')]
f += [(strich(0, .44, 0, 2.6, .011), DUNKEL), (strich(-1.08, .5, -1.08, 2.6, .009), DUNKEL), (strich(1.08, .5, 1.08, 2.6, .009), DUNKEL), (strich(-1.08, 2.6, 1.08, 2.6, .009), DUNKEL)]
f += rost(-.6, 1.2, .1, 1.5, .8) + rost(.75, .7, .12, 1.2, .9, True) + rost(-.92, 2.35, .07, 1.7, .8) + laeufer(-.6, 1.1, .03, .4, '#8a4a26') + laeufer(.5, 1.44, .025, .32, '#8a4a26') + laeufer(-.8, 1.44, .02, .24, '#8a4a26')
p.blech((0, -2.5, 0), X, Z, heck, LACK, f, beulen=[(-.5, .75, .34, .05)])
for x in (-1.0, 1.0):
    for z in (.75, 1.3, 2.3):
        b.kasten((x * 1.07, -2.52, z), (.12, .05, .07), '#6a3a2c')
b.kasten((.09, -2.54, 1.22), (.05, .05, .24), STAHL, rot=Matrix.Rotation(.12, 3, 'Y'))
b.kasten((-1.06, -2.53, .62), (.14, .06, .26), '#8e1a1e')
b.kasten((1.06, -2.53, .66), (.14, .05, .20), '#3a1a1c')
b.kasten((1.02, -2.56, .60), (.05, .03, .07), '#d8703a', rot=Matrix.Rotation(.5, 3, 'Y'))
b.kasten((-.45, -2.53, .62), (.52, .03, .12), '#c9c2ac', rot=Matrix.Rotation(-.07, 3, 'Y'))
b.kasten((-.45, -2.548, .62), (.34, .006, .06), '#57504a', rot=Matrix.Rotation(-.07, 3, 'Y'))
b.kasten((-.1, -2.62, .44), (2.0, .10, .13), '#6e6a68', rot=Matrix.Rotation(.045, 3, 'Y'))
b.kasten((.5, -2.675, .47), (.5, .012, .09), ROST, rot=Matrix.Rotation(.045, 3, 'Y'))
b.kasten((-.75, -2.675, .415), (.25, .012, .07), ROST, rot=Matrix.Rotation(.045, 3, 'Y'))

# Dach, Schrägen, Regenrinne
schr = Vector((.15, 0, DACH - RINNE))
f = rostkante([(-2.5, 0), (2.5, 0)], .07, .17)
p.blech((-B, 0, RINNE), -Y, schr, recht(-2.5, 0, 2.5, schr.length), LACK, f + rost(-1.9, .2, .07, 2, .7) + rost(.9, .16, .06, 2, .8))
p.blech((B, 0, RINNE), Y, Vector((-.15, 0, DACH - RINNE)), recht(-2.5, 0, 2.5, schr.length), LACK)
p.blech((0, 0, DACH), X, Y, recht(-1.05, -2.5, 1.05, 2.5), '#7a4238', rost(-.5, 1.6, .22, 1.5, 1) + rost(.4, -1.9, .3) + rostkante([(-1.05, -2.5), (1.05, -2.5)], .1, .2))
for i, (y0, y1, dz) in enumerate(((-2.54, -.9, 0), (-.9, .7, -.012), (.7, 1.75, .004), (1.75, 2.54, -.045))):
    b.kasten((-B - .035, (y0 + y1) / 2, RINNE + dz), (.08, y1 - y0, .045), (LACK, ROST, '#7a3d35', '#6b3a28')[i], rot=Matrix.Rotation((0, 0, 0, -.05)[i], 3, 'X'))
b.kasten((B + .03, 0, RINNE), (.07, 5.06, .045), LACK)

# Stirnseite des Kastens über dem Fahrerhaus
f = rostkante([(B, 2.3), (-B, 2.3)][::-1], .05, .2) + rost(-.6, 2.55, .06, 2, .8)
p.blech((0, 2.5, 0), -X, Z, heck, LACK, f)

# --- Fahrerhaus ---------------------------------------------------------------
RV = 3.38
seite = [(2.5, UNTEN)] + bogen(RV, .38, .48, UNTEN) + [(4.2, UNTEN + .06), (4.15, 1.18), (3.62, 1.38), (3.05, 2.3), (2.5, 2.33)]
fenster = [(2.74, 1.43), (3.40, 1.43), (2.98, 2.12), (2.74, 2.13)]
def cabseite(vorn):
    f = [([(2.5, .90), (4.17, .90), (4.16, 1.05), (2.5, 1.05)], STREIFEN), ([(2.5, .845), (4.17, .845), (4.17, .868), (2.5, .868)], STREIFEN)]
    f += [(strich(2.62, .5, 2.62, 2.22, .008), DUNKEL), (strich(2.62, 2.22, 3.04, 2.2, .008), DUNKEL), (strich(3.04, 2.2, 3.52, 1.42, .008), DUNKEL), (strich(3.52, 1.42, 3.52, .85, .008), DUNKEL)]
    f += rostkante(bogen(RV, .38, .48, UNTEN), .095, .16) + rostkante([(2.5, UNTEN), (RV - .48, UNTEN)], .14) + rostkante([(RV + .48, UNTEN), (4.2, UNTEN + .06)], .1)
    f += rostkante([(2.74, 1.43), (3.40, 1.43)][::-1], .05, .1)
    f += rost(4.0, .98, .06, .8, 1.2) + laeufer(4.0, .9, .02, .26, '#8a4a26') + laeufer(3.1, 1.38, .02, .3, '#8a4a26')
    f += vorn
    return f
f = cabseite([(klecks(3.05, 1.2, .1, 1.7, .7), '#93564a')])
um = lambda l: [(-x, y) for x, y in l]
p.blech((-C, 0, 0), -Y, Z, um(seite), LACK, [(um(q), c) for q, c in f], [um(fenster)], [(-2.98, 1.05, .22, .035), (-3.95, .72, .2, .05)], '#2c2126')
p.blech((C, 0, 0), Y, Z, seite, LACK, cabseite([]), [fenster], (), '#2c2126')
p.blech((0, 2.5, 2.33), X, Vector((0, .55, -.03)), recht(-C, 0, C, .55), LACK, rost(.3, .3, .1, 2, .8), innen='#2c2126')
wo, wv = Vector((0, 3.62, 1.38)), Vector((0, -.57, .92))
wl = wv.length
scheiben = [recht(-1.02, .1, -.04, wl - .1), recht(.04, .1, 1.02, wl - .1)]
f = rostkante([(-1.12, .0), (1.12, .0)], .07, .13)
p.blech(wo, -X, wv, recht(-C, 0, C, wl), LACK, f, scheiben, (), '#2c2126')
wn = (-X).cross(wv.normalized())
for s in scheiben:
    p.blech(wo - wn * .012, -X, wv, s, '#6f8ea0', mat='Glas')
# Sprünge: ein Stern mit Ästen, darüber Klebeband
ex, ey = .52, .62
for i in range(9):
    w = i * math.tau / 9 + random.uniform(-.2, .2)
    l = random.uniform(.2, .44)
    mx, my = ex + math.cos(w) * l * .5, ey + math.sin(w) * l * .5
    qx, qy = min(max(ex + math.cos(w + .18) * l, .05), 1.01), min(max(ey + math.sin(w + .18) * l, .11), wl - .11)
    p.blech(wo - wn * .006, -X, wv, strich(ex, ey, mx, my, .0055), '#e8f2f4')
    p.blech(wo - wn * .006, -X, wv, strich(mx, my, qx, qy, .0035), '#dfeaee')
    if i % 2:
        p.blech(wo - wn * .006, -X, wv, strich(mx, my, mx + math.cos(w - .9) * .11, my + math.sin(w - .9) * .11, .003), '#dfeaee')
p.blech(wo - wn * .005, -X, wv, klecks(ex, ey, .035, n=7), LOCH)
p.blech(wo + wn * .004, -X, wv, strich(.12, .3, .9, .42, .028), '#a98a58')
for x, w in ((-.55, -.35), (.45, .9)):
    p.blech(wo + wn * .012, -X, wv, strich(x, .06, x + math.sin(w) * .55, .06 + math.cos(w) * .55, .009), DUNKEL)
for x, s in ((-C, -1), (C, 1)):
    gl = [(-y, z) for y, z in fenster] if s < 0 else fenster
    p.blech((x - s * .015, 0, 0), Y * s, Z, gl, '#6f8ea0', mat='Glas')
hv = Vector((0, -.53, .20))
f = rostkante([(-C, 0), (C, 0)], .09, .14) + rost(-.4, .3, .1, 1.7, .8) + [(strich(-.8, .02, -.72, .5, .007), DUNKEL), (strich(.8, .02, .72, .5, .007), DUNKEL)]
p.blech((0, 4.15, 1.18), -X, hv, recht(-C, 0, C, hv.length), LACK, f, beulen=[(.35, .3, .3, .035)])
fv = Vector((0, -.05, .70))
f = [(recht(-C, .43, C, .58), STREIFEN), (recht(-.56, .2, .56, .62), DUNKEL), (klecks(-.82, .1, .1, 1.5, .6), '#93564a')]
f += rostkante([(-C, 0), (C, 0)], .13, .11) + rost(.72, .13, .07, 1.5, .9, True) + rost(-1.0, .62, .05, .8, 1.2) + laeufer(-.82, .2, .03, .16, '#8a4a26') + rost(-.68, .3, .05, .7, 1.4)
p.blech((0, 4.2, .48), -X, fv, recht(-C, 0, C, fv.length), LACK, f, beulen=[(.95, .15, .22, .06)])
fn = (-X).cross(fv.normalized())
for i in range(7):
    if i == 4:
        b.kasten((.27, 4.225, .72 + i * .058), (.54, .022, .024), STAHL, rot=Matrix.Rotation(.16, 3, 'Y'))
        continue
    b.kasten((0, 4.205 - i * .004, .71 + i * .062), (1.10, .025, .026), (STAHL, '#7d7a76', '#9a5a34')[i % 3 if i != 5 else 2])
b.kasten((0, 4.215, .90), (.05, .03, .42), '#7d7a76')
for x in (-.82, .82):
    m = Vector((x, 4.17, .90))
    b.loft([(m, .155, .155, None), (m + Y * .055, .155, .155, None), (m + Y * .062, .125, .125, None)], '#77736e', Z, X, n=14)
    if x > 0:
        b.loft([(m + Y * .055, .122, .122, None), (m + Y * .085, .075, .075, None)], '#f4ecca', Z, X, n=12, mat='Spiegel')
    else:
        # Blind: nur noch der Topf mit Scherben im Rand
        b.loft([(m + Y * .060, .122, .122, None), (m + Y * .066, .118, .118, None)], '#15131a', Z, X, n=12)
        for w in (.4, 1.5, 2.3, 3.9, 5.0):
            b.zacke(m + Y * .066 + X * math.sin(w) * .105 + Z * math.cos(w) * .105, (-math.sin(w), .25, -math.cos(w)), .03, .06, '#b9c6c8', n=3)
        rohr(m + Y * .06, m + Vector((.05, .12, -.15)), .006, '#b3322a', 4)
    b.kasten((x * 1.18, 4.215, .655), (.17, .05, .075), '#c8741e' if x > 0 else '#7a4a22')
R = Matrix.Rotation(-.085, 3, 'Y') @ Matrix.Rotation(-.05, 3, 'Z')
b.kasten((.12, 4.34, .50), (1.7, .10, .15), '#8a8886', rot=R, ch=.2)
b.kasten((-.94, 4.29, .405), (.50, .09, .14), '#7a7672', rot=Matrix.Rotation(.25, 3, 'Z') @ Matrix.Rotation(-.22, 3, 'Y'), ch=.2)
for x, z, l in ((-.35, .47, .34), (.55, .545, .26), (.86, .56, .1)):
    b.kasten((x, 4.392 - x * .05, z), (l, .008, .11), ROST, rot=R)
for x in (-.6, .6):
    b.kasten((x, 4.25, .48), (.08, .16, .08), TIEF)
b.kasten((.0, 4.40, .50), (.46, .012, .10), '#c9c2ac', rot=Matrix.Rotation(.12, 3, 'Y'))
# Spiegel, Türgriffe
rohr((-C, 3.42, 1.5), (-C - .2, 3.5, 1.62), .012, DUNKEL, 5)
b.kasten((-C - .22, 3.5, 1.70), (.13, .04, .24), DUNKEL, rot=Matrix.Rotation(.2, 3, 'Y'))
rohr((C, 3.42, 1.5), (C + .16, 3.48, 1.4), .012, DUNKEL, 5)
for s in (-1, 1):
    b.kasten((s * (C + .015), 2.76, 1.20), (.03, .14, .035), STAHL)
# Innen: Sitze, Lenkrad, Armaturen
p.blech((0, 2.53, 0), -X, Z, recht(-1.1, .5, 1.1, 2.32), '#241c22')
b.kasten((0, 3.05, .66), (2.1, 1.1, .1), '#1f1a20')
b.kasten((0, 3.52, 1.25), (2.1, .22, .22), '#2e2529')
for x in (-.55, .55):
    b.kasten((x, 2.82, .95), (.56, .46, .16), '#5a4a38')
    b.kasten((x, 2.64, 1.30), (.52, .12, .62), '#5a4a38', rot=Matrix.Rotation(.12, 3, 'X'))
for i in range(10):
    w0, w1 = i * math.tau / 10, (i + 1) * math.tau / 10
    q = lambda w: Vector((.55 + math.sin(w) * .19, 3.30 + math.cos(w) * .09, 1.38 + math.cos(w) * .165))
    rohr(q(w0), q(w1), .012, '#15131a', 4)
rohr((.55, 3.30, 1.38), (.55, 3.48, 1.24), .02, '#15131a', 5)

# --- Fahrgestell, Räder, Ziegel ------------------------------------------------
b.kasten((0, -.05, .60), (1.88, 4.75, .52), '#17141a')
b.kasten((0, 3.35, .57), (1.80, 1.5, .46), '#17141a')
for y0, y1 in ((-2.45, -2.08), (-1.02, 2.5)):
    b.kasten((-B - .006, (y0 + y1) / 2, .585), (.035, y1 - y0, .03), '#6b3a30')
def rad(s, y, platt=False):
    v0 = len(b.v)
    x0, x1 = (s * .98, s * 1.185)
    b.loft([((x0, y, .37), .33, .33, None), ((x0 + s * .02, y, .37), .37, .37, None), ((x1 - s * .02, y, .37), .37, .37, None), ((x1, y, .37), .32, .32, None)], GUMMI, Y, Z, n=14)
    if platt:
        for v in b.v[v0:]:
            if v.z < .135:
                v.x += (.055 if abs(v.x) > 1.1 else -.055) * s * (1.0 if v.z < .06 else .6)
                v.z = max(v.z, .075) - .0
            v.z -= .075
    d = -.075 if platt else 0
    x1 += s * .045 if platt else 0
    scheibe(x1 - s * .005, x1 + s * .008, y, .37 + d, .215, '#a9977a', 12)
    scheibe(x1 + s * .008, x1 + s * .035, y, .37 + d, .10, ROST, 8)
    for i in range(5):
        w = i * math.tau / 5
        b.kasten((x1 + s * .012, y + math.sin(w) * .15, .37 + d + math.cos(w) * .15), (.012, .055, .055), TIEF)
rad(-1, -RAD, True)
rad(1, -RAD)
rad(1, RV)
scheibe(-.94, -1.08, RV, .40, .16, '#4a3a34', 10)
scheibe(-1.08, -1.11, RV, .40, .07, ROST, 8)
for i in range(3):
    for j in range(2):
        q = (.0, .13)[j] * (1 if i % 2 else -1) + (-.065 if i % 2 else .065)
        m = (-1.0 + (0 if i % 2 else q), RV + (q if i % 2 else 0), .04 + i * .082)
        b.kasten(m, (.24, .115, .076) if i % 2 else (.115, .24, .076), ('#94452f', '#a05238', '#7f3c2c')[(i + j) % 3], rot=Matrix.Rotation(random.uniform(-.09, .09), 3, 'Z'))
b.kasten((-1.45, RV - .55, .038), (.24, .115, .076), '#94452f', rot=Matrix.Rotation(.7, 3, 'Z'))
# Auspuff hängt an einem Draht
rohr((-.35, -1.6, .32), (-.42, -2.5, .26), .045, '#5e4234', 8)
rohr((-.42, -2.5, .26), (-.43, -2.86, .20), .036, ROST, 8, r2=.044)
b.loft([((-.36, -2.35, .28), .085, .085, None), ((-.33, -1.85, .31), .085, .085, None)], '#6a4a38', X, Z, n=8)
rohr((-.42, -2.6, .28), (-.38, -2.6, .42), .005, STAHL, 4)

# --- Verkaufsraum ---------------------------------------------------------------
xi, y0, y1 = 1.05, -1.75, 2.1
f = [(recht(y0, 1.0, y1, 1.42), '#a8895a')]
for i in range(8):
    f.append((strich(y0 + .1 + i * .48, 1.0, y0 + .1 + i * .48, 1.42, .005), '#6e5030'))
f += [(strich(y0, 1.42, y1, 1.42, .008), '#6e5030'), (klecks(.75, 1.62, .2, 1.3, .9), '#6e4a2a'), (klecks(.75, 1.62, .11, 1.3, .9), '#503420')]
for x, l in ((.66, .3), (.84, .22), (-.5, .35)):
    f += laeufer(x, 1.58, .02, l, '#5c3c22')
p.blech((xi, 0, 0), -Y, Z, recht(-y1, .6, -y0, 2.44), THEKE, [([(-a, z) for a, z in q], c) for q, c in f])
p.blech((0, y0, 0), -X, Z, recht(-xi, .6, B, 2.44), '#7d5b38')
p.blech((0, y1, 0), X, Z, recht(-B, .6, xi, 2.44), '#7d5b38')
p.blech((0, 0, 2.44), X, -Y, recht(-B, -y1, xi, -y0), '#a08a64')
p.blech((0, 0, .95), X, Y, recht(-B, y0, xi, y1), '#4a3526')
# Innenseite der Klappenwand oben und unten, von schräg unten zu sehen
b.kasten((.74, .15, 1.07), (.60, 3.6, .06), '#8b8c8a')
b.kasten((.46, .15, 1.0), (.03, 3.6, .1), '#6f6c68')
# Fritteuse mit zwei Körben
b.kasten((.70, -.75, 1.22), (.50, .74, .26), '#9b9d9c')
b.kasten((.70, -.75, 1.352), (.42, .64, .012), '#4a3014')
for y in (-.92, -.58):
    b.kasten((.72, y, 1.39), (.30, .24, .10), '#6d6f70', spitz=(1.12, 1.12))
    b.kasten((.72, y, 1.442), (.28, .22, .012), '#d2a53a')
    for i in range(5):
        b.kasten((.62 + i * .05, y + (i % 3 - 1) * .06, 1.46), (.02, .10, .02), '#e0b848', rot=Matrix.Rotation(i * 1.1, 3, 'Z'))
    rohr((.56, y, 1.44), (.30, y, 1.52), .012, '#2a2224', 5)
b.kasten((.44, -.75, 1.20), (.02, .5, .12), '#3a3436')
for y in (-.88, -.62):
    b.loft([((.43, y, 1.2), .03, .03, None), ((.405, y, 1.2), .03, .03, None)], '#b3322a', Y, Z, n=7)
# Grillrost mit Würsten
b.kasten((.70, .62, 1.17), (.52, .95, .14), '#2f2a2c')
b.kasten((.70, .62, 1.245), (.46, .88, .012), '#7a2f16')
for i in range(8):
    b.kasten((.70, .24 + i * .105, 1.26), (.46, .012, .014), '#57524e')
for i, (x, y, w) in enumerate(((.6, .32, 0), (.6, .45, .1), (.62, .6, -.05), (.8, .38, .05), (.78, .74, .3), (.58, .86, -.1))):
    rm = Matrix.Rotation(w, 3, 'Z')
    b.kasten((x, y, 1.288), (.19, .042, .042), ('#8a4326', '#6e3420', '#a5552e')[i % 3], rot=rm, ch=.3)
# Abzug über dem Grill
b.kasten((.76, .62, 2.16), (.52, 1.0, .20), '#7f7f7c', spitz=(.6, .5))
b.kasten((.80, .62, 2.35), (.26, .34, .2), '#6f6e6b')
# Regal
b.kasten((.90, -.95, 1.74), (.26, 1.4, .03), '#6e4e2e')
for y in (-1.55, -.35):
    b.kasten((.96, y, 1.67), (.14, .03, .12), '#4a3524')
for i, (y, c, h) in enumerate(((-1.56, '#c9382a', .22), (-1.42, '#d8a52a', .22), (-1.28, '#c9382a', .17), (-1.08, '#efe8d8', .14), (-.98, '#efe8d8', .20), (-.62, '#5a7a4a', .19))):
    dreh2((.9, y, 1.755), [(0, .045), (h, .045), (h + .02, .025), (h + .05, .02)], c, 7)
b.kasten((.9, -.80, 1.83), (.17, .16, .15), '#a9804a')
b.kasten((.9, -.45, 1.79), (.19, .14, .07), '#d0a060', ch=.3)
b.kasten((.9, -.45, 1.85), (.17, .13, .06), '#c08d4c', ch=.3)
# Schürze und Kelle am Haken
b.kasten((1.02, 1.45, 1.66), (.03, .34, .56), '#b9b09a', spitz=(1, .55))
b.kasten((1.0, 1.42, 1.58), (.012, .13, .16), '#8a3a26')
rohr((1.0, 1.78, 1.92), (1.0, 1.78, 1.55), .010, STAHL, 5)
b.kugel((.98, 1.78, 1.52), .05, STAHL, None, 7, 4, skal=(.5, 1, 1))

# --- Theke, Klappe, Markise --------------------------------------------------------
ty0, ty1 = -1.22, 1.62
for i in range(4):
    b.kasten((-1.60 + i * .15, (ty0 + ty1) / 2 + (.02, 0, -.015, .01)[i], 1.13 - (.012 if i == 0 else 0)), (.142, ty1 - ty0, .045), (THEKE, '#865f3a', '#987248', '#8a653e')[i])
b.kasten((-1.683, .55, 1.12), (.012, .7, .03), '#5a3a24')
for y in (-1.0, .2, 1.4):
    b.loft([((-1.2, y, .80), .02, .02, None, 0), ((-1.6, y, 1.10), .02, .02, None, 0)], '#5a4a40', Y, Z)
z = 1.153
def quetsch(x, y, c, kipp=0):
    dreh2((x, y, z), [(0, .034), (.14, .036), (.165, .020), (.17, .020)], c, 8)
    b.zacke((x, y, z + .17), (kipp, .1, 1), .014, .06, c, n=6)
quetsch(-1.45, -.35, '#d9a621')
quetsch(-1.40, -.25, '#b3241c', .4)
b.kasten((-1.45, -.36, z + .008), (.09, .10, .012), '#c9961e', ch=.3)
b.kasten((-1.40, .55, z + .06), (.13, .17, .12), '#6c6e70')
b.kasten((-1.40, .55, z + .13), (.09, .12, .03), '#efe8d8', rot=Matrix.Rotation(.3, 3, 'Z'))
dreh2((-1.45, .85, z), [(0, .035), (.11, .045)], '#d8d0b8', 8)
for i in range(4):
    b.kasten((-1.45 + (i % 2) * .02, .84 + i * .012, z + .14), (.008, .016, .1), '#e8e0c8', rot=Matrix.Rotation(.2 * (i - 1.5), 3, 'X'))
b.kasten((-1.42, 1.22, z + .012), (.20, .13, .02), '#ece6d6', spitz=(1.15, 1.2))
b.kasten((-1.42, 1.22, z + .035), (.17, .035, .035), '#8a4326', ch=.3, rot=Matrix.Rotation(.25, 3, 'Z'))
b.kasten((-1.42, 1.225, z + .056), (.11, .02, .006), '#b3241c', rot=Matrix.Rotation(.25, 3, 'Z'))
b.kasten((-1.38, -.85, z + .004), (.22, .17, .006), '#6a4426')
# Die Klappe steht nach außen, vorn etwas tiefer als hinten
kw = Vector((-.98, 0, .06))
ku = kw.normalized()
kn = Vector((-ku.z, 0, ku.x)) * -1
o = Vector((-B, 0, 2.13))
ka, ke = -1.17, 1.57
fl = rostkante([(ka, 0), (ke, 0)], .06, .16) + rostkante([(ke, .98), (ka, .98)], .07, .13) + rost(-.4, .5, .12, 1.4, 1) + rost(1.1, .3, .09)
p.blech(o + kn * .02, -Y, ku, [(-ke, 0), (-ka, 0), (-ka, .98), (-ke, .98)], STREIFEN, [([(-x, y) for x, y in q], c) for q, c in fl])
f = rostkante([(ka, .98), (ke, .98)][::-1], .06, .12) + rost(.9, .7, .1, 1.5, .9) + [(klecks(-.2, .5, .28, 1.7, .8), '#b39c6c'), (klecks(-.3, .45, .15, 1.8, .8), '#94784a')]
f += rostkante([(ka, .98), (ka, 0)][::-1], .05, .12)
p.blech(o - kn * .02, Y, ku, recht(ka, 0, ke, .98), '#c2b18c', f)
q = o + ku * .98
b.kasten(q, (.03, ke - ka, .05), '#a08a62')
for y in (ka, ke):
    b.kasten(o + ku * .49 + Y * y, (1.0, .02, .05), ROST, rot=Matrix.Rotation(math.asin(.06 / .98), 3, 'Y'))
rohr((-1.22, 1.5, 1.32), (-2.06, 1.5, 2.15), .016, STAHL, 6)
rohr((-1.45, 1.5, 1.545), (-1.68, 1.5, 1.775), .024, ROST, 6)
rohr((-1.23, -1.12, 1.62), (-1.84, -1.1, 2.15), .018, '#a07a44', 6)  # ein Besenstiel tut es auch
# Markise: Streifen aus Stoff, unten ausgefranst
n = 15
for i in range(n):
    a, e = ka + (ke - ka) * i / n, ka + (ke - ka) * (i + 1) / n
    l = random.uniform(.17, .23) * (.45 if i == 10 else 1)
    c = ('#8e2f28', '#c8ba98')[i % 2]
    x = q.x - .022
    fr = [(a, l * -.8), (a + (e - a) * .2, -l), (a + (e - a) * .35, -l * .78), (a + (e - a) * .55, -l * 1.08), (a + (e - a) * .7, -l * .85), (a + (e - a) * .88, -l * 1.02), (e, -l * .75)]
    um2 = fr + [(e, .035), (a, .035)]
    p.blech((x, 0, q.z), -Y, Z, [(-s, t) for s, t in um2], c, [([(-s, t) for s, t in klecks((a + e) / 2, -l * .4, .05)], '#7a5a3a')] if i in (3, 8, 12) else ())
    p.blech((x + .004, 0, q.z), Y, Z, um2, c)
for y, l in ((-.62, .12), (.31, .16), (.9, .10), (1.2, .14)):
    b.kasten((q.x - .02, y, q.z - .21 - l / 2), (.006, .008, l), '#c8ba98')

# --- Anbauteile ---------------------------------------------------------------------
# Flickblech mit Nieten
R = Matrix.Rotation(.10, 3, 'X')
b.kasten((-B - .008, 2.02, 1.52), (.018, .56, .42), '#7c8284', rot=R)
b.kasten((-B - .019, 2.10, 1.44), (.004, .22, .14), '#8f5a36', rot=R)
for i in range(4):
    for s in (-1, 1):
        b.kasten(Vector((-B - .02, 2.02, 1.52)) + R @ Vector((0, -.24 + i * .16, s * .18)), (.012, .022, .022), '#4e4a4a')
b.kasten((-B - .008, 2.24, .74), (.016, .22, .26), '#6b7a70', rot=Matrix.Rotation(-.14, 3, 'X'))
# Klebeband über einem Riss
for w in (.5, -.45):
    b.kasten((-B - .004, 2.12, 2.02), (.007, .34, .045), '#9a978c', rot=Matrix.Rotation(w, 3, 'X'))
# Dachlüfter
dreh2((.35, 1.55, DACH - .01), [(0, .17), (.13, .17), (.14, .12), (.2, .12)], '#77736e', 10)
dreh2((.35, 1.55, DACH + .19), [(0, .26), (.05, .25), (.12, .08)], '#9a8f82', 10)
b.kasten((.35, 1.30, DACH + .22), (.2, .012, .05), ROST)
b.kasten((-.3, -2.1, DACH + .05), (.5, .5, .1), '#5e4a44')
# Gasflasche am Heck
dreh2((-.92, -2.80, 0), [(0, .13), (.03, .155), (.50, .155), (.58, .11), (.62, .05), (.66, .05)], '#8b8f8a', 10)
dreh2((-.92, -2.80, .10), [(0, .158), (.12, .158)], '#a5341f', 10)
b.loft([((-.92, -2.80, .64), .11, .11, None), ((-.92, -2.80, .74), .11, .11, None)], '#6c6a66', n=8, unten=False, oben=False)
rohr((-.92, -2.80, .70), (-.78, -2.72, .86), .013, '#b3641e', 5)
rohr((-.78, -2.72, .86), (-.70, -2.52, .84), .013, '#b3641e', 5)
b.kasten((-.92, -2.66, .42), (.36, .02, .03), '#4a3a34')
# Stromkabel zur Mauer
weg = [(.6, -2.5, .95), (.66, -2.62, .5), (.78, -2.72, .03), (1.1, -2.95, .015), (1.45, -2.75, .015), (1.8, -3.0, .015), (2.1, -2.9, .02), (2.22, -2.9, .5), (2.22, -2.9, .95)]
for a, e in zip(weg, weg[1:]):
    rohr(a, e, .014, '#c4621a', 5)
b.kasten((2.21, -2.9, 1.0), (.07, .12, .16), '#b9b6ae')
# Plastikwurst im Brötchen auf dem Dach
wm = Vector((-.15, -.15, 3.98))
for y in (-.62, .62):
    rohr((wm.x, wm.y + y, DACH - .02), (wm.x, wm.y + y * .95, 3.78), .03, '#5e4a44', 6)
    rohr((wm.x + .5, wm.y + y, DACH - .02), (wm.x, wm.y + y * .9, 3.62), .014, '#5e4a44', 5)
def biege(t):
    return wm + Vector((0, t * 1.22, .20 * t * t))
ringe = []
for i in range(13):
    t = -1 + i / 6
    r = .175 * (1 - max(0, abs(t) - .80) ** 2 * 22) if abs(t) < 1 else .02
    ringe.append((biege(t), r, r, None, 0, '#a84c2c' if i not in (3, 8) else '#bd6a4a'))
b.loft(ringe, '#a84c2c', X, Z, n=10)
for t in (-1, 1):
    b.kasten(biege(t * 1.02), (.05, .08, .05), '#7a3420')
for s in (-1, 1):
    r2 = []
    for i in range(9):
        t = -1 + i / 4
        r = math.sqrt(max(0, 1 - (t * .97) ** 2))
        m = biege(t * .78) + Vector((s * .16, 0, -.085))
        r2.append((m, .03 + .13 * r, .02 + .17 * r, None, 0, '#c4924e' if i != (2 if s < 0 else 5) else '#e4ddcc'))
    b.loft(r2, '#c4924e', X, Z, n=9)
alt = None
for i in range(15):
    t = -.84 + i * .12
    q = biege(t) + Vector(((-.105 if i % 2 else .02), 0, .155 if i % 2 else .182))
    if alt and i != 9:
        rohr(alt, q, .024, '#dba828', 5)
    alt = q
b.kasten(biege(.42) + Vector((-.155, 0, .06)), (.03, .16, .10), '#e4ddcc', rot=Matrix.Rotation(.4, 3, 'X'))
# Vogeldreck
for t, x in ((-.3, .06), (.55, -.03), (.62, .08)):
    b.kasten(biege(t) + Vector((x, 0, .172)), (.05, .07, .012), '#e8e6de')

# Fassung der Röhre
b.kasten((xi - .03, .15, 2.13), (.06, 1.62, .07), '#b8b4aa')
for y in (-.62, .92):
    b.kasten((xi - .075, y, 2.09), (.05, .04, .07), '#d8d4c8')
b.kasten((xi - .072, .4, 2.12), (.012, .5, .05), '#8a6a3a')

ob1 = b.objekt('imbisswagen', fleck)
ob2 = p.objekt('bleche')
print('IMBISS Teile', sum(len(q) - 2 for q in b.f), 'Bleche', len(p.f))
for o_ in bpy.context.scene.objects:
    o_.select_set(True)
bpy.context.view_layer.objects.active = ob1
bpy.ops.object.join()
bpy.ops.object.select_all(action='DESELECT')

b = Bau()
rohr((xi - .085, -.60, 2.075), (xi - .085, .90, 2.075), .020, '#fff2c8', 8, 'Leuchten')
b.objekt('imbiss_roehre')

exportieren(ZIEL)
for o_ in bpy.data.objects:
    o_.data.calc_loop_triangles()
    print('IMBISS', o_.name, len(o_.data.loop_triangles), 'Dreiecke', [m.name for m in o_.data.materials])
