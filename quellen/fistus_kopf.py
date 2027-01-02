"""Fistus' Kopf in vier Wahnsinnsstufen: Schädel, Nase, Ohren, Augen mit Lidern und Tränensäcken, Mund, Zähne, Haar.
Dieselbe Form trägt die Spielfigur (fein 1) und die Filmfigur (fein 2, dazu mehr Mimik).

Mimik: Alles, was zur Haut gehört, folgt den Verschiebungsfeldern in mimik(). So bleiben Lippen, Zähne, Stoppeln und Falten beisammen."""
from fistus_teile import *

HAUT_, HAAR_ = '#dba583', '#4a2f20'
# Je Höhe: Breite, Tiefe vorn, wie weit die Seiten nach vorn reichen, Tiefe hinten
KOPF_Z = ((1.548, .066, .088, .030, .030), (1.566, .080, .100, .044, .050), (1.602, .092, .104, .050, .075), (1.640, .098, .107, .050, .092), (1.678, .101, .108, .050, .104), (1.716, .105, .106, .048, .110),
          (1.752, .108, .100, .046, .114), (1.784, .110, .114, .048, .116), (1.822, .109, .110, .044, .114), (1.858, .100, .100, .040, .106), (1.888, .074, .074, .030, .080))
STUFEN = (dict(auge='#f2e9e4', r=.0335, lid=16, sack='#a44d57', sack2='#b8646a', nase='#d98a70', luecke=(), pulver=False, braue=(4, .010), mund=(.050, .013, .010), zahn='#f4efe4', schatten=.10, wirr=.12, wange=.97),
          dict(auge='#f0c9c4', r=.0350, lid=33, sack='#8d3947', sack2='#a45560', nase='#d96553', luecke=(2,), pulver=False, braue=(-6, .013), mund=(.056, .024, .015), zahn='#efe3c0', schatten=.24, wirr=.30, wange=.94),
          dict(auge='#e99a98', r=.0385, lid=58, sack='#7c3b58', sack2='#94506a', nase='#d96553', luecke=(2, 12, 14), pulver=True, braue=(-13, .017), mund=(.063, .033, .020), zahn='#e8d8a4', schatten=.34, wirr=.60, wange=.90),
          dict(auge='#e7797e', r=.0430, lid=None, sack='#5c283f', sack2='#7c3b58', nase='#d77060', luecke=(1, 2, 4, 12, 14), pulver=True, braue=(-22, .022), mund=(.073, .041, .028), zahn='#dcc67a', schatten=.42, wirr=1.0, wange=.86))
SCHWEISS = (0, 0, 5, 11)
STOPPELN = (0, 90, 170, 240)
ADERN = (3, 5, 9, 14)
# Pupille in Anteilen des Augapfels, seine linke und rechte, dazu Iris und Blick in Grad
PUPILLE = ((.26, .26, .50), (.32, .32, .54), (.42, .42, .58), (.60, .40, .62))
BLICK = (((-4, 2), (-4, 2)), ((-7, 3), (3, 2)), ((-10, -5), (12, 4)), ((-13, -7), (17, 7)))
SCHIEF = (.002, .004, .006, .009)
ZM = 1.640

# Die sechs Formen, die das Spiel kennt (skripte/figuren/mimik.gd), und was nur die Filmfigur hat
FORMEN = ('lid_zu', 'braue_zorn', 'braue_hoch', 'mund_auf', 'mund_zorn', 'mund_laecheln')
FILMFORMEN = ('mund_spitz', 'mund_breit', 'mund_schief', 'mund_zu', 'lippe_oben', 'lippe_unten', 'kiefer_seite', 'wangen_auf', 'wange_hoch', 'nase_kraus',
              'braue_links', 'braue_rechts', 'braue_kummer', 'lid_links', 'lid_rechts', 'lid_unten', 'lid_weit', 'zunge_raus')


def augmitte(i, v):
    return Vector((v * .0525, -.094 - STUFEN[i]['r'] * .28, 1.752))


class Mund:
    """Umriss des Mundes einer Stufe"""

    def __init__(self, i):
        self.W, self.H, self.C = STUFEN[i]['mund']
        self.s = SCHIEF[i]

    def oben(self, x):
        t = np.clip(x / self.W, -1.3, 1.3)
        return ZM + self.C * t * t + self.s * t * t * t + .003 * (1 - np.abs(2 * np.abs(np.clip(t, -1, 1)) - .5)) * (np.abs(t) < .75)

    def unten(self, x):
        t = np.clip(x / self.W, -1.3, 1.3)
        q = np.minimum(t * t, 1)
        return ZM + self.C * t * t + self.s * t * t * t - self.H * (1 - q ** 1.4)


# ---------- Schädel ----------
def _schnitt():
    """Halbmesser je Höhe und Winkel aus den kantigen Ringen, Ecken leicht gebrochen"""
    zs = np.arange(1.515, 1.925, .004)
    th = np.linspace(-math.pi, math.pi, 121)[:-1]
    tab = np.zeros((len(zs), len(th)))
    kz = np.array([r[0] for r in KOPF_Z])
    for a, z in enumerate(zs):
        q = [float(np.interp(z, kz, [r[k] for r in KOPF_Z])) for k in range(1, 5)]
        f = 1.0
        if z > 1.872:
            f = math.sqrt(max(0.0, 1 - ((z - 1.872) / .041) ** 2)) ** 1.1 * 1.06
        if z < 1.560:
            f = math.sqrt(max(0.0, 1 - ((1.560 - z) / .017) ** 2))
        br, vo, se, hi = (max(1e-4, w * min(1.0, f)) for w in q)
        halb = [(0, -vo), (.42 * br, -vo + .002 * f), (.76 * br, -vo + .016 * f), (.96 * br, -vo + .058 * f), (br, .002), (.94 * br, hi * .62), (.58 * br, hi * .95), (0, hi)]
        ecke = np.array(halb + [(-x, y) for x, y in reversed(halb[1:-1])])
        r_ = np.zeros(len(th))
        for b_, t in enumerate(th):
            d = np.array((math.sin(t), -math.cos(t)))
            for p, w in zip(ecke, np.roll(ecke, -1, 0)):
                e = w - p
                n = d[0] * -e[1] + d[1] * e[0]
                if abs(n) < 1e-12:
                    continue
                k = (p[0] * -e[1] + p[1] * e[0]) / n
                u = (d[0] * p[1] - d[1] * p[0]) / -n if n else 0
                u = ((d * k - p) @ e) / (e @ e)
                if k > 0 and -1e-6 <= u <= 1 + 1e-6:
                    r_[b_] = max(r_[b_], k)
        r_[r_ == 0] = max(1e-4, vo)
        tab[a] = r_
    for _ in range(2):
        tab = (np.roll(tab, 1, 1) + tab * 2 + np.roll(tab, -1, 1)) / 4
    k = tab.copy()
    k[1:-1] = (tab[:-2] + 2 * tab[1:-1] + tab[2:]) / 4
    return zs[0], .004, k.astype(np.float32)


_TAB = None


def _hirn(x, y, z):
    """Abstand zum kantigen Schädel"""
    global _TAB
    if _TAB is None:
        _TAB = _schnitt()
    z0, dz, tab = _TAB
    y0 = y - np.where(z > 1.70, .004, .0)
    a = np.clip((z - z0) / dz, 0, tab.shape[0] - 1.001)
    t = (np.arctan2(x, -y0) + math.pi) / (2 * math.pi) * tab.shape[1]
    ia, it = a.astype(int), np.floor(t).astype(int)
    fa, ft = a - ia, t - it
    n = tab.shape[1]
    it, jt = it % n, (it + 1) % n
    r = (tab[ia, it] * (1 - ft) + tab[ia, jt] * ft) * (1 - fa) + (tab[ia + 1, it] * (1 - ft) + tab[ia + 1, jt] * ft) * fa
    d = (np.sqrt(x * x + y0 * y0) - r) * .86
    return np.maximum(d, np.maximum(z - 1.915, 1.541 - z))


