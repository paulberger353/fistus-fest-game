"""Erzeugt die feinen Modelle der Messer-Szene: Fistus als Filmfigur aus einzelnen Teilen, das Messer, den Kram aus
der Hosentasche und die Kulisse. Aufruf: blender -b --python-exit-code 1 -P film_messer.py -- ZIELORDNER

Haut und Stoff entstehen als Abstandsfeld (negativ innen) auf einem Raster und werden daraus vernetzt. Maße in Metern
wie an der stehenden Figur, vorn ist -Y. Der Knick jeder Fläche entsteht im Shader, die Netze teilen sich ihre Punkte.
"""
import sys, os, math, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
import openvdb
from bau import *

ZIEL = sys.argv[sys.argv.index('--') + 1]
NUR = sys.argv[sys.argv.index('--') + 2:]  # etwa kopf messer: nur diese Dateien
HAUT, ROT, RING, HAAR = '#dba583', '#cf7f68', '#7c3b58', '#4a2f20'
ZAEHLER = {}


# ---------- Abstandsfelder ----------
def misch(a, b, t):
    return a + (b - a) * t


def stufe(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def glocke(x, breit):
    return np.exp(-(x / breit) ** 2)


def dazu(a, b, k):
    """Weiche Vereinigung"""
    h = np.clip(.5 + .5 * (b - a) / k, 0, 1)
    return misch(b, a, h) - k * h * (1 - h)


def weg(a, b, k):
    """Weich abziehen"""
    return -dazu(-a, b, k)


def ellipsoid(P, m, r, R=None):
    q = [P[i] - m[i] for i in range(3)]
    if R is not None:
        q = [sum(R[j][i] * q[j] for j in range(3)) for i in range(3)]
    k0 = np.sqrt(sum((q[i] / r[i]) ** 2 for i in range(3)))
    k1 = np.sqrt(sum((q[i] / r[i] ** 2) ** 2 for i in range(3)))
    return np.where(k1 > 1e-6, k0 * (k0 - 1) / np.maximum(k1, 1e-6), -min(r))


def stab(P, a, b, ra, rb=None):
    """Kapsel, die von ra nach rb dicker oder dünner wird"""
    rb = ra if rb is None else rb
    a, b = np.array(a, np.float32), np.array(b, np.float32)
    d = b - a
    t = np.clip(sum((P[i] - a[i]) * d[i] for i in range(3)) / max(float(d @ d), 1e-9), 0, 1)
    return np.sqrt(sum((P[i] - a[i] - d[i] * t) ** 2 for i in range(3))) - (ra + (rb - ra) * t)


def zug(P, punkte, radien):
    """Schlauch durch mehrere Punkte"""
    f = None
    for i in range(len(punkte) - 1):
        s = stab(P, punkte[i], punkte[i + 1], radien[i], radien[i + 1])
        f = s if f is None else np.minimum(f, s)
    return f


def rauschen(P, gross, saat=0):
    """Weiches Rauschen zwischen -1 und 1"""
    z = np.random.default_rng(saat)
    f = 0
    for i in range(7):
        r = z.normal(size=3)
        r *= gross * z.uniform(.6, 1.5) / np.linalg.norm(r)
        f = f + np.sin(P[0] * r[0] + P[1] * r[1] + P[2] * r[2] + z.uniform(0, 6.3) + .8 * np.sin(P[1] * r[2] * .7 - P[2] * r[0] * .6 + i))
    return f / 4.5


class Form:
    """Rasterfeld mit Netz: Punkte, Dreiecke, Normalen und eingebackene Verdeckung"""

    def __init__(self, feld, von, bis, schritt, ziel):
        self.feld = feld
        ax = [np.arange(von[i], bis[i] + schritt, schritt, dtype=np.float32) for i in range(3)]
        P = np.meshgrid(*ax, indexing='ij', sparse=True)
        f = np.broadcast_to(feld(P), [len(a) for a in ax]).astype(np.float32)
        g = openvdb.FloatGrid(float(schritt * 4))
        g.copyFromArray(np.clip(f, -schritt * 4, schritt * 4))
        p, dreiecke, vierecke = g.convertToPolygons(0.0, 0.0)
        p = np.array(p) * schritt + np.array(von)
        me = bpy.data.meshes.new('roh')
        me.from_pydata(p.tolist(), [], [list(map(int, q)) for q in vierecke] + [list(map(int, q)) for q in dreiecke])
        ob = bpy.data.objects.new('roh', me)
        bpy.context.scene.collection.objects.link(ob)
        m = ob.modifiers.new('weniger', 'DECIMATE')
        m.ratio = min(1, ziel / (len(vierecke) * 2))
        m = ob.modifiers.new('dreiecke', 'TRIANGULATE')
        neu = bpy.data.meshes.new_from_object(ob.evaluated_get(bpy.context.evaluated_depsgraph_get()))
        bpy.data.objects.remove(ob)
        self.p = np.array([v.co for v in neu.vertices], np.float32)
        self.f = np.array([q.vertices for q in neu.polygons])
        self.n = self.steigung(self.p)
        # Außen muss außen sein
        a, b, c = (self.p[self.f[:, i]] for i in range(3))
        if ((np.cross(b - a, c - a) * self.n[self.f[:, 0]]).sum(1)).mean() < 0:
            self.f = self.f[:, ::-1]
        self.ao = np.clip(.5 * (self.wert(self.p + self.n * .006) / .006 + self.wert(self.p + self.n * .016) / .016), 0, 1)

    def wert(self, p):
        return np.asarray(self.feld([p[:, 0], p[:, 1], p[:, 2]]))

    def steigung(self, p, e=.0006):
        n = np.stack([self.wert(p + np.eye(3)[i] * e) - self.wert(p - np.eye(3)[i] * e) for i in range(3)], 1)
        return n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9)


def lin(hexwert):
    return np.array(farbe(hexwert)[:3], np.float32)


def netz(name, p, flaechen, col, maske=None, formen=None, mat='Film', drehen=False):
    """Netz mit geteilten Punkten. col: Farbe je Punkt, maske: zwei Werte je Punkt für den Shader, formen: Name -> Verschiebung"""
    me = bpy.data.meshes.new(name)
    me.from_pydata([tuple(map(float, q)) for q in p], [], [list(map(int, q)) for q in flaechen])
    me.materials.append(material(mat))
    if drehen:
        bm = bmesh.new()
        bm.from_mesh(me)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(me)
        bm.free()
    me.polygons.foreach_set('use_smooth', [True] * len(me.polygons))
    col = np.broadcast_to(np.asarray(col, np.float32), (len(p), 3))
    ca = me.color_attributes.new('Farbe', 'FLOAT_COLOR', 'POINT')
    ca.data.foreach_set('color', np.concatenate([np.clip(col, 0, 1), np.ones((len(p), 1), np.float32)], 1).ravel())
    if maske is not None:
        uv = me.uv_layers.new(name='Maske')
        ecken = np.zeros(len(me.loops), np.int64)
        me.loops.foreach_get('vertex_index', ecken)
        m = np.asarray(maske, np.float32)[ecken]
        m[:, 1] = 1 - m[:, 1]  # glTF zählt von oben
        uv.data.foreach_set('uv', m.ravel())
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    if formen:
        ob.shape_key_add(name='Basis')
        for n, d in formen.items():
            k = ob.shape_key_add(name=n)
            k.data.foreach_set('co', (np.asarray(p) + d).astype(np.float32).ravel())
    ZAEHLER[name] = sum(len(q) - 2 for q in flaechen)
    return ob


class Sammler:
    """Sammelt Rohre, Perlen und Flächenraster zu einem Netz"""

    def __init__(self):
        self.p, self.f, self.c, self.m = [], [], [], []

    def dazu(self, p, f, c, m=None):
        n = sum(len(q) for q in self.p)
        p = np.asarray(p, np.float32).reshape(-1, 3)
        self.p.append(p)
        self.f += [[i + n for i in q] for q in f]
        self.c.append(np.broadcast_to(np.asarray(c, np.float32), (len(p), 3)))
        self.m.append(np.zeros((len(p), 2)) if m is None else np.asarray(m))
        return self

    def rohr(self, punkte, radien, c, n=6, platt=1.0, quer=None, spitz=False):
        punkte = np.asarray(punkte, float)
        k = len(punkte)
        d = np.gradient(punkte, axis=0)
        d /= np.linalg.norm(d, axis=1, keepdims=True)
        u = np.cross(d[0], (0, 0, 1) if abs(d[0][2]) < .9 else (1, 0, 0)) if quer is None else np.asarray(quer, float)
        p = []
        for i in range(k):
            u = u - d[i] * (u @ d[i])
            u /= np.linalg.norm(u)
            v = np.cross(d[i], u)
            w = np.arange(n) * math.tau / n
            p.append(punkte[i] + radien[i] * (np.outer(np.cos(w), u) + np.outer(np.sin(w), v) * platt))
        f = [[i * n + j, i * n + (j + 1) % n, (i + 1) * n + (j + 1) % n, (i + 1) * n + j] for i in range(k - 1) for j in range(n)]
        f += [list(range(n))[::-1], [(k - 1) * n + j for j in range(n)]]
        c = np.asarray(c, np.float32)
        return self.dazu(np.concatenate(p), f, np.repeat(c, n, 0) if c.ndim == 2 else c)

    def raster(self, fn, nu, nv, c, zu=False):
        """fn(u, v) -> (n, 3) für u, v in 0 bis 1. c: Farbe oder Funktion von u, v. zu: in u geschlossen"""
        u, v = np.meshgrid(np.linspace(0, 1, nu + (0 if not zu else 1))[:nu], np.linspace(0, 1, nv), indexing='ij')
        u, v = u.ravel(), v.ravel()
        a = nu if zu else nu - 1
        f = [[i * nv + j, ((i + 1) % nu) * nv + j, ((i + 1) % nu) * nv + j + 1, i * nv + j + 1] for i in range(a) for j in range(nv - 1)]
        return self.dazu(fn(u, v), f, c(u, v) if callable(c) else c)

    def perle(self, m, r, c, seg=8, ringe=5, R=None):
        r = np.broadcast_to(np.asarray(r, float), 3)
        m = np.asarray(m, float)

        def fn(u, v):
            t = v * math.pi
            q = np.stack([np.sin(t) * np.cos(u * math.tau), np.sin(t) * np.sin(u * math.tau), np.cos(t)], 1) * r
            return m + (q if R is None else q @ np.asarray(R).T)
        return self.raster(fn, seg, ringe + 1, c, True)

    def netz(self, name, mat='Film', formen=None, masken=False):
        p = np.concatenate(self.p)
        return netz(name, p, self.f, np.concatenate(self.c), np.concatenate(self.m) if masken or formen else None, formen(p) if formen else None, mat, True)


def fertig(datei):
    exportieren(os.path.join(ZIEL, datei + '.glb'))
    print('FILM', datei, sum(ZAEHLER.values()), 'Dreiecke:', ' '.join('%s %d' % q for q in ZAEHLER.items()))
    ZAEHLER.clear()
    leeren()


# ---------- Kopf ----------
AUGE = (.050, -.102, 1.752)
MUND_Z = 1.632


def mundlinie(x):
    """Mitte des Munds, die Winkel sitzen höher"""
    return MUND_Z + 2.6 * x * x


