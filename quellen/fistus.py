"""Fistus: Körper im zerknitterten Hemd und die Köpfe je Stufe (Pflichtenheft, Kapitel 21).

Hemd, Hose und Krawatte behalten genau ihre Farben, daran erkennt sie das Spiel. Falten und Schatten
stehen nur in der Helligkeit (fein.py).
"""
from figuren import *
from teile import *
import fein

HEMD, HOSE_, TUCH, HAAR = '#ddd6cb', '#2e2c36', '#c2141c', '#4a2f20'
HAUT_ = '#dba583'
MASS = dict(wer='m', bau='normal', haut=HAUT_, haar=HAAR, nr=2, hemd=HEMD, hose=HOSE_, sx=1)

# Der Saum in der Hose hängt später heraus, dort darf kein Schatten liegen
FEIN = dict(weite=.12, kraft=.72, streuung=.045, frei=lambda m, c: m.z < .935 and fein.gleich(c, farbe(HEMD)))


def dreieckig(x):
    """Zickzack von -1 bis 1"""
    x = x % 1.0
    return 4 * abs(x - .5) - 1


# ---------- Körper ----------
def hemd(b):
    n = 18
    wi = [(i + .5) * 360 / n - 180 for i in range(n)]
    zs = (.865, .895, .922, .936, .985, 1.03, 1.075, 1.12, 1.17, 1.215, 1.26, 1.305, 1.35, 1.40, 1.45, 1.505)

    def ab(z, w):
        if z < .93:
            # Steckt in der Hose, zwei Zipfel vorn, einer hinten
            return -.010 if z > .9 else -.006
        # Bausch über dem Gürtel, Keile von der Achsel zum Bauch, Querfalten am Bauch
        s = abs(w)
        bausch = .020 * math.exp(-((z - .985) / .045) ** 2)
        keil_ = 0
        for w0, w1, staerke in ((78, 22, .021), (98, 50, .018), (104, 150, .018), (84, 168, .016)):
            t = max(0, min(1, (1.40 - z) / .42))
            mitte = w0 + (w1 - w0) * t
            keil_ += staerke * math.exp(-((s - mitte) / 8.5) ** 2) * math.sin(math.pi * min(1, t * 1.15 + .12))
        quer = .0085 * dreieckig(z * 9 + w * .012) * max(0, 1 - abs(z - 1.10) / .16)
        return bausch + keil_ + quer
    reihen = [[b.auf(z, w, ab(z, w)) for w in wi] for z in zs]
    # Zipfel: vorn links und rechts der Leiste und hinten tiefer
    for i, w in enumerate(wi):
        tief = .030 * math.exp(-((abs(w) - 26) / 20) ** 2) + .035 * math.exp(-((180 - abs(w)) / 45) ** 2) - .018 * math.exp(-((abs(w) - 90) / 22) ** 2)
        reihen[0][i].z -= tief
    idx = [[b._punkt(p, rumpfgewicht(max(z, .93))) for p in r] for r, z in zip(reihen, zs)]
    for i in range(len(idx) - 1):
        for j in range(n):
            k = (j + 1) % n
            w = (wi[j] + wi[k]) / 2 if k else 180
            z = (zs[i] + zs[i + 1]) / 2
            if z > 1.35 and abs(w) < 11 or z > 1.45 and abs(w) < 29:
                continue  # offener Kragen, dahinter liegt Haut
            # Talseiten der Falten dunkler
            h = ab(z, wi[j]) - ab(z, wi[k])
            b.t = 1.0 - min(.24, abs(h) * 16) * (1 if h * (1 if w > 0 else -1) > 0 else -.45)
            q = [idx[i][j], idx[i][k], idx[i + 1][k], idx[i + 1][j]]
            # Vierecke wechselnd geteilt, das gibt Facetten
            if .94 < z < 1.42:
                if (i + j) % 2:
                    t0 = b.t
                    b._flaeche([q[0], q[1], q[2]], HEMD, 'Farbe')
                    b.t = t0 * .955
                    b._flaeche([q[0], q[2], q[3]], HEMD, 'Farbe')
                else:
                    t0 = b.t
                    b._flaeche([q[0], q[1], q[3]], HEMD, 'Farbe')
                    b.t = t0 * 1.03
                    b._flaeche([q[1], q[2], q[3]], HEMD, 'Farbe')
            else:
                b._flaeche(q, HEMD, 'Farbe')
    b.t = 1.0
    b._flaeche(list(idx[-1]), HEMD, 'Farbe')
    # Brust im Ausschnitt mit Schlüsselbeinen und ein paar Haaren
    b.latz([(1.30, 4), (1.36, 14), (1.42, 20), (1.49, 26)], -.010, .006, farbe(HAUT_))
    for v in (1, -1):
        strich(b, [b.auf(1.448, v * 8, .001), b.auf(1.456, v * 18, .002)], .012, (0, -1, .6), HAUT_, 'UpperChest', 1.12)
        strich(b, [b.auf(1.436, v * 9, .001), b.auf(1.444, v * 17, .002)], .008, (0, -1, .6), HAUT_, 'UpperChest', .72)
    random.seed(8)
    for i in range(9):
        z, w = random.uniform(1.375, 1.425), random.uniform(-13, 13)
        p = b.auf(z, w, -.002)
        strich(b, [p, p + Vector((random.uniform(-.008, .008), -.004, -.016))], .0035, (0, -1, 0), HAAR, 'UpperChest')
    # Knopfleiste: eigener Streifen, unten offen, mit Naht und fünf Knöpfen, einer fehlt
    leiste = [(z, -2 + 1.5 * dreieckig(z * 5), ab(z, 0) + .0035) for z in (.945, .985, 1.03, 1.075, 1.12, 1.17, 1.215, 1.26, 1.305, 1.35)]
    b.band(leiste, .040, .0045, farbe(HEMD))
    for z, w, a in leiste[1:]:
        if z in (.985, 1.075, 1.17, 1.26, 1.35):
            if z != 1.17:
                b.punkt(z, w, .0085, farbe('#8d8478'), 6, a + .007)
            strich(b, [b.auf(z - .003, w - 1.5, a + .0055), b.auf(z + .003, w + 6, a + .0055)], .0035, (0, -1, 0), '#8d8478', rumpfgewicht(z), .6)
    for d in (-5.2, 5.2):
        strich(b, [b.auf(z, w + d, a + .0052) for z, w, a in leiste], .0028, (0, -1, 0), HEMD, lambda p: rumpfgewicht(p.z), .74, False)
    # Aufgesetzte Brusttasche, links von ihm, mit Naht und einem Kuli darin
    for dz, hoch, t, d in ((0, .074, .97, .004), (.030, .016, .86, .007)):
        b.t = t
        b.platte(1.318 + dz, 33, (.070, hoch, .007), farbe(HEMD), 3, ab(1.318, 33) * .6 + d, (1, 1))
    b.t = 1.0
    b.platte(1.288, 33, (.040, .018, .006), farbe(HEMD), 45, ab(1.318, 33) * .6 + .003)
    b.kasten(b.auf(1.362, 38, .014), (.008, .008, .040), '#2f5f9a', 'UpperChest', rot=rot('y', 6))
    b.kasten(b.auf(1.350, 38, .020), (.004, .004, .026), '#c9ced6', 'UpperChest', rot=rot('y', 6))
    # Kragen: hochstehender Steg, zwei lange Ecken, die rechte steht hoch
    steg = []
    for z, r, y in ((1.482, .082, .006), (1.520, .080, .010), (1.548, .072, .014)):
        steg.append([b._punkt(Vector((math.sin(math.radians(w)) * r, y - math.cos(math.radians(w)) * r * .96, z + .012 * (abs(w) / 180 - .3))), 'UpperChest') for w in (34, 62, 90, 125, 160, 200, 235, 270, 298, 326)])
    for i in range(2):
        for j in range(9):
            for innen in (0, 1):
                q = [b.v[k] * 1.0 for k in (steg[i][j], steg[i][j + 1], steg[i + 1][j + 1], steg[i + 1][j])]
                m = sum(q, Vector()) / 4
                nach = Vector((m.x, m.y - .01, 0)) * (-1 if innen else 1)
                b.t = .70 if innen else (.95 if j % 2 else 1.03)
                b.plaettchen([p - Vector((m.x, m.y - .01, 0)).normalized() * .003 * innen for p in q], nach, HEMD, 'UpperChest')
    b.t = 1.0
    for v, hoch, dreh in ((1, 0, 0), (-1, .012, 12)):
        # Je Ecke eine geknickte Klappe aus zwei Flächen mit Dicke
        a, c = Vector((v * .036, -.076, 1.512)), Vector((v * .086, -.026, 1.522))
        k = Vector((v * .080, -.110, 1.470 + hoch))
        s = Vector((v * .046, -.142 - hoch * .6, 1.408 + hoch * 1.5))
        o = Vector((v * .070, -.040, 1.552))
        o2 = Vector((v * .030, -.066, 1.540))
        for q, t in (([o2, o, k, a], 1.10), ([a, k, s], 1.0), ([o, c, k], .92)):
            b.t = t
            b.plaettchen(q, (v * .3, -1, .5), HEMD, 'UpperChest')
            b.t = .62
            b.plaettchen([p + Vector((0, .004, -.003)) for p in q], (v * -.3, 1, -.5), HEMD, 'UpperChest')
        strich(b, [a + Vector((0, -.003, 0)), s + Vector((v * .004, .001, .010))], .003, (0, -1, .2), HEMD, 'UpperChest', .74, False)
    b.t = 1.0


