"""Werkzeug für Handgegenstände: wie Bau, dazu Stoffklasse je Fläche, Aufdruck um Walzen, Schläuche, Glasbruch und Kondenstropfen.

Oben ist +z, vorn ist -y (im Spiel +z). Helligkeit und Stoffklasse stehen wie bei den Figuren in der Texturkoordinate, siehe fein.py.
"""
import math, random
from bau import *
from fein import KENNUNG, RICHTUNGEN, STANDARD, METALL, LACK, LEDER, STOFF, HAUT, HOLZ, GLAS, NASS, GUMMI, HAAR, PUTZ
from mathutils.bvhtree import BVHTree

TAU_ = math.tau


def sp(x, y, z):
    """Ort in Spielkoordinaten (y nach oben, vorn +z)"""
    return Vector((x, -z, y))


def ton(hexwert, um):
    """Heller (um > 0) oder dunkler, wie lightened und darkened im Spiel"""
    h = hexwert.lstrip('#')
    c = [int(h[i:i + 2], 16) for i in (0, 2, 4)]
    c = [v + (255 - v) * um if um > 0 else v * (1 + um) for v in c]
    return '#%02x%02x%02x' % tuple(max(0, min(255, round(v))) for v in c)


def dreh_um(achse, grad):
    return Matrix.Rotation(math.radians(grad), 3, achse)


def richte(d):
    """Drehung, die +z in die Richtung d legt"""
    return Vector(d).normalized().to_track_quat('Z', 'Y').to_matrix()


def halbmesser(profil):
    """Halbmesser zu jeder Höhe eines Profils, das nach oben läuft"""
    p = sorted((q[0], q[1]) for q in profil)

    def r(z):
        if z <= p[0][0]:
            return p[0][1]
        for a, c in zip(p, p[1:]):
            if z <= c[0]:
                return a[1] + (c[1] - a[1]) * (z - a[0]) / max(1e-9, c[0] - a[0])
        return p[-1][1]
    return r


def kreis(r, n, dreh=0, ry=None):
    return [(math.cos(TAU_ * i / n + dreh) * r, math.sin(TAU_ * i / n + dreh) * (ry or r)) for i in range(n)]


def eckig(x, y, f):
    """Rechteck mit gebrochenen Ecken, halbe Kantenlängen"""
    return [(x, y - f), (x - f, y), (-x + f, y), (-x, y - f), (-x, -y + f), (-x + f, -y), (x - f, -y), (x, -y + f)]


