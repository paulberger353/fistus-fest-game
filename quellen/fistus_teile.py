"""Bausteine nur für Fistus: Abstandsfelder, aus denen Stoff, Haut und Hände geformt werden, grobe Facetten daraus,
Nähte, Knöpfe und alles, was darauf liegt. Spielfigur und Filmfigur kommen aus denselben Feldern, nur die Zahl der Flächen
ist verschieden. Hängt nur an bau.py (Vertexfarben, Export) und fein.py (Stoffklassen)."""
import math, random
import numpy as np
import bpy, openvdb
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree
from mathutils.interpolate import poly_3d_calc
from bau import *
from fein import KENNUNG, METALL, LACK, LEDER, STOFF, HAUT, GLAS, NASS, GUMMI, HAAR, STANDARD, RICHTUNGEN

HELL = 1.5  # wie in skripte/fistus/flecken.gd
# Teile für den Flecken-Shader, siehe shader/flecken.gdshader
T_NICHTS, T_HOSE, T_HEMD, T_KRAWATTE, T_HAND = 0, 1, 2, 3, 4


# ---------- Zahlen ----------
def weich(z, stufen):
    """Tabelle [(z, wert oder Tupel)] an den Stellen z, weich überblendet."""
    zs = [s[0] for s in stufen]
    k = np.clip(np.searchsorted(zs, z, 'right') - 1, 0, len(zs) - 2)
    a = np.asarray(zs, np.float32)
    t = np.clip((z - a[k]) / (a[k + 1] - a[k]), 0, 1)
    t = t * t * (3 - 2 * t)
    w = np.asarray([np.atleast_1d(s[1]) for s in stufen], np.float32)
    aus = [w[k, i] + (w[k + 1, i] - w[k, i]) * t for i in range(w.shape[1])]
    return aus if len(aus) > 1 else aus[0]


