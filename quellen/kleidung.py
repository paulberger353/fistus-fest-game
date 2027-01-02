"""Kleidung, die man Leuten abnimmt: Hut, Basecap, Fahrradhelm, Headset, Sonnenbrille, Blumenkette, Pulli, Armbinde, Bändchen,
dazu Partyhütchen und Verband für das Ende.
Maße wie an der stehenden Figur. Armbinde und Bändchen liegen um den Ursprung, der Arm läuft entlang x.
Aufruf: blender -b --python-exit-code 1 -P kleidung.py -- ZIELDATEI"""
import sys, os, math, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import fein
from bau import *
from teile import *

ZIEL = sys.argv[sys.argv.index('--') + 1]


def ring(b, m, r, dick, col, u=X, v=Y, n=16, g=1.0):
    """Reifen um m in der Ebene u, v; g staucht ihn entlang v."""
    m = Vector(m)
    for i in range(n):
        p = [m + u * math.cos(a) * r + v * math.sin(a) * r * g for a in (math.tau * i / n, math.tau * (i + 1) / n)]
        d = (p[1] - p[0]).normalized()
        q = d.orthogonal().normalized()
        b.loft([(p[0], dick, dick, None), (p[1], dick, dick, None)], col, q, d.cross(q), n=5)


def hut():
    b = Bau()
    filz, band, dunkel = '#3a2e44', '#7a2f2d', '#241c2c'
    # Krempe aus Ringen: vorn heruntergezogen, hinten hoch, der Rand umgenäht
    n = 40
    def krempe(rx, ry, z, t):
        r = []
        for i in range(n):
            a = math.tau * i / n
            s, c = math.sin(a), math.cos(a)
            weit = sanft_((rx - .130) / .08)
            r.append(b._punkt((s * rx * (1 + .012 * math.sin(a * 3 + 1) * weit), .002 - c * ry, z + weit * (-.016 * max(0, c) ** 2 + .020 * max(0, -c) ** 2 + .013 * abs(s) ** 3 + .004 * math.sin(a * 5))), None))
        return r, t
    lagen = [krempe(*q) for q in ((.118, .122, 1.836, .6), (.150, .156, 1.833, .55), (.180, .188, 1.831, .55), (.204, .214, 1.831, .6), (.211, .221, 1.835, 1.0), (.211, .221, 1.841, 1.2), (.203, .213, 1.844, 1.1), (.196, .206, 1.840, .95), (.172, .180, 1.843, 1.05), (.150, .156, 1.848, 1.0), (.130, .134, 1.856, .8))]
    for (r0, _), (r1, t) in zip(lagen, lagen[1:]):
        for i in range(n):
            viereck(b, [b_[j % n] for b_, j in ((r0, i + 1), (r0, i), (r1, i), (r1, i + 1))], filz, t * (1.04 if i % 2 else .97), .03)
    naht(b, [b.v[lagen[7][0][i % n]] * .985 + Vector((0, 0, 1.8425 * .015 + .002)) for i in range(n + 1)], Z, '#6a5878', None, .014, .0024)
    # Krone mit Kniff: oben eingedrückt, vorn zwei Dellen
    hs = ((1.842, .131, .134), (1.858, .1305, .1335), (1.880, .1295, .1325), (1.905, .1270, .1300), (1.930, .1245, .1280), (1.955, .1210, .1260), (1.980, .1160, .1220), (2.000, .1080, .1170), (2.013, .0930, .1060), (2.012, .0640, .0900), (1.998, .0300, .0720))
    r_ = []
    for z, rx, ry in hs:
        o = sanft_((z - 1.90) / .08)
        r = []
        for i in range(n):
            a = math.tau * i / n
            s, c = math.sin(a), math.cos(a)
            delle = .020 * o * (glocke_(a, .62, .26) + glocke_(a, math.tau - .62, .26))
            r.append(b._punkt((s * (rx - delle), .010 - c * (ry - delle) + .002 * math.sin(a * 4 + z * 60), z + .003 * math.sin(a * 2 + 1)), None))
        r_.append(r)
    for i in range(len(r_) - 1):
        for j in range(n):
            viereck(b, [r_[i][j], r_[i][(j + 1) % n], r_[i + 1][(j + 1) % n], r_[i + 1][j]], filz, (1.0 if i < 8 else .62) * (1.03 if (i + j) % 2 else .97), .03)
    b.t = .5
    b._flaeche(list(r_[-1]), filz, 'Farbe')
    b.t = 1.0
    # Band mit Webkante und Schleife, Feder mit Kiel und Fahne
    weichform(b, [((0, .009, 1.854), .1330, .1360, None), ((0, .009, 1.858), .1358, .1388, None), ((0, .009, 1.888), .1338, .1370, None), ((0, .009, 1.893), .1300, .1330, None)], band, n=n, stufen=1, eckig=1.0, unten=False, oben=False, toene=(1.0, .9))
    for z, q in ((1.8605, .1362), (1.8855, .1345)):
        naht(b, [(math.sin(math.tau * i / n) * q, .009 - math.cos(math.tau * i / n) * (q + .003), z) for i in range(n + 1)], lambda p: Vector((p.x, p.y, 0)), '#b86a58', None, .012, .0020)
    for s in (1, -1):
        weichform(b, [((.139, -.004 + s * .004, 1.874), .006, .008, None), ((.143, -.004 + s * .018, 1.875), .009, .015, None), ((.141, -.004 + s * .036, 1.874), .007, .018, None), ((.137, -.004 + s * .042, 1.873), .004, .014, None)], '#9a4038', X, Z, n=10, stufen=2, rille=.0015)
    b.kasten((.144, -.004, 1.874), (.014, .012, .024), band)
    kiel = [Vector(q) for q in ((.143, .002, 1.866), (.149, .022, 1.915), (.153, .044, 1.965), (.152, .070, 2.012), (.148, .096, 2.048))]
    glieder(b, kiel, [.0026, .0024, .0020, .0016, .0008], X, '#f0dca0', None, 5)
    for i in range(18):
        t = .16 + .80 * i / 17
        j = min(3, int(t * 4))
        q = kiel[j].lerp(kiel[j + 1], t * 4 - j)
        d = (kiel[j + 1] - kiel[j]).normalized()
        quer = d.cross(X).normalized()
        for s in (1, -1):
            l = .024 * math.sin(math.pi * min(1, .25 + t * .75)) ** .6 + .004
            strich(b, [q, q + quer * s * l * .55 + d * l * .5, q + quer * s * l + d * l * 1.1], .0085, X, ('#d8a04a', '#c08430', '#e8b868')[(i + (s > 0)) % 3], None, spitz=True)
            strich(b, [q, q + quer * s * l * .55 + d * l * .5, q + quer * s * l + d * l * 1.1], .0085, -X, '#c08430', None, spitz=True)
    b.objekt('hut')


