"""Gesicht, Bart und Hände, dazu Aufschriften. Für alle Figuren außer Fistus."""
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


# Beugung der Fingerglieder in Grad je Haltung, vom Zeige- zum kleinen Finger, dazu Weg und Beugung des Daumens
HANDFORMEN = {
    'offen': (((14, 24, 16), (17, 27, 17), (21, 31, 19), (27, 35, 22)), ((.030, -.038, -.014), (.062, -.070, -.022), (.090, -.092, -.032), (.108, -.100, -.044))),
    'faust': (((4, 88, 82), (6, 90, 84), (8, 91, 85), (11, 92, 86)), ((.028, -.050, -.020), (.068, -.078, -.030), (.104, -.080, -.042), (.130, -.052, -.048))),
    'griff': (((38, 62, 40), (42, 64, 42), (46, 66, 44), (50, 68, 46)), ((.030, -.038, -.022), (.062, -.062, -.042), (.090, -.064, -.066), (.104, -.050, -.082))),
    'zeigen': (((4, 8, 6), (62, 88, 60), (66, 90, 62), (70, 90, 64)), ((.030, -.044, -.022), (.066, -.066, -.040), (.096, -.054, -.052), (.114, -.034, -.058))),
}
GLIEDLAENGEN = {'offen': ((.041, .026, .021), (.045, .029, .022), (.042, .027, .021), (.033, .021, .018)), 'faust': ((.047, .044, .032), (.050, .046, .033), (.047, .044, .032), (.038, .040, .029))}


