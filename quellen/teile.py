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


def sanft_(t):
    t = max(0.0, min(1.0, t))
    return t * t * (3 - 2 * t)


def glocke_(x, m, b):
    return math.exp(-((x - m) / b) ** 2)


def kurve(z, stufen):
    """Wie weich in figuren.py, aber ohne flache Stellen an den Stützpunkten: glatte Kurve durch [(z, Wert oder Tupel)]."""
    if z <= stufen[0][0]:
        return stufen[0][1]
    if z >= stufen[-1][0]:
        return stufen[-1][1]
    i = next(i for i in range(len(stufen) - 1) if z <= stufen[i + 1][0])
    (a, va), (b, vb) = stufen[i], stufen[i + 1]
    vor, nach = stufen[i - 1] if i else None, stufen[i + 2] if i + 2 < len(stufen) else None
    h = b - a
    t = (z - a) / h
    def eine(p, q, o, n):
        m = (q - p) / h
        # Steigung an den Stützpunkten gebremst, damit nichts überschwingt
        def steil(x, y, l):
            if x * y <= 0:
                return 0.0
            return 2 * x * y / (x + y)
        s0 = steil((p - o) / (a - vor[0]), m, h) if vor else m
        s1 = steil(m, (n - q) / (nach[0] - b), h) if nach else m
        return p * (2 * t ** 3 - 3 * t * t + 1) + s0 * h * (t ** 3 - 2 * t * t + t) + q * (3 * t * t - 2 * t ** 3) + s1 * h * (t ** 3 - t * t)
    if isinstance(va, tuple):
        return tuple(eine(p, q, vor[1][k] if vor else p, nach[1][k] if nach else q) for k, (p, q) in enumerate(zip(va, vb)))
    return eine(va, vb, vor[1] if vor else va, nach[1] if nach else vb)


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
    """Augapfel mit aufgesetzter Iris, dunklem Irisrand, Strahlen und Pupille. blick: Grad nach +x und nach oben."""
    ab = len(b.v)
    b.kugel(m, r, weiss, g, seg, ringe)
    R = Matrix.Rotation(math.radians(blick[0]), 3, 'Z') @ Matrix.Rotation(math.radians(-blick[1]), 3, 'X')
    def scheibe(f, hoch, col, versatz=(0, 0), strahlen=0.0):
        a = math.asin(min(.98, f))
        o = b._punkt(m + R @ Vector((versatz[0] * r, -r * (1.0 + hoch), versatz[1] * r)), g)
        rand = [b._punkt(m + R @ Vector((math.cos(w) * math.sin(a) + versatz[0], -math.cos(a) - hoch, math.sin(w) * math.sin(a) + versatz[1])) * r, g) for w in (math.tau * (i + .5) / ecken for i in range(ecken))]
        # geschlossen, damit die Vorderseite sicher vorn ist
        h = b._punkt(m + R @ Vector((0, -r * .5, 0)), g)
        for i in range(ecken):
            b.t = 1 + strahlen * (-1) ** i
            b._flaeche([rand[i], rand[(i + 1) % ecken], o], col, 'Farbe')
            b._flaeche([rand[(i + 1) % ecken], rand[i], h], col, 'Farbe')
        b.t = 1.0
    if iris and gross > pupille + .03:
        if ecken >= 8:
            scheibe(gross, .014, mischen(iris, '#000000', .55) if isinstance(iris, str) else iris)
            scheibe(gross * .86, .026, iris, strahlen=.16)
        else:
            scheibe(gross, .02, iris)
    scheibe(pupille, .045, '#141014')
    if glanz:
        for dx, dz, k in ((.22, .24, .13), (-.20, -.18, .06)) if ecken >= 8 else ((.22, .24, .13),):
            q = m + R @ Vector((dx * r, -r * 1.10, dz * r))
            s = r * k
            b.plaettchen([q + Vector((-s, 0, -s)), q + Vector((s, 0, -s)), q + Vector((s, 0, s)), q + Vector((-s, 0, s))], (0, -1, 0), '#ffffff', g)
    b.glas.update(range(ab, len(b.v)))
    for i in range(ab, len(b.v)):  # weicht zurück, damit das kantige Lid nichts durchlässt
        b.forme('lid_zu', i, (0, r * .30, 0))


# ---------- Bausteine mit Form: Schläuche, Finger, Falten ----------

def glieder(b, punkte, radien, seite, col, g, n=6, toene=None, farben=None, kappen=(True, True), ringtoene=None):
    """Schlauch durch punkte, der sich an jedem Punkt in die Winkelhalbierende legt: Finger, Zehen, Schlaufen, Bügel.
    seite: Richtung quer dazu, bleibt über die ganze Länge gleich. radien je Punkt: r oder (quer, hoch).
    Liefert die Ecken je Ring, Ecke 0 liegt oben (seite x Laufrichtung)."""
    p = [Vector(q) for q in punkte]
    s0 = Vector(seite).normalized()
    reihen = []
    for i, q in enumerate(p):
        e = (p[i] - p[i - 1]).normalized() if i else (p[1] - p[0]).normalized()
        a = (p[i + 1] - p[i]).normalized() if i < len(p) - 1 else e
        t = e + a
        t = t.normalized() if t.length > .2 else a
        s = (s0 - t * s0.dot(t)).normalized()
        u = t.cross(s)
        # An der Ecke wird der Ring länger, sonst knickt der Schlauch ein
        lang = min(1.3, 1 / max(.5, t.dot(a)))
        rq, rh = radien[i] if isinstance(radien[i], tuple) else (radien[i], radien[i])
        gw = g[i] if isinstance(g, list) else g
        reihen.append([b._punkt(q + u * math.cos(math.tau * j / n) * rh * lang + s * math.sin(math.tau * j / n) * rq, gw) for j in range(n)])
    for i in range(len(reihen) - 1):
        c = farben[i] if farben else col
        for j in range(n):
            k = (j + 1) % n
            b.t = (toene[j % len(toene)] if toene else 1.0) * (ringtoene[i] if ringtoene else 1.0)
            b._flaeche([reihen[i][j], reihen[i][k], reihen[i + 1][k], reihen[i + 1][j]], c, 'Farbe')
    b.t = 1.0
    if kappen[0]:
        b._flaeche(list(reversed(reihen[0])), farben[0] if farben else col, 'Farbe')
    if kappen[1]:
        b._flaeche(list(reihen[-1]), farben[-1] if farben else col, 'Farbe')
    return reihen


