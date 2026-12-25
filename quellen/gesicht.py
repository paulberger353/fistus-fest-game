"""Gesicht, Bart und klobige Hände, dazu Aufschriften. Für alle Figuren außer Fistus.
b.boss: feiner, bis 5.000 Dreiecke je Figur, sonst sparsam."""
from teile import *


# ---------- Schrift aus Strichen, je Buchstabe in einem Feld von 1 x 1 ----------
STRICHE = {
    'S': [[(1, .9), (.2, 1), (0, .75), (.2, .55), (.8, .45), (1, .25), (.8, 0), (0, .1)]], 'E': [[(1, 1), (0, 1), (0, 0), (1, 0)], [(0, .5), (.8, .5)]],
    'C': [[(1, .85), (.7, 1), (.2, 1), (0, .7), (0, .3), (.2, 0), (.7, 0), (1, .15)]], 'U': [[(0, 1), (0, .2), (.25, 0), (.75, 0), (1, .2), (1, 1)]],
    'R': [[(0, 0), (0, 1), (.8, 1), (1, .75), (.8, .5), (0, .5)], [(.45, .5), (1, 0)]], 'I': [[(.5, 0), (.5, 1)]], 'T': [[(0, 1), (1, 1)], [(.5, 1), (.5, 0)]],
    'Y': [[(0, 1), (.5, .5), (1, 1)], [(.5, .5), (.5, 0)]], 'W': [[(0, 1), (.25, 0), (.5, .6), (.75, 0), (1, 1)]], 'O': [[(.2, 0), (0, .3), (0, .7), (.2, 1), (.8, 1), (1, .7), (1, .3), (.8, 0), (.2, 0)]],
    'A': [[(0, 0), (.5, 1), (1, 0)], [(.2, .38), (.8, .38)]], 'M': [[(0, 0), (0, 1), (.5, .4), (1, 1), (1, 0)]], 'N': [[(0, 0), (0, 1), (1, 0), (1, 1)]], 'K': [[(0, 0), (0, 1)], [(1, 1), (0, .45), (1, 0)]],
    'L': [[(0, 1), (0, 0), (1, 0)]], 'H': [[(0, 0), (0, 1)], [(1, 0), (1, 1)], [(0, .5), (1, .5)]],
}


