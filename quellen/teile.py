"""Körperteile, die sich alle Figuren teilen: Augen, Ohren, Mund, Haarkeile, Schuhe, Stoffröhren."""
import math, random
from mathutils import Vector, Matrix
from mathutils.noise import noise
from bau import *


def mischen(a, b, t):
    p, q = (tuple(int(h.lstrip('#')[i:i + 2], 16) for i in (0, 2, 4)) for h in (a, b))
    return '#%02x%02x%02x' % tuple(round(x + (y - x) * t) for x, y in zip(p, q))


def ton(c, f):
    r, g, b, a = farbe(c) if isinstance(c, str) else c
    return (min(1, r * f), min(1, g * f), min(1, b * f), a)


def rot(*teile):
    """rot('y', 30, 'z', -20): nacheinander um Achsen der Figur drehen (Grad)."""
    R = Matrix.Identity(3)
    for a, w in zip(teile[::2], teile[1::2]):
        R = Matrix.Rotation(math.radians(w), 3, a.upper()) @ R
    return R


def knittern(b, ab, tiefe, takt=26.0, achse=None):
    """Schiebt die Punkte ab ab nach innen und außen, damit Stoff nicht wie ein Rohr aussieht. achse(p) -> Punkt auf der Mitte."""
    for i in range(ab, len(b.v)):
        p = b.v[i]
        m = achse(p) if achse else Vector((0, 0, p.z))
        d = p - m
        if d.length > 1e-5:
            b.v[i] = p + d.normalized() * tiefe * max(-1, min(1, 1.7 * noise(p * takt)))


def rohr(b, ringe, col, u, v, n=10, toene=None, enden=True, drehung=0.0):
    """Schlauch: (mitte, ru, rv, gewicht[, helligkeit[, farbe]]). toene: Helligkeit je Ecke."""
    reihen = []
    for r in ringe:
        m = Vector(r[0])
        reihen.append([b._punkt(m + u * r[1] * math.cos(math.tau * (i + .5) / n + drehung) + v * r[2] * math.sin(math.tau * (i + .5) / n + drehung), r[3]) for i in range(n)])
    for i in range(len(reihen) - 1):
        for j in range(n):
            k = (j + 1) % n
            b.t = (ringe[i][4] if len(ringe[i]) > 4 else 1.0) * (toene[j % len(toene)] if toene else 1.0)
            b._flaeche([reihen[i][j], reihen[i][k], reihen[i + 1][k], reihen[i + 1][j]], ringe[i][5] if len(ringe[i]) > 5 else col, 'Farbe')
    b.t = 1.0
    if enden:
        b._flaeche(list(reversed(reihen[0])), ringe[0][5] if len(ringe[0]) > 5 else col, 'Farbe')
        b._flaeche(list(reihen[-1]), ringe[-1][5] if len(ringe[-1]) > 5 else col, 'Farbe')
    return reihen


def strich(b, punkte, breite, nach, col, g=None, t=1.0, spitz=True):
    """Flacher Strich aus einzelnen Vierecken durch die Punkte, zu den Enden schmaler. Für Falten, Adern und Nähte."""
    p = [Vector(q) for q in punkte]
    n = Vector(nach).normalized()
    kanten = []
    for i, q in enumerate(p):
        d = (p[min(len(p) - 1, i + 1)] - p[max(0, i - 1)]).normalized()
        s = d.cross(n).normalized() * breite / 2 * (.25 if spitz and i in (0, len(p) - 1) else 1)
        kanten.append((q + s, q - s))
    b.t = t
    for i in range(len(p) - 1):
        gw = g(p[i]) if callable(g) else g
        b.plaettchen([kanten[i][0], kanten[i][1], kanten[i + 1][1], kanten[i + 1][0]], n, col, gw)
    b.t = 1.0


def schale(b, m, r, reihen, farben, g, x0=0.0, x1=1.0, n=6, skal=(1, 1, 1), toene=None, zu=None):
    """Lid oder Tränensack: Kugelstreifen um die Querachse. reihen: (Höhe in Grad, 0 vorn, 90 oben; Halbmesser in r).
    zu: dieselben Reihen bei geschlossenem Auge."""
    idx = []
    def ort(grad, f, i):
        a = math.radians(grad)
        w = math.pi * (x0 + (x1 - x0) * i / n)
        q = 1 + (f - 1) * max(0, math.sin(w)) ** .7 if f > 1.1 else f
        return m + Vector((math.cos(w) * q * skal[0], -math.sin(w) * math.cos(a) * q * skal[1], math.sin(w) * math.sin(a) * q * skal[2])) * r
    for k, (grad, f) in enumerate(reihen):
        idx.append([b._punkt(ort(grad, f, i), g) for i in range(n + 1)])
        if zu:
            for i in range(n + 1):
                b.forme('lid_zu', idx[-1][i], ort(*zu[k], i) - ort(grad, f, i))
    for i in range(len(idx) - 1):
        for j in range(n):
            b.t = toene[i] if toene else 1.0
            b._flaeche([idx[i][j], idx[i][j + 1], idx[i + 1][j + 1], idx[i + 1][j]], farben[i], 'Farbe')
    b.t = 1.0