def finger(b, wurzel, richtung, seite, winkel, laengen, r, haut, g, nagel=None, rot_=None, n=6, spitz=.62):
    """Finger aus drei Gliedern (Daumen: zwei) mit dicken Gelenken, Hautfalten und Nagel.
    winkel: Beugung je Glied in Grad, zählt von Glied zu Glied zusammen. seite: Achse, um die er sich beugt."""
    a, s = Vector(richtung).normalized(), Vector(seite).normalized()
    n = min(n, 5) if b.knapp else n
    p, w = Vector(wurzel), 0.0
    punkte, radien, toene, ende = [p - a * r * .9], [(r * .98, r * 1.0)], [], None
    dirs = []
    for i, (dw, l) in enumerate(zip(winkel, laengen)):
        w += dw
        d = (Matrix.Rotation(math.radians(w), 3, s) @ a).normalized()
        k = 1 - .11 * i
        letzt = i == len(laengen) - 1
        dick = 1.05 if i == 0 else 1.03
        if i == 0:
            punkte.append(p + d * r * .25)
            radien.append((r * 1.05, r * 1.12))
        else:
            punkte += [p - dirs[-1] * r * .42, p + d * r * .42]
            radien += [(r * k * 1.08, r * k * 1.10), (r * k * 1.04, r * k * 1.04)]
        if letzt:
            punkte += [p + d * l * .58, p + d * l * .90, p + d * l]
            radien += [(r * k * .96, r * k * .90), (r * k * .80, r * k * .66), (r * k * spitz * .72, r * k * spitz * .50)]
            ende = (p, d, l, r * k)
        else:
            punkte.append(p + d * l * .52)
            radien.append((r * k * .92, r * k * .90))
        dirs.append(d)
        p = p + d * l
    reihen = glieder(b, punkte, radien, s, haut, g, n, (.97, .90, .82, .86, .94, 1.06) if n == 6 else (1.04, .92, .82, .88, 1.0))
    # Falten über den Gelenken, der Knöchel leicht gerötet
    q = Vector(wurzel)
    for i in range(1, len(laengen)):
        q = q + dirs[i - 1] * laengen[i - 1]
        auf = (dirs[i - 1] + dirs[i]).normalized()
        auf = (auf.cross(s) if auf.cross(s).dot(a.cross(s)) > -.2 else auf.cross(s)).normalized()
        k = r * (1 - .11 * i)
        h = k * 1.10 * min(1.3, 1 / max(.5, auf.cross(s).normalized().dot(dirs[i]))) if auf.cross(s).length > .1 else k
        t = (dirs[i - 1] + dirs[i]).normalized()
        for x in (-.22, .22):
            m = q - auf * -1 * k * 1.09 + t * k * x
            b.t = .74
            b.plaettchen([m - s * k * .62 - t * k * .07, m + s * k * .62 - t * k * .07, m + s * k * .50 + t * k * .07, m - s * k * .50 + t * k * .07], auf, rot_ or haut, g)
            b.t = 1.0
    if nagel and ende:
        q, d, l, k = ende
        u = d.cross(s).normalized()
        A, B = q + d * l * .46, q + d * l * .93
        hoch = lambda x: u * k * (.90 - .34 * x)
        rand = [A - s * k * .60 + hoch(0), A + s * k * .60 + hoch(0), B + s * k * .54 + hoch(1), B - s * k * .54 + hoch(1)]
        oben = [x + u * k * .12 for x in (rand[0].lerp(rand[2], .10), rand[1].lerp(rand[3], .10), rand[2].lerp(rand[0], .02), rand[3].lerp(rand[1], .02))]
        for i in range(4):
            j = (i + 1) % 4
            b.t = .80
            b.plaettchen([rand[i], rand[j], oben[j], oben[i]], u + (rand[i] + rand[j] - A - B) * 20, nagel if i == 2 else haut, g)
        b.t = 1.06
        b.plaettchen(oben, u, nagel, g)
        b.t = 1.0
    return reihen


def stoffrohr(b, ringe, col, u, v, n=12, falte=0.0, toene=None, enden=True, dreh=0.0, schraeg=.35):
    """Ärmel oder Hosenbein mit Knickfalten. ringe wie rohr: (mitte, ru, rv, gewicht[, ton[, farbe[, falte]]]).
    Ringe mit falte > 0 wechseln zwischen Grat und Tal, der Grat läuft schräg um den Schlauch."""
    achse = u.cross(v).normalized()
    reihen = []
    for i, r in enumerate(ringe):
        m, f = Vector(r[0]), (r[6] if len(r) > 6 and r[6] is not None else falte)
        z = (-1) ** i
        ps = []
        for j in range(n):
            w = math.tau * (j + .5) / n + dreh
            # Grat und Tal tauschen um den Schlauch herum die Seite, dazu etwas Zufall je Ecke
            k = f * (z * (.62 + .38 * math.cos(2 * w + i * 1.3)) + .45 * math.sin(3 * w + i * 2.1))
            ps.append(b._punkt(m + u * (r[1] + k) * math.cos(w) + v * (r[2] + k) * math.sin(w) + achse * f * schraeg * 3 * math.sin(w + i * 1.7), r[3]))
        reihen.append(ps)
    for i in range(len(reihen) - 1):
        for j in range(n):
            k = (j + 1) % n
            t = (ringe[i][4] if len(ringe[i]) > 4 and ringe[i][4] else 1.0) * (toene[j % len(toene)] if toene else 1.0)
            c = ringe[i][5] if len(ringe[i]) > 5 and ringe[i][5] is not None else col
            viereck(b, [reihen[i][j], reihen[i][k], reihen[i + 1][k], reihen[i + 1][j]], c, t)
    if enden:
        b.t = .5
        b._flaeche(list(reversed(reihen[0])), ringe[0][5] if len(ringe[0]) > 5 and ringe[0][5] is not None else col, 'Farbe')
        b._flaeche(list(reihen[-1]), ringe[-1][5] if len(ringe[-1]) > 5 and ringe[-1][5] is not None else col, 'Farbe')
    b.t = 1.0
    return reihen


