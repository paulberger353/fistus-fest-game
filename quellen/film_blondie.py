"""Blondie als Filmfigur und der Kram aus der Hosentasche: das Küchenmesser aus requisiten.py mit rund viermal so vielen
Facetten, dazu Augen, Lider, Brauen und Mund. Dieselben Farben und Stoffklassen wie im Spiel, keine Textur.
Aufruf: blender -b --python-exit-code 1 -P film_blondie.py -- ZIELORDNER

  film_blondie.glb  griff, klinge, augapfel, lid_oben, lid_unten, fassung, braue, mund (mund_auf, froh, rund), pupille
  film_kram.glb     kram_1 Pfandbon, kram_2 Taschentuch, kram_3 Kondom, kram_4 Frikadelle mit Fusseln
Wie im Spiel zeigt die Klinge nach oben und die Schneide nach -y. Das Gesicht wird in seinem eigenen Raum gebaut:
x nach rechts, z zur Spitze, -y aus dem Stahl heraus.
"""
import sys, os, math, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy
from mathutils import Vector, Matrix
from bau import *
import fein, teile
from fein import METALL, LEDER, STOFF, HAUT, HOLZ, NASS, GUMMI, STANDARD

ZIEL = sys.argv[sys.argv.index('--') + 1]
HOLZTON, HOLZHELL, MASER = '#d4a86c', '#dcb47c', '#b98a50'
STAHL, SCHLIFF, RUECKEN, ROST = '#c3cad1', '#e2e8ee', '#8f98a2', '#8a5a3a'
MESSING, LACK = '#c9a04a', '#b3263a'


class Teil(Bau):
    """Bau, bei dem jede Fläche ihre Stoffklasse beim Bauen bekommt"""
    def __init__(self, sorte=STANDARD):
        super().__init__()
        self.art, self.sorte = sorte, {}

    def _punkt(self, p, g=None):
        i = super()._punkt(p, g)
        self.sorte[i] = self.art
        return i


def fertig(b, name, **k):
    k = dict(weite=.02, kraft=.5, streuung=.05, saat=3) | k
    ob = fein.objekt(b, name, **k)
    print('NETZ', name, sum(len(p.vertices) - 2 for p in ob.data.polygons), flush=True)
    return ob


def ruecken(t):
    return .0215 - .020 * max(0, (t - .55) / .45) ** 2


def schneide(t):
    return -.0245 + .0262 * max(0, (t - .35) / .65) ** 2.2


