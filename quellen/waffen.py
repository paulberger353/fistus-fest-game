"""Schlagwaffen aus der Umgebung, Maße und Griffstellen wie in skripte/fistus/waffen.gd: aufrecht, unten die Hand, oben die Schlagseite."""
from kram import *

AUFRECHT = Matrix((X, Z, -Y)).transposed()


def bogen(p, schritte=4):
    """Rundet einen Weg durch seine Punkte (Catmull-Rom)"""
    p = [Vector(q) for q in p]
    p = [p[0] * 2 - p[1]] + p + [p[-1] * 2 - p[-2]]
    weg = []
    for a, c, d, e in zip(p, p[1:], p[2:], p[3:]):
        for i in range(schritte):
            t = i / schritte
            weg.append(((c * 2) + (d - a) * t + (a * 2 - c * 5 + d * 4 - e) * t * t + (c * 3 - a - d * 3 + e) * t ** 3) / 2)
    return weg + [p[-2]]


def schraube(b, m, d, r, col='#c8ccd4', kreuz=True):
    m, R = Vector(m), richte(d)
    b.aus(METALL).dreh([(-.001, r), (r * .6, r * .8)], col, 6, m=m, R=R)
    if kreuz:
        for g in (0, 90):
            b.aufdruck([(-r * .5, -r * .11), (r * .5, -r * .11), (r * .5, r * .11), (-r * .5, r * .11)], m + R @ Z * r * .6, R @ dreh_um('Z', g), '#3a3c44', .0002)


def huetchen(b):
    """Leitkegel: Fuß mit Füßchen und Rillen, Reflexstreifen mit Waben, Riss, Kaugummi und Reifenspur"""
    o, h = '#e8602a', '#efe8dc'
    b.aus(GUMMI)
    b.scheibe(eckig(.18, .18, .030), .026, '#d8501c', (0, 0, .004), fase=.006, rand='#b8431a')
    for x in (-1, 1):
        for y in (-1, 1):
            b.klotz((x * .145, y * .145, .005), (.050, .050, .010), '#7a2c10', .003)
            b.aus(METALL).dreh([(.029, .010), (.032, .008)], '#8a8f98', 8, m=(x * .145, y * .145, 0))
            b.aus(GUMMI)
    for s in range(4):
        R = dreh_um('Z', 90 * s)
        for i in range(5):
            b.klotz(R @ Vector((-.080 + i * .040, -.160, .0312)), (.024, .008, .005), '#b8431a', .0015, R)
    n = 18
    beule = lambda w, z: 1 - .10 * max(0.0, 1 - abs((w - 1.9 + math.pi) % TAU_ - math.pi) / .45) * max(0.0, 1 - abs(z - .27) / .07)
    b.aus(LACK).dreh([(.028, .150, '#d8501c'), (.036, .146, '#b8431a'), (.040, .137, o), (.090, .1235, o), (.146, .1070, '#b8431a'), (.150, .1075, h), (.154, .1068, h), (.196, .0935, h), (.236, .0812, h), (.240, .0800, '#b8431a'), (.243, .0795, o), (.290, .0662, o),
                      (.336, .0540, '#b8431a'), (.340, .0545, h), (.388, .0405, '#b8431a'), (.392, .0400, '#d8501c'), (.430, .0300, '#d8501c'), (.446, .0262, '#b8431a'), (.452, .0240, '#7a2c10'), (.450, .0180, '#7a2c10'), (.400, .0230, '#4a1a0a')], o, n, welle=beule, oben=True)
    r = halbmesser([(.040, .137), (.146, .107), (.240, .080), (.340, .0545), (.452, .024)])
    # Waben im breiten Streifen
    for i in range(n):
        for j, z in enumerate((.166, .186, .206, .224)):
            b.wickel([(x, y) for x, y in kreis(.0072 - .0006 * j, 6)], lambda q: r(q) + .0012, n, ('#ffffff', '#d8d8dc')[(i + j) % 2], 360 * (i + (.5 if j % 2 else 0)) / n, .0004, z)
    for i in range(12):
        b.wickel(kreis(.0056, 6), lambda q: r(q) + .0012, n, '#ffffff', 30 * i, .0004, .364)
    # Riss mit Flicken aus Klebeband, Schriftband, Schmutz
    b.wickel([(-.0015, .055), (.0025, .062), (.0060, .118), (.0040, .120)], r, n, '#4a1a0a', -60, .0010)
    for z in (.070, .098):
        b.aus(STOFF).wickel([(-.026, z - .008), (.030, z - .004), (.030, z + .008), (-.026, z + .004)], r, n, '#b8bcc4', -60, .0018)
    b.aus(LACK).wickel([(-.030, .262), (.030, .262), (.028, .290), (-.028, .290)], r, n, '#24242c', -90, .0012)
    for i in range(5):
        b.wickel([(-.022 + i * .010, .268), (-.016 + i * .010, .268), (-.016 + i * .010, .284 - .004 * (i % 2)), (-.022 + i * .010, .284 - .004 * (i % 2))], r, n, '#ffd34d', -90, .0016)
    for i in range(14):
        b.aus(PUTZ).wickel(kreis(b.z.uniform(.003, .008), 5, i), r, n, '#6a4a34', b.z.uniform(0, 360), .0009, b.z.uniform(.05, .13))
    # Kaugummi, plattgedrückt, mit Faden
    b.aus(NASS).klumpen(sp(.072, .118, .083), .020, '#e88ab0', 9, 6, .15, (1, .7, 1))
    b.rohr([sp(.072, .104, .092), sp(.076, .080, .102), sp(.078, .058, .106)], [.005, .0025, .004], '#e88ab0', 6)
    # Reifenspur über dem Fuß
    for i in range(7):
        b.aus(PUTZ).aufdruck([(-.012, -.004), (.012, .002), (.012, .008), (-.012, .002)], Vector((.150 - i * .004, -.10 + i * .034, .030)), dreh_um('Z', 8), '#3a2a24', .0008)