def krawatte(b):
    """Knoten und lange Zunge mit Mittelgrat, unten eine Spitze."""
    def stueck(reihen, gew):
        idx = [[b._punkt(q, g) for q in ((x - br, y + .004, z), (x - br * .5, y - d * .7, z), (x + .1 * br, y - d, z), (x + br * .6, y - d * .6, z), (x + br, y + .004, z), (x, y + .008, z))] for (x, y, z, br, d), g in zip(reihen, gew)]
        for i in range(len(idx) - 1):
            for j in range(6):
                b.t = (.90, 1.10, .98, .84, .7, .7)[j] * (1.05 if i % 2 else .97)
                b._flaeche([idx[i][j], idx[i][(j + 1) % 6], idx[i + 1][(j + 1) % 6], idx[i + 1][j]], TUCH, 'Farbe')
        b.t = .8
        b._flaeche(list(reversed(idx[0])), TUCH, 'Farbe')
        b._flaeche(list(idx[-1]), TUCH, 'Farbe')
        b.t = 1.0
    U, S, C = 'UpperChest', {'Spine': 1.0}, {'Chest': 1.0}
    stueck([(.004, -.128, 1.402, .015, .014), (.002, -.127, 1.420, .024, .020), (0, -.120, 1.448, .030, .018), (0, -.112, 1.460, .024, .012)], [U] * 4)
    stueck([(.031, -.148, .985, .004, .004), (.029, -.147, 1.030, .046, .009), (.026, -.144, 1.110, .043, .010), (.018, -.142, 1.200, .036, .010), (.010, -.141, 1.300, .027, .010), (.004, -.136, 1.402, .014, .009)],
           [S, S, S, {'Spine': .4, 'Chest': .6}, C, U])
    # Schlaufe um den Hals unter dem Kragen
    for v in (1, -1):
        stueck([(v * .018, -.112, 1.446, .010, .007), (v * .050, -.094, 1.500, .011, .007)], [U, U])
    # Knick und Naht
    strich(b, [(.060, -.1505, 1.085), (.034, -.1555, 1.100), (-.010, -.1510, 1.092)], .006, (0, -1, 0), TUCH, S, .66)
    strich(b, [(.050, -.1490, 1.215), (.020, -.1530, 1.206)], .006, (0, -1, 0), TUCH, C, .68)