def gesicht_feld(i, offen=True):
    """Kopf der Stufe i ohne Ohren und Haar. offen: mit Mundhöhle"""
    s = STUFEN[i]
    mu = Mund(i)
    r = s['r']
    welle = wellen(60, .05)
    hohl = (.0, .0025, .0060, .0100)[i]
    unten = -.35 * (mu.H - .013)
    nase = zug([((0, -.100, 1.786), .0115), ((.0012, -.1135, 1.752), .0125), ((.0020, -.124, 1.724), .0150), ((.0004, -.1315, 1.696), .0185)], .008)
    spitze = kugel((.0004, -.1335, 1.6900), (.0205, .0190, .0175))
    kinn = kugel((0, -.092, 1.577 + unten * .6), (.036, .018, .021))
    kinn2 = [kugel((v * .011, -.103, 1.576 + unten * .6), .0105) for v in (1, -1)]
    def f(x, y, z):
        ax = np.abs(x)
        d = _hirn(x, y, z)
        vorn = rampe(-.03, -.06, y)
        # Wangenknochen, Brauenwulst, eingefallene Wangen, Schläfen
        d = smin(d, kugel((.0, 0, 0), 1)(x, y, z) * 0 + kugel((.0735, -.074, 1.696), (.025, .026, .019))(ax, y, z), .020)
        d = smin(d, kapsel((.016, -.1085, 1.792), (.080, -.0885, 1.796), .0110, .0095)(ax, y, z), .016)
        d = d + hohl * gl(ax, .092, .024) * gl(z, 1.648, .026) * gl(y, -.055, .040)
        d = d + .0055 * gl(ax, .108, .018) * gl(z, 1.795, .030) * gl(y, -.045, .032)
        d = smin(d, kinn(x, y, z), .016)
        for k in kinn2:
            d = smin(d, k(x, y, z), .008)
        # Kieferwinkel tritt vor
        d = smin(d, kugel((.0850, -.006, 1.602), (.013, .026, .020))(ax, y, z), .022)
        # Augenhöhle: ein Wulst um den Augapfel, vorn offen
        for v in (1, -1):
            m = augmitte(i, v)
            d = smin(d, kugel(m + Vector((0, .004, 0)), r * 1.09)(x, y, z), .016)
            d = smax(d, -kapsel(m, m + Vector((0, -.12, 0)), r * .94)(x, y, z), .004)
            d = smax(d, -kugel(m, r * 1.005)(x, y, z), .002)
        # Nase
        d = smin(d, nase(x, y, z), .012)
        d = smin(d, spitze(x, y, z), .008)
        for v in (1, -1):
            d = smin(d, kugel((v * .0205 + .0004, -.1145, 1.6835), (.0120, .0165, .0115))(x, y, z), .005)
            d = d + .0022 * gl(np.sqrt((x - v * .0205) ** 2 + ((z - 1.6835) * 1.05) ** 2), .0135, .0025) * gl(y, -.118, .012)
        for v in (1, -1):
            d = smax(d, -kugel((v * .0108 + .0004, -.1290, 1.6715), (.0056, .0085, .0080))(x, y, z), .002)
        # Falten
        for z0, w, t in ((1.812, .054, .0028), (1.8265, .044, .0024), (1.840, .032, .0018))[:1 + min(i, 2)]:
            d = d - rille(x, z, ((-w, z0 - .004), (-w * .35, z0 + .002), (w * .3, z0 - .001), (w, z0 + .004)), .0030, t, .3) * vorn * -1 * -1
        for v in (1, -1):
            for q in (rille(x * v, z, ((.012, 1.800), (.0095, 1.776)), .0024, .0024 + .0006 * i, .3),
                      rille(x * v, z, ((.0255, 1.692), (mu.W * .82 + .009, 1.670), (mu.W + .0135, 1.642), (mu.W + .010, 1.616)), .0040, .0038 + .0006 * i, .25),
                      rille(x * v, z, ((mu.W + .024, 1.668), (mu.W + .0275, 1.640), (mu.W + .021, 1.618)), .0032, .0008 * i, .3)):
                d = d - q * vorn
        # Rinne unter der Nase, Mulde unter der Lippe, Kinnkerbe
        d = d - rille(x, z, ((0, 1.668), (0, 1.652)), .0042, .0020, .2) * vorn
        zl = float(mu.unten(np.float32(0))) - .0125
        d = d - rille(x, z, ((-.030, zl + .006), (-.012, zl), (.012, zl), (.030, zl + .006)), .0050, .0034, .3) * vorn
        d = d - rille(x, z, ((0, 1.594 + unten), (0, 1.560 + unten * .5)), .0034, .0030, .3) * vorn
        d = d - .0008 * welle(x, y, z) * (1 - gl(ax, .05, .03) * gl(z, 1.752, .03))
        if offen:
            zo, zu = mu.oben(x), mu.unten(x)
            loch = np.maximum(np.maximum(np.abs(z - (zo + zu) / 2) - (zo - zu) / 2 - .0012, ax - mu.W * .985), y + .060)
            loch = np.maximum(loch, kugel((0, -.105, ZM), (mu.W * 1.05, .052, .060))(x, y, z))
            d = np.maximum(d, -loch)
        return d
    return f


class Oberflaeche:
    """Vorderste Stelle des Gesichts bei x, z, ohne die Mundhöhle"""

    def __init__(self, i):
        self.f = gesicht_feld(i, False)
        self.ys = np.linspace(-.175, .06, 236, dtype=np.float32)
        self.merk = {}

    def y(self, x, z):
        k = (round(x, 5), round(z, 5))
        if k not in self.merk:
            w = self.f(np.full_like(self.ys, x), self.ys, np.full_like(self.ys, z))
            i = int(np.argmax(w <= 0))
            self.merk[k] = float(self.ys[i]) if i == 0 else float(self.ys[i - 1] + (self.ys[i] - self.ys[i - 1]) * w[i - 1] / (w[i - 1] - w[i]))
        return self.merk[k]

    def p(self, x, z, ab=.0012):
        return Vector((x, self.y(x, z) - ab, z))


# ---------- Verschiebungen ----------
def mimik(i, name, p, teil):
    """Wohin ein Punkt der Haut wandert. teil: haut, oben (Oberlippe, obere Zähne), unten (Unterlippe, untere Zähne, Zunge)"""
    mu = Mund(i)
    x, y, z = p
    W = mu.W
    zo, zu = float(mu.oben(np.float32(x))), float(mu.unten(np.float32(x)))
    mitte = (zo + zu) / 2
    unten = teil == 'unten' or teil == 'haut' and z < mitte
    t = x / W
    q = min(1.0, t * t)
    ax, v = abs(x), 1 if x >= 0 else -1
    yf = 1 - sr(-.075, .015, y)
    # Nähe zum Mund: 1 an den Lippen, 0 vier Zentimeter weiter
    ab = math.hypot(max(0, ax - W), max(0, z - zo, zu - z))
    nah = (1 - sr(.0, .040, ab)) * yf
    kiefer = 0.0
    if unten:
        tiefe = max(0.0, mitte - z)
        tief = sr(.003, .040, tiefe) * (1 - sr(.066, .112, ax))
        kiefer = max(1 - q ** 1.2 if tiefe < .03 or teil == 'unten' else 0, tief * .92) * (1 - sr(-.060, .030, y))
        if ax > W and tiefe < .004:
            kiefer = tief
    else:
        # Die Mundwinkel und Wangen gehen ein Stück mit
        kiefer = .22 * q * nah
    ecke = gl_(ax - W, .022) * gl_(z - (ZM + mu.C), .024) * yf
    if name == 'mund_auf':
        w = Vector((-x * .10 * nah, .005 * kiefer, -.026 * kiefer))
        if not unten:
            w.z += .0025 * (1 - q) * nah
        return w
    if name == 'mund_zorn':
        w = Vector((x * .12 * nah, 0, ((-.007 if unten else .006) * (1 - q) - .009 * q) * nah))
        w.z += .0035 * gl_(ax - .021, .012) * gl_(z - 1.684, .014) * yf * (teil == 'haut')
        return w
    if name == 'mund_laecheln':
        w = Vector((x * .10, .002 * q, .012 * q - .002 * (1 - q))) * nah
        b = gl_(ax - .072, .024) * gl_(z - 1.692, .020) * yf * (teil == 'haut')
        return w + Vector((v * .002, -.0035, .0055)) * b
    if name == 'mund_spitz':
        w = Vector((-x * .52 * nah, -.0135 * (1 - .45 * q) * nah, (.0035 if unten else -.0030) * (1 - q) * nah))
        w.z += -(ZM + mu.C * q - ZM) * .5 * nah * q
        return w
    if name == 'mund_breit':
        return Vector((x * .17 * nah, .004 * q * nah, (-.0035 if unten else .0035) * (1 - q) * nah + .002 * q * nah))
    if name == 'mund_schief':
        s = sr(-W * .2, W, x)
        return Vector((.007 * s, 0, .013 * s - .003 * sr(.0, W, -x))) * nah
    if name == 'mund_zu':
        h = zo - zu
        return Vector((0, -.0015 * (1 - q), (h * .60 if unten else -h * .38) * (1 if ab < .006 or teil != 'haut' else 1 - sr(.0, .030, ab)))) * (1 if teil != 'haut' else yf)
    if name == 'lippe_oben':
        if unten:
            return Vector()
        return Vector((0, -.0015, .0085 * (1 - .7 * q))) * nah + Vector((0, 0, .004)) * gl_(ax - .021, .014) * gl_(z - 1.684, .014) * yf * (teil == 'haut')
    if name == 'lippe_unten':
        return Vector((0, -.004, -.0085 * (1 - .6 * q))) * nah if unten else Vector()
    if name == 'kiefer_seite':
        k = kiefer if unten else 0
        return Vector((.0135 * k, 0, 0))
    if name == 'wangen_auf':
        b = gl_(ax - .076, .026) * gl_(z - 1.648, .030) * yf
        return (Vector((v * .013, -.0135, 0)) * b if teil == 'haut' else Vector()) + Vector((-x * .10, -.0025, 0)) * nah
    if name == 'wange_hoch':
        b = gl_(ax - .064, .030) * gl_(z - 1.700, .022) * yf
        return Vector((0, -.0065, .0085)) * b if teil == 'haut' else Vector()
    if name == 'nase_kraus':
        b = gl_(ax - .016, .018) * gl_(z - 1.690, .022) * yf
        return (Vector((v * .0015, -.001, .0060)) * b if teil == 'haut' else Vector()) + (Vector((0, 0, .004 * (1 - q))) * nah if not unten else Vector())
    return Vector()