def pranke(b, v, x0, g, haut, form='faust', gr=1.0, handschuh=None, z0=1.45, ringe_=None, schmutz=False):
    """Klobige Hand ab Handgelenk x0 nach außen: Finger als Kästen, Knöchel, Nägel."""
    P = lambda x, y, z: Vector((x0 + v * x * gr, y * gr, z0 + z * gr))
    hs = handschuh or haut
    ringe = [(P(-.012, 0, 0), .030 * gr, .036 * gr, g), (P(.030, 0, 0), .036 * gr, .052 * gr, g), (P(.072, 0, .002), .036 * gr, .062 * gr, g), (P(.104, 0, .004), .030 * gr, .063 * gr, g)]
    rohr(b, ringe if b.boss else ringe[::2] + ringe[3:], hs, Z, Y, 8, (1.08, .98, .88, .80, .76, .84, .96, 1.06))
    def glied(a, c, br, dick, col, t=1.0, spitz=.92):
        d = (c - a).normalized()
        q = Y * 1.0
        q = (q - d * q.dot(d)).normalized()
        u = d.cross(q)
        b.t = t
        b.loft([(a - d * .004 * gr, br, dick, g), (c, br * spitz, dick * spitz, g)], col, q, u, 0)
        b.t = 1.0
        return d, q, u
    if form == 'faust':
        for i in range(4):
            y = -.0475 + i * .0318
            l = (.056, .060, .056, .046)[i]
            glied(P(.088, y, .012), P(.088 + l, y, .006), .0162 * gr, .0205 * gr, hs if i % 5 == 9 else haut, 1.0)
            glied(P(.086 + l, y, .014), P(.080 + l, y, -.044), .0160 * gr, .0185 * gr, haut, 1.06, .94)
            if b.boss:
                glied(P(.078 + l, y, -.044), P(.052, y, -.050), .0154 * gr, .0165 * gr, haut, .80, .9)
            # Knöchel, gerötet
            s = b._punkt(P(.098, y, .046), g)
            rand = [b._punkt(P(.098 + a, y + c, .028), g) for a, c in ((-.020, 0), (0, -.0155), (.020, 0), (0, .0155))]
            for j in range(4):
                b.t = (1.0, 1.1, 1.06, .92)[j]
                b._flaeche([rand[j], rand[(j + 1) % 4], s], mischen(haut, '#b0503e', .22) if not handschuh else ton(hs, 1.5), 'Farbe')
            b.t = 1.0
        glied(P(.030, -.058, -.020), P(.086, -.078, -.030), .020 * gr, .021 * gr, haut, .96)
        d, q, u = glied(P(.082, -.080, -.030), P(.124, -.052, -.040), .018 * gr, .018 * gr, haut, 1.04)
        b.plaettchen([P(.100, -.0865, -.022), P(.120, -.074, -.026), P(.120, -.074, -.044), P(.100, -.0865, -.042)], (0, -1, 0), mischen(haut, '#ffffff', .35), g)
        if ringe_:
            for i in ringe_:
                b.kasten(P(.118, -.0475 + i * .0318, .010), (.016 * gr, .036 * gr, .046 * gr), '#d0a648', g)
                b.kasten(P(.118, -.0475 + i * .0318, .036), (.018 * gr, .022 * gr, .010 * gr), '#f0cc70', g, spitz=(.6, .6))
    else:
        for i in range(4):
            y = -.044 + i * .0295
            s = (i - 1.5) * .17
            l1, l2 = (.046, .050, .047, .038)[i], (.042, .047, .043, .034)[i]
            a, c = P(.098, y, .004), P(.098 + l1 * math.cos(s), y + l1 * math.sin(s), .000)
            e = P(.098 + (l1 + l2) * math.cos(s), y + (l1 + l2) * math.sin(s), -.014)
            glied(a, c, .0150 * gr, .0150 * gr, haut, 1.0)
            d, q, u = glied(c, e, .0140 * gr, .0135 * gr, haut, 1.05, .78)
            u = u if u.z > 0 else -u
            m = e - d * .010 * gr + u * .0125 * gr
            b.plaettchen([m - d * .010 * gr - q * .0085 * gr, m - d * .010 * gr + q * .0085 * gr, m + d * .008 * gr + q * .007 * gr, m + d * .008 * gr - q * .007 * gr], u, mischen(haut, '#ffffff', .32), g)
            b.t = .7
            m = c + u * .0155 * gr
            b.plaettchen([m - d * .003 * gr - q * .010 * gr, m - d * .003 * gr + q * .010 * gr, m + d * .002 * gr + q * .010 * gr, m + d * .002 * gr - q * .010 * gr], u, haut, g)
            b.t = 1.0
        glied(P(.028, -.048, -.008), P(.066, -.084, -.014), .0175 * gr, .0175 * gr, haut, .96)
        glied(P(.062, -.081, -.014), P(.098, -.104, -.020), .0160 * gr, .0155 * gr, haut, 1.04, .8)
    if handschuh:
        rohr(b, [(P(-.030, 0, 0), .036 * gr, .042 * gr, g), (P(.004, 0, 0), .037 * gr, .044 * gr, g)], ton(hs, 1.35), Z, Y, 7, None, False)
        b.kasten(P(.060, 0, .040), (.050 * gr, .080 * gr, .010 * gr), ton(hs, 1.45), g, spitz=(.8, .85))


def schaedel(b, haut, breit=1.0, kiefer=1.0, bart=None, bis=1.655, stirn=1.0, kiefer_tief=0.0, t0=1.0):
    """Kantiger Schädel wie bei Fistus. bart: Farbe des Schattens auf Kiefer und Oberlippe."""
    g = 'Head'
    zs = ((1.550, .070, .090, .034), (1.568, .084, .104, .054), (1.604, .098, .109, .080), (1.642, .102, .110, .096), (1.680, .102, .108, .106), (1.718, .105, .105, .111), (1.752, .108, .099, .114), (1.784, .110, .116, .116), (1.822, .108, .108, .114), (1.858, .097, .098, .106), (1.886, .070, .072, .080))
    if not b.boss:
        zs = [q for i, q in enumerate(zs) if i not in (1, 7, 9)]
    reihen = []
    for z, br, vo, hi in zs:
        k = breit * (1 + (kiefer - 1) * max(0, min(1, (1.70 - z) / .08)))
        vo += kiefer_tief * max(0, min(1, (1.65 - z) / .06))
        halb = [(0, -vo), (.42 * br * k, -vo + .002), (.76 * br * k, -vo + .016), (.96 * br * k, -vo + .058), (br * k, .002), (.94 * br * breit, hi * .62), (.58 * br * breit, hi * .95)]
        reihen.append([b._punkt(Vector((x, y + (.004 if z > 1.7 else 0), z)), g) for x, y in halb + [(0, hi)] + [(-x, y) for x, y in reversed(halb[1:])]])
    n = len(reihen[0])
    f0 = len(b.f)
    for a in range(len(reihen) - 1):
        z = (zs[a][0] + zs[a + 1][0]) / 2
        for j in range(n):
            k = (j + 1) % n
            seite = min(j, n - 1 - j)
            col = bart if bart and z < bis and seite <= 4 else haut
            b.t = t0 * (1.05, 1.02, .97, .91, .93, .96, 1.0)[seite] * (.80 if 1.73 < z < 1.77 and seite <= 2 else 1) * (1.08 if 1.70 < z < 1.735 and seite == 2 else 1)
            q = [reihen[a][j], reihen[a][k], reihen[a + 1][k], reihen[a + 1][j]]
            if seite in (1, 2, 3):
                t = b.t
                r = (q[:3], [q[0], q[2], q[3]]) if (a + j) % 2 else ([q[0], q[1], q[3]], q[1:])
                b._flaeche(r[0], col, 'Farbe')
                b.t = t * 1.05
                b._flaeche(r[1], col, 'Farbe')
            else:
                b._flaeche(q, col, 'Farbe')
    b.t = .7
    b._flaeche(list(reversed(reihen[0])), bart or haut, 'Farbe')
    b.t = 1.0
    b._flaeche(list(reihen[-1]), haut, 'Farbe')
    return f0, len(b.f)


