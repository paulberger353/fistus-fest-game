"""Fistus' Hand als eine Form mit Gelenken. haende.py stellt daraus jede Haltung der Ich-Sicht, die Filmfigur bekommt dieselbe Hand
mit einem Knochen je Fingerglied.

Rechte Hand: Handgelenk im Ursprung, Finger nach +Y, Handfläche nach -Z, Daumen nach -X. Links ist gespiegelt."""
from fistus_teile import *

HAUT_, DUNKEL, ROT_, NAGEL, DRECK, HAAR_ = '#dba583', '#c68c6c', '#d4937a', '#eec6ae', '#6a4a38', '#6b4a35'
INNEN, LINIE, SCHWIELE, KUPPE = '#e2a68c', '#a8644e', '#e8c096', '#de8f78'

# Beugung je Fingerglied in Grad, vom Zeige- zum kleinen Finger. Zuletzt der Daumen: Richtung der drei Glieder, dann wie weit die Finger spreizen
FAUST = [(78, 98, 62), (80, 100, 62), (82, 100, 62), (84, 100, 62)]
GRIFF = [(46, 62, 48), (50, 64, 48), (54, 66, 48), (58, 68, 48)]
OFFEN = [(4, 8, 6), (2, 6, 5), (4, 8, 6), (8, 12, 8)]
LOCKER = [(24, 30, 18), (30, 36, 22), (36, 42, 26), (42, 48, 28)]
HALTUNG = {
    'faust': (FAUST, ((-.10, .55, -.62), (.95, .22, -.22), (.96, .10, -.10)), 0),
    'griff': (GRIFF, ((-.35, .55, -.75), (.30, .62, -.72), (.62, .52, -.58)), 0),
    'offen': (OFFEN, ((-.78, .60, -.15), (-.60, .80, -.10), (-.48, .87, -.05)), 7),
    'locker': (LOCKER, ((-.50, .72, -.48), (-.20, .86, -.47), (.0, .88, -.47)), 2),
    # Um eine Flasche, einen Becher oder Döner gelegt
    'glas': ([(36, 46, 34), (38, 48, 34), (40, 50, 36), (44, 52, 36)], ((-.55, .45, -.72), (-.05, .55, -.84), (.35, .60, -.72)), 0),
    # Fest um einen Flaschenhals
    'hals': ([(62, 74, 50), (64, 74, 50), (66, 76, 50), (70, 78, 52)], ((-.35, .50, -.78), (.45, .45, -.77), (.85, .25, -.45)), 0),
    # Daumen und Zeigefinger halten etwas Kleines
    'spitz': ([(52, 42, 20), (60, 60, 30), (70, 78, 40), (78, 86, 50)], ((-.25, .50, -.75), (.05, .60, -.80), (.25, .75, -.60)), 0),
    # Hohle Hand, in der etwas liegt
    'teller': ([(14, 20, 12), (12, 18, 12), (14, 20, 14), (18, 24, 16)], ((-.80, .55, -.22), (-.55, .80, -.22), (-.40, .90, -.15)), 4),
    'mittelfinger': ([FAUST[0], (-4, 3, 2), FAUST[2], FAUST[3]], ((-.10, .55, -.62), (.95, .22, -.22), (.96, .10, -.10)), 0),
}
# Grundstellung der Filmhand: fast gestreckt, leicht gespreizt, damit sich jedes Glied sauber beugt
FILMHAND = ([(6, 9, 6), (5, 8, 6), (6, 9, 7), (8, 11, 8)], ((-.72, .62, -.30), (-.55, .80, -.24), (-.44, .87, -.20)), 6)
GLIED = [(.044, .028, .023), (.048, .032, .024), (.045, .029, .023), (.036, .022, .020)]
DICK = [.0140, .0145, .0138, .0122]
WURZELN = [(-.0395, .084, .001), (-.0130, .090, .003), (.0135, .087, .002), (.0385, .078, -.002)]
DAUMEN = (Vector((-.036, .032, -.007)), (.042, .035, .027), .0165)
FINGER = ('Index', 'Middle', 'Ring', 'Little', 'Thumb')
GLIEDER = (('Proximal', 'Intermediate', 'Distal'), ('Metacarpal', 'Proximal', 'Distal'))
#        y, halbe Breite, Höhe oben, Tiefe unten, Verschiebung
TELLER = ((-.060, (.0290, .0215, .0225, 0)), (-.040, (.0290, .0215, .0225, 0)), (-.012, (.0305, .0210, .0220, 0)), (.014, (.0370, .0200, .0215, -.001)), (.040, (.0465, .0185, .0200, -.001)), (.064, (.0520, .0165, .0175, 0)), (.090, (.0525, .0145, .0150, 0)))


