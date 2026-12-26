"""Was die Gäste, Kai und Detlef unverwechselbar macht: Kopfform, Nase, Falten, Lippen, Haarsträhnen, Schmuck und Kram.
Augen, Brauen und Mund bleiben an ihrer festen Stelle, dort setzt die Mimik an."""
from gesicht import *
from mathutils.bvhtree import BVHTree


def sanft(t):
    t = max(0.0, min(1.0, t))
    return t * t * (3 - 2 * t)


def glocke(x, m, b):
    return math.exp(-((x - m) / b) ** 2)


class Haut:
    """Oberfläche der Flächen ab Nummer ab: legt Striche, Flecken und Haare glatt auf, was schon da ist."""

    def __init__(self, b, ab=0, bis=None):
        self.b = b
        self.f = b.f[ab:bis]
        self.ab = ab
        self.nicht = None  # Farbe, auf der nichts liegen darf, etwa die Brauen
        self.baum = BVHTree.FromPolygons(b.v, self.f)

    def treffer(self, von, nach):
        p, n, i, _ = self.baum.ray_cast(Vector(von), (Vector(nach) - Vector(von)).normalized())
        if p is None:
            return None
        if n.dot(Vector(von) - p) < 0:
            n = -n
        return p, n, self.ab + i

    def vorn(self, x, z, seite=0.0):
        """Punkt im Gesicht. seite dreht den Blick zur Schläfe hin (0 vorn, 1 von der Seite)."""
        w = seite * math.pi / 2 * (1 if x > 0 else -1)
        d = Vector((math.sin(w), -math.cos(w), 0))
        q = Vector((x * math.cos(w), 0, z)) if not seite else Vector((x, -.02, z))
        t = self.treffer(q + d * .5, q)
        return None if t and self.nicht and self.b.ff[t[2]][:3] == self.nicht[:3] else t

    def zug(self, punkte, breite, col, t=1.0, seite=0.0, ab=.0014, g='Head'):
        """Strich durch Punkte (x, z), an den Enden spitz."""
        b, links, rechts, nn = self.b, [], [], []
        for i, (x, z) in enumerate(punkte):
            a, c = punkte[max(0, i - 1)], punkte[min(len(punkte) - 1, i + 1)]
            d = Vector((c[0] - a[0], c[1] - a[1]))
            d = Vector((-d.y, d.x)).normalized() * breite / 2 * (.18 if i in (0, len(punkte) - 1) else 1.0)
            r = [self.vorn(x + s * d.x, z + s * d.y, seite) for s in (1, -1)]
            if None in r:
                return
            links.append(r[0][0] + r[0][1] * ab)
            rechts.append(r[1][0] + r[1][1] * ab)
            nn.append(r[0][1])
        alt, b.t = b.t, t
        for i in range(len(links) - 1):
            b.plaettchen([links[i], links[i + 1], rechts[i + 1], rechts[i]], nn[i], col, g)
        b.t = alt

    def fleck(self, x, z, r, col, n=5, seite=0.0, ab=.0014, g='Head', hoch=1.0, dreh=.3):
        q = [self.vorn(x + math.cos(dreh + math.tau * i / n) * r, z + math.sin(dreh + math.tau * i / n) * r * hoch, seite) for i in range(n)]
        if None not in q:
            self.b.plaettchen([p + nn * ab for p, nn, _ in q], q[0][1], col, g)


# ---------- Kopf ----------

def forme_schaedel(b, ab, c):
    """Verschiebt die Ecken des Schädels: Kinn, Jochbein, Wangen, Stirn. Um Augen und Mund bleibt alles stehen."""
    k = lambda n: c.get(n, 0.0)
    for i in range(ab, len(b.v)):
        q = b.v[i].copy()
        ax, s = abs(q.x), math.copysign(1, q.x) if abs(q.x) > .001 else 0
        vorn = sanft((.03 - q.y) / .08)
        tief = sanft((1.612 - q.z) / .034)
        q.x *= 1 + tief * k('kinn_breit') * vorn
        q.y -= tief * k('kinn_vor') * vorn * (1 - sanft((ax - .02) / .06))
        q.z -= tief * k('kinn_lang') * vorn
        if k('gruebchen') and ax < .01 and q.z < 1.60 and vorn > .5:
            q.y += .005
        j = glocke(q.z, 1.708, .022) * sanft((ax - .040) / .045) * (1 - sanft((q.y - .01) / .05))
        q.x += s * j * k('joch')
        q.y -= j * k('joch') * .5
        w = glocke(q.z, 1.650, .032) * sanft((ax - .045) / .035) * (1 - sanft((q.y - .02) / .06))
        q.x += s * w * k('wange')
        q.y -= w * k('wange') * .35
        q.y -= glocke(q.z, 1.786, .014) * k('wulst') * vorn * (1 - .5 * sanft((ax - .06) / .05))
        q.y += sanft((q.z - 1.795) / .07) * k('fliehend') * vorn
        q.x -= s * glocke(q.z, 1.795, .035) * sanft((ax - .07) / .03) * k('schlaefe')
        q.z += sanft((q.z - 1.83) / .05) * k('hoch')
        b.v[i] = q


NASEN = {
    # Höhe, halbe Breite, Tiefe
    'gerade': ((1.784, .011, .114), (1.754, .013, .122), (1.724, .016, .134), (1.700, .020, .145), (1.683, .023, .147), (1.668, .016, .131)),
    'stups': ((1.782, .010, .113), (1.752, .011, .116), (1.728, .013, .123), (1.708, .018, .139), (1.692, .020, .146), (1.677, .015, .132)),
    'haken': ((1.786, .012, .118), (1.760, .014, .135), (1.732, .015, .147), (1.704, .018, .153), (1.680, .020, .151), (1.662, .012, .132)),
    'breit': ((1.782, .013, .113), (1.752, .016, .119), (1.724, .021, .130), (1.700, .028, .141), (1.683, .031, .142), (1.668, .022, .129)),
    'knolle': ((1.782, .011, .114), (1.752, .013, .120), (1.726, .017, .131), (1.704, .026, .148), (1.683, .029, .152), (1.664, .018, .134)),
    'boxer': ((1.782, .015, .113), (1.754, .020, .117), (1.726, .021, .123), (1.700, .024, .136), (1.683, .026, .138), (1.668, .018, .127)),
    'schmal': ((1.784, .009, .115), (1.754, .010, .125), (1.724, .011, .138), (1.700, .014, .149), (1.682, .016, .150), (1.666, .011, .133)),
    'lang': ((1.784, .011, .115), (1.754, .013, .125), (1.720, .015, .139), (1.690, .020, .152), (1.668, .023, .154), (1.652, .014, .134)),
}