def kopffeld(P):
    x, y, z = P
    ax = np.abs(x)
    H = np.array([1.52, 1.575, 1.60, 1.64, 1.68, 1.72, 1.76, 1.80, 1.84, 1.875, 1.90])
    breit = np.interp(z, H, [.050, .070, .086, .098, .105, .110, .111, .109, .101, .078, .04])
    tief = np.interp(z, H, [.050, .068, .088, .100, .106, .109, .111, .110, .104, .083, .04])
    mitte = np.interp(z, H, [-.004, -.014, -.013, -.006, 0, .002, .004, .006, .009, .012, .012])
    k = ((ax / breit) ** 2.9 + (np.abs(y - mitte) / tief) ** 2.9 + 1e-9) ** (1 / 2.9)
    f = (k - 1) * np.minimum(breit, tief) * .92
    f = np.maximum(f, 1.558 - z)
    f = np.maximum(f, z - 1.893)
    # Kiefer und Kinn, unten gerade abgeschnitten, mit Kerbe
    f = dazu(f, ellipsoid([ax, y, z], (.066, -.045, 1.608), (.030, .045, .026)), .022)
    f = dazu(f, ellipsoid(P, (0, -.092, 1.588), (.044, .026, .021)), .016)
    f = weg(f, stab(P, (0, -.122, 1.602), (.0005, -.120, 1.578), .0022), .007)
    # Brauenwulst, Schläfen, Wangenknochen, hohle Wangen
    f = dazu(f, stab([ax, y, z], (.018, -.106, 1.795), (.082, -.088, 1.797), .013, .010), .016)
    f = dazu(f, ellipsoid([ax, y, z], (.079, -.076, 1.703), (.026, .026, .017)), .022)
    f = weg(f, ellipsoid([ax, y, z], (.098, -.088, 1.655), (.018, .030, .026)), .022)
    # Augenhöhlen und Tränensäcke in zwei Lagen
    f = weg(f, ellipsoid([ax, y, z], (.050, -.118, 1.752), (.037, .034, .033)), .012)
    for t, r, dy in ((1.7135, .0072, -.1165), (1.7015, .0058, -.1140)):
        bogen = [(.022, dy + .004, t + .012), (.036, dy - .003, t + .002), (.052, dy - .003, t), (.068, dy + .004, t + .005), (.080, dy + .016, t + .016)]
        f = dazu(f, zug([ax, y, z], bogen, [r * .6, r, r * 1.1, r, r * .5]), .005)
    # Nase: gerader Rücken mit Höcker, Kuppe, Flügel, Löcher
    f = dazu(f, stab(P, (0, -.110, 1.782), (.001, -.128, 1.735), .0105, .0125), .012)
    f = dazu(f, stab(P, (.001, -.128, 1.735), (.0015, -.146, 1.694), .0125, .0165), .006)
    f = dazu(f, ellipsoid(P, (.0015, -.150, 1.690), (.0175, .0165, .0150)), .005)
    f = dazu(f, ellipsoid([np.abs(x - .001), y, z], (.0205, -.128, 1.6835), (.0110, .0175, .0110)), .0095)
    f = weg(f, ellipsoid([np.abs(x - .001), y, z], (.0095, -.139, 1.6715), (.0056, .0100, .0062)), .003)
    f = weg(f, zug([np.abs(x - .001), y, z], [(.0175, -.148, 1.699), (.0225, -.140, 1.697), (.0270, -.126, 1.690)], [.0010, .0014, .0010]), .004)
    # Mundpartie und Nasenlippenfalten
    f = dazu(f, ellipsoid(P, (0, -.090, 1.634), (.056, .031, .032)), .014)
    f = weg(f, zug([ax, y, z], [(.027, -.128, 1.692), (.042, -.123, 1.676), (.054, -.113, 1.654), (.060, -.102, 1.632)], [.0014, .0024, .0024, .0010]), .008)
    f = dazu(f, ellipsoid([ax, y, z], (.058, -.098, 1.670), (.014, .016, .018)), .012)
    # Lippen und Höhle
    zm = mundlinie(x)
    ob = [(0, -.1245, MUND_Z + .0165), (.012, -.1255, MUND_Z + .0185), (.028, -.1200, MUND_Z + .0165), (.049, -.1020, MUND_Z + .0085)]
    un = [(0, -.1230, MUND_Z - .0165), (.018, -.1210, MUND_Z - .0155), (.034, -.1140, MUND_Z - .0075), (.049, -.1020, MUND_Z + .0065)]
    f = dazu(f, zug([ax, y, z], ob, [.0046, .0056, .0052, .0030]), .004)
    f = dazu(f, zug([ax, y, z], un, [.0072, .0070, .0058, .0030]), .004)
    hoch = .0128 * np.sqrt(np.clip(1 - (x / .049) ** 2, 0, 1)) + .0004
    hoehle = np.maximum(np.maximum(np.abs(z - zm) - hoch, ax - .0475), y + .066)
    f = weg(f, hoehle, .0025)
    f = weg(f, stab(P, (0, -.128, 1.664), (0, -.1275, 1.656), .0022), .005)
    # Ohren mit Leiste und Muschel
    q = [ax, y, z]
    R = np.array(Matrix.Rotation(math.radians(24), 3, 'Z') @ Matrix.Rotation(math.radians(-8), 3, 'X'))
    ohr = ellipsoid(q, (.119, .016, 1.727), (.0095, .027, .039), R)
    ohr = weg(ohr, ellipsoid(q, (.127, .012, 1.731), (.0085, .0175, .027), R), .004)
    ohr = dazu(ohr, ellipsoid(q, (.117, .004, 1.693), (.0075, .011, .011)), .008)
    ohr = dazu(ohr, stab(q, (.123, .000, 1.716), (.125, .016, 1.748), .0032, .0026), .004)
    f = dazu(f, ohr, .006)
    # Falten: Stirn, Zornesfalten, Krähenfüße, Kinn, dazu unruhige Haut
    vorn = stufe(-.060, -.085, y)
    for i, (h, t) in enumerate(((1.812, .0016), (1.8225, .0019), (1.833, .0017), (1.8425, .0012))):
        zi = h + .0022 * np.sin(x * 55 + i * 1.7) + .10 * x * x * (1 if i % 2 else -1)
        f = f + t * glocke(z - zi, .0021) * vorn * stufe(.085, .060, ax)
    f = f + .0017 * glocke(ax - .0085 - .10 * (z - 1.79), .0017) * vorn * stufe(1.775, 1.787, z) * stufe(1.812, 1.800, z)
    f = f + .0014 * glocke(z - 1.7765 + .10 * ax, .0016) * vorn * stufe(.013, .006, ax)
    for w in (-.45, -.08, .30):
        d = (z - 1.750) - w * (ax - .084)
        f = f + .0011 * glocke(d, .0013) * stufe(.086, .092, ax) * stufe(.107, .098, ax) * stufe(-.030, -.055, y)
    f = f + .0010 * glocke(z - 1.6075 + .5 * x * x * 4, .0020) * vorn * stufe(.034, .020, ax)
    return f + .00035 * rauschen(P, 260, 3) + .0008 * rauschen(P, 70, 4)


def kiefer(p):
    """Anteil, mit dem ein Punkt dem Unterkiefer folgt"""
    x, y, z = p.T
    ax = np.abs(x)
    naht = .0012 + .030 * stufe(.040, .085, ax) + .02 * stufe(-.075, -.02, y)
    unten = stufe(naht, -naht, z - mundlinie(np.clip(x, -.05, .05)) - .004 * stufe(.03, .05, ax))
    return unten * stufe(.030, -.050, y)


def kopfformen(p):
    x, y, z = p.T
    ax = np.abs(x)
    s = np.sign(x)
    k = kiefer(p)
    vorn = stufe(-.02, -.07, y)
    auf = np.stack([-x * .10 * k, .010 * k, -.036 * k], 1)
    auf[:, 2] += .0045 * glocke(ax, .035) * glocke(z - 1.650, .010) * vorn
    winkel = glocke(np.hypot(ax - .050, z - 1.640), .021) * vorn
    wange = glocke(np.hypot(ax - .066, z - 1.690), .024) * vorn
    froh = np.stack([s * .0085 * winkel + s * .003 * wange, .002 * winkel - .005 * wange, .0125 * winkel + .0075 * wange], 1)
    lang = np.stack([-s * .008 * winkel, 0 * x, -.0115 * winkel - .004 * wange], 1)
    stirn = glocke(z - 1.808, .020) * vorn * stufe(.095, .075, ax)
    hoch = np.stack([0 * x, -.0015 * stirn, .0095 * stirn], 1)
    return {'mund_auf': auf, 'froh': froh, 'lang': lang, 'stirn_hoch': hoch}


def hautfarbe(o, fleck=1.0):
    P = list(o.p.T)
    c = lin(HAUT) * (1 + .05 * rauschen(P, 90, 8) + .035 * rauschen(P, 420, 9))[:, None]
    return misch(c, c * np.array([1.0, .80, .74]), np.clip(rauschen(P, 45, 5), 0, 1)[:, None] * .35 * fleck)


def schatten(c, ao, tief=.42):
    """Eingebackener Schatten mit einem Stich ins Lila"""
    return c * misch(np.array([tief, tief * .74, tief * .86]), np.ones(3), stufe(.05, .95, ao)[:, None])


def kopf():
    leeren()
    o = Form(kopffeld, (-.142, -.175, 1.545), (.142, .135, 1.90), .0017, 26000)
    x, y, z = o.p.T
    ax = np.abs(x)
    vorn = stufe(-.03, -.08, y)
    c = hautfarbe(o)
    # Bartschatten, rote Wangen und Ohren, Lippen, Mundhöhle
    bart = stufe(1.690, 1.655, z - .25 * np.clip(ax - .05, 0, 1)) * stufe(.03, -.04, y) * (1 - .6 * glocke(np.hypot(ax, z - 1.632), .030))
    c = misch(c, c * np.array([.70, .72, .80]), (bart * .85)[:, None])
    c = misch(c, lin('#cf6f5c'), (.60 * glocke(np.hypot(ax - .074, z - 1.690), .024) * vorn + .5 * stufe(.114, .124, ax))[:, None])
    rand = np.abs(np.hypot(x / .053, (z - mundlinie(x)) / .0195))
    lippe = stufe(1.34, 1.12, rand) * stufe(-.085, -.100, y)
    c = misch(c, lin('#b8574c'), (lippe * .85)[:, None])
    drin = stufe(.0012, -.0015, np.abs(z - mundlinie(x)) - .0128 * np.sqrt(np.clip(1 - (x / .049) ** 2, 0, 1))) * stufe(-.128, -.113, y) * (ax < .049)
    c = schatten(c, o.ao)
    c = misch(c, misch(lin('#4a1016'), lin('#120408'), stufe(-.110, -.080, y)[:, None]), drin[:, None])
    loch = stufe(.0075, .0045, np.hypot(np.abs(x - .001) - .0095, y + .139)) * stufe(1.680, 1.674, z)
    c = misch(c, lin('#3a1014'), loch[:, None])
    # Masken für den Shader: Augenring, Nase
    ring = glocke(np.hypot((ax - .050) / 1.25, (z - 1.738) / 1.0), .034) ** .8 * vorn * stufe(1.692, 1.706, z + .1 * (ax - .05)) * stufe(1.800, 1.785, z)
    nase = glocke(np.hypot(x, z - 1.690), .030) * stufe(-.118, -.136, y)
    netz('kopf', o.p, o.f, c, np.stack([np.clip(ring * 1.15, 0, 1), np.clip(nase * 1.1, 0, 1)], 1), kopfformen(o.p))

    # Stoppeln in drei Lagen, die sich je Stufe addieren
    z_ = np.random.default_rng(3)
    dicht = stufe(1.674, 1.650, z - .35 * np.clip(ax - .05, 0, 1)) * stufe(.015, -.030, y) * (rand > 1.36) * (o.ao > .35) * (drin < .1) * (z > 1.563)
    a, b, d = (o.p[o.f[:, i]] for i in range(3))
    gross = np.linalg.norm(np.cross(b - a, d - a), axis=1) * dicht[o.f].min(1)
    for lage, zahl in enumerate((760, 800, 800)):
        s = Sammler()
        for i in z_.choice(len(gross), zahl, p=gross / gross.sum()):
            w = z_.dirichlet((1, 1, 1))
            q = w @ o.p[o.f[i]]
            n = o.n[o.f[i][0]]
            r = n + np.array([z_.normal() * .35, 0, -.9 + z_.normal() * .3])
            r /= np.linalg.norm(r)
            s.rohr([q - n * .0008, q + r * z_.uniform(.0022, .0045)], [z_.uniform(.00055, .00085), .00022], lin('#3a261c') * z_.uniform(.7, 1.5), 3)
        s.netz('stoppeln_%d' % (lage + 1), formen=kopfformen)

    # Schweißperlen, drei Lagen
    platz = np.flatnonzero((stufe(1.80, 1.812, z) + (stufe(.066, .078, ax) * (z > 1.67)) + .5 * glocke(np.hypot(ax, z - 1.664), .012) > .4) * (y < -.055) * (z < 1.855) * (ax < .108) * (o.ao > .55))
    for lage, zahl in enumerate((16, 12, 16)):
        s = Sammler()
        for i in z_.choice(platz, zahl, replace=False):
            r = z_.uniform(.0011, .0026)
            s.perle(o.p[i] + o.n[i] * r * .25, (r, r, r * z_.uniform(1.1, 1.9)), lin('#e6f2f6'), 10, 6)
        s.netz('schweiss_%d' % (lage + 1), 'Tropfen', kopfformen)
    s = Sammler()
    s.raster(lambda u, v: np.stack([.0021 * np.sin(v * math.pi) ** (1 + v) * np.cos(u * math.tau), .0017 * np.sin(v * math.pi) ** (1 + v) * np.sin(u * math.tau), .0070 * (v - .35)], 1), 12, 10, lin('#e6f2f6'), True)
    s.netz('tropfen', 'Tropfen')

    # Pulver unter der Nase
    s = Sammler()
    for i in range(70):
        q = np.array([.001 + z_.normal() * .0085, 0, 1.6655 + z_.normal() * .0035])
        j = np.argmin(np.hypot(x - q[0], z - q[2]) + (y > -.10))
        s.perle(o.p[j] + o.n[j] * .0004, z_.uniform(.0005, .0015, 3), lin('#ffffff') * z_.uniform(.85, 1), 5, 3)
    s.netz('pulver', formen=kopfformen)

    augen(z_)
    zaehne()
    haare()
    joint()
    fertig('film_messer_kopf')