class Finger:
    """Gelenke p[0..3], je Glied Richtung d, Beugeachse q, Rücken a und Halbmesser"""

    def __init__(self, nr, wurzel, richtungen, laengen, r, quer):
        self.nr, self.r, self.l = nr, r, laengen
        self.p, self.d, self.q, self.a = [Vector(wurzel)], [], [], []
        for d, l in zip(richtungen, laengen):
            d = Vector(d).normalized()
            q = (Vector(quer) - d * d.dot(Vector(quer))).normalized()
            a = q.cross(d)
            if not self.a and a.z < 0 or self.a and a.dot(self.a[-1]) < 0:
                a = -a
            self.d.append(d)
            self.q.append(q)
            self.a.append(a)
            self.p.append(self.p[-1] + d * l)

    def dick(self, i):
        return self.r * (1 - i * .075)

    def ort(self, m):
        """Nächstes Glied: (Nummer, Anteil darauf, Abstand von der Mittellinie, Anteil zum Rücken hin, Anteil quer)"""
        best = None
        for i in range(3):
            w = m - self.p[i]
            t = w.dot(self.d[i]) / self.l[i]
            k = max(0.0, min(1.0, t))
            v = m - (self.p[i] + self.d[i] * self.l[i] * k)
            if best is None or v.length < best[2]:
                n = v.normalized() if v.length > 1e-6 else self.a[i]
                best = (i, t, v.length, n.dot(self.a[i]), n.dot(self.q[i]))
        return best


def stelle_finger(beugen, daumen, spreizen, zu):
    fs = []
    for i, w in enumerate(WURZELN):
        s = math.radians((i - 1.4) * spreizen)
        a, richt = 0, []
        for g in beugen[i]:
            a += g
            t = math.radians(a)
            richt.append((math.sin(s) * math.cos(t), math.cos(s) * math.cos(t), -math.sin(t)))
        fs.append(Finger(i, w, richt, GLIED[i], DICK[i], (math.cos(s), -math.sin(s), 0)))
    fs.append(Finger(4, DAUMEN[0], daumen, DAUMEN[1], DAUMEN[2], (0, 1, .6) if zu else (.55, .1, .85)))
    return fs