def griff():
    b, z = Teil(HOLZ), random.Random(5)
    n = 18
    lage = [(0, .0070, .0105, 0), (.0025, .0098, .0142, 0), (.007, .0115, .0165, 0), (.014, .0121, .0166, .0002), (.022, .0123, .0158, .0006), (.030, .0120, .0150, .001),
            (.038, .0117, .0152, .0006), (.046, .0115, .0162, -.0004), (.055, .0115, .0168, -.001), (.064, .0114, .0162, -.0004), (.073, .0112, .0150, .0006), (.082, .0112, .0142, .001),
            (.091, .0115, .0148, .0006), (.099, .0118, .0157, .0001), (.105, .0118, .0159, 0), (.110, .0112, .0152, 0)]
    reihen = []
    for zz, rx, ry, y in lage:
        reihe = []
        for i in range(n):
            w = math.tau * (i + .5) / n
            c, s = math.cos(w), math.sin(w)
            # Flache Seiten, runde Kanten, von Hand geschnitzt
            f = (abs(c) ** 3 + abs(s) ** 3) ** (-1 / 3) * z.uniform(.988, 1.008)
            reihe.append(b._punkt((c * rx * f, y + s * ry * f, zz)))
        reihen.append(reihe)
    for k in range(len(reihen) - 1):
        for i in range(n):
            j = (i + 1) % n
            # Die Maserung läuft in Bahnen den Griff entlang
            m = math.sin(i * 2.1 + 1.3 * math.sin(k * .55 + i))
            col = MASER if m > .82 else HOLZTON if m > -.1 else HOLZHELL
            q = [reihen[k][i], reihen[k][j], reihen[k + 1][j], reihen[k + 1][i]]
            b.t = 1 + z.uniform(-.05, .05)
            if (i + k) % 2:
                b._flaeche(q[:3], col, 'Farbe'); b._flaeche([q[0], q[2], q[3]], col, 'Farbe')
            else:
                b._flaeche([q[0], q[1], q[3]], col, 'Farbe'); b._flaeche(q[1:], col, 'Farbe')
    b.t = 1.0
    b._flaeche(list(reversed(reihen[0])), MASER, 'Farbe')
    b._flaeche(list(reihen[-1]), HOLZTON, 'Farbe')
    for v in (1, -1):
        for y, z0, z1 in ((.0066, .008, .050), (-.0056, .030, .098), (.0044, .060, .104), (-.0010, .008, .017), (.0086, .058, .080)):
            q = lambda dy, zz: (v * (.01235 + .0002 * math.sin(zz * 90)), y + dy, zz)
            b.plaettchen([q(0, z0), q(.0013, (z0 * 2 + z1) / 3), q(.0011, (z0 + z1 * 2) / 3), q(.0002, z1), q(-.0010, (z0 + z1 * 2) / 3), q(-.0008, (z0 * 2 + z1) / 3)], (v, 0, 0), MASER)
        b.art = METALL
        for zz in (.022, .055, .088):
            b.loft([((v * .0108, 0, zz), .0046, .0046, None), ((v * .0128, 0, zz), .0046, .0046, None), ((v * .0137, 0, zz), .0036, .0036, None), ((v * .0141, 0, zz), .0018, .0018, None)], MESSING, Y, Z, n=12)
            b.plaettchen([(v * .01418, -.0026, zz - .0004), (v * .01418, .0026, zz - .0004), (v * .01418, .0026, zz + .0004), (v * .01418, -.0026, zz + .0004)], (v, 0, 0), '#6e5424')
        b.art = HOLZ
    # Kropf aus angelaufenem Messing
    b.art = METALL
    b.loft([((0, 0, .1085), .0118, .0168, None), ((0, 0, .1105), .0124, .0180, None), ((0, -.0005, .1135), .0116, .0194, None), ((0, -.001, .1165), .0092, .0208, None), ((0, -.0015, .1195), .0058, .0220, None), ((0, -.002, .1215), .0030, .0226, None)], '#a98a48', n=16)
    fertig(b, 'griff', weite=.012, kraft=.55)