def augen(z_):
    """Ein Auge um den Ursprung mit Radius 1, Blick nach -Y. Iris, Pupille und Adern malt der Shader."""
    s = Sammler()

    def kugel(u, v):
        t = math.pi * (v ** 1.35)
        return np.stack([np.sin(t) * np.cos(u * math.tau), -np.cos(t) * (1 + .06 * glocke(t, .42)), np.sin(t) * np.sin(u * math.tau)], 1)
    s.raster(kugel, 48, 30, (1, 1, 1), True)
    s.netz('auge', 'Auge')
    # Lider: Schalen, die sich um die Querachse drehen. Bei 0 Grad liegt die Kante auf Höhe der Pupille.
    for name, v0, weite in (('lid_oben', 1, 112), ('lid_unten', -1, 80)):
        s = Sammler()

        def schale(u, v, innen=0.0):
            a = (u - .5) * math.radians(172)
            b = np.radians(v * weite) * v0
            wulst = .035 * glocke(v - .02, .035) + .028 * np.sin(v * 38) * glocke(v - .30, .16)
            r = 1.085 + wulst - innen
            return np.stack([np.sin(a) * r, -np.cos(a) * np.cos(b) * r, np.cos(a) * np.sin(b) * r], 1)

        def ton(u, v):
            c = misch(lin(HAUT)[None], lin('#c98a72')[None], (.5 + .5 * np.sin(v * 38 + 1))[:, None])
            return misch(c, lin('#a8483f')[None], glocke(v, .035)[:, None])
        s.raster(schale, 34, 26, ton)
        s.raster(lambda u, v: misch(schale(u, v * 0), schale(u, v * 0, .075), v[:, None]), 34, 3, lin('#c26a60'))
        # Wimpern
        for i in range(26 if v0 > 0 else 18):
            u = .08 + .84 * (i + z_.uniform(-.3, .3)) / (25 if v0 > 0 else 17)
            q = schale(np.array([u]), np.array([.0]))[0]
            r = np.array([(u - .5) * .9, -1, v0 * .25])
            l = z_.uniform(.20, .30) * (1 if v0 > 0 else .6)
            s.rohr([q * .985, q + r * l * .55, q + r * l + np.array([0, 0, v0 * l * .5])], [.020, .014, .004], lin('#2a1a14'), 4)
        s.netz(name)
    for name, v in (('braue_l', 1), ('braue_r', -1)):
        s = Sammler()

        def kern(u, w):
            """Ort auf der Braue: u von innen nach außen, w über die Höhe"""
            return np.array([v * (.017 + .068 * u), -.1205 + .020 * u * u, 1.795 + .010 * math.sin(u * 2.4) + (w - .5) * (.019 - .010 * u)])
        s.rohr([kern(t, .5) + (0, .003, 0) for t in np.linspace(.02, .98, 9)], [.0050, .0075, .0083, .0085, .0082, .0074, .0062, .0046, .0022], lin(HAAR) * .8, 8, 1.0)
        for i in range(120):
            u, w = z_.uniform(0, .97), z_.uniform(0, 1)
            q = kern(u, w)
            r = np.array([v * (.35 + .8 * u), -.35 - .2 * z_.random(), .95 - 1.1 * u + (w - .5) * -1.2]) + z_.normal(size=3) * .14
            r /= np.linalg.norm(r)
            l = z_.uniform(.008, .015)
            s.rohr([q, q + r * l * .6 - (0, .001, 0), q + r * l + (v * .001, .0005, -.001)], [.0013, .0011, .0002], lin(HAAR) * z_.uniform(.6, 1.7), 4)
        s.netz(name)


def zahnbogen(x):
    return -.1135 + 9.5 * x * x


def zaehne():
    """Obere und untere Reihe, jeder Zahn ein eigenes Netz, dazu Zahnfleisch und Zunge"""
    z_ = np.random.default_rng(12)
    for reihe, oben, breiten in (('o', 1, (.0098, .0085, .0088, .0082)), ('u', -1, (.0070, .0072, .0082, .0080))):
        orte = []
        rand = .0004
        for w in breiten:
            orte.append((rand + w / 2, w))
            rand += w + .0004
        stellen = sorted([(-a, w) for a, w in orte] + orte)
        saum = MUND_Z + oben * .0135
        for i, (x, w) in enumerate(stellen):
            y = zahnbogen(x)
            l = (.0135 if oben > 0 else .0110) * z_.uniform(.90, 1.06) * (1.06 if abs(x) < .006 else 1)
            dreh, kipp = math.atan(19 * x), z_.normal() * .05
            s = Sammler()

            def zahn(u, v):
                a = u * math.tau
                k = (np.abs(np.cos(a)) ** 3 + np.abs(np.sin(a)) ** 3 + 1e-9) ** (-1 / 3)
                breit = np.interp(v, [0, .25, .7, .93, 1], [.72, .92, 1, .93, .0]) * w * .49
                dick = np.interp(v, [0, .3, .75, .95, 1], [.85, 1, .72, .40, .0]) * .0040
                p = np.stack([np.cos(a) * k * breit, np.sin(a) * k * dick - .0006 * np.sin(v * 3), -oben * (v * l - .0025)], 1)
                p[:, 0] += p[:, 2] * kipp
                c, t = math.cos(dreh), math.sin(dreh)
                return np.stack([x + p[:, 0] * c - p[:, 1] * t, y + p[:, 0] * t + p[:, 1] * c, saum + p[:, 2] + 1.2 * x * x], 1)
            gelb = z_.uniform(.2, .8)

            def schmelz(u, v):
                c = misch(lin('#c9a45e'), lin('#f4ecd2'), stufe(0, .55 + .3 * gelb, v)[:, None])
                return misch(c, lin('#8a6234'), (.55 * stufe(.10, 0, v) + .35 * gelb * glocke(np.sin(u * math.tau * 2 + 1), .3) * (v < .4))[:, None])
            s.raster(zahn, 16, 11, schmelz, True)
            s.netz('zahn_%s%d' % (reihe, i), 'Schmelz')
        s = Sammler()

        def fleisch(u, v):
            x = (u - .5) * .080
            a = v * math.tau
            huegel = .0016 * np.abs(np.sin(x / .0092 * math.pi))
            return np.stack([x, zahnbogen(x) + .0015 + np.cos(a) * .0058, saum + 1.2 * x * x + oben * (.0045 + np.sin(a) * oben * .0060 + huegel * (np.sin(a) * oben < 0))], 1)
        s.raster(fleisch, 60, 13, lambda u, v: misch(lin('#a83c44'), lin('#c8606a'), (.5 + .5 * np.sin(u * 60))[:, None]))
        s.netz('zahnfleisch_' + reihe, 'Schmelz')
    s = Sammler()

    def zunge(u, v):
        a, t = u * math.tau, v
        breit = .024 * np.sin(np.clip(t * 1.08, 0, 1) * math.pi * .5 + .0) ** .6 * np.interp(t, [0, .5, .85, 1], [1, 1, .72, .0])
        dick = .0068 * np.interp(t, [0, .6, .9, 1], [1, .95, .7, .0])
        rille = .0030 * glocke(np.cos(a), .25) * (np.sin(a) > 0) * stufe(1, .5, t)
        return np.stack([np.cos(a) * breit, -.070 - .036 * t, 1.6135 + np.sin(a) * dick - rille + .003 * np.sin(t * 5) + .0004 * np.sin(a * 23) * np.sin(t * 60)], 1)
    s.raster(zunge, 40, 26, lambda u, v: misch(lin('#c04a56'), lin('#dc8a88'), stufe(-.2, 1, np.sin(u * math.tau))[:, None] * .7), True)
    s.netz('zunge', 'Schmelz')


def haare():
    """Kappe mit Strähnen und je Stufe ein eigener wilder Schopf aus geteilten Büscheln"""
    s = Sammler()

    def kappe(u, v):
        a = u * math.tau
        t = v * 1.62
        q = np.stack([np.sin(t) * np.cos(a) * .1175, .012 + np.sin(t) * np.sin(a) * .1195, 1.795 + np.cos(t) * .112], 1)
        vorn = np.clip(-np.sin(a), 0, 1)
        # Haaransatz vorn höher, an den Schläfen Koteletten
        grenze = 1.838 * vorn ** .6 + 1.735 * (1 - vorn ** .6) - .035 * glocke(np.abs(np.cos(a)) - 1, .06) + .006 * np.sin(a * 17)
        q[:, 2] = np.maximum(q[:, 2], grenze)
        r = 1 + .020 * np.sin(a * 46 + 3 * np.sin(v * 5)) * np.sin(v * 3)
        q[:, 0] *= r
        q[:, 1] = .012 + (q[:, 1] - .012) * r
        return q
    s.raster(kappe, 110, 24, lambda u, v: lin(HAAR) * (.72 + .30 * np.sin(u * math.tau * 46) + .25 * np.sin(u * 91))[:, None], True)
    s.netz('haarkappe', 'Haar')
    for nr, (zahl, wild) in enumerate(((30, .25), (32, .5), (36, .8), (40, 1.0))):
        z_ = np.random.default_rng((2, 3, 5, 6)[nr])
        s = Sammler()
        for i in range(zahl + 26):
            # Zuerst zwei Reihen am Haaransatz rundum, dann der Schopf bis zum Wirbel
            if i < 26:
                w, h = i * math.tau / 26 + .12, .16 + .10 * (i % 2)
            else:
                w, h = i * 2.39996, ((i - 26 + .5) / zahl) ** .5
                h = .98 - .72 * h
            m = np.array([math.cos(w) * .108 * math.cos(h * 1.45), .012 + math.sin(w) * .110 * math.cos(h * 1.45), 1.800 + .098 * math.sin(h * 1.45)])
            if i < 26 and math.sin(w) < -.2:
                m[2] += .030
                m[1] += .006
            nach = np.array([math.cos(w) * math.cos(h * 1.45), math.sin(w) * math.cos(h * 1.45), math.sin(h * 1.45)])
            r = nach * (.55 + .25 * wild) + np.array([.18, -.12 + .35 * h, .70]) + z_.normal(size=3) * .32 * wild
            r /= np.linalg.norm(r)
            lang = z_.uniform(.055, .085) * (.85 + .30 * wild) * (.8 if i < 26 else 1)
            fall = np.array([.30 + z_.normal() * .3, -.35 + z_.normal() * .35, -.30 * z_.random()]) * (.35 + .65 * wild)
            for j in range(11):
                quer = z_.normal(size=3)
                quer -= r * (quer @ r)
                quer /= np.linalg.norm(quer)
                a = m + quer * z_.uniform(.006, .017) * (j > 0) - nach * .014
                l = lang * z_.uniform(.55, 1.30) if j else lang * .8
                ende = r + quer * .20 * (j > 0)
                t = np.linspace(0, 1, 7)[:, None]
                bahn = a + ende * l * t + fall * l * t ** 2 * z_.uniform(.7, 1.7) + np.array([0, 0, -.30]) * l * t ** 3 + quer * .006 * np.sin(t * 6 + j)
                bahn += (m - nach * .014 - a) * t ** 2 * .35
                dick = (.0170 if j == 0 else z_.uniform(.0030, .0062)) * np.array([.95, 1, .98, .86, .64, .38, .03])
                hell = z_.uniform(.60, 1.50)
                s.rohr(bahn, dick, lin(HAAR)[None] * (hell * np.linspace(.50, 1.10, 7))[:, None], 6 if j == 0 else 4, .62)
        s.netz('haare_%d' % (nr + 1), 'Haar')