def hand_feld(fs, zu):
    teller = weich
    welle = wellen(33, .035)
    def f(x, y, z):
        br, ho, ti, o = weich(y, TELLER)
        px = x - o
        q = (np.abs(px / br) ** 2.7 + np.abs(z / np.where(z > 0, ho, ti)) ** 2.7) ** (1 / 2.7)
        rr = np.sqrt(px * px + z * z)
        d = rr * (1 - 1 / np.maximum(q, .05)) * .92
        d = smax(d, y - .0835, .014)
        # Hohle Hand: Mulde zwischen Daumenballen und Handkante
        d = d + .0050 * gl(x, .000, .020) * gl(y, .038, .030) * (z < 0)
        d = smin(d, kapsel((-.017, -.002, -.010), DAUMEN[0] + Vector((.003, .002, -.002)), .0170, .0180)(x, y, z), .014)
        d = smin(d, kugel((-.031, .030, -.0125), (.0175, .030, .0145))(x, y, z), .010)
        d = smin(d, kugel((.0320, .026, -.0105), (.0155, .034, .0145))(x, y, z), .012)
        # Ballen unter den Fingern
        for w in WURZELN:
            d = smin(d, kugel((w[0] * .95, w[1] - .012, -.0105), (.0110, .0095, .0072))(x, y, z), .008)
        # Sehnen als Grate zu jedem Knöchel, Adern quer darüber
        for i, w in enumerate(WURZELN):
            d = smin(d, kapsel((w[0] * .42, -.022, .0158), (w[0], w[1] - .010, w[2] + DICK[i] * .80), .0036, .0044)(x, y, z), .007)
        for ader in (((.004, -.036, .0208), (.013, .002, .0206), (.0215, .034, .0180), (.0265, .060, .0155)), ((.013, .002, .0206), (.002, .030, .0200), (.0005, .052, .0186)), ((-.016, -.020, .0190), (-.024, .014, .0180), (-.027, .040, .0165))):
            d = smin(d, zug([(p, .0017) for p in ader], .003)(x, y, z), .0030)
        # Elle steht am Handgelenk vor
        d = smin(d, kugel((.0225, -.040, .0125), (.0080, .0100, .0085))(x, y, z), .010)
        for i, fi in enumerate(fs[:4]):
            w, r = fi.p[0], fi.r
            wurzel = kapsel(w - Vector((w.x * .10, .016, .001)), w + fi.d[0] * fi.l[0] * .30, r * 1.02, r * 1.0)(x, y, z)
            d = smin(d, wurzel, .009)
            # Knöchel
            d = smin(d, kugel(w + Vector((0, .001 if zu else -.003, r * (.50 if zu else .30))), r * (.98 if zu else .86))(x, y, z), .005)
        d = d - .0005 * welle(x, y, z)
        for fi in fs:
            r = fi.r
            teile_ = []
            for i in range(3):
                a, e, k = fi.p[i], fi.p[i + 1], fi.dick(i)
                if i == 2:
                    e = e + fi.d[2] * r * .02
                teile_.append(kapsel(a, a + (e - a) * .5, k * (1.0 if i else 1.02), k * .93)(x, y, z))
                teile_.append(kapsel(a + (e - a) * .5, e, k * .93, k * (.97 if i < 2 else .86))(x, y, z))
                # Fleischige Unterseite, an der Kuppe am dicksten
                m = a + (e - a) * (.52 if i < 2 else .62) - fi.a[i] * k * .26
                teile_.append(kapsel(m - fi.d[i] * fi.l[i] * .16, m + fi.d[i] * fi.l[i] * .16, k * .82)(x, y, z))
                if i:
                    # Gelenk: knochig, oben breit
                    am = (fi.a[i] + fi.a[i - 1]).normalized()
                    for s in (-.34, .34):
                        teile_.append(kugel(a + am * k * .24 + fi.q[i] * k * s, k * .80)(x, y, z))
            g = teile_[0]
            for t in teile_[1:]:
                g = smin(g, t, .0045)
            # Hautfalten über und unter den Gelenken
            for i in (1, 2):
                j, k = fi.p[i], fi.dick(i)
                am = (fi.a[i] + fi.a[i - 1]).normalized()
                dm = (fi.d[i] + fi.d[i - 1]).normalized()
                s = (x - j.x) * dm.x + (y - j.y) * dm.y + (z - j.z) * dm.z
                h = (x - j.x) * am.x + (y - j.y) * am.y + (z - j.z) * am.z
                nah = np.exp(-((x - j.x) ** 2 + (y - j.y) ** 2 + (z - j.z) ** 2) / (k * 1.55) ** 2)
                g = g + nah * (h > k * .3) * .0011 * (gl(s, 0, .0011) + .8 * gl(s, .0032, .0010) + .8 * gl(s, -.0032, .0010))
                g = g + nah * (h < -k * .3) * .0014 * gl(s, 0, .0014)
            if fi.nr == 4:
                d = smin(d, g, .008)
            else:
                # Finger berühren die Handfläche, verschmelzen aber nicht mit ihr
                d = smin(d, g, .0012)
        # Handlinien
        for linie, b_, t in ((((-.026, .070), (-.014, .056), (-.007, .038), (-.007, .016), (-.012, -.004)), .0016, .0017), (((-.026, .068), (-.006, .055), (.012, .047), (.024, .034)), .0015, .0015), (((-.008, .077), (.004, .067), (.022, .062), (.034, .062)), .0015, .0015)):
            d = d - rille(x, y, linie, b_, -t, .2) * -1 * (z < -.004)
        for y0 in (-.024, -.031):
            d = d + .0010 * gl(y, y0 + .003 * np.abs(x) / .03, .0013) * (z < 0)
        return np.maximum(d, -.046 - y)
    return f