def basecap():
    b = Bau()
    hinten, vorn, dunkel = '#6b2a3e', '#a8a29c', '#401826'
    # Sechs Bahnen, vorn hell, dazwischen aufgesetzte Kappnähte
    n = 36
    hs = ((1.798, .1262, .1246, .016), (1.812, .1258, .1240, .016), (1.832, .1248, .1228, .015), (1.854, .1226, .1206, .0145), (1.876, .1180, .1160, .014), (1.896, .1095, .1078, .012), (1.914, .0960, .0950, .011), (1.928, .0760, .0760, .009), (1.938, .0500, .0510, .008), (1.943, .0200, .0210, .008))
    r_ = [[b._punkt((math.sin(math.tau * i / n) * rx * (1 - .012 * abs(math.cos(math.tau * i / n * 3))), y - math.cos(math.tau * i / n) * ry * (1 - .012 * abs(math.cos(math.tau * i / n * 3))) - (.008 if math.cos(math.tau * i / n) > .5 and z > 1.83 and z < 1.92 else 0), z), None) for i in range(n)] for z, rx, ry, y in hs]
    for i in range(len(r_) - 1):
        for j in range(n):
            hell = j < 6 or j >= 30
            viereck(b, [r_[i][j], r_[i][(j + 1) % n], r_[i + 1][(j + 1) % n], r_[i + 1][j]], vorn if hell else hinten, (.95 if i == 0 else 1.0) * (1.03 if (i + j) % 2 else .97), .03)
    b._flaeche(list(r_[-1]), hinten, 'Farbe')
    b.t = .35
    b._flaeche(list(reversed(r_[0])), hinten, 'Farbe')
    b.t = 1.0
    aus = lambda p: Vector((p.x, p.y, (p.z - 1.80) * .8))
    for w in range(6):
        j = 6 * w
        linie = [b.v[r_[i][j]] + aus(b.v[r_[i][j]]).normalized() * .0012 for i in range(1, 10)]
        strich(b, linie, .0060, aus(linie[4]), dunkel if w not in (0, 1, 5) else '#7c766e', None, spitz=False)
        # Luftloch mit gestickter Einfassung
        m = (b.v[r_[6][(j + 3) % n]] + b.v[r_[5][(j + 3) % n]]) / 2
        d = aus(m).normalized()
        R = d.to_track_quat('Z', 'Y').to_matrix()
        for q, c in ((.0075, dunkel), (.0036, '#0e0a0a')):
            b.plaettchen([m + d * (.0014 if q > .005 else .0024) + R @ Vector((math.cos(math.tau * k / 8) * q, math.sin(math.tau * k / 8) * q, 0)) for k in range(8)], d, c)
    # Schweißband, Knopf oben
    weichform(b, [((0, .016, 1.796), .1262, .1246, None), ((0, .016, 1.799), .1285, .1268, None), ((0, .016, 1.812), .1280, .1262, None), ((0, .016, 1.815), .1255, .1240, None)], dunkel, n=n, stufen=1, eckig=1.0, unten=False, oben=False)
    b.kugel((0, .008, 1.946), .010, vorn, None, 9, 5, skal=(1, 1, .7))
    # Schirm: gewölbt, mit Kante und vier Steppreihen
    m_ = 15
    def schirm(t, k, dz):
        r = []
        for i in range(m_):
            u = -1 + 2 * i / (m_ - 1)
            x = u * (.104 - .006 * t)
            y0 = .016 - math.sqrt(max(0, 1 - (x / .1262) ** 2)) * .1246
            lang = .108 * (1 - abs(u) ** 2.6) + .006
            r.append(Vector((x * (1 - .05 * t), y0 + .004 - lang * t, 1.808 - .010 * t - .030 * u * u * (.35 + .65 * t) - .012 * t * t + dz)))
        return r
    oben_ = [schirm(t, 0, .005) for t in (0, .22, .45, .68, .90, 1.0)]
    unten_ = [schirm(t, 0, -.002) for t in (0, .22, .45, .68, .90, 1.0)]
    lappen(b, oben_, Z, '#26263a', None, 1.0, (1.0, 1.06, 1.0, 1.06, 1.15))
    lappen(b, unten_, -Z, '#1a1a28', None, .8)
    lappen(b, [oben_[-1], unten_[-1]], (0, -1, 0), '#3a3a52', None, 1.1)
    for t in (.28, .48, .68, .88):
        naht(b, [q + Z * .0008 for q in schirm(t, 0, .0055)], Z, '#6a6a88', None, .011, .0020)
    # Kronkorken vorn aufgenäht: gezackter Rand
    m, R = Vector((0, -.1175, 1.862)), rot('x', 78)
    rand = [m + R @ Vector((math.cos(math.tau * i / 28) * (.0255 if i % 2 else .0228), math.sin(math.tau * i / 28) * (.0255 if i % 2 else .0228), 0)) for i in range(28)]
    b.klasse = fein.METALL
    flach = [m + R @ Vector((math.cos(math.tau * i / 28) * .0185, math.sin(math.tau * i / 28) * .0185, .0075)) for i in range(28)]
    lappen(b, [rand + rand[:1], flach + flach[:1]], lambda p: (p - m) + R @ Z * .02, '#f0c24a', None, 1.0)
    b.plaettchen(flach, R @ Z, '#e0a838')
    b.klasse = None
    strich(b, [m + R @ Vector((x, y, .0082)) for x, y in ((-.009, -.006), (0, .009), (.009, -.006))], .004, R @ Z, '#a8322e', None, spitz=False)
    b.objekt('basecap')