def gl_(x, b):
    return math.exp(-(x / b) ** 2)


def stirn(name, p):
    """Haut zwischen Brauen und Haaransatz, die Brauen selbst gehen ganz mit"""
    x, y, z = p
    innen = max(-1.0, min(1.0, (.0525 - abs(x)) / .036))
    v = 1 if x >= 0 else -1
    if name == 'braue_zorn':
        return Vector((-v * .004 * (innen > 0) * innen, -.002 * max(0, innen), -.004 - .010 * innen))
    if name in ('braue_hoch', 'braue_links', 'braue_rechts'):
        k = 1.0 if name == 'braue_hoch' else sr(-.012, .012, x) if name == 'braue_links' else sr(-.012, .012, -x)
        return Vector((0, 0, (.009 + .010 * innen) if name == 'braue_hoch' else .017 + .004 * -innen)) * k
    if name == 'braue_kummer':
        return Vector((-v * .003 * max(0, innen), 0, .013 * innen - .002))
    return Vector()


def sr(a, b, x):
    t = max(0.0, min(1.0, (x - a) / (b - a)))
    return t * t * (3 - 2 * t)


# ---------- Kopf ----------
def kopf(b, i, fein_=1, gew='Head', augknochen=False, haar=True, nur=None):
    """Baut den Kopf der Stufe i (0 bis 3) in b. augknochen: Augäpfel hängen an LeftEye und RightEye, Blick geradeaus."""
    s = STUFEN[i]
    mu = Mund(i)
    r = s['r']
    zufall = random.Random(40 + i)
    ob = Oberflaeche(i)
    zonen = []        # (von, bis, Art)
    def zone(ab, art):
        zonen.append((ab, len(b.v), art))
    # ---------- Haut ----------
    lo, hi = (-.128, -.160, 1.535), (.128, .130, 1.925)
    netz = groesstes(*vernetze(gesicht_feld(i), lo, hi, (.0024, .0019)[fein_ - 1]))
    def dicht(x, y, z):
        vorn_ = rampe(.0, -.07, y)
        d = .10 + .28 * vorn_ + .55 * gl(np.abs(x), .0, .034) * gl(z, 1.690, .026) * vorn_
        d = d + .40 * gl(z, 1.640, .030) * gl(x, 0, .075) * vorn_ + .30 * gl(np.abs(x), .0525, .030) * gl(z, 1.752, .045) * vorn_
        return d * (1 - .7 * rampe(1.835, 1.855, z))
    p, f = grob(*netz, (1950, 5600)[fein_ - 1], dicht)
    bart = wmix(HAUT_, '#7a5a48', s['schatten'])
    rot_ = wmix(HAUT_, s['nase'], .30 + .10 * i)
    def farbe_(m, n):
        ax = abs(m.x)
        zo, zu = float(mu.oben(np.float32(m.x))), float(mu.unten(np.float32(m.x)))
        if zu - .0032 < m.z < zo + .0032 and ax < W_ and m.y < -.02 and m.y > ob.y(m.x, m.z) + .0045:
            return '#3a0d12', NASS, T_NICHTS, (.85 if n.y < -.3 else .60)
        # Nasenlöcher
        if abs(ax - .0108) < .0078 and m.z > 1.666 and m.z < 1.682 and -.138 < m.y < -.118 and m.z > 1.6665 and (m - Vector((math.copysign(.0108, m.x), -.129, 1.6715))).dot(n) < 0:
            return '#4a1c1c', HAUT, T_NICHTS, .8
        dn = math.sqrt(((m.x) / .030) ** 2 + ((m.z - 1.6885) / .026) ** 2 + ((m.y + .132) / .032) ** 2)
        if dn < 1.05:
            return wmix(HAUT_, s['nase'], 1.0 if dn < .82 else .70), HAUT, T_NICHTS
        if ax < .020 and m.y < -.112 and m.z < 1.765:
            return wmix(HAUT_, s['nase'], .5), HAUT, T_NICHTS
        for v in (1, -1):
            e = (m - augmitte(i, v))
            l = e.length / r
            if l < 1.24:
                return wmix(HAUT_, s['sack'], .60 if e.z < 0 else .42), HAUT, T_NICHTS, .92
            if l < 1.62 and e.y < .3 * r:
                return wmix(HAUT_, s['sack'], (.22 + .05 * i) if e.z < 0 else .10 + .04 * i), HAUT, T_NICHTS
        if m.y < .035 and (m.z < 1.655 or ax > .088 and m.z < 1.69 and m.y > -.05) and m.y < .03:
            k = sr(1.672, 1.640, m.z)
            oberlippe = ax < .030 and m.z > zo
            return wmix(HAUT_, '#7a5a48', s['schatten'] * (.75 if oberlippe else max(.6, k))), HAUT, T_NICHTS
        if 1.665 < m.z < 1.725 and .030 < ax < .092 and m.y < -.03:
            w = gl_(ax - .064, .022) * gl_(m.z - 1.696, .020)
            return (rot_ if w > .45 else wmix(HAUT_, rot_, .5) if w > .15 else HAUT_), HAUT, T_NICHTS
        return HAUT_, HAUT, T_NICHTS
    W_ = mu.W * 1.01
    ab = len(b.v)
    f0 = b.form((p, f), farbe_, gew)
    f1 = len(b.f)
    zone(ab, 'haut')
    g = Grund(b, f0, f1)
    b.als(HAUT)
    # ---------- Ohren ----------
    ab = len(b.v)
    for v in (1, -1):
        ohr(b, v, .30 + .055 * i, fein_, gew)
    zone(ab, 'starr')
    # ---------- Augen ----------
    for v in (1, -1):
        m = augmitte(i, v)
        k = 0 if v > 0 else 1
        ab = len(b.v)
        auge(b, i, v, m, r, fein_, ('LeftEye' if v > 0 else 'RightEye') if augknochen else gew, (0, 0) if augknochen else BLICK[i][k], zufall)
        zone(ab, 'auge')
        lider(b, i, v, m, r, fein_, gew, zone)
        braue(b, i, v, r, ob, fein_, gew, zone)
    # ---------- Mund ----------
    mund(b, i, mu, ob, fein_, gew, zufall, zone)
    # ---------- Kleines auf der Haut ----------
    ab = len(b.v)
    b.als(HAUT)
    vorn_ = Vector((0, -1, 0))
    for v in (1, -1):
        # Krähenfüße
        for q in range(3):
            o = [g.strahl((v * .2, -.2 + .02, z_), (-v * .115, .135, 0), .4) for z_ in ()]
            pts = []
            for d in (0, .5, 1):
                x_, y_ = v * (.0920 + .010 * d), -.0560 + .022 * d
                tr = g.nah(Vector((x_, y_, 1.752 + (1 - q) * (.004 + .009 * d))))
                pts.append(tr[0] + tr[1] * .0010)
            _strich(b, pts, .0030, Vector((v * .8, -1, 0)), HAUT_, gew, .62)
    zone(ab, 'haut')
    ab = len(b.v)
    if s['pulver']:
        b.als(STANDARD)
        for x, z, rr in ((-.012, 1.6625, .0075), (.013, 1.6640, .0070), (-.004, 1.6580, .0055), (.022, 1.6550, .0045), (-.026, 1.6560, .0048), (.006, 1.6660, .0050)):
            q = ob.p(x, z, 0)
            b.zacke(q + Y * .001, (x * 3, -1, .2), rr, .0045, '#ffffff', gew, 6)
        for q in range((14, 34)[fein_ - 1]):
            x, z = zufall.uniform(-.040, .040), zufall.uniform(1.650, 1.678)
            if mu.oben(np.float32(x)) + .008 > z:
                continue
            tr = g.nah(ob.p(x, z, 0))
            rr = zufall.uniform(.0012, .0026)
            u = tr[1].orthogonal().normalized()
            w = tr[1].cross(u)
            b.plaettchen([tr[0] + tr[1] * .0011 + (u * math.cos(a) + w * math.sin(a)) * rr for a in (0, 2.1, 4.2)], tr[1], '#ffffff', gew)
    # Stoppeln auf Kiefer, Kinn und Oberlippe
    b.als(HAAR)
    zahl = STOPPELN[i] * (1, 3)[fein_ - 1]
    ziele = []
    for d in b.f[f0:f1]:
        q = [b.v[k] for k in d]
        n_ = (q[1] - q[0]).cross(q[2] - q[0])
        c = (q[0] + q[1] + q[2]) / 3
        if c.z < 1.70 and c.y < .025 and n_.length > 1e-9:
            ziele.append((q, n_))
    gewichte = [n_.length for _, n_ in ziele]
    fertig = 0
    while fertig < zahl:
        (q, n_), = zufall.choices(ziele, gewichte)
        u, w = math.sqrt(zufall.random()), zufall.random()
        m = q[0] * (1 - u) + q[1] * u * (1 - w) + q[2] * u * w
        ax = abs(m.x)
        zo, zu = float(mu.oben(np.float32(m.x))), float(mu.unten(np.float32(m.x)))
        if m.z > 1.668 + (.02 if ax > .088 else 0) or ax < mu.W + .008 and zu - .013 < m.z < zo + .009 or ax < .026 and m.z > 1.664 or m.y < -.108 and m.z > 1.660 or m.y > ob.y(m.x, m.z) + .02 and ax < .06:
            fertig += .02
            continue
        n_ = n_.normalized()
        a = n_.cross(Vector((zufall.uniform(-.3, .3), 0, 1)))
        if a.length < .05:
            continue
        a.normalize()
        c = a.cross(n_)
        if c.z > 0:
            c = -c
        gr = zufall.uniform(.0020, .0031)
        m += n_ * .0007
        b.t = zufall.uniform(.9, 1.15)
        b.plaettchen([m - a * gr * .55, m + a * gr * .55, m + c * gr * 2.0 + n_ * .0012], n_, '#4e362a' if fertig % 3 else '#6a4c3c', gew)
        fertig += 1
    b.t = 1.0
    zone(ab, 'haut')
    # Schweiß
    ab = len(b.v)
    b.als(NASS)
    for x, z in ((-.070, 1.812), (.058, 1.818), (-.094, 1.724), (.090, 1.700), (.018, 1.838), (-.040, 1.836), (.098, 1.770), (-.098, 1.788), (-.026, 1.804), (.080, 1.670), (.036, 1.800))[:SCHWEISS[i]]:
        o, n_ = g.nah(ob.p(x, z, 0))
        q = n_.cross(Z).normalized()
        h = q.cross(n_).normalized()
        if h.z < 0:
            h = -h
        u = [b._punkt(o + q * .0048 * a + h * c + n_ * e, gew) for a, c, e in ((0, .013, .0004), (.5, .005, .0004), (.92, -.002, .0004), (.75, -.008, .0004), (0, -.0105, .0004), (-.75, -.008, .0004), (-.92, -.002, .0004), (-.5, .005, .0004))]
        o_ = b._punkt(o + n_ * .0058 - h * .004, gew)
        for j in range(8):
            b.t = 1.2 if j in (4, 5) else .92
            b._flaeche([u[(j + 1) % 8], u[j], o_], '#c4e0ee')
        b.t = 1.0
    zone(ab, 'haut')
    if haar:
        ab = len(b.v)
        haare(b, i, fein_, gew, zufall)
        zone(ab, 'starr')
    b.als(STANDARD)
    # ---------- Mimik ----------
    for name in FORMEN + (FILMFORMEN if fein_ > 1 else ()):
        for von, bis, art in zonen:
            if art not in ('haut', 'oben', 'unten', 'braue'):
                continue
            for k in range(von, bis):
                q = b.v[k]
                if art == 'braue':
                    w = stirn(name, q)
                else:
                    w = mimik(i, name, q, art)
                    if name.startswith('braue') and art == 'haut' and q.y < -.03:
                        zb = 1.752 + r * 1.12 + s['braue'][1] + .010
                        w = w + stirn(name, q) * (gl_(q.z - zb, .016) * .85 * (1 - sr(.075, .105, abs(q.x))))
                if w.length > 5e-5:
                    b.forme(name, k, w)
        if name == 'zunge_raus':
            for k in b.zunge:
                q = b.v[k]
                t = sr(-.070, -.115, q.y)
                b.forme(name, k, (0, -.046 * t, -.016 * t * t - .004))
    return b