def gastnase(b, haut, form='gerade', gross=1.0, farbe_=None, knick=0.0):
    """Nase mit Rücken, Flanken, Flügeln und Löchern, je Form ein eigenes Profil."""
    g = 'Head'
    f = farbe_ or mischen(haut, '#c8604a', .16)
    N = NASEN[form]
    q = []
    for i, (z, br, y) in enumerate(N):
        br *= gross
        y = -.108 - (y - .108) * gross
        kx = knick * (0, .7, 1.0, .5, .1, 0)[i]
        ry = y + .012
        q.append([b._punkt(p, g) for p in ((br * 1.65 + kx * .4, -.094, z), (br * 1.05 + kx, max(ry, y * .86) if i < 5 else -.106, z), (br * .62 + kx, y + .003, z), (br * .20 + kx, y, z),
                                          (-br * .20 + kx, y, z), (-br * .62 + kx, y + .003, z), (-br * 1.05 + kx, max(ry, y * .86) if i < 5 else -.106, z), (-br * 1.65 + kx * .4, -.094, z))])
    for a in range(5):
        for j in range(7):
            b.t = (.74, .90, 1.06, 1.16, 1.02, .90, .74)[j] * (.62 if a == 4 else 1.05 if a == 3 else 1)
            b._flaeche([q[a][j], q[a][j + 1], q[a + 1][j + 1], q[a + 1][j]], haut if a < 2 else mischen(haut, f, .55) if a == 2 else f, 'Farbe')
    b.t = .55
    b._flaeche(list(reversed(q[-1])), f, 'Farbe')
    b.t = 1.0
    z, br, y = N[4]
    br *= gross
    for v in (1, -1):
        b.loft([((v * br * .92, -.106, z + .015), br * .34, .009, g, .3), ((v * br * 1.02, -.110, z + .003), br * .50, .014, g, .3), ((v * br * .92, -.108, z - .009), br * .42, .011, g, .3)], f)
        b.plaettchen([(v * (br * .62 + dx * gross), -.1275 + abs(dx) * .5, z - .0135 + dz) for dx, dz in ((-.006, -.002), (.006, -.003), (.005, .003), (-.004, .003))], (0, -1, -.4), '#3a1a18', g)


def gastohr(b, v, m, h, haut, ab=.30, laeppchen=1.0):
    """Ohr mit Rand, innerer Leiste, Knorpel vor dem Gang und Läppchen."""
    g = 'Head'
    m = Vector(m)
    um = ((-.08, -.50 - .06 * laeppchen), (.10, -.50 - .05 * laeppchen), (.24, -.34), (.40, -.10), (.47, .14), (.42, .36), (.26, .50), (.04, .54), (-.16, .42), (-.24, .16), (-.22, -.18))
    def p(x, z, d):
        return m + Vector((v * d, 0, 0)) + Vector((v * (.30 + ab) * max(0, x + .24) * h * .78, (x + .24) * h * .80, z * h))
    a = [b._punkt(p(x, z, .006), g) for x, z in um]
    i_ = [b._punkt(p(x * .66 + .01, z * .70 + .02, .008), g) for x, z in um]
    t_ = [b._punkt(p(x * .52, z * .54 + .03, -.001), g) for x, z in um]
    h_ = [b._punkt(p(x * .82 - .08, z * .84, -.016), g) for x, z in um]
    n = len(um)
    rot_ = mischen(haut, '#c0503e', .22)
    for i in range(n):
        k = (i + 1) % n
        for x, y, col, t in ((a, i_, rot_, 1.08), (i_, t_, haut, .70)):
            b.t = t
            b._flaeche([x[i], x[k], y[k], y[i]], col, 'Farbe')
        b.t = .84
        b._flaeche([a[k], a[i], h_[i], h_[k]], haut, 'Farbe')
    b.t = .42
    b._flaeche(list(t_), rot_, 'Farbe')
    b.t = 1.0
    b._flaeche(list(h_), haut, 'Farbe')
    # Leiste in der Muschel und der kleine Knorpel davor
    strich(b, [p(.22, -.16, .009), p(.26, .10, .010), p(.10, .30, .009)], h * .10, (v, -.3, 0), haut, g, 1.05)
    b.kasten(p(-.17, -.08, .006), (.010, .012, .016), haut, g, spitz=(.6, .7))


def roete(b, ab, m, r, col, haut):
    """Färbt die Hautflächen um m, statt etwas aufzulegen: So folgt das Rot der Backe."""
    haut, col = (farbe(x) if isinstance(x, str) else x for x in (haut, col))
    for i in range(ab, len(b.f)):
        q = sum((b.v[k] for k in b.f[i]), Vector()) / len(b.f[i])
        if (q - m).length < r and max(abs(x - y) for x, y in zip(b.ff[i][:3], haut[:3])) < .02:
            b.ff[i] = col