def aermel(b):
    for s, v in (('Left', 1), ('Right', -1)):
        sch, o, u = s + 'Shoulder', s + 'UpperArm', s + 'LowerArm'
        x = lambda d, dz=0, dy=0: (v * (.19 + d), dy, 1.45 + dz)
        h = {o: .5, u: .5}
        r = .052
        # Oberarm: Stoff staut sich über dem Aufschlag, tiefe Falten an der Achsel
        ab = len(b.v)
        rohr(b, [(x(-.088, -.026), r * .60, r * .86, sch), (x(-.060, -.014), r * .98, r * 1.22, {sch: .85, o: .15}), (x(-.028, -.008), r * 1.18, r * 1.40, {sch: .6, o: .4}, .97), (x(.004), r * 1.24, r * 1.46, {sch: .3, o: .7}),
                 (x(.040), r * 1.18, r * 1.36, {sch: .08, o: .92}, .90), (x(.078), r * 1.32, r * 1.44, o, 1.04), (x(.108), r * 1.16, r * 1.27, o, .88), (x(.142), r * 1.34, r * 1.42, o, 1.04), (x(.172), r * 1.18, r * 1.26, o, .86), (x(.204), r * 1.36, r * 1.44, o, 1.03), (x(.226), r * 1.20, r * 1.28, o, .8)],
             HEMD, Z, Y, 9, (1.0, 1.04, .97, 1.02, .95), True, .3)
        knittern(b, ab, .0060, 31, lambda p: Vector((p.x, 0, 1.45)))
        # Aufschlag, dreimal umgeschlagen, jede Lage steht etwas weiter
        for x0, x1, a, c, t in ((.214, .268, 1.40, 1.50, 1.03), (.256, .308, 1.48, 1.36, .94)):
            ab = len(b.v)
            rohr(b, [(x(x0), r * (a - .10), r * (a - .06), o if x0 < .24 else h, .8 * t), (x(x0 + .006), r * a, r * a * 1.03, o if x0 < .24 else h, 1.06 * t), (x(x1 - .006), r * c, r * c * 1.03, h if x1 < .28 else {o: .35, u: .65}, .84 * t), (x(x1), r * (c - .16), r * (c - .14), h if x1 < .28 else {o: .35, u: .65})],
                 HEMD, Z, Y, 9, (1.0, .94, 1.05, .98, 1.03), True, x0 * 9)
            knittern(b, ab, .0035, 40, lambda p: Vector((p.x, 0, 1.45)))
        # Unterarm mit Muskel, Ellbogen, Sehnen, Adern, Haaren und Dreck
        rohr(b, [(x(.262), r * .92, r * .96, h), (x(.300), r * .98, r * 1.00, {o: .3, u: .7}), (x(.338, 0, .002), r * 1.10, r * 1.12, u), (x(.380, 0, .002), r * 1.06, r * 1.08, u), (x(.430), r * .90, r * .95, u), (x(.480), r * .74, r * .82, u), (x(.532), r * .66, r * .76, u)],
             HAUT_, Z, Y, 9, (1.0, 1.05, .96, .90, .94, 1.02, .97, 1.06, 1.0, .95), True)
        for pts in (((.310, .050, .020), (.350, .0545, .018), (.400, .0500, .006), (.450, .0430, .010), (.520, .0350, .006)), ((.350, .0555, -.014), (.400, .0510, -.018), (.455, .0420, -.010), (.500, .0370, -.012))):
            strich(b, [Vector((v * (.19 + d), y, 1.45 + z + .001)) for d, z, y in pts], .0052, Z, '#c9947c', u)
        random.seed(21)
        for i in range(8):
            d, w = random.uniform(.33, .50), random.uniform(-.9, .9)
            m = lambda q, a: Vector((v * (.19 + q), math.sin(a) * r * (1.40 - q), 1.45 + math.cos(a) * r * (1.40 - q)))
            strich(b, [m(d, w), m(d + .012, w + .14), m(d + .024, w + .20)], .0030, (0, math.sin(w), math.cos(w)), '#6b4a35', u)
        for d, w, rr in ((.36, .5, .013), (.43, -.7, .010), (.49, .3, .008)):
            m = Vector((v * (.19 + d), math.sin(w) * r * (1.435 - d), 1.45 + math.cos(w) * r * (1.435 - d)))
            n = Vector((0, math.sin(w), math.cos(w)))
            q = n.cross(X)
            b.plaettchen([m + X * rr * math.cos(a) * 1.3 + q * rr * math.sin(a) for a in (0, 1.1, 2.3, 3.3, 4.6, 5.4)], n, '#a87858', u)