def joint():
    """Klebt an der Unterlippe, Ursprung am Mundstück, nach -Y"""
    s = Sammler()

    def papier(u, v):
        a = u * math.tau
        r = np.interp(v, [0, .1, .9, 1], [.0034, .0040, .0074, .0066]) * (1 + .05 * np.sin(a * 3 + v * 30) + .035 * np.sin(v * 70 + a))
        return np.stack([np.cos(a) * r, -v * .078, np.sin(a) * r + .002 * np.sin(v * 5)], 1)
    s.raster(papier, 18, 30, lambda u, v: misch(misch(lin('#c9a878')[None], lin('#f1ebdc')[None], stufe(.10, .20, v)[:, None]), lin('#4a3a30')[None], stufe(.93, 1, v + .03 * np.sin(u * 30))[:, None]), True)
    z_ = np.random.default_rng(4)
    for i in range(26):
        s.perle((z_.normal() * .0026, -.080 - z_.random() * .004, z_.normal() * .0026 - .002), z_.uniform(.0012, .0026, 3), lin('#8a8480') * z_.uniform(.5, 1.2), 6, 4)
    s.netz('joint')
    s = Sammler()
    for i in range(16):
        s.perle((z_.normal() * .0024, -.0785 - z_.random() * .003, z_.normal() * .0024 - .002), z_.uniform(.0014, .0024, 3), lin('#ff6a1c'), 6, 4)
    s.netz('glut', 'Leuchten')


# ---------- Hände ----------
WURZEL = [(-.034, .086, .001), (-.0115, .091, .003), (.0115, .088, .002), (.033, .080, -.001)]
GLIED = [(.043, .027, .022), (.047, .031, .023), (.044, .028, .022), (.034, .021, .019)]
DICK = [.0122, .0127, .0119, .0103]
GRIFFMITTE = (.079, -.0375)  # Achse des Messergriffs in der Faust, entlang x


def kette(i, winkel, seit=0.0):
    p = [np.array(WURZEL[i])]
    a = 0
    for l, w in zip(GLIED[i], winkel):
        a += math.radians(w)
        p.append(p[-1] + l * np.array([math.sin(seit) * math.cos(a), math.cos(seit) * math.cos(a), -math.sin(a)]))
    return p


def um_griff(i, abstand):
    """Fingerglieder rund um den Griff: jedes Gelenk sitzt auf einem Kreis"""
    p = [np.array(WURZEL[i])]
    m = np.array(GRIFFMITTE)
    for j, l in enumerate(GLIED[i]):
        q = p[-1][1:] - m
        d, r = np.linalg.norm(q), abstand + (.0025, .0005, 0)[j]
        t = np.clip((d * d + r * r - l * l) / (2 * d * r), -1, 1)
        w = math.atan2(q[1], q[0]) - math.acos(t)
        p.append(np.array([p[-1][0] + (-.0010 * j), m[0] + math.cos(w) * r, m[1] + math.sin(w) * r]))
    return p


HAENDE = {
    'griff': ([um_griff(i, .0140 + DICK[i] * .93) for i in range(4)],
              [(-.027, .030, -.009), (-.047, .052, -.026), (-.058, .066, -.0595), (-.0545, .0905, -.0640)]),
    'halten': ([[np.array(q) for q in ((-.034, .086, .001), (-.033, .125, -.013), (-.027, .141, -.035), (-.021, .141, -.056))],
                [np.array(q) for q in ((-.0115, .091, .003), (-.010, .133, -.010), (-.007, .152, -.035), (-.007, .151, -.058))],
                kette(2, (38, 40, 26)), kette(3, (50, 48, 30), .08)],
               [(-.027, .030, -.009), (-.047, .060, -.030), (-.041, .096, -.054), (-.0245, .117, -.0665)]),
    'zeigen': ([[np.array(q) for q in ((-.034, .086, .001), (-.033, .125, -.011), (-.027, .145, -.031), (-.021, .145, -.053))],
                [np.array(q) for q in ((-.0115, .091, .003), (-.010, .133, -.008), (-.007, .154, -.031), (-.007, .154, -.054))],
                kette(2, (38, 40, 26)), kette(3, (50, 48, 30), .08)],
               [(-.027, .030, -.009), (-.046, .056, -.036), (-.036, .087, -.068), (-.014, .1065, -.0735)]),
    'offen': ([kette(0, (10, 16, 10), -.10), kette(1, (12, 18, 12), -.02), kette(2, (15, 20, 14), .06), kette(3, (20, 24, 16), .16)],
              [(-.027, .030, -.009), (-.050, .058, -.022), (-.060, .092, -.032), (-.060, .117, -.038)]),
}


def handfeld(finger, daumen):
    def feld(P):
        x, y, z = P
        f = zug(P, [(-.001, -.045, 0), (-.001, -.005, 0), (-.001, .012, 0)], [.024, .0245, .024])
        f = np.maximum(f, np.abs(z) - .0215)
        handteller = np.maximum(ellipsoid(P, (-.001, .055, -.001), (.049, .062, .0185)), y - .100)
        f = dazu(f, handteller, .018)
        f = dazu(f, ellipsoid(P, (-.024, .036, -.013), (.019, .031, .0155)), .012)
        f = dazu(f, ellipsoid(P, (.027, .040, -.010), (.015, .035, .014)), .012)
        for i, p in enumerate(finger):
            r = DICK[i]
            # Mittelhandknochen und Sehne auf dem Handrücken
            f = dazu(f, stab(P, (WURZEL[i][0] * .55, .022, .0085), WURZEL[i], .0085, r * .95), .010)
            f = dazu(f, stab(P, (WURZEL[i][0] * .45, .028, .0165), (WURZEL[i][0], .076, .0125), .0016, .0022), .006)
            g = zug(P, p, [r * 1.02, r * 1.0, r * .93, r * .80])
            # Gelenke dicker, Glieder leicht tailliert
            for j, (q, k) in enumerate(zip(p, (.90, 1.08, .98))):
                g = dazu(g, ellipsoid(P, q, (r * k, r * k, r * k)), .005)
            f = dazu(f, ellipsoid(P, (p[0][0], p[0][1] - .002, p[0][2] + .0045), (r * .92, r * 1.0, r * .92)), .006)
            f = dazu(f, g, .0035 if i in (0, 3) else .0030)
        d = [.0165, .0150, .0132, .0112]
        g = zug(P, daumen, d)
        g = dazu(g, ellipsoid(P, daumen[2], (.0140,) * 3), .005)
        f = dazu(f, g, .0060)
        # Querfalten auf den Gelenken, Adern, unruhige Haut
        for p, r in [(q, DICK[i]) for i, q in enumerate(finger)] + [(daumen, .0135)]:
            for j in (1, 2):
                a, b, c = (np.array(q) for q in (p[j - 1], p[j], p[j + 1]))
                t = (c - a) / np.linalg.norm(c - a)
                nah = np.sqrt(sum((P[k] - b[k]) ** 2 for k in range(3)))
                l = sum((P[k] - b[k]) * t[k] for k in range(3))
                f = f + .00075 * np.cos(l / .0034 * math.tau) * glocke(l, .0050) * stufe(r * 1.75, r * 1.2, nah)
        for bahn in ([(.010, .010, .0215), (.017, .034, .0195), (.008, .052, .0185), (.021, .070, .0160)], [(.010, .010, .0215), (-.004, .034, .0200), (-.014, .056, .0180), (-.022, .072, .0160)], [(.008, .052, .0185), (.000, .068, .0180)]):
            f = dazu(f, zug(P, bahn, [.0015] * len(bahn)), .0045)
        return f + .00030 * rauschen(P, 330, 6) + .0004 * rauschen(P, 110, 7)
    return feld


def hand(name):
    leeren()
    finger, daumen = HAENDE[name]
    daumen = [np.array(q, float) for q in daumen]
    o = Form(handfeld(finger, daumen), (-.085, -.052, -.110), (.062, .210, .045), .0012, 15000)
    P = list(o.p.T)
    c = hautfarbe(o)
    knoechel = np.zeros(len(o.p))
    for p in finger + [daumen]:
        for j in range(3):
            knoechel = np.maximum(knoechel, glocke(np.linalg.norm(o.p - p[j], axis=1), .015) * (.9 if j < 2 else .6))
        knoechel = np.maximum(knoechel, .55 * glocke(np.linalg.norm(o.p - p[3], axis=1), .013))
    c = misch(c, lin(ROT), (knoechel * .62)[:, None])
    c = misch(c, c * np.array([.80, .86, 1.0]), (.45 * glocke(o.p[:, 2] - .021, .004) * (o.p[:, 1] < .075))[:, None])
    netz('hand', o.p, o.f, schatten(c, o.ao, .36))
    # Nägel mit Nagelhaut, Halbmond und Dreckrand, wie im Spiel
    s = Sammler()
    z_ = np.random.default_rng(9)
    for i, p in enumerate(finger + [daumen]):
        r = (DICK + [.0132])[i]
        a, b, vor = np.array(p[2], float), np.array(p[3], float), np.array(p[1], float)
        d = (b - a) / np.linalg.norm(b - a)
        # Streckseite: weg vom Beugemittelpunkt
        auf = (a - vor) / np.linalg.norm(a - vor) - d
        if i == 4:
            auf = np.array({'griff': (-.75, .25, -.60), 'halten': (-.80, -.10, -.60), 'zeigen': (-.55, -.45, -.70)}.get(name, (-.45, .25, .85)))
        elif np.linalg.norm(auf) < .12:
            auf = np.array([0, 0, 1.0])
        auf = auf - d * (auf @ d)
        auf /= np.linalg.norm(auf)
        quer = np.cross(d, auf)
        m = b - d * r * .10
        # Bis an die Haut heran
        t = np.linspace(0, r * 2, 80)
        h = t[np.argmax(o.wert(m + auf * t[:, None]) > 0)]

        def nagel(u, v):
            x = (u - .5) * 2
            y = (v - .42) * 2
            rund = np.sqrt(np.clip(1 - np.clip(np.abs(y) - .55, 0, 1) ** 2 * 3.2, .02, 1))
            return m + np.outer(x * rund * r * .62, quer) + np.outer(y * r * .78, d) + np.outer(h + .0006 - (x * rund) ** 2 * r * .20 - np.clip(y, 0, 2) ** 2 * r * .10, auf)

        def lack(u, v):
            c = misch(lin('#e2a893')[None], lin('#f0d2c0')[None], stufe(.75, .82, v)[:, None])
            c = misch(c, lin('#f2dccb')[None], (glocke(np.hypot(u - .5, v), .20) * .8)[:, None])
            return misch(c, lin('#4a3428')[None], (stufe(.90, .97, v + .04 * np.sin(u * 19 + i)))[:, None])
        s.raster(nagel, 13, 15, lack)
    s.netz('naegel', 'Schmelz')
    # Haare auf dem Handrücken und den ersten Gliedern
    s = Sammler()
    for i in range(90):
        q = np.array([z_.uniform(-.034, .036), z_.uniform(-.035, .070), .05])
        t = np.linspace(0, .06, 120)
        h = t[np.argmax(o.wert(q - np.array([0, 0, 1]) * t[:, None]) < 0)]
        q[2] -= h
        r = np.array([.35 + z_.normal() * .3, 1, .38])
        l = z_.uniform(.006, .012)
        s.rohr([q - (0, 0, .0006), q + r * l * .5, q + r * l * (1, 1, .55)], [.00034, .00028, .00006], lin('#5a3a26'), 3)
    s.netz('handhaare', 'Haar')
    fertig('film_messer_hand_' + name)