def farbe_an(fs, zu):
    fleckig = wellen(12, .035)
    def f(m, n):
        best = min((fi.ort(m) + (fi,) for fi in fs), key=lambda q: q[2] / q[5].r)
        i, t, ab, rauf, quer, fi = best
        k = fi.dick(i)
        c, ton = HAUT_, 1.0
        if ab < k * 1.45 and not (i == 0 and t < .02):
            n_auf = n.dot(fi.a[i])
            gelenk = min(abs(t) * fi.l[i], abs(1 - t) * fi.l[i] if i < 2 else 9) / k
            if n_auf > .15 and gelenk < .75:
                c = wmix(HAUT_, ROT_, 1.0 - gelenk * .8)
            elif n_auf < -.35:
                c = KUPPE if i == 2 and t > .35 else INNEN
                if gelenk < .22 and i + t > .6:
                    c, ton = wmix(INNEN, LINIE, .5), .9
            if i == 0 and t < .25 and n_auf > .3:
                c = ROT_ if zu else wmix(HAUT_, ROT_, .6)
        elif n.z < -.25:
            c = INNEN
            if fleckig(m.x, m.y, m.z) > .75:
                c = wmix(INNEN, '#b07a5c', .45)
        else:
            for w, r in zip(WURZELN, DICK):
                l = (m - Vector((w[0], w[1] - .002, w[2] + r * .9))).length
                if l < r * 1.15:
                    c = ROT_ if zu else wmix(HAUT_, ROT_, .65)
            if fleckig(m.x, m.y, m.z) > .8:
                c = wmix(c, DUNKEL, .45)
        return c, HAUT, T_HAND, ton
    return f