def hose(b):
    n = 14
    wi = [(i + .5) * 360 / n - 180 for i in range(n)]
    # Hüfte: etwas zu weit, unter dem Gürtel gerafft
    reihen, gew = [], []
    zs = (.800, .845, .890, .925, .948)
    for z in zs:
        reihen.append([b.auf(max(z, .82), w, (-.030 if z < .81 else .005) + (.005 * dreieckig(j * .5 + .25) if z < .93 else .003)) for j, w in enumerate(wi)])
        gew.append(rumpfgewicht(z))
    idx = [[b._punkt(p, g) for p in r] for r, g in zip(reihen, gew)]
    for i in range(len(zs) - 1):
        for j in range(n):
            b.t = 1.08 if j % 2 else .88
            b._flaeche([idx[i][j], idx[i][(j + 1) % n], idx[i + 1][(j + 1) % n], idx[i + 1][j]], HOSE_, 'Farbe')
    b.t = .7
    b._flaeche(list(reversed(idx[0])), HOSE_, 'Farbe')
    b._flaeche(list(idx[-1]), HOSE_, 'Farbe')
    b.t = 1.0
    # Hosenstall und Taschen
    strich(b, [b.auf(.930, 3, .0095), b.auf(.875, 3, .0105), b.auf(.828, 0, .0105)], .007, (0, -1, 0), HOSE_, 'Hips', .5)
    for v in (1, -1):
        strich(b, [b.auf(.932, v * 38, .010), b.auf(.895, v * 52, .012), b.auf(.862, v * 66, .012)], .010, (v * .6, -1, 0), HOSE_, 'Hips', .42)
        b.t = .84
        b.platte(.862, v * 146, (.078, .072, .007), farbe(HOSE_), 0, .008)
        b.t = 1.25
        b.platte(.893, v * 146, (.080, .012, .009), farbe(HOSE_), 0, .009)
    b.t = 1.0
    # Gürtel mit Schnalle, Schlaufen und losem Ende
    g = []
    for z, a in ((.940, .016), (.946, .0215), (.976, .0215), (.982, .016)):
        g.append([b._punkt(b.auf(.955, w, a) + Z * (z - .955), 'Hips') for w in wi])
    for i in range(3):
        for j in range(n):
            b.t = (.8, 1.0 if j % 2 else .90, 1.3)[i]
            b._flaeche([g[i][j], g[i][(j + 1) % n], g[i + 1][(j + 1) % n], g[i + 1][j]], '#4a2f1e', 'Farbe')
    b.t = 1.0
    b._flaeche(list(reversed(g[0])), '#4a2f1e', 'Farbe')
    b._flaeche(list(g[-1]), '#4a2f1e', 'Farbe')
    m = b.auf(.955, 0, .0265) + Z * .006
    for dx, dz, bx, bz in ((0, .018, .058, .008), (0, -.018, .058, .008), (-.025, 0, .008, .036), (.025, 0, .008, .036), (.004, 0, .034, .005)):
        b.kasten(m + Vector((dx, 0, dz)), (bx, .010, bz), '#d0a648' if dx != .004 else '#f0cc70', 'Hips')
    for w in (-52, 52, -128, 128, 180):
        b.platte(.961, w, (.014, .052, .006), farbe(HOSE_), 0, .022)
    for w in (24, 32, 40):
        b.punkt(.961, w, .0035, farbe('#1a100a'), 4, .0225)
    # Beine
    for s, v in (('Left', 1), ('Right', -1)):
        o, u = s + 'UpperLeg', s + 'LowerLeg'
        def x(z, y=0.0):
            t = (.93 - z) / .84
            return (v * (.088 + .024 * t), y, z)
        ab = len(b.v)
        rohr(b, [(x(.050, .012), .060, .070, u, .72), (x(.066, .012), .063, .073, u, 1.06), (x(.092, .012), .059, .066, u, .80), (x(.118, .012), .066, .074, u, 1.05), (x(.165, .012), .058, .067, u, .92), (x(.330, .012), .063, .074, u, .96), (x(.415, .006), .062, .070, {o: .1, u: .9}, .84),
                 (x(.450, .002), .070, .080, {o: .25, u: .75}, 1.06), (x(.500, .000), .066, .075, {o: .5, u: .5}, .88), (x(.545), .074, .084, {o: .8, u: .2}, 1.04), (x(.660), .080, .090, o), (x(.780), .087, .103, {o: .85, 'Hips': .15}, 1.03), (x(.870), .088, .108, {o: .6, 'Hips': .4}, .92), (x(.915), .080, .102, {o: .4, 'Hips': .6})],
             HOSE_, X, Y, 9, (1.0, 1.10, .92, .86, .95, .80, .90, 1.12, 1.18, .94), True)
        knittern(b, ab, .0050, 24, lambda p: Vector((x(p.z)[0], 0, p.z)))
        # Zugfalten in der Leiste und in der Kniekehle, ein helles Knie vom Knien
        for a, c in (((.850, .078), (.790, .020)), ((.820, .080), (.745, .034))):
            strich(b, [Vector((x(a[0])[0] - v * .055, -.092, a[0])), Vector((x(c[0])[0] + v * c[1], -.103, c[0]))], .011, (0, -1, 0), HOSE_, o, .62)
        for z, d in ((.520, .02), (.470, -.02)):
            strich(b, [Vector((x(z)[0] - .045, .066, z)), Vector((x(z)[0], .082, z - .010)), Vector((x(z)[0] + .045, .066, z + d))], .010, (0, 1, 0), HOSE_, {o: .5, u: .5}, .6)
        m = Vector((x(.47)[0], -.084, .470))
        b.plaettchen([m + Vector((dx, abs(dx) * .28, dz)) for dx, dz in ((-.030, -.020), (.004, -.036), (.032, -.014), (.026, .022), (-.010, .034), (-.034, .014))], (0, -1, 0), '#4d4745', {o: .35, u: .65})
        # Socken und Schuhe
        rohr(b, [(x(.020, .012), .040, .046, s + 'Foot'), (x(.110, .012), .042, .047, u)], '#6b3038', X, Y, 8, None, False)
        schuh(b, v, s + 'Foot', '#2a2630', '#6a5a4c', 'leder', 1.0, 1.02, offen=v < 0)


def hals(b):
    """Hals mit Adamsapfel, Sehnen und Bartschatten; reicht vom Hemd bis in den Kopf."""
    rohr(b, [((0, .012, 1.430), .066, .064, 'UpperChest', .9), ((0, .010, 1.485), .061, .060, {'UpperChest': .5, 'Neck': .5}), ((0, .008, 1.530), .057, .058, 'Neck'), ((0, .006, 1.575), .056, .058, {'Neck': .4, 'Head': .6}), ((0, .004, 1.620), .054, .056, 'Head')],
         HAUT_, X, Y, 10, (.95, 1.04, .90, .96, 1.0, .97, .92, 1.06, .96, 1.02), False)
    b.kasten((0, -.050, 1.520), (.024, .022, .030), HAUT_, 'Neck', rot=rot('x', -8), spitz=(.5, .6))
    for v in (1, -1):
        strich(b, [(v * .046, -.034, 1.570), (v * .034, -.052, 1.520), (v * .016, -.060, 1.462)], .008, (v * .3, -1, 0), HAUT_, 'Neck', .74)


def koerper_fistus(b, p):
    b.p.update(MASS)
    b.haut = HAUT_
    for teil in (hemd, krawatte, aermel, hose, hals, lambda q: kopf_fistus(q, 1, einfach=True)):
        vorher = fein.dreiecke(b)
        teil(b)
        print('TEIL', teil.__name__, fein.dreiecke(b) - vorher)


# ---------- Kopf ----------
# Je Höhe: Breite, Tiefe vorn, wie weit die Seiten nach vorn reichen, Tiefe hinten
KOPF_Z = ((1.548, .066, .088, .030, .030), (1.566, .080, .100, .044, .050), (1.602, .092, .104, .050, .075), (1.640, .098, .107, .050, .092), (1.678, .101, .108, .050, .104), (1.716, .105, .106, .048, .110),
          (1.752, .108, .100, .046, .114), (1.784, .110, .114, .048, .116), (1.822, .109, .110, .044, .114), (1.858, .100, .100, .040, .106), (1.888, .074, .074, .030, .080))