def falten(b, h, haut, c):
    """Falten, Tränensäcke, Lidfalten, Sommersprossen, Narben und Röte liegen als flache Züge auf der Haut."""
    d = mischen(haut, '#5a2a24', .34)
    r = c.get('augenmass', .0255)
    for v in (1, -1):
        # Lidfalte über dem Auge, Mulde am inneren Augenwinkel
        h.zug([(v * (.049 + x), 1.752 + r * 1.10 - abs(x) * .28) for x in (-.022, -.008, .008, .022)], .0045, d, .92)
        saecke = c.get('saecke', .35)
        if saecke:
            for i in range(2 if saecke > .7 else 1):
                h.zug([(v * (.047 + x), 1.752 - r * (1.22 + .24 * i) - .007 * (1 - (x / .024) ** 2)) for x in (-.022, -.009, .009, .023)], .0050 + .002 * saecke, mischen(haut, '#6a3a5a', .22 + .25 * saecke), .92)
        if c.get('lidschatten'):
            h.zug([(v * (.049 + x), 1.752 + r * 1.02 - abs(x) * .20) for x in (-.020, -.006, .010, .027)], .013, c['lidschatten'], 1.0, ab=.0010)
        kraehe = c.get('kraehe', 0)
        for i in range(int(kraehe)):
            z = 1.758 - i * .010
            h.zug([(v * .080, z), (v * .089, z + .003 - .004 * i), (v * .097, z + .007 - .008 * i)], .0036, d, .95, .55)
        if c.get('mundfalte'):
            h.zug([(v * .048, 1.626), (v * .053, 1.612), (v * .050, 1.596)], .0052 * c['mundfalte'], d, .95)
        if c.get('wangenrot'):
            roete(b, h.ab, Vector((v * .070, -.095, 1.688)), .030, mischen(haut, '#d0483e', .17 * c['wangenrot']), haut)
        if c.get('nasenfalte', .6):
            h.zug([(v * .031, 1.688), (v * .042, 1.670), (v * .052, 1.648)], .0050, d, .96)
    for i in range(int(c.get('stirnfalten', 0))):
        z = 1.812 + i * .0135
        s = .006 * (-1) ** i
        h.zug([(-.052 + i * .006, z - .003), (-.024, z + .003 + s * .3), (.006, z), (.032, z + .004), (.055 - i * .005, z - .002)], .0046, d, .95)
    for v in (1, -1) if c.get('zornfalte') else ():
        h.zug([(v * .008, 1.768), (v * .010, 1.784), (v * .006, 1.800)], .0050 * c['zornfalte'], d, .92)
    if c.get('gruebchen'):
        h.zug([(0, 1.592), (.0005, 1.582), (0, 1.572)], .0055, d, .9)
    h.zug([(0, 1.664), (.0004, 1.657), (0, 1.650)], .0066, d, 1.02)  # Rinne unter der Nase
    h.zug([(-.018, 1.6115), (0, 1.6090), (.018, 1.6115)], .0060, d, .95)  # Schatten unter der Unterlippe
    zufall = random.Random(b.p['nr'] * 7)
    for i in range(int(c.get('sommersprossen', 0))):
        x = zufall.uniform(.016, .080) * (1 if i % 2 else -1)
        h.fleck(x, zufall.uniform(1.676, 1.716) - abs(x) * .08, zufall.uniform(.0018, .0030), mischen(haut, '#8a4a24', .55), 4)
    for x, z in c.get('pickel', ()):
        h.fleck(x, z, .0042, mischen(haut, '#c03a30', .55), 5)
        h.fleck(x, z + .0004, .0016, '#f0dcb0', 4, ab=.0022)
    for x, z in c.get('male', ()):
        p = h.vorn(x, z)
        if p:
            b.kugel(p[0], .0042, mischen(haut, '#3a1c14', .75), 'Head', 5, 3)
    for zug in c.get('narben', ()):
        h.zug(zug, .0060, mischen(haut, '#f0c8c0', .55), 1.1)
        (x0, z0), (x1, z1) = zug[0], zug[-1]
        for t in (.3, .6):
            x, z = x0 + (x1 - x0) * t, z0 + (z1 - z0) * t
            n = Vector((-(z1 - z0), x1 - x0)).normalized() * .007
            h.zug([(x - n.x, z - n.y), (x, z), (x + n.x, z + n.y)], .0028, mischen(haut, '#b06a60', .5))


# ---------- Haare ----------

FLUSS = {
    # Frisur: (Zahl, Länge, Breite, Richtung), Richtung bekommt den Ort auf dem Kopf
    'zopf_hoch': (56, .085, .012, lambda q: Vector((0, .105, 1.885)) - q),
    'bob': (54, .100, .015, lambda q: Vector((q.x * 7, .25 if q.y > 0 else -.1, -.9 if abs(q.x) > .05 or q.y > .05 else -.15))),
    'seitenscheitel': (52, .085, .012, lambda q: Vector((1.0 if q.x > -.045 else -.8, .35, -.35 if q.x > .04 or q.x < -.06 else .1))),
    'locken': (60, .042, .016, None),
    'hochstehend': (44, .060, .012, lambda q: Vector((q.x * 2, -.15, 1.0))),
    'wellen': (48, .100, .016, lambda q: Vector((q.x * 5, .1, -1.0))),
    'mittelscheitel': (50, .095, .013, lambda q: Vector((math.copysign(.8, q.x), .15, -1.0 if abs(q.x) > .05 else -.2))),
    'lang': (56, .120, .014, lambda q: Vector((math.copysign(.6, q.x), .15, -1.2 if abs(q.x) > .05 or q.y > .06 else -.1))),
    'geflochten': (56, .085, .010, lambda q: Vector((0, .160, 1.740)) - q),
    'kranz': (40, .055, .012, lambda q: Vector((q.x * .8, 1.0, -.45))),
    'flach': (54, .030, .010, lambda q: Vector((q.x * 2, -.4, -.8))),
    'wellig': (46, .062, .015, lambda q: Vector((math.copysign(.5, q.x), -.6, -.5))),
    'igel': (40, .034, .010, lambda q: Vector((q.x * 6, q.y * 5, .9))),
    'zurueck': (54, .095, .012, lambda q: Vector((-q.x * 1.2, 1.0, -.1 if q.z > 1.80 else -.5))),
    'geschoren': (90, .013, .007, lambda q: Vector((q.x * 2, .3, -1.0))),
    'halb_lang': (50, .110, .014, lambda q: Vector((1.0 if abs(q.x + .03) < .10 and q.z > 1.86 else .1, .05, -1.0))),
    'pony_lang': (54, .100, .014, lambda q: Vector((q.x * 3, -.5 if q.y < 0 else .2, -1.0))),
    'zopf_tief': (56, .090, .012, lambda q: Vector((-q.x * .5, 1.0, -.55))),
    'pony_kurz': (48, .070, .014, lambda q: Vector((q.x * 2, -1.0 if q.y < .06 else .1, -.8 if q.z < 1.84 else -.1))),
    'duenn': (30, .095, .005, lambda q: Vector((-1.0, .15, .1)) if q.z > 1.84 else Vector((0, .8, -.6))),
    'vokuhila': (52, .095, .014, lambda q: Vector((q.x * 3, .5, -1.0)) if q.z < 1.86 else Vector((q.x * 3, .6, .5))),
    'gel': (50, .100, .012, lambda q: Vector((q.x * .4, 1.0, .10 if q.z > 1.82 else -.35))),
}