def _strich(b, punkte, breite, nach, col, g, t=1.0):
    p = [Vector(q) for q in punkte]
    n = Vector(nach).normalized()
    kanten = []
    for i, q in enumerate(p):
        d = (p[min(len(p) - 1, i + 1)] - p[max(0, i - 1)]).normalized()
        s = d.cross(n).normalized() * breite / 2 * (.25 if i in (0, len(p) - 1) else 1)
        kanten.append((q + s, q - s))
    b.t = t
    for i in range(len(p) - 1):
        b.plaettchen([kanten[i][0], kanten[i][1], kanten[i + 1][1], kanten[i + 1][0]], n, col, g)
    b.t = 1.0


# ---------- Ohr ----------
def ohr(b, v, ab, fein_, gew):
    """Abstehendes Ohr mit Krempe, Leiste, Höhle, Läppchen und Knorpel vor dem Gang"""
    # In der Ebene des Ohrs: u nach hinten, h nach oben, t aus der Fläche heraus
    fuss = Vector((v * .1035, -.004, 1.728))
    R = dreh('z', v * (90 - 60 * ab) - v * 90) @ dreh('y', v * 7)
    L = Matrix((R @ Vector((v, 0, 0)), R @ Vector((0, 1, 0)), R @ Vector((0, 0, 1)))).transposed()
    # Achsen: Spalte 0 vom Kopf weg, 1 nach hinten, 2 nach oben. Das Ohr liegt in der Ebene 1, 2
    krempe = [(-.004, .016), (.004, .034), (.018, .0430), (.0320, .0370), (.0385, .020), (.0360, .000), (.0270, -.018), (.0150, -.030)]
    leiste = [(.012, .026), (.0215, .0200), (.0245, .006), (.0195, -.008), (.0120, -.0150)]
    def f(t, u, h):
        w = np.sqrt(((u - .0165) / .0205) ** 2 + ((h - .004 - .1 * (u - .016)) / .0360) ** 2)
        blatt = np.maximum((w - 1) * .019, np.abs(t - .006 - .16 * u) - .0030)
        du, _ = strecke2(u, h, krempe)
        rand = np.sqrt(du ** 2 + (t - .0100 - .20 * u) ** 2) - .0046
        dl, _ = strecke2(u, h, leiste)
        steg = np.sqrt(dl ** 2 + (t - .0085 - .16 * u) ** 2) - .0034
        lapp = kugel((.0090, .0100, -.0305), (.0044, .0085, .0100))(t, u, h)
        knorpel = kugel((.0095, -.0010, -.0040), (.0040, .0045, .0065))(t, u, h)
        wurzel = kapsel((-.004, .004, .012), (-.004, .006, -.016), .0110)(t, u, h)
        d = smin(smin(blatt, rand, .006), steg, .004)
        d = smin(smin(d, lapp, .010), knorpel, .005)
        d = smin(d, wurzel, .010)
        # Muschelhöhle
        return smax(d, -kugel((.0145, .0085, -.0010), (.0085, .0085, .0110))(t, u, h), .003)
    p, d = vernetze(f, (-.016, -.016, -.046), (.030, .050, .054), .0016)
    p, d = grob(p, d, (260, 700)[fein_ - 1])
    M = L
    if M.determinant() < 0:
        d = [tuple(reversed(q)) for q in d]
    lokal = [Vector(q) for q in p]
    pkt = [fuss + M @ q for q in lokal]
    inv = M.inverted()
    def farbe_(m, n):
        q = inv @ (m - fuss)
        if math.hypot((q.y - .0085) / .0100, (q.z + .001) / .0125) < 1 and q.x > .002 and (inv @ n).x > .2:
            return wmix(HAUT_, '#8a3a34', .55), HAUT, T_NICHTS, .72
        if q.y > .026 or q.z > .034 or q.z < -.026:
            return wmix(HAUT_, '#d0604c', .30), HAUT, T_NICHTS
        return HAUT_, HAUT, T_NICHTS
    b.form((pkt, d), farbe_, gew)