def nase(b, haut, gross=1.0, farbe_=None, knick=0.0, lang=1.0):
    g = 'Head'
    f = farbe_ or mischen(haut, '#c8604a', .18)
    N = ((1.782, .011, .114, 0), (1.752, .013, .121, .5), (1.722, .017, .134, 1.0), (1.692, .023, .146, .4), (1.676, .025, .145, 0), (1.666, .016, .130, 0))
    idx = []
    for z, br, y, k in N:
        br *= gross
        y = -.108 - (y - .108) * gross * lang
        kx = knick * k
        idx.append([b._punkt(q, g) for q in ((br * 1.5 + kx, -.096, z), (br + kx, y + .010, z), (br * .45 + kx, y, z), (-br * .45 + kx, y, z), (-br + kx, y + .010, z), (-br * 1.5 + kx, -.096, z))])
    for a in range(5):
        for j in range(5):
            b.t = (.80, .95, 1.12, .95, .80)[j] * (.7 if a == 4 else 1)
            b._flaeche([idx[a][j], idx[a][j + 1], idx[a + 1][j + 1], idx[a + 1][j]], haut if a < 2 else f, 'Farbe')
    b.t = .6
    b._flaeche(list(reversed(idx[-1])), f, 'Farbe')
    b.t = 1.0
    for v in (1, -1):
        b.loft([((v * .021 * gross, -.106, 1.692), .010 * gross, .010, g, 0), ((v * .023 * gross, -.110, 1.679), .014 * gross, .015, g, 0), ((v * .021 * gross, -.108, 1.668), .011 * gross, .012, g, 0)], f)
        b.plaettchen([(v * (.017 * gross + dx), -.1255 * (1 + (gross - 1) * .3) + abs(dx) * .5, 1.671 + dz) for dx, dz in ((-.006, -.003), (.006, -.003), (.004, .003), (-.004, .003))], (0, -1, -.2), '#4a2420', g)


def blick(b, haut, *a, **k):
    for v in (1, -1):
        blickseite(b, haut, v, *a, **k)


def blickseite(b, haut, v, r=.024, weiss='#eee6da', iris='#4a3a2a', schau=(0, 0), lid=26, unterlid=-26, neig=0, braue='#2d2018', braue_w=20, braue_z=0.0, braue_dick=.022, sack=None, wimpern=False, x=.049):
    """Ein Auge mit Lidern, Tränensack und Brauen. braue_w: Grad, innen tief."""
    g = 'Head'
    m = Vector((v * x, -.098 - r * .10, 1.752))
    auge(b, m, r, weiss, iris, (schau[0], schau[1]), g, .56, .34, 8 if b.boss else 7, 5 if b.boss else 4, True, 6)
    schale(b, m, r, ((lid, 1.12), ((lid + 95) / 2, 1.13), (104, 1.10)), (mischen(haut, '#6a3a40', .28), haut), g, -.03, 1.03, 5 if b.boss else 4, toene=(.92, .85), zu=((unterlid + 4, 1.17), (38, 1.17), (104, 1.10)))
    schale(b, m, r, ((unterlid, 1.10), ((unterlid - 80) / 2, 1.24), (-84, 1.20)), (sack or mischen(haut, '#6a3a40', .22), haut), g, -.03, 1.03, 5 if b.boss else 4, toene=(1.0, .82))
    if wimpern:
        schale(b, m, r, ((lid - 5, 1.20), (lid + 4, 1.13)), ('#1c1418',), g, .0, 1.0, 5, zu=((unterlid - 4, 1.26), (unterlid + 6, 1.18)))
    ab = len(b.v)
    for dx, w, br, t in ((-.016, braue_w + 4, .038, 1.12), (.016, braue_w - 10, .040, 1.0)):
        x_ = v * (x + dx)
        z = 1.752 + r * 1.35 + .012 + braue_z + dx * math.tan(math.radians(braue_w))
        b.t = t
        b.kasten((x_, -.120 + abs(x_) * .16, z), (br, .024, braue_dick), braue, g, rot=rot('y', -v * w, 'z', v * (8 if dx > 0 else 2)), spitz=(.88, .74))
    b.t = 1.0
    braue_formen(b, ab, x)