def auge(b, m, r, weiss, iris, blick=(0, 0), g=None, gross=.62, pupille=.40, seg=10, ringe=6, glanz=True, ecken=8):
    """Augapfel mit aufgesetzter Iris und Pupille. blick: Grad nach +x und nach oben."""
    ab = len(b.v)
    b.kugel(m, r, weiss, g, seg, ringe)
    R = Matrix.Rotation(math.radians(blick[0]), 3, 'Z') @ Matrix.Rotation(math.radians(-blick[1]), 3, 'X')
    def scheibe(f, hoch, col, versatz=(0, 0)):
        a = math.asin(min(.98, f))
        o = b._punkt(m + R @ Vector((versatz[0] * r, -r * (1.0 + hoch), versatz[1] * r)), g)
        rand = [b._punkt(m + R @ Vector((math.cos(w) * math.sin(a) + versatz[0], -math.cos(a) - hoch, math.sin(w) * math.sin(a) + versatz[1])) * r, g) for w in (math.tau * (i + .5) / ecken for i in range(ecken))]
        # geschlossen, damit die Vorderseite sicher vorn ist
        h = b._punkt(m + R @ Vector((0, -r * .5, 0)), g)
        for i in range(ecken):
            b._flaeche([rand[i], rand[(i + 1) % ecken], o], col, 'Farbe')
            b._flaeche([rand[(i + 1) % ecken], rand[i], h], col, 'Farbe')
    if iris and gross > pupille + .03:
        scheibe(gross, .02, iris)
    scheibe(pupille, .045, '#141014')
    if glanz:
        q = m + R @ Vector((.22 * r, -r * 1.10, .24 * r))
        s = r * .13
        b.plaettchen([q + Vector((-s, 0, -s)), q + Vector((s, 0, -s)), q + Vector((s, 0, s)), q + Vector((-s, 0, s))], (0, -1, 0), '#ffffff', g)
    b.glas.update(range(ab, len(b.v)))
    for i in range(ab, len(b.v)):  # weicht zurück, damit das kantige Lid nichts durchlässt
        b.forme('lid_zu', i, (0, r * .30, 0))


def ohr(b, v, m, h, haut, g, ab=.30, gross=1.0):
    """Abstehendes Ohr: Muschel mit dunkler Höhle und Läppchen."""
    m = Vector(m)
    R = Matrix.Rotation(math.radians(v * (90 - 60 * ab)), 3, 'Z')
    # Umriss in der Ebene (nach hinten, nach oben), dazu die Dicke
    um = ((-.10, -.50), (.22, -.36), (.44, .05), (.40, .38), (.12, .52), (-.18, .40), (-.24, .0))
    def p(x, z, d):
        return m + R @ Vector((v * d * gross, 0, 0)) + Vector((v * (.30 + ab) * max(0, x + .24) * h * .75, (x + .24) * h * .80, z * h)) * gross + Vector((v * d, 0, 0))
    a = [b._punkt(p(x, z, .004), g) for x, z in um]
    i_ = [b._punkt(p(x * .58 + .02, z * .60 + .03, .0065), g) for x, z in um]
    h_ = [b._punkt(p(x * .8 - .10, z * .8, -.016), g) for x, z in um]
    tief = b._punkt(p(.02, .02, -.002), g)
    n = len(um)
    for i in range(n):
        k = (i + 1) % n
        b.t = 1.06
        b._flaeche([a[i], a[k], i_[k], i_[i]], haut, 'Farbe')
        b.t = .60
        b._flaeche([i_[i], i_[k], tief], haut, 'Farbe')
        b.t = .86
        b._flaeche([a[k], a[i], h_[i], h_[k]], haut, 'Farbe')
    b.t = 1.0
    b._flaeche(list(h_), haut, 'Farbe')


def keil(b, q, r, laenge, breit, dick, col, g=None, biegung=(0, 0, 0), quer=None, t=1.0):
    """Dicker Haarkeil in zwei Stücken, biegt sich zur Spitze hin."""
    q, r = Vector(q), Vector(r).normalized()
    s = (Vector(quer) if quer else r.cross(Z if abs(r.z) < .9 else Y))
    s = (s - r * s.dot(r)).normalized()
    n = s.cross(r)
    if n.dot(Vector((q.x, q.y - .01, q.z - 1.74))) < 0:
        n = -n
    bi = Vector(biegung)
    m = q + r * laenge * .45 + bi * laenge * .25
    e = q + r * laenge + bi * laenge
    A = [b._punkt(q + s * breit * x + n * dick * y, g) for x, y in ((-1, -.5), (1, -.5), (.55, .75), (-.55, .75))]
    B = [b._punkt(m + s * breit * .74 * x + n * dick * .8 * y, g) for x, y in ((-1, -.5), (1, -.5), (.5, .8), (-.5, .8))]
    o = b._punkt(e, g)
    for i, f in enumerate((.70, .86, 1.12, .94)):
        k = (i + 1) % 4
        b.t = t * f
        b._flaeche([A[i], A[k], B[k], B[i]], col, 'Farbe')
        b.t = t * f * 1.06
        b._flaeche([B[i], B[k], o], col, 'Farbe')
    b.t = 1.0