def fahrradhelm():
    b = Bau()
    c, dunkel, hell = '#3f7d5a', '#141c18', '#5a9a72'
    # Schale: Längsrippen, dazwischen Luftschlitze, die nach innen fallen
    n = 40
    hs = ((1.818, .1340, .1500, .012), (1.832, .1385, .1560, .012), (1.848, .1385, .1560, .013), (1.866, .1355, .1530, .015), (1.884, .1300, .1470, .017), (1.902, .1215, .1390, .019), (1.918, .1110, .1290, .020), (1.932, .0970, .1150, .021), (1.944, .0780, .0960, .022), (1.953, .0540, .0700, .023), (1.957, .0220, .0300, .024))
    def ort(i, j, tief=0.0):
        z, rx, ry, y = hs[i]
        a = math.tau * j / n
        k_ = 1 - tief
        return Vector((math.sin(a) * rx * k_, y - math.cos(a) * ry * k_, z - .010 * math.cos(a) * (1 - (z - 1.818) / .14) - tief * .06))
    schlitz = lambda i, j: 2 <= i <= 7 and i != 5 and j % 5 in (1, 2, 3) and not (i >= 6 and j % 5 == 1)
    r_ = [[b._punkt(ort(i, j), None) for j in range(n)] for i in range(len(hs))]
    for i in range(len(hs) - 1):
        for j in range(n):
            q = [r_[i][j], r_[i][(j + 1) % n], r_[i + 1][(j + 1) % n], r_[i + 1][j]]
            if schlitz(i, j):
                w = [ort(i, j, .10), ort(i, j + 1, .10), ort(i + 1, j + 1, .10), ort(i + 1, j, .10)]
                m = sum(w, Vector()) / 4
                aus = Vector((m.x, m.y, m.z - 1.80))
                b.plaettchen(w, aus, dunkel)
                for x, (p, o) in enumerate((((i, j), (i, j + 1)), ((i, j + 1), (i + 1, j + 1)), ((i + 1, j + 1), (i + 1, j)), ((i + 1, j), (i, j)))):
                    nach = (i - 1, j), (i, j + 1), (i + 1, j), (i, j - 1)
                    if not schlitz(*nach[x]):
                        kante = [ort(*p), ort(*o), ort(*o, .10), ort(*p, .10)]
                        b.t = .55
                        b.plaettchen(kante, m - sum(kante, Vector()) / 4, c)
                        b.t = 1.0
            else:
                viereck(b, q, hell if j % 5 == 0 and i > 1 else c, 1.03 if (i + j) % 2 else .97, .03)
    b._flaeche(list(r_[-1]), c, 'Farbe')
    b.t = .3
    b._flaeche(list(reversed(r_[0])), dunkel, 'Farbe')
    b.t = 1.0
    weichform(b, [((0, .012, 1.808), .1330, .1490, None), ((0, .012, 1.812), .1375, .1540, None), ((0, .012, 1.824), .1380, .1550, None), ((0, .012, 1.828), .1350, .1520, None)], '#1c2a22', n=n, stufen=1, eckig=1.0, unten=False, oben=False)
    for v in (1, -1):
        glieder(b, [(v * .130, -.028, 1.818), (v * .124, -.036, 1.760), (v * .116, -.044, 1.690), (v * .098, -.054, 1.630), (v * .070, -.064, 1.585), (v * .030, -.068, 1.573), (0, -.069, 1.572)], [(.0065, .0022)] * 7, Y, '#1a1a22', None, 6)
        glieder(b, [(v * .128, .050, 1.822), (v * .121, .020, 1.750), (v * .115, -.040, 1.690)], [(.0060, .0022)] * 3, Y, '#1a1a22', None, 6)
    b.kasten((.112, -.043, 1.688), (.020, .022, .020), '#1a1a22', rot=rot('z', 20), ch=.3)
    b.kasten((-.112, -.043, 1.688), (.020, .022, .020), '#1a1a22', rot=rot('z', -20), ch=.3)
    b.kasten((.022, -.074, 1.573), (.034, .012, .021), '#e07a2a', ch=.3)
    b.kasten((.046, -.071, 1.576), (.014, .010, .014), '#1a1a22', ch=.3)
    # Rückstrahler hinten
    b.kasten((0, .166, 1.840), (.036, .008, .022), '#d0402e', rot=rot('x', -8), ch=.3)
    b.objekt('fahrradhelm')