# ---------- Auge ----------
def auge(b, i, v, m, r, fein_, gew, blick, zufall):
    """Augapfel, Iris in zwei Tönen mit dunklem Rand, Pupille, zwei Glanzlichter, gezackte Adern"""
    s = STUFEN[i]
    pu, gross = PUPILLE[i][0 if v > 0 else 1], PUPILLE[i][2]
    R = Matrix.Rotation(math.radians(blick[0]), 3, 'Z') @ Matrix.Rotation(math.radians(-blick[1]), 3, 'X')
    b.als(GLAS)
    n = (14, 26)[fein_ - 1]
    ab = len(b.f)
    def ring(a, hoch=1.0):
        return [b._punkt(m + R @ Vector((math.cos(w) * math.sin(a), -math.cos(a), math.sin(w) * math.sin(a))) * r * hoch, gew) for w in (math.tau * (k + .5) / n for k in range(n))]
    ai, ap = math.asin(min(.98, gross)), math.asin(min(.98, pu))
    ir = '#5c3d24' if i < 3 else '#6b3a28'
    folge = [(ap, .985, None), (ap + (ai - ap) * .55, 1.0, ir), (ai * .93, 1.012, wmix(ir, '#a8783e', .35)), (ai, 1.018, wmix(ir, '#120a08', .55))]
    weiss = s['auge']
    for a, t in ((ai * 1.06, 1.0), (ai + (1.75 - ai) * .30, 1.0), (ai + (1.75 - ai) * .62, 1.0), (1.75, 1.0)) if fein_ == 1 else [(ai + (1.75 - ai) * k / 7 + .02, 1.0) for k in range(8)]:
        folge.append((a, 1.0, weiss))
    folge.append((2.5, .98, weiss))
    alt = None
    for a, hoch, c in folge:
        neu = ring(a, hoch)
        if alt is None:
            o = b._punkt(m + R @ Vector((0, -r * 1.0, 0)), gew)
            for k in range(n):
                b._flaeche([neu[k], neu[(k + 1) % n], o], '#141014')
        else:
            for k in range(n):
                l = (k + 1) % n
                b.t = 1.0
                if c in (folge[1][2], folge[2][2]):
                    b.t = 1.22 if k % 3 == 0 else .88 if k % 2 else 1.0
                elif c == weiss:
                    b.t = .98 + .04 * (k % 2)
                b._flaeche([alt[k], neu[k], neu[l], alt[l]], c)
        alt = neu
    b.t = 1.0
    b.richte(ab)
    for dx, dz, g_ in ((.24, .26, .135), (-.20, -.24, .065)):
        d = Vector((dx, -math.sqrt(1 - dx * dx - dz * dz), dz))
        q = m + R @ d * r * 1.030
        nn = (R @ d).normalized()
        u = nn.cross(Z).normalized()
        w = u.cross(nn)
        b.plaettchen([q + (u * a + w * c) * r * g_ for a, c in ((-1, -1), (1, -1), (1, 1), (-1, 1))], nn, '#ffffff', gew)
    # Adern vom Rand gezackt zur Iris, die dicken verzweigen sich
    zahl = ADERN[i] * (1, 2)[fein_ - 1]
    for j in range(zahl):
        w = math.tau * (j + .3 * v) / zahl + .5 + zufall.uniform(-.2, .2)
        def an(a, dw):
            return m + Vector((math.cos(w + dw) * math.sin(a), -math.cos(a), math.sin(w + dw) * math.sin(a))) * r * 1.010
        lauf = [an(1.24, 0), an(1.05, .10), an(.90, -.03), an(max(ai + .04, .72 + .1 * (j % 2)), .07)]
        c = '#b8202c' if j % 2 else '#d0404a'
        br = r * (.060 if j % 3 else .085) * (1, .8)[fein_ - 1]
        _strich(b, lauf, br, (lauf[1] - m).normalized(), c, gew)
        if j % 3 == 0:
            _strich(b, [lauf[1], an(.95, .24), an(.84, .28)], br * .7, (lauf[1] - m).normalized(), c, gew)
    # Tränenkanälchen im inneren Winkel
    if fein_ > 1:
        d = Vector((-v * .80, -.58, -.10)).normalized()
        b.als(NASS)
        b.kugel(m + d * r * .985, r * .13, '#d98880', gew, 7, 5, skal=(.8, .8, 1.1))