# ---------- Rumpf, Arme, Hose, Krawatte ----------
RUMPF = ((.76, .176, .124, .122), (.86, .170, .122, .118), (.95, .160, .116, .112), (1.06, .152, .114, .106), (1.18, .162, .118, .108), (1.33, .186, .126, .116), (1.41, .186, .114, .112), (1.455, .168, .094, .100), (1.485, .125, .078, .086), (1.51, .088, .070, .078), (1.53, .078, .066, .074))


def falten(P):
    """Wurf des Hemds: Zug von den Achseln zum Bauch, Stauchung über dem Bund"""
    x, y, z = P
    ax = np.abs(x)
    f = 0
    for i, (x0, z0, x1, z1, t, b) in enumerate(((.17, 1.36, .02, 1.16, .0085, .011), (.175, 1.31, .05, 1.04, .0075, .010), (.165, 1.25, .08, .99, .0060, .010), (.15, 1.40, .05, 1.30, .0055, .009), (.175, 1.17, .02, 1.02, .0060, .011), (.12, 1.44, .04, 1.36, .0045, .008))):
        for v in (1, -1):
            a, e = np.array([v * x0, z0 + .012 * v]), np.array([v * x1 + .008 * i, z1 - .010 * v * i])
            d = e - a
            t0 = ((x - a[0]) * d[0] + (z - a[1]) * d[1]) / (d @ d)
            q = np.clip(t0, 0, 1)
            nah = np.hypot(x - a[0] - d[0] * q, z - a[1] - d[1] * q)
            f = f - t * (glocke(nah, b) - .55 * glocke(nah - b * 1.7, b * .8)) * np.sin(math.pi * np.clip(q * .92 + .08, 0, 1)) ** .7
    bund = stufe(1.10, .99, z) * stufe(.86, .93, z)
    f = f - .0050 * bund * np.sin(x * 88 + 3 * np.sin(z * 34)) - .0040 * bund * np.sin(z * 120 + x * 26 + 2 * np.sin(x * 40))
    return f - .0022 * np.abs(rauschen(P, 34, 23)) - .0014 * rauschen(P, 60, 21) - .0004 * rauschen(P, 150, 22)


def hemdfeld(P):
    x, y, z = P
    H = np.array([r[0] for r in RUMPF])
    breit, vorn, hinten = (np.interp(z, H, [r[i] for r in RUMPF]) for i in (1, 2, 3))
    tief = np.where(y < 0, vorn, hinten)
    k = ((np.abs(x) / breit) ** 2.4 + (np.abs(y) / tief) ** 2.4 + 1e-9) ** (1 / 2.4)
    f = (k - 1) * np.minimum(breit, tief)
    # Schultern, dort hängt der Ärmel
    f = dazu(f, stab([np.abs(x), y, z], (.08, 0, 1.462), (.178, 0, 1.430), .036, .052), .030)
    f = f + falten(P)
    # Saum: links hängt er heraus, rechts steckt er an der Tasche hoch
    saum = .872 + .040 * stufe(-.03, -.12, x) - .030 * stufe(.02, .12, x) + .012 * np.sin(x * 30)
    f = np.maximum(f, saum - z)
    f = np.maximum(f, z - 1.522)
    # Knopfleiste als erhabener Streifen
    f = f - .0024 * stufe(.0205, .0180, np.abs(x + .004 * np.sin(z * 14))) * (y < 0)
    # Halsausschnitt
    f = weg(f, ellipsoid(P, (0, -.112, 1.515), (.046, .060, .105)), .006)
    # Unten offen, damit man in den Stoff und nicht auf einen Deckel schaut
    return np.maximum(f, -np.maximum(f + .006, z - .93))


def hosenfeld(P):
    x, y, z = P
    ax = np.abs(x)
    f = ellipsoid(P, (0, .004, .885), (.158, .116, .16))
    for v in (1, -1):
        f = dazu(f, zug(P, [(v * .080, 0, .86), (v * .095, -.004, .68), (v * .102, 0, .50), (v * .104, .006, .30)], [.088, .080, .068, .064]), .022)
    # Tasche rechts, ausgebeult und offen
    beule = ellipsoid(P, (-.128, -.074, .842), (.062, .056, .098))
    f = dazu(f, beule, .020)
    f = f - .0045 * np.sin(z * 70 + ax * 38 + 2 * np.sin(x * 21)) * stufe(.62, .70, z) * stufe(.84, .76, z) * .6
    f = f - .0040 * glocke(np.abs(ax - .05 - .35 * (.86 - z)), .012) * stufe(.72, .80, z) * (y < 0)
    f = f - .0014 * rauschen(P, 70, 31) - .0007 * rauschen(P, 170, 32)
    f = weg(f, ellipsoid(P, (-.130, -.078, .872), (.050, .041, .108)), .004)
    # Hosenschlitz und Naht
    f = f + .0018 * glocke(x - .012 - .3 * np.clip(.84 - z, 0, 1) ** 2, .0016) * (y < 0) * (z > .78)
    f = np.maximum(f, z - .958)
    return np.maximum(f, .42 - z)


def halsfeld(P):
    x, y, z = P
    ax = np.abs(x)
    f = zug(P, [(0, .012, 1.40), (0, .010, 1.50), (0, .004, 1.60)], [.064, .057, .058])
    f = dazu(f, ellipsoid(P, (0, -.012, 1.415), (.135, .088, .075)), .025)
    # Kopfnicker, Kehlkopf, Schlüsselbeine
    f = dazu(f, stab([ax, y, z], (.012, -.064, 1.452), (.050, -.012, 1.575), .0075, .0095), .008)
    f = dazu(f, ellipsoid(P, (0, -.052, 1.528), (.0095, .012, .014)), .008)
    f = dazu(f, stab([ax, y, z], (.014, -.088, 1.448), (.090, -.070, 1.462), .0065, .0055), .008)
    f = weg(f, ellipsoid(P, (0, -.080, 1.462), (.011, .012, .013)), .006)
    for h in (1.490, 1.508, 1.546):
        f = f + .0012 * glocke(z - h - 6 * x * x, .0016) * stufe(-.01, -.03, y)
    return f + .0004 * rauschen(P, 260, 3)


def koerper():
    leeren()
    o = Form(hemdfeld, (-.255, -.165, .82), (.255, .150, 1.535), .0036, 22000)
    x, y, z = o.p.T
    c = lin('#d2c9b6') * (1 + .05 * rauschen(list(o.p.T), 40, 41) + .02 * rauschen(list(o.p.T), 300, 42))[:, None]
    # Schweißrand unter den Achseln und am Kragen
    schweiss = np.clip(glocke(np.hypot(np.abs(x) - .185, z - 1.36), .055) + .8 * glocke(np.hypot(np.abs(x) - .07, z - 1.49), .035), 0, 1)
    c = misch(c, c * lin('#cbbf9a') * 1.25, (stufe(.35, .55, schweiss) * .75)[:, None])
    netz('hemd', o.p, o.f, schatten(c, o.ao, .45), np.stack([np.zeros(len(x)), np.ones(len(x))], 1), mat='Stoff')

    o = Form(hosenfeld, (-.205, -.150, .41), (.205, .135, .965), .0034, 14000)
    c = lin('#2e2c36') * (1 + .12 * rauschen(list(o.p.T), 120, 43))[:, None]
    innen = ellipsoid(list(o.p.T), (-.130, -.078, .872), (.053, .044, .111)) < 0
    c = np.where(innen[:, None], lin('#8f8878') * .55, c)
    netz('hose', o.p, o.f, schatten(c, o.ao, .40), mat='Stoff')
    s = Sammler()
    # Gürtel mit Schnalle und Schlaufen, Taschennaht
    def guertel(u, v):
        a = u * math.tau
        k = (np.abs(np.cos(a)) ** 2.4 + np.abs(np.sin(a)) ** 2.4) ** (-1 / 2.4)
        r = 1 + .010 * np.sin(np.clip(v, 0, 1) * math.pi) ** .3
        return np.stack([np.cos(a) * k * .1665 * r, .002 + np.sin(a) * k * .1225 * r, .936 + v * .036], 1)
    s.raster(guertel, 90, 9, lambda u, v: lin('#3a2418') * (1 + .35 * (np.abs(v - .5) > .36))[:, None], True)
    s.netz('guertel', 'Leder')
    s = Sammler()
    for a, b in (((-.026, .935), (.026, .935)), ((.026, .935), (.026, .975)), ((.026, .975), (-.026, .975)), ((-.026, .975), (-.026, .935)), ((-.026, .955), (.022, .957))):
        s.rohr([(a[0], -.1275, a[1]), (b[0], -.1275, b[1])], [.0032] * 2, lin('#d8ae4a'), 8)
    s.netz('schnalle', 'Metall')

    o = Form(halsfeld, (-.15, -.115, 1.395), (.15, .10, 1.60), .0024, 9000)
    x, y, z = o.p.T
    c = misch(hautfarbe(o), lin(ROT), (.45 * glocke(np.hypot(x, z - 1.44), .05) * (y < 0))[:, None])
    c = misch(c, c * np.array([.72, .74, .82]), (.5 * stufe(1.51, 1.55, z) * (y < .01))[:, None])
    netz('hals', o.p, o.f, schatten(c, o.ao, .36))
    s = Sammler()
    z_ = np.random.default_rng(17)
    for i in range(150):
        q = np.array([z_.normal() * .022, -.13, z_.uniform(1.405, 1.462)])
        t = np.linspace(0, .10, 120)
        w = o.wert(q + np.array([0, 1, 0]) * t[:, None])
        if w.min() > 0:
            continue
        q[1] += t[np.argmax(w < 0)]
        l = z_.uniform(.010, .018)
        r = np.array([z_.normal() * .7, -.6, -.7 + z_.normal() * .5])
        s.rohr([q + (0, .001, 0), q + r * l * .5, q + r * l * (1.2, .45, 1.1)], [.0006, .0005, .0001], lin('#3a261a'), 3)
    s.netz('brusthaar', 'Haar')

    # Kragen: zwei gefaltete Flügel mit Naht, dazu der Steg hinten
    s = Sammler()
    def steg(u, v):
        a = math.radians(-52) + u * math.radians(284)
        r = 1 + .06 * np.sin(v * math.pi) + .05 * v
        return np.stack([np.cos(a) * .083 * r, .010 + np.sin(a) * .080 * r, 1.492 + v * .046 - .020 * np.clip(-np.sin(a), 0, 1)], 1)
    s.raster(steg, 60, 8, lin('#d6cdba'))
    s.raster(lambda u, v: (steg(u, v) - (0, .010, 0)) * (.955, .955, 1) + (0, .010, 0), 60, 8, lin('#9a8e7a'))
    for v0 in (1, -1):
        def fluegel(u, v, dick=0.0):
            """u von hinten nach vorn zur Spitze, v von der Falte nach unten"""
            a = math.radians(90) - u * math.radians(146)
            l = np.interp(u, [0, .5, .86, 1], [.038, .042, .066, .052])
            r = .092 + .022 * v + .010 * np.sin(v * math.pi) + dick
            q = np.stack([v0 * np.cos(a) * r, .010 - np.sin(-a) * r * .98, 1.541 - .020 * stufe(.55, 1, u) - v * l], 1)
            q[:, 0] += v0 * .010 * v * stufe(.7, 1, u)
            q[:, 1] -= .010 * v * stufe(.6, 1, u)
            return q
        s.raster(fluegel, 40, 12, lambda u, v: lin('#d6cdba') * (1 - .22 * glocke(v - .86, .035) - .22 * glocke(u - .955, .015))[:, None])
        s.raster(lambda u, v: fluegel(u, v, -.0035), 40, 12, lin('#8e836f'))
        s.raster(lambda u, v: misch(fluegel(u, v * 0 + 1), fluegel(u, v * 0 + 1, -.0035), v[:, None]), 40, 2, lin('#a89c86'))
        s.raster(lambda u, v: misch(fluegel(u * 0 + 1, u), fluegel(u * 0 + 1, u, -.0035), v[:, None]), 12, 2, lin('#a89c86'))
    s.netz('kragen', 'Stoff')
    # Knöpfe mit vier Löchern
    s = Sammler()
    hemd = lambda q: hemdfeld([q[:, 0], q[:, 1], q[:, 2]])
    for z0 in (1.345, 1.255, 1.165, 1.075, .985):
        q = np.array([[0, -.16 + i * .0006, z0] for i in range(120)])
        m = q[np.argmax(hemd(q) < 0)]
        s.raster(lambda u, v: m + np.stack([np.cos(u * math.tau) * np.interp(v, [0, .1, .4, .6, .8, 1], [.0064, .0066, .0060, .0050, .0046, 0]), -np.interp(v, [0, .1, .4, .6, .8, 1], [-.0005, .0016, .0026, .0022, .0014, .0014]), np.sin(u * math.tau) * np.interp(v, [0, .1, .4, .6, .8, 1], [.0064, .0066, .0060, .0050, .0046, 0])], 1), 18, 9, lin('#cfc6b4'), True)
        for a in range(4):
            s.perle(m + (math.cos(a * math.pi / 2 + .8) * .0020, -.0015, math.sin(a * math.pi / 2 + .8) * .0020), (.0008, .0005, .0008), lin('#4a4038'), 6, 3)
    s.netz('knoepfe', 'Schmelz')

    # Krawatte: Knoten und Band mit Rückseite, Falte und Naht. Ursprung am Knoten.
    s = Sammler()
    def band(u, v, hinten=0.0):
        t = v
        breit = np.interp(t, [0, .03, .25, .86, 1], [.012, .017, .026, .044, .0]) 
        x = (u - .5) * 2 * breit
        z = -.026 - .375 * t
        zz = 1.425 + z
        q = np.stack([x, np.zeros_like(x), z], 1)
        # Liegt mit etwas Luft auf dem Hemd
        H = [r[0] for r in RUMPF]
        q[:, 1] = -np.interp(zz, H, [r[2] for r in RUMPF]) - .0125 - .006 * np.sin(t * 7) * t + .10 * x * x / .044 + .0035 * np.sin(x * 130 + t * 6) * stufe(0, .1, t) * stufe(1, .8, t) * .6 + hinten
        q[:, 0] += .010 * np.sin(t * 3.4)
        return q
    streif = lambda u, v: lin('#8e1a1a') * (1 + .16 * np.sin((u * .9 + v * 9) * 60) + .10 * np.sin(u * 9 + v * 13))[:, None]
    s.raster(band, 20, 70, streif)
    s.raster(lambda u, v: band(u, v, .0035), 20, 70, lin('#4a0c0e'))
    for k in (0, 1):
        s.raster(lambda u, v: misch(band(v * 0 + k, u), band(v * 0 + k, u, .0035), v[:, None]), 70, 2, lin('#701416'))
    def knoten(u, v):
        a = u * math.tau
        r = np.interp(v, [0, .12, .5, .85, 1], [.0, .0165, .0215, .0265, .0])
        k = (np.abs(np.cos(a)) ** 3 + np.abs(np.sin(a)) ** 3) ** (-1 / 3)
        return np.stack([np.cos(a) * k * r + .0015 * np.sin(v * 18), -.1245 + np.sin(a) * k * r * .62 - .0012 * np.sin(a * 5 + v * 9), -.030 + v * .052], 1)
    s.raster(knoten, 28, 16, lambda u, v: lin('#8e1a1a') * (1 + .16 * np.sin((u * 2 - v * 2) * 40))[:, None], True)
    s.netz('krawatte', 'Stoff')

    aermel()
    unterarm()
    fertig('film_messer_koerper')


