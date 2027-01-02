"""Marias Wagen, sein Innenraum und die beiden sitzenden Figuren für die nächtliche Fahrt (Pflichtenheft, Kapitel 16).
Alles steht im selben Maß: Mitte des Wagens auf der Straße, er fährt nach −y, die Fahrerin sitzt bei +x.
Aufruf: blender -b --python-exit-code 1 -P maria.py -- ZIELORDNER [wagen innen figuren fern]"""
import os, sys, math, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bau import *
from mathutils.bvhtree import BVHTree

ZIEL = sys.argv[sys.argv.index('--') + 1]
NUR = sys.argv[sys.argv.index('--') + 2:]
SITZ = .37          # Abstand der Sitze von der Mitte
GROSS = .9          # Maß der Köpfe gegenüber der stehenden Figur


def lerp(a, b, t):
    return a + (b - a) * t


def stufe(a, b, x):
    t = min(1, max(0, (x - a) / (b - a)))
    return t * t * (3 - 2 * t)


def glocke(x, m, s):
    return math.exp(-((x - m) / s) ** 2)


def tafel(z, stufen):
    """Weicher Wert zwischen Stützstellen (z, werte...)"""
    if z <= stufen[0][0]:
        return stufen[0][1:]
    for a, b in zip(stufen, stufen[1:]):
        if z <= b[0]:
            t = stufe(a[0], b[0], z)
            return tuple(lerp(p, q, t) for p, q in zip(a[1:], b[1:]))
    return stufen[-1][1:]


def hell(hexwert, f):
    r, g, b, a = farbe(hexwert)
    return (min(1, r * f), min(1, g * f), min(1, b * f), a)


def mix(a, b, t):
    a, b = farbe(a) if isinstance(a, str) else a, farbe(b) if isinstance(b, str) else b
    return tuple(lerp(p, q, t) for p, q in zip(a, b))


def dreh(*teile):
    R = Matrix.Identity(3)
    for a, w in zip(teile[::2], teile[1::2]):
        R = Matrix.Rotation(math.radians(w), 3, a.upper()) @ R
    return R


def bogen(w, vorn, hinten, e, n, dicht=1.0):
    """Abgerundeter Querschnitt, beginnt vorn in der Mitte. dicht über 1 legt mehr Punkte nach vorn."""
    aus = []
    for i in range(n):
        t = i / n * 2
        t = t if t <= 1 else t - 2
        a = math.copysign(abs(t) ** dicht, t) * math.pi
        s, c = math.sin(a), math.cos(a)
        aus.append((w * math.copysign(abs(s) ** (2 / e), s), -(vorn if c > 0 else hinten) * math.copysign(abs(c) ** (2 / e), c)))
    return aus


def rausch3(p, dicht, saat=0):
    """Weiches Rauschen von 0 bis 1 im Raum"""
    q = [c * dicht + saat * 7.3 for c in p]
    k = [math.floor(c) for c in q]
    f = [(c - i) ** 2 * (3 - 2 * (c - i)) for c, i in zip(q, k)]
    wert = lambda i, j, l: (math.sin(i * 127.1 + j * 311.7 + l * 74.7) * 43758.5453) % 1
    s = 0
    for i in (0, 1):
        for j in (0, 1):
            for l in (0, 1):
                s += wert(k[0] + i, k[1] + j, k[2] + l) * (f[0] if i else 1 - f[0]) * (f[1] if j else 1 - f[1]) * (f[2] if l else 1 - f[2])
    return s


def schmutz_wagen(p, n, c):
    """Matter, vergilbter Lack mit Schmutzrand unten und Spritzern an den Radläufen"""
    nass = stufe(.86, .26, p.z + .22 * rausch3(p, 4.5) + .10 * rausch3(p, 13, 1))
    rad = max(0, max(1 - abs(math.hypot(p.y - a, p.z - RADIUS) - .43) / .16 for a in ACHSEN)) if abs(p.x) > .6 else 0
    c = mix(c, '#d6c8a8', .10 + .18 * rausch3(p, 3, 2))
    return mix(c, '#6e5a42', min(.88, .85 * nass + .65 * rad * rausch3(p, 9, 3)))


def schmutz_innen(p, n, c):
    """Flecken, abgewetzte Kanten, vergilbter Himmel"""
    f = stufe(.52, .80, rausch3(p, 6) * .7 + rausch3(p, 19, 1) * .3)
    c = mix(c, '#6a4a30', .08 + .36 * f)
    if p.z > 1.40:
        rand = rausch3(p, 5, 4)
        c = mix(c, '#7a5a34', .35 * stufe(.45, .62, rand) + .35 * glocke(rand, .52, .03))
    if p.z < .42:
        c = mix(c, '#5a4632', .35 + .3 * rausch3(p, 14, 5))
    return c


class Fein(Bau):
    """Baukasten für feine Netze: Gitter, Schläuche, Platten. Vierecke zerfallen in Dreiecke, jedes hat seine eigene Fläche."""

    def __init__(self):
        super().__init__()
        self.nach = {}

    def gitter(self, reihen, col, g=None, rund=False, mat='Farbe', nach=None, lass=None):
        """reihen von Punkten. col und g dürfen Funktionen (i, j, Punkt) sein. nach: Richtung oder Funktion, wohin die Fläche zeigt."""
        idx = [[self._punkt(q, g(i, j, Vector(q)) if callable(g) else g) for j, q in enumerate(r)] for i, r in enumerate(reihen)]
        n = len(reihen[0])
        for i in range(len(reihen) - 1):
            for j in range(n if rund else n - 1):
                if lass and lass(i, j):
                    continue
                k = (j + 1) % n
                q = [idx[i][j], idx[i][k], idx[i + 1][k], idx[i + 1][j]]
                m = sum((self.v[x] for x in q), Vector()) / 4
                c = col(i, j, m) if callable(col) else col
                for d in ((0, 1, 2), (0, 2, 3)) if (i + j) % 2 else ((0, 1, 3), (1, 2, 3)):
                    if nach is not None:
                        self.nach[len(self.f)] = nach(m) if callable(nach) else Vector(nach)
                    self._flaeche([q[x] for x in d], c, mat)
        return idx

    def deckel(self, ring, col, mat='Farbe'):
        m = self._punkt(sum((self.v[i] for i in ring), Vector()) / len(ring), self.gew[ring[0]])
        for a, b in zip(ring, ring[1:] + ring[:1]):
            self._flaeche([m, a, b], col, mat)

    def schlauch(self, punkte, radien, col, g=None, n=12, mat='Farbe', hoch=None, zu=True, wirr=None, e=2.0):
        """Schlauch entlang der Punkte. radien: Zahl oder (quer, hoch). wirr(i, j) verschiebt nach außen, für Falten."""
        P = [Vector(p) for p in punkte]
        reihen = []
        u = None
        for i, p in enumerate(P):
            d = (P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)]).normalized()
            if u is None:
                h = Vector(hoch) if hoch else (Z if abs(d.z) < .9 else Y)
                u = d.cross(h).normalized()
            u = (u - d * u.dot(d)).normalized()
            v = u.cross(d)
            r = radien[i] if isinstance(radien, list) else radien
            ru, rv = r if isinstance(r, (list, tuple)) else (r, r)
            ring = []
            for j in range(n):
                a = 2 * math.pi * (j + .5) / n
                c, s = math.cos(a), math.sin(a)
                f = 1 + (wirr(i, j) if wirr else 0)
                ring.append(p + u * ru * f * math.copysign(abs(c) ** (2 / e), c) + v * rv * f * math.copysign(abs(s) ** (2 / e), s))
            reihen.append(ring)
        c0 = col if not callable(col) else None
        idx = self.gitter(reihen, col, (lambda i, j, q: g(i)) if callable(g) else g, True, mat)
        if zu:
            self.deckel(idx[0], c0 or col(0, 0, P[0]), mat)
            self.deckel(idx[-1], c0 or col(len(P) - 2, 0, P[-1]), mat)
        return idx

    def ei(self, m, r, col, g=None, n=14, reihen=9, mat='Farbe', rot=None):
        """Kugel mit drei Halbmessern"""
        return self.kugel(m, 1.0, col, g, n, reihen, mat, r, rot)

    def reif(self, m, r, dick, col, u=X, v=Y, n=24, k=8, g=None, mat='Farbe', von=0, bis=360):
        m = Vector(m)
        ganz = bis - von >= 360
        zahl = n if ganz else n + 1
        reihen = []
        w = u.cross(v)
        for i in range(zahl):
            a = math.radians(lerp(von, bis, i / n))
            q = u * math.cos(a) + v * math.sin(a)
            reihen.append([m + q * (r + dick * math.cos(2 * math.pi * j / k)) + w * dick * math.sin(2 * math.pi * j / k) for j in range(k)])
        if ganz:
            reihen.append(reihen[0])
        return self.gitter(reihen, col, g, True, mat)

    def polster(self, m, groesse, col, rot=None, g=None, rund=.25, bauchig=.0, n=6, mat='Farbe'):
        """Kasten mit runden Kanten, die Flächen wölben sich um bauchig nach außen"""
        R = rot or Matrix.Identity(3)
        m = Vector(m)
        h = [s / 2 for s in groesse]
        r = min(h) * rund * 2
        ringe = []
        for a in (90, 60, 30, 0):
            ringe.append((-(h[2] - r) - r * math.sin(math.radians(a)), r * (1 - math.cos(math.radians(a)))))
        ringe += [(lerp(-(h[2] - r), h[2] - r, i / n), 0) for i in range(1, n)]
        for a in (0, 30, 60, 90):
            ringe.append(((h[2] - r) + r * math.sin(math.radians(a)), r * (1 - math.cos(math.radians(a)))))
        reihen = []
        for z, ein in ringe:
            w = bauchig * (1 - (z / h[2]) ** 2)
            p = []
            hx, hy = h[0] - ein + w, h[1] - ein + w
            for cx, cy, von in ((1, 1, 0), (-1, 1, 90), (-1, -1, 180), (1, -1, 270)):
                for a in (0, 30, 60, 90):
                    w2 = math.radians(von + a)
                    p.append(m + R @ Vector((cx * (hx - r) + r * math.cos(w2), cy * (hy - r) + r * math.sin(w2), z)))
            reihen.append(p)
        idx = self.gitter(reihen, col, g, True, mat)
        c = col if not callable(col) else col(0, 0, m)
        self.deckel(idx[0], c, mat)
        self.deckel(idx[-1], c, mat)
        return self

    def dreieck_koerper(self):
        """Zerlegt alle übrigen Vielecke in Dreiecke"""
        f, ff, fm, nach = [], [], [], {}
        for i, (a, b, c) in enumerate(zip(self.f, self.ff, self.fm)):
            for j in range(1, len(a) - 1):
                if i in self.nach:
                    nach[len(f)] = self.nach[i]
                f.append([a[0], a[j], a[j + 1]])
                ff.append(b)
                fm.append(c)
        self.f, self.ff, self.fm, self.nach = f, ff, fm, nach

    def netz(self, name, formen=None, ursprung=None, streu=.05, schmutz=None):
        """Wie objekt, aber gerichtete Flächen behalten ihre Seite. formen: Name -> andere Lage aller Punkte."""
        self.dreieck_koerper()
        o = Vector(ursprung or (0, 0, 0))
        me = bpy.data.meshes.new(name)
        me.from_pydata([p - o for p in self.v], [], self.f)
        namen = list(dict.fromkeys(self.fm))
        for n in namen:
            me.materials.append(material(n))
        for p, m in zip(me.polygons, self.fm):
            p.material_index = namen.index(m)
        bm = bmesh.new()
        bm.from_mesh(me)
        bm.faces.ensure_lookup_table()
        frei = [f for f in bm.faces if f.index not in self.nach]
        bmesh.ops.recalc_face_normals(bm, faces=frei)
        for i, d in self.nach.items():
            f = bm.faces[i]
            f.normal_update()
            if f.normal.dot(d) < 0:
                f.normal_flip()
        bm.to_mesh(me)
        bm.free()
        ca = me.color_attributes.new('Farbe', 'FLOAT_COLOR', 'CORNER')
        zufall = random.Random(name)
        for p, c, m in zip(me.polygons, self.ff, self.fm):
            f = 1.0 if m != 'Farbe' else (1 + zufall.uniform(-streu, streu)) * (1.06 if p.normal.z > .5 else (.80 if p.normal.z < -.6 else 1))
            if schmutz and m == 'Farbe':
                c = schmutz(p.center, p.normal, c)
            for li in p.loop_indices:
                ca.data[li].color = (min(1, c[0] * f), min(1, c[1] * f), min(1, c[2] * f), c[3])
        ob = bpy.data.objects.new(name, me)
        bpy.context.scene.collection.objects.link(ob)
        for i, gw in enumerate(self.gew):
            for g, w in gw.items():
                (ob.vertex_groups.get(g) or ob.vertex_groups.new(name=g)).add([i], w, 'REPLACE')
        if formen:
            ob.shape_key_add(name='Grund')
            for n, punkte in formen.items():
                k = ob.shape_key_add(name=n)
                for d, p in zip(k.data, punkte):
                    d.co = p - o
        if ursprung:
            ob.location = o
        print('TEIL %-22s %6d Dreiecke, %d Flächenarten' % (name, len(self.f), len(namen)))
        return ob


# ====================================================================== Wagen
WEISS, KUNST, FUGE, GLAS = '#eceae6', '#26262c', '#3c3c44', '#7f97a8'
ACHSEN = (-1.33, 1.34)
RADIUS = .345
VORN, HINTEN = -2.18, 2.18
BELT = ((-2.2, .80), (-1.95, .90), (-1.5, .975), (-.95, 1.02), (.4, 1.035), (1.6, 1.07), (2.2, 1.08))


def umriss(n=128):
    """Umriss des Wagens von oben, gleichmäßig geteilt"""
    fein = []
    for x, y in bogen(.905, -VORN, HINTEN, 6.5, 2400):
        # Vorn leicht gepfeilt, hinten eckiger
        fein.append(Vector((x, y + (.10 * (abs(x) / .905) ** 2.4 if y < -1.5 else (-.05 * (abs(x) / .905) ** 3 if y > 1.6 else 0)))))
    lang = [0]
    for a, b in zip(fein, fein[1:] + fein[:1]):
        lang.append(lang[-1] + (b - a).length)
    aus, k = [], 0
    for i in range(n):
        s = lang[-1] * i / n
        while lang[k + 1] < s:
            k += 1
        aus.append(fein[k].lerp(fein[(k + 1) % len(fein)], (s - lang[k]) / (lang[k + 1] - lang[k])))
    return aus


UMRISS_FEIN = umriss(600)
# Höhe im Anteil, Einzug seitlich, Einzug vorn, Einzug hinten
SEITE = ((0, .045, .10, .10), (.05, .012, .05, .05), (.16, .000, .010, .02), (.17, .010, .012, .022), (.30, .012, .004, .008), (.44, .010, .0, .0), (.58, .004, .004, .0), (.66, -.004, .012, .004), (.70, .006, .020, .010), (.80, .016, .045, .022), (.90, .024, .085, .036), (.97, .036, .13, .05), (1.0, .055, .165, .07))


def unterkante(y):
    z = .235
    for a in ACHSEN:
        d = abs(y - a)
        if d < .425:
            z = max(z, .345 + math.sqrt(.425 ** 2 - d * d))
    return z


def koerperpunkt(q, t):
    _, s, v, h = (0, *tafel(t, SEITE))
    seite = stufe(.70, .90, abs(q.x))
    ein = lerp(v if q.y < 0 else h, s, seite)
    y = q.y * (1 - ein / 2.18 * (1 - seite * .55))
    x = q.x * (1 - (s if seite > 0 else v * .15) / .905)
    zt = tafel(q.y, BELT)[0]
    zb = lerp(.215, unterkante(q.y), seite)
    return Vector((x, y, lerp(zb, zt, t)))


def stirn(x, z, aus=0.0, hinten=False):
    """Punkt auf Front oder Heck zu Quer- und Höhenlage"""
    beste, weit = None, 9
    for q in UMRISS_FEIN:
        if (q.y > 0) != hinten or q.x * x < 0 or abs(q.y) < 1.6:
            continue
        zt, zb = tafel(q.y, BELT)[0], lerp(.215, unterkante(q.y), stufe(.70, .90, abs(q.x)))
        p = koerperpunkt(q, min(1, max(0, (z - zb) / (zt - zb))))
        if abs(p.x - x) < weit:
            beste, weit = p, abs(p.x - x)
    return Vector((x, beste.y + (aus if hinten else -aus), z))


def flanke(y, z, aus=0.0, v=1):
    """Punkt auf der Seitenwand"""
    zt, zb = tafel(y, BELT)[0], unterkante(y)
    t = min(1, max(0, (z - zb) / (zt - zb)))
    w = .905 * (1 - tafel(t, SEITE)[0] / .905)
    e = (abs(y) / 2.18) ** 6.5
    w *= max(0, 1 - e) ** (1 / 6.5)
    return Vector((v * (w + aus), y, z))


def saeule(y, h, v=1, aus=0.0):
    """Punkt auf der Seite über der Fensterlinie, h von 0 bis 1 bis zur Dachkante"""
    zt = tafel(y, BELT)[0]
    return Vector((v * (lerp(.852, .615, h ** 1.15) + aus), y, lerp(zt - .008, 1.505, h)))