def headset():
    b = Bau()
    c, n = '#1a1a22', 20
    bogen = [Vector((math.cos(math.pi * i / n) * .138, .014, 1.768 + math.sin(math.pi * i / n) * .176)) for i in range(n + 1)]
    glieder(b, bogen, [(.013, .0055)] * (n + 1), Y, c, None, 8)
    glieder(b, [q + Z * .001 for q in bogen[5:16]], [(.017, .0080)] * 11, Y, '#33333e', None, 8)  # Kopfpolster
    for v in (1, -1):
        b.kasten((v * .142, .014, 1.782), (.010, .022, .046), '#4a4a56', rot=rot('y', v * 4), ch=.3)
        weichform(b, [((v * .106, .012, 1.728), .034, .030, None), ((v * .110, .012, 1.728), .043, .039, None), ((v * .120, .012, 1.728), .044, .040, None), ((v * .125, .012, 1.728), .037, .033, None)], '#3a3a44', Z, Y, n=18, stufen=2, rille=.0010)
        weichform(b, [((v * .122, .012, 1.728), .038, .034, None), ((v * .128, .012, 1.728), .041, .037, None), ((v * .142, .012, 1.728), .040, .036, None), ((v * .152, .012, 1.728), .031, .028, None), ((v * .154, .012, 1.728), .022, .020, None)], c, Z, Y, n=18, stufen=2)
        b.loft([((v * .153, .012, 1.728), .018, .016, None), ((v * .1565, .012, 1.728), .016, .014, None)], '#d0402e', Z, Y, n=14)
    arm = [Vector(q) for q in ((.150, .000, 1.712), (.149, -.030, 1.692), (.140, -.064, 1.670), (.124, -.098, 1.650), (.100, -.126, 1.632), (.074, -.142, 1.622), (.054, -.149, 1.617))]
    glieder(b, arm, [.0042] * 7, Z, c, None, 6)
    b.kugel((.150, .004, 1.714), .011, '#4a4a56', None, 8, 6)
    b.kugel(arm[-1], .0145, '#3a3a44', None, 10, 7, skal=(1.15, .95, .95))
    b.objekt('headset')