STUFEN = (dict(auge='#f2e9e4', r=.0335, lid=16, sack='#a44d57', sack2='#b8646a', nase='#d98a70', luecke=(), pulver=False, braue=(4, .010), mund=(.050, .013, .010), zahn='#f4efe4', schatten=.10, haar=16, wirr=.12, wange=.97),
          dict(auge='#f0c9c4', r=.0350, lid=33, sack='#8d3947', sack2='#a45560', nase='#d96553', luecke=(2,), pulver=False, braue=(-6, .013), mund=(.056, .024, .015), zahn='#efe3c0', schatten=.24, haar=20, wirr=.30, wange=.94),
          dict(auge='#e99a98', r=.0385, lid=58, sack='#7c3b58', sack2='#94506a', nase='#d96553', luecke=(2, 12, 14), pulver=True, braue=(-13, .017), mund=(.063, .033, .020), zahn='#e8d8a4', schatten=.34, haar=26, wirr=.60, wange=.90),
          dict(auge='#e7797e', r=.0430, lid=None, sack='#5c283f', sack2='#7c3b58', nase='#d77060', luecke=(1, 2, 4, 12, 14), pulver=True, braue=(-22, .022), mund=(.073, .041, .028), zahn='#dcc67a', schatten=.42, haar=30, wirr=1.0, wange=.86))
SCHWEISS = (0, 0, 5, 11)
STOPPELN = (0, 60, 130, 180)
ADERN = (3, 5, 9, 14)
# Pupille in Anteilen des Augapfels, seine linke und rechte, dazu Iris und Blick in Grad
PUPILLE = ((.26, .26, .50), (.32, .32, .54), (.42, .42, .58), (.60, .40, .62))
BLICK = (((-4, 2), (-4, 2)), ((-7, 3), (3, 2)), ((-10, -5), (12, 4)), ((-13, -7), (17, 7)))


def gesicht_y(x, z):
    """Oberfläche vorn am Kopf bei x, z"""
    a = [r for r in KOPF_Z if r[0] <= z][-1] if z >= KOPF_Z[0][0] else KOPF_Z[0]
    c = [r for r in KOPF_Z if r[0] >= z][0] if z <= KOPF_Z[-1][0] else KOPF_Z[-1]
    t = 0 if a is c else (z - a[0]) / (c[0] - a[0])
    br, vo = a[1] + (c[1] - a[1]) * t, a[2] + (c[2] - a[2]) * t
    q = abs(x) / br
    if q < .42:
        return -vo + q / .42 * .002
    if q < .76:
        return -vo + .002 + (q - .42) / .34 * .014
    return -vo + .016 + (q - .76) / .24 * .046