def lider(b, i, v, m, r, fein_, gew, zone):
    s = STUFEN[i]
    b.als(HAUT)
    n = (9, 16)[fein_ - 1]
    haut_lid = wmix(HAUT_, s['sack'], .45)
    def ort(grad, f, k, x0, x1, skal=(1, 1, 1)):
        a = math.radians(grad)
        w = math.pi * (x0 + (x1 - x0) * k / n)
        sw = max(0, math.sin(w))
        q = 1 + (f - 1) * sw ** .7 if f > 1.1 else f
        return m + Vector((-v * math.cos(w) * q * skal[0], -sw * math.cos(a) * q * skal[1], sw * math.sin(a) * q * skal[2])) * r
    def schale(reihen, farben, toene, x0=0.0, x1=1.0, skal=(1, 1, 1), oben=True, formen=None):
        """reihen: (Höhe in Grad, Halbmesser), formen: Name -> dieselben Reihen verschoben"""
        idx = []
        for j, (grad, f) in enumerate(reihen):
            idx.append([b._punkt(ort(grad, f, k, x0, x1, skal), gew) for k in range(n + 1)])
            for name, ziel in (formen or {}).items():
                if ziel is None:
                    continue
                for k in range(n + 1):
                    w = ort(*ziel[j], k, x0, x1, skal) - ort(grad, f, k, x0, x1, skal)
                    if w.length > 1e-6:
                        b.forme(name, idx[-1][k], w)
        for j in range(len(idx) - 1):
            for k in range(n):
                q = [idx[j][k], idx[j][k + 1], idx[j + 1][k + 1], idx[j + 1][k]]
                nn = (b.v[q[1]] - b.v[q[0]]).cross(b.v[q[3]] - b.v[q[0]]) + (b.v[q[2]] - b.v[q[1]]).cross(b.v[q[3]] - b.v[q[1]])
                if nn.dot((b.v[q[0]] + b.v[q[2]]) / 2 - m) < 0:
                    q.reverse()
                b.t = toene[j] * (1.03 if k % 2 else .97)
                b._flaeche(q[:3], farben[j])
                b._flaeche([q[0], q[2], q[3]], farben[j])
        b.t = 1.0
        return idx
    film = fein_ > 1
    seite = 'lid_links' if v > 0 else 'lid_rechts'
    ab = len(b.v)
    if s['lid'] is not None:
        L = s['lid']
        auf = [(L - 3, 1.020), (L - 5, 1.075), (L + 6, 1.115), (L + (100 - L) * .32, 1.120), (L + (100 - L) * .60, 1.105), (102, 1.075)]
        zu = [(-24, 1.030), (-26, 1.090), (-15, 1.150), (12, 1.165), (50, 1.150), (102, 1.090)]
        f_ = [wmix(HAUT_, s['sack'], .85), wmix(HAUT_, s['sack'], .75), haut_lid, haut_lid, wmix(HAUT_, s['sack'], .3)]
        t_ = [.55, .74, 1.04, 1.0, .86]
    else:
        L = 72
        auf = [(70, 1.020), (68, 1.075), (76, 1.140), (86, 1.170), (98, 1.150), (110, 1.080)]
        zu = [(-24, 1.030), (-26, 1.090), (-15, 1.160), (12, 1.180), (50, 1.170), (110, 1.090)]
        f_ = [wmix(HAUT_, s['sack'], .85), wmix(HAUT_, s['sack'], .8), wmix(HAUT_, s['sack'], .6), wmix(HAUT_, s['sack'], .5), wmix(HAUT_, s['sack'], .3)]
        t_ = [.55, .74, .95, .92, .86]
    fo = {'lid_zu': zu}
    if film:
        fo[seite] = zu
        fo['lid_weit'] = [(min(88, a + max(14, (64 - L))), f) for a, f in auf[:4]] + [(min(100, auf[4][0] + 10), auf[4][1]), auf[5]]
    schale(auf, f_, t_, formen=fo)
    # Lidfalte über dem Lid: ein Wulst Haut
    z0 = max(56, L + 18)
    schale([(z0, 1.115), (z0 + 5, 1.205), (z0 + 20, 1.215), (z0 + 36, 1.09)], [wmix(HAUT_, s['sack'], .60), wmix(HAUT_, s['sack'], .38), wmix(HAUT_, s['sack'], .15)], [.62, 1.0, .96], -.03, 1.03,
           formen={'lid_zu': [(z0 - 8, 1.13), (z0 - 2, 1.200), (z0 + 16, 1.205), (z0 + 36, 1.09)]})
    # Tränensack: Lidrand, schmaler Wulst, großer Sack, Hof
    tief = (.0, .10, .24, .40)[i]
    d = i * 1.5
    if film:
        auf_ = [(-17 - d, 1.015), (-18 - d, 1.070), (-25 - d, 1.125), (-33, 1.135), (-42, 1.21 + tief * .45), (-56, 1.31 + tief * .72), (-68, 1.34 + tief * .95), (-78, 1.27 + tief), (-90, 1.10 + tief * .5)]
        c_ = [wmix(s['sack2'], '#e09a90', .35), s['sack2'], s['sack2'], s['sack'], s['sack'], s['sack'], wmix(s['sack'], '#2a1420', .15), wmix(HAUT_, s['sack'], .6)]
        t_ = [.9, 1.12, .84, 1.04, 1.02, .92, .80, .78]
    else:
        auf_ = [(-17 - d, 1.015), (-18 - d, 1.075), (-28 - d, 1.135), (-37, 1.150), (-52, 1.30 + tief * .6), (-68, 1.34 + tief), (-80, 1.25 + tief), (-92, 1.10 + tief * .5)]
        c_ = [wmix(s['sack2'], '#e09a90', .35), s['sack2'], s['sack2'], s['sack'], s['sack'], wmix(s['sack'], '#2a1420', .12), wmix(HAUT_, s['sack'], .6)]
        t_ = [.9, 1.10, .84, 1.03, .94, .82, .78]
    fo = {}
    if film:
        fo['lid_unten'] = [(a + (20 if j < 3 else 12 if j < 5 else 5), f) for j, (a, f) in enumerate(auf_)]
        fo['lid_weit'] = [(a - (7 if j < 3 else 3 if j < 5 else 0), f) for j, (a, f) in enumerate(auf_)]
        fo['wange_hoch'] = fo['lid_unten']
    schale(auf_, c_, t_, -.02, 1.02, (1.0, .93, 1), formen=fo)
    if i == 3:
        schale([(-66, 1.62), (-74, 1.84), (-84, 1.80), (-96, 1.50)], ['#7c3b58', '#5c283f', '#4c2036'], [1.0, .86, .8], .06, .94, (1, .78, 1))
    if film:
        # Kurze Wimpern am Oberlid
        b.als(HAAR)
        zu_ = zu[1]
        for k in range(1, 14):
            t = k / 14
            nn = lambda gr, ff, tt=t: m + Vector((-v * math.cos(math.pi * tt) * ff, -math.sin(math.pi * tt) * math.cos(math.radians(gr)) * ff, math.sin(math.pi * tt) * math.sin(math.radians(gr)) * ff)) * r
            pa = lambda gr: (nn(gr + 1, 1.080, t - .012), nn(gr + 1, 1.080, t + .012), nn(gr - 6, 1.19))
            q1, q2 = pa(auf[1][0]), pa(zu_[0])
            nn_ = (q1[0] - m).normalized() + Z * .4
            c0 = len(b.v)
            b.plaettchen(q1, nn_, '#2a1a14', gew)
            # plaettchen dreht vielleicht um: Zuordnung über den Ort
            for e in range(3):
                j = min(range(3), key=lambda h: (b.v[c0 + e] - q1[h]).length)
                b.forme('lid_zu', c0 + e, q2[j] - q1[j])
                b.forme(seite, c0 + e, q2[j] - q1[j])
        b.als(HAUT)
    zone(ab, 'lid')


def braue(b, i, v, r, ob, fein_, gew, zone):
    """Balkenbraue aus dicken, überlappenden Büscheln, die nach außen gekämmt sind"""
    s = STUFEN[i]
    w0, hoch = s['braue']
    b.als(HAAR)
    ab = len(b.v)
    zf = random.Random(70 + i * 2 + (v > 0))
    def lage(d):
        """Mittellinie: d von -1 innen bis 1 außen, Knick bei .15"""
        x = .0525 + d * .036
        z = 1.752 + r * 1.12 + .010 + hoch - (d * .036) * math.tan(math.radians(-w0 if v > 0 else -w0)) * -1 * -.9
        if d > .15:
            z -= (d - .15) * .0085
        return v * x, z
    # Kern: durchgehender Balken mit Fase
    n = (6, 11)[fein_ - 1]
    ringe = []
    for k in range(n + 1):
        d = -1 + 2 * k / n
        x, z = lage(d)
        h = .0148 * (1 - .32 * max(0, d) ** 2) * (.80 if k in (0, n) else 1)
        y = ob.y(x, min(z, 1.86))
        nn = Vector((x * 4, -1, 0)).normalized()
        ringe.append((Vector((x, y - .0040, z)), Vector((0, 0, 1)), nn, h, .0095 * (.75 if k in (0, n) else 1), gew))
    runde(b, ringe, HAAR_, 6, toene=lambda a, j: (.86, 1.02, 1.16, 1.02, .78, .70)[j], schief=0)
    # Büschel
    zahl = (7, 18)[fein_ - 1]
    for k in range(zahl):
        d = -1.0 + 2.0 * (k + .5) / zahl
        for reihe in (0, 1):
            x, z = lage(d + zf.uniform(-.06, .06))
            z += .0085 if reihe else -.0030
            y = ob.y(x, min(z, 1.86)) - .0105 + .002 * reihe
            r_ = Vector((v * (.55 + .5 * d + zf.uniform(-.1, .1)), -.30, (.75 if reihe else .20) - .35 * d + zf.uniform(-.2, .2) + .12 * i * zf.random()))
            keil(b, (x, y, z), r_, (.0150 + .0028 * i * zf.random()) * (.8 if reihe else 1.05), .0052, .0040, (HAAR_, '#5c3b28', '#38221a')[zf.randrange(3)], gew, (v * .15, 0, -.18), t=zf.uniform(.9, 1.12), glieder=(1, 2)[fein_ - 1])
    zone(ab, 'braue')
    b.als(HAUT)