def sonnenbrille():
    b = Bau()
    rahmen, glas = '#1a1a22', '#3a2a55'
    for v in (1, -1):
        um = [(.012, 1.768), (.024, 1.778), (.052, 1.7805), (.082, 1.777), (.0955, 1.769), (.094, 1.752), (.086, 1.734), (.070, 1.7245), (.046, 1.7225), (.026, 1.728), (.015, 1.742)]
        ort = lambda x, z, vor=0.0: Vector((v * x, -.1515 + .018 * max(0, (x - .01) / .085) ** 2 - vor, z))
        q = [ort(x, z) for x, z in um]
        glieder(b, q + q[:2], [(.0058, .0052)] * (len(q) + 2), Y, rahmen, None, 7, kappen=(False, False))
        b.klasse = fein.GLAS
        mitte_ = ort(.054, 1.752, .0045)
        for i in range(len(q)):
            l = (i + 1) % len(q)
            b.t = 1.35 if (q[i].z + q[l].z) / 2 < 1.75 else .85
            for nach in (-Y, Y):
                b.plaettchen([q[i], q[l], mitte_], nach, glas)
        b.t = 1.0
        b.klasse = None
        for x, br in ((.036, .0070), (.049, .0030)):
            strich(b, [ort(x, 1.738, .0058), ort(x + .016, 1.768, .0058)], br, -Y, '#8a70b8', None, spitz=False)
        b.kasten(ort(.090, 1.767, .0045), (.010, .003, .006), '#d8d0c0', rot=rot('z', v * 18))
        glieder(b, [(v * .094, -.132, 1.766), (v * .106, -.100, 1.765), (v * .113, -.040, 1.762), (v * .117, .008, 1.760), (v * .119, .030, 1.746), (v * .119, .042, 1.728)], [(.0055, .0036), (.0055, .0034), (.0050, .0032), (.0050, .0032), (.0052, .0034), (.0040, .0030)], Z, rahmen, None, 6)
    glieder(b, [(-.016, -.1515, 1.764), (0, -.1555, 1.769), (.016, -.1515, 1.764)], [(.0060, .0050)] * 3, Y, rahmen, None, 7)
    b.objekt('sonnenbrille')


def blumenkette():
    b = Bau()
    random.seed(3)
    n = 15
    for i in range(n):
        w = math.tau * i / n
        vorn = (1 - math.cos(w)) / 2  # vorn hängt sie tiefer
        m = Vector((math.sin(w) * .158, .006 + math.cos(w) * .138 - vorn * .040, 1.535 - vorn * .150))
        nach = (Vector((m.x, m.y, 0)).normalized() + Vector((0, 0, .75))).normalized()
        R = nach.to_track_quat('Z', 'Y').to_matrix() @ rot('z', random.uniform(0, 72))
        c = ('#d8457a', '#f0b030', '#f2efe8')[i % 3]
        for k in range(5):
            a = math.tau * k / 5
            q = lambda l, s, h: m + R @ (rot('z', math.degrees(a)) @ Vector((l, s, h)))
            blatt = [q(.004, -.004, .003), q(.018, -.012, .008), q(.031, -.010, .012), q(.036, 0, .010), q(.031, .010, .012), q(.018, .012, .008), q(.004, .004, .003)]
            mitte_ = q(.020, 0, .0045)
            for z_ in range(6):
                b.t = 1.10 if z_ < 3 else .90
                b.plaettchen([blatt[z_], blatt[z_ + 1], mitte_], R @ Z, c)
                b.plaettchen([blatt[z_], blatt[z_ + 1], mitte_ - R @ Z * .003], R @ -Z, c)
            b.t = 1.0
        b.kugel(m + R @ Vector((0, 0, .008)), .0085, '#f0b030' if i % 3 != 1 else '#8a3a20', None, 7, 5)
        for z_ in range(5):
            a = math.tau * (z_ + .5) / 5
            b.zacke(m + R @ Vector((math.cos(a) * .004, math.sin(a) * .004, .012)), R @ Vector((math.cos(a) * .5, math.sin(a) * .5, 1)), .0012, .010, '#fff2c0', None, 3)
        if i % 2:
            for w_ in (20, 95):
                Q = R @ rot('z', w_)
                for s_ in (1, -1):
                    b.t = 1.1 if s_ > 0 else .85
                    for nach in (1, -1):
                        b.plaettchen([m + Q @ Vector(q) for q in ((.014, 0, -.004), (.030, .010 * s_, -.003), (.052, 0, -.008))], Q @ Z * nach, '#4f8a4a')
                b.t = 1.0
    b.objekt('blumenkette')