def klinge():
    """Flache Seiten aus unregelmäßigen Schlagfacetten, heller Schliff, Scharten in der Schneide, ein paar Rostflecken"""
    b, z = Teil(METALL), random.Random(9)
    n, quer = 26, 6
    scharten = {8: .0011, 15: .0016, 16: .0006, 21: .0009}
    seiten = []
    for v in (1, -1):
        reihen = []
        for i in range(n):
            t = i / n
            zz, d, o, u = .119 + .186 * t, .0017 * (1 - .5 * t), ruecken(t), schneide(t) + scharten.get(i, 0) * 1.0
            mitte = u + (o - u) * .30
            reihe = [b._punkt((v * d * .55, o, zz)), b._punkt((v * d, o - .0012, zz))]
            for j in range(1, quer):
                f = j / quer
                ruhe = .2 if v < 0 and .10 < t < .50 else 1.0   # unter dem Gesicht liegt der Stahl fast eben
                wackel = 1.0 if 0 < i < n - 1 else 0.0
                reihe.append(b._punkt((v * d * (1 + z.uniform(-.26, .10) * ruhe * wackel), o + (mitte - o) * f + z.uniform(-.0011, .0011) * wackel, zz + z.uniform(-.0020, .0020) * wackel)))
            reihe.append(b._punkt((v * d * .96, mitte + .0004 * (-1) ** i, zz)))
            reihe.append(b._punkt((v * d * .45, (mitte + u * 2) / 3, zz)))
            reihen.append(reihe)
        seiten.append(reihen)
    kante = [b._punkt((0, schneide(i / n) + scharten.get(i, 0), .119 + .186 * i / n)) for i in range(n)]
    grat = [b._punkt((0, ruecken(i / n) + .0002, .119 + .186 * i / n)) for i in range(n)]
    spitze = b._punkt((0, .0016, .305))
    def netz(a, c, col):
        """Zwei Dreiecke, abwechselnd geteilt"""
        k = z.random() < .5
        for q in ([a[0], a[1], c[1]], [a[0], c[1], c[0]]) if k else ([a[0], a[1], c[0]], [a[1], c[1], c[0]]):
            b.t = 1 + z.uniform(-.055, .055)
            b._flaeche(q, col, 'Farbe')
        b.t = 1.0
    for reihen in seiten:
        for i in range(n - 1):
            r, q = [grat[i], *reihen[i], kante[i]], [grat[i + 1], *reihen[i + 1], kante[i + 1]]
            for j in range(len(r) - 1):
                col = RUECKEN if j == 0 else STAHL if j <= quer else SCHLIFF
                if col is STAHL and z.random() < (.10 if i < 3 or i > 17 or j < 2 else .02):
                    col = '#a88468'
                netz((r[j], r[j + 1]), (q[j], q[j + 1]), col)
        r = [grat[-1], *reihen[-1], kante[-1]]
        for j in range(len(r) - 1):
            b._flaeche([r[j], r[j + 1], spitze], RUECKEN if j == 0 else STAHL if j <= quer else SCHLIFF, 'Farbe')
        # Ein paar gerade Kratzer
        v = 1 if reihen is seiten[0] else -1
        for _ in range(9):
            t, y, w, l = z.uniform(.05, .8), z.uniform(-.010, .017), z.uniform(-.5, .5), z.uniform(.004, .012)
            p, r_ = Vector((v * .00205 * (1 - .42 * t), y, .119 + .186 * t)), Vector((0, math.cos(w), math.sin(w)))
            if y < ruecken(t) - .003 and y > schneide(t) + .016 and not (v < 0 and .10 < t < .46):
                s = Vector((0, -r_.z, r_.y)) * .00022
                b.plaettchen([p - r_ * l / 2, p + s, p + r_ * l / 2, p - s], (v, 0, 0), '#7f8790')
    # Rostblumen: kleine unregelmäßige Vielecke am Kropf und am Rücken
    for v, y, t, r in ((-1, .013, .030, .0040), (-1, -.004, .022, .0027), (1, .010, .05, .0044), (1, -.002, .30, .0030), (-1, .012, .72, .0024), (1, .006, .62, .0026)):
        for g, c in ((1.0, ROST), (.55, '#6b4026')):
            b.plaettchen([(v * (.0021 * (1 - .42 * t) + (.00005 if g < 1 else 0)), y + math.cos(a) * r * g * z.uniform(.7, 1.15), .119 + .186 * t + math.sin(a) * r * g * z.uniform(.6, 1.1)) for a in (math.tau * k / 9 for k in range(9))], (v, 0, 0), c)
    fertig(b, 'klinge', weite=.008, kraft=.35, streuung=.03)


# ---------- Gesicht. Augen, Lider und Fassung in Augenradien, der Mund in Metern ----------

def lidschale(name, reihen, farben, wimpern):
    b = Teil(STANDARD)
    teile.schale(b, Vector(), 1.0, reihen, farben, None, x0=.02, x1=.98, n=14)
    if wimpern:
        # Kräftige Wimpern, jede ein kleiner Keil
        for i in range(9):
            w = math.pi * (.14 + .72 * i / 8)
            a = math.radians(-4)
            p = Vector((math.cos(w) * 1.12, -math.sin(w) * math.cos(a) * 1.12, math.sin(w) * math.sin(a) * 1.12))
            r = Vector((math.cos(w) * .75, -.55 - .30 * math.sin(w), .22)).normalized()
            q = Vector((r.y, -r.x, 0)).normalized() * .055
            o, l = Vector((0, 0, .05)), .26 + .12 * abs(math.cos(w))
            e = [b._punkt(p + q + o), b._punkt(p - q + o), b._punkt(p - o), b._punkt(p + r * l + Vector((0, 0, .11)))]
            for f in ((0, 1, 3), (1, 2, 3), (2, 0, 3), (2, 1, 0)):
                b._flaeche([e[k] for k in f], '#2a1c1e', 'Farbe')
    fertig(b, name, weite=.4, kraft=.35)