class Kram(Bau):
    def __init__(self, saat=1):
        super().__init__()
        self.s, self.fs, self.flach = STANDARD, [], set()
        self.z = random.Random(saat)

    def _flaeche(self, idx, col, mat):
        super()._flaeche(idx, col, mat)
        self.fs.append(self.s)

    def aus(self, stoff):
        self.s = stoff
        return self

    # --- Grundkörper ---------------------------------------------------------

    def ringe(self, reihen, farben, mat='Farbe', unten=True, oben=True, zu=False):
        """Verbindet gleich lange Punktringe. farben: eine Farbe oder je Abschnitt eine"""
        n = len(reihen[0])
        idx = [[self._punkt(q, None) for q in r] for r in reihen]
        paare = list(zip(idx, idx[1:])) + ([(idx[-1], idx[0])] if zu else [])
        c = (lambda i: farben) if isinstance(farben, str) else (lambda i: farben[min(i, len(farben) - 1)])
        for i, (a, e) in enumerate(paare):
            for j in range(n):
                k = (j + 1) % n
                self._flaeche([a[j], a[k], e[k], e[j]], c(i), mat)
        if not zu and unten:
            self._flaeche(idx[0][::-1], c(0), mat)
        if not zu and oben:
            self._flaeche(idx[-1], c(len(paare)), mat)
        return self

    def dreh(self, profil, col, n=10, mat='Farbe', m=(0, 0, 0), R=None, oben=True, unten=True, zu=False, platt=(1, 1), welle=None):
        """Drehkörper aus (Höhe, Halbmesser[, Farbe]). welle(winkel, höhe) verändert den Halbmesser."""
        m, R = Vector(m), R or Matrix.Identity(3)
        reihen = []
        for p in profil:
            ring = []
            for i in range(n):
                w = TAU_ * (i + .5) / n
                r = p[1] * (welle(w, p[0]) if welle else 1)
                ring.append(m + R @ Vector((math.cos(w) * r * platt[0], math.sin(w) * r * platt[1], p[0])))
            reihen.append(ring)
        return self.ringe(reihen, [p[2] if len(p) > 2 and p[2] else col for p in profil], mat, unten, oben, zu)

    def zahnrad(self, profil, zaehne, col, mat='Farbe', m=(0, 0, 0), R=None, oben=True, unten=True):
        """Wie dreh, aber mit gezacktem Rand: (Höhe, außen, innen[, Farbe])"""
        m, R = Vector(m), R or Matrix.Identity(3)
        reihen = [[m + R @ Vector((math.cos(math.pi * i / zaehne) * p[1 + i % 2], math.sin(math.pi * i / zaehne) * p[1 + i % 2], p[0])) for i in range(2 * zaehne)] for p in profil]
        return self.ringe(reihen, [p[3] if len(p) > 3 else col for p in profil], mat, unten, oben)

    def rohr(self, weg, r, col, n=6, mat='Farbe', zu=False, oben=True, unten=True):
        """Schlauch entlang eines Wegs ohne Lücken in den Knicken. r: eine Dicke oder je Punkt eine, col ebenso"""
        p = [Vector(q) for q in weg]
        dick = r if isinstance(r, (list, tuple)) else [r] * len(p)
        reihen, u = [], None
        for i, q in enumerate(p):
            if zu:
                d = (p[(i + 1) % len(p)] - p[i - 1]).normalized()
            else:
                d = ((p[i + 1] - q).normalized() if i + 1 < len(p) else Vector()) + ((q - p[i - 1]).normalized() if i else Vector())
                d.normalize()
            u = d.orthogonal() if u is None else u - d * u.dot(d)
            u.normalize()
            v = d.cross(u)
            reihen.append([q + (u * math.cos(TAU_ * j / n) + v * math.sin(TAU_ * j / n)) * dick[i] for j in range(n)])
        return self.ringe(reihen, col, mat, unten, oben, zu)

    def scheibe(self, umriss, dick, col, m=(0, 0, 0), R=None, fase=0.0, rand=None, mat='Farbe'):
        """Brett mit beliebigem Umriss in der Ebene x, y von R, Unterseite bei m, Kanten um fase gebrochen"""
        m, R = Vector(m), R or Matrix.Identity(3)
        p = [Vector((q[0], q[1])) for q in umriss]
        if sum(a.x * c.y - c.x * a.y for a, c in zip(p, p[1:] + p[:1])) < 0:
            p.reverse()
        nah = []
        for i, q in enumerate(p):
            a, c = (q - p[i - 1]).normalized(), (p[(i + 1) % len(p)] - q).normalized()
            n = Vector((a.y + c.y, -a.x - c.x))
            n = n.normalized() / max(.35, math.sqrt(max(0.0, (1 + a.dot(c)) / 2))) if n.length > 1e-6 else Vector((a.y, -a.x))
            nah.append(q - n * fase)
        ring = lambda pts, z: [m + R @ Vector((q.x, q.y, z)) for q in pts]
        rand = rand or col
        if fase:
            return self.ringe([ring(nah, 0), ring(p, fase), ring(p, dick - fase), ring(nah, dick)], [rand, rand, col, col], mat)
        return self.ringe([ring(p, 0), ring(p, dick)], [rand, col], mat)

    def klotz(self, m, g, col, fase=.0, R=None, spitz=(1, 1), mat='Farbe'):
        """Kasten um seine Mitte, ringsum gefast"""
        m, R = Vector(m), R or Matrix.Identity(3)
        x, y, h = g[0] / 2, g[1] / 2, g[2]
        f = min(fase, min(g) * .45)
        if f <= 0:
            return self.kasten(m, g, col, rot=R, spitz=spitz, mat=mat)
        lagen = [(0, f, 1), (f, 0, 1), (h - f, 0, 0), (h, f, 0)]
        reihen = []
        for z, e, u in lagen:
            t = z / h
            sx, sy = 1 + (spitz[0] - 1) * t, 1 + (spitz[1] - 1) * t
            reihen.append([m + R @ Vector((q[0], q[1], z - h / 2)) for q in eckig(x * sx - e, y * sy - e, f)])
        return self.ringe(reihen, col, mat)

    def klumpen(self, m, r, col, seg=7, lagen=5, wirr=.12, skal=(1, 1, 1), R=None, mat='Farbe'):
        """Unregelmäßiger Brocken"""
        ab = len(self.v)
        self.kugel(m, r, col, None, seg, lagen, mat, skal, R)
        m = Vector(m)
        for i in range(ab, len(self.v)):
            self.v[i] = m + (self.v[i] - m) * (1 + self.z.uniform(-wirr, wirr))
        return self

    def lege(self, ab, M=None, R=None, m=(0, 0, 0), s=(1, 1, 1)):
        """Verschiebt, dreht und streckt alles, was seit Ecke ab dazukam"""
        R, m = R or Matrix.Identity(3), Vector(m)
        for i in range(ab, len(self.v)):
            q = self.v[i]
            self.v[i] = m + R @ Vector((q.x * s[0], q.y * s[1], q.z * s[2]))
        return self

    def einpassen(self, tief, hoch, ab=0):
        """Streckt alles seit ab in den Kasten von tief bis hoch, so bleiben die alten Maße"""
        v = self.v[ab:]
        a = [min(q[i] for q in v) for i in range(3)]
        e = [max(q[i] for q in v) for i in range(3)]
        for q in v:
            for i in range(3):
                q[i] = tief[i] + (q[i] - a[i]) * (hoch[i] - tief[i]) / max(1e-9, e[i] - a[i])
        return self

    # --- Aufdruck und Oberfläche ----------------------------------------------

    def blatt(self, punkte, nach, col, mat='Farbe'):
        self.plaettchen(punkte, nach, col, mat=mat)
        return self

    def aufdruck(self, umriss, m, R, col, hub=.0004, mat='Farbe'):
        """Flache Fläche in der Ebene x, y von R"""
        m = Vector(m)
        return self.blatt([m + R @ Vector((x, y, hub)) for x, y in umriss], R @ Z, col, mat)

    def wickel(self, umriss, r, n, col, mitte=-90, hub=.0004, z=0.0, mat='Farbe'):
        """Aufdruck (Bogenlänge, Höhe) genau auf den Flächen einer n-eckigen Walze. r: Zahl oder Funktion der Höhe. Der Umriss muss gewölbt sein."""
        rr = r if callable(r) else (lambda _z: r)
        grund = rr(z + sum(p[1] for p in umriss) / len(umriss))
        p = [(math.radians(mitte) + x / grund, y + z) for x, y in umriss]
        schritt = TAU_ / n
        k = math.floor(min(q[0] for q in p) / schritt - .5)
        while (k + .5) * schritt < max(q[0] for q in p):
            a0, a1 = (k + .5) * schritt, (k + 1.5) * schritt
            k += 1
            teil = self._schneide(self._schneide(p, a0, 1), a1, -1)
            if len(teil) < 3 or max(q[0] for q in teil) - min(q[0] for q in teil) < 1e-5:
                continue
            punkte = []
            for w, h in teil:
                t = (w - a0) / schritt
                e = [Vector((math.cos(a), math.sin(a), 0)) * (rr(h) + hub) for a in (a0, a1)]
                punkte.append(e[0].lerp(e[1], t) + Z * h)
            self.blatt(punkte, (math.cos((a0 + a1) / 2), math.sin((a0 + a1) / 2), 0), col, mat)
        return self

    @staticmethod
    def _schneide(p, grenze, seite):
        neu = []
        for i, q in enumerate(p):
            v = p[i - 1]
            dq, dv = (q[0] - grenze) * seite, (v[0] - grenze) * seite
            if (dq > 0) != (dv > 0):
                t = dv / (dv - dq)
                neu.append((grenze, v[1] + (q[1] - v[1]) * t))
            if dq > 0:
                neu.append(q)
        return neu

    def zeilen(self, breiten, hoehe, abstand, r, n, col, mitte=-90, z=0.0, hub=.0004):
        """Kleingedrucktes als Striche"""
        for i, b in enumerate(breiten):
            self.wickel([(-b / 2, -hoehe / 2), (b / 2, -hoehe / 2), (b / 2, hoehe / 2), (-b / 2, hoehe / 2)], r, n, col, mitte, hub, z - i * abstand)
        return self

    def strichcode(self, breit, hoch, r, n, col, mitte=90, z=0.0, hub=.0005):
        x = -breit / 2
        while x < breit / 2:
            b = breit * self.z.choice((.03, .05, .08))
            self.wickel([(x, 0), (x + b, 0), (x + b, hoch), (x, hoch)], r, n, col, mitte, hub, z)
            x += b + breit * self.z.choice((.05, .08))
        return self

    def tropfen(self, r, n, anzahl, z0, z1, gross=.0016, col='#dff2ff', mat='Farbe', lauf=.25):
        """Kondenswasser auf einer n-eckigen Walze, einige sind ein Stück heruntergelaufen"""
        rr = r if callable(r) else (lambda _z: r)
        alt = self.s
        self.s = NASS
        for _ in range(anzahl):
            k = self.z.randrange(n)
            a = [TAU_ * (k + .5 + i) / n for i in (0, 1)]
            nach = Vector((math.cos(sum(a) / 2), math.sin(sum(a) / 2), 0))
            quer = Vector((-nach.y, nach.x, 0))
            h = self.z.uniform(z0, z1)
            g = gross * self.z.uniform(.6, 1.35)
            m = Vector((math.cos(a[0]), math.sin(a[0]), 0)).lerp(Vector((math.cos(a[1]), math.sin(a[1]), 0)), self.z.uniform(.14, .86)) * rr(h) + Z * h
            lang = g * (4.5 if self.z.random() < lauf else 1.5)
            ab = len(self.v)
            rand = [self._punkt(m + quer * x * g + Z * y + nach * .0001, None) for x, y in ((0, lang), (-.75, g * .35), (-.7, -g * .5), (0, -g), (.7, -g * .5), (.75, g * .35))]
            s = self._punkt(m + nach * g * .75 - Z * g * .2, None)
            for i in range(6):
                self._flaeche([rand[i], rand[(i + 1) % 6], s], col, mat)
            self.flach.update(range(ab, len(self.v)))
        self.s = alt
        return self

    # --- Glasbruch --------------------------------------------------------------

    def bruch(self, profil, dick, n, tiefen, zone, col, kante, mat='Glas', innen=None, stufen=2):
        """Rest eines Gefäßes mit echter Glasdicke. profil läuft vom Bruch bis zum Rand, tiefen: Höhe der Bruchkante je Spalte,
        ab zone ist das Glas heil. Die Bruchfläche bekommt die Farbe kante."""
        r = halbmesser(profil)
        heil = [p for p in profil if p[0] > zone]
        aussen, drinnen = [], []
        for i in range(stufen):
            t = i / stufen
            ring, ri = [], []
            for j in range(n):
                w = TAU_ * (j + .5) / n
                z = tiefen[j] + (zone - tiefen[j]) * t
                a, zi = r(z), z + (dick * self.z.uniform(.2, 1.1) if i == 0 else 0)
                ring.append(Vector((math.cos(w) * a, math.sin(w) * a, z)))
                a = max(.001, r(zi) - dick)
                ri.append(Vector((math.cos(w) * a, math.sin(w) * a, zi)))
            aussen.append(ring)
            drinnen.append(ri)
        for p in [(zone, r(zone))] + heil:
            for liste, a in ((aussen, p[1]), (drinnen, max(.001, p[1] - dick))):
                liste.append([Vector((math.cos(TAU_ * (j + .5) / n) * a, math.sin(TAU_ * (j + .5) / n) * a, p[0])) for j in range(n)])
        reihen = aussen + drinnen[::-1]
        farben = [col] * len(aussen) + [innen or col] * (len(drinnen) - 1) + [kante]
        return self.ringe(reihen, farben, mat, zu=True)

    # --- Fertigstellen ------------------------------------------------------------

    def objekt(self, name, weite=.03, kraft=.55, streuung=.04, oben=.05):
        """Legt Stoffklasse und gebackene Schatten je Fläche ab"""
        ob = super().objekt(name)
        me = ob.data
        zu = [list(p.vertices) for p in me.polygons if self.fm[p.index] != 'Glas' and not all(i in self.flach for i in p.vertices)]
        baum = BVHTree.FromPolygons([v.co for v in me.vertices], zu) if zu else None
        uv = me.uv_layers.new(name='UV')
        zufall = random.Random(len(self.f))
        for p, t in zip(me.polygons, self.ft):
            n = p.normal
            u = n.orthogonal().normalized()
            v = n.cross(u)
            start, dunkel = p.center + n * weite * .02, 0.0
            if baum and self.fm[p.index] == 'Farbe':
                for r in RICHTUNGEN[::2]:
                    d = u * r.x + v * r.y + n * r.z
                    _, q, _, weg = baum.ray_cast(start, d, weite)
                    if weg is not None and q.dot(d) < 0:
                        dunkel += 1 - weg / weite * .75
            f = t * (1 - kraft * min(1.0, dunkel / 14 * 1.2)) * (1 + oben * (n.z * .8 - n.y * .4)) * (1 + zufall.uniform(-streuung, streuung))
            for li in p.loop_indices:
                uv.data[li].uv = (max(.15, min(1.5, f)), 1 - KENNUNG - self.fs[p.index])
        return ob

    def nur(self, mat):
        """Kopie mit den Flächen eines Materials"""
        b, neu = Kram(), {}
        for f, c, m, t, s in zip(self.f, self.ff, self.fm, self.ft, self.fs):
            if m != mat:
                continue
            for i in f:
                if i not in neu:
                    neu[i] = b._punkt(self.v[i], None)
                    if i in self.flach:
                        b.flach.add(neu[i])
            b.t, b.s = t, s
            b._flaeche([neu[i] for i in f], c, m)
        return b

    def getrennt(self, name, **wie):
        """Je Material ein Netz, wie Kulisse.netze(): name__matt, name__hell, name__glas"""
        for mat, kurz in (('Farbe', 'matt'), ('Leuchten', 'hell'), ('Glas', 'glas')):
            b = self.nur(mat)
            if b.f:
                b.objekt('%s__%s' % (name, kurz), **wie)

    def zahl(self):
        return sum(len(f) - 2 for f in self.f)