def zwerg(b):
    """Gartenzwerg: Falten in der Mütze, Bart in Strähnen, Knöpfe, Gürtel, Stiefel mit Sohle, Laterne in der Hand"""
    haut, blau, rot, weiss = '#e8b090', '#2f5fa8', '#c4262c', '#f0ece2'
    b.aus(PUTZ).dreh([(0, .092), (.004, .098), (.018, .101), (.026, .096), (.031, .080)], '#4e7a34', 12, welle=lambda w, z: 1 + .05 * math.sin(w * 5))
    for i in range(18):
        w, r = i * 2.4, .040 + .052 * b.z.random()
        b.aus(STOFF).zacke((math.cos(w) * r, math.sin(w) * r, .026), (math.cos(w) * .4, math.sin(w) * .4, 1), .0050, .017, ('#6a9a44', '#5a8a3a', '#8ab85a')[i % 3], n=3)
    b.aus(LACK)
    for s in (-1, 1):
        # Stiefel mit Sohle, Schaft und Schnürung
        b.klumpen(sp(s * .042, .050, .040), .033, '#4a2c1c', 8, 5, .03, (.95, 1.25, .80))
        b.scheibe(kreis(.032, 10, 0, .041), .008, '#241812', sp(s * .042, .027, .042))
        b.dreh([(.055, .030), (.075, .031), (.080, .034), (.086, .032)], '#4a2c1c', 8, m=sp(s * .042, 0, .010))
        for i in range(3):
            b.rohr([sp(s * .042 - .010, .066 - i * .007, .062 + i * .010), sp(s * .042 + .010, .069 - i * .007, .062 + i * .010)], .0022, '#d8b060', 4)
        # Arm mit Falten, Manschette, Hand mit Fingern
        b.rohr(bogen([sp(s * .070, .222, 0), sp(s * .096, .190, .014), sp(s * .092, .150, .044), sp(s * .074, .126, .068)], 2), [.022, .026, .024, .021, .023, .019, .020], blau, 8)
        b.dreh([(-.005, .021), (-.003, .024), (.005, .024), (.007, .020)], ton(blau, .35), 8, m=sp(s * .074, .126, .069), R=richte(sp(-s * .35, -.45, .8)))
        b.aus(HAUT).klumpen(sp(s * .066, .118, .082), .019, haut, 7, 5, .04)
        for i in range(4):
            q = sp(s * .066 - s * .006 + (i - 1.5) * .0085, .110 - abs(i - 1.5) * .001, .093)
            b.rohr([q + sp(0, .008, -.002), q + sp(0, .002, .006), q + sp(0, -.006, .004)], [.0052, .0054, .0044], haut, 5)
        b.aus(LACK)
        # Auge mit Lid, Iris, Glanz, Braue und Fältchen
        a = sp(s * .026, .272, .062)
        b.kugel(a, .0120, '#fbf4e8', None, 8, 5)
        b.kugel(a + sp(0, 0, .0075), .0066, '#3a7ab8', None, 7, 4, skal=(1, .7, 1))
        b.kugel(a + sp(0, 0, .0105), .0040, '#1c1a20', None, 6, 4, skal=(1, .7, 1))
        b.kugel(a + sp(.002, .003, .0125), .0014, '#ffffff', None, 5, 3)
        b.aus(HAUT).ringe([[a + sp(math.cos(math.pi * j / 6) * .0135 * f, math.sin(math.pi * j / 6) * .0135 * f + h, z) for j in range(7)] for f, h, z in ((1.05, -.001, -.004), (1.05, .0005, .006), (.95, .0040, .0100), (.95, .0060, .0040))], ton(haut, -.08))
        b.aus(HAAR)
        for i in range(4):
            b.rohr([a + sp((i - 1.5) * .0070, .016, .006), a + sp((i - 1.5) * .0080 + s * .002, .021 - .001 * i * s, .008)], [.0052, .0020], weiss, 4)
        b.aus(HAUT).klumpen(sp(s * .044, .250, .052), .0175, '#e87a68', 7, 5, .04)
        # Ohr
        b.klumpen(sp(s * .068, .262, .004), .0150, haut, 7, 4, .06, (.5, .9, 1.25))
        b.klumpen(sp(s * .072, .262, .007), .0080, ton(haut, -.2), 6, 4, .05, (.5, .9, 1.25))
    # Jacke mit Schoß, Naht, Knöpfen und Taschen
    b.aus(LACK).dreh([(.030, .070), (.045, .082), (.050, .090), (.060, .091), (.100, .0895), (.130, .0905), (.150, .0900), (.180, .0820), (.205, .0720), (.222, .0620), (.235, .0400)], blau, 12, welle=lambda w, z: 1 + (.035 * math.sin(w * 7) if z < .10 else .012 * math.sin(w * 5 + z * 60)))
    b.dreh([(.103, .090), (.105, .0945), (.125, .0945), (.127, .090)], '#3a2418', 12, oben=False, unten=False)
    b.aus(METALL)
    b.scheibe(eckig(.019, .015, .003), .006, '#e0b03a', sp(0, .117, .0925), AUFRECHT, .0015)
    b.aus(LACK).aufdruck(eckig(.012, .008, .002), sp(0, .117, .0985), AUFRECHT, '#3a2418', .0004)
    b.aus(METALL).klotz(sp(.004, .117, .1000), (.017, .003, .003), '#f0c84a', 0)
    for h in (.142, .162, .068):
        b.dreh([(-.002, .0070), (.002, .0070), (.004, .0045)], '#e0b03a', 6, m=sp(0, h, .0905), R=AUFRECHT)
    b.aus(LACK)
    for i in range(12):
        b.blatt([sp(.0118, .050 + i * .014, .0905 - (0 if i < 8 else (i - 7) * .006)), sp(.0134, .050 + i * .014, .0905 - (0 if i < 8 else (i - 7) * .006)), sp(.0134, .058 + i * .014, .0910 - (0 if i < 8 else (i - 7) * .006)), sp(.0118, .058 + i * .014, .0910 - (0 if i < 8 else (i - 7) * .006))], sp(0, 0, 1), '#dfe8f4')
    # Kopf, Nase mit Nasenlöchern, Mund mit Pfeife
    b.aus(HAUT).kugel(sp(0, .262, 0), .070, haut, None, 12, 8)
    b.klumpen(sp(0, .256, .075), .0195, '#d87a6a', 8, 5, .03, (1.05, .95, .95))
    b.aus(LACK).klumpen(sp(0, .232, .066), .0110, '#8a2a24', 6, 4, .05, (1.5, .6, .6))
    b.aus(HOLZ).rohr(bogen([sp(.012, .231, .072), sp(.032, .225, .092), sp(.044, .222, .098)], 2), .0034, '#6a4326', 6)
    b.dreh([(-.008, .0075), (.004, .0105), (.016, .0105), (.016, .0075), (.010, .0065)], '#6a4326', 9, m=sp(.046, .222, .099))
    # Bart: zwei Lagen Strähnen, darüber der Schnauzer
    b.aus(HAAR)
    for lage, (anz, br, l0, z0, c) in enumerate(((8, .0180, .078, .050, '#e2dccc'), (7, .0185, .064, .060, weiss))):
        for i in range(anz):
            x = (i - (anz - 1) / 2) * br * .95
            l = l0 - abs(x) * .55
            h = .238 - abs(x) * .10
            b.rohr([sp(x * 1.02, h, z0 - abs(x) * .35), sp(x * 1.08, h - l * .35, z0 + .017 - abs(x) * .3), sp(x * .95, h - l * .75, z0 + .020 - abs(x) * .25), sp(x * .80 + .003 * math.sin(i * 3), h - l, z0 + .014 - abs(x) * .2)], [.0095, .0125, .0090, .0018], c if i % 2 else ton(c, -.06), 4)
    for s in (-1, 1):
        b.rohr(bogen([sp(s * .002, .243, .078), sp(s * .020, .243, .080), sp(s * .038, .236, .070), sp(s * .050, .243, .058)], 2), [.0070, .0095, .0090, .0075, .0055, .0036, .0012], '#fffaf0', 6)
    # Mütze: Umschlag, Falten, geflickte Stelle, die Spitze leicht geknickt
    ab = len(b.v)
    b.aus(LACK).dreh([(-.006, .0740), (-.004, .0800), (.012, .0805), (.016, .0755)], ton(rot, -.22), 12)
    b.dreh([(.014, .0745), (.030, .0690), (.045, .0610), (.052, .0615), (.075, .0480), (.085, .0440), (.092, .0445), (.115, .0305), (.140, .0205), (.147, .0208), (.165, .0110), (.186, .0015)], rot, 12, welle=lambda w, z: 1 + .045 * math.sin(w * 3 + z * 70))
    r = halbmesser([(.014, .0745), (.045, .061), (.092, .0445), (.140, .0205), (.186, .0015)])
    b.aus(STOFF).wickel([(-.015, .040), (.013, .043), (.012, .066), (-.013, .063)], r, 12, '#e8a02a', -120, .0040)
    for i in range(5):
        for h in (.041, .064):
            b.wickel([(-.012 + i * .006, h - .003), (-.011 + i * .006, h - .003), (-.010 + i * .006, h + .003), (-.011 + i * .006, h + .003)], r, 12, '#fff4d8', -120, .0044)
    b.lege(ab, R=dreh_um('X', 5), m=sp(0, .292, -.002))
    # Abgeplatzter Lack zeigt den Ton
    b.aus(PUTZ)
    for w, h, g in ((200, .150, .012), (300, .185, .008), (20, .070, .014)):
        b.wickel(kreis(g, 6, w, g * .7), lambda z: .0925 if z < .16 else .078, 12, '#c89a78', w, .001, h)
    # Von hinten, so hat ihn Fistus vor sich: aufgesetzter Flicken mit Stichen und ein Preisschild
    r = lambda z: .0912
    b.aus(STOFF).wickel([(-.020, .136), (.016, .139), (.018, .172), (-.018, .169)], r, 12, '#5f8ae0', 84, .0006)
    for i in range(3):
        b.wickel([(-.014 + i * .012, .132), (-.012 + i * .012, .132), (-.011 + i * .012, .142), (-.013 + i * .012, .142)], r, 12, '#fff4d8', 84, .0012)
    b.aus(LACK).wickel([(-.018, .060), (.018, .056), (.020, .084), (-.016, .088)], r, 12, '#ffd34d', 100, .0006)
    b.wickel([(-.010, .066), (.012, .064), (.012, .070), (-.010, .072)], r, 12, '#c4262c', 100, .0012)