def aermel():
    """Oberarm im Ärmel, hängt vom Ursprung (Schulter) 0,27 nach unten, die Krempe liegt über dem Ellbogen"""
    def feld(P):
        x, y, z = P
        f = zug(P, [(0, 0, .004), (0, 0, -.06), (0, .002, -.16), (0, 0, -.235)], [.064, .066, .060, .056])
        f = f - .0060 * np.sin(z * 58 + x * 34 + 2 * np.sin(y * 40 + 1)) * stufe(.0, -.06, z) * stufe(-.215, -.17, z) - .0050 * glocke(z + .055 + x * .5, .012) - .0045 * glocke(z + .115 - x * .6 - y * .3, .012)
        rolle = np.hypot(np.hypot(x, y) - .056 - .003 * np.sin(np.arctan2(y, x) * 3 + z * 60), (z + .262) / 2.1) - .0125
        rolle = rolle + .0020 * glocke(np.mod(z + .262 + .004 * np.sin(np.arctan2(y, x) * 2), .016) - .008, .0018)
        f = dazu(f, rolle, .004)
        # Unten hohl, dort kommt der Unterarm heraus
        hohl = np.maximum(np.hypot(x, y) - .049, z + .235)
        return np.maximum(f, -hohl) - .0010 * rauschen(P, 90, 51)
    o = Form(feld, (-.085, -.085, -.300), (.085, .085, .080), .0024, 11000)
    c = lin('#d2c9b6') * (1 + .05 * rauschen(list(o.p.T), 60, 52))[:, None]
    netz('aermel', o.p, o.f, schatten(c, o.ao, .45), np.stack([np.zeros(len(c)), np.ones(len(c))], 1), mat='Stoff')


def unterarm():
    """Vom Ellbogen (Ursprung) 0,25 nach unten zum Handgelenk, Handrücken nach +Z der Hand, also -Y"""
    def feld(P):
        x, y, z = P
        f = zug([x * .92, y * 1.08, z], [(0, 0, .010), (.004, .004, -.06), (.002, .002, -.13), (0, 0, -.20), (0, 0, -.262)], [.043, .046, .039, .0290, .0245])
        f = dazu(f, stab(P, (.012, -.024, -.05), (.004, -.018, -.20), .016, .006), .016)
        for b in ([(.010, -.036, -.09), (.002, -.030, -.15), (.008, -.0235, -.21)], [(-.018, -.032, -.08), (-.008, -.028, -.16), (.008, -.0235, -.21)]):
            f = dazu(f, zug(P, b, [.0016] * 3), .005)
        return f + .0003 * rauschen(P, 260, 53)
    o = Form(feld, (-.055, -.055, -.262), (.055, .055, .02), .0018, 5000)
    netz('unterarm', o.p, o.f, schatten(hautfarbe(o), o.ao, .4))
    s = Sammler()
    z_ = np.random.default_rng(23)
    for i in range(190):
        a, h = z_.uniform(math.pi * 1.05, math.pi * 1.95), z_.uniform(-.235, -.05)
        d = np.array([math.cos(a), math.sin(a), 0])
        t = np.linspace(.015, .06, 90)
        q = d * t[np.argmax(o.wert(d * t[:, None] + (0, 0, h)) > 0)] + (0, 0, h)
        r = d * .45 + np.array([.35 + z_.normal() * .25, 0, -1])
        l = z_.uniform(.007, .014)
        s.rohr([q - d * .0006, q + r * l * .5, q + r * l * (.8, .8, 1)], [.00038, .0003, .00007], lin('#5a3a26'), 3)
    s.netz('armhaare', 'Haar')


# ---------- Das Messer ----------
def messer():
    """Klinge nach +Z, Schneide nach -Y, 0,30 lang, der Griff liegt um den Ursprung"""
    leeren()
    L0, L1 = .070, .245  # Kropf bis Spitze
    ruecken = lambda t: .0185 - .0010 * t - .0195 * np.clip((t - .55) / .45, 0, 1) ** 2.2
    schneide = lambda t: -.0265 + .0275 * np.clip((t - .30) / .70, 0, 1) ** 2.4
    dicke = lambda t: .00150 * (1 - .60 * t)

    # Scharten in der Schneide und Schläge auf den Rücken: Lage, Tiefe, halbe Breite
    SCHARTEN = ((.175, .0017, .010), (.215, .0007, .006), (.476, .0021, .012), (.655, .0010, .008), (.742, .0006, .006), (.846, .0009, .007))
    DELLEN = ((.44, .0006, .014),)

    def quer(t, w):
        """w von 0 (Rücken) bis 1 (Schneide): Ort über die Höhe"""
        zacke = lambda liste: sum(d * np.clip(1 - np.abs(t - m) / b, 0, 1) ** .8 for m, d, b in liste)
        unruhe = .00010 * np.sin(t * 61) + .00005 * np.sin(t * 143 + 1)
        return misch(ruecken(t), schneide(t), w) + (zacke(SCHARTEN) + unruhe) * stufe(.80, 1, w) - (zacke(DELLEN) + unruhe * .5) * stufe(.10, 0, w)
    # Halbe Dicke: flach, dann breiter Schliff, zuletzt die feine Fase
    W = np.concatenate([np.linspace(0, .55, 12), np.linspace(.60, .90, 8), [.905, .93, .965, 1.0]])
    D = np.interp(W, [0, .03, .55, .90, .905, 1], [.80, 1, .96, .34, .33, .0])
    flach, schliff, fase = Sammler(), Sammler(), Sammler()
    T = np.unique(np.concatenate([np.linspace(0, 1, 72)] + [m + b * np.array([-1, -.5, 0, .5, 1]) for m, _, b in SCHARTEN + DELLEN]))
    nt = len(T)
    for v in (1, -1):
        for s, a, b, mat in ((flach, 0, 12, 0), (schliff, 11, 21, 1), (fase, 20, 24, 2)):
            w, d = W[a:b], D[a:b]
            t, i = np.meshgrid(T, np.arange(len(w)), indexing='ij')
            t, i = t.ravel(), i.ravel()
            welle = .00006 * np.sin(t * 900) * (mat == 1)
            p = np.stack([v * (dicke(t) * d[i] + welle), quer(t, w[i]), misch(L0, L1, t)], 1)
            k = len(w)
            f = [[r * k + q, r * k + q + 1, (r + 1) * k + q + 1, (r + 1) * k + q][::v] for r in range(nt - 1) for q in range(k - 1)]
            s.dazu(p, f, lin(('#a3a6a8', '#c0c3c4', '#d8d8d2')[mat]), np.stack([t, w[i]], 1))
        if v > 0:
            # Rücken schließen
            p = np.stack([np.repeat(dicke(T) * .80, 2) * np.tile([1, -1], nt), np.repeat(quer(T, np.zeros(nt)), 2), np.repeat(misch(L0, L1, T), 2)], 1)
            flach.dazu(p, [[2 * r, 2 * r + 1, 2 * r + 3, 2 * r + 2] for r in range(nt - 1)], lin('#8f897e'))
    flach.netz('klinge', 'Klinge', masken=True)
    schliff.netz('schliff', 'Schliff', masken=True)
    fase.netz('schneide', 'Klinge')

    # Kropf und Knauf, poliert
    def ring(z0, stationen, name):
        s = Sammler()
        h = [q[0] for q in stationen]

        def fn(u, v):
            a = u * math.tau
            z = np.interp(v, np.linspace(0, 1, len(h)), h)
            rx, ry, m = (np.interp(z, h, [q[i] for q in stationen]) for i in (1, 2, 3))
            k = (np.abs(np.cos(a)) ** 2.6 + np.abs(np.sin(a)) ** 2.6) ** (-1 / 2.6)
            return np.stack([np.cos(a) * k * rx, m + np.sin(a) * k * ry, z0 + z], 1)
        s.raster(fn, 36, len(h) * 3 - 2, lin('#98928a'), True)
        return s.netz(name, 'Klinge')
    ring(0, [(.0560, .0088, .0128, .0005), (.0580, .0094, .0136, .0005), (.0620, .0092, .0140, .0), (.0660, .0060, .0165, -.0015), (.0690, .0026, .0205, -.0035), (.0705, .0012, .0218, -.0040), (.0708, .0, .0, -.004)], 'kropf')
    ring(0, [(-.0670, 0, 0, -.0010), (-.0668, .0080, .0115, -.0010), (-.0650, .0098, .0140, -.0010), (-.0600, .0100, .0142, -.0008), (-.0580, .0096, .0136, -.0006)], 'knauf')

    # Griffschalen aus speckigem Holz: geschwungen, mit Maserung und Astloch
    s = Sammler()
    GZ = [-.0585, -.050, -.030, -.005, .020, .040, .0565]
    for v in (1, -1):
        def schale(u, w):
            z = misch(-.0585, .0565, u)
            ry = np.interp(z, GZ, [.0138, .0142, .0128, .0136, .0126, .0122, .0130])
            m = np.interp(z, GZ, [-.0008, -.0010, .0004, -.0010, .0004, .0010, .0005])
            a = (w - .5) * math.pi
            k = (np.abs(np.cos(a)) ** 2.4 + np.abs(np.sin(a)) ** 2.4 + 1e-9) ** (-1 / 2.4)
            return np.stack([v * (.0010 + np.cos(a) * k * .0088), m + np.sin(a) * k * ry, z], 1)

        def maser(u, w):
            q = w * 2 - 1 + .10 * np.sin(u * 7 + v) + .05 * np.sin(u * 19)
            ast = np.hypot((u - .66) * 7, (w - .42) * 3)
            t = .5 + .5 * np.sin(q * 26 + 5 * np.exp(-ast ** 2 * 1.6) * np.sign(q) * 2)
            c = misch(lin('#a87c48')[None], lin('#7c5229')[None], (t ** 3 * .75)[:, None])
            c = misch(c, lin('#c09a62')[None], (glocke(np.sin(q * 9 + 2), .35) * .5)[:, None])
            return misch(c, lin('#3c2210')[None], (glocke(ast, .30) * .8)[:, None])
        s.raster(schale, 90, 36, maser)
    s.netz('griff', 'Holz')
    s = Sammler()
    s.raster(lambda u, w: np.stack([(w - .5) * .0020, np.sin(u * math.tau) * .0133, np.cos(u * math.tau) * .0560], 1), 60, 2, lin('#7d766c'), True)
    s.netz('erl', 'Klinge')
    # Drei stumpfe Messingnieten mit Schlitzring
    s = Sammler()
    for z0 in (-.040, -.002, .036):
        for v in (1, -1):
            r = [.0046, .0046, .0040, .0036, .0030, 0]
            h = [.0080, .0101, .0106, .0100, .0104, .0106]
            s.raster(lambda u, w: np.stack([v * np.interp(w, np.linspace(0, 1, 6), h), np.sin(u * math.tau) * np.interp(w, np.linspace(0, 1, 6), r), z0 + np.cos(u * math.tau) * np.interp(w, np.linspace(0, 1, 6), r)], 1), 24, 11, lin('#8f7436'), True)
    s.netz('nieten', 'Metall')
    gesicht()
    fertig('film_messer')