def pranke(b, v, x0, g, haut, form='faust', gr=1.0, handschuh=None, z0=1.45, ringe_=None, schmutz=False, zart=1.0):
    """Hand ab Handgelenk x0 nach außen: Handteller mit Ballen, Sehnen, fünf Finger aus einzelnen Gliedern mit Gelenkfalten und Nägeln.
    form: offen, faust, griff, zeigen. zart: unter 1 schlankere Finger."""
    P = lambda x, y, z: Vector((x0 + v * x * gr, y * gr, z0 + z * gr))
    hs = handschuh or haut
    R = lambda x, y, z: Vector((v * x, y, z))
    rosig = mischen(haut, '#c0503e', .16) if isinstance(haut, str) else haut
    innen = mischen(haut, '#e8a890', .22) if isinstance(haut, str) and not handschuh else hs
    toene = (1.10, 1.04, .98, .90, .84, .82, .84, .92, 1.0, 1.06)
    ringe = [(P(-.016, 0, .001), .026 * gr, .034 * gr, g, .97), (P(.004, 0, .001), .0265 * gr, .037 * gr, g), (P(.028, .001, .000), .0295 * gr, .046 * gr, g), (P(.054, .001, .001), .0300 * gr, .053 * gr, g, 1.02), (P(.080, .001, .003), .0265 * gr, .058 * gr, g), (P(.098, .001, .003), .0215 * gr, .0575 * gr, g), (P(.108, .002, .001), .0150 * gr, .053 * gr, g)]
    rohr(b, ringe, hs, Z, Y, 10, toene)
    # Daumenballen und Kleinfingerballen
    glieder(b, [P(.012, -.020, -.012), P(.032, -.036, -.014), P(.056, -.052, -.016), P(.074, -.056, -.014)], [(.012 * gr, .012 * gr), (.022 * gr, .019 * gr), (.020 * gr, .018 * gr), (.010 * gr, .010 * gr)], R(-.7, -.7, 0), innen, g, 6, (1.0, .95, .84, .80, .86, .97))
    glieder(b, [P(.010, .026, -.010), P(.036, .040, -.012), P(.074, .042, -.012), P(.090, .038, -.008)], [(.008 * gr, .010 * gr), (.016 * gr, .017 * gr), (.014 * gr, .016 * gr), (.007 * gr, .009 * gr)], R(-.2, 1, 0), innen, g, 6, (1.0, .92, .82, .80, .86, .97))
    beugt, daumen = HANDFORMEN[form]
    laengen = GLIEDLAENGEN['faust' if form == 'faust' else 'offen']
    nagel = mischen(haut, '#fff0e6', .42) if not schmutz else mischen(haut, '#4a3a28', .55)
    fi = hs if handschuh == haut else haut
    for i in range(4):
        y = -.0435 + i * .0292
        s = (i - 1.35) * (.13 if form == 'offen' else .02)
        d, q = R(math.cos(s), math.sin(s), 0), Vector((v * -math.sin(s), math.cos(s), 0)) * v
        r = (.0142, .0148, .0142, .0124)[i] * gr * zart * (1.08 if form == 'faust' else 1.0)
        w = beugt[i]
        finger(b, P(.099, y, .002 + (.010 if form == 'faust' else 0)), d, q, w, [l * gr for l in laengen[i]], r, fi, g, nagel, rosig)
        # Knöchel und Sehne auf dem Handrücken
        m = P(.099, y, .0195 + (.010 if form in ('faust', 'griff') else .002))
        k = .0135 * gr
        rand = [b._punkt(m + R(a * k * 1.15, c * k * .82, -.007 * gr), g) for a, c in ((-1.3, 0), (-.5, -1), (.7, -.9), (1.1, 0), (.7, .9), (-.5, 1))]
        o = b._punkt(m + Vector((0, 0, .0035 * gr)), g)
        for j in range(6):
            b.t = (1.04, .92, .90, .98, 1.10, 1.12)[j]
            b._flaeche([rand[j], rand[(j + 1) % 6], o], rosig if not handschuh else hs, 'Farbe')
        b.t = 1.0
        if not handschuh and not b.knapp:
            strich(b, [P(.030, y * .42, .0305), P(.062, y * .78, .0315), P(.088, y * .98, .0275)], .0075 * gr, (0, 0, 1), haut, g, 1.10)
            if i < 3:
                strich(b, [P(.070, y + .0145, .0300), P(.100, y + .0146, .0235)], .0050 * gr, (0, 0, 1), haut, g, .74)
    # Daumen
    p = [P(*q) for q in daumen]
    d0 = (p[1] - p[0]).normalized()
    se = (d0.cross(p[3] - p[2]))
    se = se.normalized() if se.length > .0008 else R(0, 0, 1)
    quer = d0.cross(R(.2, -.75, .45)).normalized()
    r = .0168 * gr * zart
    reihen = glieder(b, [p[0], p[0].lerp(p[1], .55), p[1].lerp(p[0], .16), p[1].lerp(p[2], .16), p[1].lerp(p[2], .60), p[2].lerp(p[1], .18), p[2].lerp(p[3], .20), p[2].lerp(p[3], .66), p[2].lerp(p[3], .94), p[3]],
                     [r * 1.05, r * 1.02, (r * 1.08, r * 1.04), (r * 1.04, r * 1.0), r * .92, (r * 1.02, r * .98), (r * 1.0, r * .92), (r * .96, r * .82), (r * .76, r * .56), (r * .44, r * .30)], quer, fi, g, 6, (1.08, .98, .84, .82, .90, 1.0))
    d = (p[3] - p[2]).normalized()
    q_ = (quer - d * quer.dot(d)).normalized()
    u = d.cross(q_)
    A, B = p[2].lerp(p[3], .52), p[2].lerp(p[3], 1.02)
    ecken = [A - q_ * r * .62 + u * r * .92, A + q_ * r * .62 + u * r * .92, B + q_ * r * .52 + u * r * .44, B - q_ * r * .52 + u * r * .44]
    b.plaettchen([e + u * r * .10 for e in ecken], u, nagel if fi is haut or fi == haut else fi, g)
    b.t = .72
    m = p[2] + u * r * 1.02
    b.plaettchen([m - q_ * r * .6 - d * r * .08, m + q_ * r * .6 - d * r * .08, m + q_ * r * .5 + d * r * .08, m - q_ * r * .5 + d * r * .08], u, rosig, g)
    b.t = 1.0
    if ringe_:
        for i in ringe_:
            y = -.0435 + i * .0292
            m = P(.099 + .022, y, .012 if form == 'faust' else -.004)
            s = 1.0
            rr = .0170 * gr
            glieder(b, [m + R(-.0045, 0, 0) * gr, m + R(.0045, 0, 0) * gr], [rr, rr], Vector((0, 1, 0)), '#d0a648', g, 8, (1.15, .95, .8, .7, .7, .8, .95, 1.05))
            b.kasten(m + Vector((0, 0, rr * 1.08)), (.013 * gr, .016 * gr, .007 * gr), '#f0cc70', g, spitz=(.62, .62))
    if handschuh:
        rohr(b, [(P(-.034, 0, 0), .033 * gr, .041 * gr, g, .8), (P(-.028, 0, 0), .0355 * gr, .0435 * gr, g), (P(-.006, 0, 0), .0340 * gr, .0430 * gr, g, .86), (P(.002, 0, 0), .0335 * gr, .0420 * gr, g)], ton(hs, 1.35), Z, Y, 10, (1.05, .92))
        b.kasten(P(-.016, .004, .035), (.018 * gr, .040 * gr, .006 * gr), ton(hs, 1.7), g, spitz=(.9, .9))
        b.kasten(P(.062, 0, .0325), (.052 * gr, .078 * gr, .009 * gr), ton(hs, 1.45), g, spitz=(.8, .85))


# Höhen des Kopfgitters. Zwischen 1,6275 und 1,6405 liegt der Mundspalt
KOPFHOEHEN = (1.550, 1.557, 1.567, 1.580, 1.594, 1.607, 1.618, 1.6275, 1.6405, 1.652, 1.664, 1.678, 1.692, 1.706, 1.721, 1.737, 1.753, 1.769, 1.783, 1.797, 1.815, 1.837, 1.858, 1.876, 1.888, 1.893)
KOPFSPALTEN = (0, .26, .55, .86, 1.18, 1.52, 1.88, 2.24, 2.62, 3.02, 3.46, 4.0, 4.6, 5.25, 6.05, 7)