def klappstuhl(b):
    """Campingstuhl zusammengeklappt: Rohrbögen, Nieten, Gelenke, Stoff mit Säumen, Nähten, Streifen und Loch"""
    rahmen, stoff_, creme = '#8a929c', '#2f7a8a', '#e0d8c0'
    b.aus(METALL)
    ecken = lambda x, z, u, o, r: bogen([sp(-x, u, z), sp(-x, o - r, z)], 1)[:1] + [sp(-x, u + .10, z), sp(-x, o - r, z), sp(-x + r * .3, o - r * .3, z), sp(-x + r, o, z), sp(0, o, z), sp(x - r, o, z), sp(x - r * .3, o - r * .3, z), sp(x, o - r, z), sp(x, u + .10, z), sp(x, u, z)]
    b.rohr(ecken(.19, 0, .0, .86, .035), .013, rahmen, 9)
    b.rohr(ecken(.165, .035, .04, .62, .030), .012, ton(rahmen, .12), 9)
    b.rohr([sp(-.19, .05, 0), sp(.19, .05, 0)], .011, rahmen, 9)
    b.rohr([sp(-.165, .075, .035), sp(.165, .075, .035)], .010, ton(rahmen, .12), 9)
    for s in (-1, 1):
        # Gelenk aus Lasche, Unterlegscheibe und Schraube
        R = AUFRECHT @ dreh_um('Y', 90)
        b.aus(METALL).scheibe([(-.014, -.055), (.014, -.055), (.018, 0), (.014, .055), (-.014, .055), (-.018, 0)], .006, '#5a6068', sp(s * .1785 - .003, .42, .018), R, .0015)
        schraube(b, sp(s * .205, .42, .0), (s, 0, 0), .013)
        schraube(b, sp(s * .180, .42, .035), (s, 0, 0), .010)
        for h in (.05, .845):
            schraube(b, sp(s * .203, h if h < .5 else .80, 0), (s, 0, 0), .007, '#aab2bc', False)
        # Stopfen mit Rillen
        b.aus(GUMMI).dreh([(-.012, .0165), (-.009, .0185), (0, .0185), (.002, .0170), (.006, .0170), (.008, .0185), (.018, .0180), (.020, .0145)], '#24242a', 10, m=sp(s * .19, 0, 0))
        b.dreh([(.028, .0150), (.031, .0170), (.052, .0165), (.055, .0130)], '#24242a', 10, m=sp(s * .165, 0, .035))
    # Lehne und Sitz: Stoff wellt sich, die Ränder sind umgenäht
    def tuch(x, u, o, z, dick, streifen, welle):
        n, m = 12, 7
        feld = [[sp(-x + 2 * x * i / n, u + (o - u) * j / m, z + welle * math.sin(math.pi * i / n) * math.sin(math.pi * j / m) + .0015 * ((i * 3 + j) % 2)) for j in range(m + 1)] for i in range(n + 1)]
        for v in (1, -1):
            for i in range(n):
                c = creme if i in streifen else stoff_
                for j in range(m):
                    q = [feld[i][j], feld[i + 1][j], feld[i + 1][j + 1], feld[i][j + 1]]
                    b.aus(STOFF).blatt([p + sp(0, 0, v * dick / 2) for p in q], sp(0, 0, v), c if v > 0 else ton(c, -.12))
        for h in (u, o):
            b.rohr([p + sp(0, 0, 0) for p in (feld[i][0 if h == u else m] for i in range(0, n + 1, 2))], dick * .75, ton(stoff_, -.25), 6)
        for i in range(17):
            for h in (u + .020, o - .020):
                xx = -x * .94 + 1.88 * x * i / 16
                b.aufdruck([(-.0045, -.0011), (.0045, -.0011), (.0045, .0011), (-.0045, .0011)], sp(xx, h, z + dick / 2 + .0024 + abs(welle) * .55 * math.sin(math.pi * (xx + x) / (2 * x)) * .5), AUFRECHT, creme, .0006)
    tuch(.180, .62, .82, .004, .016, (2, 5, 6, 9), .012)
    tuch(.160, .20, .54, .036, .016, (2, 5, 6, 9), .014)
    for s in (-1, 1):
        for h in (.64, .80):
            b.aus(STOFF).rohr([sp(s * .182 + math.cos(TAU_ * i / 9) * .0165 * 1, h, math.sin(TAU_ * i / 9) * .0165) for i in range(9)], .0050, ton(stoff_, -.2), 5, zu=True)
    # Preisschild, Brandloch, Getränkerand
    m = sp(.09, .69, .026)
    R = AUFRECHT @ dreh_um('Z', -12)
    b.aus(PUTZ).scheibe(eckig(.045, .030, .006), .0018, '#e8c84a', m, R, .0005)
    b.aufdruck(kreis(.0045, 8), m + R @ Vector((-.035, .018, .0018)), R, '#5a4a1a')
    for i, w in enumerate((.050, .036)):
        b.aufdruck([(-w / 2, -.004 - i * .011), (w / 2, -.004 - i * .011), (w / 2, .002 - i * .011), (-w / 2, .002 - i * .011)], m + R @ Z * .0018, R, '#c4262c')
    b.aus(STOFF).aufdruck(kreis(.013, 9), sp(-.055, .30, .0555), AUFRECHT, '#1c1a1c', .0004)
    b.aufdruck(kreis(.018, 9, .3), sp(-.055, .30, .0550), AUFRECHT, '#6a4a34', .0004)


def barhocker(b):
    """Barhocker: gedrechselte Beine, Fußring aus Messing mit Schellen, Polster mit Knöpfen, Nägeln und Riss"""
    holz, messing, rot = '#7a4a2c', '#a8803a', '#a02838'
    for i in range(4):
        w = math.pi / 4 + i * math.pi / 2
        u, o = Vector((math.cos(w) * .17, math.sin(w) * .17, 0)), Vector((math.cos(w) * .095, math.sin(w) * .095, .60))
        b.aus(HOLZ)
        lagen = [(0, .0150), (.035, .0165), (.06, .0190), (.075, .0150), (.10, .0165), (.30, .0185), (.33, .0225), (.36, .0165), (.39, .0215), (.42, .0170), (.72, .0190), (.78, .0225), (.82, .0180), (1, .0190)]
        b.rohr([u.lerp(o, t) for t, _ in lagen], [r for _, r in lagen], [holz, holz, ton(holz, .15), holz] * 4, 9)
        b.aus(GUMMI).dreh([(-.002, .0150), (.002, .0180), (.014, .0175)], '#24242a', 9, m=u)
        # Maserung
        for j in range(4):
            q, a = u.lerp(o, .46 + j * .06), w + j * 1.3
            d = Vector((math.cos(a), math.sin(a), 0))
            t = d.cross(Z) * .0012
            b.aus(HOLZ).blatt([q + d * .0190 - t, q + d * .0190 + t, q + d * .0186 + t * .3 + Z * .045, q + d * .0186 - t * .3 + Z * .045], d, ton(holz, -.35))
        b.aus(METALL).dreh([(-.010, .0195), (-.008, .0225), (.008, .0225), (.010, .0195)], messing, 9, m=u.lerp(o, .3667), R=richte(o - u))
    b.aus(METALL).rohr([(math.cos(TAU_ * i / 24) * .146, math.sin(TAU_ * i / 24) * .146, .220) for i in range(24)], .0110, messing, 8, zu=True)
    # Querstreben im Kreuz
    b.aus(HOLZ)
    for w in (math.pi / 4, 3 * math.pi / 4):
        d = Vector((math.cos(w), math.sin(w), 0))
        b.rohr([d * -.112 + Z * (.47 + w * .004), d * -.05 + Z * (.47 + w * .004), d * .05 + Z * (.47 + w * .004), d * .112 + Z * (.47 + w * .004)], [.009, .012, .012, .009], ton(holz, -.12), 8)
    # Sitz: Holzteller, Polster mit Falten und Mittelknopf
    b.dreh([(.584, .120), (.590, .150), (.602, .158), (.606, .150)], ton(holz, -.1), 20)
    b.aus(LEDER)
    b.dreh([(.602, .160), (.612, .171), (.628, .1735), (.646, .1700), (.660, .1560), (.670, .1330), (.6745, .1000), (.6745, .0600), (.670, .0300), (.660, .0140), (.658, .0060)], rot, 20,
           welle=lambda w, z: 1 + (.030 if math.sin(w * 10) > 0 else -.012) * (z > .655) * (z < .674))
    b.aus(METALL).dreh([(.655, .0125), (.664, .0125), (.667, .0060)], '#d8a83a', 9)
    b.dreh([(.606, .1735), (.608, .1752), (.619, .1752), (.621, .1735)], '#d8a83a', 20, oben=False, unten=False)
    for i in range(20):
        w = TAU_ * i / 20
        b.kugel((math.cos(w) * .1742, math.sin(w) * .1742, .6135), .0052, '#f0cc70', None, 6, 4)
    # Kaugummi, Brandfleck, Riss mit Schaumstoff
    b.aus(NASS).klumpen(sp(.07, .680, .05), .0165, '#e8a0b8', 8, 5, .15, (1.2, 1, .5))
    b.aus(LEDER).blatt([Vector((-.055 + x, .020 + y, .6755)) for x, y in kreis(.010, 8)], Z, '#2a1014')
    b.blatt([Vector(p) for p in ((-.030, -.105, .6758), (.018, -.112, .6758), (.045, -.098, .6765), (.020, -.090, .6772), (-.012, -.096, .6772))], Z, '#5a1420')
    for i in range(5):
        b.aus(STOFF).klumpen((-.018 + i * .012, -.102 + .003 * (i % 2), .6735), .0068, '#ecd88a', 6, 4, .2, (1.2, .8, .7))