def braue_formen(b, ab, x=.049):
    """braue_zorn zieht innen tief, braue_hoch hebt sie, innen am meisten: Angst und Schmerz."""
    for i in range(ab, len(b.v)):
        q = b.v[i]
        innen = max(-1, min(1, (x - abs(q.x)) / .036))
        b.forme('braue_zorn', i, (-math.copysign(.004, q.x) * (innen > 0), -.002 * (innen > 0), -.004 - .010 * innen))
        b.forme('braue_hoch', i, (0, 0, .009 + .010 * innen))


def mund_formen(b, ab, w, oben, unten, zaehne_oben=(), zaehne_unten=()):
    """Lippen und Höhle ab Ecke ab: oben(t) und unten(t) sind die Höhen der Spaltränder, t von -1 bis 1."""
    for i in range(ab, len(b.v)):
        q = b.v[i]
        t = max(-1.15, min(1.15, q.x / w))
        rand = min(1, t * t)
        tief = q.z <= (oben(t) + unten(t)) / 2 - 1e-5
        if any(i in r for r in zaehne_oben):
            tief = False
        if any(i in r for r in zaehne_unten):
            tief = True
        b.forme('mund_auf', i, (-q.x * .10, 0, -.026 * (1 - rand) if tief else .002 * (1 - rand)))
        b.forme('mund_zorn', i, (q.x * .12, 0, (-.007 if tief else .006) * (1 - rand) - .009 * rand))
        b.forme('mund_laecheln', i, (q.x * .10, .002 * rand, .012 * rand - .002 * (1 - rand)))
    # Hiernach richtet sich der Kiefer (fein.py)
    b.kinn = min(range(ab, len(b.v)), key=lambda i: b.v[i].z + abs(b.v[i].x) * .2)


def mund(b, haut, art='grimmig', w=.044, z=1.634, zahn='#e6dcc0', y=-.1105, bogen=None, offen=None, schief=0.0, lippe=None, voll=1.0):
    """grimmig, zahn: zusammengebissen. reden: halb offen. strich: zu. loch: ohne Zähne. bogen: Winkel hoch oder tief. voll: Lippenhöhe."""
    g = 'Head'
    lf = lippe or mischen(haut, '#8a3a34', .40)
    ts = [-1, -.6, -.2, .2, .6, 1]
    fx = lambda t: Vector((t * w, y + .010 * abs(t) ** 2.5, 0))
    hoch = {'grimmig': .010, 'reden': .022, 'strich': .003}.get(art) if offen is None else offen
    c = {'grimmig': -.012, 'reden': .003, 'strich': -.006}.get(art) if bogen is None else bogen
    zf = lambda t: z + c * t * t + schief * t
    ob = [fx(t) + Z * zf(t) for t in ts]
    un = [fx(t) + Z * (zf(t) - hoch * (1 - t * t * .7)) for t in ts]
    ab = len(b.v)
    zahn_ = range(0)
    for k in range(5):
        b.plaettchen([ob[k], ob[k + 1], un[k + 1], un[k]], (0, -1, 0), '#3a0d12', g)
    if art not in ('strich', 'loch'):
        z_ab = len(b.v)
        for j in range(6):
            t = (j - 2.5) / 3.1
            p = fx(t)
            b.t = .94 + .05 * (j % 2)
            zz, h = zf(t) - hoch * (.45 if art != 'reden' else .2), hoch * (.48 if art != 'reden' else .25)
            b.plaettchen([(p.x + dx * w * .14 + dz * (j * 37 % 7 - 3) * .0003, p.y - .004, zz + dz * h) for dx, dz in ((-1, -1), (1, -1), (1, 1), (-1, 1))], (0, -1, 0), zahn, g)
        b.t = 1.0
        zahn_ = range(z_ab, len(b.v))
    for unten in (False, True):
        r_ = un if unten else ob
        s = -1 if unten else 1
        mi = [p + Vector((0, -.0075 - .0025 * (voll - 1), s * .0030 * voll)) for p in r_]
        au = [p + Vector((0, .001, s * (.0100 if unten else .0075) * voll * (1 - .35 * (voll > 1) * (abs(p.x) > w * .8)))) for p in r_]
        for k in range(5):
            b.t = 1.06 if unten else .85
            b.plaettchen([r_[k], r_[k + 1], mi[k + 1], mi[k]], (0, -1, -s * .6), lf, g)
            b.t = .84 if unten else 1.0
            b.plaettchen([mi[k], mi[k + 1], au[k + 1], au[k]], (0, -1, s * .6), lf, g)
    b.t = 1.0
    mund_formen(b, ab, w, zf, lambda t: zf(t) - hoch * (1 - t * t * .7), (zahn_,))
    for v in (1, -1):
        strich(b, [(v * .028, -.112, 1.680), (v * (w + .012), -.106, 1.658), (v * (w + .014), -.102, 1.628), (v * (w + .008), -.102, 1.612)], .008, (v * .3, -1, 0), haut, g, .68)