def gesicht():
    b = Teil(NASS)
    teile.auge(b, Vector(), 1.0, '#efe6d6', '#3f7894', gross=.64, pupille=.36, seg=18, ringe=11, ecken=14)
    b.glas = set()
    fertig(b, 'augapfel', weite=.3, kraft=.1, streuung=.02)
    lidschale('lid_oben', [(-6, 1.10), (2, 1.17), (20, 1.16), (45, 1.15), (75, 1.15), (110, 1.14)], ['#7d1a2a', '#c4566a', '#b9485e', '#c05066', '#a83e54'], True)
    lidschale('lid_unten', [(6, 1.08), (-2, 1.13), (-24, 1.13), (-55, 1.12), (-95, 1.10)], ['#7d1a2a', '#a8505e', '#9c4656', '#8a3c4c'], False)
    # Fassung aus Messing: ein gehämmerter Ring, der das Auge im Stahl hält
    b, z = Teil(METALL), random.Random(3)
    n, m = 18, 6
    ring = [[b._punkt(((1.22 + .17 * math.cos(v) * z.uniform(.85, 1.1)) * math.cos(w), -.16 - .24 * math.sin(v), (1.22 + .17 * math.cos(v)) * math.sin(w))) for v in (math.tau * j / m for j in range(m))] for w in (math.tau * i / n for i in range(n))]
    for i in range(n):
        for j in range(m):
            b.t = 1 + z.uniform(-.08, .08)
            b._flaeche([ring[i][j], ring[(i + 1) % n][j], ring[(i + 1) % n][(j + 1) % m], ring[i][(j + 1) % m]], '#a98a48', 'Farbe')
    fertig(b, 'fassung', weite=.5, kraft=.4)
    # Braue: geschwungener Keil, nach außen spitz (+x)
    b = Teil(STANDARD)
    ringe = []
    for i in range(9):
        f = i / 8
        ringe.append((Vector((-1.02 + 2.1 * f, -.12 - .10 * math.sin(f * math.pi), .42 * math.sin(f * 2.4))), .10 + .06 * math.sin(f * math.pi), .19 * (1 - f) ** .6 * (.55 + .45 * min(1, f * 5)) + .012, None))
    b.loft(ringe, '#3a2420', Y, Z, n=7)
    fertig(b, 'braue', weite=.3, kraft=.3)
    # Kleines Messer für den Widerschein in Fistus' Pupillen, 1 hoch
    b = Teil(STANDARD)
    b.plaettchen([(-.10, 0, -.02), (.12, 0, -.02), (.12, 0, .22), (.05, 0, .42), (-.03, 0, .52), (-.10, 0, .40)], (0, -1, 0), '#f2f6fa')
    b.plaettchen([(-.10, -.004, -.02), (-.03, -.004, -.02), (-.03, -.004, .40), (-.03, -.004, .52), (-.10, -.004, .40)], (0, -1, 0), '#c8d2dc')
    b.plaettchen([(-.13, 0, -.07), (.15, 0, -.07), (.15, 0, -.02), (-.13, 0, -.02)], (0, -1, 0), '#d8a840')
    b.plaettchen([(-.075, 0, -.48), (.095, 0, -.48), (.095, 0, -.07), (-.075, 0, -.07)], (0, -1, 0), '#dcb47c')
    fertig(b, 'pupille', kraft=0, streuung=0)


# Mund: 24 Punkte um die Öffnung, dazu Zähne, Zunge und Schlund. Dieselbe Rechnung mit anderen Reglern gibt die Formen
MUNDN = 24