def weichform(b, ringe, col, u=X, v=Y, n=20, stufen=3, rille=0.0, eckig=.80, unten=True, oben=True, rau=0.0, nr=0, toene=None):
    """Wie b.loft, aber rund und fein: ringe (mitte, ru, rv, knochen) sind nur Stützstellen, dazwischen läuft eine glatte Kurve.
    rille: Tiefe der Längsrillen (Haar, Stoffbahnen), rau: kleine Beulen."""
    def gw(g):
        return {g: 1.0} if isinstance(g, str) else dict(g or {})
    st = [(i, (*Vector(r[0]), r[1], r[2])) for i, r in enumerate(ringe)]
    zahl = (len(ringe) - 1) * stufen + 1
    e = lambda x: math.copysign(abs(x) ** eckig, x)
    reihen, zufall = [], random.Random(nr * 31 + len(ringe))
    furche = [zufall.uniform(.4, 1.0) * (1 if j % 2 else -1) for j in range(n)]
    farbton = [zufall.uniform(.90, 1.06) for _ in range(n)]
    for k in range(zahl):
        s = k / stufen
        i = min(len(ringe) - 2, int(s))
        x, y, z, ru, rv = kurve(s, st)
        a, c, q = gw(ringe[i][3]), gw(ringe[i + 1][3]), s - i
        g = {w: a.get(w, 0) * (1 - q) + c.get(w, 0) * q for w in set(a) | set(c)}
        g = {w: x_ for w, x_ in g.items() if x_ > .004}
        m = Vector((x, y, z))
        r = []
        for j in range(n):
            w = math.tau * (j + .5) / n
            d = rille * furche[j] * min(1, 2.5 * min(k, zahl - 1 - k) / zahl + .3)
            p = m + u * (e(math.cos(w)) * (ru + d)) + v * (e(math.sin(w)) * (rv + d))
            if rau:
                p += (p - m).normalized() * rau * noise(p * 26.0 + Vector((nr * 2.3, 0, 0)))
            r.append(b._punkt(p, g))
        reihen.append(r)
    for i in range(zahl - 1):
        for j in range(n):
            k = (j + 1) % n
            t = (toene[j % len(toene)] if toene else 1.0)
            if rille:
                t *= farbton[j] * (1.07 if furche[j] < 0 else .90)
            viereck(b, [reihen[i][j], reihen[i][k], reihen[i + 1][k], reihen[i + 1][j]], col, t, .025)
    if unten:
        b.t = .7
        b._flaeche(list(reversed(reihen[0])), col, 'Farbe')
    if oben:
        b.t = 1.0
        b._flaeche(list(reihen[-1]), col, 'Farbe')
    b.t = 1.0
    return reihen


def bueschel(b, q, richtung, laenge, breit, dick, col, g=None, biegung=(0, 0, 0), zahl=3, quer=None, faecher=.35, saat=0):
    """Haarbüschel aus einzelnen spitzen Strähnen, die von einer Wurzel aus auffächern. biegung: Weg der Spitze, Anteil der Länge."""
    q, r = Vector(q), Vector(richtung).normalized()
    s = Vector(quer) if quer else r.cross(Z)
    if s.length < .05:
        s = r.cross(Y)
    s = (s - r * s.dot(r)).normalized()
    n = s.cross(r).normalized()
    zufall = random.Random(saat * 13 + int(abs(q.x * 900 + q.y * 700 + q.z * 500)))
    for i in range(zahl):
        a = (i - (zahl - 1) / 2) / max(1, (zahl - 1) / 2) if zahl > 1 else 0
        l = laenge * zufall.uniform(.78, 1.06) * (1 - .14 * abs(a))
        d = (r + s * a * faecher * breit / max(.02, laenge) * 1.6 + n * zufall.uniform(-.05, .05)).normalized()
        w = q + s * a * breit * .33 + n * dick * (.20 - .20 * abs(a))
        c = ton(col, zufall.uniform(.82, 1.22)) if zahl > 1 else col
        k = breit / zahl * .86
        stufen = ((0, 1.0, .5), (.36, 1.05, .52), (.72, .66, .34), (1.0, .08, .06)) if not b.knapp else ((0, 1.0, .5), (.55, .94, .48), (1.0, .08, .06))
        p = [w + d * l * t + Vector(biegung) * l * t * t for t, _, _ in stufen]
        glieder(b, p, [(k * x, dick * y) for _, x, y in stufen], s, c, g, 4, (1.12, .86, .74, .98), kappen=(False, False))


def viereck(b, q, col, t=1.0, streu=.035):
    """Viereck aus zwei Dreiecken entlang der kürzeren Diagonale, jedes mit eigenem Ton. Fast ebene bleiben ganz."""
    p = [b.v[i] for i in q]
    n = (p[1] - p[0]).cross(p[2] - p[0])
    schief = abs((p[3] - p[0]).dot(n.normalized())) if n.length > 1e-9 else 1
    if schief < .0006:
        b.t = t
        b._flaeche(list(q), col, 'Farbe')
        b.t = 1.0
        return
    teile = ((0, 1, 2), (0, 2, 3)) if (p[0] - p[2]).length < (p[1] - p[3]).length else ((0, 1, 3), (1, 2, 3))
    for i, e in enumerate(teile):
        b.t = t * (1 + (streu if i else -streu))
        b._flaeche([q[k] for k in e], col, 'Farbe')
    b.t = 1.0


def lappen(b, reihen, nach, col, g=None, t=1.0, toene=None):
    """Offenes Stück Haut oder Stoff aus Punktreihen, jede Fläche sicher zur Seite nach gedreht. nach: Vektor oder nach(mitte)."""
    for i in range(len(reihen) - 1):
        for j in range(len(reihen[i]) - 1):
            q = [reihen[i][j], reihen[i][j + 1], reihen[i + 1][j + 1], reihen[i + 1][j]]
            m = (q[0] + q[1] + q[2] + q[3]) / 4
            b.t = t * (toene[i] if toene else 1.0)
            b.plaettchen(q, nach(m) if callable(nach) else nach, col[i] if isinstance(col, (list, tuple)) and not isinstance(col[0], float) else col, g(m) if callable(g) else g)
    b.t = 1.0


# ---------- Kleinteile an der Kleidung. m: Ort, R: Drehung mit x quer, y nach oben, z vom Körper weg ----------