def gesicht():
    """Blondies Gesicht, flach auf der Klinge: vorn ist -Y, oben zeigt zur Spitze, der Ursprung liegt auf dem Stahl.
    Augen, Lider und Brauen haben den Augapfel als Einheit (Radius 1), der Mund ist in Metern gebaut."""
    z_ = np.random.default_rng(8)
    s = Sammler()

    def kugel(u, v):
        t = math.pi * (v ** 1.35)
        return np.stack([np.sin(t) * np.cos(u * math.tau), -np.cos(t), np.sin(t) * np.sin(u * math.tau)], 1)
    s.raster(kugel, 40, 24, (1, 1, 1), True)
    s.netz('b_auge', 'Auge')
    # Angelaufene Messingfassung, sitzt auf dem Stahl und hält das Auge
    s = Sammler()

    def fassung(u, v):
        a, b = u * math.tau, v * math.tau
        r = 1.17 + .10 * np.cos(b)
        return np.stack([np.cos(a) * r, -.30 - .42 * np.sin(b), np.sin(a) * r], 1)
    s.raster(fassung, 44, 13, lin('#a08038'), True)
    s.netz('b_fassung', 'Metall')
    for name, v0, weite in (('b_lid_oben', 1, 100), ('b_lid_unten', -1, 70)):
        s = Sammler()

        def schale(u, v, innen=0.0):
            a = (u - .5) * math.radians(176)
            b = np.radians(v * weite) * v0
            r = 1.055 + .030 * glocke(v - .02, .05) + .012 * np.sin(v * 30) * glocke(v - .3, .15) - innen
            return np.stack([np.sin(a) * r, -np.cos(a) * np.cos(b) * r, np.cos(a) * np.sin(b) * r], 1)
        s.raster(schale, 30, 20, lambda u, v: misch(misch(lin('#c98a92')[None], lin('#8a4a62')[None], stufe(.05, .75, v)[:, None]), lin('#5a2438')[None], glocke(v, .05)[:, None]))
        s.raster(lambda u, v: misch(schale(u, v * 0), schale(u, v * 0, .05), v[:, None]), 30, 3, lin('#5a2438'))
        for i in range(13 if v0 > 0 else 9):
            u = .08 + .84 * i / (12 if v0 > 0 else 8)
            q = schale(np.array([u]), np.array([.01]))[0]
            r = np.array([(u - .5) * 1.5, -.75, v0 * .18])
            l = (.62 if v0 > 0 else .30) * (.75 + .5 * abs(u - .5))
            s.rohr([q * .98, q + r * l * .35 + (0, 0, v0 * l * .04), q + r * l * .7 + (0, 0, v0 * l * .22), q + r * l * .9 + (0, 0, v0 * l * .62)], [.050, .045, .030, .006], lin('#2a1420'), 6)
        s.netz(name, 'Lack')
    for name, v in (('b_braue_l', 1), ('b_braue_r', -1)):
        s = Sammler()
        t = np.linspace(0, 1, 9)
        s.rohr(np.stack([v * (-.75 + 1.75 * t), -.16 - .02 * np.sin(t * 3), .48 * np.sin(t * 2.5) - .1], 1), [.10, .17, .20, .21, .20, .17, .13, .09, .03], lin('#b89450'), 10, .8)
        for i in range(34):
            u = z_.uniform(.02, .9)
            q = np.array([v * (-.75 + 1.75 * u), -.24, .48 * math.sin(u * 2.5) - .1 + z_.uniform(-.12, .10)])
            r = np.array([v * .9, -.12, .75 - 1.0 * u]) + z_.normal(size=3) * .10
            s.rohr([q, q + r * .20, q + r * .40 + (0, .03, 0)], [.045, .036, .006], lin('#c2a060') * z_.uniform(.7, 1.15), 5)
        s.netz(name, 'Haar')
    # Mund: Lippen, Schlund, Zähne und Zunge teilen sich die Formen auf, froh und rund
    def bogen(auf, froh, rund):
        breit = .0118 * (1 + .16 * froh - .48 * rund)
        hoch = lambda x: (.0008 + .0074 * auf + .0036 * rund) * np.sqrt(np.clip(1 - x * x, 0, 1))
        mitte = lambda x: (.0018 + .0040 * froh) * x * x - .0030 * auf - .0012 * froh
        return breit, hoch, mitte

    def lippen(form):
        def fn(u, v):
            breit, hoch, mitte = bogen(*form)
            a, b = u * math.tau, v * math.tau
            x, o = np.cos(a), np.sin(a)
            dick = (.00100 + .00095 * np.abs(o) ** .7) * (1 + .22 * (o < 0)) - .00030 * glocke(x, .13) * (o > 0)
            z = mitte(x) + np.sign(o) * hoch(x) * np.abs(o) ** .0 + o * .0003
            z = z + np.where(o > 0, .0007 * (glocke(np.abs(x) - .28, .22) - glocke(x, .14)), 0)
            return np.stack([x * breit + np.cos(b) * dick * x * .8, -.0004 - .0013 * np.clip(np.sin(b), -.25, 1), z + np.cos(b) * dick * np.where(np.abs(o) < .02, 0, np.sign(o)) * np.abs(o) ** .35], 1)
        return fn

    def schlund(form):
        def fn(u, v):
            breit, hoch, mitte = bogen(*form)
            x = 2 * u - 1
            return np.stack([x * breit, np.full_like(x, -.0004), mitte(x) + hoch(x) * (2 * v - 1)], 1)
        return fn

    def zaehnchen(form):
        def fn(u, v):
            breit, hoch, mitte = bogen(*form)
            x = (2 * u - 1) * .80
            lang = np.minimum(hoch(x) * 2 * .42, .0030)
            kante = .86 + .14 * np.abs(np.sin(u * math.pi * 6)) ** .5
            return np.stack([x * breit, -.0006 - .0005 * np.sin(np.clip(v * 1.1, 0, 1) * math.pi) * np.abs(np.sin(u * math.pi * 6)) ** .4, mitte(x) + hoch(x) - lang * v * kante], 1)
        return fn

    def zunge(form):
        def fn(u, v):
            breit, hoch, mitte = bogen(*form)
            a = u * math.pi
            x = np.cos(a) * v * .56
            return np.stack([x * breit, -.0005 - .0006 * (1 - v ** 2), mitte(x) - hoch(x) + hoch(x) * .85 * np.sin(a) * v + .0001], 1)
        return fn
    FORMEN = {'mund_auf': (1, 0, 0), 'froh': (0, 1, 0), 'rund': (0, 0, 1)}
    for name, bau, nu, nv, zu, ton, mat in (
            ('b_lippen', lippen, 64, 13, True, lambda u, v: misch(lin('#b02a40')[None], lin('#c8606a')[None], (glocke(np.sin(v * math.tau) - .7, .4) * .6)[:, None]), 'Lack'),
            ('b_schlund', schlund, 33, 9, False, lambda u, v: misch(lin('#5a0f22')[None], lin('#1c0410')[None], glocke(v - .5, .4)[:, None]), 'Lack'),
            ('b_zaehne', zaehnchen, 61, 7, False, lambda u, v: np.where((np.abs(u - .75) < .083)[:, None], lin('#f0c040'), lin('#fbf6ea') * (1 - .45 * glocke(np.sin(u * math.pi * 6), .16))[:, None]), 'Lack'),
            ('b_zunge', zunge, 21, 8, False, lambda u, v: misch(lin('#d8506a')[None], lin('#f08aa0')[None], v[:, None]), 'Lack')):
        s = Sammler()
        s.raster(bau((0, 0, 0)), nu, nv, ton, zu)
        u, v = np.meshgrid(np.linspace(0, 1, nu + (1 if zu else 0))[:nu], np.linspace(0, 1, nv), indexing='ij')
        ruhe = bau((0, 0, 0))(u.ravel(), v.ravel())
        s.netz(name, mat, lambda p, bau=bau, u=u, v=v, ruhe=ruhe: {k: bau(w)(u.ravel(), v.ravel()) - ruhe for k, w in FORMEN.items()})