def straehnen(b, haar_ab, c, art, saat, faktor=1.0):
    """Legt einzelne Strähnen auf die fertige Frisur, jede folgt der Form und hebt sich etwas ab."""
    if art not in FLUSS:
        return
    zahl, lang, breit, wohin = FLUSS[art]
    zufall = random.Random(saat)
    haar = Haut(b, haar_ab)
    alles = Haut(b)
    toene = [ton(c, f) for f in (.62, .80, 1.0, 1.22, 1.5)]
    mitte = Vector((0, .018, 1.765))
    ende, ab_v = len(b.f), len(b.v)
    gesetzt, versuche = 0, 0
    orte = []
    while gesetzt < zahl * faktor and versuche < zahl * 14:
        versuche += 1
        w, h = zufall.uniform(-math.pi, math.pi), math.asin(zufall.uniform(-.45, 1.0))
        d = Vector((math.sin(w) * math.cos(h), math.cos(w) * math.cos(h), math.sin(h)))
        t = alles.treffer(mitte + d * .6, mitte)
        if t is None or not haar_ab <= t[2] < ende or b.gew[b.f[t[2]][0]].get('Head', 0) < .99:
            continue
        p, n, _ = t
        if any((p - o).length < .75 * breit for o in orte):
            continue
        r = wohin(p) if wohin else Vector((zufall.uniform(-1, 1), zufall.uniform(-1, 1), zufall.uniform(-1, .4)))
        r = r + Vector((zufall.uniform(-.16, .16), zufall.uniform(-.16, .16), zufall.uniform(-.16, .16))) * r.length
        L = lang * zufall.uniform(.65, 1.2)
        punkte = [(p, n)]
        for _ in range(2):
            q, m = punkte[-1]
            s = r - m * r.dot(m)
            if s.length < 1e-4:
                break
            q = q + s.normalized() * L / 2
            t = haar.treffer(q + m * .05, q - m * .05)
            if t is None or (t[0] - q).length > .035:
                break
            punkte.append((t[0], t[1]))
            if wohin:
                r = wohin(t[0])
        if len(punkte) < 3:
            continue
        orte.append(p)
        col, hebt = zufall.choice(toene), breit * zufall.uniform(.28, .50)
        reihen = []
        for i, (q, m) in enumerate(punkte):
            a = punkte[min(i + 1, 2)][0] - punkte[max(i - 1, 0)][0]
            s = a.cross(m).normalized() * breit * (.42, .60, .10)[i]
            reihen.append([b._punkt(q + s - m * .002, 'Head'), b._punkt(q + m * hebt * (.45, 1.0, .75)[i], 'Head'), b._punkt(q - s - m * .002, 'Head')])
        for i in range(2):
            for j in range(2):
                b.t = (1.10, .82)[j]
                f = [reihen[i][j], reihen[i][j + 1], reihen[i + 1][j + 1], reihen[i + 1][j]]
                nn = (b.v[f[1]] - b.v[f[0]]).cross(b.v[f[3]] - b.v[f[0]])
                b._flaeche(f if nn.dot(punkte[i][1]) > 0 else f[::-1], col, 'Farbe')
        b.t = 1.0
        gesetzt += 1
    b.flach.update(range(ab_v, len(b.v)))


# ---------- Schmuck und Kram ----------

def gelenk(b, v, d, r, breit, col, seite=8, dicke=1.0):
    """Band um den Unterarm. d: Abstand von der Schulter."""
    x = lambda q: (v * (.19 * b.sx + q), 0, 1.45)
    g = 'LeftLowerArm' if v > 0 else 'RightLowerArm'
    r *= b.glied
    b.loft([(x(d - breit / 2), r, r * 1.08, g), (x(d), r * (1 + .06 * dicke), r * (1.08 + .06 * dicke), g), (x(d + breit / 2), r * .98, r * 1.06, g)], col, Z, Y, n=seite)


def tattoo(b, v, zuege, col='#2c3a4c', lang=.075):
    """Zeichnung außen auf dem Arm. zuege: Punkte (längs 0..1, quer -1..1)."""
    s = 'Left' if v > 0 else 'Right'
    h = Haut(b)
    for d0, bild in zuege:
        g = s + ('UpperArm' if d0 < .24 else 'LowerArm')
        for zug in bild:
            links, rechts, nn = [], [], []
            for i, (a, q) in enumerate(zug):
                e, f = zug[max(0, i - 1)], zug[min(len(zug) - 1, i + 1)]
                r = Vector((-(f[1] - e[1]) * .03, (f[0] - e[0]) * lang))
                r = r.normalized() * .0042
                for liste, k in ((links, 1), (rechts, -1)):
                    x, y = v * (.19 * b.sx + d0 + a * lang + r.x * k), q * .030 + r.y * k
                    t = h.treffer((x, y * 2.4 - .02, 1.75), (x, y * .2, 1.45))
                    if t is None:
                        break
                    liste.append(t[0] + t[1] * .0013)
                    n = t[1]
                nn.append(n)
            for i in range(min(len(links), len(rechts)) - 1):
                b.plaettchen([links[i], links[i + 1], rechts[i + 1], rechts[i]], nn[i], col, g)


BILDER = {
    'anker': (((0, 0), (1, 0)), ((.75, -.6), (.95, 0), (.75, .6)), ((.2, -.4), (.2, .4))),
    'herz': (((1, 0), (.4, -.8), (.1, -.5), (.25, 0), (.1, .5), (.4, .8), (1, 0)),),
    'blitz': (((0, .3), (.45, -.3), (.5, .35), (1, -.3)),),
    'flamme': (((1, -.8), (.3, -.6), (.6, -.2), (0, 0), (.6, .25), (.25, .6), (1, .8)),),
    'ringe': (((.1, -1), (.1, 0), (.1, 1)), ((.35, -1), (.35, 0), (.35, 1)), ((.6, -1), (.6, 0), (.6, 1))),
    'stern': (((0, 0), (.9, -.55), (.35, .75), (.35, -.75), (.9, .55), (0, 0)),),
    'welle': (((0, -.8), (.35, -.4), (0, 0), (.35, .4), (0, .8)), ((.4, -.8), (.75, -.4), (.4, 0), (.75, .4), (.4, .8))),
}