def mundpunkte(auf, froh, rund):
    aus = []
    breit = .0098 * (1 + .10 * froh - .46 * rund)
    def linie(f):
        """Mitte der Lippen, f von -1 bis 1"""
        return Vector((f * breit, 0, froh * .0040 * abs(f) ** 1.7 - .0011 * froh - .0006 * (1 - f * f)))
    hoch = .0002 + .0066 * auf + .0021 * rund
    def rand(w, drauf, vor):
        c, s = math.cos(w), math.sin(w)
        p = linie(c)
        lippe = (.0021 if s > 0 else .0027) * (1 - .55 * abs(c) ** 3)
        herz = .0007 * (math.exp(-((abs(c) - .30) / .20) ** 2) - .8 * math.exp(-(c / .12) ** 2)) if s > 0 else 0
        p.z += s * hoch * (.42 if s > 0 else 1.0) * (1 - .15 * c * c) + (s * lippe + herz) * drauf
        p.x += c * .0011 * drauf
        p.y = -vor * (1 - .45 * abs(c) ** 4) - .0007 * rund
        return p
    # Fünf Ringe: außen auf dem Stahl, Lippenrand, Wölbung, Innenkante, Schlund
    for drauf, vor in ((1.12, .0002), (.96, .0014), (.52, .0026), (.08, .0019), (-.10, .0004)):
        for i in range(MUNDN):
            aus.append(rand(math.tau * i / MUNDN, drauf, vor))
    aus.append(linie(0) + Vector((0, -.0001, -hoch * .3)))
    # Obere Zähne, 6 Kästchen
    zu = min(1.0, auf * 2.2)
    for i in range(6):
        x0, x1 = -.70 + 1.4 * i / 6 + .012, -.70 + 1.4 * (i + 1) / 6 - .012
        oben = hoch * .42
        lang = .0021 * zu * (1.12 if i in (2, 3) else 1.0)
        for y in (-.0012, -.0003):
            for x, d in ((x0, 0), (x1, 0), (x1, lang), (x0, lang)):
                p = linie(x)
                aus.append(Vector((p.x, y, p.z + oben - d)))
    # Zunge: kleiner Hügel unten
    for i in range(9):
        a = math.pi * i / 8
        p = linie(math.cos(a) * .52)
        aus.append(Vector((p.x, -.0005, p.z - hoch * .86 + math.sin(a) * hoch * .52)))
    p = linie(0)
    aus.append(Vector((0, -.0013, p.z - hoch * .66)))
    return aus


def mund():
    b = Teil(LEDER)
    grund = [b._punkt(p) for p in mundpunkte(0, 0, 0)]
    N = MUNDN
    for k, col in enumerate(('#8c1c2e', '#b3263a', '#c23348', '#6a1420')):
        for i in range(N):
            j = (i + 1) % N
            b.t = 1 + .06 * (-1) ** (i + k)
            b._flaeche([grund[k * N + i], grund[k * N + j], grund[(k + 1) * N + j], grund[(k + 1) * N + i]], col, 'Farbe')
    b.t = 1.0
    m = grund[5 * N]
    for i in range(N):
        b._flaeche([grund[4 * N + i], grund[4 * N + (i + 1) % N], m], '#2a0c12', 'Farbe')
    ab = 5 * N + 1
    for i in range(6):
        q = grund[ab + i * 8:ab + i * 8 + 8]
        for f in ((0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)):
            b._flaeche([q[k] for k in f], '#e6d8b8' if i != 4 else MESSING, 'Farbe')
    ab += 48
    for i in range(8):
        b._flaeche([grund[ab + i], grund[ab + i + 1], grund[ab + 9]], '#c65a66', 'Farbe')
    b._flaeche([grund[ab + 8], grund[ab], grund[ab + 9]], '#b34c58', 'Farbe')
    # In der Grundstellung ist der Mund zu, der Schatten von dort würde die offenen Lippen schwärzen
    ob = fertig(b, 'mund', kraft=0, streuung=.04)
    assert len(ob.data.vertices) == len(grund)
    ob.shape_key_add(name='Grund')
    for name, w in (('mund_auf', (1, 0, 0)), ('froh', (0, 1, 0)), ('rund', (0, 0, 1))):
        k = ob.shape_key_add(name=name)
        for i, p in enumerate(mundpunkte(*w)):
            k.data[i].co = p


# ---------- Kram aus der Tasche. Er wird oben zwischen zwei Fingern gehalten, dort liegt der Ursprung ----------