def schuh(b, v, g, col, sohle, art='turn', gr=1.0, br=1.0, akzent=None, senkel='#d9d2c4', fx=.115, offen=False):
    """Schuh aus Sohle, Oberteil, Kappe, Zunge und Schnürung. art: turn, leder, stiefel."""
    x = v * fx
    P = lambda dx, y, z: Vector((x + dx * br * gr, .012 + (y - .012) * gr, z))
    # Sohle: vorn leicht hoch, Mitte schmaler, hinten Absatz
    um = ((.030, .088), (.043, .050), (.042, -.020), (.053, -.110), (.036, -.168))
    um = [(a, y) for a, y in um] + [(-a, y) for a, y in reversed(um)]
    hoch = .026 if art == 'turn' else .022 if art == 'leder' else .034
    def zs(y):
        return max(0, (-y - .13)) * .22
    u = [b._punkt(P(a * .96, y, zs(y)), g) for a, y in um]
    o = [b._punkt(P(a * 1.03, y * 1.01, hoch + zs(y) * .8), g) for a, y in um]
    n = len(um)
    for i in range(n):
        k = (i + 1) % n
        b.t = 1.0 if i % 2 else .86
        b._flaeche([u[i], u[k], o[k], o[i]], sohle, 'Farbe')
    b.t = .7
    b._flaeche(list(reversed(u)), sohle, 'Farbe')
    b.t = .8
    b._flaeche(list(o), sohle, 'Farbe')
    # Oberteil: Querschnitte von der Ferse zur Spitze (y, halbe Breite, Höhe)
    hs = {'turn': ((.086, .024, .070), (.066, .038, .098), (.020, .040, .112), (-.026, .042, .100), (-.076, .047, .070), (-.120, .049, .054), (-.168, .026, .036)),
          'leder': ((.084, .024, .066), (.066, .037, .088), (.020, .039, .104), (-.026, .041, .092), (-.076, .045, .065), (-.118, .047, .054), (-.170, .028, .040)),
          'stiefel': ((.084, .030, .150), (.066, .042, .156), (.020, .046, .158), (-.030, .046, .112), (-.076, .049, .080), (-.120, .052, .065), (-.170, .032, .050))}[art]
    reihen = []
    for y, w, h in hs:
        reihen.append([b._punkt(P(a * w, y, hoch * .8 + (h - hoch * .8) * c + zs(y)), g) for a, c in ((1, 0), (1.0, .50), (.50, 1), (-.50, 1), (-1.0, .50), (-1, 0))])
    for i in range(len(reihen) - 1):
        for j in range(5):
            c = col
            b.t = (.90, 1.02, 1.12, 1.02, .90)[j]
            if akzent and (i >= 4 and art == 'turn' or i in (2, 3) and j in (0, 4) and art == 'turn' or i == 0 and j in (1, 3)):
                c = akzent
            if art == 'leder' and i >= 4:
                b.t *= 1.25
            if art == 'stiefel' and i >= 4:
                b.t *= 1.18
            b._flaeche([reihen[i][j], reihen[i][j + 1], reihen[i + 1][j + 1], reihen[i + 1][j]], c, 'Farbe')
    b.t = 1.0
    b._flaeche(list(reversed(reihen[0])), col, 'Farbe')
    b._flaeche(list(reihen[-1]), akzent if akzent and art == 'turn' else col, 'Farbe')
    b.t = .45
    b.plaettchen([b.v[reihen[k][j]] + Vector((0, 0, .002)) for k, j in ((0, 2), (0, 3), (2, 3), (2, 2))], Z, col, g)
    b.t = 1.0
    # Schnürung über dem Spann
    for i in range(3 if art != 'stiefel' else 4):
        y = -.028 - i * .017 if art != 'stiefel' else -.018 - i * .019
        z = {'turn': .1035, 'leder': .0955, 'stiefel': .128}[art] - i * ({'turn': .0115, 'leder': .0105, 'stiefel': .0145}[art])
        s = (-1) ** i
        b.plaettchen([P(-.023, y - .003 * s, z - .001), P(.023, y + .003 * s, z - .001), P(.023, y + .003 * s - .006, z - .004), P(-.023, y - .003 * s - .006, z - .004)], (0, -.5, 1), senkel, g)
    if offen:
        for q in (1, -1):
            strich(b, [P(q * .012, -.030, .108), P(q * .034, -.046, .100), P(q * .058, -.044, .060), P(q * .070, -.060, .012)], .006, (q * .6, -.3, 1), senkel, g, spitz=False)