def loescher(b):
    """Feuerlöscher: Schweißnaht, Bügel, Hebel mit Splint und Plombe, Manometer mit Zeiger, Schlauch in der Halterung, Bildfelder"""
    rot, n = '#c81e22', 18
    delle = lambda w, z: 1 - .09 * max(0.0, 1 - abs((w - .4 + math.pi) % TAU_ - math.pi) / .5) * max(0.0, 1 - abs(z - .26) / .045)
    b.aus(LACK).dreh([(.0, .0630, '#24242a'), (.003, .0705, '#24242a'), (.016, .0725, '#24242a'), (.018, .0700, '#24242a'), (.020, .0735, rot), (.030, .0740, rot), (.293, .0740, rot), (.296, .0752, ton(rot, .12)), (.301, .0752, ton(rot, .12)), (.304, .0738, rot), (.322, .0690, rot), (.338, .0590, rot), (.350, .0440, rot), (.357, .0290, rot), (.362, .0250, rot)], rot, n, welle=delle)
    b.aus(METALL).dreh([(.360, .0245), (.363, .0275), (.374, .0275), (.377, .0245), (.386, .0235)], '#8a9098', 12)
    # Bauchbinde mit Schrift und vier Bildfeldern
    b.aus(PUTZ).dreh([(.095, .0741), (.0958, .0752), (.2442, .0752), (.245, .0741)], '#f0e8d8', n, oben=False, unten=False)
    r = .0752
    for m in (-90, 90):
        w = lambda pts, c, hub=.0005: b.wickel(pts, r, n, c, m, hub)
        w([(-.052, .212), (.052, .212), (.052, .238), (-.052, .238)], rot)
        for i in range(8):
            h = .010 + .003 * ((i * 5) % 3)
            w([(-.044 + i * .0115, .218), (-.037 + i * .0115, .218), (-.037 + i * .0115, .218 + h), (-.044 + i * .0115, .218 + h)], '#f0e8d8', .0009)
        for i, c in enumerate(('#c81e22', '#e8a02a', '#2f6ab0')):
            x = -.034 + i * .034
            w([(x - .0145, .150), (x + .0145, .150), (x + .0145, .204), (x - .0145, .204)], c)
            w([(x - .0125, .152), (x + .0125, .152), (x + .0125, .180), (x - .0125, .180)], '#fff8ea', .0008)
            # Strichmännchen: ziehen, zielen, drücken
            w([(x + a, .175 + d) for a, d in kreis(.0028, 7)], '#24242a', .0011)
            w([(x - .0022, .158), (x + .0022, .158), (x + .0030, .172), (x - .0030, .172)], '#24242a', .0011)
            w([(x + .0010, .168), (x + .0095, .160 + i * .004), (x + .0095, .163 + i * .004), (x + .0010, .1712)], '#24242a', .0011)
            w([(x - .0040, .152), (x - .0016, .152), (x, .160), (x - .0018, .160)], '#24242a', .0011)
            w([(x + .0040, .152), (x + .0016, .152), (x, .160), (x + .0018, .160)][::-1], '#24242a', .0011)
            w([(x - .0090, .184), (x + .0090, .184), (x + .0090, .187), (x - .0090, .187)], '#fff8ea', .0008)
            w([(x - .0040, .193), (x + .0040, .193), (x + .0040, .200), (x - .0040, .200)], '#fff8ea', .0008)
        b.zeilen([.090, .078, .086, .060, .082], .0030, .0072, r, n, '#5a5a62', m, .139)
    # Ventil, Griff und Hebel, Splint mit Ring und Plombe
    b.aus(METALL).klotz(sp(0, .400, 0), (.046, .046, .032), '#4a4e58', .007)
    b.scheibe([(-.040, -.012), (.030, -.012), (.085, -.018), (.112, -.012), (.110, .012), (.085, .018), (.030, .012), (-.040, .012)], .0055, '#2a2c34', sp(0, .418, 0), dreh_um('Z', -90) @ dreh_um('Y', 0), .0015)
    R = dreh_um('Z', -90) @ dreh_um('Y', -10)
    b.aus(LACK).scheibe([(-.028, -.010), (.030, -.013), (.090, -.018), (.120, -.011), (.122, .011), (.090, .018), (.030, .013), (-.028, .010)], .0060, rot, sp(0, .432, 0), R, .0018, ton(rot, -.15))
    for i in range(5):
        b.klotz(sp(0, .432, 0) + R @ Vector((.060 + i * .011, 0, .0068)), (.0035, .024, .0022), ton(rot, -.35), .0006, R)
    for s in (1, -1):
        b.aus(METALL).klotz(sp(s * .015, .425, -.012), (.004, .030, .034), '#8a9098', .0012)
        schraube(b, sp(s * .017, .430, -.012), (s, 0, 0), .0055)
    b.rohr([sp(-.030, .4255, .012), sp(.034, .4255, .012)], .0022, '#e8b84a', 6)
    b.rohr([sp(-.030, .4255, .012) + sp(-.011 + math.cos(TAU_ * i / 10) * .011, math.sin(TAU_ * i / 10) * .011, 0) for i in range(10)], .0017, '#e8b84a', 5, zu=True)
    b.aus(LACK).rohr(bogen([sp(.032, .425, .012), sp(.038, .414, .020), sp(.032, .402, .026)], 2), .0011, '#2f6ab0', 4)
    b.klotz(sp(.031, .397, .028), (.010, .004, .012), '#2f6ab0', .0015)
    # Manometer zur Seite
    R = dreh_um('Y', -90)
    m = sp(-.022, .399, 0)
    b.aus(METALL).dreh([(0, .010), (.006, .010), (.007, .0180), (.0150, .0190), (.0165, .0180), (.0150, .0165)], '#c8a24a', 14, m=m, R=R)
    m = m + R @ Z * .0151
    b.aus(PUTZ).aufdruck(kreis(.0163, 14), m, R, '#f4f0e4', .0001)
    for a, e, c in ((-2.2, -.9, '#c81e22'), (-.9, .7, '#3f9a4a'), (.7, 2.2, '#c81e22')):
        for i in range(3):
            w0, w1 = a + (e - a) * i / 3, a + (e - a) * (i + 1) / 3
            b.aufdruck([(math.cos(w) * q, math.sin(w) * q) for w, q in ((w0, .0095), (w0, .0145), (w1, .0145), (w1, .0095))], m, R, c, .0004)
    b.aufdruck([(-.0014, -.0010), (.0125, -.0002), (.0125, .0002), (-.0014, .0010)], m, R, '#1a1a20', .0008)
    # Schlauch mit Tülle, Halteclip und Schaumdüse
    weg = bogen([sp(.004, .396, -.020), sp(.022, .404, -.056), sp(.060, .392, -.070), sp(.094, .340, -.050), sp(.100, .260, -.018), sp(.098, .190, .006), sp(.092, .130, .018)], 3)
    b.aus(METALL).rohr([weg[0], weg[1]], [.0150, .0135], '#c8ccd4', 9)
    b.aus(GUMMI).rohr(weg, [.0105 + .0010 * (i % 2) for i in range(len(weg))], ['#1e1e24', '#2a2a32'], 9)
    b.aus(METALL).rohr([sp(.070, .230, 0), sp(.092, .230, -.012), sp(.112, .230, -.010)], .0045, '#8a9098', 5)
    b.rohr([sp(.099, .230, -.006) + Vector((math.cos(TAU_ * i / 9) * .0140, math.sin(TAU_ * i / 9) * .0140, 0)) for i in range(9)], .0026, '#8a9098', 5, zu=True)
    b.aus(GUMMI).dreh([(-.004, .0125), (.004, .0140), (.010, .0125), (.026, .0165), (.058, .0220), (.062, .0230), (.066, .0215), (.060, .0185), (.030, .0125)], '#1e1e24', 11, m=sp(.090, .128, .02), R=dreh_um('X', 180))
    # Schaumreste an der Düse, Kratzer am Bauch
    for i in range(6):
        b.aus(NASS).klumpen(sp(.090 + math.cos(i * 1.1) * .016, .0660 - .003 * (i % 2), .020 + math.sin(i * 1.1) * .016), .0070, '#f2f6fa', 6, 4, .2)
    for i in range(9):
        z = b.z.uniform(.03, .09) if i % 2 else b.z.uniform(.25, .285)
        b.aus(METALL).wickel([(-.010, 0), (-.009, .0010), (.012, .0060), (.011, .0044)], .0740, n, '#e8a0a0', b.z.uniform(0, 360), .0005, z)