def kram(b, was, *a):
    """Ein Ding am Körper. Alles klein, alles mit eigener Farbe."""
    p, lang = b.p, b.p['aermel'] in ('lang', 'ueberlang')
    hand = .512 if lang else .485
    if was == 'bändchen':
        v, toene = a
        for i, col in enumerate(toene):
            gelenk(b, v, hand - i * .019, .038, .013, col, 7)
            if i == 0:
                b.kasten((v * (.19 * b.sx + hand), -.041 * b.glied, 1.462), (.012, .014, .026), col, 'LeftLowerArm' if v > 0 else 'RightLowerArm', rot=rot('x', 25), spitz=(1, .4))
    elif was == 'uhr':
        v, band, blatt = a
        gelenk(b, v, hand - .012, .039, .020, band, 8)
        g = 'LeftLowerArm' if v > 0 else 'RightLowerArm'
        m = Vector((v * (.19 * b.sx + hand - .012), 0, 1.45 + .043 * b.glied))
        b.loft([(m, .019, .019, g), (m + Z * .008, .017, .017, g)], '#b8b4ac', n=8)
        b.loft([(m + Z * .008, .013, .013, g), (m + Z * .0095, .013, .013, g)], blatt, n=8, unten=False)
    elif was == 'schweissband':
        v, col = a
        gelenk(b, v, hand - .035, .046, .058, col, 8, 1.4)
        gelenk(b, v, hand - .035, .049, .012, ton(col, 2.0), 8)
    elif was == 'tattoo':
        v, d, bild, *rest = a
        tattoo(b, v, ((d, BILDER[bild]),), *rest)
    elif was == 'bauchtasche':
        col, w = a
        z = .985
        b.band([(z, x, .020) for x in range(-180, 181, 24)], .026, .006, ton(col, .6))
        R = b.lage(z, w)
        q = b.auf(z, w, .052)
        b.kasten(q, (.150, .088, .060), col, 'Hips', rot=R, spitz=(.86, .82))
        b.kasten(q + R @ Vector((0, .018, .031)), (.120, .010, .006), '#c8c4b8', 'Hips', rot=R)
        b.kasten(q + R @ Vector((-.055, .012, .036)), (.008, .022, .006), '#d0a648', 'Hips', rot=R)
        b.kasten(q + R @ Vector((0, -.016, .031)), (.105, .036, .006), ton(col, 1.5), 'Hips', rot=R, spitz=(.9, .8))
    elif was == 'handy':
        w = a[0]
        b.platte(.865, w, (.052, .105, .014), farbe('#1c1c26'), 6 if w > 0 else -6, .016)
        b.platte(.905, w, (.040, .016, .016), farbe('#3a4a68'), 6 if w > 0 else -6, .016)
    elif was == 'schluessel':
        w = a[0]
        m, R = b.auf(.905, w, .030), b.lage(.905, w)
        b.ring(m, R, .017, .0032, '#c8c4b8', 'Hips', 8)
        for i, (dx, l) in enumerate(((-.010, .050), (.002, .060), (.013, .046))):
            b.kasten(m + R @ Vector((dx * 1.2, -.020 - l / 2, .004 + i * .002)), (.010, l, .003), ('#c8c4b8', '#d0a648', '#a8a49a')[i], 'Hips', rot=R @ rot('z', (i - 1) * 14))
    elif was == 'kette':
        col, anhaenger, tief = a
        for i in range(-7, 8):
            t = abs(i) / 7
            z = 1.47 - tief * (1 - t ** 1.7)
            b.kasten(b.auf(z, i * 8.5, .017), (.017, .010, .007), col if i % 2 else ton(col, .75), rumpfgewicht_(z), rot=b.lage(z, i * 8.5) @ rot('z', (-30 if i < 0 else 30 if i else 0)))
        z = 1.47 - tief - .022
        if anhaenger == 'herz':
            m, R = b.auf(z, 0, .020), b.lage(z, 0)
            for v in (1, -1):
                b.kasten(m + R @ Vector((v * .007, .003, 0)), (.015, .024, .008), '#d0405a', rumpfgewicht_(z), rot=R @ rot('z', v * 42), spitz=(.8, .8))
        elif anhaenger == 'muenze':
            m, R = b.auf(z, 0, .016), b.lage(z, 0)
            b.loft([(m, .018, .018, rumpfgewicht_(z)), (m + R @ Z * .006, .016, .016, rumpfgewicht_(z))], '#d0a648', R @ X, R @ Y, n=8)
        elif anhaenger == 'pfeife':
            m, R = b.auf(z, 0, .024), b.lage(z, 0)
            b.kasten(m, (.040, .020, .018), '#d8402e', rumpfgewicht_(z), rot=R)
            b.kugel(m + R @ Vector((-.014, -.008, 0)), .016, '#d8402e', rumpfgewicht_(z), 6, 4)
            b.kasten(m + R @ Vector((.008, .011, 0)), (.010, .004, .012), '#2a1010', rumpfgewicht_(z), rot=R)
        elif anhaenger == 'kreuz':
            b.platte(z, 0, (.007, .036, .006), farbe(col), 0, .018)
            b.platte(z + .006, 0, (.022, .007, .006), farbe(col), 0, .018)
    elif was == 'karte':
        col, t_ = a
        for v in (1, -1):
            b.band([(1.480, v * 44, .018), (1.41, v * 20, .020), (1.30, v * 7, .020), (1.215, v * 1, .022)], .011, .003, farbe(col))
        b.platte(1.165, 0, (.074, .100, .006), farbe('#ece6d6'), 4, .024)
        b.platte(1.195, 0, (.074, .026, .008), farbe(t_), 4, .024)
        for i in range(2):
            b.platte(1.160 - i * .018, 0, (.050 - i * .014, .006, .008), farbe('#4a4a54'), 4, .024)
    elif was == 'anstecker':
        for z, w, r, col in a:
            b.punkt(z, w, r, farbe(col), 7, .010)
            b.punkt(z, w, r * .5, ton(col, 2.2 if sum(farbe(col)[:3]) < 1 else .4), 5, .015)
    elif was == 'fleck':
        z, w, r, col = a
        zufall = random.Random(int(z * 900) + p['nr'])
        n = 9
        pts = []
        for i in range(n):
            q = r * zufall.uniform(.62, 1.15)
            pts.append(b.auf(z + math.sin(math.tau * i / n) * q * 1.25, w + math.cos(math.tau * i / n) * q * 380, p.get('fleck_ab', .004)))
        o = b._punkt(b.auf(z, w, p.get('fleck_ab', .004) + .001), rumpfgewicht_(z))
        rand = [b._punkt(q, rumpfgewicht_(z)) for q in pts]
        for i in range(n):
            b._flaeche([rand[i], rand[(i + 1) % n], o], col, 'Farbe')
    elif was == 'kippenschachtel':
        w, col = a
        b.platte(1.372, w, (.050, .050, .018), farbe('#ece6da'), 3, .012)
        b.platte(1.386, w, (.051, .018, .019), farbe(col), 3, .012)
    elif was == 'stift':
        w, col = a
        for i, c in enumerate(col):
            b.platte(1.378, w - 3 + i * 7, (.009, .058, .010), farbe(c), 0, .012)
    elif was == 'brosche':
        z, w = a
        m, R = b.auf(z, w, .016), b.lage(z, w)
        for i in range(6):
            b.kasten(m + R @ Vector((math.cos(i * math.tau / 6) * .013, math.sin(i * math.tau / 6) * .013, 0)), (.014, .008, .006), '#e0508a', rumpfgewicht_(z), rot=R @ rot('z', i * 60), spitz=(.7, .7))
        b.kasten(m + R @ Z * .004, (.012, .012, .008), '#f0cc60', rumpfgewicht_(z), rot=R)
    elif was == 'kopfhoerer':
        col = a[0]
        for i in range(-7, 8):
            w = 180 + i * 17
            b.kasten(b.auf(1.500, w, .034) + Z * .012, (.034, .012, .014), '#26262e', 'UpperChest', rot=rot('z', w))
        for v in (1, -1):
            m = Vector((v * .068, -.118, 1.492))
            R = rot('x', 78, 'z', v * 20)
            b.loft([(m, .034, .034, 'UpperChest'), (m + R @ Z * .022, .030, .030, 'UpperChest')], col, R @ X, R @ Y, n=9)
            b.loft([(m + R @ Z * .022, .020, .020, 'UpperChest'), (m + R @ Z * .026, .018, .018, 'UpperChest')], ton(col, 2.0), R @ X, R @ Y, n=7)
            b.loft([(m - R @ Z * .014, .030, .030, 'UpperChest'), (m, .036, .036, 'UpperChest')], '#26262e', R @ X, R @ Y, n=9)
    elif was == 'choker':
        b.loft([((0, .010, 1.515), .062 * a[1], .063 * a[1], 'Neck'), ((0, .009, 1.532), .061 * a[1], .062 * a[1], 'Neck')], a[0], n=10)
        b.kasten((0, -.053 * a[1], 1.519), (.012, .008, .014), '#c8c4b8', 'Neck')
    elif was == 'brille_am_kragen':
        z = 1.405
        for v in (1, -1):
            b.platte(z, v * 9, (.042, .034, .007), farbe('#1a1a22'), v * 6, .020)
            b.platte(z + .006, v * 10, (.014, .008, .009), farbe('#6a7a98'), v * 24, .020)
        b.platte(z + .012, 0, (.020, .006, .007), farbe(a[0]), 0, .020)
        b.platte(z + .030, 0, (.050, .007, .010), farbe(a[0]), 0, .014)