def rampe(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def gl(x, m, b):
    return np.exp(-((x - m) / b) ** 2)


def zick(x):
    """Zickzack von -1 bis 1"""
    return 4 * np.abs(x - np.floor(x) - .5) - 1


def wmix(a, b, t):
    p, q = (tuple(int(h.lstrip('#')[i:i + 2], 16) for i in (0, 2, 4)) for h in (a, b))
    return '#%02x%02x%02x' % tuple(round(x + (y - x) * t) for x, y in zip(p, q))


def dreh(*teile):
    """dreh('y', 30, 'z', -20): nacheinander um die Achsen der Figur, in Grad."""
    R = Matrix.Identity(3)
    for a, w in zip(teile[::2], teile[1::2]):
        R = Matrix.Rotation(math.radians(w), 3, a.upper()) @ R
    return R


def wellen(saat, laenge, n=7, streck=(1, 1, 1)):
    """Weiches Rauschen aus Wellen in zufälligen Richtungen: f(x, y, z) in etwa -1 bis 1."""
    r = np.random.default_rng(saat)
    d = r.normal(size=(n, 3))
    d /= np.linalg.norm(d, axis=1)[:, None]
    d *= 2 * math.pi / laenge * r.uniform(.6, 1.5, n)[:, None] / np.asarray(streck)
    ph = r.uniform(0, 6.28, n)
    def f(x, y, z):
        s = 0
        for (a, b, c), p in zip(d, ph):
            s = s + np.sin(a * x + b * y + c * z + p)
        return s / math.sqrt(n) * .8
    return f


def grate(saat, laenge, n=7, streck=(1, 1, 1)):
    """Knitter: scharfe Grate zwischen weichen Mulden, 0 bis 1."""
    f = wellen(saat, laenge, n, streck)
    return lambda x, y, z: np.maximum(0, 1 - np.abs(f(x, y, z)) * 1.5) ** 1.6


# ---------- Abstandsfelder. Alle nehmen x, y, z als Felder und geben den ungefähren Abstand zurück ----------
def smin(a, b, k):
    h = np.maximum(k - np.abs(a - b), 0) / k
    return np.minimum(a, b) - h * h * k * .25


def smax(a, b, k):
    return -smin(-a, -b, k)


def ohne(a, b, k=.001):
    """a, aus dem b herausgeschnitten ist"""
    return smax(a, -b, k)


def kugel(m, r):
    m = tuple(m)
    if not isinstance(r, (tuple, list)):
        return lambda x, y, z: np.sqrt((x - m[0]) ** 2 + (y - m[1]) ** 2 + (z - m[2]) ** 2) - r
    def f(x, y, z):
        k = np.sqrt(((x - m[0]) / r[0]) ** 2 + ((y - m[1]) / r[1]) ** 2 + ((z - m[2]) / r[2]) ** 2)
        return (k - 1) * min(r) * (.6 + .4 * np.minimum(k, 1.5))
    return f


def kapsel(a, b, ra, rb=None):
    """Strecke mit Halbmesser ra am Anfang und rb am Ende"""
    a, b = tuple(a), tuple(b)
    rb = ra if rb is None else rb
    d = [q - p for p, q in zip(a, b)]
    l2 = sum(c * c for c in d) + 1e-12
    def f(x, y, z):
        px, py, pz = x - a[0], y - a[1], z - a[2]
        t = np.clip((px * d[0] + py * d[1] + pz * d[2]) / l2, 0, 1)
        return np.sqrt((px - d[0] * t) ** 2 + (py - d[1] * t) ** 2 + (pz - d[2] * t) ** 2) - (ra + (rb - ra) * t)
    return f


def zug(punkte, k=.004):
    """Kette aus Kapseln: punkte = [(ort, halbmesser)]"""
    fs = [kapsel(p[0], q[0], p[1], q[1]) for p, q in zip(punkte, punkte[1:])]
    def f(x, y, z):
        s = fs[0](x, y, z)
        for g in fs[1:]:
            s = smin(s, g(x, y, z), k)
        return s
    return f


def strecke2(px, py, linie):
    """Abstand in der Ebene zu einem Streckenzug und wie weit man darauf ist (0 bis 1)"""
    best, wo = None, None
    n = len(linie) - 1
    for i, (a, b) in enumerate(zip(linie, linie[1:])):
        dx, dy = b[0] - a[0], b[1] - a[1]
        t = np.clip(((px - a[0]) * dx + (py - a[1]) * dy) / (dx * dx + dy * dy + 1e-12), 0, 1)
        d = np.sqrt((px - a[0] - dx * t) ** 2 + (py - a[1] - dy * t) ** 2)
        if best is None:
            best, wo = d, (i + t) / n
        else:
            n_ = d < best
            best, wo = np.where(n_, d, best), np.where(n_, (i + t) / n, wo)
    return best, wo


def rille(px, py, linie, breit, tief, aus=.25):
    """Vertiefung entlang eines Streckenzugs, an den Enden flacher, daneben ein kleiner Wulst"""
    d, t = strecke2(px, py, linie)
    k = np.minimum(1, np.minimum(t, 1 - t) / aus + .15)
    return -tief * k * (np.exp(-(d / breit) ** 2) - .45 * np.exp(-((d - breit * 2.1) / breit) ** 2))


def vernetze(f, lo, hi, h):
    """Fläche f = 0 im Kasten als feines Netz: (Punkte, Dreiecke), Flächen zeigen nach außen."""
    n = [max(4, int(math.ceil((b - a) / h)) + 1) for a, b in zip(lo, hi)]
    ax = [np.float32(a) + np.arange(k, dtype=np.float32) * np.float32(h) for a, k in zip(lo, n)]
    feld = np.empty(n, np.float32)
    scheiben = max(1, int(n[0] * n[1] * n[2] / 1.5e6))
    for teil in np.array_split(np.arange(n[0]), scheiben):
        x, y, z = np.meshgrid(ax[0][teil], ax[1], ax[2], indexing='ij')
        feld[teil] = f(x, y, z)
    # Am Rand des Kastens immer außen, sonst bliebe das Netz offen
    for a in range(3):
        s = [slice(None)] * 3
        for e in (0, -1):
            s[a] = e
            feld[tuple(s)] = np.maximum(feld[tuple(s)], h)
    g = openvdb.FloatGrid(float(h * 3))
    g.copyFromArray(np.clip(feld, -h * 3, h * 3))
    p, d, q = g.convertToPolygons(isovalue=0.0, adaptivity=0.0)
    p = p * h + np.asarray(lo)
    t = [np.asarray(d, np.int64).reshape(-1, 3)]
    if len(q):
        q = np.asarray(q, np.int64)
        t += [q[:, (0, 1, 2)], q[:, (0, 2, 3)]]
    t = np.concatenate(t)
    a, b, c = p[t[:, 0]], p[t[:, 1]], p[t[:, 2]]
    if np.einsum('ij,ij->i', a, np.cross(b, c)).sum() < 0:
        t = t[:, ::-1]
    return p, t


def groesstes(p, t):
    """Nur das größte zusammenhängende Stück, lose Krümel fallen weg"""
    eltern = np.arange(len(p))
    while True:
        m = np.minimum.reduce([eltern[t[:, 0]], eltern[t[:, 1]], eltern[t[:, 2]]])
        neu = eltern.copy()
        for k in range(3):
            np.minimum.at(neu, t[:, k], m)
        neu = neu[neu]
        if (neu == eltern).all():
            break
        eltern = neu
    art, zahl = np.unique(eltern[t[:, 0]], return_counts=True)
    return p, t[eltern[t[:, 0]] == art[zahl.argmax()]]


def grob(p, t, ziel, dicht=None, stark=1.0):
    """Dünnt das feine Netz auf ziel Dreiecke aus, dabei entstehen die Facetten. dicht(x, y, z): 0 bis 1, wo es fein bleiben soll."""
    me = bpy.data.meshes.new('grob')
    me.from_pydata([tuple(q) for q in p], [], [tuple(int(i) for i in q) for q in t])
    ob = bpy.data.objects.new('grob', me)
    bpy.context.scene.collection.objects.link(ob)
    m = ob.modifiers.new('grob', 'DECIMATE')
    m.ratio = min(1.0, ziel / len(t))
    m.use_collapse_triangulate = True
    if dicht is not None:
        g = ob.vertex_groups.new(name='dicht')
        w = np.clip(dicht(p[:, 0], p[:, 1], p[:, 2]), 0, 1)
        for s in range(11):
            wo = np.nonzero(np.round(w * 10) == s)[0]
            if len(wo) and s:
                g.add(wo.tolist(), s / 10, 'REPLACE')
        m.vertex_group = 'dicht'
        m.invert_vertex_group = True
        m.vertex_group_factor = stark
    aus = ob.evaluated_get(bpy.context.evaluated_depsgraph_get())
    n = aus.to_mesh()
    v = np.empty(len(n.vertices) * 3)
    n.vertices.foreach_get('co', v)
    f = [tuple(q.vertices) for q in n.polygons]
    aus.to_mesh_clear()
    bpy.data.objects.remove(ob)
    bpy.data.meshes.remove(me)
    return v.reshape(-1, 3), f


def laengste_kante(p, f):
    return max((np.linalg.norm(p[q[i]] - p[q[i - 1]]) for q in f for i in range(len(q))), default=0.0)


# ---------- Sammler ----------
class Netz(Bau):
    """Wie Bau, dazu je Fläche Stoffklasse und Teil für den Flecken-Shader. Geschlossene Teile richten sich selbst nach außen."""

    def __init__(self):
        super().__init__()
        self.art, self.teil = STANDARD, T_NICHTS
        self.fa, self.fteil = [], []
        self.flach = set()   # wirft keinen Schatten
        self.frei = None     # frei(mitte, farbe) -> Anteil 0 bis 1, um den der eingebackene Schatten schwächer ist

    def als(self, art, teil=T_NICHTS):
        self.art, self.teil = art, teil
        return self

    def _flaeche(self, idx, col, mat='Farbe'):
        super()._flaeche(list(idx), col, mat)
        self.fa.append(self.art)
        self.fteil.append(self.teil)

    def dreiecke(self, ab=0):
        return sum(len(f) - 2 for f in self.f[ab:])

    def richte(self, ab):
        """Dreht die Flächen ab ab nach außen, wenn ihr Rauminhalt negativ ist"""
        o = self.v[self.f[ab][0]] if len(self.f) > ab else None
        s = 0
        for f in self.f[ab:]:
            a = self.v[f[0]] - o
            for i in range(1, len(f) - 1):
                s += a.dot((self.v[f[i]] - o).cross(self.v[f[i + 1]] - o))
        if s < 0:
            for i in range(ab, len(self.f)):
                self.f[i] = list(reversed(self.f[i]))

    def loft(self, *a, **k):
        ab = len(self.f)
        super().loft(*a, **k)
        self.richte(ab)
        return self

    def zacke(self, *a, **k):
        ab = len(self.f)
        super().zacke(*a, **k)
        self.richte(ab)
        return self

    def kugel(self, *a, **k):
        ab = len(self.f)
        super().kugel(*a, **k)
        self.richte(ab)
        return self

    def form(self, netz, farben, gew, toene=None):
        """Nimmt (Punkte, Flächen) auf. farben(mitte, normale) -> (Farbe, Stoffklasse, Teil[, Helligkeit]) oder None für: weg damit."""
        p, f = netz
        ab, abf = len(self.v), len(self.f)
        for q in p:
            self.v.append(Vector(q))
            self.gew.append(gew(Vector(q)) if callable(gew) else ({gew: 1.0} if isinstance(gew, str) else dict(gew or {})))
        alt = self.art, self.teil
        for d in f:
            pts = [self.v[ab + i] for i in d]
            n = (pts[1] - pts[0]).cross(pts[2] - pts[0])
            if n.length < 1e-10:
                continue
            m = sum(pts, Vector()) / len(pts)
            c = farben(m, n.normalized())
            if c is None:
                continue
            self.art, self.teil = c[1], c[2]
            self.t = (c[3] if len(c) > 3 else 1.0) * (toene(m, n.normalized()) if toene else 1.0)
            self._flaeche([ab + i for i in d], c[0])
        self.t = 1.0
        self.art, self.teil = alt
        return abf

    def gitter(self, reihen, gew, col, toene=None, zu=False, umkehren=False, wechsel=True):
        """Offene Fläche aus Punktreihen, jedes Feld in zwei Dreiecken. toene(i, j) -> Helligkeit. zu: Reihen geschlossen."""
        idx = []
        for r in reihen:
            idx.append([self._punkt(q, gew(Vector(q)) if callable(gew) else gew) for q in r])
        n = len(idx[0])
        for i in range(len(idx) - 1):
            for j in range(n if zu else n - 1):
                k = (j + 1) % n
                q = [idx[i][j], idx[i][k], idx[i + 1][k], idx[i + 1][j]]
                if umkehren:
                    q.reverse()
                t = toene(i, j) if toene else 1.0
                paare = ((q[0], q[1], q[2]), (q[0], q[2], q[3])) if (i + j) % 2 or not wechsel else ((q[0], q[1], q[3]), (q[1], q[2], q[3]))
                c = col(i, j) if callable(col) else col
                for s, d in enumerate(paare):
                    self.t = t * (1.015 if s else .985)
                    self._flaeche(list(d), c)
        self.t = 1.0
        return idx

    def zeige_nach(self, ab, nach):
        """Dreht jede Fläche ab ab so, dass sie nach außen zeigt. nach: Richtung oder Funktion des Orts"""
        for i in range(ab, len(self.f)):
            q = [self.v[k] for k in self.f[i]]
            n = Vector()
            for k in range(1, len(q) - 1):
                n += (q[k] - q[0]).cross(q[k + 1] - q[0])
            if n.dot(Vector(nach(sum(q, Vector()) / len(q)) if callable(nach) else nach)) < 0:
                self.f[i] = list(reversed(self.f[i]))

    def deckel(self, idx, col, nach):
        """Schließt eine Reihe Ecken mit einem Fächer um ihre Mitte"""
        m = sum((self.v[i] for i in idx), Vector()) / len(idx)
        o = self._punkt(m, self.gew[idx[0]])
        for a, b in zip(idx, idx[1:] + idx[:1]):
            n = (self.v[b] - self.v[a]).cross(m - self.v[a])
            self._flaeche([a, b, o] if n.dot(Vector(nach)) > 0 else [b, a, o], col)

    def nimm(self, n):
        """Hängt ein anderes Netz an"""
        ab = len(self.v)
        self.v += [q.copy() for q in n.v]
        self.gew += n.gew
        self.f += [[i + ab for i in f] for f in n.f]
        for a in ('ff', 'fm', 'ft', 'fa', 'fteil'):
            getattr(self, a).extend(getattr(n, a))
        self.flach |= {i + ab for i in n.flach}
        for name, wege in n.formen.items():
            self.formen.setdefault(name, {}).update({i + ab: w for i, w in wege.items()})
        return self

    # ---------- Ausgabe ----------
    def objekt(self, name, weite=.11, kraft=.62, streuung=.045, saat=1, oben=.07, flecken=False, form='uv', schatten_von=()):
        """Netz mit Vertexfarben, je Fläche einem Ton nach Richtung und Schatten in Falten und Fugen.
        flecken: gleich für den Flecken-Shader aufbereitet (Orte in den Texturkoordinaten, Helligkeit im Alpha, nasser Fleck eingeschnitten)."""
        v = [tuple(q) for q in self.v]
        fest = [f for f in self.f if not all(i in self.flach for i in f)]
        for n in schatten_von:
            ab = len(v)
            v += [tuple(q) for q in n.v]
            fest += [[i + ab for i in f] for f in n.f if not all(i in n.flach for i in f)]
        baum = BVHTree.FromPolygons(v, fest)
        zufall = random.Random(saat)
        ton = []
        for f, t, c in zip(self.f, self.ft, self.ff):
            p = [self.v[i] for i in f]
            n = Vector()
            for i in range(1, len(p) - 1):
                n += (p[i] - p[0]).cross(p[i + 1] - p[0])
            m = sum(p, Vector()) / len(p)
            if n.length < 1e-12:
                ton.append(t)
                continue
            n.normalize()
            u = n.orthogonal().normalized()
            w = n.cross(u)
            start = m + n * .0012
            dunkel = 0.0
            nach = 1.0 - (self.frei(m, c) if self.frei else 0.0)
            for r in RICHTUNGEN if nach > .02 else ():
                d = u * r.x + w * r.y + n * r.z
                _, q, _, weg = baum.ray_cast(start, d, weite)
                if weg is not None and not (weg < .004 and q.dot(d) > 0):
                    dunkel += 1 - weg / weite * .75
            h = t * (1 - kraft * nach * min(1.0, dunkel / len(RICHTUNGEN) * 1.25)) * (1 + oben * max(-1.0, min(1.0, n.z * .9 - n.y * .35)))
            ton.append(max(.12, min(HELL, h * (1 + zufall.uniform(-streuung, streuung)))))
        return self._schreibe(name, ton, flecken)

    def _schreibe(self, name, ton, flecken):
        ecken, flaechen, werte = [], [], []
        if flecken:
            ecken, flaechen, werte, urs = self._mit_flecken(ton)
        else:
            urs = [((i, 1.0),) for i in range(len(self.v))]
            ecken = self.v
            for f, c, t, a, m in zip(self.f, self.ff, ton, self.fa, self.fm):
                flaechen.append(f)
                werte.append((c, [(t, 1 - KENNUNG - a)] * len(f), None, m))
        me = bpy.data.meshes.new(name)
        me.from_pydata([tuple(q) for q in ecken], [], flaechen)
        namen = list(dict.fromkeys(w[3] for w in werte))
        for n in namen:
            me.materials.append(material(n))
        me.polygons.foreach_set('material_index', [namen.index(w[3]) for w in werte])
        ca = me.color_attributes.new('Farbe', 'FLOAT_COLOR', 'CORNER')
        uv = me.uv_layers.new(name='UV')
        uv2 = me.uv_layers.new(name='UV2') if flecken else None
        farben, u1, u2 = [], [], []
        for f, w in zip(flaechen, werte):
            for k in range(len(f)):
                farben += w[0]
                u1 += w[1][k]
                if flecken:
                    u2 += w[2][k]
        ca.data.foreach_set('color', farben)
        uv.data.foreach_set('uv', u1)
        if flecken:
            uv2.data.foreach_set('uv', u2)
        ob = bpy.data.objects.new(name, me)
        bpy.context.scene.collection.objects.link(ob)
        if self.formen:
            ob.shape_key_add(name='Basis', from_mix=False)
            for n, wege in self.formen.items():
                k = ob.shape_key_add(name=n, from_mix=False)
                k.value = 0.0
                for i, u in enumerate(urs):
                    weg = Vector()
                    for j, a in u:
                        if j in wege:
                            weg += wege[j] * a
                    if weg.length > 1e-6:
                        k.data[i].co = Vector(ecken[i]) + weg
        gruppen = {}
        for i, u in enumerate(urs):
            g = {}
            for j, a in u:
                for n, w in self.gew[j].items():
                    g[n] = g.get(n, 0) + w * a
            beste = sorted(g.items(), key=lambda q: -q[1])[:4]
            s = sum(w for _, w in beste) or 1
            for n, w in beste:
                if w / s > .004:
                    gruppen.setdefault(n, []).append((i, w / s))
        for n, liste in gruppen.items():
            g = ob.vertex_groups.new(name=n)
            for i, w in liste:
                g.add([i], w, 'REPLACE')
        return ob

    def _mit_flecken(self, ton):
        """Jede Fläche in eigene Dreiecke. UV trägt x und y am stehenden Modell, UV2 z und das Teil, bei der Hose steht in UV der nasse Fleck."""
        ecken, flaechen, werte, urs = [], [], [], []
        for f, c, t, a, teil, mat in zip(self.f, self.ff, ton, self.fa, self.fteil, self.fm):
            c = (*c[:3], min(1.0, t / HELL))
            nr = teil if teil else 10 + a
            stuecke = []
            if teil == T_HOSE:
                stuecke = nasser_fleck([(self.v[i], ((i, 1.0),)) for i in f])
            else:
                stuecke = [([(self.v[i], ((i, 1.0),)) for i in f], None)]
            for vieleck, nass in stuecke:
                for k in range(1, len(vieleck) - 1):
                    drei = (vieleck[0], vieleck[k], vieleck[k + 1])
                    ab = len(ecken)
                    u1, u2 = [], []
                    for q, u in drei:
                        ecken.append(q)
                        urs.append(u)
                        # Godot: x bleibt, y ist die Höhe, z zeigt nach vorn. Die zweite Texturkoordinate dreht der Export um
                        u1.append(nass and (nass[0], 1 - nass[1]) or (q.x, 1 - q.z))
                        u2.append((-q.y, 1 - nr))
                    flaechen.append([ab, ab + 1, ab + 2])
                    werte.append((c, u1, u2, 'Flecken' if mat == 'Farbe' else mat))
        return ecken, flaechen, werte, urs


# ---------- Der nasse Fleck, dieselben Maße wie skripte/fistus/hosenfleck.gd ----------
SCHRITT, KNIE, SAUM = (.86, 0.0, .11, .05), (.48, .036, .12, .5), (.05, .052, .06, 1.0)
OBEN, RAND, BAENDER, ZACKE, TROCKEN = .93, .015, 14, .006, 2.0


def _an(y, s):
    lerp = lambda a, b, t: a + (b - a) * max(0, min(1, t))
    if y >= KNIE[0]:
        return lerp(KNIE[s], SCHRITT[s], (y - KNIE[0]) / (SCHRITT[0] - KNIE[0]))
    return lerp(SAUM[s], KNIE[s], (y - SAUM[0]) / (KNIE[0] - SAUM[0]))


def _teile(p, mass):
    """Teilt ein Vieleck: (wo mass >= 0 ist, der Rest). Ecken sind (Ort, ((Ursprung, Anteil), ...))"""
    ja, nein = [], []
    for i, a in enumerate(p):
        b = p[(i + 1) % len(p)]
        ma, mb = mass(a[0]), mass(b[0])
        if ma >= 0:
            ja.append(a)
        if ma <= 0:
            nein.append(a)
        if ma * mb < 0:
            t = ma / (ma - mb)
            z = (a[0].lerp(b[0], t), tuple((i_, w * (1 - t)) for i_, w in a[1]) + tuple((i_, w * t) for i_, w in b[1]))
            ja.append(z)
            nein.append(z)
    return ja if len(ja) > 2 else [], nein if len(nein) > 2 else []


def nasser_fleck(p):
    # Was ganz im Fleck oder ganz daneben liegt, bleibt ein Stück und wird auf einmal nass
    zs, xs = [q[0].z for q in p], [q[0].x for q in p]
    rand = [_an(z, 1) + _an(z, 2) for z in zs]
    if min(zs) > OBEN + RAND or min(xs) > 0 < min(x - r for x, r in zip(xs, rand)) - RAND - ZACKE or max(xs) < 0 < min(-x - r for x, r in zip(xs, rand)) - RAND - ZACKE:
        return [(p, (TROCKEN, 0))]
    if max(zs) < OBEN and min(zs) > SAUM[0] and min(r - abs(x) for x, r in zip(xs, rand)) > ZACKE + .002:
        return [(p, (_an(sum(zs) / len(zs), 3), 0.0))]
    aus = []
    for v in (1, -1):
        rest = _teile(p, lambda q: q.x * v)[0]
        if rest and min(q[0].x * v for q in rest) > .19:
            aus.append((rest, (TROCKEN, 0)))
            continue
        hoch = OBEN + RAND
        for b in range(BAENDER + 1):
            if not rest:
                break
            tief = OBEN if b == 0 else OBEN - (OBEN - SAUM[0]) * b / BAENDER
            if b == 0:
                drueber, rest = _teile(rest, lambda q: q.z - hoch)
                if drueber:
                    aus.append((drueber, (TROCKEN, 0)))
            stueck, rest = _teile(rest, lambda q: q.z - tief)
            if stueck:
                ab = _an((hoch + tief) / 2, 3)
                zo = ZACKE if b % 2 == 0 else -ZACKE
                kante = lambda y: _an(y, 1) + _an(y, 2) + (-zo + 2 * zo * (y - tief) / (hoch - tief))
                innen, aussen = _teile(stueck, lambda q: kante(q.z) - q.x * v)
                rand, trocken = _teile(aussen, lambda q: kante(q.z) + RAND - q.x * v) if aussen else ([], [])
                for s, w in ((innen, (ab, 1.0 if b == 0 else 0.0)), (rand, (ab, 1.0)), (trocken, (TROCKEN, 0))):
                    if s:
                        aus.append((s, w))
            hoch = tief
        if rest:
            aus.append((rest, (TROCKEN, 0)))
    return aus


# ---------- Was auf einer fertigen Fläche liegt ----------
class Grund:
    """Fertige Facetten als Unterlage: Nähte, Taschen und Flecken legen sich darauf und erben Ort und Gewichte."""

    def __init__(self, b, ab=0, bis=None):
        self.b = b
        self.f = [list(f) for f in b.f[ab:bis]]
        self.baum = BVHTree.FromPolygons([tuple(q) for q in b.v], self.f)

    def strahl(self, von, nach, weit=.6):
        """Trifft die Fläche von außen: (Ort, Normale) oder None"""
        o, n, i, _ = self.baum.ray_cast(Vector(von), Vector(nach).normalized(), weit)
        return (o, n) if o is not None else None

    def nah(self, p):
        o, n, i, _ = self.baum.find_nearest(Vector(p))
        return o, n

    def gew(self, p):
        o, n, i, _ = self.baum.find_nearest(Vector(p))
        f = self.f[i]
        w = poly_3d_calc([self.b.v[k] for k in f], o)
        g = {}
        for k, a in zip(f, w):
            for name, x in self.b.gew[k].items():
                g[name] = g.get(name, 0) + x * max(0, a)
        return g

    def weg(self, punkte, schritt=.012):
        """Streckenzug auf der Fläche: punkte = [(Ort, Normale)] werden dicht nachgelegt"""
        aus = []
        for (a, na), (c, nc) in zip(punkte, punkte[1:]):
            n = max(1, round((c - a).length / schritt))
            for i in range(n):
                t = i / n
                p, q = a.lerp(c, t), na.lerp(nc, t).normalized()
                tr = self.strahl(p + q * .012, -q, .03)
                aus.append(tr if tr and tr[1].dot(q) > .2 else (p, q))
        aus.append(punkte[-1])
        return aus

    def naht(self, punkte, breit, hoch, col, t=1.0, schritt=.012, spitz=False, sprung=0, stich=None, hebt=.0004):
        """Aufliegender Streifen mit schrägen Flanken. stich=(Länge, Lücke): einzelne Stiche. sprung > 0: jedes wievielte Stück fehlt."""
        punkte = [q for q in punkte if q]
        if len(punkte) < 2:
            return
        w = self.weg(punkte, schritt)
        b = self.b
        if stich:
            lang, luecke = stich
            strecke, nxt, liste, lauf = 0.0, 0.0, [], None
            for (a, na), (c, nc) in zip(w, w[1:]):
                l = (c - a).length
                while nxt < strecke + l:
                    p = a.lerp(c, (nxt - strecke) / l)
                    if lauf is None:
                        lauf = (p, na)
                        nxt += lang
                    else:
                        liste.append([lauf, (p, na)])
                        lauf = None
                        nxt += luecke
                strecke += l
            for s in liste:
                self._streifen(s, breit, hoch, col, t, False, hebt)
            return
        self._streifen(w, breit, hoch, col, t, spitz, hebt)

    def _streifen(self, w, breit, hoch, col, t, spitz, hebt=.0004):
        b = self.b
        reihen = []
        ab = len(b.v)
        for i, (p, n) in enumerate(w):
            d = (w[min(len(w) - 1, i + 1)][0] - w[max(0, i - 1)][0])
            if d.length < 1e-7:
                continue
            q = d.normalized().cross(n).normalized()
            k = .25 if spitz and i in (0, len(w) - 1) else 1
            g = self.gew(p)
            br = breit / 2 * k
            reihen.append([b._punkt(p - q * br - n * .0010, g), b._punkt(p - q * br * .55 + n * (hoch + hebt), g), b._punkt(p + q * br * .55 + n * (hoch + hebt), g), b._punkt(p + q * br - n * .0010, g)])
        for r, s in zip(reihen, reihen[1:]):
            for j, f in enumerate((.86, 1.05, .92)):
                b.t = t * f
                b._flaeche([r[j], s[j], s[j + 1], r[j + 1]], col)
        b.t = 1.0
        if hoch < .0025:
            b.flach.update(range(ab, len(b.v)))

    def fleck(self, p, n, r, col, ecken=6, saat=1, t=1.0, hebt=.0011, streck=1.0, art=None, teil=None):
        """Eckiger Fleck, der sich der Fläche anschmiegt"""
        z = random.Random(saat)
        b = self.b
        n = Vector(n).normalized()
        u = n.orthogonal().normalized()
        u = Matrix.Rotation(z.uniform(0, 6.28), 3, n) @ u
        w = n.cross(u)
        alt = b.art, b.teil
        b.art, b.teil = (b.art if art is None else art), (b.teil if teil is None else teil)
        ab = len(b.v)
        def lege(q):
            tr = self.strahl(q + n * .025, -n, .06)
            return (tr[0] + tr[1] * hebt) if tr else q + n * hebt
        o = b._punkt(lege(Vector(p)), self.gew(p))
        rand = []
        for i in range(ecken):
            a = math.tau * i / ecken
            q = Vector(p) + (u * math.cos(a) * streck + w * math.sin(a)) * r * z.uniform(.62, 1.15)
            q = lege(q)
            rand.append(b._punkt(q, self.gew(q)))
        for i in range(ecken):
            b.t = t * z.uniform(.94, 1.06)
            b._flaeche([o, rand[i], rand[(i + 1) % ecken]], col)
        b.t = 1.0
        b.flach.update(range(ab, len(b.v)))
        b.art, b.teil = alt

    def scheibe(self, p, n, r, hoch, col, ecken=8, loecher=0, lochfarbe='#4a4238', art=None):
        """Knopf oder Niete: Rand mit Fase, vertiefte Mitte, wahlweise Löcher mit Faden"""
        b = self.b
        g = self.gew(p)
        n = Vector(n).normalized()
        u = n.orthogonal().normalized()
        w = n.cross(u)
        p = Vector(p)
        ring = lambda rr, h: [b._punkt(p + (u * math.cos(math.tau * i / ecken) + w * math.sin(math.tau * i / ecken)) * rr + n * h, g) for i in range(ecken)]
        a, c, d, e = ring(r, -.001), ring(r, hoch * .6), ring(r * .86, hoch), ring(r * .66, hoch * .72)
        for r1, r2, t in ((a, c, .82), (c, d, 1.12), (d, e, .86)):
            for i in range(ecken):
                k = (i + 1) % ecken
                b.t = t * (1.05 if i % 2 else .97)
                b._flaeche([r1[i], r1[k], r2[k], r2[i]], col)
        b.t = 1.0
        o = b._punkt(p + n * hoch * .72, g)
        for i in range(ecken):
            b._flaeche([e[i], e[(i + 1) % ecken], o], col)
        if loecher:
            for sx, sy in ((1, 1), (-1, 1), (-1, -1), (1, -1)):
                m = p + (u * sx + w * sy) * r * .22 + n * (hoch * .72 + .0003)
                b.t = 1.0
                b.plaettchen([m + (u * x + w * y) * r * .11 for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1))], n, lochfarbe, g)
        b.t = 1.0