def schaedel(b, haut, breit=1.0, kiefer=1.0, bart=None, bis=1.655, stirn=1.0, kiefer_tief=0.0, t0=1.0):
    """Schädel mit Augenhöhlen, Brauenwulst, Jochbein, Lachfalte, Mundpartie, Kinn und Schläfe. bart: Farbe des Schattens auf Kiefer und Oberlippe."""
    g = 'Head'
    zs = ((1.550, (.066, .088, .034)), (1.568, (.083, .103, .054)), (1.604, (.097, .1095, .080)), (1.642, (.1015, .1100, .096)), (1.680, (.102, .1085, .106)), (1.718, (.104, .1050, .111)), (1.752, (.1065, .1000, .114)), (1.784, (.109, .1120, .115)), (1.822, (.108, .1070, .113)), (1.858, (.097, .0960, .104)), (1.880, (.072, .0740, .082)), (1.893, (.036, .0380, .044)))
    reihen = []
    for z in KOPFHOEHEN:
        br, vo, hi = kurve(z, zs)
        k = breit * (1 + (kiefer - 1) * max(0, min(1, (1.70 - z) / .08)))
        vo += kiefer_tief * max(0, min(1, (1.65 - z) / .06))
        halb = [(0, -vo), (.42 * br * k, -vo + .002), (.76 * br * k, -vo + .016), (.96 * br * k, -vo + .058), (br * k, .002), (.94 * br * breit, hi * .62), (.58 * br * breit, hi * .95), (0, hi)]
        rand = [(-halb[1][0], halb[1][1])] + halb + [(-halb[6][0], halb[6][1])]
        seite = []
        for s in KOPFSPALTEN:
            if s in (4.6, 6.05) or b.knapp and s == 3.02:  # unter den Haaren
                continue
            i = min(6, int(s))
            t = s - i
            p0, p1, p2, p3 = rand[i], rand[i + 1], rand[i + 2], rand[i + 3]
            x, y = (.5 * (2 * p1[a] + (p2[a] - p0[a]) * t + (2 * p0[a] - 5 * p1[a] + 4 * p2[a] - p3[a]) * t * t + (3 * p1[a] - p0[a] - 3 * p2[a] + p3[a]) * t ** 3) for a in (0, 1))
            seite.append(Vector(gesichtsform(x if 0 < s < 7 else 0, y + (.004 if z > 1.7 else 0), z)))
        reihen.append(seite + [Vector((-q.x, q.y, q.z)) for q in reversed(seite[1:-1])])
    # Kleine Unebenheiten, nie an der Mittellinie und am Mund
    for q in (q for r in reihen[2:-1] for q in r):
        if abs(q.x) > .012 and not (abs(q.x) < .06 and 1.60 < q.z < 1.67):
            n = noise(q * 31.0 + Vector((b.p.get('nr', 1) * 3.7, 0, 0)) if hasattr(b, 'p') else q * 31.0)
            q += Vector((q.x, q.y, 0)).normalized() * .0024 * n
            # Reihen nicht wie Reifen liegen lassen
            if not (q.y < -.06 and 1.60 < q.z < 1.80):
                q.z += .0062 * noise(q * 47.0 + Vector((9, 0, 0)))
    v0 = len(b.v)
    idx = [[b._punkt(q, g) for q in r] for r in reihen]
    n = len(idx[0])
    f0 = len(b.f)
    felder = {}
    for a in range(len(idx) - 1):
        for j in range(n):
            k = (j + 1) % n
            q = [idx[a][j], idx[a][k], idx[a + 1][k], idx[a + 1][j]]
            m = (b.v[q[0]] + b.v[q[1]] + b.v[q[2]] + b.v[q[3]]) / 4
            col = bart if bart and m.z < bis + .006 * math.sin(m.x * 90) and m.y < .012 else haut
            x = abs(m.x)
            t = t0 * (1.04 - .09 * sanft_((x - .035) / .06) * sanft_((.06 - m.y) / .08))
            t *= 1 - .16 * glocke_(m.z, 1.752, .020) * glocke_(x, .046, .030) * (m.y < -.05)
            t *= 1 + .06 * glocke_(m.z, 1.706, .014) * glocke_(x, .066, .024)
            t *= 1 - .07 * glocke_(m.z, 1.613, .008) * glocke_(x, 0, .034) * (m.y < 0)
            felder[a, j] = len(b.f)
            viereck(b, q, col, t, .028)
            felder[a, j] = (felder[a, j], len(b.f))
    b.t = .7
    b._flaeche(list(reversed(idx[0])), bart or haut, 'Farbe')
    b.t = 1.0
    b._flaeche(list(idx[-1]), haut, 'Farbe')
    b.schaedel = dict(idx=idx, felder=felder, f0=f0, f1=len(b.f), v0=v0, v1=len(b.v))
    return f0, len(b.f)