def kram_kopf(b, h, was, *a):
    g = 'Head'
    if was == 'nasenring':
        z, br, y = NASEN[b.c.get('nase', 'gerade')][4]
        b.ring((a[0] * br * .95, -y + .004, z - .008), rot('y', 90), .0085, .0020, a[1], g, 7)
    elif was == 'nasenstecker':
        z, br, y = NASEN[b.c.get('nase', 'gerade')][4]
        b.kugel((a[0] * br * 1.25, -.119, z + .004), .0042, a[1], g, 5, 3)
    elif was == 'lippenring':
        p = h.vorn(a[0] * .020, 1.622)
        if p:
            b.ring(p[0] + Vector((0, -.002, -.003)), rot('y', 90), .0085, .0021, a[1], g, 7)
    elif was == 'braue':
        for dz in (.018, -.004):
            p = h.vorn(a[0] * .078, 1.798 + dz)
            if p:
                b.kugel(p[0] + p[1] * .003, .0046, a[1], g, 5, 3)
    elif was == 'stecker':
        v, n, col = a
        for i in range(n):
            b.kugel((v * (.112 + i * .0035), .012 + i * .010, 1.689 + i * .016), .0050, col, g, 5, 3)
    elif was == 'kippe_ohr':
        v = a[0]
        b.loft([((v * .118, -.052, 1.775), .0050, .0050, g), ((v * .124, .010, 1.782), .0050, .0050, g)], '#f0ece0', X, Z, n=6)
        b.loft([((v * .124, .010, 1.782), .0052, .0052, g), ((v * .125, .034, 1.784), .0052, .0052, g)], '#d08a4a', X, Z, n=6)
    elif was == 'brille_im_haar':
        for v in (1, -1):
            q = Vector((v * .044, -.088, 1.878))
            R = rot('x', -42, 'z', v * 6)
            b.kasten(q, (.076, .010, .050), '#241a26', g, rot=R, spitz=(.86, 1))
            b.kasten(q + R @ Vector((0, -.004, .027)), (.082, .012, .007), a[0], g, rot=R)
            b.kasten(q + R @ Vector((v * -.012, -.0065, .004)), (.010, .003, .030), '#7a6a98', g, rot=R @ rot('y', 24))
            b.kasten((v * .104, -.020, 1.852), (.007, .125, .009), a[0], g, rot=rot('x', 14, 'z', v * -14))
        b.kasten((0, -.094, 1.886), (.020, .010, .008), a[0], g, rot=rot('x', -42))
    elif was == 'schweiss':
        for x, z in a:
            p = h.vorn(x, z)
            if p:
                b.zacke(p[0], (0, -.25, 1), .0052, .015, '#b8d4e0', g, 5)


def rumpfgewicht_(z):
    from figuren import rumpfgewicht
    return rumpfgewicht(z)


def naehte(b):
    """Nähte, Säume und Taschen an Oberteil und Hose."""
    from figuren import H
    p = b.p
    F = (lambda f: ton(p['fest'], f)) if 'fest' in p else H
    art = p['oberteil']
    zu = 0 if art in ('traeger', 'bauchfrei', 'tank', 'unterhemd') else .003
    saum = 1.185 if art == 'bauchfrei' else .925 if b.voll > .6 else .90
    if art not in ('weste', 'bomber', 'offen'):
        ab = zu + (.016 if art in ('weit', 'pulli', 'pulli_ohne', 'bluse_weit') else .020 if p.get('locker') else .013 if zu == 0 else 0) 
        for v in (1, -1):
            b.linie(saum + .030, v * 12, v * 168, .0045, F(.55), ab, 6)
            # Falten ziehen von der Achsel schräg zum Bund
            for w0, z0, w1, z1 in ((74, 1.32, 40, 1.17), (62, 1.24, 30, 1.09), (112, 1.30, 146, 1.12)):
                m = b.lage((z0 + z1) / 2, v * (w0 + w1) / 2) @ Z
                strich(b, [b.auf(z0 + (z1 - z0) * t, v * (w0 + (w1 - w0) * t), ab - .001 + .003 * math.sin(t * math.pi)) for t in (0, .5, 1)], .012, m, F(.62), rumpfgewicht_((z0 + z1) / 2))
    if p.get('unterteil', 'lang') in ('lang', 'hochwasser', 'kurz'):
        hose = p['hose']
        faden = mischen(hose, '#d8a860', .45)
        for v in (1, -1):
            # Taschenbogen vorn, Naht an der Seite, Tasche hinten mit Absteppung
            strich(b, [b.auf(z, v * w, .006) for z, w in ((.915, 26), (.888, 36), (.868, 52), (.862, 66))], .0040, b.lage(.88, v * 44) @ Z, faden, 'Hips', 1.0, False)
            m = b.lage(.87, v * 145) @ Z
            strich(b, [b.auf(z, v * w, .0105) for z, w in ((.898, 125), (.835, 128), (.822, 145), (.835, 162), (.898, 165))], .0040, m, faden, 'Hips', 1.0, False)
            strich(b, [b.auf(z, v * w, .0110) for z, w in ((.866, 130), (.856, 145), (.866, 160))], .0036, m, faden, 'Hips', 1.0, False)