def runde(b, ringe, col, n=8, zu=True, toene=None, schief=0.0):
    """Schlauch aus Ringen (mitte, achse u, achse v, ru, rv, gewicht[, farbe]), richtet sich selbst nach außen"""
    abf = len(b.f)
    reihen = []
    for r in ringe:
        m, u, v, ru, rv, g = r[:6]
        reihen.append([b._punkt(Vector(m) + Vector(u) * ru * math.cos(math.tau * (i + schief) / n) + Vector(v) * rv * math.sin(math.tau * (i + schief) / n), g(Vector(m)) if callable(g) else g) for i in range(n)])
    for i in range(len(reihen) - 1):
        c = ringe[i][6] if len(ringe[i]) > 6 else col
        for j in range(n):
            k = (j + 1) % n
            b.t = toene(i, j) if toene else 1.0
            q = [reihen[i][j], reihen[i][k], reihen[i + 1][k], reihen[i + 1][j]]
            for d in ((q[0], q[1], q[2]), (q[0], q[2], q[3])) if (i + j) % 2 else ((q[0], q[1], q[3]), (q[1], q[2], q[3])):
                b._flaeche(list(d), c)
    b.t = 1.0
    if zu:
        b._flaeche(list(reversed(reihen[0])), ringe[0][6] if len(ringe[0]) > 6 else col)
        b._flaeche(list(reihen[-1]), ringe[-1][6] if len(ringe[-1]) > 6 else col)
    b.richte(abf)
    return reihen


def platte(b, umriss, dick, nach, col, g=None, fase=.0, t=1.0, hinten=True):
    """Umriss (Punkte in einer Ebene oder leicht gebogen) mit Dicke in Richtung nach, Kanten auf Wunsch gebrochen"""
    n = Vector(nach).normalized()
    p = [Vector(q) for q in umriss]
    m = sum(p, Vector()) / len(p)
    abf = len(b.f)
    gw = (lambda q: g(q)) if callable(g) else (lambda q: g)
    a = [b._punkt(q, gw(q)) for q in p]
    c = [b._punkt(q + n * (dick - fase), gw(q)) for q in p]
    e = [b._punkt(q + (m - q).normalized() * fase + n * dick, gw(q)) for q in p] if fase else c
    k = len(p)
    for i in range(k):
        j = (i + 1) % k
        b.t = t * .84
        b._flaeche([a[i], a[j], c[j], c[i]], col)
        if fase:
            b.t = t * 1.08
            b._flaeche([c[i], c[j], e[j], e[i]], col)
    b.t = t
    b._flaeche(list(e), col)
    if hinten:
        b.t = t * .7
        b._flaeche(list(reversed(a)), col)
    b.t = 1.0
    b.richte(abf)