def hand(b, haltung, fein_=1, gew=None, setz=None, kleinkram=True):
    """Baut die rechte Hand in b. haltung: Name oder Angaben wie in HALTUNG. gew(finger) -> Gewichtsfunktion, setz: Abbildung an ihren Platz"""
    name = haltung if isinstance(haltung, str) else ''
    beugen, daumen, spreizen = HALTUNG[haltung] if name else haltung
    zu = name in ('faust', 'mittelfinger')
    fs = stelle_finger(beugen, daumen, spreizen, zu)
    G = gew(fs) if gew else (lambda p: {})
    alle = [q for fi in fs for q in fi.p]
    lo = [min([-.062] + [q[k] - .024 for q in alle]) if k == 0 else min(([0, -.049, -.034][k],) + tuple(q[k] - .024 for q in alle)) for k in range(3)]
    hi = [max(([.062, .10, .036][k],) + tuple(q[k] + .024 for q in alle)) for k in range(3)]
    netz = groesstes(*vernetze(hand_feld(fs, zu), lo, hi, (.0013, .0011)[fein_ - 1]))
    knie = np.array([fi.p[k] for fi in fs for k in range(1, 4)], np.float32)
    def dicht(x, y, z):
        w = np.full_like(x, .12)
        for p in knie:
            w = np.maximum(w, .75 * np.exp(-((x - p[0]) ** 2 + (y - p[1]) ** 2 + (z - p[2]) ** 2) / .011 ** 2))
        return np.maximum(w, .35 * gl(z, .016, .010) * (y < .09))
    p, f = grob(*netz, (4200, 7400)[fein_ - 1], dicht, .8)
    b.als(HAUT, T_HAND)
    ab, abf = len(b.v), len(b.f)
    b.form((p, f), farbe_an(fs, zu), G)
    g = Grund(b, abf)
    # Falten, Nägel, Pflaster
    for fi in fs:
        for i in (1, 2):
            j, k = fi.p[i], fi.dick(i)
            am = (fi.a[i] + fi.a[i - 1]).normalized()
            dm = (fi.d[i] + fi.d[i - 1]).normalized()
            for v, br in ((0, .55), (.0034, .42), (-.0034, .42)):
                pts = [g.strahl(j + am * k * 3 + dm * v + fi.q[i] * k * s * br - am * abs(s) * .0, -am, k * 3) for s in (-1, 0, 1)]
                if all(pts):
                    g.naht(pts, .0012 if v else .0016, .0001, wmix(ROT_, '#7a4030', .45), .9, .006, spitz=True)
        nagel(b, g, fi, fein_)
    fi = fs[2]
    o, d, q, a = fi.p[1] + fi.d[1] * fi.l[1] * .52, fi.d[1], fi.q[1], fi.a[1]
    r = fi.dick(1)
    b.als(STOFF, T_HAND)
    def dicke(w):
        n = q * math.cos(w) + a * math.sin(w)
        tr = g.strahl(o + n * r * 2.4, -n, r * 2.4)
        return max(r * .9, (tr[0] - o).length) + .0007 if tr and (tr[0] - o).length < r * 1.5 else r * 1.08
    n = (10, 16)[fein_ - 1]
    rad = [dicke(math.tau * (i + .5) / n) for i in range(n)]
    reihen = [[o + d * y + (q * math.cos(math.tau * (i + .5) / n) + a * math.sin(math.tau * (i + .5) / n)) * (rad[i] + h) for i in range(n)] for y, h in ((-.0080, -.0012), (-.0076, .0004), (0, .0008), (.0076, .0004), (.0080, -.0012))]
    abf2 = len(b.f)
    b.gitter(reihen, G, '#d8b48a', lambda i, j: (.8, 1.0, 1.05, .8)[i] * (1.04 if j % 2 else .97), zu=True)
    b.richte(abf2)
    g.fleck(o + a * r * 1.05, a, .0046, '#b5443c', 6, 5, 1.0, .0026)
    b.als(HAUT, T_HAND)
    if not kleinkram:
        return fs, abf
    zf = random.Random(4)
    # Knöchel aufgeschürft, bei der Faust frisch
    for i in (1, 2):
        w = fs[i].p[0]
        tr = g.strahl(w + Vector((.001, .006 if zu else -.004, .05)), (0, -.35 if zu else 0, -1), .08)
        if tr:
            g.fleck(tr[0], tr[1], .0052 if zu else .0034, '#a8433c', 6, i, .95, .0009)
            if zu:
                g.fleck(tr[0] + Vector((.004, -.003, 0)), tr[1], .0024, '#7c2424', 5, i + 4, 1.0, .0014)
    oben = lambda x, y: g.strahl((x, y, .06), (0, 0, -1), .08)
    # Kratzer, Haare, Dreck, Sommersprossen
    pts = [oben(x, y) for x, y in ((-.024, .036), (-.017, .049), (-.012, .062))]
    if all(pts):
        g.naht(pts, .0026, .0006, '#a8433c', 1.0, .006, spitz=True)
    b.als(HAAR, T_HAND)
    for _ in range((22, 60)[fein_ - 1]):
        tr = oben(zf.uniform(-.026, .030), zf.uniform(-.040, .044))
        if tr:
            v = Vector((zf.uniform(-.004, .006), zf.uniform(.006, .011), 0))
            strich(b, [tr[0] + tr[1] * .0003, tr[0] + tr[1] * .0024 + v * .6, tr[0] + tr[1] * .0016 + v], .0011, tr[1], HAAR_, G(tr[0]), zf.uniform(.85, 1.2))
    for fi in fs[:4]:
        for _ in range((2, 6)[fein_ - 1]):
            m = fi.p[0] + fi.d[0] * fi.l[0] * zf.uniform(.40, .72) + fi.q[0] * fi.r * zf.uniform(-.5, .5)
            tr = g.strahl(m + fi.a[0] * .03, -fi.a[0], .04)
            if tr:
                v = fi.d[0] * .005 + fi.q[0] * zf.uniform(-.002, .003)
                strich(b, [tr[0] + tr[1] * .0003, tr[0] + tr[1] * .0018 + v * .6, tr[0] + tr[1] * .0012 + v], .0010, tr[1], HAAR_, G(tr[0]), 1.0)
    b.als(HAUT, T_HAND)
    for x, y, r in ((.026, .018, .0058), (.033, .044, .0042), (-.030, .000, .0048), (.012, -.026, .0062), (-.006, .070, .0034), (.004, .012, .0022), (-.016, .022, .0020), (.018, .056, .0018)):
        tr = oben(x, y)
        if tr:
            g.fleck(tr[0], tr[1], r, '#9a6c50' if r > .003 else '#b07a54', 6 if r > .003 else 5, int(abs(x) * 900), .95, .0007, 1.25)
    # Innen: Schwielen, dunkle Linien, Schmutz
    unten = lambda x, y: g.strahl((x, y, -.06), (0, 0, 1), .08)
    if not zu and name not in ('griff', 'hals', 'spitz'):
        for linie, br in ((((-.026, .070), (-.014, .056), (-.007, .038), (-.007, .016), (-.012, -.004)), .0020), (((-.026, .068), (-.006, .055), (.012, .047), (.024, .034)), .0018), (((-.008, .077), (.004, .067), (.022, .062)), .0018)):
            pts = [unten(x, y) for x, y in linie]
            if all(pts):
                g.naht(pts, br, .0001, LINIE, 1.0, .008, spitz=True)
        for w, r in zip(WURZELN, (.0046, .0054, .0052, .0044)):
            tr = unten(w[0] * .92, w[1] - .012)
            if tr:
                g.fleck(tr[0], tr[1], r, SCHWIELE, 7, 3, 1.0, .0007)
        for x, y, r in ((.016, .012, .0060), (.006, .058, .0040), (-.004, -.012, .0046)):
            tr = unten(x, y)
            if tr:
                g.fleck(tr[0], tr[1], r, '#b07a5c', 6, int(x * 1000), .95, .0006)
    return fs, abf