def kopf_fistus(b, i, einfach=False):
    """Kopf für Stufe i + 1. einfach: der grobe im Körpermodell, das Spiel ersetzt ihn."""
    s, g, h = STUFEN[i], 'Head', HAUT_
    b.haut = h
    zufall = random.Random(40 + i)
    v0 = len(b.v)
    # Schädel aus kantigen Ringen
    reihen = []
    for z, br, vo, se, hi in KOPF_Z:
        wange = s['wange'] if 1.62 < z < 1.70 else 1.0
        halb = [(0, -vo), (.42 * br, -vo + .002), (.76 * br * (wange + 1) / 2, -vo + .016), (.96 * br * wange, -vo + .058), (br, .002), (.94 * br, hi * .62), (.58 * br, hi * .95)]
        ring_ = halb + [(0, hi)] + [(-x, y) for x, y in reversed(halb[1:])]
        reihen.append([b._punkt(Vector((x, y + (.004 if z > 1.7 else 0), z)), g) for x, y in ring_])
    n = len(reihen[0])
    bart = mischen(h, '#7a5a48', s['schatten'])
    rot_ = mischen(h, s['nase'], .30 + .10 * i)
    f0 = len(b.f)
    for a in range(len(reihen) - 1):
        z = (KOPF_Z[a][0] + KOPF_Z[a + 1][0]) / 2
        for j in range(n):
            k = (j + 1) % n
            seite = min(j, n - 1 - j)  # 0 vorn, 6 hinten
            col = bart if z < 1.655 and seite <= 4 else rot_ if 1.655 < z < 1.74 and seite in (1, 2) else h
            b.t = (1.05, 1.02, .97, .90, .92, .95, 1.0)[seite]
            if 1.73 < z < 1.77 and seite <= 2:
                b.t *= .84
            if 1.70 < z < 1.735 and seite == 2:
                b.t *= 1.10
            if z < 1.69 and seite == 3 and i >= 2:
                b.t *= .88
            q = [reihen[a][j], reihen[a][k], reihen[a + 1][k], reihen[a + 1][j]]
            if seite in (1, 2, 3) and not einfach:
                t0 = b.t
                r = (q[:3], [q[0], q[2], q[3]]) if (a + j) % 2 else ([q[0], q[1], q[3]], q[1:])
                b._flaeche(r[0], col, 'Farbe')
                b.t = t0 * 1.05
                b._flaeche(r[1], col, 'Farbe')
            else:
                b._flaeche(q, col, 'Farbe')
    f1 = len(b.f)
    b.t = .66
    b._flaeche(list(reversed(reihen[0])), bart, 'Farbe')
    b.t = 1.0
    b._flaeche(list(reihen[-1]), h, 'Farbe')
    vorn = Vector((0, -1, 0))
    fl = lambda x, z, d=.0012: Vector((x, gesicht_y(x, z) - d, z))
    if not einfach:
        # Kinn mit Kerbe, Denkfalten, Lachfalten, Krähenfüße
        strich(b, [fl(.001, 1.592), fl(-.001, 1.576), fl(.001, 1.560)], .006, vorn, bart, g, .66)
        for z, w in ((1.812, .050), (1.826, .040), (1.838, .028))[:1 + min(i, 2)]:
            strich(b, [fl(-w, z - .003), fl(-w * .4, z + .002), fl(w * .3, z - .001), fl(w, z + .003)], .0052, vorn, h, g, .74)
        for v in (1, -1):
            strich(b, [fl(v * .012, 1.796), fl(v * .010, 1.776)], .0045, vorn, h, g, .68)
            W = s['mund'][0]
            strich(b, [fl(v * .026, 1.686), fl(v * (W * .82 + .006), 1.668), fl(v * (W + .012), 1.640), fl(v * (W + .008), 1.622)], .0075, vorn, h, g, .70)
            strich(b, [fl(v * (W + .003), 1.700), fl(v * (W + .020), 1.690), fl(v * (W + .028), 1.672)], .010, vorn, rot_, g, 1.12)
            for q in range(2):
                strich(b, [Vector((v * .0905, gesicht_y(.0905, 1.75) - .001, 1.752 - q * .012)), Vector((v * .1035, gesicht_y(.1035, 1.75) - .0015, 1.760 - q * .020))], .004, (v * .8, -1, 0), h, g, .7)
    # Nase: schmale Wurzel, Höcker, dicke Spitze, Flügel aus je zwei Flächen, dunkle Löcher
    nase, bruecke = s['nase'], mischen(h, s['nase'], .55)
    N = ((1.782, .010, .112, .004), (1.752, .012, .120, .006), (1.722, .0145, .136, .008), (1.694, .020, .148, .012), (1.678, .022, .147, .014), (1.668, .014, .132, .010))
    idx = []
    for z, br, y, k in N:
        idx.append([b._punkt(q, g) for q in ((br * 1.5, -.098, z), (br, -y + .010, z), (br * .45, -y, z), (-br * .45, -y, z), (-br, -y + .010, z), (-br * 1.5, -.098, z))])
    for a in range(5):
        for j in range(5):
            b.t = (.80, .95, 1.12, .95, .80)[j] * (.7 if a == 4 else 1)
            b._flaeche([idx[a][j], idx[a][j + 1], idx[a + 1][j + 1], idx[a + 1][j]], h if a == 0 else bruecke if a < 2 else nase, 'Farbe')
    b.t = .6
    b._flaeche(list(reversed(idx[-1])), nase, 'Farbe')
    b.t = 1.0
    for v in (1, -1):
        b.loft([((v * .017, -.108, 1.694), .010, .010, g, .4), ((v * .021, -.112, 1.681), .014, .015, g, .4), ((v * .019, -.110, 1.669), .011, .012, g, .4)], nase)
        b.plaettchen([(v * (.013 + dx), -.124 + dy, 1.6675) for dx, dy in ((-.006, -.006), (.005, -.004), (.007, .006), (-.003, .006))], (0, 0, -1), '#4a1c1c', g)
        b.plaettchen([(v * (.016 + dx), -.1285 + abs(dx) * .5, 1.672 + dz) for dx, dz in ((-.006, -.003), (.006, -.003), (.004, .002), (-.004, .002))], (0, -1, -.2), '#5a2420', g)
    # Augen
    r = s['r']
    for v in (1, -1):
        m = Vector((v * .0525, -.094 - r * .28, 1.752))
        pu = PUPILLE[i][0 if v > 0 else 1]
        auge(b, m, r, s['auge'], '#5c3d24' if i < 3 else '#6b3a28', BLICK[i][0 if v > 0 else 1], g, PUPILLE[i][2], pu, 7 if einfach else 12, 4 if einfach else 7, not einfach, 5 if einfach else 8)
        if einfach:
            schale(b, m, r, ((s['lid'], 1.10), (100, 1.06)), (h,), g, 0, 1, 3)
            schale(b, m, r, ((-20, 1.06), (-52, 1.30), (-84, 1.22)), (s['sack'], s['sack']), g, 0, 1, 3)
            b.kasten((v * .0525, -.112, 1.752 + r * 1.12 + .018), (.078, .024, .024), HAAR, g, rot=rot('y', v * 8), spitz=(.84, .72))
            b.kasten((v * .112, .016, 1.728), (.022, .050, .080), h, g, rot=rot('z', v * 24), spitz=(.9, .8))
            continue
        if not einfach:
            for j in range(ADERN[i]):
                # Adern laufen vom Rand gezackt zur Iris
                w = math.tau * (j + .3 * v) / ADERN[i] + .5 + zufall.uniform(-.2, .2)
                pts = []
                for a, dw in ((1.12, 0), (.90, .10), (.70 + .1 * (j % 2), -.06)):
                    d = Vector((math.cos(w + dw) * math.sin(a), -math.cos(a), math.sin(w + dw) * math.sin(a)))
                    pts.append(m + d * r * 1.018)
                n_ = (pts[1] - m).normalized()
                strich(b, pts, r * (.10 if j % 3 else .14), n_, '#b8202c' if j % 2 else '#d0404a', g)
        haut_lid = mischen(h, s['sack'], .45)
        # Oberlid, darüber die Lidfalte. In Stufe 4 ist das Auge aufgerissen
        if s['lid'] is not None:
            schale(b, m, r, ((s['lid'], 1.10), ((s['lid'] + 92) / 2, 1.09), (100, 1.06)), (haut_lid, mischen(h, s['sack'], .3)), g, 0, 1, 6, toene=(1.0, .88), zu=((-20, 1.17), (40, 1.16), (100, 1.08)))
            schale(b, m, r, ((s['lid'] - 7, 1.055), (s['lid'] + 3, 1.12)), (mischen(h, s['sack'], .8),), g, .02, .98, 6, toene=(.62,), zu=((-25, 1.13), (-16, 1.19)))
        schale(b, m, r, ((74 if s['lid'] is None else max(62, s['lid'] + 14), 1.16), (88, 1.24), (108, 1.10)), (mischen(h, s['sack'], .55), h), g, -.04, 1.04, 6, toene=(.80, .92), zu=((-20, 1.18), (40, 1.20), (108, 1.10)) if s['lid'] is None else None)
        # Tränensack in zwei Wülsten, unten hängend
        tief = (.0, .10, .24, .40)[i]
        schale(b, m, r, ((-20 - i * 1.5, 1.06), (-30, 1.16 + tief * .3), (-52, 1.30 + tief * .55), (-70, 1.34 + tief), (-84, 1.22 + tief)), (s['sack2'], s['sack'], s['sack'], mischen(h, s['sack'], .6)), g, -.02, 1.02, 7, skal=(1.0, .92, 1), toene=(1.10, 1.0, .86, .72))
        if i == 3:
            schale(b, m, r, ((-66, 1.70), (-76, 1.86), (-88, 1.66)), ('#7c3b58', '#5c283f'), g, .06, .94, 6, skal=(1, .78, 1), toene=(1.0, .8))
        # Balkenbraue: zwei Stücke mit Knick, Enden schräg, einzelne Haare stehen ab
        w0, hoch = s['braue']
        ab = len(b.v)
        for a, (dx, dz, w, br, di) in enumerate(((-.017, .0, w0 - 4, .040, .026), (.018, .001, w0 + 14, .044, .022))):
            z = 1.752 + r * 1.12 + .010 + hoch + dz + (-dx) * math.tan(math.radians(-w0)) * .9
            x_ = v * (.0525 + dx)
            b.t = 1.0 if a else 1.12
            b.kasten((x_, gesicht_y(x_, min(z, 1.86)) - .006, z), (br, .024, di), HAAR, g, rot=rot('y', v * w, 'z', v * (6 if a else 0)), spitz=(.84, .72))
        b.t = 1.0
        if not einfach:
            for q in range(3 + i):
                x_ = v * (.024 + q * .013)
                z = 1.752 + r * 1.12 + .020 + hoch + (.0525 - abs(x_)) * math.tan(math.radians(-w0)) * .9
                b.zacke((x_, gesicht_y(x_, min(z, 1.86)) - .010, z), (v * (.5 + .2 * q), -.3, .9), .0050, .013 + .003 * (q % 2), HAAR, g, 3)
        braue_formen(b, ab, .0525)
        ohr(b, v, (v * .104, .016, 1.728), .084, h, g, .42 + .05 * i, 1.0)
    # Mund: dunkle Höhle zwischen kantigen Lippen, die Winkel ziehen nach oben, einer mehr
    W, H_, C = s['mund']
    zm = 1.640
    schief = (.002, .004, .006, .009)[i]
    def lippe(t, unten, aus=0.0):
        x = t * (W + aus)
        q = t * t
        z = zm + C * q + schief * t * q - (H_ * (1 - q ** 1.4) if unten else 0) + (.003 * (1 - abs(2 * abs(t) - .5)) if not unten else 0)
        z += aus * (-1 if unten else 1) * (1 - q * .8)
        return x, z
    N_ = 8
    ts = [-1 + 2 * k / N_ for k in range(N_ + 1)]
    lf = mischen(h, '#8a3030', .42)
    if einfach:
        pts = [lippe(t, False) for t in ts[::2]] + [lippe(t, True) for t in reversed(ts[2:-1:2])]
        b.plaettchen([fl(x, z, .003) for x, z in pts], vorn, '#3a0d12', g)
        b.kasten((0, -.110, zm - .004), (W * 1.3, .008, .010), s['zahn'], g)
    else:
        ab = len(b.v)
        oben_, unten_ = [lippe(t, False) for t in ts], [lippe(t, True) for t in ts]
        for k in range(N_):
            q = [oben_[k], oben_[k + 1], unten_[k + 1], unten_[k]]
            b.t = .8 if k % 2 else 1.0
            b.plaettchen([fl(x, z, .0015) for x, z in (q if 0 < k < N_ - 1 else (q[:3] if k == 0 else [q[0], q[1], q[3]]))], vorn, '#3a0d12', g)
        b.t = 1.0
        # Zunge
        b.loft([((.004, -.108, zm - H_ + .001), W * .52, .006, g, .5), ((.004, -.112, zm - H_ + .004 + H_ * .22), W * .40, .004, g, .5)], '#b8444e')
        # Zähne einzeln, je Stufe schiefer und gelber
        def zahn(x, z, br, hz, kipp):
            y = gesicht_y(x, z) - .0058
            b.t = zufall.uniform(.90, 1.06)
            b.kasten((x, y, z), (br, .0075, hz), s['zahn'], g, rot=rot('y', kipp, 'z', math.degrees(math.atan2(x, .16))), spitz=(1.0, 1))
        z0_ = len(b.v)
        for j in range(7):
            t = (j - 3) / 3.75
            x, z = lippe(t, False)
            if j not in s['luecke']:
                hz = min(.019 if j in (2, 3, 4) else .015, H_ * .66)
                zahn(x, z - hz * .42, W * .245, hz, zufall.uniform(-3, 3) * (1 + i * 1.6))
        z1_ = len(b.v)
        for j in range(5):
            t = (j - 2) / 3.1
            x, z = lippe(t, True)
            if j + 10 not in s['luecke'] and H_ > .018:
                zahn(x, z + .0045, W * .23, .011, zufall.uniform(-4, 4) * (1 + i * 1.5))
        z2_ = len(b.v)
        # Lippen als Wulst
        for unten, dick in ((False, .0060), (True, .0095)):
            innen, mitte_, aus = [], [], []
            for t in ts:
                f = 1 - .55 * t * t
                x, z = lippe(t, unten)
                innen.append(b._punkt(fl(x, z, .0035), g))
                x, z = lippe(t, unten, dick * .5 * f)
                mitte_.append(b._punkt(fl(x, z, .0095 * f + .002), g))
                x, z = lippe(t, unten, dick * 1.35 * f)
                aus.append(b._punkt(fl(x, z, -.001), g))
            for k in range(N_):
                b.t = .84 if not unten else 1.10
                b._flaeche([innen[k], innen[k + 1], mitte_[k + 1], mitte_[k]], lf, 'Farbe')
                b.t = 1.02 if not unten else .82
                b._flaeche([mitte_[k], mitte_[k + 1], aus[k + 1], aus[k]], lf if not unten else mischen(lf, h, .3), 'Farbe')
        b.t = 1.0
        mund_formen(b, ab, W, lambda t: lippe(t, False)[1], lambda t: lippe(t, True)[1], (range(z0_, z1_),), (range(z1_, z2_),))
        for v in (1, -1):
            x, z = lippe(v * 1.0, False)
            strich(b, [fl(x - v * .002, z - .003, .004), fl(x + v * .008, z + .005, .002)], .007, vorn, h, g, .56)
    if s['pulver'] and not einfach:
        for x, z, rr in ((-.016, 1.660, .009), (.014, 1.662, .008), (-.004, 1.656, .006), (.022, 1.654, .005), (-.028, 1.655, .005)):
            b.zacke((x, gesicht_y(x, z) - .001, z), (0, -1, .2), rr, .005, '#ffffff', g, 5)
        for q in range(9):
            x, z = zufall.uniform(-.040, .040), zufall.uniform(1.650, 1.676)
            b.plaettchen([fl(x + math.cos(a) * .0022, z + math.sin(a) * .0022, .0095) for a in (0, 2.1, 4.2)], vorn, '#ffffff', g)
    # Stoppeln: einzelne Dreiecke auf Kiefer, Kinn und Oberlippe, senkrecht zur Fläche
    if STOPPELN[i] and not einfach:
        ziele = []
        for f in b.f[f0:f1]:
            p = [b.v[k] for k in f]
            z = sum(q.z for q in p) / len(p)
            if z < 1.70 and sum(q.y for q in p) / len(p) < .02:
                for t in ((0, 1, 2), (0, 2, 3))[:len(p) - 2]:
                    q = [p[k] for k in t]
                    ziele.append((q, (q[1] - q[0]).cross(q[2] - q[0])))
        gew = [n_.length for _, n_ in ziele]
        zahl = 0
        while zahl < STOPPELN[i]:
            (q, n_), = zufall.choices(ziele, gew)
            u, w = math.sqrt(zufall.random()), zufall.random()
            m = q[0] * (1 - u) + q[1] * u * (1 - w) + q[2] * u * w
            if m.z > 1.668 + (.02 if abs(m.x) > .088 else 0) or abs(m.x) < W + .010 and zm - H_ - .008 < m.z < zm + C + .008 or abs(m.x) < .024 and m.z > 1.662:
                continue
            n_ = n_.normalized()
            if n_.dot(m - Vector((0, 0, 1.65))) < 0:
                n_ = -n_
            a = n_.cross(Vector((zufall.uniform(-.3, .3), 0, 1))).normalized()
            c = a.cross(n_)
            if c.z > 0:
                c = -c
            gr = zufall.uniform(.0024, .0036)
            m += n_ * .0010
            b.plaettchen([m - a * gr * .8, m + a * gr * .8, m + c * gr * 2.0], n_, '#4e362a' if zahl % 3 else '#6a4c3c', g)
            zahl += 1
    if SCHWEISS[i] and not einfach:
        for x, z in ((-.070, 1.812), (.058, 1.818), (-.094, 1.724), (.090, 1.700), (.018, 1.838), (-.040, 1.836), (.098, 1.770), (-.098, 1.788), (-.026, 1.804), (.080, 1.670), (.036, 1.800))[:SCHWEISS[i]]:
            m = fl(x, z, -.001)
            d = Vector((x * 6, -1, 0)).normalized()
            q = d.cross(Z).normalized()
            u = [b._punkt(m + q * .0052 * a + Z * c + d * e, g) for a, c, e in ((0, .013, .001), (.7, .002, .002), (1, -.006, .002), (0, -.011, .002), (-1, -.006, .002), (-.7, .002, .002))]
            o = b._punkt(m + d * .008 - Z * .004, g)
            for j in range(6):
                b.t = 1.2 if j in (4, 5) else .92
                b._flaeche([u[j], u[(j + 1) % 6], o], '#c4e0ee', 'Farbe')
            b.t = 1.0
    haare_fistus(b, i, einfach, zufall)
    return b