def stoppeln(b, f0, f1, zahl, col, saat=1, oben=1.668, mund_=(.052, 1.606, 1.650), gross=1.0):
    zufall = random.Random(saat)
    ziele = []
    for f in b.f[f0:f1]:
        p = [b.v[k] for k in f]
        if sum(q.z for q in p) / len(p) < oben and sum(q.y for q in p) / len(p) < .02:
            for t in ((0, 1, 2), (0, 2, 3))[:len(p) - 2]:
                q = [p[k] for k in t]
                ziele.append((q, (q[1] - q[0]).cross(q[2] - q[0])))
    gew = [n.length for _, n in ziele]
    n_ = 0
    while n_ < zahl:
        q, n = zufall.choices(ziele, gew)[0]
        u, w = math.sqrt(zufall.random()), zufall.random()
        m = q[0] * (1 - u) + q[1] * u * (1 - w) + q[2] * u * w
        if m.z > oben or abs(m.x) < mund_[0] and mund_[1] < m.z < mund_[2]:
            continue
        n = n.normalized()
        n = n if n.dot(m - Vector((0, 0, 1.65))) > 0 else -n
        a = n.cross(Vector((zufall.uniform(-.3, .3), 0, 1))).normalized()
        c = a.cross(n)
        c = -c if c.z > 0 else c
        r = zufall.uniform(.0026, .0038) * gross
        m += n * .001
        b.plaettchen([m - a * r * .8, m + a * r * .8, m + c * r * 2], n, col, 'Head')
        n_ += 1


def vollbart(b, col, lang=1.0, spitz=False):
    """Bart aus Keilen um Kinn und Kiefer, Schnurrbart in zwei Hälften"""
    g = 'Head'
    hell, dunkel = mischen(col, '#ffffff', .12), mischen(col, '#000000', .3)
    b.loft([((0, -.030, 1.560 - .02 * lang), .058, .062, g, .35), ((0, -.018, 1.612), .106, .102, g, .35), ((0, .006, 1.690), .1100, .088, g, .35)], dunkel, oben=False)
    for j, (z, n, r) in enumerate(((1.632, 6, .108), (1.580, 5, .098))):
        for i in range(n):
            w = math.radians((i - (n - 1) / 2) * (118 / (n - 1)) * 1.25)
            if j == 0 and abs(w) < .8:
                continue
            q = Vector((math.sin(w) * r, -.004 - math.cos(w) * r * .98, z))
            keil(b, q, (math.sin(w) * .55, -math.cos(w) * .55, -1), (.062 + .016 * j) * lang, .026, .020, (col, hell, dunkel)[(i + j) % 3], g, (0, .15, -.1))
    for v in (1, -1):
        b.loft([((v * .004, -.124, 1.658), .013, .015, g, .3), ((v * .034, -.121, 1.650), .015, .014, g, .3), ((v * .062, -.106, 1.630), .010, .010, g, .3)], hell, Z, Y)


def kopfmass(b, ab, k):
    fuss = Vector((0, 0, 1.560))
    for i in range(ab, len(b.v)):
        t = b.gew[i].get('Head', 0)
        b.v[i] = b.v[i] + (b.v[i] - fuss) * (k - 1) * t