def gesichtsform(x, y, z):
    """Verschiebt einen Punkt des glatten Kopfs zu Höhlen, Knochen und Weichteilen."""
    ax, s = abs(x), (1 if x > 0 else -1 if x < 0 else 0)
    vorn = sanft_((-.012 - y) / .06)
    dy = dx = dz = 0.0
    # Augenhöhle, Brauenwulst mit Kerbe in der Mitte, Stirnhöcker
    dy += .0060 * glocke_(ax, .047, .024) * glocke_(z, 1.753, .015)
    dy -= .0055 * glocke_(ax, .050, .034) * glocke_(z, 1.787, .009) - .0030 * glocke_(ax, 0, .012) * glocke_(z, 1.776, .012)
    dy -= .0025 * glocke_(ax, .036, .024) * glocke_(z, 1.832, .020)
    # Jochbein, darunter die flache Wange
    dy -= .0050 * glocke_(ax, .064, .022) * glocke_(z, 1.703, .013)
    dx += .0040 * glocke_(ax, .092, .022) * glocke_(z, 1.708, .013)
    dx -= .0040 * glocke_(ax, .094, .020) * glocke_(z, 1.664, .018)
    # Lachfalte: schräge Furche vom Nasenflügel am Mund vorbei, daneben wölbt sich die Backe
    fx = .030 + .026 * sanft_((1.692 - z) / .052) - .004 * sanft_((1.632 - z) / .03)
    f = sanft_((1.700 - z) / .016) * sanft_((z - 1.602) / .020)
    dy += .0042 * f * glocke_(ax, fx, .0075)
    dy -= .0038 * f * glocke_(ax, fx + .017, .012) * glocke_(z, 1.668, .028)
    # Mundpartie, Rinne über der Lippe, Kerbe über dem Kinn, Kinn mit Ballen, Kieferkante
    dy -= .0030 * glocke_(ax, 0, .034) * glocke_(z, 1.642, .024)
    dy += .0022 * glocke_(ax, 0, .0065) * glocke_(z, 1.657, .010)
    dy += .0060 * glocke_(ax, 0, .030) * glocke_(z, 1.610, .0085)
    dy -= .0058 * glocke_(ax, .008, .026) * glocke_(z, 1.585, .015)
    dx += .0035 * glocke_(z, 1.602, .018) * glocke_(y, -.030, .040)
    # Schläfe
    dx -= .0050 * glocke_(z, 1.800, .024) * glocke_(y, -.052, .034)
    # Hinterkopf und Nackengrube
    if y > .05:
        dy += .005 * glocke_(z, 1.812, .040) - .008 * glocke_(z, 1.640, .030)
    return (x + s * dx, y + dy * (vorn if y < .05 else 1), z + dz)


def hautpunkt(b, x, z, sonst=-.1105):
    """Punkt auf dem Schädel, von vorn getroffen"""
    s = getattr(b, 'schaedel', None)
    if not s:
        return Vector((x, sonst, z))
    if s.get('stand') != len(b.v):
        from mathutils.bvhtree import BVHTree
        s['baum'], s['stand'] = BVHTree.FromPolygons(b.v, b.f[s['f0']:s['f1']]), len(b.v)
    p = s['baum'].ray_cast(Vector((x, -.4, z)), Vector((0, 1, 0)))[0]
    return p if p else Vector((x, sonst, z))


def hautstrahl(b, grad, z, sonst=.105):
    """Punkt auf der Haut rundherum: grad 0 ist vorn, positiv nach +x."""
    s, w = b.schaedel, math.radians(grad)
    hautpunkt(b, 0, z, -.1)
    d = Vector((math.sin(w), -math.cos(w), 0))
    m = Vector((0, .010, z))
    p = s['baum'].ray_cast(m + d * .4, -d)[0]
    return p if p is not None and (p - m).dot(d) > 0 else m + d * sonst


def nase(b, haut, gross=1.0, farbe_=None, knick=0.0, lang=1.0):
    f = farbe_ or mischen(haut, '#c8604a', .18)
    N = ((1.784, .011, .113), (1.754, .013, .121), (1.724, .0165, .133), (1.698, .0215, .1455), (1.680, .0245, .1465), (1.665, .0165, .131))
    N = [(z, br, .108 + (y - .108) * lang) for z, br, y in N]
    nasenkoerper(b, haut, N, gross, f, knick)


def nasenkoerper(b, haut, N, gross=1.0, f=None, knick=0.0):
    """Nase aus einem Profil (Höhe, halbe Breite, Tiefe): Rücken, Flanken, Spitze, Flügel mit Furche, Steg und Löcher."""
    g = 'Head'
    f = f or mischen(haut, '#c8604a', .16)
    unten, oben = N[-1][0], N[0][0]
    pro = [(z, (br, y, k)) for (z, br, y), k in sorted(zip(N, (0, .7, 1.0, .5, .1, 0)))]
    hs = [oben, N[1][0] + .010, N[1][0] - .006, (N[1][0] + N[2][0]) / 2, N[2][0], (N[2][0] + N[3][0]) / 2, N[3][0], (N[3][0] + N[4][0]) / 2, N[4][0], (N[4][0] * .45 + unten * .55), unten]
    q = []
    for z in hs:
        br, y, k = kurve(z, pro)
        br *= gross
        y = -.108 - (y - .108) * gross
        kx = knick * k
        spitze = sanft_((N[2][0] - z) / (N[2][0] - N[4][0]))
        q.append([b._punkt(p, g) for s in (1, -1) for p in ([(br * 1.75 + kx * .3, -.092, z), (br * 1.32 + kx * .7, max(y + .020, y * .82), z), (br * .95 + kx, y + .0105, z), (br * (.56 + .08 * spitze) + kx, y + .0035, z), (br * .20 + kx, y, z)] if s > 0 else
                                                             [(-br * .20 + kx, y, z), (-br * (.56 + .08 * spitze) + kx, y + .0035, z), (-br * .95 + kx, y + .0105, z), (-br * 1.32 + kx * .7, max(y + .020, y * .82), z), (-br * 1.75 + kx * .3, -.092, z)])])
    for a in range(len(hs) - 1):
        for j in range(9):
            t = (.72, .82, .94, 1.06, 1.17, 1.04, .92, .82, .72)[j] * (.60 if a >= 9 else .84 if a == 8 else 1.07 if a in (6, 7) else .95 if a < 2 else 1)
            c = haut if a < 3 else mischen(haut, f, min(1, (a - 2) / 4)) if isinstance(haut, str) and isinstance(f, str) else f
            viereck(b, [q[a][j], q[a][j + 1], q[a + 1][j + 1], q[a + 1][j]], c, t, .02)
    b.t = .55
    b._flaeche(list(reversed(q[-1])), f, 'Farbe')
    b.t = 1.0
    z, br, y = N[4]
    br *= gross
    vo = -.108 - (y - .108) * gross
    for v in (1, -1):
        # Flügel mit runder Backe, dahinter die Furche
        b.loft([((v * br * .86, -.104, z + .018), br * .26, .008, g), ((v * br * .98, (-.108 + vo) / 2 + .010, z + .010), br * .44, .013, g), ((v * br * 1.02, (-.108 + vo) / 2 + .008, z - .001), br * .47, .0155, g), ((v * br * .92, (-.108 + vo) / 2 + .009, z - .010), br * .40, .0125, g)], f, n=8)
        p = [hautpunkt(b, v * br * x, z + dz) + Vector((0, -.0012, 0)) for x, dz in ((1.18, .020), (1.52, .010), (1.58, -.002), (1.36, -.011))]
        strich(b, p, .0050 * gross, (v * .5, -1, 0), haut, g, .62)
        m = Vector((v * br * .66, (-.108 + vo) / 2 - .003, z - .0118))
        b.plaettchen([m + Vector((v * math.cos(w) * .0058 * gross, math.sin(w) * .0085 * gross, 0)) for w in (.3, 1.3, 2.4, 3.5, 4.6, 5.6)], (0, 0, -1), '#3a1614', g)
        b.plaettchen([(v * (br * .66 + dx * gross), vo * .5 - .054 - .012 * gross - abs(dx) * .3, z - .0110 + dz) for dx, dz in ((-.0055, -.002), (.0055, -.0030), (.0045, .0028), (-.0040, .0030))], (0, -1, -.5), '#3a1614', g)