def haare_fistus(b, i, einfach, zufall):
    """Dicke Keile in Lagen: Stirn, Schläfen, Scheitel, Hinterkopf. Mit jeder Stufe stehen sie wilder ab."""
    s, g = STUFEN[i], 'Head'
    dunkel, mittel, hell = '#38221a', HAAR, '#66432c'
    b.t = .8
    b.loft([((0, .056, 1.640), .076, .056, g, .35), ((0, .040, 1.700), .100, .082, g, .35), ((0, .034, 1.760), .114, .092, g, .35), ((0, .026, 1.815), .116, .098, g, .35), ((0, .018, 1.862), .108, .100, g, .35), ((0, .014, 1.900), .076, .078, g, .35)], dunkel)
    b.t = 1.0
    wirr = s['wirr']
    z_ = lambda f: zufall.uniform(-f, f)
    def k(q, r, l, br, di, bieg=(0, 0, 0)):
        r = Vector(r).normalized() + Vector((z_(.55), z_(.45), z_(.35))) * wirr
        l *= 1 + z_(.22) * wirr + .22 * wirr
        keil(b, q, r, l * .94, br * 1.30, di * 1.15, (mittel, hell, mittel, dunkel)[zufall.randrange(4)], g, bieg, t=zufall.uniform(.92, 1.10))
    zahl = 0
    # Stirn: fallen nach vorn und zur Seite
    if einfach:
        for q, r in (((-.05, -.06, 1.86), (-.3, -.8, .6)), ((.02, -.07, 1.87), (.4, -.8, .6)), ((-.06, .0, 1.88), (-.6, 0, 1)), ((.0, .0, 1.895), (.1, -.1, 1)), ((.06, .0, 1.88), (.7, 0, 1)), ((-.05, .07, 1.87), (-.4, .7, .8)), ((.05, .07, 1.87), (.4, .7, .8)), ((-.1, .02, 1.82), (-1, .2, .3)), ((.1, .02, 1.82), (1, .2, .3))):
            k(q, r, .09, .034, .034)
        return
    vorn_ = 6
    for j in range(vorn_):
        x = (j - (vorn_ - 1) / 2) * .034
        k((x, -.070 + abs(x) * .28, 1.868 - abs(x) * .14), (.30 + x * 3, -.80, .52 - .55 * wirr * (j % 2)), .080 + .010 * (j % 2), .024, .026, (.10, .02, -.42 + .5 * wirr))
        zahl += 1
    # Scheitel in zwei Reihen
    for reihe, (y, n) in enumerate(((-.030, 5), (.022, 5), (.068, 4))):
        if einfach and reihe == 1:
            continue
        for j in range(n):
            x = (j - (n - 1) / 2) * .042
            k((x, y, 1.892 - abs(x) * .28 - max(0, y - .03) * .3), (.15 + x * 9, -.25 + y * 7, 1.0), .078 + .014 * ((j + reihe) % 2), .027, .028, (.12, .15, -.10))
            zahl += 1
    # Seiten und Koteletten
    for v in (1, -1):
        for j, (y, z, l) in enumerate(((-.034, 1.838, .070), (.014, 1.842, .078), (.058, 1.832, .080), (.034, 1.790, .070))):
            if einfach and j == 3:
                continue
            k((v * .102, y, z), (v * 1.0, .30 + y * 3, .25 - .6 * (j == 3)), l * (.8 + .3 * wirr), .024, .024, (0, .2, .10 + .3 * wirr))
        b.t = .9
        b.kasten((v * .1075, -.026, 1.748), (.010, .034, .080), mittel, g, rot=rot('y', v * 3), spitz=(1, 1.3))
        b.t = 1.0
    # Hinterkopf
    for j in range(5 if einfach else 5 + (i + 1)):
        x = ((j % 5) - 2) * .040
        z = 1.830 - (j // 5) * .070
        k((x, .108 - abs(x) * .4, z), (x * 6, 1.0, .10 - .35 * (j // 5)), .070, .026, .024, (0, 0, -.3 + .5 * wirr))