def blatt(b, breit, lang, nx, nz, welle, farbe_an, dick=.0004):
    """Zerknittertes Papier: zwei Lagen Dreiecke"""
    vorn = [[b._punkt(welle(x / nx, z / nz) + Vector(((x / nx - .5) * breit, 0, -z / nz * lang))) for x in range(nx + 1)] for z in range(nz + 1)]
    hinten = [[b._punkt(Vector(b.v[i]) + Vector((0, dick, 0))) for i in r] for r in vorn]
    for z in range(nz):
        for x in range(nx):
            col, t = farbe_an((x + .5) / nx, (z + .5) / nz)
            b.t = t
            for r, dreh in ((vorn, 1), (hinten, -1)):
                q = [r[z][x], r[z + 1][x], r[z + 1][x + 1], r[z][x + 1]]
                for f in ((q[0], q[1], q[2]), (q[0], q[2], q[3])) if (x + z) % 2 else ((q[0], q[1], q[3]), (q[1], q[2], q[3])):
                    b._flaeche(list(f)[::dreh], col, 'Farbe')
    b.t = 1.0
    # Rundum geschlossen, damit Vorder- und Rückseite sicher nach außen zeigen
    rand = lambda r: r[0] + [q[-1] for q in r[1:]] + r[-1][-2::-1] + [q[0] for q in r[-2:0:-1]]
    v, h = rand(vorn), rand(hinten)
    for i in range(len(v)):
        j = (i + 1) % len(v)
        b._flaeche([v[i], v[j], h[j], h[i]], farbe_an(.5, .001)[0], 'Farbe')