def blick(b, haut, *a, **k):
    for v in (1, -1):
        blickseite(b, haut, v, *a, **k)


def blickseite(b, haut, v, r=.024, weiss='#eee6da', iris='#4a3a2a', schau=(0, 0), lid=26, unterlid=-26, neig=0, braue='#2d2018', braue_w=20, braue_z=0.0, braue_dick=.022, sack=None, wimpern=False, x=.049, saecke=.6):
    """Ein Auge mit Lidkante, Lidfalte, Tränensack, Tränenwinkel und Brauen aus Haaren. braue_w: Grad, innen tief. saecke: Größe des Tränensacks."""
    g = 'Head'
    m = Vector((v * x, -.098 - r * .10, 1.752))
    auge(b, m, r, weiss, iris, (schau[0], schau[1]), g, .58, .34, 8 if b.menge else 9 if b.knapp else 10, 5 if b.knapp else 6, True, 6 if b.menge else 8)
    lila = mischen(haut, '#6a3a40', .28)
    kante = mischen(haut, '#3a1c1c', .55)
    falz = lid + (104 - lid) * .46
    schale(b, m, r, ((lid - 2, 1.05), (lid, 1.135), (lid + 5, 1.165), ((lid + falz) / 2 + 2, 1.170), (falz, 1.130), (falz + 7, 1.185), ((falz + 112) / 2 + 3, 1.165), (112, 1.06)),
           (kante, kante if wimpern else lila, lila, lila, mischen(haut, '#4a2a2a', .30), haut, haut), g, -.03, 1.03, 8, toene=(.60, .92, .98, .90, .62, 1.0, .92),
           zu=((unterlid + 1, 1.05), (unterlid + 3, 1.165), (unterlid + 8, 1.185), (24, 1.195), (52, 1.185), (60, 1.200), (84, 1.170), (112, 1.06)))
    s = saecke
    schale(b, m, r, ((unterlid + 3, 1.045), (unterlid, 1.125), (unterlid - 6, 1.145), ((unterlid - 58) / 2, 1.150 + .03 * s), (-56, 1.180 + .10 * s), (-70, 1.190 + .13 * s), (-84, 1.170 + .06 * s), (-102, 1.06)),
           (mischen(haut, '#b0504a', .5), mischen(haut, '#b0504a', .18), sack or mischen(haut, '#6a3a40', .22), sack or mischen(haut, '#6a3a40', .24), sack or mischen(haut, '#6a3a40', .24), mischen(haut, '#5a2a34', .30), haut), g, -.03, 1.03, 8, toene=(.80, 1.08, .97, 1.02, .98, .70, .92))
    # Tränenwinkel
    q = m + Vector((-v * r * .93, -r * .42, -r * .06))
    b.plaettchen([q + Vector((-v * r * .16, .001, 0)), q + Vector((v * r * .10, -r * .16, r * .15)), q + Vector((v * r * .16, -r * .22, -r * .10))], (-v * .2, -1, 0), '#d8807a', g)
    if wimpern:
        schale(b, m, r, ((lid - 7, 1.235), (lid + 3, 1.150)), ('#1c1418',), g, .0, 1.0, 8, zu=((unterlid - 6, 1.275), (unterlid + 5, 1.185)))
    augenbraue(b, v, r, x, braue, braue_w, braue_z, braue_dick)