def fisch(b):
    """Tiefgefrorener Fisch, er hält ihn am Schwanz: Schuppen, Kiemen, Maul mit Zähnen, Flossen mit Strahlen, Reif, Preisschild"""
    haut, bauch = '#7a96a8', '#d8dcd8'
    ringe = [(.050, .016), (.075, .024), (.120, .040), (.170, .054), (.220, .066), (.280, .0745), (.340, .078), (.395, .0755), (.440, .070), (.490, .059), (.530, .046), (.560, .033)]
    n = 16
    b.aus(LACK)
    reihen = [[sp(math.cos(TAU_ * j / n) * r, h, math.sin(TAU_ * j / n) * r * .48) for j in range(n)] for h, r in ringe]
    idx = [[b._punkt(q, None) for q in r] for r in reihen]
    for i in range(len(idx) - 1):
        for j in range(n):
            hell = math.cos(TAU_ * (j + .5) / n)
            c = bauch if hell > .45 else (ton(haut, .22) if hell > .1 else ton(haut, -.10 - .10 * ((i + j) % 2) if hell < -.6 else .06 * ((i + j) % 2)))
            b._flaeche([idx[i][j], idx[i][(j + 1) % n], idx[i + 1][(j + 1) % n], idx[i + 1][j]], c, 'Farbe')
    b._flaeche(idx[0][::-1], haut, 'Farbe')
    b._flaeche(idx[-1], '#c86a64', 'Farbe')
    # Maul offen, Lippen und Zähnchen
    lippe = [sp(math.cos(TAU_ * j / 12) * .034, .562 + .006 * abs(math.sin(TAU_ * j / 12)) - .004, math.sin(TAU_ * j / 12) * .0180) for j in range(12)]
    b.rohr(lippe, .0062, ton(haut, .15), 6, zu=True)
    b.aus(NASS).blatt([q + (sp(0, .562, 0) - q) * .22 + sp(0, .002, 0) for q in lippe], (0, 0, 1), '#5a1a1e')
    for j in range(8):
        w = TAU_ * (j + .5) / 8
        b.aus(PUTZ).zacke(sp(math.cos(w) * .027, .562, math.sin(w) * .0130), sp(-math.cos(w) * .5, 1, -math.sin(w) * .4), .0034, .013, '#f4f0e4', n=4)
    b.aus(LACK)
    zu = lambda x, h: math.sqrt(max(.02, 1 - (x / max(.01, halbmesser(ringe)(h))) ** 2)) * halbmesser(ringe)(h) * .48
    for s in (-1, 1):
        R = Matrix((X * s, Z, Y * -s)).transposed()
        # Schuppen in Reihen, jede steht ein wenig ab
        for i in range(9):
            for j in range(4 + (i % 2)):
                h, x = .150 + i * .030, -.036 + j * .019 + (.0095 if i % 2 else 0)
                if abs(x) > halbmesser(ringe)(h) * .82:
                    continue
                z = zu(x, h)
                g = .0115
                o_ = lambda a, d, hub: sp(x + a, h + d, s * (zu(x + a, h + d) + hub))
                c = ton(haut, .14 if (i + j) % 2 else .02) if x < .012 else ton(bauch, -.05 * (j % 2))
                b.blatt([o_(-g * .8, g * .55, .0006), o_(g * .8, g * .55, .0006), o_(g * .7, -g * .35, .0024), o_(0, -g * .95, .0034), o_(-g * .7, -g * .35, .0024)], sp(0, 0, s), c)
        # Kiemendeckel, Auge mit Ring, Glanz, Seitenlinie
        for k in range(3):
            p = [sp(.030 - .060 * t, .462 - .020 * math.sin(math.pi * t) - k * .008, s * (zu(.030 - .060 * t, .455 - k * .008) + .0022)) for t in (0, .25, .5, .75, 1)]
            b.rohr(p, [.0010, .0030, .0034, .0030, .0010], ('#c86a64', ton(haut, -.25), ton(haut, -.1))[k], 5)
        a = sp(-.012, .518, s * .0215)
        b.kugel(a, .0165, '#e8c060', None, 10, 6, skal=(1, .45, 1))
        b.kugel(a + sp(0, 0, s * .0030), .0140, '#f4f0e4', None, 10, 6, skal=(1, .55, 1))
        b.kugel(a + sp(0, .001, s * .0072), .0078, '#15151a', None, 8, 5, skal=(1, .5, 1))
        b.kugel(a + sp(.003, .005, s * .0106), .0022, '#ffffff', None, 5, 3)
        b.rohr([sp(-.008 + .004 * math.sin(i), .12 + i * .042, s * (zu(-.008, .12 + i * .042) + .0012)) for i in range(8)], .0014, ton(haut, -.35), 4)
        # Brustflosse mit Strahlen
        m = sp(.010, .400, s * (zu(.010, .400)))
        strahl = [m + sp(.030 * math.sin(t) + .004, -.062 * math.cos(t), s * .016) for t in (-.5, -.15, .2, .55, .9)]
        for p, q in zip(strahl, strahl[1:]):
            for v in (1, -1):
                b.blatt([m + sp(0, 0, v * .0005), p + sp(0, 0, v * .0005), (p + q) / 2 + (m - p) * .14 + sp(0, 0, v * .0005), q + sp(0, 0, v * .0005)], sp(0, 0, v), ton(haut, -.22))
        for p in strahl:
            b.rohr([m, p], [.0024, .0006], ton(haut, -.42), 4)
    # Schwanz, Rücken- und Afterflosse: gezackt, mit Strahlen
    def flosse(wurzel, rand, dick=.008):
        um = list(wurzel) + list(rand)
        b.aus(LACK).scheibe(um, dick, ton(haut, -.28), sp(0, 0, -dick / 2), AUFRECHT, .0015, ton(haut, -.4))
        for i, e in enumerate(rand[::2]):
            t = i / max(1, len(rand[::2]) - 1)
            a = Vector(wurzel[-1]).lerp(Vector(wurzel[0]), t)
            for s in (1, -1):
                b.rohr([sp(a.x, a.y, s * dick * .5), sp(a.x + (e[0] - a.x) * .9, a.y + (e[1] - a.y) * .9, s * dick * .45)], [.0026, .0007], ton(haut, -.45), 4)
    for s in (-1, 1):
        flosse([(0, .072), (s * .002, .010)][::1], [(s * .022, -.006), (s * .036, -.012), (s * .046, -.006), (s * .062, -.024), (s * .066, -.014), (s * .085, -.035), (s * .070, .004), (s * .062, .010), (s * .048, .030), (s * .036, .036)], .012)
    flosse([(-.074, .390), (-.050, .200)], [(-.092, .226), (-.096, .240), (-.116, .262), (-.108, .274), (-.118, .296), (-.104, .306), (-.104, .334), (-.090, .342), (-.088, .372)])
    flosse([(.050, .170), (.070, .275)], [(.082, .262), (.084, .250), (.102, .232), (.098, .220), (.108, .200), (.086, .196), (.074, .180)])
    # Reif und Eiskristalle
    b.aus(NASS)
    for i in range(34):
        h, x = b.z.uniform(.10, .50), b.z.uniform(-.8, .8)
        x *= halbmesser(ringe)(h)
        s = 1 if i % 2 else -1
        m = sp(x, h, s * zu(x, h))
        if i % 3:
            b.klumpen(m, b.z.uniform(.004, .0085), ('#eaf6ff', '#ffffff')[i % 2], 5, 3, .3, (1, .6, 1))
        else:
            b.zacke(m, sp(b.z.uniform(-.6, .6), b.z.uniform(-.6, .6), s), .0034, b.z.uniform(.007, .014), '#d8f0ff', n=4)
    for x in (.030, .046, .058):
        b.zacke(sp(x, .30 - x, 0) + X * .012, (1, 0, -.6), .0040, .022, '#d8f0ff', n=5)
    # Schildchen an der Kieme
    b.aus(STOFF).rohr([sp(-.030, .452, .026), sp(-.040, .436, .040), sp(-.034, .420, .042)], .0011, '#c8b080', 4)
    R = AUFRECHT @ dreh_um('Z', 12)
    b.aus(PUTZ).scheibe([(-.013, -.034), (.013, -.034), (.013, -.006), (.007, .002), (-.007, .002), (-.013, -.006)], .0014, '#f4ecdc', sp(-.034, .416, .0405), R, .0003)
    for i in range(3):
        b.aufdruck([(-.009, -.012 - i * .007), (.009 - i * .003, -.012 - i * .007), (.009 - i * .003, -.0095 - i * .007), (-.009, -.0095 - i * .007)], sp(-.034, .416, .0419), R, '#c4262c' if i == 0 else '#4a4a52')