# ---------- Kram aus der Tasche und Kulisse ----------
def kram():
    leeren()
    z_ = np.random.default_rng(31)
    # Pfandbon: gerollter, geknickter Streifen mit Zeilen, Strichcode und Flasche. Oben im Ursprung.
    def bon(u, v, hinten=0.0):
        x = (u - .5) * .056
        t = v * .128
        y = -.010 * np.sin(v * 2.6) - .020 * v ** 4 + .0022 * np.sin(v * 21) * (v > .3) + .003 * np.sin(u * 5 + v * 7) + hinten
        return np.stack([x + .0006 * np.sin(v * 160) * (np.abs(u - .5) > .48), y, .012 - t + .014 * v ** 5], 1)
    zeilen = z_.random((40, 64))

    def druck(u, v):
        c = np.ones((len(u), 3)) * lin('#efe9d8') * (1 - .10 * np.sin(v * 9)[:, None] ** 2)
        rand = (u > .10) & (u < .90)
        zeile = np.floor(v * 34).astype(int)
        schrift = rand & (np.mod(v * 34, 1) < .55) & (zeilen[np.clip(zeile, 0, 39), np.clip((u * 40).astype(int), 0, 63)] > .38) & (v > .30) & (v < .66) & (zeile % 2 == 0)
        code = rand & (v > .74) & (v < .90) & (np.sin(np.floor(u * 74) * 12.9) > .05)
        flasche = (np.abs(u - .5) < np.interp(v, [.06, .10, .12, .15, .25, .255], [.030, .030, .032, .075, .075, 0])) & (v > .06) & (v < .255)
        c[schrift | code | flasche] = lin('#3a3440')
        c = misch(c, lin('#a8743a')[None], (.55 * (np.abs(np.hypot((u - .70) * 1.0, (v - .52) * 2.2) - .20) < .022))[:, None])
        return c
    s = Sammler()
    s.raster(bon, 76, 140, druck)
    s.raster(lambda u, v: bon(u, v, .0004), 20, 40, lin('#d8d0bc'))
    s.netz('kram_1', 'Stoff')

    # Taschentuch: zerknüllt, mit Zipfeln und Spuren
    def tuch(P):
        x, y, z = P
        r = np.sqrt(x * x + (y * 1.25) ** 2 + (z + .030) ** 2)
        k = .030 + .010 * np.abs(rauschen(P, 75, 61)) + .006 * np.abs(rauschen(P, 170, 62)) + .010 * rauschen(P, 45, 63)
        f = (r - k) * .6
        f = dazu(f, ellipsoid(P, (.004, 0, .004), (.012, .0022, .020)), .010)
        f = dazu(f, ellipsoid(P, (.040, -.006, -.048), (.020, .0035, .012), np.array(Matrix.Rotation(.6, 3, 'Y'))), .010)
        return dazu(f, ellipsoid(P, (-.034, .004, -.060), (.018, .0035, .012), np.array(Matrix.Rotation(-.7, 3, 'Y'))), .010)
    o = Form(tuch, (-.07, -.06, -.10), (.075, .06, .035), .0013, 9000)
    c = lin('#e6e6e2') * (1 + .06 * rauschen(list(o.p.T), 90, 64))[:, None]
    fleck = stufe(.15, .45, rauschen(list(o.p.T), 38, 65) + .3 * (o.p[:, 1] < 0))
    c = misch(c, lin('#a8b04a'), (fleck * .75)[:, None])
    c = misch(c, lin('#7a8a34'), (stufe(.75, .95, rauschen(list(o.p.T), 38, 65) + .3 * (o.p[:, 1] < 0)) * .8)[:, None])
    netz('kram_2', o.p, o.f, schatten(c, o.ao, .5), mat='Stoff')

    # Verschweißtes, ausgeblichenes Tütchen mit durchgedrücktem Ring und Riffelrand
    s = Sammler()
    def tuete(u, v, seite=1.0):
        x, z = (u - .5) * .062, (.5 - v) * .062 - .020
        d = np.hypot(u - .5, v - .5) * .062
        rand = np.minimum(np.minimum(u, 1 - u), np.minimum(v, 1 - v))
        h = .0008 + .0034 * stufe(.10, .22, rand) + .0030 * glocke(d - .0165, .0030) - .0012 * glocke(d, .010)
        h = h + .0005 * np.sin(u * 190) * (rand < .09) * ((v < .09) | (v > .91)) + .0005 * np.sin(v * 190) * (rand < .09) * ((u < .09) | (u > .91)) + .0006 * np.sin(u * 23 + v * 31) * np.sin(v * 17)
        zack = .0012 * np.abs(np.mod(u * 18, 1) - .5) * ((v < .001) - 1.0 * (v > .999))
        return np.stack([x, -seite * h + .004 * np.sin(u * 3), z + zack], 1)
    def folie(u, v):
        d = np.hypot(u - .5, v - .5)
        rand = np.minimum(np.minimum(u, 1 - u), np.minimum(v, 1 - v))
        c = misch(lin('#c0a2c8')[None], lin('#8a4a9a')[None], (stufe(.36, .32, d) * .8)[:, None])
        c = misch(c, lin('#e0c878')[None], ((np.abs(d - .345) < .012) * .9)[:, None])
        c = misch(c, lin('#d8d4dc')[None], ((rand < .09) * .8)[:, None])
        return misch(c, lin('#6a5a48')[None], (stufe(.35, .8, np.sin(u * 9 + 2) * np.sin(v * 11 + u * 6)) * .55)[:, None])
    s.raster(tuete, 90, 90, folie)
    s.raster(lambda u, v: tuete(u, v, -1.0), 40, 40, lin('#b8a8bc'))
    s.netz('kram_3', 'Folie')

    # Halbe Frikadelle: krustig, abgebissen, innen heller, mit Fusseln und Schimmel
    def frika(P):
        x, y, z = P
        f = ellipsoid(P, (0, 0, -.030), (.046, .0165, .046))
        f = f - .0022 * np.abs(rauschen(P, 170, 71)) - .0020 * rauschen(P, 80, 72)
        for i, w in enumerate((-.95, -.35, .30, .90)):
            f = weg(f, ellipsoid(P, (.034 * math.sin(w) * 1.0 + .004, 0, -.052 - .016 * math.cos(w)), (.0155, .05, .0155)), .002)
        return f
    o = Form(frika, (-.055, -.026, -.085), (.055, .026, .022), .0011, 11000)
    x, y, z = o.p.T
    P = list(o.p.T)
    kruste = lin('#6a3a1c') * (1 + .45 * rauschen(P, 130, 73))[:, None]
    bruch = stufe(.0045, .0015, -(ellipsoid(P, (0, 0, -.030), (.046, .0165, .046)) - .0022 * np.abs(rauschen(P, 170, 71)) - .0020 * rauschen(P, 80, 72)))
    c = misch(misch(lin('#b8835a'), lin('#8a5c40'), stufe(-.3, .6, rauschen(P, 210, 74))[:, None]), kruste, bruch[:, None])
    c = misch(c, lin('#8fa88a'), (stufe(.62, .85, rauschen(P, 60, 77)) * .8)[:, None])
    netz('kram_4', o.p, o.f, schatten(c, o.ao, .45))
    s = Sammler()
    for i in range(26):
        j = z_.integers(len(o.p))
        q, n = o.p[j], o.n[j]
        r = np.cross(n, z_.normal(size=3))
        l = z_.uniform(.006, .016)
        s.rohr([q, q + n * .003 + r * l * .5, q + n * .001 + r * l], [.0003, .0003, .0002], lin(('#4a5a8a', '#d8d4cc', '#8a3a4a')[i % 3]), 3)
    s.netz('fusseln', 'Haar')
    fertig('film_messer_kram')


def kulisse():
    """Club im Hintergrund: Wand, Boxentürme, Traversen, Leuchtröhren, Spiegelkugel und drei Leute für die Menge"""
    leeren()
    b = Bau()
    zufall = random.Random(5)
    for i in range(16):
        x = -9.4 + i * 1.25
        for j in range(5):
            b.kasten((x, 6.6 - .06 * ((i + j) % 2), .55 + j * 1.05), (1.18, .20, .98), ('#3a2348', '#33203f', '#2d1c3a')[zufall.randrange(3)], spitz=(.97, 1))
    for x in (-6.4, -2.6, 2.6, 6.4):
        b.loft([((x, 5.9, 0), .30, .30, None), ((x, 5.9, .3), .24, .24, None), ((x, 5.9, 4.6), .20, .20, None), ((x, 5.9, 5.1), .34, .34, None)], '#4a2c5a', n=12)
    for x in (-4.4, 4.4):
        for j in range(4):
            b.kasten((x, 5.2, .52 + j * .98), (1.20, .80, .94), '#17131c')
            for r, h in ((.32, .26), (.15, .72)):
                m = Vector((x, 4.79, h - .45 + .52 + j * .98))
                b.loft([(m, r, r, None), (m - Y * .05, r * .94, r * .94, None), (m + Y * .06, r * .30, r * .30, None)], '#3a3444', X, Z, n=20)
    for y, h in ((4.2, 4.3), (2.6, 4.6)):
        for v, w in ((0, 0), (.24, 0), (.12, .22)):
            b.loft([((-8, y + v, h + w), .028, .028, None), ((8, y + v, h + w), .028, .028, None)], '#8a8494', Y, Z, n=8)
        for i in range(54):
            x = -8 + i * .30
            for a, c in (((0, 0), (.12, .22)), ((.24, 0), (.12, .22)), ((0, 0), (.24, 0))):
                if i % 2:
                    a, c = c, a
                p, q = Vector((x, y + a[0], h + a[1])), Vector((x + .30, y + c[0], h + c[1]))
                d = (q - p).normalized()
                u = d.orthogonal().normalized()
                b.loft([(p, .012, .012, None), (q, .012, .012, None)], '#6e687a', u, d.cross(u), n=5, oben=False, unten=False)
        for i in range(9):
            x = -6.4 + i * 1.6
            b.loft([((x, y - .05, h - .10), .10, .10, None), ((x, y - .16, h - .42), .16, .16, None)], '#1c1822', n=14)
    b.objekt('club')
    b = Bau()
    for i, x in enumerate((-7.6, -5.2, -1.6, 1.6, 5.2, 7.6)):
        for k in range(3):
            b.loft([((x + k * .16, 6.35, 1.0), .030, .030, None), ((x + k * .16, 6.35, 4.2 - k * .5), .030, .030, None)], ('#a8482c', '#6a7a4a', '#c87a30')[(i + k) % 3], n=8, mat='Leuchten')
    b.objekt('roehren')
    b = Bau()
    n, m = 40, 22
    for i in range(1, m - 1):
        for j in range(n):
            t, a = math.pi * (i + .5) / m, math.tau * (j + .5 * (i % 2)) / n
            q = Vector((math.sin(t) * math.cos(a), math.sin(t) * math.sin(a), math.cos(t)))
            u = Vector((-math.sin(a), math.cos(a), 0))
            v = q.cross(u)
            w = math.pi / m * .46
            k = math.sin(t) * math.pi / n * .92
            b._flaeche([b._punkt((q + u * k * s + v * w * r) * .34, None) for s, r in ((-1, -1), (1, -1), (1, 1), (-1, 1))], ('#f4f0ff', '#d8d0ec', '#ffffff')[zufall.randrange(3)], 'Klinge')
    b.kugel((0, 0, 0), .325, '#4a4458', seg=24, ringe=14)
    b.loft([((0, 0, .32), .03, .03, None), ((0, 0, 1.4), .012, .012, None)], '#6e687a', n=8)
    b.objekt('spiegelkugel')
    # Leute von vorn, dunkel gegen das Licht: Arme hoch, einer mit Becher, einer klatscht über dem Kopf
    for nr, (l, r, haar, hemd) in enumerate((((.30, 1.92), (.24, 2.02), '#2d2018', '#5a2a5e'), ((.42, 1.30), (.20, 2.05), '#c79a55', '#2a5378'), ((.12, 2.08), (.12, 2.10), '#573020', '#73521f'))):
        b = Bau()
        b.loft([((0, 0, .75), .15, .11, None), ((0, 0, 1.0), .14, .10, None), ((0, 0, 1.25), .17, .115, None), ((0, 0, 1.40), .185, .11, None), ((0, 0, 1.47), .13, .085, None), ((0, 0, 1.50), .06, .06, None)], hemd, n=18)
        b.loft([((0, 0, 1.46), .052, .052, None), ((0, 0, 1.58), .050, .050, None)], '#b87a58', n=12)
        b.kugel((0, 0, 1.68), .108, '#c98a68', seg=20, ringe=14, skal=(.86, .95, 1.15))
        b.kugel((0, .020, 1.715), .115, haar, seg=20, ringe=12, skal=(.90, .95, 1.02))
        for v, (x, h) in ((1, l), (-1, r)):
            s = Vector((v * .17, 0, 1.42))
            e = Vector((v * (.17 + x * .75), -.06, misch(1.42, h, .42)))
            w = Vector((v * (.10 + x), -.10, h))
            for p, q, r1, r2, c in ((s, e, .052, .042, hemd), (e, w, .038, .027, '#c98a68')):
                d = (q - p).normalized()
                u = d.orthogonal().normalized()
                b.loft([(p, r1, r1, None), ((p + q) / 2, r1 * 1.02, r1 * 1.02, None), (q, r2, r2, None)], c, u, d.cross(u), n=10)
            b.kugel(w + Vector((0, 0, .045)), .045, '#c98a68', seg=12, ringe=8, skal=(.8, .6, 1.15))
        b.objekt('gast_%d' % (nr + 1))
    for ob in bpy.data.objects:
        ZAEHLER[ob.name] = sum(len(q.vertices) - 2 for q in ob.data.polygons)
    fertig('film_messer_kulisse')


TEILE = {'kopf': kopf, 'griff': lambda: hand('griff'), 'halten': lambda: hand('halten'), 'zeigen': lambda: hand('zeigen'), 'offen': lambda: hand('offen'), 'koerper': koerper, 'messer': messer, 'kram': kram, 'kulisse': kulisse}
for name, bauen in TEILE.items():
    if not NUR or name in NUR:
        bauen()