def augenbraue(b, v, r, x, col, grad, hoch=0.0, dick=.022):
    """Braue: gewölbter Balken, der außen spitz ausläuft, darauf einzelne Haarbüschel nach oben außen."""
    g = 'Head'
    ab = len(b.v)
    z0 = 1.752 + r * 1.35 + .012 + hoch
    hell, dunkel = (mischen(col, '#ffffff', .14), mischen(col, '#000000', .28)) if isinstance(col, str) else (ton(col, 1.25), ton(col, .7))
    def ort(t):
        """t von innen (0) nach außen (1)"""
        d = -.0345 + .071 * t
        w = grad + 4 - 14 * sanft_((t - .35) / .4)
        knie = -.0345 + .071 * .52
        z = z0 + (d * math.tan(math.radians(grad + 4)) if d < knie else knie * math.tan(math.radians(grad + 4)) + (d - knie) * math.tan(math.radians(grad - 13)))
        ax = x + d
        return Vector((v * ax, -.121 + ax * .16 + .010 * sanft_((t - .6) / .4), z))
    ts = (0, .16, .36, .56, .78, 1.0)
    ho = (.70, 1.0, 1.02, .92, .66, .22)
    ringe = []
    for t, k in zip(ts, ho):
        q, h = ort(t), dick * .5 * k
        ringe.append([b._punkt(q + Vector(e), g) for e in ((0, .010, h * 1.02), (0, -.006, h * .72), (0, -.0105, -.1 * h), (0, -.005, -h * .85), (0, .010, -h))])
    for i in range(5):
        for j in range(4):
            b.t = (1.12, 1.02, .86, .66)[j] * (1.04 if i % 2 else .96)
            b._flaeche([ringe[i][j], ringe[i][j + 1], ringe[i + 1][j + 1], ringe[i + 1][j]], col, 'Farbe')
        b.t = .7
        b._flaeche([ringe[i][4], ringe[i][0], ringe[i + 1][0], ringe[i + 1][4]], col, 'Farbe')
    b.t = 1.0
    b._flaeche(list(reversed(ringe[0])), col, 'Farbe')
    b._flaeche(list(ringe[-1]), col, 'Farbe')
    for i in range(9):
        t = (i + .4) / 9
        q = ort(t) + Vector((0, -.0085, dick * (.16 if i % 2 else -.10) * (1 - .5 * t)))
        lang = dick * (.92 - .30 * t)
        b.t = 1.0
        b.zacke(q, (v * (.45 + 1.1 * t), -.32, 1.0 - .95 * t), dick * .20, lang, (hell, col, dunkel)[i % 3], g, 3)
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
    b.mundort = (w, (oben(0) + unten(0)) / 2)


def mundspalt(b, w, oben, unten):
    """Öffnet den Schädel hinter den Lippen, damit der Mund eine echte Höhle hat. Der untere Rand geht mit dem Kiefer."""
    s = getattr(b, 'schaedel', None)
    if not s:
        return
    idx = s['idx']
    n = len(idx[0])
    m = (oben(0) + unten(0)) / 2
    a = max(1, min(len(idx) - 4, max(i for i in range(len(idx)) if KOPFHOEHEN[i] < m)))
    auf, tiefer = 1.664, 1.566
    spalten = [j for j in range(n) if b.v[idx[a][j]].y < -.05 and abs(b.v[idx[a][j]].x) < w * 1.9]
    alt = {(i, j): b.v[idx[i][j]].z for i in range(2, 12) if i < len(idx) for j in spalten}
    drin = set()
    for j in spalten:
        ax = abs(b.v[idx[a][j]].x)
        t = min(1.0, ax / w)
        f = 1 - sanft_((ax - w * .86) / (w * .7))
        rand = .0042 * (1 - .75 * t * t)
        zo, zu = oben(t if b.v[idx[a][j]].x > 0 else -t) + rand, unten(t if b.v[idx[a][j]].x > 0 else -t) - rand
        ho, hu = alt[a + 1, j], alt[a, j]
        for i in range(2, 12):
            z = alt[i, j]
            if i > a and z < auf:
                ziel = zo + (z - ho) / (auf - ho) * (auf - zo)
            elif i <= a and z > tiefer:
                ziel = zu - (hu - z) / (hu - tiefer) * (zu - tiefer)
            else:
                continue
            b.v[idx[i][j]].z = z + (ziel - z) * f
        if ax <= w * .97:
            drin.add(j)
            b.forme('mund_auf', idx[a][j], (0, 0, -.026 * (1 - t * t)))
    # Die Felder im Spalt verschwinden im Kopf: Nummern bleiben, wie sie sind
    weg = [b._punkt((x, 0, 1.70), 'Head') for x in (-.001, 0, .001)]
    for j in drin:
        k = (j + 1) % n
        if k in drin:
            for f in range(*s['felder'][a, j]):
                b.f[f] = list(weg)
    s['stand'] = -1