def pulli():
    """Über die Schultern gelegt, die Ärmel vorn verknotet."""
    b = Bau()
    c, dunkel = '#f0ead8', '#cfc6ae'
    # Rücken: hängt in Falten herunter, unten das Rippbündchen
    n = 21
    vorn, hinten = [], []
    for z, breit, y, dick in ((1.236, .150, .150, .016), (1.262, .160, .158, .024), (1.300, .172, .163, .030), (1.340, .185, .164, .034), (1.385, .194, .158, .037), (1.430, .199, .146, .040), (1.470, .194, .126, .043), (1.505, .176, .102, .046), (1.530, .142, .080, .042), (1.545, .104, .066, .028)):
        a, h = [], []
        for i in range(n):
            u = -1 + 2 * i / (n - 1)
            falte = .0065 * math.sin(u * 13 + z * 9) * (1 - abs(u) ** 4) + .004 * math.sin(u * 5 + 2)
            a.append(Vector((u * breit, y - .070 * u * u * (breit / .19) + dick * (1 - u ** 4) ** .5 * .5 + falte, z - .012 * u * u)))
            h.append(Vector((u * breit, y - .070 * u * u * (breit / .19) - dick * (1 - u ** 4) ** .5 * .5, z - .012 * u * u)))
        hinten.append(a)
        vorn.append(h)
    lappen(b, hinten, lambda q: Vector((q.x * .4, 1, .25)), c, None, 1.0, (.98, 1.03, .96, 1.02, .98, 1.03, 1.0, 1.05, 1.08))
    lappen(b, vorn, (0, -1, 0), c, None, .8)
    lappen(b, [vorn[-1], hinten[-1]], Z, dunkel, None, 1.0)
    lappen(b, [vorn[0], hinten[0]], -Z, dunkel, None, .6)
    for i in range(n * 2 - 1):  # Rippen am Bund
        u = -1 + 2 * (i + .5) / (n * 2 - 1)
        y = .150 - .055 * u * u + .011 + .004 * math.sin(u * 13 + 11)
        b.kasten((u * .152, y, 1.226 - .012 * u * u), (.0056, .012, .036), dunkel if i % 2 else '#dcd4be', rot=rot('z', u * 34))
    for v in (1, -1):
        # Ärmel liegen auf den Schultern und laufen vorn zum Knoten
        weichform(b, [((v * .146, .088, 1.502), .040, .036, None), ((v * .166, .030, 1.500), .042, .036, None), ((v * .160, -.040, 1.476), .040, .034, None), ((v * .126, -.098, 1.436), .037, .032, None), ((v * .076, -.134, 1.394), .034, .029, None), ((v * .026, -.152, 1.362), .029, .025, None)], c, Vector((v * .5, -.2, .85)).normalized(), Vector((v * .7, .6, -.2)).normalized(), n=14, stufen=3, rille=.0022, rau=.004, nr=v + 2)
        d = Vector((v * .35, -.15, -1)).normalized()
        R = d.to_track_quat('Z', 'Y').to_matrix()
        p = Vector((v * .020, -.160, 1.345))
        weichform(b, [(p, .024, .019, None), (p + d * .030, .032, .023, None), (p + d * .070, .035, .026, None), (p + d * .110, .036, .026, None), (p + d * .136, .033, .025, None)], c, R @ X, R @ Y, n=14, stufen=2, rille=.0020, rau=.004, nr=v + 5)
        buendchen(b, p + d * .146, R @ X, R @ Y, d, .0335, .0250, .036, dunkel, None, 18, True, .004)
    weichform(b, [((-.034, -.166, 1.350), .026, .020, None), ((-.020, -.174, 1.354), .034, .027, None), ((.004, -.178, 1.352), .035, .029, None), ((.024, -.174, 1.348), .033, .026, None), ((.036, -.166, 1.346), .025, .019, None)], dunkel, Z, Y, n=14, stufen=2, rille=.0026, rau=.004)
    b.objekt('pulli')