def keil(b, q, r, laenge, breit, dick, col, g=None, biegung=(0, 0, 0), t=1.0, glieder=2, rinne=False, mitte=Vector((0, -.01, 1.74)), g_=None):
    """Haarkeil mit Grat, biegt sich zur Spitze hin. rinne: eine Kerbe teilt ihn in zwei Strähnen."""
    q, r = Vector(q), Vector(r).normalized()
    s = r.cross(Z if abs(r.z) < .9 else Y)
    s = (s - r * s.dot(r)).normalized()
    n = s.cross(r)
    if n.dot(q - Vector(mitte)) < 0:
        n = -n
    bi = Vector(biegung)
    um = ((-1, -.5), (1, -.5), (.95, .15), (.42, .70), (.0, .34), (-.45, .78), (-.95, .15)) if rinne else ((-1, -.5), (1, -.5), (.62, .52), (-.05, .85), (-.68, .48))
    ringe = []
    for k in range(glieder + 1):
        f = k / (glieder + 1)
        m = q + r * laenge * f + bi * laenge * f * f
        w = (1 - .92 * f ** 1.6) * (1 + .10 * math.sin(f * 3))
        ringe.append([b._punkt(m + s * breit * w * x + n * dick * w * y, g) for x, y in um])
    o = b._punkt(q + r * laenge + bi * laenge, g)
    ton = (.62, .84, 1.06, .80, 1.18, .92, .72) if rinne else (.62, .86, 1.16, 1.02, .78)
    abf = len(b.f)
    for a, c in zip(ringe, ringe[1:]):
        for k in range(len(um)):
            l = (k + 1) % len(um)
            b.t = t * ton[k]
            b._flaeche([a[k], a[l], c[l], c[k]], col)
    for k in range(len(um)):
        b.t = t * ton[k] * 1.07
        b._flaeche([ringe[-1][k], ringe[-1][(k + 1) % len(um)], o], col)
    b.t = 1.0
    # Unten offen, der Fuß steckt im Haar: Ausrichtung über den Rauminhalt mit gedachtem Boden
    m = sum((b.v[k] for k in ringe[0]), Vector()) / len(um)
    vol = 0
    for f in b.f[abf:]:
        a = b.v[f[0]] - m
        for k in range(1, len(f) - 1):
            vol += a.dot((b.v[f[k]] - m).cross(b.v[f[k + 1]] - m))
    if vol < 0:
        for k in range(abf, len(b.f)):
            b.f[k] = list(reversed(b.f[k]))


# ---------- Mund ----------
def mund(b, i, mu, ob, fein_, gew, zufall, zone):
    s = STUFEN[i]
    W, H = mu.W, mu.H
    lf = wmix(HAUT_, '#8a3030', .42)
    N = (12, 22)[fein_ - 1]
    ts = [-math.cos(math.pi * k / N) * .55 + (-1 + 2 * k / N) * .45 for k in range(N + 1)]
    zl = lambda x, unten: float((mu.unten if unten else mu.oben)(np.float32(x)))
    # Lippen: innen, Kante, Wulst, Rand
    b.als(HAUT)
    for unten, dick in ((False, .0078), (True, .0118)):
        ab = len(b.v)
        zv = -1 if unten else 1
        prof = [(-.0022, .0105), (.0002, -.0012), (.26, -.0062), (.60, -.0070 if unten else -.0055), (1.0, .0012)] if fein_ == 1 else [(-.0030, .0120), (-.0012, .0020), (.0002, -.0022), (.20, -.0058), (.42, -.0076 if unten else -.0066), (.70, -.0056 if unten else -.0040), (1.0, .0012)]
        reihen = []
        for k_, (h, dy) in enumerate(prof):
            r_ = []
            for t in ts:
                f = 1 - .62 * abs(t) ** 2.4
                x = t * W * (1 + (.045 if h > .5 else .02 if h > .1 else 0))
                z = zl(x if abs(x) < W else math.copysign(W, x), unten)
                bogen = 0
                if not unten and h > .5:   # Amorbogen
                    bogen = .0022 * gl_(abs(t) - .20, .13) - .0018 * gl_(t, .10)
                z += zv * (h * dick * f if h > .001 or h < 0 and False else h) + bogen * h
                y = ob.y(x, z) + dy * (f if dy < 0 else 1)
                r_.append(Vector((x, y, z)))
            reihen.append(r_)
        ton = ([.62, .92, 1.08, .92] if unten else [.55, .74, .88, 1.04]) if fein_ == 1 else ([.55, .72, 1.02, 1.12, .98, .86] if unten else [.5, .62, .76, .88, 1.0, 1.05])
        c = [wmix(lf, '#7a1c24', .4)] + [lf] * (len(prof) - 3) + [wmix(lf, HAUT_, .45 if unten else .25)]
        abf = len(b.f)
        idx = [[b._punkt(q, gew) for q in r_] for r_ in reihen]
        for j in range(len(idx) - 1):
            for k in range(N):
                q = [idx[j][k], idx[j][k + 1], idx[j + 1][k + 1], idx[j + 1][k]]
                if unten:
                    q.reverse()
                b.t = ton[j] * (1.04 if (k * 5 + j) % 3 == 0 else .98)
                for d in ((q[0], q[1], q[2]), (q[0], q[2], q[3])) if (j + k) % 2 else ((q[0], q[1], q[3]), (q[1], q[2], q[3])):
                    b._flaeche(list(d), c[j])
        # Vorn ist vorn
        if sum(((b.v[f[1]] - b.v[f[0]]).cross(b.v[f[2]] - b.v[f[0]])).y for f in b.f[abf:]) > 0:
            for k in range(abf, len(b.f)):
                b.f[k] = list(reversed(b.f[k]))
        b.t = 1.0
        zone(ab, 'unten' if unten else 'oben')
    # Zahnfleisch und Zähne
    luecke = s['luecke']
    def zahnfleisch(unten):
        ab = len(b.v)
        b.als(NASS)
        r1, r2, r3 = [], [], []
        for k in range(9):
            x = (-1 + k / 4) * W * .92
            z = zl(x, unten)
            y = ob.y(x, z)
            zv = -1 if unten else 1
            wulst = .0015 if k % 2 else 0
            r1.append(Vector((x, y + .010, z + zv * .006)))
            r2.append(Vector((x, y + .0035, z + zv * .0005)))
            r3.append(Vector((x, y + .0045, z - zv * (.0030 + wulst if H > .02 else .001))))
        for a, c, t in ((r1, r2, .7), (r2, r3, 1.0)):
            for k in range(8):
                b.t = t
                b.plaettchen([a[k], a[k + 1], c[k + 1], c[k]], (0, -1, 0), '#b8505a', gew)
        b.t = 1.0
        zone(ab, 'unten' if unten else 'oben')
    zahnfleisch(False)
    if H > .018:
        zahnfleisch(True)
    b.als(LACK)
    def zahn(x, z, br, hz, kipp, unten):
        """Kantiger Zahn: am Hals schmal, unten breit, Ecken gebrochen, dazu ein Fleck oder eine Kerbe"""
        y = ob.y(x, z) - .0022 + .0010 * abs(x) / W
        R = dreh('y', kipp, 'z', math.degrees(math.atan2(x, .13)))
        m = Vector((x, y + .0035, z))
        zv = 1 if unten else -1
        u, w, h = R @ X, R @ Y, R @ Z * zv
        t0 = zufall.uniform(.92, 1.05)
        prof = [(-.55, .80, .80), (-.10, .96, 1.0), (.36, 1.0, .92), (.50, .90, .62)]
        kerbe = zufall.random() < .10 * i
        idx = []
        for f, bx, by in prof:
            c = m + h * hz * f
            r_ = []
            for a, d in ((-1, .55), (-1, -.45), (-.62, -1), (.62, -1), (1, -.45), (1, .55)):
                q = c + u * a * bx * br / 2 + w * d * by * .0042
                if kerbe and f > .3 and a > .5:
                    q -= h * hz * .28
                r_.append(b._punkt(q, gew))
            idx.append(r_)
        abf = len(b.f)
        for j in range(3):
            for k in range(6):
                l = (k + 1) % 6
                b.t = t0 * (.78, 1.0, 1.05)[j] * (.8, .98, 1.08, .98, .8, .6)[k]
                b._flaeche([idx[j][k], idx[j][l], idx[j + 1][l], idx[j + 1][k]], wmix(s['zahn'], '#a87a34', .25 + .12 * i) if j == 0 else s['zahn'])
        b.t = t0 * .9
        b._flaeche(list(idx[-1]), s['zahn'])
        b._flaeche(list(reversed(idx[0])), s['zahn'])
        b.t = 1.0
        b.richte(abf)
    ab = len(b.v)
    for j in range(7):
        x = (j - 3) / 3.75 * W
        if j not in luecke:
            z = zl(x, False)
            hz = min(.0205 if j in (3,) else .019 if j in (2, 4) else .0155, max(.0095, H * .70))
            zahn(x, z - hz * .40 + .001, W * .252, hz, zufall.uniform(-3, 3) * (1 + i * 1.6), False)
    zone(ab, 'oben')
    ab = len(b.v)
    if H > .018:
        for j in range(5):
            x = (j - 2) / 3.1 * W
            if j + 10 not in luecke:
                z = zl(x, True)
                zahn(x, z + .0035, W * .235, .0125, zufall.uniform(-4, 4) * (1 + i * 1.5), True)
    # Zunge mit Furche
    b.als(NASS)
    b.zunge = []
    c0 = len(b.v)
    zz = zl(0, True)
    ringe = []
    n = (3, 6)[fein_ - 1]
    for k in range(n + 1):
        t = k / n
        y = -.066 - .040 * t
        f = math.sqrt(max(.05, 1 - (max(0, t - .45) / .60) ** 2))
        ringe.append((Vector((.003, y, zz - .004 + H * .16 * math.sin(t * 2.4))), X, Z, W * .52 * f, max(.0035, H * .20) * f, gew))
    runde(b, ringe, '#b8444e', (8, 12)[fein_ - 1], toene=lambda a, j: (1.0, 1.08, .84, 1.08, 1.0, .8, .8, .8, .9, .8, .8, .8)[j])
    b.zunge = list(range(c0, len(b.v)))
    zone(ab, 'unten')
    b.als(HAUT)