def mund(b, haut, art='grimmig', w=.044, z=1.634, zahn='#e6dcc0', y=-.1105, bogen=None, offen=None, schief=0.0, lippe=None, voll=1.0, luecken=()):
    """grimmig, zahn: zusammengebissen. reden: halb offen. strich: zu. loch: ohne Zähne. bogen: Winkel hoch oder tief. voll: Lippenhöhe.
    luecken: Nummern fehlender Zähne oben, 0 bis 7."""
    g = 'Head'
    lf = lippe or mischen(haut, '#8a3a34', .40)
    ts = [-1, -.84, -.62, -.40, -.18, 0, .18, .40, .62, .84, 1]
    hoch = {'grimmig': .010, 'reden': .022, 'strich': .003}.get(art) if offen is None else offen
    if hoch is None:
        hoch = .010
    c = {'grimmig': -.012, 'reden': .003, 'strich': -.006}.get(art) if bogen is None else bogen
    if c is None:
        c = 0
    zf = lambda t: z + c * t * t + schief * t
    zu = lambda t: zf(t) - hoch * (1 - t * t * .7)
    vorne = [hautpunkt(b, t * w, (zf(t) + zu(t)) / 2, y + .010 * abs(t) ** 2.5).y for t in ts]
    fx = lambda k: Vector((ts[k] * w, vorne[k], 0))
    mundspalt(b, w, zf, zu)
    ab = len(b.v)
    bleibt = b.__dict__.setdefault('bleibt', set())
    n = len(ts)
    def reihe(dy, dz, unten):
        aus = []
        for k, t in enumerate(ts):
            f = 1 - .72 * abs(t) ** 2.2
            aus.append(fx(k) + Vector((0, dy(t, f), (zu(t) if unten else zf(t)) + dz(t, f))))
        return aus
    bogen_ = lambda t: .84 + .26 * glocke_(abs(t), .20, .13)
    # Höhle: Gaumen, Rückwand, Boden
    hinten = [Vector((t * w * .80, vorne[5] + .026, zf(t) + .003)) for t in ts], [Vector((t * w * .80, vorne[5] + .026, zu(t) - .003)) for t in ts]
    innen_o, innen_u = reihe(lambda t, f: .0055, lambda t, f: .0030 * f, False), reihe(lambda t, f: .0055, lambda t, f: -.0030 * f, True)
    lappen(b, [innen_o, hinten[0]], -Z, '#4a1218', g, .8)
    lappen(b, [hinten[0], hinten[1]], (0, -1, 0), '#2e0a0f', g)
    lappen(b, [hinten[1], innen_u], Z, '#5a161c', g, .9)
    zahn_o = zahn_u = range(0)
    if art != 'loch':
        z_ab = len(b.v)
        for unten in (False, True):
            anzahl = 8 if not unten else 6
            for j in range(anzahl):
                if not unten and j in luecken:
                    continue
                t = (j - (anzahl - 1) / 2) / (anzahl / 2) * .70
                b_ = w * .70 * 2 / anzahl
                k = min(range(n), key=lambda i: abs(ts[i] - t))
                p = Vector((t * w, vorne[k] + (.0080 if not unten else .0100) + .003 * t * t, 0))
                eck = abs(j - (anzahl - 1) / 2) > 1 and abs(j - (anzahl - 1) / 2) < 2.1
                h = (.0112 if not unten else .0085) * (1.08 if eck and not unten else .96 if j % 2 else 1.0)
                krumm = (j * 37 % 7 - 3) * .9
                b.t = .94 + .06 * (j % 2)
                if unten:
                    m_ = Vector((p.x, p.y, zu(t) + h * .5 - .0035))
                else:
                    m_ = Vector((p.x, p.y, zf(t) - h * .5 + .0035))
                b.kasten(m_, (b_ * .94, .0050, h), zahn, g, rot=rot('y', krumm, 'z', -t * 22), spitz=(.80, .9) if unten else (1.0, 1.0))
            if not unten:
                zahn_o = range(z_ab, len(b.v))
                z_ab = len(b.v)
        zahn_u = range(z_ab, len(b.v))
        b.t = 1.0
    # Zunge: breiter Rücken mit Rinne
    zu_ab = len(b.v)
    for q_ in (1, -1):
        b.loft([((q_ * w * .17, vorne[5] + .0135, zu(0) + .0010), w * .20, .0035, g, 0), ((q_ * w * .19, vorne[5] + .0200, zu(0) + .0030), w * .24, .0060, g, 0), ((q_ * w * .19, vorne[5] + .0255, zu(0) + .0060), w * .22, .0030, g, 0)], '#b84a50' if q_ > 0 else '#b04448')
    zunge = range(zu_ab, len(b.v))
    # Lippen: Innenkante, Schlusslinie, Wulst, Lippenrand
    for unten in (False, True):
        s = -1 if unten else 1
        if unten:
            r1 = reihe(lambda t, f: -.0030 * f, lambda t, f: 0, True)
            r2 = reihe(lambda t, f: -.0078 * (.6 + .4 * voll) * f, lambda t, f: -.0044 * voll * f, True)
            r3 = reihe(lambda t, f: -.0046 * f, lambda t, f: -.0088 * voll * f, True)
            r4 = reihe(lambda t, f: .0004, lambda t, f: -.0112 * voll * (1 - .80 * t * t), True)
            lappen(b, [innen_u, r1, r2, r3, r4], lambda q: Vector((0, -1, .25)), [mischen(haut, '#8a2a30', .7) if isinstance(haut, str) else lf, lf, lf, lf], g, 1, (.62, 1.14, 1.0, .80))
        else:
            r1 = reihe(lambda t, f: -.0034 * f, lambda t, f: 0, False)
            r2 = reihe(lambda t, f: (-.0066 - .0016 * glocke_(t, 0, .12)) * (.6 + .4 * voll) * f, lambda t, f: .0036 * voll * f, False)
            r3 = reihe(lambda t, f: -.0004, lambda t, f: .0086 * voll * bogen_(t) * (1 - .82 * t * t), False)
            lappen(b, [innen_o, r1, r2, r3], lambda q: Vector((0, -1, -.15)), [mischen(haut, '#8a2a30', .7) if isinstance(haut, str) else lf, lf, lf], g, 1, (.55, .80, .97))
    b.t = 1.0
    bleibt.update(range(ab, len(b.v)))
    mund_formen(b, ab, w, zf, zu, (zahn_o,), (zahn_u, zunge))
    for v in (1, -1):
        # Mundwinkel und Lachfalte
        q = [hautpunkt(b, v * x_, z_) + Vector((0, -.0012, 0)) for x_, z_ in ((w * .96, zf(v) + .001), (w + .0045, zf(v) - .003), (w + .006, zf(v) - .009))]
        strich(b, q, .0050, (v * .3, -1, 0), haut, g, .62)
        q = [hautpunkt(b, v * x_, z_) + Vector((0, -.0012, 0)) for x_, z_ in ((.031, 1.688), (.040, 1.676), (max(.050, w + .010), 1.658), (max(.055, w + .013), 1.638), (max(.053, w + .011), 1.622))]
        strich(b, q, .0062, (v * .3, -1, 0), haut, g, .70)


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