def armbinde():
    b = Bau()
    n = 24
    # Stoff mit Falten, Kanten umgeschlagen
    form = lambda x, a, r: Vector((x + .0012 * math.sin(a * 3), math.cos(a) * r * (1 + .012 * math.sin(a * 5 + x * 70)), math.sin(a) * r * (1 + .012 * math.sin(a * 5 + x * 70))))
    xs = (-.048, -.0475, -.038, -.036, -.018, 0, .018, .036, .038, .0475, .048)
    rs = (.066, .0715, .0720, .0700, .0702, .0706, .0702, .0700, .0720, .0715, .066)
    r_ = [[b._punkt(form(x, math.tau * i / n, r), None) for i in range(n)] for x, r in zip(xs, rs)]
    for i in range(len(xs) - 1):
        for j in range(n):
            viereck(b, [r_[i][j], r_[i][(j + 1) % n], r_[i + 1][(j + 1) % n], r_[i + 1][j]], '#17171d' if i in (1, 8) else '#e0b030', 1.03 if (i + j) % 2 else .97, .03)
    b.t = .4
    b._flaeche(list(reversed(r_[0])), '#a87c1c', 'Farbe')
    b._flaeche(list(r_[-1]), '#a87c1c', 'Farbe')
    b.t = 1.0
    for x in (-.0425, .0425):
        naht(b, [form(x, math.tau * i / n, .0732) for i in range(n + 1)], lambda q: Vector((0, q.y, q.z)), '#e0b030', None, .011, .0020)
    # ORDNER, zweimal rundherum, aus Balken auf fünf mal drei Feldern
    BUCHSTABEN = {'O': ('111', '101', '101', '101', '111'), 'R': ('110', '101', '110', '101', '101'), 'D': ('110', '101', '101', '101', '110'), 'N': ('101', '111', '111', '111', '101'), 'E': ('111', '100', '110', '100', '111')}
    for halb in (0, 1):
        for i, z in enumerate('ORDNER'):
            for zeile, muster in enumerate(BUCHSTABEN[z]):
                for sp, an in enumerate(muster):
                    if an == '1':
                        a = math.pi / 2 + math.pi * halb + ((i - 2.5) * 4 + (sp - 1)) * .118
                        x = (2 - zeile) * .0098
                        p = lambda da, dx: form(x + dx, a + da, .0722)
                        b.plaettchen([p(-.062, -.0051), p(.062, -.0051), p(.062, .0051), p(-.062, .0051)], (0, math.cos(a), math.sin(a)), '#17171d')
    b.objekt('armbinde')


def baendchen():
    b = Bau()
    for i, c in enumerate(('#ff5fb0', '#2fb8b0', '#f0c24a')):
        x = (i - 1) * .024
        n = 22
        # Gewebtes Band mit hellem Fadenmuster
        r_ = [[b._punkt((x + dx + .0015 * math.sin(math.tau * j / n * 2 + i), math.cos(math.tau * j / n) * r, math.sin(math.tau * j / n) * r), None) for j in range(n)] for dx, r in ((-.0090, .0470), (-.0088, .0490), (-.0030, .0496), (.0030, .0496), (.0088, .0490), (.0090, .0470))]
        for a in range(5):
            for j in range(n):
                hell = a == 2 and j % 2 or a in (1, 3) and j % 4 == a
                viereck(b, [r_[a][j], r_[a][(j + 1) % n], r_[a + 1][(j + 1) % n], r_[a + 1][j]], '#f2efe8' if hell else c, 1.0 if a in (1, 2, 3) else .8, .03)
        b.t = .5
        b._flaeche(list(reversed(r_[0])), c, 'Farbe')
        b._flaeche(list(r_[-1]), c, 'Farbe')
        b.t = 1.0
        # Plastikverschluss und ausgefranstes Ende
        y = .006 * (i - 1)
        weichform(b, [((x - .008, y, .0525), .010, .0050, None), ((x - .006, y, .0530), .0115, .0062, None), ((x + .006, y, .0530), .0115, .0062, None), ((x + .008, y, .0525), .010, .0050, None)], '#f2efe8', Y, Z, n=10, stufen=1)
        for s in (1, -1):
            strich(b, [(x + s * .003, y + .010, .0520), (x + s * .004, y + .022, .0535), (x + s * .006, y + .034, .0490)], .0055, Z, c, None, spitz=False)
            strich(b, [(x + s * .003, y + .010, .0518), (x + s * .004, y + .022, .0533), (x + s * .006, y + .034, .0488)], .0055, -Z, c, None, .7, False)
    b.objekt('baendchen')