def naht(b, punkte, nach, col, g=None, stich=.009, breit=.0026, t=1.0, luecke=.45):
    """Gestrichelte Steppnaht durch punkte. nach: Richtung vom Körper weg oder nach(punkt)."""
    if getattr(b, 'menge', False):
        return
    p = [Vector(q) for q in punkte]
    ganz = sum((c - a).length for a, c in zip(p, p[1:]))
    stich *= 1.9 if b.knapp else 1.35
    zahl = max(1, round(ganz / stich))
    def ort(l):
        for a, c in zip(p, p[1:]):
            d = (c - a).length
            if l <= d or c is p[-1]:
                return a.lerp(c, min(1, l / d) if d else 0)
            l -= d
    for i in range(zahl):
        a, c = ort(ganz * i / zahl), ort(ganz * (i + 1 - luecke) / zahl)
        n = nach(a) if callable(nach) else Vector(nach)
        s = (c - a).cross(n)
        if s.length < 1e-9:
            continue
        s = s.normalized() * breit / 2
        b.t = t
        b.plaettchen([a + s, a - s, c - s, c + s], n, col, g(a) if callable(g) else g)
    b.t = 1.0


def knopf(b, m, R, r, col, g=None, loecher=4, faden='#4a4038', dick=.32):
    """Knopf mit Wulst am Rand, Mulde und Löchern"""
    m = Vector(m)
    if getattr(b, 'menge', False):
        b.plaettchen([m + R @ Vector((math.cos(math.tau * i / 6) * r, math.sin(math.tau * i / 6) * r, r * dick)) for i in range(6)], R @ Z, col, g)
        return b
    kreis = lambda k, z: [b._punkt(m + R @ Vector((math.cos(math.tau * (i + .5) / 8) * r * k, math.sin(math.tau * (i + .5) / 8) * r * k, z * r)), g) for i in range(8)]
    a, o, i_ = kreis(1.0, -.1), kreis(.94, dick), kreis(.62, dick * .72)
    for i in range(8):
        k = (i + 1) % 8
        for x, y, t in ((a, o, .72), (o, i_, 1.12)):
            b.t = t
            b._flaeche([x[i], x[k], y[k], y[i]], col, 'Farbe')
    b.t = .92
    b._flaeche(list(i_), col, 'Farbe')
    b.t = .6
    b._flaeche(list(reversed(a)), col, 'Farbe')
    b.t = 1.0
    for i in range(loecher):
        w = math.tau * (i + .5) / loecher
        q = m + R @ Vector((math.cos(w) * r * .27, math.sin(w) * r * .27, r * dick * .80))
        d = r * .13
        b.plaettchen([q + R @ Vector((x * d, y * d, 0)) for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1))], R @ Z, faden, g)
    return b


def tasche(b, m, R, br, ho, col, g=None, klappe=True, knopf_=None, faden=None, dick=.007, spitz=True, t=.86):
    """Aufgesetzte Tasche: Beutel mit Kante, unten spitz oder gerade, Klappe mit Knopf und Steppnaht."""
    m = Vector(m)
    P = lambda x, y, z: m + R @ Vector((x * br / 2, y * ho / 2, z))
    um = ((-1, 1), (-1.0, -.62), (-.62 if spitz else -.86, -1 if spitz else -.94), (.62 if spitz else .86, -1 if spitz else -.94), (1.0, -.62), (1, 1)) if not spitz else ((-1, 1), (-1, -.66), (0, -1.05), (1, -.66), (1, 1))
    innen = [(x * .88, y * .90 + .02) for x, y in um]
    a, o = [b._punkt(P(x, y, -.004), g) for x, y in um], [b._punkt(P(x, y, dick), g) for x, y in innen]
    n = len(um)
    for i in range(n):
        k = (i + 1) % n
        b.t = t * (.62 if i == n - 1 else .78)
        b._flaeche([a[i], a[k], o[k], o[i]], col, 'Farbe')
    b.t = t
    b._flaeche(list(o), col, 'Farbe')
    b.t = t * .6
    b._flaeche(list(reversed(a)), col, 'Farbe')
    b.t = 1.0
    if faden:
        naht(b, [P(x * .80, y * .82, dick + .0012) for x, y in um], R @ Z, faden, g, .011, .0022)
    if klappe:
        h = .34
        kl = ((-1.06, 1.10), (-1.06, 1 - h * 1.2), (0, 1 - h * 2.1) if spitz else (0, 1 - h * 1.25), (1.06, 1 - h * 1.2), (1.06, 1.10))
        x_ = [b._punkt(P(x, y, dick * .5), g) for x, y in kl]
        y_ = [b._punkt(P(x * .95, y * .97 + .02, dick * 1.9), g) for x, y in kl]
        for i in range(5):
            k = (i + 1) % 5
            b.t = t * (1.15 if i == 4 else .60)
            b._flaeche([x_[i], x_[k], y_[k], y_[i]], col, 'Farbe')
        b.t = t * 1.12
        b._flaeche(list(y_), col, 'Farbe')
        b.t = t * .5
        b._flaeche(list(reversed(x_)), col, 'Farbe')
        b.t = 1.0
        if faden:
            naht(b, [P(x * .86, y * .97 + .035, dick * 1.9 + .0012) for x, y in kl[:5]], R @ Z, faden, g, .011, .0022)
        if knopf_:
            knopf(b, P(0, 1 - h * 1.15, dick * 1.9), R, br * .085, knopf_, g, 2)
    return b