def pfanne(b):
    """Gusspfanne: Holzgriff mit Nieten und Aufhängeöse, Boden mit Ringen und Brandkruste, Ausgießer, Spiegelei mit Speck"""
    eisen = '#2c2f36'
    b.aus(HOLZ).rohr([(0, 0, z) for z in (0, .004, .014, .045, .080, .120, .150, .165, .170)], [.0100, .0145, .0172, .0158, .0172, .0150, .0142, .0130, .0100], ['#3a2418', '#4a2e1e'], 10)
    for i in range(12):
        w = i * 2.4
        d = Vector((math.cos(w), math.sin(w), 0))
        t = d.cross(Z) * .0010
        z = .020 + (i % 5) * .025
        b.blatt([d * .0172 + Z * z - t, d * .0172 + Z * z + t, d * .0170 + Z * (z + .024) + t * .3, d * .0170 + Z * (z + .024) - t * .3], d, '#1e120c')
    b.aus(METALL).rohr([sp(math.cos(TAU_ * i / 9) * .010, -.006 + math.sin(TAU_ * i / 9) * .010, 0) for i in range(9)], .0024, '#6a6e78', 5, zu=True)
    for h in (.050, .110):
        for s in (1, -1):
            schraube(b, sp(0, h, s * .0155), sp(0, 0, s), .0062, '#c8a24a', False)
    # Steg zur Pfanne
    b.aus(METALL).scheibe([(-.0130, .150), (.0130, .150), (.0100, .200), (.0140, .245), (.0280, .272), (-.0280, .272), (-.0140, .245), (-.0100, .200)], .012, '#3c4048', sp(0, 0, -.006), AUFRECHT, .003)
    b.dreh([(.148, .0165), (.150, .0185), (.158, .0185), (.160, .0160)], '#8a9098', 10)
    # Körper mit dickem Rand, außen Schwünge vom Guss
    n, mitte = 26, sp(0, .40, 0)
    guss = lambda w, z: 1 + (.055 * max(0.0, 1 - abs(math.sin(w)) / .22) * (z > .010))
    b.dreh([(-.022, .1020, '#24262c'), (-.021, .1150, eisen), (-.016, .1240, eisen), (.004, .1360, eisen), (.016, .1430, eisen), (.0185, .1462, '#4a4e58'), (.0220, .1462, '#4a4e58'), (.0225, .1420, '#3a3d46'), (.0160, .1380, '#3a3d46'), (.0000, .1290, '#3a3d46'), (-.0110, .1180, '#30333a'), (-.0140, .1040, '#4a4e58'), (-.0140, .0300, '#4a4e58')],
           eisen, n, m=mitte, R=AUFRECHT, welle=guss)
    R2 = Matrix((-X, Z, Y)).transposed()
    for r in (.092, .066, .040):
        b.rohr([mitte + sp(math.cos(TAU_ * i / 18) * r, math.sin(TAU_ * i / 18) * r, -.0222) for i in range(18)], .0018, '#3c4048', 4, zu=True)
    for i in range(12):
        w, r = i * 2.4, .10 * math.sqrt((i + .5) / 12)
        b.aus(PUTZ).aufdruck(kreis(b.z.uniform(.006, .014), 6, i, .007), mitte + sp(math.cos(w) * r, math.sin(w) * r, -.0222), R2, ('#1a1412', '#3a2a20')[i % 2], .0006)
        b.aufdruck([(-.012, -.0004), (.012, .0006), (.012, .0014), (-.012, .0002)], mitte + sp(math.cos(w + 1) * r * .8, math.sin(w + 1) * r * .8, -.0138), AUFRECHT @ dreh_um('Z', i * 40), '#7a808c', .0005)
    # Spiegelei: krauser brauner Rand, Eiweiß mit Blasen, Dotter mit Riss, Speck
    m = sp(.030, .425, -.0135)
    kraus = lambda w, z: 1 + .14 * math.sin(w * 3 + 1) + .06 * math.sin(w * 7)
    b.aus(LACK).dreh([(0, .0560, '#a86a30'), (.0030, .0590, '#c88a48'), (.0055, .0540, '#f4efe0'), (.0065, .0400, '#fffaf0'), (.0100, .0260, '#fffaf0'), (.0120, .0150, '#fffaf0')], '#f4efe0', 18, m=m, R=AUFRECHT, welle=kraus)
    b.aus(NASS).dreh([(.0100, .0190), (.0150, .0185), (.0200, .0145), (.0230, .0080), (.0240, .0030)], '#f0a82a', 12, m=m + sp(.004, .004, 0), R=AUFRECHT)
    b.rohr(bogen([m + sp(.018, -.004, .017), m + sp(.032, -.022, .012), m + sp(.036, -.048, .010)], 2), [.0045, .0055, .0050, .0048, .0065], '#f0a82a', 6)
    b.blatt([m + sp(x, y, .0243) for x, y in ((-.004, .010), (.002, .013), (-.001, .007))], sp(0, 0, 1), '#fff0c0')
    for i in range(9):
        w = i * .7
        b.aus(LACK).klumpen(m + sp(math.cos(w) * .040, math.sin(w) * .040, .0065), .0048, '#ffffff', 6, 4, .1)
    for i in range(14):
        b.aus(PUTZ).kasten(m + sp(b.z.uniform(-.045, .045), b.z.uniform(-.040, .045), .0095), (.0022, .0010, .0022), '#1a1412', rot=dreh_um('Y', i * 30))
    for s, (x, y) in enumerate(((-.055, .39), (-.040, .36))):
        for f, c in ((-.006, '#8a2a20'), (0, '#f0c8a8'), (.006, '#b83a2a')):
            p = [sp(x + f + .004 * math.sin(i * 1.3), y - .030 + i * .016, -.008 + .006 * abs(math.sin(i * 1.4))) for i in range(6)]
            for u, o in zip(p, p[1:]):
                q = sp(.0034, 0, 0)
                b.aus(LACK).blatt([u - q, u + q, o + q, o - q], sp(0, 0, 1), c).blatt([u - q - Y * -.001, o - q - Y * -.001, o + q - Y * -.001, u + q - Y * -.001], sp(0, 0, -1), ton(c, -.3))


def mopp(b):
    """Wischmopp: Stiel mit Maserung, Griffhülse und Schrammen, Klemme mit Flügelmutter, 34 verdrehte Fransen, Fundstücke"""
    holz = '#b88a50'
    b.aus(HOLZ).rohr([(.0012 * math.sin(z * 9), 0, z) for z in (.0, .004, .02, .2, .4, .6, .8, 1.02)], [.0105, .0140, .0152, .0148, .0153, .0148, .0152, .0150], [holz, holz, holz, ton(holz, -.05)] * 2, 10)
    b.aus(GUMMI).dreh([(.0, .0155), (.003, .0185), (.012, .0185)] + [(.016 + i * .010 + d, .0172 + (.0016 if d else 0)) for i in range(12) for d in (0, .005)] + [(.140, .0160)], '#24344a', 8)
    for i in range(22):
        w = i * 2.4
        d = Vector((math.cos(w), math.sin(w), 0))
        t = d.cross(Z) * .0011
        z = .17 + (i % 11) * .075
        l = .03 + .02 * (i % 3)
        b.aus(HOLZ).blatt([d * .0154 + Z * z - t, d * .0154 + Z * z + t, d * .0153 + Z * (z + l) + t * .3, d * .0153 + Z * (z + l) - t * .3], d, ton(holz, (-.35, -.25, .25)[i % 3]))
    # Klebebandwicklung an der angebrochenen Stelle
    b.aus(STOFF)
    for i in range(4):
        b.dreh([(.60 + i * .012, .0158), (.603 + i * .012, .0166), (.611 + i * .012, .0162)], ('#b8bcc4', '#a0a4ac')[i % 2], 10, R=dreh_um('X', 0), oben=False, unten=False)
    # Kopf: Kunststoffklemme mit Rippen, Schraube und Flügeln
    b.aus(LACK).dreh([(.985, .0165), (.990, .0205), (1.005, .0215), (1.010, .0190), (1.030, .0290), (1.050, .0370), (1.056, .0395), (1.064, .0395), (1.068, .0360), (1.080, .0360)], '#2f6ab0', 12)
    for i in range(12):
        w = TAU_ * (i + .5) / 12
        d = Vector((math.cos(w), math.sin(w), 0))
        b.rohr([d * .0200 + Z * 1.012, d * .0300 + Z * 1.034, d * .0372 + Z * 1.052], .0024, '#5a94d8', 4)
    schraube(b, (0, -.0290, 1.030), (0, -1, -.3), .0085)
    for s in (1, -1):
        b.aus(METALL).scheibe([(0, -.004), (.010, -.008), (.018, -.004), (.018, .004), (.010, .008), (0, .004)], .003, '#c8ccd4', (s * .003, -.0365, 1.027), Matrix((X * s, Z, Y * -s)).transposed(), .0008)
    # Fransen: verdrehte Kordeln mit aufgelösten Enden
    b.aus(STOFF)
    for i in range(32):
        w = i * 2.4
        r = .020 + .017 * ((i % 4) / 3)
        d = Vector((math.cos(w), math.sin(w), 0))
        ab = d * r + Z * 1.068
        knick = ab + d * .050 + Z * (.085 + b.z.random() * .045)
        ende = knick + d * (.050 + .010 * b.z.random()) - Z * (.05 + b.z.random() * .10)
        c = ('#7a7058', '#b8b09a', '#c8c0aa', '#a89e84')[i % 4]
        weg = bogen([ab, ab.lerp(knick, .6) + Z * .012, knick, ende], 2)
        b.rohr(weg, [.0095 + .0018 * (j % 2) for j in range(len(weg) - 1)] + [.0110], [c, ton(c, -.16)], 5)
        t = Vector((-d.y, d.x, 0))
        for v in (-1, 1):
            b.zacke(ende, (ende - knick).normalized() + t * v * .45, .0062, .020, ton(c, .10), n=3)
    # Konfetti, Kronkorken und ein Kaugummi hängen darin
    for i in range(8):
        w = i * 2.1
        b.aus(LACK).kasten((math.cos(w) * .070, math.sin(w) * .070, 1.150 + .006 * (i % 3)), (.012, .009, .0015), ('#ff3fae', '#35e0d0', '#ffd34d', '#5fe08a')[i % 4], rot=dreh_um('X', i * 50) @ dreh_um('Y', i * 35))
    b.aus(METALL).zahnrad([(0, .0135, .0120), (.005, .0125, .0118), (.0065, .0090, .0090)], 12, '#d8a83a', m=(.058, -.052, 1.150), R=dreh_um('X', 55))