def partyhut():
    """Pappkegel mit Gummiband, sitzt schief über der Stirn."""
    b = Bau()
    rosa, gelb = '#ff3fae', '#fdce64'
    fuss, spitze = Vector((.012, -.018, 1.868)), Vector((.052, -.040, 2.108))
    achse = (spitze - fuss).normalized()
    u = achse.orthogonal().normalized()
    v = achse.cross(u)
    b.loft([(fuss, .088, .088, None), (fuss + achse * .004, .090, .090, None), *((fuss.lerp(spitze, i / 6), .090 * (1 - i / 6) + .007 * i / 6, .090 * (1 - i / 6) + .007 * i / 6, None) for i in range(1, 7))], rosa, u, v, n=24)
    b.loft([(fuss - achse * .002, .093, .093, None), (fuss + achse * .012, .091, .091, None)], gelb, u, v, n=24)
    for i in range(24):  # gezackte Borte
        w = math.tau * (i + .5) / 24
        q = u * math.cos(w) + v * math.sin(w)
        b.plaettchen([fuss + q * .0925 + achse * .010 + achse.cross(q) * .011, fuss + q * .0925 + achse * .010 - achse.cross(q) * .011, fuss + q * .0865 + achse * .028], q, gelb)
    for i in range(16):
        z = .14 + .66 * (i % 4) / 3
        w = math.tau * (i * .25 + (i // 4) * .07 + (i % 4) * .13)
        weg = u * math.cos(w) + v * math.sin(w)
        m = fuss.lerp(spitze, z) + weg * (.0895 * (1 - z) + .007 * z)
        b.kugel(m, .0105 * (1.15 - .5 * z), gelb, None, 8, 6)
    # Puschel an der Spitze
    for i in range(27):
        w = math.tau * i * .382
        d = (u * math.cos(w) + v * math.sin(w)) * (.35 + .65 * ((i * 7) % 9) / 9) + achse * (-.5 + 1.5 * i / 26)
        q = [spitze, spitze + d.normalized() * .016, spitze + d.normalized() * .031 - Z * .006]
        glieder(b, q, [.0022, .0030, .0016], d.orthogonal(), (gelb, '#f2efe8', '#2fb8b0')[i % 3], None, 4)
    # Gummi unter dem Kinn
    for s in (-1, 1):
        b.loft([((s * .086, -.012, 1.868), .0022, .0022, None), ((s * .094, -.018, 1.760), .0022, .0022, None), ((s * .052, -.060, 1.655), .0022, .0022, None), ((0, -.070, 1.640), .0022, .0022, None)], '#e8e0d0', n=4)
    b.objekt('partyhut')


def verband():
    """Mull um die Stirn, schief gewickelt, mit Blutfleck und losem Ende."""
    b = Bau()
    mull, dunkel, blut = '#efe6da', '#d3c7b6', '#a3191e'
    for i, (h, k, g) in enumerate(((1.772, 5, 1.0), (1.792, -4, 1.012), (1.812, 7, 1.004))):
        R = rot('y', k, 'x', -4 + 3 * i)
        u, v = R @ X, R @ Y
        n = R @ Z
        m = Vector((0, .010, h))
        b.loft([(m - n * .017, .1235 * g, .1255 * g, None, .3), (m - n * .013, .1275 * g, .1295 * g, None, .3), (m + n * .013, .1270 * g, .1290 * g, None, .3), (m + n * .017, .1230 * g, .1250 * g, None, .3)], mull if i != 1 else '#e6dccd', u, v, n=32)
        b.loft([(m - n * .0182, .1272 * g, .1292 * g, None, .3), (m - n * .0165, .1276 * g, .1296 * g, None, .3)], dunkel, u, v, n=32)
    # Quer über den Kopf, damit es hält
    b.loft([((-.122, .012, 1.800), .004, .018, None), ((-.100, .012, 1.878), .004, .018, None), ((-.050, .012, 1.928), .018, .018, None), ((.010, .012, 1.940), .018, .018, None), ((.070, .012, 1.914), .010, .018, None), ((.110, .012, 1.860), .004, .018, None), ((.124, .012, 1.800), .004, .018, None)], mull, n=6)
    # Fleck über der rechten Augenbraue, drei Tropfen drumherum
    for x, z, r in ((-.050, 1.800, .024), (-.030, 1.812, .013), (-.066, 1.782, .011), (-.046, 1.770, .008)):
        y = -math.sqrt(max(.1305 ** 2 - x * x, 0)) + .009
        b.kugel((x, y, z), r, blut, None, 8, 5, skal=(1, .22, 1))
    b.kasten((.128, .060, 1.752), (.004, .026, .075), mull, rot=rot('x', 14, 'y', -12))
    b.objekt('verband')


if __name__ == '__main__':
    leeren()
    for teil in (hut, basecap, fahrradhelm, headset, sonnenbrille, blumenkette, pulli, armbinde, baendchen, partyhut, verband):
        teil()
    exportieren(ZIEL)
    print('KLEIDUNG', len(bpy.data.objects))