def wagen():
    b = Fein()
    ring = umriss()
    ts = [0, .05, .10, .16, .17, .24, .32, .40, .48, .55, .61, .66, .70, .75, .80, .86, .92, .96, 1.0]
    reihen = [[koerperpunkt(q, t) for q in ring] for t in ts]

    def lack(i, j, m):
        if ts[i] < .165 or (m.y < -1.9 and m.z < .40) or (m.y > 1.95 and m.z < .48):
            return KUNST
        return WEISS
    b.gitter(reihen, lack, rund=True, nach=lambda m: Vector((m.x * 1.6, m.y * .7 if abs(m.y) > 1.9 else 0, .1)))
    # Haube: die Punkte links und rechts gehören zusammen
    N = len(ring)
    oben = reihen[-1]
    vorn = [i for i in range(1, N // 2) if oben[i].y < -.98]
    zeilen = []
    for i in vorn:
        a, c = oben[N - i], oben[i]
        w = max(.001, abs(c.x))
        z = []
        for k in range(17):
            x = lerp(a.x, c.x, k / 16)
            f = min(1, w / .6)
            woelb = .045 * (1 - (x / w) ** 2) * f * stufe(-2.12, -1.70, a.y) + .012 * f * stufe(-2.05, -1.80, a.y) * (glocke(abs(x), .50, .05) + stufe(.62, .5, abs(x)) * .3)
            z.append(Vector((x, lerp(a.y, c.y, k / 16) , a.z + woelb)))
        zeilen.append(z)
    b.gitter(zeilen, WEISS, nach=Z)
    # Fuge der Haube, Windlauf und Wischer
    for v in (1, -1):
        b.schlauch([(v * .66, y, tafel(y, BELT)[0] + .021 - .012 * abs(y + 1.4)) for y in (-1.95, -1.75, -1.5, -1.25, -1.02)], .0035, FUGE, n=4)
    b.gitter([[Vector((x, y + .10 * (x / .8) ** 2, z)) for x in [lerp(-.80, .80, k / 14) for k in range(15)]] for y, z in ((-1.04, 1.045), (-.98, 1.035), (-.93, 1.045))], KUNST, nach=Z)
    for x0, x1 in ((.60, .02), (-.02, -.58)):
        b.schlauch([(x0, -.955, 1.062), (lerp(x0, x1, .5), -.945, 1.072), (x1, -.93, 1.078)], [.008, .007, .004], '#15151a', n=5)
    # Dach
    dach = []
    quer = [math.copysign(1 - (1 - abs(t)) ** 1.8, t) for t in [k / 11 - 1 for k in range(23)]]
    for i in range(19):
        y = lerp(-.24, 1.74, i / 18)
        dach.append([Vector((t * .632, y + (1 - t * t) * lerp(-.055, .02, i / 18), 1.487 + (.082 - .022 * abs(i / 9 - 1) ** 3) * math.sqrt(max(0, 1 - abs(t) ** 5)))) for t in quer])
    b.gitter(dach, WEISS, nach=lambda m: Vector((m.x * .8, 0, 1)))
    for v in (1, -1):
        b.schlauch([(v * .525, -.02, 1.545), (v * .53, .06, 1.596), (v * .53, .8, 1.612), (v * .53, 1.46, 1.596), (v * .525, 1.56, 1.540)], .013, '#9a9ca4', n=8)
        b.schlauch([(v * .623, y, 1.500) for y in (-.25, .3, .9, 1.74)], (.010, .016), KUNST, n=6)
    b.loft([((0, 1.50, 1.545), .022, .075, None), ((0, 1.545, 1.61), .006, .03, None)], WEISS)
    # Dachspoiler
    b.polster((0, 1.80, 1.515), (1.16, .16, .030), WEISS, rot=dreh('x', -6), rund=.3)
    b.kasten((0, 1.882, 1.505), (.36, .008, .014), '#8a1420', mat='Leuchten')

    def platte(unten0, unten1, oben0, oben1, col, h0=0.0, h1=1.0, dick=.030, v=1, aus=.0, n=5):
        """Säule zwischen Fensterlinie und Dachkante"""
        reihen = []
        for i in range(n + 1):
            h = lerp(h0, h1, i / n)
            y0, y1 = lerp(unten0, oben0, h), lerp(unten1, oben1, h)
            a = [saeule(lerp(y0, y1, k / 2), h, v, aus) for k in range(3)]
            reihen.append(a + [q - Vector((v * dick, 0, .0)) for q in reversed(a)])
        idx = b.gitter(reihen, col, rund=True)
        b.deckel(idx[0], col)
        b.deckel(idx[-1], col)

    for v in (1, -1):
        platte(-1.00, -.90, -.27, -.185, WEISS, v=v, n=8)
        platte(.40, .50, .40, .50, '#17171c', v=v, aus=.002)
        platte(1.24, 1.32, 1.20, 1.28, '#17171c', v=v, aus=.002)
        platte(1.74, 1.985, 1.50, 1.76, WEISS, v=v, dick=.05)
        # Leisten um die Fenster
        b.schlauch([saeule(y, .012, v, .006) for y in (-.92, -.5, 0, .5, 1.0, 1.5, 1.80)], (.010, .008), '#17171c', n=6)
        b.schlauch([saeule(y, .985, v, .006) for y in (-.18, .2, .6, 1.0, 1.52)], (.012, .009), '#17171c', n=6)
        # Türfugen, Griffe, Zierleiste, Schweller
        for linie in ([(-.86, .985), (-.90, .82), (-.88, .60), (-.80, .42), (-.74, .33)], [(.45, 1.02), (.46, .8), (.46, .5), (.45, .33)], [(1.30, 1.03), (1.33, .88), (1.20, .82), (1.02, .70), (.92, .52), (.86, .34)], [(-.74, .335), (-.2, .33), (.3, .33), (.86, .335)]):
            dicht = []
            for (y0, z0), (y1, z1) in zip(linie, linie[1:]):
                dicht += [flanke(lerp(y0, y1, k / 4), lerp(z0, z1, k / 4), .0008, v) for k in range(4)]
            b.schlauch(dicht + [flanke(*linie[-1], .0008, v)], .0045, FUGE, n=4)
        for y in (.26, 1.13):
            b.polster(flanke(y, .885, .012, v), (.022, .20, .026), WEISS, rund=.4)
            b.polster(flanke(y, .870, .000, v), (.010, .13, .040), KUNST, rund=.4)
        b.schlauch([flanke(y, .445, .008, v) for y in (-.80, -.3, .3, .82)], (.012, .020), '#a4a6ae', n=6)
        # Radläufe
        for a in ACHSEN:
            b.gitter([[flanke(a, .5, 0, v) * 0 + Vector((v * x, a + math.cos(w) * r, .345 + math.sin(w) * r)) for x, r in ((.80, .420), (.913, .417), (.922, .425), (.920, .452), (.905, .468))]
                      for w in [math.radians(lerp(-14, 194, k / 22)) for k in range(23)]], KUNST, nach=lambda m, a=a: Vector((v * 1.2, 0, 0)) + (Vector((0, m.y - a, m.z - .345)).normalized() * (.4 if abs(m.x) > .9 and (Vector((m.y - a, m.z - .345)).length > .43) else -1.2)))
            # Radkasten
            b.gitter([[Vector((v * x, a + math.cos(w) * .43, .345 + math.sin(w) * .43)) for x in (.60, .90)] for w in [math.radians(lerp(-20, 200, k / 14)) for k in range(15)]], '#101014', nach=lambda m, a=a: Vector((0, a - m.y, .345 - m.z)))
            b.gitter([[Vector((v * .60, a + math.cos(w) * r, .345 + math.sin(w) * r)) for r in (.02, .43)] for w in [math.radians(lerp(-18, 198, k / 18)) for k in range(19)]], '#101014', nach=(v, 0, 0))
        # Außenspiegel
        b.schlauch([saeule(-.70, .03, v, -.01), saeule(-.70, .10, v, .05), saeule(-.70, .16, v, .09)], [(.030, .014), (.028, .013), (.022, .012)], KUNST, n=8)
        m = saeule(-.70, .22, v, .15)
        b.polster(m, (.21, .095, .135), WEISS, rund=.42, rot=dreh('z', v * 8))
        b.polster(m + Vector((0, .046, 0)), (.175, .012, .105), '#9fb2c6', rund=.4, rot=dreh('z', v * 8), mat='Spiegel')
        b.polster(m + Vector((v * .02, -.046, -.03)), (.15, .010, .014), '#f0a040', rund=.4, rot=dreh('z', v * 8))
        # Scheinwerfer: dunkles Gehäuse, Lichtleiste, zwei Linsen
        XL = [lerp(.42, .845, k / 14) for k in range(15)]
        def leuchte(unten, oben, tief, col, mat, hinten=False):
            b.gitter([[stirn(v * x, h(k / 14), a, hinten) for k, x in enumerate(XL)] for h, a in ((unten, -.02), (unten, tief), (oben, tief), (oben, -.02))], col, mat=mat, nach=lambda m: Vector((v * max(0, abs(m.x) - .5), 1 if hinten else -1, 0)))
        leuchte(lambda t: lerp(.705, .735, t), lambda t: lerp(.775, .835, t), .006, '#17181f', 'Farbe')
        leuchte(lambda t: lerp(.766, .815, t), lambda t: lerp(.774, .828, t), .010, '#fff4dc', 'Leuchten')
        for x in (.53, .63, .73):
            q = stirn(v * x, lerp(.735, .775, (x - .42) / .42), .004)
            b.schlauch([q, q + Vector((v * .003, -.010, 0))], .021, '#8d929c', n=14)
            b.schlauch([q + Vector((v * .003, -.010, 0)), q + Vector((v * .004, -.013, 0))], .016, '#ffe9c0', n=14, mat='Leuchten')
        # Lufteinlass außen und Nebelleuchte
        b.polster(stirn(v * .70, .44, -.018), (.22, .07, .15), '#121217', rot=dreh('z', v * 22), rund=.3)
        for k in range(3):
            b.kasten(stirn(v * .70, .395 + k * .045, .020), (.17, .010, .010), '#50525c', rot=dreh('z', v * 22))
        # Rückleuchten
        leuchte(lambda t: lerp(.865, .850, t), lambda t: lerp(.935, .960, t), .008, '#6a1018', 'Farbe', True)
        leuchte(lambda t: lerp(.905, .915, t), lambda t: lerp(.918, .934, t), .012, '#ff2a30', 'Leuchten', True)
        leuchte(lambda t: lerp(.880, .868, t), lambda t: lerp(.888, .880, t), .012, '#c01a22', 'Leuchten', True)
        b.schlauch([(v * .52, 2.05, .29), (v * .52, 2.16, .285)], .034, '#9a9ca4', n=12)
        b.schlauch([(v * .52, 2.155, .285), (v * .52, 2.165, .285)], .026, '#08080a', n=12)
    # Front: schmaler Schlitz zwischen den Lampen, darunter ein breiter Einlass mit Querstreben
    def front(x, z, aus):
        return stirn(x, z, aus)
    b.gitter([[front(x, z, a) for x in [lerp(-.42, .42, k / 12) for k in range(13)]] for z, a in ((.722, -.02), (.730, .012), (.782, .008), (.792, -.02))], '#15151b', nach=(0, -1, 0))
    b.schlauch([front(x, .757, .014) for x in [lerp(-.42, .42, k / 10) for k in range(11)]], .005, '#8a8c96', n=5)
    b.gitter([[front(x * (1 - .10 * (z < .4)), z, a) for x in [lerp(-.50, .50, k / 14) for k in range(15)]] for z, a in ((.345, -.02), (.352, .014), (.560, .020), (.572, -.02))], '#101015', nach=(0, -1, 0))
    for k in range(5):
        b.schlauch([front(x, .385 + k * .040, .022) for x in [lerp(-.47, .47, i / 10) for i in range(11)]], .006, '#4a4c56', n=5)
    b.schlauch([front(x, .285, .03) for x in [lerp(-.55, .55, i / 8) for i in range(9)]], (.022, .016), '#a4a6ae', n=8)
    b.polster(front(0, .475, .030), (.46, .014, .105), '#f0eee6', rund=.2)
    b.polster(front(0, .475, .037), (.43, .006, .085), '#dcd8cc', rund=.2)
    # Heck: Scheibenrahmen, Klappe, Kennzeichen, Stoßfänger
    b.gitter([[Vector((x, lerp(2.045, 1.79, h) - .05 * (abs(x) / .8) ** 2, lerp(1.075, 1.505, h))) for x in [lerp(-1, 1, k / 10) * lerp(.80, .60, h) for k in range(11)]] for h in (0, .12)], WEISS, nach=(0, 1, .3))
    b.schlauch([*[stirn(x, z, .001, True) for x, z in ((-.72, .80), (-.66, .66), (-.5, .60), (-.2, .58), (.2, .58), (.5, .60), (.66, .66), (.72, .80))]], .005, FUGE, n=4)
    b.polster(stirn(0.001, .72, .006, True), (.46, .014, .105), '#f0eee6', rund=.2)
    b.polster(stirn(0.001, .815, .004, True), (.50, .03, .025), '#a4a6ae', rund=.4)
    b.schlauch([stirn(x or .001, .33, .004, True) for x in (-.55, -.2, .2, .55)], (.022, .03), '#a4a6ae', n=8)
    b.schlauch([(0, 2.035, 1.10), (.16, 1.99, 1.15), (.30, 1.95, 1.19)], .008, '#15151a', n=5)
    # Unterboden
    b.gitter([[Vector((x, y, .235)) for x in (-.60, 0, .60)] for y in (-2.0, -1, 0, 1, 2.0)], '#121216', nach=-Z)
    # Scheiben: außen getönt, die Fahrertür hat ihre heruntergelassen
    s = [[Vector((lerp(-1, 1, k / 10) * lerp(.79, .595, h), lerp(-1.0, -.275, h) + lerp(.13, .06, h) * (lerp(-1, 1, k / 10)) ** 2 - .035 * math.sin(math.pi * h), lerp(1.045, 1.505, h))) for k in range(11)] for h in (0, .2, .4, .6, .8, 1)]
    b.gitter(s, GLAS, mat='Glas', nach=(0, -1, 1))
    b.gitter([[Vector((x, lerp(2.045, 1.79, h) - .05 * (abs(x) / .8) ** 2, lerp(1.075, 1.505, h))) for x in [lerp(-1, 1, k / 8) * lerp(.80, .60, h) for k in range(9)]] for h in (.12, .4, .7, 1)], '#2a3340', mat='Glas', nach=(0, 1, 1))
    for v in (1, -1):
        def scheibe(u0, u1, o0, o1, col):
            b.gitter([[saeule(lerp(lerp(u0, o0, h), lerp(u1, o1, h), k / 3), h, v, -.012) for k in range(4)] for h in (0, .25, .5, .75, 1)], col, mat='Glas', nach=(v, 0, .2))
        if v < 0:
            scheibe(-.92, .41, -.19, .41, GLAS)
        scheibe(.50, 1.25, .50, 1.21, '#3a4654')
        scheibe(1.32, 1.76, 1.28, 1.52, '#3a4654')
    # Kratzer an der Tür, eine Beule mit Rost und Klebeband am Spiegel
    zufall = random.Random(8)
    for v in (1, -1):
        for k in range(7):
            y, z = zufall.uniform(-.7, 1.1), zufall.uniform(.52, .86)
            b.schlauch([flanke(y + t * zufall.uniform(.14, .42), z + t * zufall.uniform(-.03, .03), .0015, v) for t in (0, .35, .7, 1)], .0022, '#77716a', n=4)
        for k in range(9):
            q = flanke(zufall.uniform(.86, 1.0), zufall.uniform(.40, .62), .001, v)
            b.ei(q, (.004, zufall.uniform(.008, .026), zufall.uniform(.006, .018)), '#8a4a26', None, 9, 5)
    b.netz('wagen', schmutz=schmutz_wagen)

    # Rad um die x-Achse, die Außenseite zeigt nach +x
    b = Fein()
    def dreher(profil, col, n=36, mat='Farbe'):
        return b.gitter([[Vector((x, math.cos(w) * r, math.sin(w) * r)) for x, r in profil] for w in [2 * math.pi * k / n for k in range(n + 1)]], col, mat=mat, nach=None)
    dreher([(-.10, .24), (-.108, .30), (-.095, .335), (-.06, .345), (.06, .345), (.095, .335), (.108, .30), (.100, .245), (.06, .235), (-.09, .235), (-.10, .24)], lambda i, j, m: '#1a1a1e' if j != 3 or i % 2 else '#0e0e10', 60)
    dreher([(.095, .247), (.107, .243), (.104, .226), (.03, .215), (-.09, .215), (-.09, .247), (.095, .247)], '#b4b6be', 36)
    dreher([(-.02, .010), (-.02, .150), (-.03, .150), (-.03, .010), (-.02, .010)], '#5a5c64', 24)
    for k in range(5):
        for d in (-7.5, 7.5):
            w = math.radians(72 * k + d)
            q = Vector((0, math.cos(w), math.sin(w)))
            t = Vector((0, -math.sin(w), math.cos(w)))
            b.schlauch([Vector((.075, 0, 0)) + q * .035 + t * math.copysign(.008, d), Vector((.088, 0, 0)) + q * .12, Vector((.092, 0, 0)) + q * .232 + t * math.copysign(.012, d)], [(.016, .012), (.014, .011), (.017, .010)], '#c6c8d0', n=6, hoch=X)
    b.schlauch([(.03, 0, 0), (.085, 0, 0), (.094, 0, 0)], [.055, .050, .034], '#8a8c94', n=16)
    for k in range(5):
        w = math.radians(72 * k + 36)
        b.schlauch([(.08, math.cos(w) * .042, math.sin(w) * .042), (.095, math.cos(w) * .042, math.sin(w) * .042)], .008, '#4a4c54', n=6)
    b.netz('rad', schmutz=lambda p, n, c: mix(c, '#6e5a42', .25 + .35 * rausch3(p, 14)))


# ====================================================================== Innenraum
DUNKEL, MITTEL, HELL, ALU, STOFF = '#3a3642', '#4e4855', '#6c6470', '#b0aeb8', '#5e5064'
ARMATUR = ((-.99, 1.000), (-.90, .996), (-.78, .985), (-.66, .975), (-.56, .967), (-.47, .958), (-.425, .948), (-.398, .932), (-.384, .910), (-.380, .885), (-.383, .868), (-.400, .862), (-.402, .838), (-.386, .832), (-.384, .800), (-.390, .74), (-.402, .69), (-.425, .650), (-.47, .620), (-.60, .600))


def armatur(x, i):
    y, z = ARMATUR[i]
    haube = math.exp(-((x - SITZ) / .17) ** 4)
    mitte = math.exp(-(x / .155) ** 6)
    z += .050 * haube * (stufe(-.72, -.55, y) if i < 8 else stufe(.80, .93, z))
    y += .045 * haube * stufe(.86, .96, ARMATUR[i][1]) * stufe(-.70, -.50, ARMATUR[i][0])
    y += (.030 * mitte + .0) * stufe(-.60, -.40, ARMATUR[i][0])
    return Vector((x, y + .05 * (abs(x) / .8) ** 4 * (i < 9), z))


def sitz(b, x, weit):
    """Sitz mit Wangen, Nähten und Kopfstütze. weit rückt die Lehne nach hinten."""
    m = Vector((x, 0, 0))
    b.polster(m + Vector((0, .16, .385)), (.50, .56, .16), STOFF, rot=dreh('x', -4), rund=.35, bauchig=.008)
    for v in (1, -1):
        b.schlauch([m + Vector((v * .235, y, z)) for y, z in ((-.14, .425), (-.08, .462), (.1, .468), (.3, .455), (.42, .45))], [(.030, .030), (.044, .046), (.048, .052), (.046, .05), (.03, .04)], HELL, n=10)
    b.polster(m + Vector((0, .10, .315)), (.44, .40, .05), '#1a1a20', rund=.3)
    # Lehne
    def lehne(h):
        return m + Vector((0, .36 + weit + .21 * h, .46 + h))
    reihen = []
    hoehen = [0, .03, .08, .14, .20, .27, .34, .41, .47, .53, .57, .60, .615]
    for h in hoehen:
        w, d = tafel(h, ((0, .17, .05), (.03, .22, .07), (.2, .245, .075), (.45, .235, .068), (.55, .20, .058), (.60, .14, .04), (.615, .08, .02)))
        c = lehne(h)
        reihen.append([c + Vector((p[0], p[1] + .024 * (1 - (p[0] / w) ** 2) * (p[1] < 0), 0)) for p in bogen(w, d, d, 3.4, 28)])
    ix = b.gitter(reihen, lambda i, j, q: STOFF if abs(q.x - x) < .13 and q.y < lehne(hoehen[i]).y else MITTEL, rund=True)
    b.deckel(ix[0], MITTEL)
    b.deckel(ix[-1], MITTEL)
    for v in (1, -1):
        b.schlauch([lehne(h) + Vector((v * w, -.055, 0)) for h, w in ((.02, .19), (.10, .225), (.25, .24), (.40, .228), (.50, .20), (.55, .17))], [.02, .045, .052, .046, .034, .02], HELL, n=10)
        b.schlauch([lehne(h) + Vector((v * .132, -.054, 0)) for h in (.05, .2, .35, .5)], .003, '#8a7a90', n=4)
        b.schlauch([lehne(.60) + Vector((v * .055, 0, 0)), lehne(.68) + Vector((v * .055, 0, 0))], .007, ALU, n=8)
    for h in (.16, .27, .38):
        b.schlauch([lehne(h) + Vector((lerp(-.13, .13, k / 4), -.054 + .0, 0)) for k in range(5)], .003, '#8a7a90', n=4)
    b.polster(lehne(.735) + Vector((0, -.015, 0)), (.27, .10, .17), MITTEL, rot=dreh('x', -12), rund=.42, bauchig=.004)
    b.polster(lehne(.735) + Vector((0, -.062, 0)), (.19, .012, .11), STOFF, rot=dreh('x', -12), rund=.42)
    # Schienen und Gurtschloss
    for v in (1, -1):
        b.kasten(m + Vector((v * .18, .12, .292)), (.03, .5, .02), '#6a6a74')
    v = -1 if x > 0 else 1
    b.polster(m + Vector((v * .252, .27, .50)), (.022, .045, .12), '#1b1b20', rot=dreh('x', 18), rund=.3)
    b.kasten(m + Vector((v * .252, .25, .558)), (.016, .024, .012), '#d03030', rot=dreh('x', 18))


def duese(b, m, breite, hoehe, R):
    """Lüftung mit Rahmen, Lamellen und Regler"""
    m = Vector(m)
    b.gitter([[m + R @ Vector((cx * (breite / 2 + r) , y, cz * (hoehe / 2 + r))) for cx, cz in ((1, .7), (.85, 1), (0, 1), (-.85, 1), (-1, .7), (-1, 0), (-1, -.7), (-.85, -1), (0, -1), (.85, -1), (1, -.7), (1, 0))] for r, y in ((-.003, .012), (0, -.004), (.006, -.007), (.010, .004))], ALU, rund=True, nach=lambda q: R @ Vector((0, -1, 0)))
    b.kasten(m + R @ Vector((0, .016, 0)), (breite, .008, hoehe), '#08080b', rot=R)
    n = max(3, int(hoehe / .014))
    for i in range(n):
        z = lerp(-hoehe / 2, hoehe / 2, (i + .5) / n)
        b.kasten(m + R @ Vector((0, .002, z)), (breite * .97, .018, .0032), '#4a4955', rot=R @ dreh('x', 24))
    for i in range(3):
        b.kasten(m + R @ Vector(((i - 1) * breite * .28, .009, 0)), (.003, .012, hoehe * .95), '#33323c', rot=R)
    b.polster(m + R @ Vector((0, -.008, 0)), (.012, .010, .018), HELL, rot=R, rund=.3)


def innen():
    b = Fein()
    # Boden, Stirnwand, Matten
    b.gitter([[Vector((x, y, z + (.10 * math.exp(-(x / .14) ** 4)))) for x in [lerp(-.79, .79, k / 16) for k in range(17)]] for y, z in ((-.93, .62), (-.82, .42), (-.70, .315), (-.2, .30), (.4, .30), (.75, .30), (.80, .40), (1.35, .42), (1.40, .55), (2.0, .56))], '#1e1d24', nach=Z)
    for x in (SITZ, -SITZ):
        b.polster((x, -.42, .312), (.42, .46, .016), '#34323c', rund=.4)
        for k in range(7):
            b.kasten((x, -.60 + k * .06, .322), (.34, .014, .006), '#46434f')
    # Armaturenbrett
    xs = [lerp(-.79, .79, k / 52) for k in range(53)]
    def tafelfarbe(i, j, m):
        if i in (10, 11, 12):
            return ALU if i == 11 else '#1c1b22'
        if i < 7:
            return DUNKEL
        return MITTEL if i < 10 else '#35333e'
    b.gitter([[armatur(x, i) for x in xs] for i in range(len(ARMATUR))], tafelfarbe, nach=lambda m: Vector((0, .8 if m.z < .95 else .3, 1 if m.z > .93 else (-.3 if m.z < .66 else .1))))
    # Ziernaht über dem Handschuhfach und auf der Kante
    for k in range(46):
        x = lerp(-.74, .12, k / 45)
        b.kasten(armatur(x, 6) + Vector((0, .003, .0035)), (.011, .003, .003), '#c8a0a8', rot=dreh('x', 30))
    # Handschuhfach mit Griff und Schloss
    b.polster((-.42, -.383, .735), (.44, .030, .145), '#413e4a', rund=.35, rot=dreh('x', 5))
    b.polster((-.42, -.366, .785), (.12, .014, .022), ALU, rund=.45)
    b.schlauch([(-.42, -.372, .765), (-.42, -.360, .765)], .007, '#d0d0d8', n=10)
    # Instrumente vor der Fahrerin
    R = dreh('x', 18)
    c = Vector((SITZ, -.338, .918))
    b.polster((SITZ, -.335, .990), (.33, .085, .016), DUNKEL, rot=dreh('x', -4), rund=.45)
    b.polster(c + R @ Vector((0, .012, 0)), (.30, .016, .115), '#0b0b10', rot=R, rund=.3)
    for v, wert in ((1, 25), (-1, -30)):
        q = c + R @ Vector((v * .075, .0, .0))
        b.reif(q, .046, .003, ALU, X, R @ Z, 28, 6)
        for k in range(13):
            w = math.radians(210 - k * 20)
            b.kasten(q + R @ Vector((math.cos(w) * .038, -.004 + .008, math.sin(w) * .038)), (.010 if k % 3 == 0 else .006, .002, .002), '#ffffff' if k < 10 else '#ff5a50', rot=R @ dreh('y', -math.degrees(w)), mat='Leuchten')
        w = math.radians(90 + wert)
        b.schlauch([q + R @ Vector((0, .010, 0)), q + R @ Vector((math.cos(w) * .034, .010, math.sin(w) * .034))], [.0028, .0010], '#ff6a3a', n=5, mat='Leuchten')
        b.ei(q + R @ Vector((0, .010, 0)), (.006, .003, .006), '#2a2a32', None, 10, 5)
    b.polster(c + R @ Vector((0, .010, .0)), (.040, .006, .060), '#7fd0ff', rot=R, rund=.2, mat='Leuchten')
    # Bildschirm und Radio in der Mitte
    R = dreh('x', 8)
    c = Vector((0, -.348, .895))
    b.polster(c + R @ Vector((0, -.012, 0)), (.262, .034, .118), '#121218', rot=R, rund=.25)
    b.polster(Vector((0, -.352, .790)), (.27, .030, .080), '#26252e', rund=.3)
    for k in range(6):
        b.polster((lerp(-.045, .045, k / 5) , -.335, .770), (.0145, .010, .012), '#565260', rund=.3)
        b.kasten((lerp(-.045, .045, k / 5), -.3292, .7705), (.007, .001, .0022), '#ffd890', mat='Leuchten')
    b.reif((-.085, -.336, .792), .026, .003, ALU, X, Z, 24, 6)
    b.schlauch([(.085, -.336, .792), (.085, -.316, .792), (.085, -.312, .792)], [.020, .019, .015], '#8a8894', n=24)
    b.reif((.085, -.336, .792), .026, .003, ALU, X, Z, 24, 6)
    # Klimabedienung
    b.polster((0, -.362, .715), (.26, .024, .050), '#1d1c24', rund=.3)
    for x in (-.09, 0, .09):
        b.schlauch([(x, -.352, .715), (x, -.334, .715), (x, -.331, .715)], [.018, .017, .013], '#6a6674', n=18)
        b.kasten((x, -.3295, .725), (.003, .002, .010), '#ff9a5a', mat='Leuchten')
    for x, br in ((-.185, .085), (.185, .06), (-.665, .13), (.690, .10)):
        duese(b, (x, -.358 if abs(x) < .3 else -.355, .905), br, .052, dreh('x', 6) @ dreh('z', 180))
    # Lenksäule mit Hebeln
    b.schlauch([(SITZ, -.40, .885), (SITZ, -.30, .880), (SITZ, -.225, .862)], [(.05, .045), (.045, .042), (.036, .036)], '#1f1e26', n=14)
    for v in (1, -1):
        b.schlauch([(SITZ + v * .03, -.262, .880), (SITZ + v * .10, -.262, .892), (SITZ + v * .155, -.255, .902)], [.006, .008, .010], '#15151a', n=8)
    # Mittelkonsole: Schalthebel, Becherhalter, Handbremse, Armlehne
    b.gitter([[Vector((x, y, z)) for x, z in ((-.115, .30), (-.108, .50), (-.095, h), (-.05, h + .004), (.05, h + .004), (.095, h), (.108, .50), (.115, .30))] for y, h in ((-.40, .70), (-.33, .655), (-.26, .585), (-.18, .555), (0, .545), (.20, .545), (.50, .545))], '#2b2932', nach=lambda m: Vector((m.x * 5, 0, .5)))
    for v in (1, -1):
        b.schlauch([(v * .094, y, h + .002) for y, h in ((-.36, .675), (-.33, .655), (-.26, .585), (-.18, .555), (0, .545), (.14, .545))], .004, ALU, n=6)
    b.gitter([[Vector((0, -.165, .556)) + Vector((math.cos(w) * r, math.sin(w) * r, z)) for w in [2 * math.pi * k / 14 for k in range(15)]] for r, z in ((.046, 0), (.040, .022), (.024, .040), (.012, .055))], '#141419', nach=lambda m: m - Vector((0, -.165, .5)))
    b.schlauch([(0, -.165, .59), (0, -.158, .665)], .006, '#b4b4bc', n=8)
    b.ei((0, -.156, .688), (.023, .026, .030), '#1b1a20', None, 14, 9)
    b.ei((0, -.156, .712), (.012, .013, .005), ALU, None, 10, 5)
    for y in (-.055, .035):
        b.reif((.0, y, .552), .040, .004, ALU, X, Y, 24, 6)
        b.gitter([[Vector((math.cos(w) * .037, y + math.sin(w) * .037, z)) for w in [2 * math.pi * k / 18 for k in range(19)]] for z in (.552, .48)], '#0c0c10', nach=lambda m, y=y: Vector((-m.x, y - m.y, 0)))
    b.polster((0, .32, .610), (.165, .32, .075), MITTEL, rund=.4, bauchig=.004)
    b.schlauch([(0, .165, .648), (0, .475, .648)], .003, '#8a7a90', n=4)
    b.schlauch([(-.055, .13, .565), (-.055, .02, .590), (-.055, -.05, .600)], [.010, .011, .012], '#1b1a20', n=10)
    # Türen: Verkleidung, Armlehne, Griff, Fensterheber, Lautsprecher
    for v in (1, -1):
        prof = ((.30, .795), (.40, .792), (.50, .785), (.60, .772), (.66, .768), (.72, .776), (.80, .786), (.90, .796), (.97, .800), (1.005, .812), (1.022, .835), (1.022, .855))
        ys = [lerp(-.97, 1.95, k / 24) for k in range(25)]
        b.gitter([[Vector((v * (x + .02 * stufe(-.5, -.95, y)), y, z + (tafel(y, BELT)[0] - 1.03) * stufe(.7, 1.0, z) + .006 * (z > 1))) for y in ys] for z, x in prof], lambda i, j, m: DUNKEL if m.z > .93 else (STOFF if .78 < m.z < .93 else MITTEL), nach=(-v, 0, .3))
        for y0 in (.0, .92):
            b.schlauch([(v * .765, y0 - .30, .675), (v * .735, y0 - .22, .700), (v * .728, y0 - .02, .712), (v * .728, y0 + .20, .722), (v * .765, y0 + .30, .72)], [(.015, .02), (.032, .032), (.036, .034), (.036, .034), (.012, .02)], HELL, n=12)
            b.schlauch([(v * .778, y0 - .22, .865), (v * .755, y0 - .20, .868), (v * .752, y0 - .12, .868), (v * .778, y0 - .10, .866)], .008, ALU, n=8)
            for k in range(3):
                b.polster((v * .728, y0 - .16 + k * .035, .740), (.026, .024, .010), '#17171c', rund=.4)
            for r in (.075, .055, .035, .016):
                b.reif((v * .789, y0 - .28, .49), r, .0035, '#191820', Y, Z, 22, 5)
        # Haltegriff über der Tür und Sonnenblende
        b.schlauch([(v * .585, .02, 1.462), (v * .560, .05, 1.440), (v * .560, .20, 1.440), (v * .585, .23, 1.462)], .009, '#6e6a76', n=8)
        b.polster((v * .33, -.135, 1.483), (.40, .15, .018), '#8a8590', rot=dreh('x', -9), rund=.45)
        b.kasten((v * .33, -.13, 1.472), (.16, .07, .004), '#5e5a66', rot=dreh('x', -9))
        # Innenseite der Säulen
        for u0, u1, o0, o1 in ((-.99, -.86, -.24, -.14), (.38, .52, .38, .52), (1.22, 1.34, 1.18, 1.30), (1.72, 1.97, 1.48, 1.75)):
            b.gitter([[saeule(lerp(lerp(u0, o0, h), lerp(u1, o1, h), k / 2), h, v, -.046 - .008 * (k == 1)) for k in range(3)] for h in [i / 8 for i in range(9)]], '#77727e', nach=(-v, 0, 0))
        b.schlauch([saeule(y, .97, v, -.035) for y in (-.18, .2, .6, 1.0, 1.5)], (.016, .014), '#77727e', n=8)
        b.schlauch([saeule(.43, .80, v, -.062), saeule(.44, .40, v, -.066), saeule(.46, .02, v, -.07), Vector((v * .775, .47, .70))], (.024, .003), '#17171c', n=4, hoch=X)
        b.polster(saeule(.43, .82, v, -.06), (.018, .036, .055), '#26252c', rund=.4)
    # Himmel mit Leselampe
    b.gitter([[Vector((x, y, 1.488 + .050 * (1 - (abs(x) / .60) ** 2.6))) for x in [lerp(-.605, .605, k / 14) for k in range(15)]] for y in [lerp(-.26, 1.76, k / 16) for k in range(17)]], '#8d8792', nach=-Z)
    b.polster((0, -.16, 1.520), (.20, .13, .024), '#6e6a76', rund=.4)
    for x in (-.045, .045):
        b.polster((x, -.16, 1.507), (.06, .06, .006), '#ffe6b0', rund=.4, mat='Leuchten')
    # Innenspiegel
    b.schlauch([(0, -.46, 1.415), (0, -.425, 1.400), (0, -.405, 1.375)], [.012, .008, .008], '#1b1a20', n=8)
    b.polster((0, -.395, 1.362), (.225, .032, .066), '#1b1a20', rot=dreh('x', 6), rund=.45)
    b.polster((0, -.380, 1.362), (.205, .006, .050), '#93a6ba', rot=dreh('x', 6), rund=.45, mat='Spiegel')
    sitz(b, SITZ, .075)
    sitz(b, -SITZ, .02)
    # Rückbank
    b.polster((0, 1.16, .47), (1.32, .50, .16), STOFF, rund=.35, bauchig=.006)
    for x in (-.44, 0, .44):
        b.polster((x, 1.48, .78), (.42, .15, .54), MITTEL if x else STOFF, rot=dreh('x', -16), rund=.35, bauchig=.010)
        b.polster((x, 1.575, 1.10), (.24, .08, .13), MITTEL, rot=dreh('x', -14), rund=.42)
    b.netz('innen', schmutz=schmutz_innen)

    # Lenkrad um seine Nabe, die Achse zeigt entlang y
    b = Fein()
    b.reif((0, 0, 0), .185, .0145, lambda i, j, m: '#1c1b22' if (i // 6) % 4 else '#33303c', X, Z, 72, 10)
    b.ei((0, .012, 0), (.060, .026, .052), '#24232b', None, 20, 10)
    b.ei((0, .034, 0), (.022, .008, .020), ALU, None, 16, 7)
    for w in (0, 180, 270):
        d = Vector((math.cos(math.radians(w)), 0, math.sin(math.radians(w))))
        b.schlauch([d * .045 + Vector((0, .012, 0)), d * .11 + Vector((0, .008, 0)), d * .180], [(.024, .010), (.017, .008), (.021, .009)], '#5a5864' if w != 270 else '#3a3844', n=10, hoch=Y)
        if w != 270:
            for k in (-1, 1):
                b.polster(d * .095 + Vector((0, .020, k * .010)), (.022, .006, .012), '#17171c', rund=.4)
    b.netz('lenkrad', schmutz=lambda p, n, c: mix(c, '#8a6a4a', .45 * stufe(.5, .75, rausch3(p, 16))))

    # Drehknopf des Radios, Anzeige, Balken der Aussteuerung
    b = Fein()
    b.schlauch([(0, 0, 0), (0, .006, 0), (0, .020, 0), (0, .024, 0)], [.021, .020, .019, .015], lambda i, j, m: '#a8a6b2' if j % 2 else '#7c7a86', n=28)
    b.kasten((0, .0245, .010), (.003, .002, .011), '#ff7a40', mat='Leuchten')
    b.netz('knopf')
    b = Fein()
    b.polster((0, 0, 0), (.238, .004, .096), '#1a4a6a', rund=.3, mat='Leuchten')
    for i, (x, breite) in enumerate(((-.085, .040), (-.030, .055), (.030, .040))):
        b.kasten((-x, .0035, .036), (breite, .001, .0055), '#8fe0ff', mat='Leuchten')
    b.kasten((0, .0035, -.040), (.20, .001, .003), '#3a8ab0', mat='Leuchten')
    b.kasten((.035, .0036, -.040), (.10, .001, .004), '#ffb050', mat='Leuchten')
    b.netz('anzeige')
    b = Fein()
    b.kasten((0, 0, .5), (1, 1, 1), '#ff8a3c', mat='Leuchten')
    b.netz('balken')

    # Kram, der nur während der Fahrt herumliegt
    b = Fein()
    zufall = random.Random(11)
    # Kaffeebecher und Dose in den Haltern
    b.schlauch([(0, -.055, .49), (0, -.055, .60), (0, -.055, .604)], [.028, .036, .037], '#e6ded0', n=20)
    b.schlauch([(0, -.055, .535), (0, -.055, .575)], [.0325, .0352], '#a8603a', n=20, zu=False)
    b.schlauch([(0, -.055, .602), (0, -.055, .612), (0, -.055, .616)], [.039, .038, .030], '#3a2a24', n=20)
    b.schlauch([(0, .035, .49), (0, .035, .60), (0, .035, .612)], [.031, .031, .026], '#3a78b8', n=20)
    # Auf dem Armaturenbrett: Zigarettenschachtel, Kassenzettel, Sonnenbrille, Kaugummi
    b.polster((-.66, -.60, .985), (.058, .088, .024), '#e8e2d2', rot=dreh('z', 24), rund=.12)
    b.kasten((-.655, -.578, .9975), (.056, .034, .0012), '#c23a3a', rot=dreh('z', 24))
    for k in range(3):
        q = Vector((-.632 + k * .006, -.558 + k * .004, .989))
        b.schlauch([q, q + dreh('z', 24) @ Vector((0, .038, .002))], .0038, '#f4efe4', n=8)
        b.schlauch([q + dreh('z', 24) @ Vector((0, .038, .002)), q + dreh('z', 24) @ Vector((0, .050, .002))], .0039, '#d09050', n=8)
    for x, y, w in ((-.12, -.72, 20), (.06, -.66, -35), (-.20, -.80, 70)):
        b.gitter([[Vector((x, y, .985)) + dreh('z', w) @ Vector((lerp(-.025, .025, i / 2), lerp(-.06, .06, k / 7), .006 + .010 * math.sin(k * 1.1 + w) ** 2)) for i in range(3)] for k in range(8)], '#f2eee4', nach=Z)
    for v in (1, -1):
        b.polster((-.02 + v * .034, -.80, 1.004), (.054, .008, .038), '#241a2c', rot=dreh('x', 40), rund=.45)
        b.schlauch([(-.02 + v * .062, -.80, 1.010), (-.02 + v * .066, -.74, 1.000), (-.02 + v * .060, -.67, .990)], .0028, '#e0a83a', n=6)
    # Aschenbecher auf der Konsole, überquellend
    b.schlauch([(0, -.265, .588), (0, -.265, .612)], [.030, .036], '#7a7884', n=18)
    b.schlauch([(0, -.265, .611), (0, -.265, .6135)], [.032, .031], '#5a5650', n=18)
    for k in range(7):
        w = k * .9
        q = Vector((math.cos(w) * .012, -.265 + math.sin(w) * .012, .616))
        b.schlauch([q, q + Vector((math.cos(w) * .020, math.sin(w) * .020, .012))], .0037, '#f0e8d8' if k % 2 else '#cf9250', n=7)
    # Fußraum: Flaschen, Dosen, Tüte, Schachtel, Knüllpapier
    def liegt(q, w, col, lang=.24, r=.032):
        d = dreh('z', w) @ Y
        q = Vector(q)
        b.schlauch([q + d * t * lang for t in (0, .03, .10, .55, .68, .74, .95, .955, 1.0)], [r * k for k in (.85, 1, 1, 1, .72, .42, .38, .48, .48)], col, n=16)
        b.schlauch([q + d * t * lang for t in (.18, .48)], r * 1.02, '#e9dfc4', n=16, zu=False)
    liegt((-.55, -.60, .356), 30, '#2a6a38')
    liegt((-.28, -.66, .356), -20, '#6a3a18')
    liegt((-.60, -.28, .356), 100, '#6a3a18')
    for x, y, w, c in ((-.42, -.70, 15, '#c43a3a'), (-.20, -.45, 70, '#3a78b8')):
        d = dreh('z', w) @ Y
        b.schlauch([Vector((x, y, .352)) + d * t for t in (0, .008, .04, .06, .10, .108)], [.026, .031, .031, .022, .031, .026], c, n=14)
    b.polster((-.30, -.30, .345), (.13, .13, .045), '#d8b070', rot=dreh('z', 25, 'x', 0), rund=.2)
    b.polster((-.30, -.24, .395), (.13, .13, .030), '#c89a58', rot=dreh('x', -50, 'z', 25), rund=.2)
    for k in range(9):
        q = Vector((zufall.uniform(-.62, -.16), zufall.uniform(-.75, -.2), .345))
        b.kugel(q, zufall.uniform(.016, .028), zufall.choice(('#f0ece2', '#d8c49a', '#e8b0a8')), None, 7, 5, skal=(1, .8, .7))
    # Tüte und Decke auf der Rückbank
    b.gitter([[Vector((-.42 + math.cos(w) * r * (1 + .12 * math.sin(3 * w + z * 9)), 1.12 + math.sin(w) * r * .7, .55 + z)) for w in [2 * math.pi * k / 18 for k in range(19)]] for r, z in ((.15, 0), (.17, .06), (.16, .16), (.13, .25), (.15, .32))], '#e8e4da', nach=lambda m: m - Vector((-.42, 1.12, .6)))
    b.schlauch([(.62, 1.02, .58), (.40, 1.10, .60), (.15, 1.05, .59), (.0, 1.16, .585)], [(.06, .04), (.10, .06), (.09, .05), (.05, .03)], '#b04a6a', n=14, wirr=lambda i, j: .12 * math.sin(j * 2.3 + i))
    # Alles, was sich über die Jahre angesammelt hat
    for x, y, w, c in ((-.68, -.42, 60, '#2a6a38'), (-.50, -.45, 140, '#6a3a18'), (-.22, -.36, 95, '#2a6a38')):
        liegt((x, y, .372), w, c)
    for x, y, w, c in ((-.66, -.66, 40, '#c9a23a'), (-.36, -.52, 120, '#c9a23a'), (-.14, -.58, 10, '#8a8c94')):
        d = dreh('z', w) @ Y
        b.schlauch([Vector((x, y, .366)) + d * t for t in (0, .008, .035, .05, .075, .083)], [.024, .031, .022, .028, .030, .024], c, n=14, wirr=lambda i, j: .16 * math.sin(j * 1.9 + i * 2.3))
    def kippe(q, w, hoch=.0):
        d = dreh('z', w) @ Vector((0, 1, hoch))
        b.schlauch([q, q + d * .011], .0036, '#c98a48', n=7)
        b.schlauch([q + d * .011, q + d * .022], [.0036, .0032], '#e4dac6', n=7)
        b.schlauch([q + d * .022, q + d * .0245], [.0034, .0024], '#4a443e', n=7)
    for k in range(15):
        x = zufall.uniform(-.72, .22)
        kippe(Vector((x, zufall.uniform(-.86, -.58), .990)), zufall.uniform(0, 360))
    for k in range(16):
        kippe(Vector((zufall.uniform(-.70, -.05), zufall.uniform(-.78, -.18), .335)), zufall.uniform(0, 360))
    for k in range(8):
        kippe(Vector((zufall.uniform(-.03, .03), -.265 + zufall.uniform(-.03, .03), .624 + k * .002)), zufall.uniform(0, 360), zufall.uniform(-.2, .6))
    for k in range(90):
        x = zufall.uniform(-.74, .60)
        b.ei((x, zufall.uniform(-.84, -.50), .982 if x < .1 else .990), [zufall.uniform(.0012, .0040) for _ in range(3)], zufall.choice(('#b08a54', '#8a6236', '#d8c08c', '#6a4a30')), None, 5, 4)
    for k in range(60):
        v = -1 if k % 3 else 1
        b.ei((v * SITZ + zufall.uniform(-.17, .17), zufall.uniform(-.10, .10), .472), [zufall.uniform(.0015, .0045) for _ in range(3)], zufall.choice(('#c8a060', '#a87a40', '#e0c890')), None, 5, 4)
    # Klebeband hält Armaturenbrett und Handschuhfach zusammen
    def band(xy, breite=.026):
        b.gitter([[p + Vector((k * breite / 2, 0, 0)) for k in (-1, -.3, .4, 1)] for p in xy], lambda i, j, m: '#9a988e' if (i + j) % 3 else '#87857c', nach=lambda m: Vector((0, 1, .6)))
    for x in (-.60, -.565, -.235):
        band([armatur(x, i) + Vector((.012 * math.sin(i), .003, .0035)) for i in range(4, 10)] + [Vector((x + .01, -.362, .80)), Vector((x + .006, -.3625, .765))])
    # Risse im Leder zeigen gelben Schaumstoff
    for x in (SITZ, -SITZ):
        for k in range(6):
            q = Vector((x + zufall.uniform(-.18, .18), zufall.uniform(-.10, .08), .4675))
            P = [q + Vector((t * .035 + zufall.uniform(-.006, .006), (t - 1) * .010 * zufall.uniform(-1, 1), 0)) for t in range(4)]
            b.schlauch(P, [(.0012, .0010), (.0060, .0016), (.0050, .0016), (.0010, .0010)], '#d8b45a', n=6)
    b.netz('kram', schmutz=lambda p, n, c: mix(c, '#6a4e34', .10 + .35 * stufe(.5, .8, rausch3(p, 22))))

    # Duftbaum, hängt am Spiegel: Ursprung am Faden oben
    b = Fein()
    b.schlauch([(0, 0, 0), (0, 0, -.07)], .0012, '#f0ece2', n=5)
    kante = [(.006, -.070), (.008, -.078), (.022, -.095), (.012, -.096), (.031, -.118), (.016, -.119), (.040, -.146), (.008, -.148), (.008, -.164)]
    ganz = kante + [(-x, z) for x, z in reversed(kante)]
    r = b.gitter([[Vector((x, y, z)) for x, z in ganz] for y in (-.0015, .0015)], '#2f9a4a', rund=True)
    for q in r:
        b.deckel(q, '#3cb45a')
    b.netz('duftbaum')

    # ---------- Sachen zum Anfassen ----------
    # Schnapsflasche: Ursprung in der Mitte der Hand, Öffnung nach +z
    b = Fein()
    prof = ((-.100, .030), (-.096, .036), (-.085, .037), (-.02, .037), (.030, .037), (.050, .034), (.068, .023), (.082, .0145), (.110, .0130), (.132, .0128))
    b.schlauch([(0, 0, z) for z, r in prof], [r for z, r in prof], '#d9c7a0', n=24, mat='Glas', zu=False)
    b.schlauch([(0, 0, .128), (0, 0, .132), (0, 0, .142), (0, 0, .144)], [.0150, .0155, .0155, .0125], '#e8dcc0', n=20, mat='Glas')
    b.schlauch([(0, 0, -.060), (0, 0, .024)], .0378, lambda i, j, m: '#efe6cf', n=24, zu=False)
    b.schlauch([(0, 0, -.045), (0, 0, -.030)], .0381, '#b03a2a', n=24, zu=False)
    b.schlauch([(0, 0, -.004), (0, 0, .010)], .0381, '#c79a3a', n=24, zu=False)
    b.netz('schnapsflasche')
    b = Fein()
    b.schlauch([(0, 0, z) for z in (0, .02, .07, .125, .135, .142)], [.031, .034, .034, .034, .031, .022], '#c46a12', n=22)
    b.netz('schnaps_inhalt')
    # Bierdose: Hand am Ursprung, oben offen
    b = Fein()
    zufall = random.Random(31)
    b.schlauch([(0, 0, z) for z in (-.060, -.056, -.050, -.030, -.010, .010, .030, .046, .054, .057)], [.024, .030, .0325, .0325, .0325, .0325, .0325, .0325, .027, .0275], lambda i, j, m: '#c9a23a' if 2 <= i <= 5 else '#b8bac0', n=26)
    b.schlauch([(0, 0, -.018), (0, 0, .014)], .0329, lambda i, j, m: '#efe6cf' if j % 13 < 9 else '#8a2a22', n=26, zu=False)
    b.ei((0, -.012, .0575), (.008, .010, .0012), '#121216', None, 12, 5)
    b.polster((0, .008, .0600), (.012, .020, .0016), '#d8dae0', rund=.4)
    b.netz('dose')
    b = Fein()
    for k in range(26):
        w, d = zufall.uniform(0, 6.28), zufall.uniform(0, .024)
        b.kugel((math.cos(w) * d, math.sin(w) * d, .004 + zufall.uniform(0, .020) * (1 - d / .034)), zufall.uniform(.005, .012), zufall.choice(('#fff8e6', '#f4e8c8')), None, 9, 6)
    b.netz('schaum')
    # Runde Bonbondose mit bunten Pillen
    BUNT = ('#ff5a8a', '#4ad0e0', '#ffd84a', '#8ae05a', '#b070ff', '#ff9a3c', '#fff4e8')
    def pille(b, q, w, h, c1, c2, r=.0042, lang=.0125):
        d = Vector((math.cos(w) * math.cos(h), math.sin(w) * math.cos(h), math.sin(h)))
        q = Vector(q)
        b.schlauch([q - d * lang / 2, q - d * lang * .40, q - d * lang * .22, q], [r * .45, r * .9, r, r], c1, n=12)
        b.schlauch([q, q + d * lang * .22, q + d * lang * .40, q + d * lang / 2], [r, r, r * .9, r * .45], c2, n=12)
    b = Fein()
    b.schlauch([(0, 0, -.014), (0, 0, -.012), (0, 0, .013)], [.040, .042, .042], lambda i, j, m: '#c84a5a' if (j // 3) % 2 else '#f0e2c0', n=36)
    b.reif((0, 0, .013), .042, .0018, '#c8a860', X, Y, 36, 6)
    b.gitter([[Vector((math.cos(w) * r_, math.sin(w) * r_, z)) for w in [2 * math.pi * k / 24 for k in range(24)]] for r_, z in ((.0405, .0132), (.0400, .004), (.002, .0038))], '#8a7a68', rund=True, nach=lambda m: Vector((-m.x, -m.y, .04)))
    for k in range(34):
        w, d = zufall.uniform(0, 6.28), .034 * math.sqrt(zufall.random())
        pille(b, (math.cos(w) * d, math.sin(w) * d, .009 + zufall.uniform(0, .006)), zufall.uniform(0, 6.28), zufall.uniform(-.5, .5), zufall.choice(BUNT), zufall.choice(BUNT))
    b.netz('bonbondose')
    b = Fein()
    for k in range(9):
        w, d = k * 2.4, .005 * math.sqrt(k)
        pille(b, (math.cos(w) * d, math.sin(w) * d, .0045 + .003 * (k % 3)), zufall.uniform(0, 6.28), zufall.uniform(-.4, .4), BUNT[k % 7], BUNT[(k + 3) % 7], .0050, .0145)
    b.netz('pillen')
    # Zerknitterte Papiertüte, oben offen, Pilze schauen heraus
    def pilz(b, q, d, g=1.0):
        q, d = Vector(q), Vector(d).normalized()
        b.schlauch([q + d * t * g for t in (-.022, -.012, .004, .016)], [.0055 * g, .0048 * g, .0044 * g, .0052 * g], '#e2d4b4', n=12, wirr=lambda i, j: .10 * math.sin(j * 2.1 + i))
        b.schlauch([q + d * t * g for t in (.012, .013, .018, .024, .029, .031)], [.010 * g, .0185 * g, .0180 * g, .0140 * g, .0075 * g, .0015 * g], lambda i, j, m: '#d8c49c' if i == 0 else ('#a85a2c' if (i * 3 + j) % 7 else '#f0dcb0'), n=18, wirr=lambda i, j: .06 * math.sin(j * 1.7 + i))
    b = Fein()
    knick = lambda w, z: 1 + .16 * math.sin(3 * w + z * 60) + .09 * math.sin(7 * w - z * 95) + .05 * math.sin(11 * w + z * 40)
    tuet = [[Vector((math.cos(w) * .046 * knick(w, z) * f, math.sin(w) * .036 * knick(w + 1, z) * f, z)) for w in [2 * math.pi * k / 36 for k in range(36)]] for z, f in ((-.085, .55), (-.082, .92), (-.055, 1.0), (-.030, .95), (-.005, .86), (.015, .90), (.035, 1.0), (.055, 1.10), (.072, 1.16))]
    papier = lambda i, j, m: mix('#a8845a', '#7a5a38', stufe(.45, .75, rausch3(m, 34)))
    b.gitter(tuet, papier, rund=True, nach=lambda m: Vector((m.x, m.y, 0)))
    b.gitter([[p * .97 for p in r_] for r_ in tuet], '#6a4c30', rund=True, nach=lambda m: Vector((-m.x, -m.y, 0)))
    b.deckel(b.gitter([tuet[0], tuet[0]], papier, rund=True)[0], '#7a5a38')
    for q, d in (((.016, .004, .064), (.3, .1, 1)), ((-.018, -.008, .070), (-.35, -.2, 1)), ((-.002, .012, .060), (0, .3, 1))):
        pilz(b, q, d, 1.6)
    b.netz('tuete')
    b = Fein()
    pilz(b, (0, 0, 0), (0, 0, 1), 1.25)
    b.netz('pilz')
    # Tropfen für Schnaps und Bier, die Farbe gibt das Spiel
    b = Fein()
    b.ei((0, 0, 0), (.5, .5, .8), '#ffffff', None, 8, 6)
    b.netz('tropfen', streu=0)
    # Kleines Gesicht für Duftbaum und Radioknopf, schaut nach −y
    b = Fein()
    for v in (1, -1):
        b.ei((v * .0105, -.002, .010), (.0088, .0050, .0100), '#fffdf4', None, 18, 11)
        b.ei((v * .0090, -.0066, .0085), (.0042, .0020, .0050), '#141418', None, 14, 7)
        b.ei((v * .0080, -.0084, .0105), (.0013, .0008, .0014), '#ffffff', None, 8, 5)
        b.schlauch([(v * .0030, -.006, .0225), (v * .0100, -.007, .0260), (v * .0180, -.005, .0225)], [.0010, .0020, .0008], '#2a1a14', n=7)
    a = len(b.v)
    b.ei((0, -.0035, -.0110), (.0120, .0030, .0085), '#3a0a14', None, 22, 9)
    b.reif((0, -.0055, -.0110), 1, .16, '#d02a4a', X, Z, 28, 8)
    m = Vector((0, -.0055, -.0110))
    for i in range(len(b.v)):
        q = b.v[i] - m
        if q.length > .3:
            b.v[i] = m + Vector((q.x * .0125, q.y * .012, q.z * .0090))
    b.ei((0, -.0052, -.0160), (.0070, .0030, .0036), '#ff6a7a', None, 12, 7)
    zu = [Vector(p) for p in b.v]
    for i in range(a, len(b.v)):
        zu[i] = Vector((zu[i].x * 1.10, zu[i].y, m.z + (zu[i].z - m.z) * .20))
    offen, b.v = b.v, zu
    b.netz('gesichtchen', {'auf': offen}, streu=.02)
    # Joint: Mundstück am Ursprung, Glut bei −y
    b = Fein()
    zufall = random.Random(4)
    b.schlauch([(0, -.104 * k / 14, .0) for k in range(15)], [lerp(.0040, .0078, k / 14) * (1 + zufall.uniform(-.06, .06)) for k in range(15)], lambda i, j, m: '#e9e0cc' if i > 2 else '#cdb58c', n=14)
    b.gitter([[Vector((math.cos(w * 2 + a) * r, -.104 * w / 7, math.sin(w * 2 + a) * r)) for a in (0, .5)] for w, r in [(k * .35, lerp(.0044, .0082, k / 20)) for k in range(21)]], '#d8ccb2', nach=lambda m: Vector((m.x, 0, m.z)))
    b.schlauch([(0, -.103, 0), (0, -.112, .0)], [.0076, .0058], '#6a625c', n=14)
    b.netz('joint')
    b = Fein()
    b.ei((0, -.110, 0), (.0070, .0085, .0070), '#ff7a24', None, 14, 9, mat='Leuchten')
    b.netz('glut')
    # Feuerzeug: Hand am Ursprung, Flamme oben
    b = Fein()
    b.polster((0, 0, .004), (.016, .026, .066), '#e04a7a', rund=.3)
    b.polster((0, 0, .044), (.0155, .024, .014), '#c4c6ce', rund=.2)
    b.reif((0, -.004, .054), .0055, .003, '#5a5c64', Y, Z, 14, 6)
    b.kasten((0, .008, .050), (.010, .010, .007), '#26252c')
    b.netz('feuerzeug')
    b = Fein()
    b.schlauch([(0, 0, z) for z in (0, .006, .014, .024, .034, .042)], [.002, .0052, .0064, .0050, .0026, .0004], lambda i, j, m: '#ffe27a' if i else '#5a8aff', n=12, mat='Leuchten')
    b.netz('flamme')
    # Karte und gerollter Schein
    b = Fein()
    b.polster((0, 0, 0), (.086, .0016, .054), '#3a6ab4', rund=.4)
    b.kasten((0, .0012, .012), (.084, .0006, .010), '#15151a')
    b.kasten((-.024, -.0012, .004), (.014, .0006, .011), '#e0b84a')
    b.kasten((.010, -.0012, -.014), (.050, .0006, .004), '#d8dce8')
    b.netz('karte')
    b = Fein()
    b.gitter([[Vector((math.cos(a) * (.0052 - .0016 * a / 12.6), -y, math.sin(a) * (.0052 - .0016 * a / 12.6))) for a in [12.6 * k / 34 for k in range(35)]] for y in (0, .035, .037, .075)], lambda i, j, m: '#6fa88a' if i != 1 else '#c86a5a', nach=lambda m: Vector((m.x, 0, m.z)))
    b.gitter([[Vector((math.cos(a) * (.0049 - .0016 * a / 12.6), -y, math.sin(a) * (.0049 - .0016 * a / 12.6))) for a in [12.6 * k / 34 for k in range(35)]] for y in (0, .075)], '#4f806a', nach=lambda m: Vector((-m.x, 0, -m.z)))
    b.netz('schein')
    # Eine Linie entlang x, beginnt am Ursprung, dazu Häufchen und Krümel
    b = Fein()
    zufall = random.Random(21)
    P = [Vector((k * .0042, zufall.uniform(-.0006, .0006), 0)) for k in range(25)]
    b.gitter([[p + Vector((0, math.cos(a) * r * 1.0, math.sin(a) * r * .8)) for a in [math.pi * i / 8 for i in range(9)]] for p, r in [(p, .0050 * min(1, .35 + 1.4 * math.sin(math.pi * (k + .3) / 24.6)) * zufall.uniform(.78, 1.18)) for k, p in enumerate(P)]], '#fbfbf8', nach=lambda m: Vector((0, m.y, .6)))
    b.netz('linie', streu=.08)
    b = Fein()
    b.gitter([[Vector((math.cos(w) * r * zufall.uniform(.86, 1.12), math.sin(w) * r * .8 * zufall.uniform(.86, 1.12), h * zufall.uniform(.85, 1.1))) for w in [2 * math.pi * k / 22 for k in range(22)]] for r, h in ((.034, .0), (.028, .005), (.020, .011), (.011, .016), (.002, .019))], '#fbfbf8', rund=True, nach=lambda m: Vector((m.x, m.y, .05)))
    for _ in range(60):
        w, d = zufall.uniform(0, 6.28), zufall.uniform(.03, .085)
        b.kugel((math.cos(w) * d * 1.5, math.sin(w) * d * .7, .001), zufall.uniform(.0008, .0020), '#ffffff', None, 5, 4)
    b.netz('haeufchen', streu=.08)


# ====================================================================== Figuren
def kopfplatz(x):
    """Von der Haltung der stehenden Figur auf den Sitz"""
    return lambda p: Vector((x, .285, 1.105)) + (Vector(p) - Vector((0, 0, 1.57))) * GROSS


KOEPFE = {
    'fistus': dict(haut='#dba583', schatten='#c08f73', lippe='#b8705e', zm=1.630, mw=.050, lippen=.006, saum=.0085,
                   form=((1.540, .040, .070, .015, 2.2), (1.546, .060, .092, .035, 2.6), (1.560, .070, .103, .050, 2.8), (1.585, .080, .106, .068, 2.9), (1.62, .091, .104, .088, 2.9), (1.66, .098, .101, .100, 2.9), (1.70, .102, .100, .106, 2.8), (1.75, .105, .096, .110, 2.8), (1.80, .106, .099, .112, 2.7), (1.835, .102, .096, .108, 2.6), (1.87, .088, .080, .092, 2.4), (1.892, .055, .048, .058, 2.2), (1.900, .012, .012, .012, 2.0)),
                   beulen=((.050, 1.752, .030, .030, .016), (0, 1.785, .035, .012, -.004), (.074, 1.690, .024, .022, -.008), (.034, 1.666, .008, .022, .003), (.066, 1.640, .010, .022, .006), (0, 1.570, .030, .016, -.012), (0, 1.600, .022, .008, .005), (.085, 1.650, .022, .035, .007), (0, 1.815, .06, .016, .003))),
    'maria': dict(haut='#eab69a', schatten='#d89a80', lippe='#cf5f68', zm=1.640, mw=.042, lippen=.0085, saum=.0098,
                  form=((1.535, .028, .058, .020, 2.0), (1.541, .046, .085, .045, 2.0), (1.555, .060, .099, .064, 2.05), (1.580, .078, .106, .082, 2.1), (1.615, .096, .109, .096, 2.2), (1.655, .110, .109, .104, 2.3), (1.70, .117, .106, .108, 2.3), (1.75, .110, .099, .110, 2.3), (1.80, .106, .098, .110, 2.3), (1.835, .100, .093, .106, 2.2), (1.87, .084, .076, .088, 2.1), (1.892, .052, .046, .055, 2.0), (1.900, .012, .012, .012, 2.0)),
                  beulen=((.047, 1.752, .028, .026, .015), (.066, 1.690, .030, .024, -.012), (0, 1.585, .024, .014, -.012), (0, 1.612, .022, .007, .005), (0, 1.815, .05, .016, -.002))),
}


def gesicht(b, wer, platz, auf=0.0, laechelt=0.0, spitz=0.0, braue=0.0):
    """Kopf als Gitter mit einem echten Mundspalt. auf öffnet den Kiefer, spitz rundet die Lippen, braue hebt sie."""
    p = KOEPFE[wer]
    zm, mw = p['zm'], p['mw']
    zs = [1.540, 1.544, 1.550, 1.558, 1.567, 1.577, 1.588, 1.598, zm - .026, zm - .020, zm - .0145, zm - .0095, zm - .005, zm]
    if wer == 'maria':
        zs[0] = 1.535
    zs += [zm, zm + .0045, zm + .0085, zm + .013, zm + .019, zm + .027, 1.668, 1.679, 1.690, 1.701, 1.712, 1.723, 1.734, 1.745, 1.756, 1.767, 1.778, 1.789, 1.800, 1.812, 1.825, 1.840, 1.855, 1.870, 1.882, 1.892, 1.900]
    unten = 13          # letzte Reihe der Unterlippe
    N = 72

    def lage(x, y, z, unterlippe, vorn):
        """Ruhelage -> Beulen, Lippen, Mienen"""
        ax = abs(x)
        if vorn > 0:
            for bx, bz, sx, sz, tief in p['beulen']:
                g = glocke(ax, bx, sx) * glocke(z, bz, sz)
                y += tief * g * vorn
            nah = stufe(mw * 1.25, mw * .75, ax)
            y -= p['lippen'] * nah * (glocke(z, zm + p['saum'] * .5, p['saum'] * .6) * .9 + glocke(z, zm - p['saum'] * .55, p['saum'] * .65)) * vorn
        weg = Vector((0, 0, 0))
        dz = z - zm
        gz = glocke(dz, 0, .030)
        # Grundform: Mundwinkel leicht hoch
        weg.z += vorn * gz * ((ax / mw) ** 2 * .0035 if ax < mw * 1.5 else .0035 * 2.25 * glocke(ax, mw * 1.5, .02))
        kern = math.sqrt(max(0, 1 - (ax / mw) ** 2)) if ax < mw else 0
        if z <= zm + 1e-6 and unterlippe:
            t = kern + (1 - kern) * stufe(0, .040, -dz)
            seite = max(vorn, 0) ** .7
            weg += Vector((0, .010 * t * auf, -.040 * t * auf)) * (seite if vorn > 0 else 0)
        elif not unterlippe:
            weg.z += auf * .008 * kern * math.exp(-max(0, dz) / .014) * vorn
        if laechelt:
            g = glocke(ax, mw * .95, .024) * glocke(dz, .002, .024) * vorn
            weg += Vector((math.copysign(.011, x) if ax > .002 else 0, .004, .013)) * g * laechelt
            weg.y -= .009 * laechelt * glocke(ax, .068, .024) * glocke(z, 1.688, .022) * vorn
            weg.z += .003 * laechelt * glocke(ax, .06, .03) * glocke(z, 1.70, .02) * vorn
        if spitz:
            g = glocke(ax, 0, mw * 1.35) * glocke(dz, 0, .022) * vorn
            weg += Vector((-x * .50, -.013, -dz * -.12)) * g * spitz
        return Vector((x, y, z)) + weg

    reihen, orte = [], []
    for i, z in enumerate(zs):
        w, v, h, e = tafel(z, p['form'])
        r, o = [], []
        for x, y in bogen(w, v, h, e, N, 1.35):
            vorn = stufe(.02, -.055, y)
            r.append(platz(lage(x, y, z, i <= unten, vorn)))
            o.append((x, y, z, vorn))
        reihen.append(r)
        orte.append(o)

    def ton(i, j, m):
        x = sum(orte[a][k % N][0] for a in (i, i + 1) for k in (j, j + 1)) / 4
        z = (zs[i] + zs[i + 1]) / 2
        y = orte[i][j][1]
        ax = abs(x)
        if y < 0 and ax < mw * 1.04 and abs(z - zm) < p['saum'] * (1.15 - .55 * (ax / mw) ** 2):
            return mix(p['lippe'], '#7a2030', (.25 if wer == 'fistus' else .10) if z > zm else 0)
        c = farbe(p['haut'])
        if wer == 'fistus':
            c = mix(c, '#6b4166', .62 * glocke(ax, .050, .034) * glocke(z, 1.722, .020) * (y < 0))
            c = mix(c, '#d8665a', .35 * glocke(ax, .07, .025) * glocke(z, 1.69, .018) * (y < 0))
            c = mix(c, p['schatten'], .75 * stufe(1.672, 1.625, z) * (y < .03))
        else:
            c = mix(c, '#e2705e', .55 * glocke(ax, .068, .026) * glocke(z, 1.690, .022) * (y < 0))
            c = mix(c, '#c88aa0', .28 * glocke(ax, .047, .032) * glocke(z, 1.772, .013) * (y < 0))
            c = mix(c, p['schatten'], .55 * stufe(1.575, 1.545, z))
        return c
    mitte = platz((0, .0, 1.70))
    b.gitter(reihen, ton, 'Head', True, nach=lambda m: m - mitte, lass=lambda i, j: i == unten)
    # Lippen nach innen umgeschlagen, Mundhöhle, Zähne, Zunge
    innen = [j for j in range(-20, 21) if abs(orte[unten][j % N][0]) <= mw * 1.02 and orte[unten][j % N][1] < 0]
    for i, tief in ((unten, -1), (unten + 1, 1)):
        a = [reihen[i][j % N] for j in innen]
        q = [platz((orte[i][j % N][0] * .97, orte[i][j % N][1], 0)).y for j in innen]
        b.gitter([a, [Vector((s.x, s.y + .009, s.z + tief * .0022)) for s in a], [Vector((s.x * 1.0, s.y + .017, s.z + tief * .004)) for s in a]], '#8a3038', 'Head', nach=(0, 0, -tief))
    oben_ = [reihen[unten + 1][j % N] for j in innen]
    unten_ = [reihen[unten][j % N] for j in innen]
    kreis_ = oben_ + unten_[::-1]
    hinten = platz((0, -.045, zm - .012 * auf))
    b.gitter([[q + Vector((0, .013, 0)) for q in kreis_], [q.lerp(hinten, .45) for q in kreis_], [q.lerp(hinten, .95) for q in kreis_]], '#2a070c', 'Head', True, nach=lambda m: Vector((0, -1, 0)))
    luecken = (2, 12, 14) if wer == 'fistus' else ()
    zahn = '#ece2c0' if wer == 'fistus' else '#fbf6ec'

    def vornlage(x):
        w, v, h, e = tafel(zm, p['form'])
        return -v * max(0, 1 - (abs(x) / w) ** e) ** (1 / e)
    for i in range(8):
        if i in luecken:
            continue
        x = (i - 3.5) * .0108
        gross = 1.25 if i in (3, 4) else 1.0
        q = lage(x, vornlage(x) + .0145, zm, False, 0)
        b.polster(platz((q.x, q.y, zm + .0015)), (.0098 * GROSS, .0075, .0155 * gross), zahn, g='Head', rot=dreh('z', -x * 520), rund=.35, n=2)
    for i in range(7):
        if i + 10 in luecken:
            continue
        x = (i - 3) * .0102
        b.polster(platz((x, vornlage(x) + .0165 + .010 * auf, zm - .0125 - .037 * auf)), (.0092 * GROSS, .007, .0125), mix(zahn, '#c8b080', .15), g='Head', rot=dreh('z', -x * 520), rund=.35, n=2)
    b.ei(platz((0, -.062 + .006 * auf, zm - .016 - .030 * auf)), (.024, .030, .009), '#c0505a', 'Head', 14, 8)
    # Nase
    if wer == 'fistus':
        prof = ((1.782, .0105, .108), (1.765, .0125, .116), (1.742, .0140, .125), (1.720, .0165, .135), (1.702, .0215, .145), (1.688, .0265, .151), (1.676, .0275, .149), (1.668, .0235, .140), (1.663, .015, .125))
        farbe_ = lambda z: mix('#d99078', '#d8584a', stufe(1.76, 1.69, z))
        fl, tiefz = .0265, 1.677
    else:
        prof = ((1.768, .0085, .104), (1.750, .0095, .110), (1.730, .0110, .117), (1.712, .0145, .127), (1.700, .0185, .135), (1.690, .0190, .136), (1.682, .0165, .129), (1.677, .011, .118))
        farbe_ = lambda z: mix('#eab69a', '#e08a74', stufe(1.74, 1.69, z))
        fl, tiefz = .0185, 1.688
    b.gitter([[platz((r * s, -v + (v - .090) * (1 - c) ** 1.4 * 1.0, z)) for s, c in [(math.sin(a), math.cos(a)) for a in [math.radians(lerp(-90, 90, k / 12)) for k in range(13)]]] for z, r, v in prof],
             lambda i, j, m: farbe_(prof[i][0]), 'Head', nach=lambda m: m - platz((0, -.09, 1.72)))
    for v in (1, -1):
        b.ei(platz((v * fl * .82, -.118 if wer == 'fistus' else -.112, tiefz + .001)), (fl * .46, .017, fl * .40), farbe_(1.69), 'Head', 12, 8)
        b.ei(platz((v * fl * .52, -.133 if wer == 'fistus' else -.122, tiefz - .0085)), (fl * .24, .0070, .0036), '#4a1a1c', 'Head', 9, 6)
    # Ohren: Muschel mit Rand und Ohrläppchen
    for v in (1, -1):
        R = dreh('z', v * 20)
        o = Vector((v * (.108 if wer == 'fistus' else .112), .014, 1.722))
        gr = 1.18 if wer == 'fistus' else .95
        b.ei(platz(o), (.010 * gr, .021 * gr, .033 * gr), p['haut'], 'Head', 14, 9, rot=R)
        b.schlauch([platz(o + R @ Vector((v * .009, math.cos(a) * .020 * gr, math.sin(a) * .032 * gr))) for a in [math.radians(k) for k in range(-70, 215, 19)]], .0046 * gr, mix(p['haut'], '#d07a64', .25), 'Head', 8)
        b.ei(platz(o + R @ Vector((v * .008, -.002, -.002))), (.004, .011 * gr, .018 * gr), mix(p['haut'], '#a85a4a', .6), 'Head', 10, 7, rot=R)
        b.ei(platz(o + Vector((v * .004, -.007, -.034 * gr))), (.0065, .009, .011), mix(p['haut'], '#d07a64', .3), 'Head', 10, 7)
    # Unterlid, Tränensäcke
    az, ar = (.050, .0365) if wer == 'fistus' else (.047, .0300)
    ay, ez = (-.086, 1.752) if wer == 'fistus' else (-.082, 1.751)
    for v in (1, -1):
        m = Vector((v * az, ay, ez))
        def lid(el, a, r):
            return m + Vector((math.cos(el) * math.sin(a), -math.cos(el) * math.cos(a), math.sin(el))) * r
        reihe = [math.radians(lerp(-82, 82, k / 12)) for k in range(13)]
        el = ((-22, 1.02), (-24, 1.08), (-36, 1.11), (-52, 1.13), (-68, 1.05)) if wer == 'fistus' else ((-30, 1.02), (-32, 1.07), (-44, 1.08), (-60, 1.04))
        b.gitter([[platz(lid(math.radians(e * (1 - .25 * abs(a) / 1.4)), a, ar * r)) for a in reihe] for e, r in el], lambda i, j, q: mix('#7a4a72' if wer == 'fistus' else '#dba08c', p['haut'], .12 * i), 'Head', nach=lambda q, m=m: q - platz(m))
        if wer == 'maria':
            for k in range(7):
                a = math.radians(lerp(-62, 62, k / 6))
                q = lid(math.radians(-30), a, ar * 1.06)
                b.zacke(platz(q), Vector((math.sin(a), -.8, -.5)), .0014, .006, '#2a1a20', 'Head', 4)
        # Brauen
        hoch = braue * .012
        if wer == 'fistus':
            P = [(v * .018, -.112, 1.803), (v * .034, -.116, 1.808), (v * .052, -.112, 1.808), (v * .072, -.100, 1.800), (v * .086, -.083, 1.790)]
            R_ = [(.010, .010), (.011, .012), (.010, .0115), (.008, .009), (.004, .004)]
            c = '#3a2418'
        else:
            P = [(v * .020, -.104, 1.793), (v * .036, -.106, 1.801), (v * .054, -.101, 1.804), (v * .072, -.089, 1.797), (v * .084, -.074, 1.787)]
            R_ = [(.0045, .0055), (.0050, .0060), (.0046, .0055), (.0036, .0040), (.002, .002)]
            c = '#a87838'
        b.schlauch([platz(Vector(q) + Vector((0, 0, hoch * (1.2 - .15 * k)))) for k, q in enumerate(P)], R_, c, 'Head', 8)
        if wer == 'fistus':
            for k in range(14):
                t = k / 13
                q = Vector(P[0]).lerp(Vector(P[3]), t) + Vector((0, -.004, hoch + .004 * math.sin(math.pi * t)))
                b.zacke(platz(q), Vector((v * .8, -.35, .9 - t)), .0036, .013, '#2c1a12', 'Head', 4)
    return p


def augen(name, r, iris, weiss, adern):
    """Augapfel um seinen Mittelpunkt, schaut nach −y. Die Form „gross" weitet die Pupille."""
    def eins(pu):
        b = Fein()
        def kreis(w):
            return [Vector((math.sin(w) * math.cos(a), -math.cos(w), math.sin(w) * math.sin(a))) * r for a in [2 * math.pi * k / 28 for k in range(28)]]
        ring = [.001, .30 * pu, .60 * pu, pu, pu + (.62 - pu) * .4, .62, .66, .85, 1.1, 1.4, 1.8, 2.3, 3.1]
        def col(i, j, m):
            if i < 3:
                return '#0c0a0e'
            if i < 5:
                return mix(iris, '#120c0a', .35 if j % 3 == 0 else (0 if i == 3 else .25))
            if i < 6:
                return mix(iris, '#120c0a', .7)
            return mix(weiss, '#d05a5a', .10 * max(0, i - 7) if adern else .03 * max(0, i - 7))
        b.gitter([kreis(w) for w in ring], col, rund=True, nach=lambda m: m)
        zufall = random.Random(5)
        for k in range(adern):
            a = 2 * math.pi * k / adern + zufall.uniform(-.2, .2)
            P = [Vector((math.sin(w) * math.cos(a + d), -math.cos(w), math.sin(w) * math.sin(a + d))) * r * 1.004 for w, d in ((1.45, 0), (1.25, .10), (1.08, -.04), (.92, .08), (.78, .02))]
            b.schlauch(P, [.0011, .0010, .0009, .0007, .0004], '#c4303a', n=4)
            q = P[2]
            w = .95
            b.schlauch([q, Vector((math.sin(w) * math.cos(a - .2), -math.cos(w), math.sin(w) * math.sin(a - .2))) * r * 1.004], [.0008, .0003], '#c4303a', n=4)
        # Glanzpunkt
        b.ei(Vector((r * .24, -r * .93, r * .30)), (r * .10, r * .05, r * .12), '#ffffff', None, 9, 6, mat='Leuchten')
        return b
    a, c = eins(.27), eins(.50)
    a.netz(name, {'gross': c.v}, streu=.02)


def lid(name, r, col, wimpern):
    """Oberlid als halbe Schale um den Mittelpunkt des Auges. Ungedreht reicht es bis zur Mitte, nach vorn gedreht ist das Auge zu."""
    b = Fein()
    n = 16
    reihen = []
    for el, s in ((0, 1.02), (0, 1.085), (10, 1.095), (24, 1.095), (42, 1.09), (62, 1.085), (84, 1.07)):
        reihen.append([Vector((math.cos(math.radians(el)) * math.sin(a), -math.cos(math.radians(el)) * math.cos(a), math.sin(math.radians(el)))) * r * s for a in [math.radians(lerp(-96, 96, k / n)) for k in range(n + 1)]])
    b.gitter(reihen, lambda i, j, m: mix(col, '#5a2a30', .35) if i < 2 else mix(col, '#7a4a60', .16 * max(0, 4 - i)), nach=lambda m: m + Vector((0, 0, -.002)))
    if wimpern:
        for k in range(13):
            a = math.radians(lerp(-74, 74, k / 12))
            q = Vector((math.sin(a), -math.cos(a), .03)) * r * 1.08
            d = Vector((math.sin(a) * 1.0, -math.cos(a), .75))
            b.schlauch([q, q + d.normalized() * .007, q + (d + Vector((0, 0, .6))).normalized() * .013], [.0013, .0010, .0003], '#1c1218', n=5)
    b.netz(name)


def armweg(S, E, W):
    """Weg von der Schulter über den gerundeten Ellbogen zum Handgelenk: Stützstellen, Ort dazu, Längen"""
    l1, l2 = (E - S).length, (W - E).length
    d1, d2 = (E - S) / l1, (W - E) / l2
    s0 = -.055
    ts = [s0, -.03, 0, .03, .07, .11, .15, l1 - .06, l1 - .04, l1 - .02, l1, l1 + .02, l1 + .04, l1 + .06, l1 + .10, l1 + .14, l1 + .18, l1 + l2 - .02, l1 + l2 + .010]

    def ort(t):
        if t <= l1 - .05:
            return S + d1 * t
        if t >= l1 + .05:
            return E + d2 * (t - l1)
        k = (t - l1 + .05) / .1
        a, c = E - d1 * .05, E + d2 * .05
        return a.lerp(E, k).lerp(E.lerp(c, k), k)
    return ts, ort, l1, l2


def armnetz(b, wer, v, S, E, W, farbig):
    """Ärmel und Unterarm in einem, mit Gewichten für Ober- und Unterarm"""
    S, E, W = Vector(S), Vector(E), Vector(W)
    ts, ort, l1, l2 = armweg(S, E, W)
    o, u = ('LeftUpperArm', 'LeftLowerArm') if v > 0 else ('RightUpperArm', 'RightLowerArm')

    def gew(t):
        k = stufe(l1 - .05, l1 + .05, t)
        if t < .02:
            s = stufe(.02, -.055, t) * .85
            return {'Chest': s, o: 1 - s}
        return {o: 1 - k, u: k} if 0 < k < 1 else ({o: 1.0} if k == 0 else {u: 1.0})
    zufall = random.Random(v + 7)
    haut = KOEPFE[wer]['haut']
    if wer == 'fistus':
        dick = lambda t: tafel(t, ((-.06, .050), (-.02, .046), (.06, .042), (.15, .038), (l1, .036), (l1 + .05, .040), (l1 + .10, .037), (l1 + .18, .028), (l1 + l2, .0245)))[0]
        grenze = l1 - .035
    else:
        dick = lambda t: tafel(t, ((-.06, .072), (0, .070), (.08, .066), (.16, .060), (l1, .053), (l1 + .06, .053), (l1 + .12, .046), (l1 + .19, .034), (l1 + l2, .028)))[0]
        grenze = .155
    # Haut
    hautt = [t for t in ts if t > grenze - .05]
    b.schlauch([ort(t) for t in hautt], [(dick(t), dick(t) * 1.04) for t in hautt], lambda i, j, m: mix(haut, '#c88a70', .12 * ((i + j) % 3 == 0)), lambda i: gew(hautt[i]), 18, wirr=lambda i, j: .02 * math.sin(j * 1.7 + i))
    # Ärmel mit Falten
    n = 18
    tt = [lerp(-.055, grenze, k / n) for k in range(n + 1)]
    weit = 1.24 if wer == 'fistus' else 1.16
    rund_ = lambda t: tafel(t, ((-.055, .35), (-.035, .72), (-.01, .90), (.03, 1.0)))[0]
    phase = [zufall.uniform(0, 6) for _ in range(8)]
    b.schlauch([ort(t) for t in tt], [(dick(t) * weit * rund_(t) * (1 + .10 * t / grenze), dick(t) * weit * rund_(t) * (1 + .14 * t / grenze)) for t in tt], farbig, lambda i: gew(tt[i]), 20,
               wirr=lambda i, j: falten_(i, j, phase))
    e = tt[-1]
    if wer == 'fistus':
        # Zweimal hochgekrempelt
        for k, (d, r) in enumerate(((-.020, 1.52), (.004, 1.56), (.022, 1.50))):
            b.schlauch([ort(e + d - .014), ort(e + d - .008), ort(e + d + .006), ort(e + d + .013)], [dick(e) * (r - .16), dick(e) * r, dick(e) * (r + .02), dick(e) * (r - .20)], mix('#e6e0d6', '#b8b0a4', .15 * k), lambda i, d=d: gew(e + d), 20, wirr=lambda i, j, k=k: .035 * math.sin(j * 2.1 + k * 2))
    else:
        b.schlauch([ort(e - .012), ort(e - .004), ort(e + .004)], [dick(e) * 1.30, dick(e) * 1.36, dick(e) * 1.30], '#f0a03a', lambda i: gew(e), 20)
        # Armreifen
        for k, c in enumerate(('#f0c24a', '#e8e4da', '#f0c24a')):
            m = ort(l1 + l2 - .035 - k * .012)
            d = (W - E).normalized()
            q = d.orthogonal().normalized()
            b.reif(m, .036, .0036, c, q, d.cross(q), 24, 7, u)
    return ort


def falten_(i, j, ph):
    a = 2 * math.pi * j / 20
    return .045 * math.sin(2 * a + i * .9 + ph[0]) * math.sin(i * 1.3 + ph[1]) + .035 * math.sin(3 * a - i * 1.4 + ph[2]) + .02 * math.sin(5 * a + i * 2.2 + ph[3])


def rumpfgew(z):
    if z < .60:
        return {'Hips': 1.0}
    if z < .74:
        t = stufe(.60, .74, z)
        return {'Hips': 1 - t, 'Spine': t}
    if z < .90:
        t = stufe(.74, .90, z)
        return {'Spine': 1 - t, 'Chest': t}
    return {'Chest': 1.0}


RUMPF = {
    'fistus': ((.450, .135, .085, .105, 2.6), (.48, .152, .100, .118, 2.6), (.56, .150, .108, .112, 2.5), (.64, .143, .118, .102, 2.4), (.72, .140, .112, .100, 2.4), (.80, .148, .112, .104, 2.4), (.88, .160, .114, .106, 2.4), (.94, .166, .106, .104, 2.4), (.985, .158, .092, .098, 2.3), (1.015, .128, .076, .086, 2.2), (1.036, .086, .062, .070, 2.0), (1.045, .070, .056, .062, 2.0)),
    'maria': ((.450, .18, .10, .17, 2.6), (.48, .228, .15, .200, 2.6), (.54, .250, .225, .205, 2.5), (.60, .258, .262, .195, 2.4), (.67, .258, .272, .180, 2.3), (.73, .246, .252, .168, 2.3), (.785, .230, .222, .160, 2.3), (.835, .226, .232, .156, 2.4), (.88, .222, .226, .150, 2.4), (.925, .212, .180, .142, 2.3), (.965, .195, .135, .132, 2.2), (1.00, .160, .104, .114, 2.1), (1.028, .104, .080, .088, 2.0), (1.045, .078, .066, .072, 2.0)),
}


def falte(wer, z, w):
    """Falten und Speckrollen im Stoff, w im Bogenmaß"""
    if wer == 'fistus':
        f = .006 * math.sin(3 * w + z * 38) * math.sin(z * 21 + 1) + .004 * math.sin(6 * w - z * 60) + .003 * math.sin(11 * w + z * 90)
        f += .008 * glocke(z, .60, .03) * math.sin(7 * w)
    else:
        f = .005 * math.sin(4 * w + z * 26) * math.sin(z * 17) + .003 * math.sin(9 * w - z * 48) - .010 * glocke(z, .775, .012) * (math.cos(w) > .1) - .006 * glocke(z, .50, .02)
    return f * stufe(1.04, .97, z)


def tupfen(b, wer, a, z, r, col, form=lambda w: 1.0, n=12, ab=.0035):
    """Flacher Fleck auf dem Stoff, a in Grad, r in Metern. form verändert den Halbmesser je Richtung."""
    breit = max(.09, math.hypot(*[c - d for c, d in zip(rumpfpunkt(wer, z, a + 6)[:2], rumpfpunkt(wer, z, a - 6)[:2])]) / math.radians(12))
    ringe = [[rumpfpunkt(wer, z + math.sin(w) * r * k * form(w), a + math.degrees(math.cos(w) * r * k * form(w) / breit), ab) for w in [2 * math.pi * i / n for i in range(n)]] for k in (.05, .5, 1)]
    m = rumpfpunkt(wer, z, 0) - rumpfpunkt(wer, z, 0, .1)
    achse = Vector((SITZ if wer == 'maria' else -SITZ, .24, z))
    b.gitter(ringe, col, lambda i, j, q: rumpfgew(q.z), True, nach=lambda p: p - achse)


def rumpfpunkt(wer, z, a, ab=0.0):
    """Punkt auf dem Rumpf: a in Grad, 0 ist vorn, positiv zu seiner Linken. ab hebt ihn ab."""
    w, v, h, e = tafel(z, RUMPF[wer])
    a = math.radians(a)
    s, c = math.sin(a), math.cos(a)
    q = Vector((w * math.copysign(abs(s) ** (2 / e), s), -(v if c > 0 else h) * math.copysign(abs(c) ** (2 / e), c), 0))
    if wer == 'maria':
        q.y -= .020 * (glocke(q.x, .085, .055) + glocke(q.x, -.085, .055)) * glocke(z, .858, .045) * (c > 0)
    n = q.normalized() if q.length > 0 else Vector((0, -1, 0))
    ab += falte(wer, z, a)
    sx = SITZ if wer == 'maria' else -SITZ
    return Vector((sx, .22 + .20 * (z - .56), z)) + q + n * ab


def rumpf(b, wer, stoff):
    zs = [.450, .465, .48, .50, .52, .545, .57, .595, .62, .645, .67, .695, .72, .745, .77, .795, .82, .845, .87, .895, .92, .94, .96, .98, 1.0, 1.015, 1.028, 1.038, 1.045]
    N = 56
    zufall = random.Random(3)
    reihen = [[rumpfpunkt(wer, z, 360 * j / N) for j in range(N)] for z in zs]
    ix = b.gitter(reihen, stoff, lambda i, j, q: rumpfgew(zs[i]), True)
    b.deckel(ix[0], '#2e2c36')
    b.deckel(ix[-1], KOEPFE[wer]['haut'])


def bein(b, x, v, dick, col, schuh, sohle):
    """Oberschenkel auf dem Sitz, Unterschenkel hinunter in den Fußraum"""
    P = [(x + v * .085, .27, .52), (x + v * .090, .20, .530), (x + v * .095, .10, .550), (x + v * .102, 0, .575), (x + v * .108, -.09, .592), (x + v * .110, -.150, .585), (x + v * .110, -.190, .545), (x + v * .108, -.225, .490), (x + v * .106, -.260, .430), (x + v * .104, -.295, .375), (x + v * .103, -.310, .350)]
    R = [.088, .092, .090, .082, .073, .066, .060, .058, .054, .047, .046]
    b.schlauch(P, [(r * dick, r * dick * .96) for r in R], col, 'Hips', 20, wirr=lambda i, j: .035 * math.sin(j * .9 + i * 1.7) * math.sin(i * 2.1 + j) + .02 * math.sin(j * 1.9 - i))
    f = Vector((x + v * .105, -.36, .315))
    for r in ((sohle, ((-.085, .040, .012), (-.05, .046, .014), (.03, .044, .014), (.085, .036, .012)), -.004), ):
        b.schlauch([f + Vector((0, -y * -1, r[2])) for y, _, _ in r[1]], [(w, h) for _, w, h in r[1]], r[0], 'Hips', 16)
    b.schlauch([f + Vector((0, y, z)) for y, z in ((-.105, .014), (-.09, .022), (-.05, .030), (0, .044), (.035, .058), (.062, .050), (.075, .035))], [(.020, .012), (.036, .022), (.043, .028), (.042, .040), (.040, .050), (.034, .046), (.02, .03)], schuh, 'Hips', 18)
    for k in range(4):
        q = f + Vector((0, -.045 + k * .020, .062 + k * .009))
        b.schlauch([q + Vector((-.022, .004, -.004)), q, q + Vector((.022, .004, -.004))], .0030, '#e8e2d4', 'Hips', 6)


def straehne(b, P, breit, dick, col, n=8, hoch=None):
    """Haarsträhne: breit am Ansatz, spitz am Ende"""
    k = len(P) - 1
    b.schlauch(P, [(breit * (1 - (i / k) ** 2.2 * .92), dick * (1 - (i / k) ** 2.2 * .90)) for i in range(k + 1)], col, 'Head', n, hoch=hoch)


def kurve(a, b, c, d, n):
    a, b, c, d = (Vector(q) for q in (a, b, c, d))
    return [a * (1 - t) ** 3 + b * 3 * t * (1 - t) ** 2 + c * 3 * t * t * (1 - t) + d * t ** 3 for t in [i / n for i in range(n + 1)]]


def haare_fistus(b, platz):
    zufall = random.Random(5)
    # Grundkappe bis in den Nacken und an die Schläfen
    reihen = []
    for z in (1.66, 1.70, 1.74, 1.78, 1.82, 1.855, 1.885, 1.905, 1.912):
        w, v, h, e = tafel(min(z, 1.900), KOEPFE['fistus']['form'])
        d = .010 if z < 1.9 else .02
        r = []
        for x, y in bogen(w + d, v + d, h + d, e, 40):
            # Der Haaransatz läuft vorn hoch und um die Ohren
            y2 = max(y, tafel(z, ((1.66, .055), (1.74, .035), (1.80, .012), (1.835, -.075), (1.87, -.12)))[0]) if y < .06 else y
            r.append(platz((x, y2, z)))
        reihen.append(r)
    ix = b.gitter(reihen, '#3f2719', 'Head', True, nach=lambda m: m - platz((0, 0, 1.76)))
    b.deckel(ix[-1], '#3f2719')
    toene = ('#4a2f20', '#573826', '#3f2719', '#64422c')
    for k in range(120):
        w = k * 2.399963
        hoch = (k + .5) / 120
        rz = math.sqrt(1 - hoch ** 1.6)
        x, y = math.sin(w) * .100 * rz, .012 - math.cos(w) * .096 * rz
        z = 1.835 + .068 * hoch
        if y < -.03 and hoch < .30:
            z = 1.850
        if y > .02 and k % 3 == 0:
            z -= zufall.uniform(.03, .13)
            x, y = x * 1.06, y * 1.10
        d = Vector((x * 10.5, (y - .012) * 10.5 - .35, .15 + hoch * 1.15)).normalized()
        lang = zufall.uniform(.050, .092)
        q = Vector((x, y, z))
        neig = Vector((zufall.uniform(-.5, .5), zufall.uniform(-.6, .2), zufall.uniform(-.2, .5)))
        P = kurve(q - d * .02, q + d * lang * .35, q + d * lang * .7 + neig * .012, q + (d + neig * .35).normalized() * lang, 5)
        straehne(b, [platz(p) for p in P], zufall.uniform(.017, .024), zufall.uniform(.012, .017), zufall.choice(toene), 7)


def haare_maria(b, platz):
    zufall = random.Random(9)
    toene = ('#f0cf74', '#e6bd58', '#f7de94', '#d9a945')
    reihen = []
    for z in (1.60, 1.65, 1.70, 1.75, 1.80, 1.845, 1.880, 1.905, 1.915):
        w, v, h, e = tafel(min(z, 1.900), KOEPFE['maria']['form'])
        d = .016 if z < 1.9 else .024
        r = []
        for x, y in bogen(w + d, v + d, h + d + .008, e, 44):
            y2 = max(y, tafel(z, ((1.60, .045), (1.72, .040), (1.79, .020), (1.835, -.070), (1.87, -.13)))[0]) if y < .06 else y
            r.append(platz((x, y2, z)))
        reihen.append(r)
    ix = b.gitter(reihen, '#c8963a', 'Head', True, nach=lambda m: m - platz((0, 0, 1.76)))
    b.deckel(ix[-1], '#c8963a')
    # Lange Wellen vom Scheitel bis auf die Schultern, in drei Lagen
    for lage, (zahl, aus, tief) in enumerate(((22, .010, 1.44), (24, .022, 1.47), (20, .032, 1.52))):
        for k in range(zahl):
            t = k / (zahl - 1)
            w = math.radians(lerp(58, 302, t)) + zufall.uniform(-.04, .04)
            rx, ry = .118 + aus, .118 + aus
            sx, cy = math.sin(w), -math.cos(w)
            fuss = Vector((sx * rx * 1.10, .010 + cy * ry * 1.02, tief + zufall.uniform(-.03, .03)))
            if cy < .1:
                fuss.y += .030
                fuss.x *= 1.06
            seite = Vector((sx * rx * 1.02, .012 + cy * ry, 1.72))
            wurzel = Vector((sx * .045 + .018, .0 + cy * .040, 1.905 + aus * .3))
            welle = zufall.uniform(0, 6)
            P = kurve(wurzel, Vector((sx * rx * .85, .010 + cy * ry * .85, 1.915 + aus)), seite + Vector((0, 0, .06)), seite, 6)[:-1] + kurve(seite, seite - Vector((0, 0, .06)), fuss + Vector((0, 0, .09)), fuss, 8)
            q = [p + Vector((cy * -1, sx, 0)) * .009 * math.sin(i * .95 + welle) * min(1, i / 5) + Vector((sx, cy, 0)) * .010 * math.sin(i * .95 + welle + 1.3) * min(1, i / 5) for i, p in enumerate(P)]
            straehne(b, [platz(p) for p in q], zufall.uniform(.017, .023), zufall.uniform(.009, .013), toene[(k + lage) % 4], 7, hoch=(sx, cy, 0))
    # Pony zur Seite
    for k in range(11):
        t = k / 10
        x = lerp(-.085, .090, t)
        a = Vector((.022, -.055, 1.912))
        e = Vector((x * 1.12, -.112 + .035 * (abs(x) / .09) ** 2, 1.822 - .060 * (abs(x) / .09) ** 2 + zufall.uniform(-.006, .006)))
        P = kurve(a, a + Vector((x * .5, -.050, .016)), e + Vector((-.01, -.012, .045)), e, 6)
        straehne(b, [platz(p) for p in P], .018, .009, toene[k % 4], 7, hoch=(0, -1, .5))


def figur(wer):
    fi = wer == 'fistus'
    x = -SITZ if fi else SITZ
    platz = kopfplatz(x)
    haut = KOEPFE[wer]['haut']
    # ---------- Kopf mit Mienen ----------
    def kopf(**form):
        b = Fein()
        gesicht(b, wer, platz, **form)
        if fi:
            haare_fistus(b, platz)
            zufall = random.Random(3)
            p = KOEPFE[wer]
            n = 0
            while n < 420:
                w = zufall.uniform(-1.55, 1.55)
                z = zufall.uniform(1.550, 1.676)
                bw, bv, _, e = tafel(z, p['form'])
                xx, y = bw * math.copysign(abs(math.sin(w)) ** (2 / e), w), -bv * abs(math.cos(w)) ** (2 / e)
                n += 1
                if abs(xx) < .056 and 1.606 < z < 1.652 or abs(xx) < .032 and z > 1.66:
                    continue
                d = Vector((xx / bw, y / bv, 0)).normalized()
                k = form.get('auf', 0) * stufe(0, .04, p['zm'] - z) * stufe(.02, -.055, y)
                b.zacke(platz(Vector((xx, y - .002, z - .040 * k)) - Vector((0, 0, 0)) + d * -.001 + Vector((0, .010 * k, 0))), d + Vector((0, 0, -.6)), .0014, .0036, '#5b4030', 'Head', 3)
            # Pulver unter der Nase zeigt das Spiel erst nach der Linie, deshalb ein eigenes Teil
        else:
            haare_maria(b, platz)
            for v in (1, -1):
                o = platz((v * .120, .006, 1.672))
                b.reif(o + Vector((0, 0, -.026)), .026, .0026, '#f0c24a', Y, Z, 28, 7, 'Head')
            # Lachfältchen
            for v in (1, -1):
                for k in range(3):
                    b.schlauch([platz((v * .083, -.066, 1.752 - k * .007)), platz((v * .090, -.052, 1.755 - k * .010)), platz((v * .096, -.036, 1.757 - k * .013))], [.0007, .0010, .0004], '#c88a72', 'Head', 4)
            # Sonnenbrille im Haar
            for v in (1, -1):
                b.polster(platz((v * .044, -.088, 1.918)), (.066, .010, .042), '#3a1a38', g='Head', rot=dreh('x', -62), rund=.48)
                b.schlauch([platz((v * .078, -.080, 1.914)), platz((v * .122, -.02, 1.885)), platz((v * .134, .05, 1.85))], .0032, '#e0408a', 'Head', 6)
            b.schlauch([platz((-.016, -.090, 1.922)), platz((.016, -.090, 1.922))], .0032, '#e0408a', 'Head', 6)
        return b
    grund = kopf()
    formen = {n: kopf(**f).v for n, f in {'mund_auf': dict(auf=1), 'laecheln': dict(laechelt=1), 'spitz': dict(spitz=1), 'brauen': dict(braue=1)}.items()}
    k_ob = grund.netz(wer + '_kopf', formen, streu=.035)

    # ---------- Körper ----------
    b = Fein()
    hals = [(1.035, .058 if fi else .072), (1.06, .054 if fi else .068), (1.085, .052 if fi else .066), (1.11, .054 if fi else .068), (1.13, .056 if fi else .070)]
    b.schlauch([(x, tafel(z, ((1.035, .315), (1.13, .300)))[0], z) for z, _ in hals], [(r, r * 1.05) for _, r in hals], lambda i, j, m: mix(haut, '#b87a60', .3 if m.y < .30 else .1), lambda i: [{'Chest': 1.0}, {'Chest': .6, 'Neck': .4}, {'Neck': 1.0}, {'Neck': .5, 'Head': .5}, {'Head': 1.0}][i], 24)
    if fi:
        flecken = random.Random(12)
        tupfer = [(flecken.uniform(-85, 85), flecken.uniform(.64, .97), flecken.uniform(.006, .021) * flecken.uniform(.6, 1), flecken.choice(('#a8835c', '#b7966f', '#8c5a3a', '#9a8a4a')), flecken.uniform(0, 6)) for _ in range(46)]

        def stoff(i, j, m):
            if m.z < .575:
                return '#2e2c36'
            return mix('#ddd6cb', '#c4bcb0', .5 * (math.sin(i * 1.7 + j * .8) > .5))
        rumpf(b, wer, stoff)
        for ta, tz, tr, tc, tw in tupfer:
            tupfen(b, wer, ta, tz, tr, mix('#ddd6cb', tc, .8), lambda w, tw=tw: 1 + .28 * math.sin(2 * w + tw) + .16 * math.sin(5 * w + tw * 3), 11)
        # Hemdsaum, Gürtel, Knopfleiste, Knöpfe
        b.gitter([[rumpfpunkt(wer, z + .010 * math.sin(math.radians(3 * a)), a, .010 + (0 if k else .006) + .004 * math.sin(math.radians(a * 7))) for a in range(-180, 181, 10)] for k, z in enumerate((.560, .59, .62))], '#d2cabe', lambda i, j, q: rumpfgew(q.z), nach=lambda m: m - Vector((x, .24, m.z)))
        zs = [.575 + k * .022 for k in range(20)]
        b.gitter([[rumpfpunkt(wer, z, a, .006) for a in (-6.5, -5, 0, 5, 6.5)] for z in zs], '#e6e0d6', lambda i, j, q: rumpfgew(zs[i]), nach=(0, -1, 0))
        for z in (.62, .69, .76, .83):
            q = rumpfpunkt(wer, z, -3, .008)
            b.schlauch([q, q + Vector((0, -.004, 0))], .0062, '#8d8478', lambda i, z=z: rumpfgew(z), 12)
        # Offener Kragen
        for v in (1, -1):
            b.gitter([[rumpfpunkt(wer, z, v * a, h) for a, z, h in reihe] for reihe in
                      (((14, .985, .012), (34, 1.015, .018), (70, 1.030, .016), (120, 1.036, .010), (178, 1.040, .010)),
                       ((8, .955, .018), (30, .975, .026), (70, 1.002, .024), (120, 1.012, .018), (178, 1.018, .018)),
                       ((16, .925, .014), (42, .955, .022), (74, .985, .022), (120, 1.002, .016), (178, 1.008, .016)))], '#ece6dc', 'Chest', nach=lambda m: m - Vector((x, .30, m.z - .02)))
        b.gitter([[rumpfpunkt(wer, z, a, .0075) for a in (-w, 0, w)] for z, w in ((.93, 2), (.96, 8), (.99, 13), (1.02, 20), (1.04, 30))], haut, 'Chest', nach=(0, -1, .2))
        # Krawatte: gelockert, schief, liegt auf Brust und Bauch
        P = [(1.5, .948), (2.5, .92), (4, .88), (6, .83), (8, .78), (10, .73), (11, .69), (12, .655), (12.5, .632)]
        Br = [2.6, 4.2, 6.5, 8.5, 10, 11.5, 12.5, 7, .6]
        for unten_ in (0, 1):
            b.gitter([[rumpfpunkt(wer, z - .010 * abs(s) * (i > 6), a + s * w, .017 - .005 * unten_ + .004 * (1 - abs(s)) + .003 * math.sin(i * 1.7)) for s in (-1, -.5, 0, .5, 1)] for i, ((a, z), w) in enumerate(zip(P, Br))], lambda i, j, m: '#c2141c' if j in (1, 2) else '#a50f18', lambda i, j, q: rumpfgew(q.z), nach=(0, -1 if not unten_ else 1, 0))
        q = rumpfpunkt(wer, .957, 1.5, .020)
        b.schlauch([q + Vector((0, .004, .022)), q + Vector((0, 0, .012)), q + Vector((0, -.002, -.008)), q + Vector((0, .002, -.020))], [(.017, .010), (.020, .013), (.015, .012), (.010, .008)], '#d01a22', 'Chest', 12)
        b.schlauch([rumpfpunkt(wer, z, a, .010) for a, z in ((2, .968), (14, .985), (32, 1.005), (60, 1.022), (110, 1.030), (180, 1.034), (250, 1.030), (300, 1.022), (328, 1.005), (346, .985), (358, .968))], (.008, .004), '#a50f18', 'Chest', 6)
        # Brusttasche
        b.gitter([[rumpfpunkt(wer, z, a, .008) for a in (22, 30, 38, 46)] for z in (.835, .86, .885, .895)], '#cfc7ba', lambda i, j, q: rumpfgew(q.z), nach=(.4, -1, 0))
        farbig = lambda i, j, m: '#8c5a3a' if (i * 7 + j * 3) % 41 == 0 else mix('#ddd6cb', '#c4bcb0', .5 * ((i + j) % 4 == 0))
        S, E, W = lambda v: (x + v * .150, .292, .955), lambda v: (x + v * .225, .165, .745), lambda v: (x + v * .165, -.070, .800)
    else:
        def stoff(i, j, m):
            a = 360 * (j + .5) / 56
            a = a if a <= 180 else a - 360
            if m.z < .50:
                return '#3a3458'
            if abs(a) < tafel(m.z, ((.93, 0), (.945, 10), (1.0, 34), (1.045, 70)))[0]:
                return haut
            return mix('#1fa0a4', '#157a86', .4 * ((i * 3 + j) % 5 == 0))
        rumpf(b, wer, stoff)
        # Große Blüten auf Türkis
        for k, (ba, bz) in enumerate(((-50, .60), (-16, .69), (24, .60), (52, .70), (-46, .84), (8, .835), (50, .86), (-78, .72), (86, .60), (-100, .86), (110, .80), (140, .7), (-140, .75), (-70, .95), (78, .945), (-8, .57))):
            r_ = (.036, .030, .041)[k % 3]
            tupfen(b, wer, ba, bz, r_, ('#fff6ea', '#ff9a72', '#ffd84a')[k % 3], lambda w, k=k: .70 + .38 * math.cos(5 * w + k), 40)
            tupfen(b, wer, ba, bz, r_ * .26, ('#ffb030', '#fff0c0', '#d05a30')[k % 3], n=10, ab=.0055)
        b.gitter([[rumpfpunkt(wer, z, a, d) for a in range(-180, 181, 10)] for z, d in ((.492, .006), (.500, .014), (.512, .010))], '#f0a03a', lambda i, j, q: rumpfgew(q.z), nach=lambda m: m - Vector((x, .24, m.z)))
        b.schlauch([rumpfpunkt(wer, tafel(abs(a), ((0, .944), (12, .950), (34, 1.0), (70, 1.036), (180, 1.040)))[0], a, .004) for a in range(-180, 181, 12)], (.006, .006), '#f0a03a', 'Chest', 7)
        # Kette mit Herz
        K = [rumpfpunkt(wer, tafel(abs(a), ((0, .962), (20, .985), (45, 1.018), (90, 1.036)))[0], a, .005) for a in range(-84, 85, 6)]
        for q in K:
            b.kugel(q, .0036, '#f0c24a', 'Chest', 7, 5)
        q = rumpfpunkt(wer, .950, 0, .010)
        for v in (1, -1):
            b.ei(q + Vector((v * .0055, 0, .004)), (.0078, .0045, .0075), '#d02a4a', 'Chest', 10, 7)
        b.zacke(q + Vector((0, 0, .002)), (0, 0, -1), .0115, .018, '#d02a4a', 'Chest', 8)
        # Gurt: von der linken Schulter über die Brust zum Schloss, dazu der Beckengurt
        for d, seite in ((.013, 1), (.0095, -1)):
            for bahn in ([(34, 1.015), (32, .985), (28, .95), (20, .90), (10, .85), (-2, .80), (-16, .745), (-32, .68), (-52, .61), (-78, .55)], [(80, .53), (55, .515), (30, .507), (0, .505), (-30, .507), (-55, .515), (-80, .53)]):
                b.gitter([[rumpfpunkt(wer, z + s * (.022 if len(bahn) == 7 else .012), a + s * (0 if len(bahn) == 7 else 5.2), d) for s in (-1, 0, 1)] for a, z in bahn], '#26252c' if seite > 0 else '#17171c', lambda i, j, q: rumpfgew(q.z), nach=lambda m, s=seite: (m - Vector((x, .25, m.z))) * s)
        farbig = lambda i, j, m: '#157a86' if (i * 5 + j * 3) % 11 == 0 else '#1fa0a4'
        S, E, W = lambda v: (x + v * .182, .300, .945), lambda v: (x + v * .262, .150, .745), lambda v: (x + v * .165, -.085, .835)
    enden = {}
    for v in (1, -1):
        armnetz(b, wer, v, S(v), E(v), W(v), farbig)
        enden[v] = (S(v), E(v), W(v))
        bein(b, x, v, .92 if fi else 1.22, (lambda i, j, m: mix('#2e2c36', '#403d4a', .5 * ((i + j) % 3 == 0))) if fi else (lambda i, j, m: mix('#3a3458', '#4a4370', .5 * ((i + j) % 3 == 0))), '#231f26' if fi else '#f0ece4', '#eceae4' if fi else '#e0408a')
    k2 = b.netz(wer + '_koerper', streu=.04)

    # ---------- Skelett: schon im Sitzen gebaut ----------
    arm_ = bpy.data.armatures.new(wer + '_skelett')
    sk = bpy.data.objects.new(wer, arm_)
    bpy.context.scene.collection.objects.link(sk)
    bpy.context.view_layer.objects.active = sk
    bpy.ops.object.mode_set(mode='EDIT')
    def kn(n, a, c, p=None):
        e = arm_.edit_bones.new(n)
        e.head, e.tail = a, c
        if p:
            e.parent = arm_.edit_bones[p]
    kn('Hips', (x, .22, .52), (x, .23, .62))
    kn('Spine', (x, .235, .62), (x, .26, .78), 'Hips')
    kn('Chest', (x, .265, .78), (x, .31, 1.03), 'Spine')
    kn('Neck', (x, .312, 1.035), (x, .295, 1.105), 'Chest')
    kn('Head', (x, .285, 1.105), (x, .285, 1.38), 'Neck')
    for n, v in (('Left', 1), ('Right', -1)):
        s, e, w = enden[v]
        kn(n + 'UpperArm', s, e, 'Chest')
        kn(n + 'LowerArm', e, w, n + 'UpperArm')
    bpy.ops.object.mode_set(mode='OBJECT')
    for ob in (k_ob, k2):
        ob.parent = sk
        ob.modifiers.new('Skelett', 'ARMATURE').object = sk
    # ---------- Augen und Lider, das Spiel hängt sie an den Kopf ----------
    if fi:
        augen('fistus_auge', .0365 * GROSS, '#6a4a2a', '#f0b4b0', 11)
        lid('fistus_lid', .0365 * GROSS, '#c98a72', False)
        b = Fein()
        zufall = random.Random(8)
        for _ in range(70):
            q = Vector((zufall.gauss(0, .014), 0, 1.6625 + zufall.gauss(0, .0035)))
            q.y = -.108 - .012 * glocke(q.x, 0, .02)
            b.kugel(platz(q) - platz((0, 0, 1.57)), zufall.uniform(.0014, .0034), '#ffffff', None, 6, 4)
        b.netz('pulvernase', streu=.03)
    else:
        augen('maria_auge', .0300 * GROSS, '#3a7ab8', '#fbf4ee', 0)
        lid('maria_lid', .0300 * GROSS, '#dba496', True)


# ====================================================================== Hände
def haende():
    """Rechte Hand: Handgelenk im Ursprung, Finger nach −y, Handrücken nach +z, Daumen nach +x. Die linke spiegelt das Spiel."""
    FINGER = ((.030, -.083, .0100, (.042, .027, .022)), (.0100, -.088, .0104, (.046, .030, .023)), (-.0105, -.085, .0100, (.042, .028, .022)), (-.0300, -.077, .0088, (.033, .022, .019)))
    POSEN = {
        # je Finger drei Winkel gegen die Handfläche, dazu der Weg des Daumens
        'griff': (((44, 98, 140),) * 4, ((.030, -.020, -.008), (.046, -.046, -.026), (.044, -.076, -.052), (.030, -.094, -.074))),
        'lenkrad': (((70, 160, 232), (72, 164, 236), (72, 164, 236), (70, 160, 230)), ((.030, -.020, -.010), (.044, -.046, -.026), (.040, -.074, -.040), (.020, -.092, -.050))),
        'spitz': (((46, 92, 122), (62, 122, 165), (72, 140, 190), (80, 150, 205)), ((.030, -.020, -.010), (.042, -.044, -.034), (.038, -.068, -.058), (.029, -.086, -.078))),
        'offen': (((8, 22, 34), (12, 28, 42), (16, 34, 48), (18, 38, 52)), ((.030, -.022, -.006), (.056, -.042, -.012), (.072, -.066, -.018), (.080, -.090, -.022))),
    }
    for art, (hg, naegel) in {'fistus': ('#dba583', '#e8c4ae'), 'maria': ('#eab69a', '#d02a4a')}.items():
        for name, (winkel, daumen) in POSEN.items():
            if art == 'maria' and name == 'griff':
                continue
            for seite, sp in (('rechts', 1),):
                b = Fein()
                M = lambda q: Vector((q[0] * sp, q[1], q[2]))
                dunkel = mix(hg, '#a8604c', .55)
                # Handteller
                teller = ((.016, .0245, .0225, 0, 0), (0, .0255, .0215, 0, 0), (-.012, .0290, .0205, .001, 0), (-.026, .0370, .0200, .002, -.001), (-.042, .0410, .0190, .001, -.001), (-.058, .0420, .0175, 0, 0), (-.072, .0415, .0160, 0, 0), (-.084, .0400, .0140, 0, -.001), (-.092, .0370, .0105, 0, -.002))
                reihen = []
                for y, w, d, mx, mz in teller:
                    r = []
                    for k in range(24):
                        a = 2 * math.pi * k / 24
                        s, c = math.sin(a), math.cos(a)
                        px, pz = w * math.copysign(abs(s) ** .78, s), d * math.copysign(abs(c) ** .85, c)
                        if c > 0:
                            # Sehnen und Knöchel
                            pz += .0026 * sum(glocke(px, fx, .0055) for fx, *_ in FINGER) * stufe(-.02, -.075, y) - .0012
                        elif s > 0:
                            pz -= .0060 * glocke(px, .026, .014) * glocke(y, -.036, .022)
                        r.append(M((mx + px, y, mz + pz)))
                    reihen.append(r)
                ix = b.gitter(reihen, lambda i, j, m: mix(hg, '#d88a74', .28 * stufe(.002, -.012, m.z)), None, True)
                b.deckel(ix[0], hg)
                b.deckel(ix[-1], hg)

                def glied(P, R, nagel):
                    """Finger mit Gelenken und Nagel. P: vier Punkte, R: Halbmesser"""
                    punkte, radien = [], []
                    for i in range(3):
                        for t in ((0, 1.04), (.12, 1.06), (.35, .95), (.62, .93), (.86, 1.0)):
                            punkte.append(P[i].lerp(P[i + 1], t[0]))
                            radien.append(R * (1 - .10 * (i + t[0])) * t[1])
                    d = (P[3] - P[2]).normalized()
                    r = R * .74
                    for t, k in ((0, 1.02), (.4, .92), (.72, .66), (.92, .30)):
                        punkte.append(P[3] - d * r * .5 + d * r * 1.1 * t)
                        radien.append(r * k * 1.05)
                    # Knicke an den Gelenken glätten
                    glatt = [punkte[0]] + [(punkte[k - 1] + punkte[k] * 2 + punkte[k + 1]) / 4 for k in range(1, len(punkte) - 1)] + [punkte[-1]]
                    b.schlauch(glatt, [(a, a * .94) for a in radien], lambda i, j, m: mix(hg, '#d07a64', .30 * (i in (5, 6, 10, 11)) + .22 * (i > 13)), None, 14)
                    # Nagel sitzt auf der Streckseite
                    n = nagel.normalized()
                    q = d.cross(n)
                    m = P[2].lerp(P[3], .72) + n * R * .68
                    ueber = 1.25 if art == 'maria' else .85
                    b.gitter([[m + d * t * R * .95 + q * s * R * .52 * (1 - .25 * (abs(t) > .6)) + n * (.0008 - .24 * R * s * s - .22 * R * max(0, t) ** 2) for s in (-1, -.5, 0, .5, 1)] for t in (-.55, -.25, .1, .45, .7, ueber)], naegel, nach=n)
                for (fx, fy, r, lg), wi in zip(FINGER, winkel):
                    P = [Vector((fx, fy + .012, -.001))]
                    P[0] = Vector((fx, fy, -.001))
                    d = None
                    for l, w in zip(lg, wi):
                        a = math.radians(w)
                        d = Vector((-fx * .10 * (w < 60) , -math.cos(a), -math.sin(a)))
                        P.append(P[-1] + d.normalized() * l)
                    # In der Faust rücken die Fingerspitzen zusammen
                    a = math.radians(wi[2] + 90)
                    n = Vector((0, math.cos(a) * 1, math.sin(a)))
                    n = Vector((0, -math.sin(math.radians(wi[2])), math.cos(math.radians(wi[2]))))
                    glied([M(q) for q in P], r, M(n))
                    b.ei(M((fx, fy + .004, .0050)), (.0090, .0125, .0062), mix(hg, '#d88a74', .22), None, 12, 8)
                D = [Vector(q) for q in daumen]
                d = (D[3] - D[2]).normalized()
                quer = Vector((.75, -.1, .55)) if name != 'offen' else Vector((.1, .2, 1))
                n = (quer - d * quer.dot(d)).normalized()
                glied([M(q) for q in D], .0122, M(n))
                b.ei(M((.027, -.030, -.010)), (.0165, .026, .0145), mix(hg, '#d88a74', .1), None, 14, 9, rot=dreh('z', 24 * sp))
                b.netz('%s_%s_%s' % (art, name, seite), streu=.035)


# ====================================================================== Dateien
def sichern(datei):
    summe = sum(len(o.data.polygons) for o in bpy.data.objects if o.type == 'MESH')
    # Ohne Normalen je Gesichtsform, sie wären größer als das ganze Netz
    bpy.ops.export_scene.gltf(filepath=os.path.join(ZIEL, datei), export_format='GLB', export_animations=False, export_vertex_color='ACTIVE',
                              export_all_vertex_colors=False, export_apply=False, export_yup=True, export_morph_normal=False)
    schrumpfen.schrumpfe(os.path.join(ZIEL, datei))
    print('DATEI %s: %d Dreiecke' % (datei, summe))


# ====================================================================== Von Weitem
def grob(teile, name, budget, klein):
    """Alle Teile zu einem Netz. budget: Dreiecke je Teil. Inseln unter klein Metern fallen weg.
    Kanten zwischen Hell und Dunkel bleiben länger stehen als glatte Flächen. Farbe und Material holt sich jede neue Fläche
    von den alten darunter: Es gilt, was an den meisten Stellen liegt, sonst zacken dunkle Leisten in helles Blech."""
    namen, V, F, M, C = [], [], [], [], []
    for teil, lage in teile:
        ob = bpy.data.objects[teil]
        me = ob.data
        bm = bmesh.new()
        bm.from_mesh(me)
        if ob.data.shape_keys:
            for v, k in zip(bm.verts, ob.data.shape_keys.reference_key.data):
                v.co = k.co
        bmesh.ops.transform(bm, matrix=ob.matrix_basis, verts=bm.verts)
        bmesh.ops.triangulate(bm, faces=bm.faces)
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.0004)
        # Ab hier zwei Kopien: eine zum Nachschlagen, eine zum Verkleinern
        baum = BVHTree.FromBMesh(bm)
        bm.faces.ensure_lookup_table()
        fl = bm.loops.layers.float_color.active
        alt = [(tuple(f.loops[0][fl]), me.materials[f.material_index].name.split('.')[0]) for f in bm.faces]
        proben = [(f.calc_center_median() + f.normal * .002, f.calc_area()) for f in bm.faces]
        gesehen, weg = set(), []
        for v in bm.verts:
            if v in gesehen:
                continue
            insel, offen = [], [v]
            gesehen.add(v)
            while offen:
                q = offen.pop()
                insel.append(q)
                for e in q.link_edges:
                    w = e.other_vert(q)
                    if w not in gesehen:
                        gesehen.add(w)
                        offen.append(w)
            if max(max(q.co[k] for q in insel) - min(q.co[k] for q in insel) for k in range(3)) < klein:
                weg += insel
        bmesh.ops.delete(bm, geom=weg, context='VERTS')
        bm.verts.index_update()
        rand = []
        for v in bm.verts:
            arten = {(me.materials[f.material_index].name.split('.')[0]) for f in v.link_faces}
            hell = [sum(tuple(f.loops[0][fl])[:3]) / 3 for f in v.link_faces]
            if len(arten) > 1 or hell and max(hell) - min(hell) > .18:
                rand.append(v.index)
        neu = bpy.data.meshes.new('grob')
        bm.to_mesh(neu)
        bm.free()
        o = bpy.data.objects.new('grob', neu)
        bpy.context.scene.collection.objects.link(o)
        d = o.modifiers.new('klein', 'DECIMATE')
        d.ratio = min(1, budget[teil] / max(1, len(neu.polygons)))
        d.use_collapse_triangulate = True
        g = o.vertex_groups.new(name='flach')
        d.vertex_group = 'flach'
        d.vertex_group_factor = 1
        # Wie stark Farbkanten zu schonen sind, ist je Teil anders. Es gewinnt, was dem Vorbild am nächsten kommt.
        bestes = None
        for schon in (.6, .3, .15, .06, .02):
            g.add(range(len(neu.vertices)), 1, 'REPLACE')
            if rand:
                g.add(rand, schon, 'REPLACE')
            o.update_tag()
            fertig = o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh()
            ecken = [v.co.copy() for v in fertig.vertices]
            flaechen = [tuple(p.vertices) for p in fertig.polygons]
            arten = []
            for p in fertig.polygons:
                a_, b_, c_ = [ecken[q] for q in p.vertices]
                stimmen = {}
                for a in range(1, 7):
                    for b in range(1, 8 - a):
                        w = alt[baum.find_nearest((a_ * a + b_ * b + c_ * (8 - a - b)) / 8 + p.normal * .004)[2]]
                        # Erst Helligkeit und Material, dann das Mittel daraus: Schmutziges Weiß hat viele Töne, die Leiste nur einen
                        stimmen.setdefault((w[1], round(sum(w[0][:3]) * 1.6)), []).append(w[0])
                meiste = max(stimmen, key=lambda q: len(stimmen[q]))
                toene = stimmen[meiste]
                arten.append((tuple(sum(t[q] for t in toene) / len(toene) for q in range(len(toene[0]))), meiste[0]))
            probe = BVHTree.FromPolygons(ecken, flaechen)
            fehler = 0
            for (mitte, gross), (farbe_, stoff) in zip(proben, alt):
                da = arten[probe.find_nearest(mitte)[2]]
                fehler += gross * (sum(abs(x - y) for x, y in zip(farbe_[:3], da[0][:3])) + (da[1] != stoff))
            if bestes is None or fehler < bestes[0]:
                bestes = (fehler, ecken, flaechen, arten, schon)
        print('  %-14s %5d Dreiecke, Farbkanten %.2f, Abweichung %.3f' % (teil, len(bestes[2]), bestes[4], bestes[0]))
        for matrix in lage:
            n = len(V)
            V += [matrix @ v for v in bestes[1]]
            for ecken, (farbe_, stoff) in zip(bestes[2], bestes[3]):
                if stoff not in namen:
                    namen.append(stoff)
                F.append([n + q for q in ecken])
                M.append(namen.index(stoff))
                C.append(farbe_)
        bpy.data.objects.remove(o)
    me = bpy.data.meshes.new(name)
    me.from_pydata(V, [], F)
    for n in namen:
        me.materials.append(material(n))
    ca = me.color_attributes.new('Farbe', 'FLOAT_COLOR', 'CORNER')
    for p, m, c in zip(me.polygons, M, C):
        p.material_index = m
        for li in p.loop_indices:
            ca.data[li].color = c
    me.validate()
    print('TEIL %-22s %6d Dreiecke, %d Flächenarten' % (name, len(F), len(namen)))
    return me


def fern():
    """Der ganze Wagen mit Maria als ein Netz, für Entfernungen, in denen niemand mehr Einzelheiten sieht"""
    wagen()
    innen()
    figur('maria')
    eins = [Matrix.Identity(4)]
    raeder = [Matrix.Translation((x, -z, .345)) @ Matrix.Rotation(0 if x > 0 else math.pi, 4, 'Z') for x in (.79, -.79) for z in (1.33, -1.34)]
    teile = [('wagen', eins), ('rad', raeder), ('innen', eins), ('maria_kopf', eins), ('maria_koerper', eins)]
    netze = [grob(teile, 'fern', dict(wagen=5400, rad=300, innen=700, maria_kopf=420, maria_koerper=420), .05),
             grob(teile, 'weit', dict(wagen=1700, rad=110, innen=170, maria_kopf=130, maria_koerper=100), .14)]
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o)
    for me in netze:
        bpy.context.scene.collection.objects.link(bpy.data.objects.new(me.name, me))


for teil, datei, bauer in (('wagen', 'maria_wagen.glb', (wagen,)), ('innen', 'maria_innen.glb', (innen,)), ('figuren', 'maria_figuren.glb', (lambda: figur('fistus'), lambda: figur('maria'), haende)), ('fern', 'maria_fern.glb', (fern,))):
    if NUR and teil not in NUR:
        continue
    leeren()
    for f in bauer:
        f()
    sichern(datei)