def reissverschluss(b, punkte, nach, band, metall='#b8b4ac', g=None, breit=.016, zahn=.0085, zipper=True):
    """Stoffband mit einzelnen Zähnen und einem Schieber am ersten Punkt."""
    p = [Vector(q) for q in punkte]
    na = lambda q: (nach(q) if callable(nach) else Vector(nach)).normalized()
    gw = lambda q: g(q) if callable(g) else g
    for a, c in zip(p, p[1:]):
        n = na(a.lerp(c, .5))
        s = (c - a).cross(n).normalized()
        b.t = .7
        b.plaettchen([a - s * breit / 2, a + s * breit / 2, c + s * breit / 2, c - s * breit / 2], n, band, gw(a))
        zahl = max(1, round((c - a).length / zahn))
        for i in range(zahl):
            m = a.lerp(c, (i + .5) / zahl) + n * .0016
            d = (c - a).normalized() * zahn * .27
            v = s * breit * (.13 if i % 2 else -.13)
            b.t = 1.05 if i % 2 else .85
            b.plaettchen([m + v - s * breit * .22 - d, m + v + s * breit * .22 - d, m + v + s * breit * .22 + d, m + v - s * breit * .22 + d], n, metall, gw(a))
    b.t = 1.0
    if zipper:
        a, d = p[0], (p[1] - p[0]).normalized()
        n = na(a)
        s = d.cross(n).normalized()
        R = Matrix((s, d, n)).transposed()
        b.kasten(a + n * .005, (breit * .80, breit * .95, .008), metall, gw(a), rot=R, spitz=(.8, .8))
        b.kasten(a + n * .007 - Z * breit * 1.05, (breit * .42, breit * 1.3, .0035), metall, gw(a), rot=R, spitz=(.8, .9))
    return b


def schnalle(b, m, R, br, ho, col, g=None, dick=.006, dorn=True):
    """Gürtelschnalle: Rahmen aus vier Stücken mit gebrochenen Ecken und Dorn"""
    m = Vector(m)
    um = [(1, .62), (.70, 1), (-.70, 1), (-1, .62), (-1, -.62), (-.70, -1), (.70, -1), (1, -.62)]
    P = lambda x, y, z: b._punkt(m + R @ Vector((x * br / 2, y * ho / 2, z)), g)
    a = [P(x, y, 0) for x, y in um]
    o = [P(x * .93, y * .92, dick) for x, y in um]
    i_ = [P(x * .70, y * .62, dick * .9) for x, y in um]
    t_ = [P(x * .70, y * .62, 0) for x, y in um]
    for i in range(8):
        k = (i + 1) % 8
        for x, y, t in ((a, o, .78), (o, i_, 1.15), (i_, t_, .55), (t_, a, .5)):
            b.t = t
            b._flaeche([x[i], x[k], y[k], y[i]], col, 'Farbe')
    b.t = 1.0
    if dorn:
        b.kasten(m + R @ Vector((-.02 * br, 0, dick * 1.25)), (br * .80, ho * .13, dick * .8), col, g, rot=R, spitz=(.96, .7))
    return b


def schlaufe(b, m, R, br, ho, col, g=None, dick=.006, faden=None):
    """Gürtelschlaufe: gewölbter Streifen mit Riegelnähten oben und unten"""
    m = Vector(m)
    prof = ((-.5, -.002), (-.42, dick * .8), (-.2, dick * 1.35), (.2, dick * 1.35), (.42, dick * .8), (.5, -.002))
    li, re = ([b._punkt(m + R @ Vector((s * br / 2, y * ho, z)), g) for y, z in prof] for s in (-1, 1))
    for i in range(5):
        b.t = (.75, .95, 1.10, 1.02, .85)[i]
        b._flaeche([li[i], re[i], re[i + 1], li[i + 1]], col, 'Farbe')
    b.t = .6
    b._flaeche(list(reversed(li)), col, 'Farbe')
    b._flaeche(list(re), col, 'Farbe')
    b._flaeche([li[0], li[5], re[5], re[0]], col, 'Farbe')
    b.t = 1.0
    if faden:
        for y in (-.36, .36):
            q = m + R @ Vector((0, y * ho, dick * 1.12))
            b.plaettchen([q + R @ Vector((x * br * .36, z * .0016, 0)) for x, z in ((-1, -1), (1, -1), (1, 1), (-1, 1))], R @ Z, faden, g)
    return b


def hemdkragen(b, col, m=(0, .012, 1.484), ru=.084, rv=.078, hoch=.040, g='UpperChest', offen=26, fluegel=.050, spitze=.030, innen=None, knopf_=None, faden=None, huelle=None):
    """Kragen mit Steg und umgeschlagenem Blatt, vorn zwei Ecken. offen: halber Winkel der Öffnung in Grad.
    huelle(z, winkel): Punkt auf dem Stoff darunter, das Blatt legt sich darauf statt darin zu verschwinden."""
    m = Vector(m)
    n = 15
    wi = [math.radians(offen + (360 - 2 * offen) * i / (n - 1)) for i in range(n)]
    P = lambda r, z, w, vor=0.0: m + Vector((math.sin(w) * ru * r, -math.cos(w) * rv * r - vor, z))
    vorn = lambda w: max(0, math.cos(w)) ** 2.5
    steg_u = [P(1.00, -.004, w) for w in wi]
    steg_o = [P(.94, hoch * .82 - .008 * vorn(w), w) for w in wi]
    falz = [P(.97, hoch - .010 * vorn(w), w) for w in wi]
    rand = [P(1.08 + .05 * vorn(w), hoch - .010 * vorn(w) - fluegel * (.72 + .5 * vorn(w)), w, .006 * vorn(w)) for w in wi]
    # die beiden Ecken vorn laufen spitz zu
    for i, s in ((0, 1), (n - 1, -1)):
        rand[i] = rand[i] + Vector((s * spitze * .55, -.012, -spitze * .75))
    if huelle:
        for i, q in enumerate(rand):
            w = math.degrees(math.atan2(q.x - m.x, m.y - q.y))
            h = huelle(q.z, w)
            if Vector((h.x - m.x, h.y - m.y)).length > Vector((q.x - m.x, q.y - m.y)).length:
                rand[i] = Vector((h.x, h.y, q.z))
    aus = lambda q: Vector((q.x - m.x, q.y - m.y, .25 * ru))
    ein = lambda q: Vector((m.x - q.x, m.y - q.y, .02))
    lappen(b, [steg_u, steg_o], ein, innen or col, g, .72)
    lappen(b, [steg_u, steg_o], aus, col, g, .80)
    lappen(b, [steg_o, falz], lambda q: Z, col, g, 1.08)
    lappen(b, [falz, rand], aus, col, g, 1.04)
    dicke = [q + (q - m).normalized() * -.004 - Z * .002 for q in rand]
    lappen(b, [rand, dicke], -Z + Vector((0, -.2, 0)), col, g, .55)
    lappen(b, [[q - Vector((q.x - m.x, q.y - m.y, 0)).normalized() * .003 for q in falz], dicke], ein, innen or col, g, .6)
    for i, j in ((0, 1), (n - 1, n - 2)):
        b.t = .8
        b.plaettchen([falz[i], rand[i], dicke[i]], (0, -1, 0), col, g)
        b.t = 1.0
    if faden:
        naht(b, [f.lerp(r, .86) + aus(r).normalized() * .0016 for f, r in zip(falz, rand)], aus, faden, g, .012, .0022)
    if knopf_:
        q = (steg_u[0] + steg_o[0]) / 2
        R = Matrix.Rotation(wi[0], 3, 'Z') @ Matrix.Rotation(math.radians(90), 3, 'X')
        knopf(b, q + aus(q).normalized() * .001, R, .0062, knopf_, g, 2)
    return [falz, rand]