def strich(b, punkte, breite, nach, col, g, t=1.0):
    p = [Vector(q) for q in punkte]
    n = Vector(nach).normalized()
    kanten = []
    for i, q in enumerate(p):
        d = (p[min(len(p) - 1, i + 1)] - p[max(0, i - 1)]).normalized()
        s = d.cross(n).normalized() * breite / 2 * (.2 if i == len(p) - 1 else 1)
        kanten.append((q + s, q - s))
    b.t = t
    for i in range(len(p) - 1):
        b.plaettchen([kanten[i][0], kanten[i][1], kanten[i + 1][1], kanten[i + 1][0]], n, col, g)
    b.t = 1.0


def nagel(b, g, fi, fein_):
    """Gewölbter Nagel mit Falz, hellem Mond, Riss und Dreck unter dem Rand"""
    daumen = fi.nr == 4
    r = fi.dick(2)
    d, q, a = fi.d[2], fi.q[2], fi.a[2]
    m = fi.p[3] - d * r * .22
    br = math.radians(58 if daumen else 54)
    s_, l_ = (6, 10)[fein_ - 1], (4, 6)[fein_ - 1]
    G = g.gew
    def ort(t, y, hoch):
        """t von -1 bis 1 quer, y längs in Halbmessern"""
        n = (a * math.cos(t * br) + q * math.sin(t * br)).normalized()
        o = m + d * y * r
        tr = g.strahl(o + n * r * 2.2, -n, r * 2.6)
        rr = (tr[0] - o).length if tr else r * .9
        # Der Nagel ist glatter als die Haut darunter
        rr = max(rr, r * .84)
        return o + n * (rr + hoch)
    b.als(HAUT, T_HAND)
    # Falz: Wulst aus Haut um den Nagel
    falz = [(-1.16, .50), (-1.18, -.20), (-1.02, -.72), (-.55, -.98), (0, -1.05), (.55, -.98), (1.02, -.72), (1.18, -.20), (1.16, .50)]
    pts = [ort(t, y, .0) for t, y in falz]
    nn = [(p - (m + d * d.dot(p - m))).normalized() for p in pts]
    g._streifen(list(zip(pts, nn)), r * .26, r * .10, ROT_, .92, False)
    b.als(LACK, T_HAND)
    ys = [-.86 + (.66 + .86) * k / l_ for k in range(l_ + 1)]
    reihen = []
    for k, y in enumerate(ys):
        z = []
        for j in range(s_ + 1):
            t = j / s_ * 2 - 1
            yy = y - (.20 * (1 - t * t) if k == 0 else 0) + (.10 * (1 - t * t) if k == l_ else 0) + (.16 * t * t if k == 0 else 0)
            z.append(ort(t * .98, yy, r * (.060 + .030 * (1 - t * t))))
        reihen.append(z)
    def farbe_(i, j):
        if i == 0:
            return '#f6dccb'
        return NAGEL if i < l_ - 1 else '#ecd9b8'
    ab, abf = len(b.v), len(b.f)
    idx = b.gitter(reihen, G, farbe_, lambda i, j: 1.0 + .05 * ((j % 2) - .5))
    if sum(((b.v[f[1]] - b.v[f[0]]).cross(b.v[f[2]] - b.v[f[0]])).dot(a) for f in b.f[abf:]) < 0:
        for k in range(abf, len(b.f)):
            b.f[k] = list(reversed(b.f[k]))
    # Kanten nach unten, vorn schwarz vor Dreck
    b.als(HAUT, T_HAND)
    for reihe, col in ((idx[-1], DRECK), ([z[0] for z in idx], ROT_), ([z[-1] for z in idx], ROT_)):
        for u, v in zip(reihe, reihe[1:]):
            mitte = (b.v[u] + b.v[v]) / 2
            weg = (mitte - (m + a * r * .5)).normalized()
            p = [b.v[u], b.v[v], b.v[v] - a * r * .16, b.v[u] - a * r * .16]
            b.t = .9
            b.plaettchen(p, weg, col, b.gew[u])
    b.t = 1.0
    b.flach.update(range(ab, len(b.v)))