def kram():
    z = random.Random(21)
    kn = [[Vector((z.uniform(-.0012, .0012), z.uniform(-.0035, .0035), z.uniform(-.0012, .0012))) for _ in range(40)] for _ in range(40)]
    # Pfandbon: Kassenstreifen mit Strichkode, Zeilen und einer Ecke, die fehlt
    b = Teil(STOFF)
    zeilen = {4: (.18, .82), 6: (.12, .55), 7: (.12, .70), 8: (.12, .48), 10: (.12, .88), 11: (.55, .88)}
    def bon(x, y):
        r = int(y * 30)
        if 15 <= r <= 21 and .10 < x < .90:
            return ('#2c2a30' if int(x * 24) * 7 % 5 in (0, 1, 3) else '#e6e0d0'), 1
        if r in zeilen and zeilen[r][0] < x < zeilen[r][1]:
            return '#4a4650', 1
        if r in (1, 2) and .22 < x < .78:
            return '#3a6a34', 1
        return ('#cbb98e' if (x - .75) ** 2 + (y - .82) ** 2 < .02 else '#e6e0d0'), z.uniform(.94, 1.04)
    blatt(b, .052, .112, 24, 30, lambda x, y: kn[int(y * 30)][int(x * 6)] * .55 + Vector((0, .010 * math.sin(y * 5.5) - .004 * math.cos(x * 6), 0)), bon)
    fertig(b, 'kram_1', weite=.02, kraft=.3, streuung=.02)
    # Taschentuch: ein Zipfel oben, unten zusammengeknüllt, benutzt
    b = Teil(STOFF)
    n, m = 20, 15
    reihen = []
    for k in range(m):
        f = k / (m - 1)
        r = .004 + .034 * math.sin(min(1, f * 1.12) * math.pi * .86) ** .8
        reihen.append([b._punkt((math.cos(w) * r * (1 + .26 * math.sin(w * 5 + f * 7) + z.uniform(-.10, .10)), math.sin(w) * r * .72 * (1 + .26 * math.sin(w * 4 - f * 5) + z.uniform(-.10, .10)), -.092 * f + z.uniform(-.003, .003))) for w in (math.tau * i / n for i in range(n))])
    for k in range(m - 1):
        for i in range(n):
            j = (i + 1) % n
            g = math.sin(i * 1.1 + k * .7) + math.sin(k * 1.3 - i * .5)
            col = '#a8b04a' if g > 1.45 else '#c9c87a' if g > 1.15 else '#e4dfd2'
            b.t = z.uniform(.92, 1.04)
            b._flaeche([reihen[k][i], reihen[k + 1][i], reihen[k + 1][j]], col, 'Farbe')
            b._flaeche([reihen[k][i], reihen[k + 1][j], reihen[k][j]], col, 'Farbe')
    b.t = 1.0
    b._flaeche(list(reihen[0]), '#e4dfd2', 'Farbe'); b._flaeche(list(reversed(reihen[-1])), '#c9c4b4', 'Farbe')
    fertig(b, 'kram_2', weite=.02, kraft=.6)
    # Kondom: verpacktes, geriffeltes Tütchen, der Ring drückt sich durch, seit Jahren abgelaufen
    b = Teil(LACK_ART)
    def folie(x, y):
        rand = x < .09 or x > .91 or y < .09 or y > .91
        d = math.hypot(x - .5, y - .46)
        if .74 < y < .84 and .22 < x < .78:
            return '#e8dcc0' if int(x * 34) % 3 else '#7a2438', 1
        return ('#8c3048' if rand else '#c0506a' if .24 < d < .33 else '#a83c56'), z.uniform(.93, 1.05)
    def beule(x, y):
        d = math.hypot(x - .5, y - .46)
        rand = x < .09 or x > .91 or y < .09 or y > .91
        return Vector((0, .0009 * (-1) ** int(x * 22 + y * 22) if rand else -.0045 * math.exp(-((d - .27) / .07) ** 2) - .0010, 0)) + kn[int(y * 22)][int(x * 22)] * .16
    blatt(b, .056, .056, 22, 22, beule, folie, .0012)
    fertig(b, 'kram_3', weite=.012, kraft=.4, streuung=.03)
    # Halbe Frikadelle: Kruste, Bissfläche mit Zwiebel und Zahnspuren, dazu Hosentaschenfusseln
    b = Teil(LEDER)
    n, m = 22, 9
    reihen = []
    for k in range(m):
        a = math.pi * (k / (m - 1) - .5)
        reihe = []
        for i in range(n):
            w = math.tau * i / n
            r = .041 * math.cos(a) ** .55 * (1 + z.uniform(-.06, .06)) if 0 < k < m - 1 else .012
            p = Vector((math.cos(w) * r, math.sin(a) * .0175 * z.uniform(.92, 1.08), math.sin(w) * r - .040))
            tief = -.030 - .0028 * abs(math.sin(p.x * 210))
            if p.z < tief - .018:
                p.z = tief - .018 + z.uniform(-.0012, .0012)
            reihe.append(b._punkt(p))
        reihen.append(reihe)
    for k in range(m - 1):
        for i in range(n):
            j = (i + 1) % n
            q = [reihen[k][i], reihen[k][j], reihen[k + 1][j], reihen[k + 1][i]]
            biss = all(b.v[e][2] < -.0465 for e in q)
            g = z.random()
            col = ('#d8c69a' if g < .16 else '#a8705a' if g < .6 else '#94604c') if biss else '#5a3018' if g < .30 else '#74421f' if g < .8 else '#8c5428'
            b.t = z.uniform(.90, 1.08)
            b._flaeche(q[:3], col, 'Farbe'); b._flaeche([q[0], q[2], q[3]], col, 'Farbe')
    b._flaeche(list(reversed(reihen[0])), '#74421f', 'Farbe'); b._flaeche(list(reihen[-1]), '#74421f', 'Farbe')
    b.t, b.art = 1.0, STOFF
    for i in range(16):
        w, h = z.uniform(0, 6.28), z.uniform(-.7, .7)
        p = Vector((math.cos(w) * .040, h * .017, math.sin(w) * .038 - .040))
        if p.z < -.045:
            continue
        r = Vector((z.uniform(-1, 1), z.uniform(-1, 1), z.uniform(-1, 1))).normalized() * z.uniform(.006, .012)
        q = Vector((0, .0006, .0006))
        b.kasten(p, (.0011, .0011, .012), z.choice(['#5a5a6a', '#8a4a5a', '#c8c0b0']), rot=Matrix.Rotation(w, 3, 'X') @ Matrix.Rotation(h * 3, 3, 'Y'))
    fertig(b, 'kram_4', weite=.014, kraft=.5)


LACK_ART = fein.LACK
leeren()
griff(); klinge(); gesicht(); mund()
exportieren(os.path.join(ZIEL, 'film_blondie.glb'))
leeren()
kram()
exportieren(os.path.join(ZIEL, 'film_kram.glb'))