def bartgrund(b, dunkel, lang=1.0, g='Head'):
    """Fläche unter den Büscheln eines Vollbarts"""
    # Unterlage: folgt dem Kiefer, läuft unter der Lippe durch und an den Wangen hoch
    n, reihen = 17, []
    for k in range(5):
        r = []
        for i in range(n):
            w = -1.62 + 3.24 * i / (n - 1)
            rand = 1.622 + .078 * min(1, max(0, (abs(w) - .30) / 1.0)) ** 1.3 + (.004 if i % 2 else -.003)
            z = rand + (1.553 - .012 * lang - rand) * k / 4
            h = hautstrahl(b, math.degrees(w), max(z, 1.572))
            r.append(Vector((h.x, h.y, z)) + Vector((h.x, h.y - .01, 0)).normalized() * (.0025, .006, .006, .001, -.030)[k])
        reihen.append(r)
    lappen(b, reihen, lambda q: Vector((q.x, q.y, -.02)), dunkel, g, 1.0, (.9, 1.0, .9, .7))


def vollbart(b, col, lang=1.0, spitz=False):
    """Dichter Bart in vier Lagen Büscheln um Kinn und Kiefer, Koteletten und Schnurrbart aus einzelnen Büscheln"""
    g = 'Head'
    hell, dunkel = mischen(col, '#ffffff', .12), mischen(col, '#000000', .3)
    far = (col, hell, dunkel, mischen(col, '#ffffff', .05))
    zufall = random.Random(len(b.v))
    bartgrund(b, dunkel, lang)
    for j, (z, n, r, weit) in enumerate(((1.690, 10, .1050, 1.50), (1.668, 13, .1075, 1.42), (1.640, 15, .1085, 1.36), (1.612, 13, .1080, 1.28), (1.590, 11, .100, 1.15), (1.570, 7, .080, .95))):
        for i in range(n):
            w = (i - (n - 1) / 2) / ((n - 1) / 2) * weit + zufall.uniform(-.05, .05)
            if j == 0 and abs(w) < 1.05 or j == 1 and abs(w) < .78 or j == 2 and abs(w) < .40:
                continue
            q = hautstrahl(b, math.degrees(w), max(z, 1.575))
            q = Vector((q.x, q.y, z + zufall.uniform(-.005, .005)))
            if z < 1.575:
                q = Vector((q.x * .8, q.y * .8, q.z))
            l = (.034, .038, .044, .050, .056, .060)[j] * (.45 + .55 * lang) * zufall.uniform(.8, 1.2) * (1.35 if spitz and abs(w) < .4 else 1)
            keil(b, q, (math.sin(w) * .50 + zufall.uniform(-.15, .15), -math.cos(w) * .50, -1), l, .0165 + .0015 * j, .010, far[zufall.randrange(4)], g, (0, .16, -.1))
    for v in (1, -1):
        for i, (x, z, r_, l) in enumerate(((.006, 1.662, (.55, -.25, -.50), .036), (.018, 1.661, (.75, -.10, -.55), .040), (.031, 1.657, (.80, .10, -.60), .042), (.044, 1.650, (.65, .25, -.85), .038), (.012, 1.656, (.55, -.20, -.80), .030), (.030, 1.650, (.60, .05, -.90), .032))):
            p = hautpunkt(b, v * x, z, -.112)
            keil(b, p + Vector((0, -.006, 0)), (v * r_[0], r_[1], r_[2]), l, .0085, .0115, (hell, col, hell, col, dunkel, col)[i], g, (0, 0, -.12))


def kopfmass(b, ab, k):
    fuss = Vector((0, 0, 1.560))
    for i in range(ab, len(b.v)):
        t = b.gew[i].get('Head', 0)
        b.v[i] = b.v[i] + (b.v[i] - fuss) * (k - 1) * t