def fingergewichte(seite):
    """Gewichte der Filmhand: jedes Glied hängt an seinem Knochen, die Gelenke gehen weich ineinander über"""
    def mach(fs):
        def f(p):
            p = Vector(p)
            g = {}
            fi = min(fs, key=lambda q: q.ort(p)[2] / q.r)
            i, t, ab, _, _ = fi.ort(p)
            namen = [seite + FINGER[fi.nr] + n for n in GLIEDER[fi.nr == 4]]
            r = fi.r
            # Lage entlang der Kette in Metern, 0 am Grundgelenk
            lang = sum(fi.l[:i]) + t * fi.l[i]
            grenzen = [0.0, fi.l[0], fi.l[0] + fi.l[1]]
            an = [sr_(gr - r * (.75 if k else .9), gr + r * (.75 if k else .55), lang) for k, gr in enumerate(grenzen)]
            if ab > r * 1.7:
                an = [w * max(0, 1 - (ab / r - 1.7) / .8) for w in an]
            g[seite + 'Hand'] = 1 - an[0]
            g[namen[0]] = an[0] * (1 - an[1])
            g[namen[1]] = an[0] * an[1] * (1 - an[2])
            g[namen[2]] = an[0] * an[1] * an[2]
            return {k: w for k, w in g.items() if w > .003}
        return f
    return mach


def sr_(a, b, x):
    t = max(0.0, min(1.0, (x - a) / (b - a)))
    return t * t * (3 - 2 * t)