def staender(b):
    """Mikrofonständer: schwerer Fuß mit Rillen und Gummiring, Teleskop mit Klemme, Kabel, Klammer, Mikrofon mit Drahtkorb"""
    chrom, dunkel = '#c0c6d0', '#24262e'
    b.aus(METALL).dreh([(.0, .1180), (.002, .1270), (.008, .1300), (.0125, .1285), (.0140, .1180), (.0155, .1160), (.0165, .0900), (.0185, .0880), (.0195, .0560), (.0220, .0400), (.0270, .0230), (.0330, .0190), (.0400, .0170)], dunkel, 22)
    b.aus(GUMMI).dreh([(-.0005, .1220), (.0010, .1310), (.0060, .1318), (.0070, .1290)], '#121216', 22, oben=False, unten=False)
    for i in range(3):
        w = TAU_ * i / 3
        schraube(b, (math.cos(w) * .073, math.sin(w) * .073, .0185), (0, 0, 1), .0070)
    b.aus(LACK).blatt([Vector((x, -.103 + y, .0168)) for x, y in eckig(.028, .008, .002)], Z, '#ffd34d')
    for i in range(4):
        b.blatt([Vector((-.021 + i * .012 + x, -.103 + y, .0172)) for x, y in ((0, -.004), (.006, -.004), (.006, .004), (0, .004))], Z, '#24242c')
    b.aus(METALL).dreh([(.036, .0135), (.040, .0120), (.700, .0120)], chrom, 11)
    b.dreh([(.690, .0135), (.694, .0190), (.704, .0195)] + [(.706 + i * .006 + d, .0195 if d else .0178) for i in range(6) for d in (0, .003)] + [(.746, .0195), (.752, .0165), (.758, .0100)], dunkel, 12)
    # Knebel der Klemme
    b.rohr([(.016, 0, .722), (.030, 0, .722)], .0045, chrom, 7)
    b.aus(LACK).scheibe([(-.012, -.006), (0, -.009), (.012, -.006), (.012, .006), (0, .009), (-.012, .006)], .007, dunkel, (.028, 0, .722), dreh_um('Y', 90), .002)
    b.aus(METALL).dreh([(.750, .0080), (1.128, .0080)], chrom, 10)
    # Kratzer, Klebeband mit Setliste
    for i in range(10):
        w = 137 * i
        b.wickel([(-.0006, 0), (.0006, 0), (.0014, .030), (.0004, .030)], .0120, 11, '#6a707c', w, .0003, .08 + i * .055)
    b.aus(STOFF).dreh([(.40, .0121), (.401, .0130), (.424, .0130), (.425, .0121)], '#ff3fae', 11, oben=False, unten=False)
    b.aus(PUTZ).scheibe([(-.026, -.045), (.026, -.045), (.026, .040), (.018, .045), (-.026, .045)], .0012, '#f4ecdc', sp(0, .412, .0135), AUFRECHT @ dreh_um('Z', 5), .0002)
    for i in range(6):
        l = (.034, .026, .038, .022, .030, .018)[i]
        b.aufdruck([(-.020, .030 - i * .012), (-.020 + l, .030 - i * .012), (-.020 + l, .034 - i * .012), (-.020, .034 - i * .012)], sp(0, .412, .0147), AUFRECHT @ dreh_um('Z', 5), '#c4262c' if i == 4 else '#2a2a34')
    # Klammer und Gelenk
    b.aus(GUMMI).klotz((0, 0, 1.135), (.020, .016, .022), '#1a1a20', .004)
    schraube(b, (.010, 0, 1.135), (1, 0, 0), .0070)
    b.dreh([(1.146, .0150), (1.150, .0195), (1.176, .0205), (1.180, .0165)], '#1a1a20', 12)
    # Mikrofon: Schaft mit Ring und Schalter, Korb als Drahtgeflecht
    b.aus(METALL).dreh([(1.150, .0130), (1.158, .0148), (1.250, .0195), (1.268, .0225), (1.274, .0280), (1.281, .0290)], '#2a2c34', 14)
    b.aus(LACK).klotz((0, -.0200, 1.215), (.008, .004, .018), '#c8ccd4', .001)
    b.klotz((0, -.0222, 1.219), (.005, .003, .006), '#c4262c', .0008)
    m = Vector((0, 0, 1.305))
    b.aus(METALL).kugel(m, .0335, '#5a606c', None, 14, 9)
    for i in range(12):
        w = TAU_ * i / 12
        d = Vector((math.cos(w), math.sin(w), 0))
        b.rohr([m + (d * math.sin(t) + Z * math.cos(t)) * .0350 for t in (.12, .55, 1.0, 1.5, 2.0, 2.5)], .0013, '#b8bec8', 3)
    for t in (.45, .85, 1.95, 2.35):
        r, z = math.sin(t) * .0350, math.cos(t) * .0350
        b.rohr([m + Vector((math.cos(TAU_ * i / 12) * r, math.sin(TAU_ * i / 12) * r, z)) for i in range(12)], .0013, '#b8bec8', 3, zu=True)
    b.dreh([(1.2925, .0345), (1.2940, .0375), (1.3045, .0375), (1.3060, .0345)], '#d8a83a', 16, oben=False, unten=False)
    # Kabel wickelt sich um die Stange
    weg = [Vector((0, .006, 1.152)), Vector((0, .034, 1.13))] + [Vector((math.cos(i * .9 + 1.5) * .0165, math.sin(i * .9 + 1.5) * .0165, 1.09 - i * .036)) for i in range(28)] + [Vector((.05, .02, .045)), Vector((.08, .05, .022))]
    b.aus(GUMMI).rohr(weg, .0036, '#17171c', 5)