def buendchen(b, m, u, v, achse, ru, rv, breit, col, g, n=16, rippen=True, dick=.004):
    """Rippbündchen oder Saum um einen Ärmel: Wulst mit Rippen, innen dunkel. achse zeigt zum offenen Ende."""
    m, achse = Vector(m), Vector(achse).normalized()
    n = min(n, 12) if b.knapp else min(n, 16)
    ringe = []
    for d, k in ((-.5, -.2), (-.42, 1.0), (.36, 1.0), (.5, .2), (.46, -1.2)):
        ringe.append([b._punkt(m + achse * breit * d + u * math.cos(math.tau * i / n) * (ru + dick * k * (1 if i % 2 or not rippen else .35)) + v * math.sin(math.tau * i / n) * (rv + dick * k * (1 if i % 2 or not rippen else .35)), g) for i in range(n)])
    for a in range(4):
        for i in range(n):
            k = (i + 1) % n
            b.t = (.85, 1.0, .8, .42)[a] * ((1.08 if i % 2 else .86) if rippen else 1.0)
            b._flaeche([ringe[a][i], ringe[a][k], ringe[a + 1][k], ringe[a + 1][i]], col, 'Farbe')
    b.t = .3
    b._flaeche(list(ringe[-1]), col, 'Farbe')
    b._flaeche(list(reversed(ringe[0])), col, 'Farbe')
    b.t = 1.0


def ohr(b, v, m, h, haut, g, ab=.30, gross=1.0):
    """Abstehendes Ohr mit eingerolltem Rand, Innenleiste, Muschelhöhle, Knorpel und Läppchen."""
    ohrmuschel(b, v, m, h, haut, g, ab, 1.0, gross)


def ohrmuschel(b, v, m, h, haut, g, ab=.30, laeppchen=1.0, gross=1.0, rot_=None):
    m = Vector(m)
    rot_ = rot_ or mischen(haut, '#c0503e', .22)
    # Umriss in der Ebene: (nach hinten, nach oben)
    um = ((-.16, -.40 - .05 * laeppchen), (-.02, -.52 - .06 * laeppchen), (.13, -.50 - .05 * laeppchen), (.24, -.34), (.36, -.16), (.44, .02), (.47, .20), (.42, .38), (.28, .51), (.08, .55), (-.12, .47), (-.24, .28), (-.22, .02), (-.20, -.20))
    cx, cz = .06, .04
    def p(x, z, d):
        return m + Vector((v * d, 0, 0)) * gross + Vector((v * (.30 + ab) * max(0, x + .24) * h * .78, (x + .24) * h * .80, z * h)) * gross
    ringe = []
    #       Größe, Tiefe, verschoben nach hinten
    for k, d, dx in ((.74, -.017, -.10), (.97, -.004, 0), (1.0, .003, 0), (.93, .0085, 0), (.82, .0065, 0), (.73, -.0015, 0), (.62, .0060, -.01), (.50, .0050, -.02), (.38, -.0060, -.02)):
        if b.knapp and k in (.97, .62):
            continue
        r = []
        for i, (x, z) in enumerate(um):
            # Am Läppchen gibt es keine Rolle, dort läuft alles flach aus
            f = 1.0 if z > -.28 else .35
            q = d if d < 0 and k > .8 else d * f + (1 - f) * .004
            zz = max(cz + (z - cz) * k, -.27) if k < .8 else cz + (z - cz) * k
            r.append(b._punkt(p(cx + (x - cx) * k + dx * (z > -.3), zz, q), g))
        ringe.append(r)
    n = len(um)
    farben = (haut, haut, rot_, haut, haut, rot_) if b.knapp else (haut, haut, haut, rot_, haut, haut, haut, rot_)
    toene = (.84, 1.10, 1.02, .66, .98, .58) if b.knapp else (.80, .92, 1.10, 1.02, .66, .84, 1.02, .58)
    for a in range(len(ringe) - 1):
        for i in range(n):
            k = (i + 1) % n
            viereck(b, [ringe[a][i], ringe[a][k], ringe[a + 1][k], ringe[a + 1][i]], farben[a], toene[a], .02)
    b.t = .36
    b._flaeche(list(ringe[-1]), rot_, 'Farbe')
    b.t = .8
    b._flaeche(list(reversed(ringe[0])), haut, 'Farbe')
    b.t = 1.0
    # Knorpel vor dem Gang, darunter der kleine gegenüber
    b.kasten(p(-.17, -.06, .0065), (.011, .013, h * .24), haut, g, rot=rot('y', v * 8), spitz=(.55, .6))
    b.kasten(p(.10, -.27, .0070), (.008, h * .16, h * .13), haut, g, spitz=(.6, .6))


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


SOHLE = ((.090, .017), (.082, .031), (.062, .040), (.030, .0415), (-.012, .0395), (-.052, .0435), (-.090, .0495), (-.120, .0525), (-.146, .0470), (-.165, .0330), (-.176, .0150))