# ---------- Haar ----------
def haare(b, i, fein_, gew, zufall):
    """Kappe mit eingekämmten Furchen, darauf dicke Strähnen in Lagen. Mit jeder Stufe stehen sie wilder ab."""
    s = STUFEN[i]
    dunkel, mittel, hell = '#38221a', HAAR_, '#66432c'
    wirr = s['wirr']
    b.als(HAAR)
    welle = wellen(90 + i, .06)
    knt = grate(91, .045, 8, (1, 1, 2.4))
    def feld(x, y, z):
        d = _hirn(x, y, z) - .0085 - .0045 * knt(x, y, z) - .003 * welle(x, y, z)
        ax = np.abs(x)
        # Haaransatz: Stirn, Geheimratsecken, Koteletten vor dem Ohr, um das Ohr herum, Nacken
        stirn_ = 1.8420 + .010 * gl(ax, .070, .020) - .004 * gl(ax, 0, .03) + .0035 * zick(x * 60)
        seite = np.interp(y, (-.085, -.058, -.040, -.012, -.006, .034, .044, .075, .115), (1.842, 1.824, 1.712, 1.704, 1.778, 1.778, 1.700, 1.640, 1.630))
        grenze = np.where(y < -.085, stirn_, seite + .003 * zick(y * 70))
        return smax(d, grenze - z, .004)
    p, f = groesstes(*vernetze(feld, (-.135, -.135, 1.615), (.135, .140, 1.935), .0030))
    p, f = grob(p, f, (560, 1500)[fein_ - 1])
    zf = random.Random(5)
    ab = b.form((p, f), lambda m, n: ((dunkel if zf.random() < .55 else mittel), HAAR, T_NICHTS, 1.0 if n.z > -.3 else .7), gew)
    g = Grund(b, ab)
    z_ = lambda a: zufall.uniform(-a, a)
    gl_zahl = (2, 3)[fein_ - 1]
    def k(q, r, l, br, di, bieg=(0, 0, 0)):
        q = Vector(q)
        o, n = g.nah(q)
        q = o - n * .006
        r = Vector(r).normalized() + Vector((z_(.55), z_(.45), z_(.35))) * wirr
        l *= (1 + z_(.22) * wirr + .22 * wirr)
        c = (mittel, hell, mittel, dunkel)[zufall.randrange(4)]
        t = zufall.uniform(.92, 1.10)
        keil(b, q, r, l, br * 1.12, di * .95, c, gew, bieg, t, gl_zahl, True)
        # Nebensträhnen am Fuß
        for sch in (1, -1) if fein_ > 1 else ((1,) if zufall.random() < .25 else ()):
            r2 = (r.normalized() + Vector((sch * .45, z_(.4), z_(.3)))).normalized()
            keil(b, q + r2 * .004 + Vector((sch * br * .6, 0, 0)), r2, l * zufall.uniform(.50, .72), br * .42, di * .42, (hell, mittel)[zufall.randrange(2)], gew, bieg, t, max(1, gl_zahl - 1))
    for j in range(7):
        x = (j - 3) * .029
        k((x, -.092 + abs(x) * .30, 1.862 - abs(x) * .14), (.30 + x * 3, -.80, .52 - .55 * wirr * (j % 2)), .080 + .010 * (j % 2), .0225, .024, (.10, .02, -.42 + .5 * wirr))
    for reihe, (y, n) in enumerate(((-.045, 5), (-.004, 6), (.036, 5), (.076, 4))):
        for j in range(n):
            x = (j - (n - 1) / 2) * (.040 if n < 6 else .034)
            k((x, y, 1.905 - abs(x) * .28 - max(0, y - .03) * .3), (.15 + x * 9, -.25 + y * 7, 1.0), .078 + .014 * ((j + reihe) % 2), .025, .026, (.12, .15, -.10))
    for v in (1, -1):
        for j, (y, z, l) in enumerate(((-.040, 1.842, .066), (.006, 1.850, .076), (.050, 1.842, .080), (.028, 1.800, .066), (.070, 1.790, .066))):
            k((v * .112, y, z), (v * 1.0, .30 + y * 3, .25 - .6 * (j > 2)), l * (.8 + .3 * wirr), .0235, .023, (0, .2, .10 + .3 * wirr))
        # Kotelette
        for j in range((3, 6)[fein_ - 1]):
            zz = 1.775 - j * .056 / (3, 6)[fein_ - 1]
            o, n = g.nah(Vector((v * .115, -.026, zz)))
            keil(b, o - n * .002, (v * .10, -.12 + .1 * (j % 2), -1), .030, .0125, .0065, (mittel, dunkel)[j % 2], gew, (0, 0, 0), 1.0, 1)
    for j in range(10 + i):
        x = ((j % 5) - 2) * .040 + (.018 if (j // 5) % 2 else 0)
        z = 1.846 - (j // 5) * .056
        k((x, .118 - abs(x) * .4, z), (x * 6, 1.0, .10 - .45 * (j // 5)), .068, .025, .023, (0, 0, -.3 + .5 * wirr))
    # Nacken: kurze Spitzen nach unten
    for j in range((7, 13)[fein_ - 1]):
        a = (j / ((7, 13)[fein_ - 1] - 1) - .5) * 1.7
        q = Vector((math.sin(a) * .11, math.cos(a) * .115, 1.652 + zufall.uniform(0, .012)))
        o, n = g.nah(q)
        keil(b, o - n * .003 + Z * .010, (math.sin(a) * .25, .22, -1), .034 + .008 * zufall.random(), .015, .010, (mittel, dunkel)[j % 2], gew, (0, .1, 0), 1.0, 1)
    b.als(HAUT)