# ---------- Wer ist wer ----------
# Kopf: kinn_vor, kinn_breit, kinn_lang, joch, wange, wulst, fliehend, schlaefe, hoch in m oder als Anteil
# lippen: 1 normal, größer ist voller

CHARAKTER = {
    1: dict(nase='stups', kinn_vor=.006, kinn_breit=-.22, joch=.004, lippen=1.35, sommersprossen=16, wangenrot=1.0, saecke=.2, nasenfalte=0, kopf=(('nasenring', 1, '#d8d4c8'),), kram=(('bändchen', 1, ('#d0509a', '#e0b030', '#2f8a8a')), ('kette', '#d8d4c8', 'herz', .085), ('tattoo', -1, .33, 'welle'))),
    2: dict(nase='schmal', kinn_vor=.010, kinn_breit=-.34, kinn_lang=.008, joch=.007, wange=-.007, lippen=.75, mundfalte=1.0, zornfalte=1.0, saecke=.6, kopf=(('stecker', 1, 1, '#ece6da'), ('stecker', -1, 1, '#ece6da')), kram=(('uhr', 1, '#4a2f22', '#ece6da'), ('bändchen', -1, ('#e0b030',)))),
    3: dict(nase='knolle', wulst=.006, wange=.007, lippen=1.0, stirnfalten=3, kraehe=3, wangenrot=1.4, saecke=.8, kram=(('kippenschachtel', 36, '#c0342a'), ('uhr', -1, '#26262e', '#d8d0b8'), ('schluessel', 70))),
    4: dict(nase='breit', wange=.004, joch=.003, kinn_breit=-.10, lippen=1.7, wangenrot=.6, saecke=.2, nasenfalte=0, kopf=(('stecker', 1, 3, '#d0a648'), ('stecker', -1, 3, '#d0a648')), kram=(('bändchen', -1, ('#3f9a5a', '#d0402e')), ('kette', '#d0a648', 'muenze', .070), ('handy', 145))),
    5: dict(nase='boxer', kinn_lang=.010, kinn_breit=-.12, fliehend=.010, schlaefe=.006, lippen=.85, sommersprossen=22, pickel=((.060, 1.655), (-.030, 1.590)), saecke=.4, kopf=(('nasenstecker', -1, '#d8d4c8'),), kram=(('bauchtasche', '#2f8a8a', 28), ('bändchen', 1, ('#e07a2a', '#7a4ab0')))),
    6: dict(nase='gerade', haar=.85, wange=.009, kinn_breit=.06, lippen=1.35, lidschatten='#4a86a8', kraehe=3, mundfalte=1.2, stirnfalten=1, saecke=.8, wangenrot=1.4, male=((-.052, 1.652),), kopf=(('stecker', 1, 1, '#d0a648'), ('stecker', -1, 1, '#d0a648')), kram=(('uhr', 1, '#d0a648', '#ece6da'), ('brosche', 1.36, 38), ('bändchen', -1, ('#d0402e',)))),
    7: dict(nase='boxer', wulst=.011, kinn_vor=.007, kinn_breit=.16, gruebchen=True, joch=.004, lippen=.8, stirnfalten=3, zornfalte=1.5, mundfalte=1.0, saecke=.7, stoppeln=70, narben=(((.036, 1.812), (.052, 1.834), (.060, 1.852)),), kram=(('kette', '#d0a648', 'kreuz', .055), ('uhr', 1, '#c8c4b8', '#1c2a48'), ('tattoo', -1, .36, 'flamme'))),
    8: dict(nase='haken', kinn_lang=.012, kinn_breit=-.24, wange=-.012, joch=.006, schlaefe=.006, lippen=1.1, saecke=.9, stoppeln=36, kram=(('kopfhoerer', '#b8402e'), ('bändchen', 1, ('#2f6fb0', '#d8d0c4', '#d0509a')), ('tattoo', -1, .34, 'ringe'))),
    9: dict(nase='gerade', kinn_vor=.004, kinn_breit=-.20, joch=.007, wange=-.004, lippen=1.6, wangenrot=.9, saecke=0, nasenfalte=0, lidschatten='#7a4a6a', kopf=(('nasenstecker', 1, '#e0d8c8'), ('brille_im_haar', '#d0a648')), kram=(('bändchen', 1, ('#3f9a5a', '#e0b030', '#d0509a', '#2f6fb0')), ('tattoo', 1, .10, 'stern'), ('bauchtasche', '#c8508a', -34))),
    10: dict(nase='breit', kinn_breit=-.24, joch=.008, wange=-.006, lippen=1.45, saecke=.6, zornfalte=.9, kopf=(('stecker', 1, 4, '#d8d4c8'),), kram=(('bändchen', 1, ('#f2efe8', '#7a4ab0')), ('anstecker', (1.34, 34, .017, '#e0b030'), (1.29, 40, .014, '#d0402e')))),
    11: dict(nase='knolle', wulst=.005, wange=.010, lippen=1.2, stirnfalten=3, kraehe=2, mundfalte=1.4, wangenrot=2.0, saecke=1.0, stoppeln=44, kopf=(('schweiss', (-.074, 1.80), (.066, 1.822), (.082, 1.786)),), kram=(('stift', 34, ('#2f6fb0', '#c0342a')), ('uhr', 1, '#4a2f22', '#ece6da'), ('fleck', 1.16, -30, .034, (.17, .17, .17, 0.0)))),
    12: dict(nase='haken', kinn_vor=-.004, kinn_breit=-.05, wange=-.004, lippen=.7, stirnfalten=4, kraehe=3, mundfalte=1.6, zornfalte=1.2, saecke=1.0, male=((.060, 1.664),), stoppeln=26, kram=(('uhr', 1, '#4a2f22', '#d8c890'), ('stift', 34, ('#1c1c24',)), ('brille_am_kragen', '#8a5a2e'))),
    13: dict(nase='breit', wange=.005, wulst=.006, kinn_breit=.10, lippen=.8, kraehe=2, zornfalte=1.0, wangenrot=1.2, saecke=.7, stoppeln=40, narben=(((-.066, 1.706), (-.072, 1.686), (-.070, 1.664)),), kram=(('kette', '#26262e', 'pfeife', .150), ('schweissband', 1, '#d8d0c4'), ('schluessel', -62))),
    14: dict(nase='boxer', wulst=.008, kinn_vor=.005, kinn_breit=.10, joch=.006, wange=-.005, lippen=1.0, zornfalte=1.4, stirnfalten=2, saecke=.9, stoppeln=56, narben=(((.030, 1.786), (.036, 1.804), (.034, 1.822)),), kopf=(('kippe_ohr', -1),), kram=(('tattoo', 1, .09, 'anker'), ('tattoo', -1, .10, 'herz', '#8a2a34'), ('fleck', 1.13, 22, .036, '#a08a5a'), ('bändchen', 1, ('#d0402e',)))),
    15: dict(nase='breit', wulst=.013, kinn_vor=.010, kinn_breit=.24, gruebchen=True, joch=.007, fliehend=.008, lippen=.9, zornfalte=1.6, stirnfalten=2, saecke=.6, stoppeln=50, kopf=(('stecker', -1, 1, '#d8d4c8'),), kram=(('tattoo', 1, .07, 'flamme'), ('tattoo', -1, .34, 'blitz'), ('schweissband', -1, '#1c1c24'), ('kette', '#c8c4b8', 'muenze', .075))),
    16: dict(nase='boxer', wulst=.005, kinn_vor=.006, kinn_breit=.14, wange=.006, lippen=1.2, zornfalte=1.1, saecke=.6, wangenrot=1.0, narben=(((-.026, 1.804), (-.040, 1.818), (-.056, 1.822)),), kopf=(('stecker', 1, 3, '#d8d4c8'), ('stecker', -1, 2, '#d8d4c8')), kram=(('tattoo', 1, .32, 'blitz'), ('schweissband', -1, '#b8402e'), ('bändchen', 1, ('#1c1c24', '#1c1c24')))),
    17: dict(nase='breit', wulst=.004, kinn_breit=.02, joch=.010, wange=-.005, lippen=1.5, zornfalte=1.0, saecke=.4, kopf=(('braue', 1, '#d8d4c8'), ('stecker', -1, 4, '#d0a648')), kram=(('tattoo', 1, .09, 'stern'), ('tattoo', -1, .32, 'ringe'), ('kette', '#c8c4b8', '', .050), ('bändchen', 1, ('#e07a2a',)))),
    18: dict(nase='stups', kinn_breit=-.26, joch=.005, wange=-.004, lippen=1.25, lidschatten='#3a2a44', saecke=.8, zornfalte=.7, kopf=(('lippenring', 1, '#d8d4c8'), ('stecker', -1, 5, '#d8d4c8')), kram=(('choker', '#1c1c24', .90), ('schweissband', 1, '#7a2a4a'), ('tattoo', -1, .33, 'herz', '#8a2a4a'), ('anstecker', (1.32, 32, .016, '#c8c4b8')))),
    19: dict(nase='stups', kinn_breit=-.18, wange=.004, lippen=1.35, sommersprossen=14, saecke=.3, nasenfalte=0, stirnfalten=1, kopf=(('stecker', 1, 1, '#ece6da'), ('stecker', -1, 1, '#ece6da')), kram=(('bändchen', -1, ('#e0b030', '#d0509a')), ('kette', '#d8d4c8', 'herz', .06), ('anstecker', (1.33, -36, .016, '#e0b030')))),
    20: dict(nase='breit', haar=.45, wange=.010, lippen=1.4, kraehe=3, mundfalte=1.0, stirnfalten=2, saecke=.8, wangenrot=1.2, kopf=(('stecker', 1, 1, '#d0a648'), ('stecker', -1, 1, '#d0a648')), kram=(('brosche', 1.30, 40), ('uhr', 1, '#d0a648', '#ece6da'), ('bändchen', -1, ('#d0402e', '#3f9a5a')))),
    21: dict(nase='lang', kinn_breit=-.28, kinn_lang=.006, wange=-.006, joch=.004, lippen=1.0, saecke=.7, stirnfalten=1, sommersprossen=8, kopf=(('stecker', 1, 2, '#d8d4c8'), ('stecker', -1, 2, '#d8d4c8')), kram=(('uhr', 1, '#26262e', '#ece6da'), ('handy', -145), ('bändchen', -1, ('#2f8a8a',)))),
    22: dict(nase='knolle', kinn_vor=-.007, kinn_breit=-.14, wange=.005, lippen=1.2, pickel=((.056, 1.660), (-.066, 1.676), (-.020, 1.592), (.030, 1.820)), saecke=.6, stirnfalten=1, kram=(('karte', '#2f6fb0', '#d0402e'), ('uhr', -1, '#26262e', '#6ab0a0'), ('handy', 145))),
    23: dict(nase='haken', kinn_vor=-.006, kinn_lang=.010, kinn_breit=-.26, wange=-.011, joch=.005, schlaefe=.006, lippen=.7, stirnfalten=4, mundfalte=1.0, saecke=.8, male=((-.058, 1.640),), kram=(('uhr', 1, '#4a2f22', '#ece6da'), ('bändchen', -1, ('#e0b030',)), ('stift', 36, ('#2f6fb0',)))),
    24: dict(nase='knolle', wulst=.004, wange=.010, lippen=1.3, stirnfalten=2, kraehe=2, wangenrot=1.6, saecke=.9, stoppeln=60, kopf=(('schweiss', (.070, 1.812), (-.080, 1.79)),), kram=(('schluessel', -66), ('uhr', 1, '#26262e', '#d8d0b8'), ('bändchen', -1, ('#e07a2a', '#2f6fb0')))),
    'malte': dict(nase='haken', kinn_vor=.002, wange=-.006, joch=.006, lippen=.9, saecke=.5, stirnfalten=2, wangenrot=1.0, sommersprossen=8, haar=.5, kram=(('bändchen', 1, ('#3f9a5a', '#e0b030')),)),
    'banane': dict(nase='knolle', wulst=.003, wange=.005, lippen=1.2, saecke=1.4, wangenrot=1.6, stoppeln=18, haar=0),
    'kai': dict(nase='schmal', kinn_vor=.007, kinn_breit=-.26, kinn_lang=.008, wange=-.012, joch=.009, schlaefe=.006, lippen=1.0, saecke=1.0, pickel=((.052, 1.600), (-.066, 1.660)), stoppeln=22, haar=1.5, kopf=(('braue', -1, '#d8d4c8'), ('stecker', 1, 3, '#d0a648')), kram=(('kette', '#d0a648', 'muenze', .070),)),
    'detlef': dict(nase='knolle', wange=.008, kinn_vor=.005, kinn_breit=.10, wulst=.005, lippen=1.2, stirnfalten=2, mundfalte=1.4, wangenrot=1.3, saecke=.3, haar=.1, kopf=(('stecker', -1, 1, '#f0c24a'),)),
    'gast': dict(nase='gerade', wange=.005, kinn_breit=.05, lippen=1.2, stirnfalten=1, kraehe=2, wangenrot=1.4, saecke=.5, stoppeln=30, sommersprossen=8, haar=1.0, kram=(('uhr', 1, '#d8c890', '#ece6da'), ('bändchen', -1, ('#d0509a',)))),
}