def schuh(b, v, g, col, sohle, art='turn', gr=1.0, br=1.0, akzent=None, senkel='#d9d2c4', fx=.115, offen=False):
    """Schuh aus Laufsohle mit Profil, Zwischensohle, Schaft mit Polster, Kappe, Zunge, Ösen und Schnürung. art: turn, leder, stiefel."""
    x = v * fx
    P = lambda dx, y, z: Vector((x + dx * br * gr, .012 + (y - .012) * gr, z))
    turn, leder, stiefel = art == 'turn', art == 'leder', art == 'stiefel'
    umriss = [q for i, q in enumerate(SOHLE) if not b.knapp or i not in (1, 3, 5)]
    um = [(a + (.0025 * v if y < -.05 else 0), y) for y, a in umriss] + [(-a + (.0025 * v if y < -.05 else 0), y) for y, a in reversed(umriss)]
    n = len(um)
    hoch = .028 if turn else .022 if leder else .036
    zs = lambda y: max(0, (-y - .125)) * .24
    def ring(k, z, zahn=0.0, bogen=0.0):
        aus = []
        for i, (a, y) in enumerate(um):
            q = k + (zahn if i % 2 else 0)
            aus.append(b._punkt(P(a * q, .0 + y * (1 + (q - 1) * .55), z + zs(y) * (1 - z * 4) + bogen * max(0, 1 - ((y - .004) / .030) ** 2)), g))
        return aus
    def lagen(liste):
        if b.knapp:  # ohne Absatzkante und Rille
            liste = [q for i, q in enumerate(liste) if i not in (1, 4)]
        for (r0, _, _), (r1, c, t) in zip(liste, liste[1:]):
            for i in range(n):
                k = (i + 1) % n
                b.t = t * (1.05 if i % 2 else .93)
                b._flaeche([r0[i], r0[k], r1[k], r1[i]], c, 'Farbe')
        b.t = .5
        b._flaeche(list(reversed(liste[0][0])), liste[1][1], 'Farbe')
        b.t = .85
        b._flaeche(list(liste[-1][0]), liste[-1][1], 'Farbe')
        b.t = 1.0
    streif = akzent or ton(sohle, .72)
    if turn:
        lagen([(ring(.92, 0), sohle, 1), (ring(.95, .009, .05), ton(sohle, .62), .95), (ring(1.03, .0105), sohle, .9), (ring(1.06, .018), sohle, 1.05), (ring(1.045, .0205), streif, .95), (ring(1.035, .0225), sohle, 1.0), (ring(.99, hoch + .001), sohle, 1.12)])
    elif leder:
        lagen([(ring(.96, .0, 0, .010), sohle, 1), (ring(.98, .012, 0, .004), sohle, .85), (ring(1.0, .013), sohle, .7), (ring(1.07, .0145), sohle, 1.1), (ring(1.07, .0195), ton(sohle, 1.3), .9), (ring(.98, hoch), sohle, 1.1)])
        b.loft([(P(0, .056, 0), .036 * gr, .034 * gr, g, .4), (P(0, .054, .0135), .039 * gr, .037 * gr, g, .4)], ton(sohle, .8))
        naht(b, [P(a * 1.03, y * 1.02, .0212 + zs(y)) for a, y in um + um[:1]], Z, '#c8b48a', g, .012, .0022)
    else:
        lagen([(ring(.90, 0, .08), sohle, 1), (ring(.92, .013, .11), sohle, .85), (ring(1.03, .015), sohle, .8), (ring(1.07, .026), ton(sohle, 1.25), 1.0), (ring(1.06, .031), sohle, .8), (ring(.99, hoch), sohle, 1.1)])
    # Oberteil: Querschnitte von der Ferse zur Spitze (y, halbe Breite, Höhe)
    hs = {'turn': ((.0885, .022, .066), (.080, .033, .082), (.060, .0390, .101), (.028, .0405, .108), (-.004, .0410, .109), (-.032, .0425, .098), (-.062, .0455, .080), (-.092, .0490, .065), (-.120, .0505, .055), (-.146, .0430, .046), (-.166, .0260, .036)),
          'leder': ((.0865, .022, .062), (.078, .032, .075), (.060, .0375, .090), (.028, .0390, .099), (-.004, .0395, .101), (-.032, .0410, .090), (-.062, .0435, .074), (-.092, .0465, .061), (-.120, .0480, .054), (-.148, .0420, .046), (-.170, .0250, .036)),
          'stiefel': ((.0860, .028, .148), (.078, .037, .153), (.058, .0440, .157), (.026, .0465, .158), (-.004, .0465, .152), (-.032, .0465, .117), (-.062, .0475, .092), (-.092, .0510, .076), (-.120, .0530, .067), (-.148, .0460, .058), (-.170, .0290, .046))}[art]
    quer = ((1, 0), (1.05, .30), (.95, .64), (.62, .91), (.24, 1.0), (-.24, 1.0), (-.62, .91), (-.95, .64), (-1.05, .30), (-1, 0))

    reihen = []
    for i, (y, w, h) in enumerate(hs):
        r = []
        for a, c in quer:
            # Gehfalte: quer über den Ballen drückt sich das Oberteil ein
            tief = .004 if i == 7 and abs(a) < .7 else 0
            r.append(b._punkt(P(a * w, y, hoch * .9 + (h - hoch * .9) * c + zs(y) - tief), g))
        reihen.append(r)
    kappe = {'turn': 8, 'leder': 8, 'stiefel': 8}[art]
    for i in range(len(reihen) - 1):
        for j in range(9):
            c, t = col, (.88, .98, 1.05, 1.12, 1.16, 1.12, 1.05, .98, .88)[j]
            if turn and akzent and (i >= kappe or i <= 1 and 2 <= j <= 6):
                c = akzent
            if not turn and i >= kappe:
                t *= 1.18
            if i in (3, 4, 5) and j in (3, 4, 5):
                t *= .80  # unter der Schnürung liegt die Zunge
            viereck(b, [reihen[i][j], reihen[i][j + 1], reihen[i + 1][j + 1], reihen[i + 1][j]], c, t, .02)
    b.t = .95
    b._flaeche(list(reversed(reihen[0])), akzent or col if turn else col, 'Farbe')
    b._flaeche(list(reihen[-1]), akzent if akzent and turn else col, 'Farbe')
    b.t = 1.0
    faden = mischen(col, '#f0e8d8', .45) if isinstance(col, str) else ton(col, 1.8)
    auf = lambda i, j, ab=.0016: b.v[reihen[i][j]] + (b.v[reihen[i][j]] - P(0, hs[i][0], .045)).normalized() * ab
    # Kappennaht, Seitennaht, bei Turnschuhen zwei Streifen
    for i in ((kappe, 6) if not turn else (kappe,)) if not b.knapp else ():
        naht(b, [auf(i, j) for j in range(1, 9)], lambda q: q - P(0, .012 + (q.y - .012) / gr, .040), faden, g, .010, .0022)
    for s, js in ((1, (1, 2, 3)), (-1, (8, 7, 6))):
        if turn:
            for k in (0, 1):
                a, c = auf(5 + k, js[0], .003), auf(3 + k, js[2], .003).lerp(auf(4 + k, js[2], .003), .35)
                m = auf(4 + k, js[1], .0045).lerp(auf(5 + k, js[1], .0045), .4)
                strich(b, [a, m, c], .0095, (s, 0, .25), senkel if akzent is None else mischen(akzent, '#ffffff', .72), g, 1.0, False)
        else:
            naht(b, [auf(6, js[0]), auf(5, js[1]), auf(4, js[2])], (s, 0, .3), faden, g, .010, .0022)
    # Schaftrand mit Polster, innen dunkel
    oben_ = [(3, 4), (2, 3), (1, 3), (0, 3), (0, 6), (1, 6), (2, 6), (3, 5)] if not stiefel else [(4, 4), (3, 3), (1, 3), (0, 3), (0, 6), (1, 6), (3, 6), (4, 5)]
    rand = [b.v[reihen[i][j]].copy() for i, j in oben_]
    mitte = sum(rand, Vector()) / 8
    wulst = [[b._punkt(q + (q - mitte) * k + Z * z, g) for q in rand] for k, z in ((.02, -.007), (.10, .000), (.02, .0065), (-.12, .0045), (-.20, -.004))]
    for a in range(4):
        for i in range(8):
            k = (i + 1) % 8
            b.t = (.82, 1.05, 1.0, .55)[a]
            b._flaeche([wulst[a][i], wulst[a][k], wulst[a + 1][k], wulst[a + 1][i]], col if not turn else akzent or col, 'Farbe')
    b.t = .28
    b._flaeche(list(wulst[-1]), col, 'Farbe')
    b._flaeche(list(reversed(wulst[0])), col, 'Farbe')
    b.t = 1.0
    # Zunge und Fersenlasche
    zo = {'turn': (.114, .128), 'leder': (.103, .113), 'stiefel': (.150, .172)}[art]
    y0 = -.018 if not stiefel else -.020
    b.loft([(P(0, y0 - .012, zo[0] - .012), .022 * br * gr, .0045, g, 0), (P(0, y0 + .004, zo[0]), .024 * br * gr, .0050, g, 0), (P(0, y0 + .016, zo[1]), .020 * br * gr, .0040, g, 0)], ton(col, .82) if not (turn and akzent) else akzent)
    b.kasten(P(0, .0925, hs[1][2] - .004), (.012, .006, .024), senkel if turn else col, g, rot=rot('x', -8))
    # Schnürung: Ösen links und rechts, gekreuzte Bänder, Schleife
    zahl = 6 if stiefel else 3 if b.knapp else 4
    def oese(i, s):
        t = i / (zahl - 1)
        if stiefel and i >= 3:
            t = (i - 3) / 2
            q = b.v[reihen[4][4 if s > 0 else 5]].lerp(b.v[reihen[5][4 if s > 0 else 5]], 1 - t)
            return Vector((x + s * .025 * br * gr, q.y - .003, q.z - .004))
        a, e = (5, 7) if not stiefel else (6, 7)
        a, e = (4.2, 7.0) if not stiefel else (5.4, 7.2)
        f = e + (a - e) * (t if not stiefel else i / 3)
        i0 = int(f)
        q = b.v[reihen[i0][3 if s > 0 else 6]].lerp(b.v[reihen[i0 + 1][3 if s > 0 else 6]], f - i0)
        o = b.v[reihen[i0][4 if s > 0 else 5]].lerp(b.v[reihen[i0 + 1][4 if s > 0 else 5]], f - i0)
        return q.lerp(o, .35) + Z * .002
    for i in range(zahl):
        for s in (1, -1):
            q = oese(i, s)
            aus = (q - P(0, q.y, .035)).normalized()
            R = aus.to_track_quat('Z', 'Y').to_matrix()
            ecken = [q + R @ Vector((math.cos(math.tau * k / 6) * .0048, math.sin(math.tau * k / 6) * .0048, .0008)) for k in range(6)]
            if not b.knapp:
                b.plaettchen(ecken, aus, '#8a867c' if not turn else ton(senkel, .7), g)
            b.plaettchen([q + (e - q) * .52 + aus * .0010 for e in ecken], aus, '#17141a', g)
        dick = .0058 if turn else .0040
        for s in (1, -1):
            a = oese(i, s) + Z * .002
            c = oese(min(i + 1, zahl - 1), -s) + Z * .002
            m = (a + c) / 2 + Z * (.0055 if s > 0 else .0030) + Y * -.001
            glieder(b, [a, m, c], [(dick, .0016)] * 3, (c - a).cross(Z) if (c - a).cross(Z).length > 1e-6 else Y, senkel, g, 4, (1.08, .8, .6, .8), kappen=(False, False))
    top = (oese(zahl - 1, 1) + oese(zahl - 1, -1)) / 2 + Z * .006
    b.kasten(top, (.012, .011, .009), senkel, g, spitz=(.8, .8))
    for s in (1, -1):
        if offen:
            continue
        q = [top, top + Vector((s * .020, -.010, .008)), top + Vector((s * .036, -.012, .001)), top + Vector((s * .034, -.018, -.008)), top + Vector((s * .016, -.012, -.002)), top]
        if b.knapp:
            q = [q[0], q[1], q[3], q[5]]
        glieder(b, q, [(.0042 if turn else .003, .0016)] * len(q), (0, .5, 1), senkel, g, 4, (1.05, .85, .65, .85), kappen=(False, False))
        q = [top, top + Vector((s * .012, -.020, -.002)), top + Vector((s * .024, -.034, -.016)), top + Vector((s * .030, -.040, -.026))]
        if b.knapp:
            del q[2]
        glieder(b, q, [(.0036 if turn else .0026, .0016)] * len(q), (s, 0, .4), senkel, g, 4, (1.05, .85, .65, .85))
    if offen:
        for q in (1, -1):
            strich(b, [P(q * .012, -.030, .108), P(q * .034, -.046, .100), P(q * .058, -.044, .060), P(q * .070, -.060, .012)], .006, (q * .6, -.3, 1), senkel, g, spitz=False)