def gitarre(b):
    """E-Gitarre, er packt sie am Hals: Mechaniken, Bünde mit Punkten, Korpus mit Bindung, Tonabnehmer, Regler, Aufkleber, gerissene Saite"""
    pink, creme, hals = '#d8206a', '#f4ecdc', '#5a321c'
    # Die Kopfplatte sitzt gestaucht, dort greift die Hand
    ab = len(b.v)
    b.aus(HOLZ).scheibe([(-.018, .046), (-.026, .030), (-.032, .018), (-.031, -.058), (-.018, -.074), (-.008, -.066), (.006, -.076), (.022, -.070), (.031, -.054), (.032, .018), (.026, .030), (.018, .046)], .016, '#d8a860', sp(0, 0, -.008), AUFRECHT, .003, '#b8884a')
    b.aus(LACK).aufdruck([(-.017, -.055), (.015, -.060), (.019, -.045), (-.013, -.040)], sp(0, 0, .008), AUFRECHT, pink, .0004)
    b.aufdruck([(-.009, -.053), (.004, -.055), (.006, -.0505), (-.007, -.0485)], sp(0, 0, .008), AUFRECHT, creme, .0008)
    for i in range(6):
        s = 1 if i % 2 else -1
        h = -.034 + (i // 2) * .024
        b.aus(METALL).rohr([sp(s * .029, h, -.002), sp(s * .041, h, -.002)], .0026, '#c8ccd4', 6)
        b.scheibe([(-.007, -.0045), (.007, -.0045), (.0085, 0), (.007, .0045), (-.007, .0045), (-.0085, 0)], .006, '#e0e2e8', sp(s * .0425 - .003, h, -.002), dreh_um('Y', 90), .0015)
        b.dreh([(-.001, .0060), (.0015, .0060), (.0020, .0034), (.0100, .0030), (.0108, .0040), (.0118, .0036)], '#e0e2e8', 6, m=sp(s * .018, h, .008), R=AUFRECHT)
    b.lege(ab, s=(1, 1, .68), m=(0, 0, .0147))
    # Hals mit Griffbrett, Sattel, Bünden und Punkten
    b.aus(HOLZ).ringe([[sp(math.cos(w) * x, h, -.004 + min(0, -math.sin(w)) * d + (.006 if math.sin(w) <= 0 else 0)) for w in [TAU_ * i / 12 for i in range(12)]] for h, x, d in ((.034, .0195, .010), (.060, .0205, .0095), (.300, .0225, .0105), (.480, .0235, .012), (.530, .0235, .014))], '#c8945a')
    b.scheibe([(-.0205, .046), (.0205, .046), (.0240, .555), (-.0240, .555)], .0060, hals, sp(0, 0, .004), AUFRECHT, .0012, '#7a4a2c')
    b.aus(PUTZ).klotz(sp(0, .045, .008), (.041, .010, .006), '#f4efe4', .001)
    h = .046
    for i in range(19):
        schritt = (.62 - (h - .046) + .12) * .0561
        h += schritt
        if h > .548:
            break
        x = .0205 + (h - .046) * .0069
        b.aus(METALL).rohr([sp(-x, h, .0102), sp(x, h, .0102)], .0012, '#e0e2e8', 4)
        if i in (2, 4, 6, 8, 11, 14, 16):
            for q in ((-.008, .008) if i == 11 else (0,)):
                b.aus(LACK).aufdruck([(q + c, d) for c, d in kreis(.0034, 8)], sp(0, h - schritt / 2, .0100), AUFRECHT, '#f4efe4', .0003)
    # Korpus: runder Umriss, helle Bindung, Fase
    korpus = [(-.030, .470), (.030, .470), (.052, .448), (.076, .415), (.100, .400), (.122, .412), (.135, .440), (.133, .490), (.120, .545), (.106, .595), (.106, .640), (.126, .690), (.148, .735), (.156, .775), (.150, .835), (.128, .872), (.095, .892), (.050, .900),
              (-.050, .900), (-.095, .892), (-.128, .872), (-.150, .835), (-.156, .775), (-.148, .735), (-.126, .690), (-.106, .640), (-.108, .595), (-.124, .545), (-.138, .480), (-.150, .420), (-.146, .388), (-.128, .380), (-.105, .392), (-.075, .420), (-.050, .450)]
    b.aus(LACK).scheibe(korpus, .043, pink, sp(0, 0, -.0225), AUFRECHT, .005, ton(pink, -.18))
    p = [Vector(q) for q in korpus]
    b.rohr([sp(q.x, q.y, .0165) for q in p], .0026, creme, 4, zu=True)
    # Schlagbrett mit Fase und Schrauben
    brett = [(-.030, .548), (.030, .548), (.078, .555), (.086, .580), (.070, .625), (.076, .675), (.098, .740), (.100, .775), (.060, .800), (-.040, .802), (-.066, .780), (-.076, .720), (-.084, .665), (-.082, .600), (-.066, .555)]
    b.scheibe(brett, .0030, creme, sp(0, 0, .0205), AUFRECHT, .0010, '#2a2a30')
    for x, y in ((-.066, .570), (.072, .565), (.066, .650), (.088, .765), (-.066, .690), (-.050, .790)):
        schraube(b, sp(x, y, .0236), sp(0, 0, 1), .0040)
    # Tonabnehmer mit Polen, Brücke mit Reitern
    for h in (.600, .660, .720):
        b.aus(LACK).scheibe([(math.cos(w) * .010 + s * .030, math.sin(w) * .0095) for s, ws in ((1, (-1.57, -.8, 0, .8, 1.57)), (-1, (1.57, 2.35, 3.14, 3.93, 4.71))) for w in ws], .0065, '#24242c', sp(0, h, .0235), AUFRECHT @ dreh_um('Z', 8 if h > .7 else 0), .0012)
        for i in range(6):
            b.aus(METALL).dreh([(0, .0024), (.0012, .0020)], '#c8ccd4', 5, m=sp(-.0165 + i * .0066, h + (.003 * (i - 2.5) / 2.5 if h > .7 else 0), .0300), R=AUFRECHT)
    b.aus(METALL).scheibe(eckig(.040, .020, .003), .0040, '#c8ccd4', sp(0, .790, .0230), AUFRECHT, .0010)
    for i in range(6):
        b.klotz(sp(-.0165 + i * .0066, .785, .0305), (.0054, .007, .018), '#e0e2e8', 0)
        schraube(b, sp(-.0165 + i * .0066, .806, .0272), sp(0, 0, 1), .0022, '#8a9098', False)
    # Saiten, die hohe ist gerissen und kringelt sich
    for i in range(6):
        x = -.0165 + i * .0066
        r = .0013 - i * .00012
        s = 1 if i % 2 else -1
        a = [sp(s * .018, -.0084 + (i // 2) * .0163, .0165), sp(x * .92, .045, .0118), sp(x, .782, .0350), sp(x, .800, .0275)]
        if i < 5:
            b.aus(METALL).rohr(a, r, '#e8e8f0', 3)
        else:
            b.aus(METALL).rohr(a[:2] + [sp(x * .95, .20, .0140), sp(.030, .26, .030)] + [sp(.040 + .012 * math.cos(j * 1.1), .285 + j * .006, .034 + .012 * math.sin(j * 1.1)) for j in range(7)], .0009, '#e8e8f0', 3)
            b.rohr([sp(x, .782, .035), sp(x + .010, .740, .046), sp(x + .032, .722, .040), sp(x + .036, .742, .034)], .0009, '#e8e8f0', 3)
    # Regler mit Riffeln, Schalter, Buchse, Gurtknöpfe
    for x, y in ((.052, .705), (.070, .745), (.078, .785)):
        b.aus(LACK).zahnrad([(0, .0125, .0115), (.0085, .0110, .0100), (.0100, .0085, .0080)], 8, '#24242c', m=sp(x, y, .0232), R=AUFRECHT)
        b.aufdruck([(-.0008, .002), (.0008, .002), (.0008, .008), (-.0008, .008)], sp(x, y, .0332), AUFRECHT @ dreh_um('Z', -y * 900), '#ffffff', .0003)
    b.aus(METALL).rohr([sp(.055, .660, .0235), sp(.060, .666, .036)], [.0022, .0026], '#c8ccd4', 6)
    b.aus(LACK).kugel(sp(.0605, .667, .038), .0048, creme, None, 7, 5)
    b.aus(METALL).dreh([(0, .0115), (.003, .0105), (.003, .0060), (-.004, .0055)], '#c8ccd4', 10, m=sp(.112, .820, .0215), R=AUFRECHT)
    for x, y, d in ((0, .899, (0, 0, 1)), (-.146, .386, (-1, 0, -.5))):
        b.dreh([(-.002, .0060), (.006, .0045), (.010, .0075), (.013, .0065)], '#c8ccd4', 8, m=sp(x, y, 0), R=richte(d))
    # Aufkleber: Blitz und Totenkopf, dazu Macken im Lack bis aufs Holz
    v = lambda pts, x, y, w, c, hub: b.aufdruck(pts, sp(x, y, .0205), AUFRECHT @ dreh_um('Z', w), c, hub)
    b.aus(LACK)
    v([(-.004, .022), (.010, .022), (.003, .004), (-.010, .001)], -.108, .800, 14, '#ffd34d', .0006)
    v([(-.003, .005), (.010, .006), (-.008, -.024)], -.108, .800, 14, '#ffd34d', .0006)
    v(kreis(.018, 10), -.118, .440, 0, '#24242c', .0004)
    v([(-.010, .002), (-.007, .010), (.007, .010), (.010, .002), (.005, -.004), (-.005, -.004)], -.118, .441, 0, creme, .0008)
    v([(-.0050, -.0035), (.0050, -.0035), (.0045, -.0095), (-.0045, -.0095)], -.118, .441, 0, creme, .0009)
    for s in (1, -1):
        v([(s * .0045 + a, .0030 + c) for a, c in kreis(.0024, 6)], -.118, .441, 0, pink, .0012)
    b.aus(HOLZ)
    for x, y, g in ((.120, .862, .010), (-.140, .800, .008), (.128, .432, .007), (-.116, .868, .007), (.040, .888, .006)):
        v(kreis(g, 6, x * 40, g * .6), x, y, x * 300, '#d8a860', .0005)
    # Rückseite: Deckel und Schmutz
    R2 = Matrix((-X, Z, Y)).transposed()
    b.aus(LACK).scheibe(eckig(.045, .030, .006), .002, '#24242c', sp(-.04, .74, -.0225), R2, .0006)
    for x, y in ((-.078, .716), (-.078, .764), (-.002, .716), (-.002, .764)):
        schraube(b, sp(x, y, -.0245), sp(0, 0, -1), .0036)


ARTEN = {'huetchen': huetchen, 'zwerg': zwerg, 'klappstuhl': klappstuhl, 'barhocker': barhocker, 'loescher': loescher,
         'fisch': fisch, 'pfanne': pfanne, 'mopp': mopp, 'staender': staender, 'gitarre': gitarre}
