"""Vierzehn von der Security: jeder ein anderer Mensch, alle in Dunkel mit SECURITY auf Brust und Rücken.
Körper wie in kerle.py, Kopf, Haare, Kleidung und Kram setzt sich jeder aus Bausteinen zusammen. Bis 4.000 Dreiecke."""
import kerle
from kerle import *

WEISS_ = '#f2efe8'
GELB_ = '#e8b83a'

PROFIL_FRAU = ((.80, (.176, .118, .138)), (.93, (.176, .122, .136)), (1.05, (.150, .108, .112)), (1.17, (.156, .114, .110)), (1.29, (.186, .142, .120)), (1.38, (.198, .134, .122)), (1.45, (.186, .100, .110)), (1.485, (.140, .080, .092)), (1.51, (.092, .070, .078)))
PROFIL_FRAU_BREIT = ((.80, (.200, .140, .160)), (.93, (.208, .160, .160)), (1.05, (.194, .162, .138)), (1.17, (.192, .160, .130)), (1.29, (.210, .178, .134)), (1.38, (.216, .160, .136)), (1.45, (.198, .112, .120)), (1.485, (.150, .086, .100)), (1.51, (.100, .076, .084)))
PROFIL_LANG = ((.80, (.142, .104, .112)), (.93, (.146, .108, .110)), (1.05, (.144, .106, .104)), (1.18, (.156, .112, .110)), (1.31, (.184, .122, .118)), (1.40, (.190, .112, .118)), (1.45, (.176, .096, .106)), (1.485, (.130, .080, .090)), (1.51, (.090, .072, .078)))


def zeichen(b, ab, farbe_=WEISS_, vorn='brust', linien=True, z=1.375):
    """Der Schriftzug, an dem man sie erkennt: groß auf dem Rücken, vorn klein auf der Brust oder groß quer"""
    b.schrift('SECURITY', z, 180, .064, 9.4, .0135, farbe_, ab)
    if linien:
        b.t = .9
        for dz in (-.050, .050):
            b.linie(z + dz, 128, 232, .009, farbe_, ab, 5)
        b.t = 1.0
    if vorn == 'brust':
        b.schrift('SECURITY', z, 27, .026, 3.6, .0068, farbe_, ab + .004, luecke=.35)
    elif vorn == 'quer':
        b.schrift('SECURITY', z - .045, 0, .044, 7.0, .0105, farbe_, ab + .004)


# ---------- Kleidung ----------
def oben_shirt(b, p, col):
    shirt(b, col, .965, .004)
    zeichen(b, .014, p.get('schrift', WEISS_), p.get('vorn', 'brust'))


def oben_polo(b, p, col):
    shirt(b, col, .965, .004, kragen=False)
    zeichen(b, .014, p.get('schrift', WEISS_))
    kr = ton(col, 1.5)
    for v in (1, -1):
        for i, w in enumerate((22, 62, 104, 150)):
            q = Vector((math.sin(math.radians(v * w)) * .104, .010 - math.cos(math.radians(w)) * .094, 1.505))
            b.kasten(q, (.066, .016, .040), kr, 'UpperChest', rot=rot('x', 24, 'z', v * w), spitz=(.9, .8))
    b.linie(1.42, -3, 3, .11, ton(col, 1.35), .010, 1)
    for z in (1.40, 1.44):
        b.punkt(z, 0, .006, farbe('#d8d4cc'), 5, .014)


def oben_weste(b, p, col):
    """Schutzweste mit Taschen und Klettschild über dem Shirt"""
    shirt(b, farbe(p.get('unten', '#4a4c58')), .965, .002)
    w_ = farbe(p.get('westenfarbe', '#24262e'))
    offen = lambda z, w: 60 < abs(w) < 122 and z > 1.33
    b.tuch((1.02, 1.05, 1.13, 1.21, 1.29, 1.37, 1.44, 1.478), lambda z, w: None if offen(z, w) else w_, .026, 16, lambda z, w: .82 if z < 1.05 else 1.0, unten=False)
    for w0 in (74, -74):
        for z in (1.10, 1.20):
            b.linie(z, w0 - 14, w0 + 14, .026, ton(w_, 1.7), .034, 2)
    for z, w, br, h in ((1.105, 30, .092, .085), (1.105, -30, .092, .085), (1.235, -36, .062, .080)):
        b.platte(z, w, (br, h, .026), ton(w_, 1.45), 0, .040, (.94, .94))
        b.platte(z + h * .30, w, (br * 1.04, h * .34, .034), ton(w_, 1.9), 0, .042)
    b.platte(1.345, 0, (.200, .058, .010), ton(w_, .6), 0, .032)
    b.schrift('SECURITY', 1.345, 0, .034, 5.0, .0088, p.get('schrift', WEISS_), .042)
    b.linie(1.350, 122, 238, .090, ton(w_, .6), .032, 7)
    b.schrift('SECURITY', 1.350, 180, .056, 8.2, .0130, p.get('schrift', WEISS_), .042)


def oben_warnweste(b, p, col):
    shirt(b, col, .965, .002)
    neon = farbe('#c8cc32')
    offen = lambda z, w: 66 < abs(w) < 116 and z > 1.33
    zs = (.955, .99, 1.05, 1.095, 1.17, 1.215, 1.29, 1.37, 1.44, 1.478)
    b.tuch(zs, lambda z, w: None if offen(z, w) or abs(w) < 6 else farbe('#d4d6da') if 1.05 < z < 1.095 or 1.17 < z < 1.215 else neon, .018, 18, lambda z, w: 1.05 if dreieckig(z * 10 + abs(w) * .02) > 0 else .88, unten=False)
    for v in (1, -1):
        b.band([(z, v * 7, .022) for z in (.96, 1.10, 1.25, 1.38, 1.47)], .020, .005, ton(neon, .6))
    b.schrift('SECURITY', 1.335, 180, .064, 9.4, .0145, '#1e1e24', .032)
    b.schrift('SECURITY', 1.335, 32, .026, 3.6, .0070, '#1e1e24', .034, luecke=.35)


def oben_bomber(b, p, jacke):
    """Offene Bomberjacke über dem Shirt, Bündchen, Reißverschluss, Schrift auf dem Rücken"""
    innen = farbe(p.get('unten', '#6a6c78'))
    shirt(b, innen, .965, .002, farbe_=lambda z, w: innen if abs(w) < 52 else None)
    offen = lambda z: p.get('offen', 9) + 16 * max(0, (z - 1.05) / .45)
    weite = p.get('jackenweite', 1.0)
    dick = lambda z, w: weite * (.016 if z < .95 else weich(z, ((.95, .024), (1.02, .052), (1.25, .042), (1.42, .026), (1.5, .018)))) + (.007 * dreieckig(z * 10 + abs(w) * .02) if z > .97 else 0)
    b.tuch((.905, .945, .960, 1.04, 1.12, 1.20, 1.28, 1.36, 1.44, 1.50), lambda z, w: None if abs(w) < offen(z) else ton(jacke, 1.5 if round(w / 10) % 2 else 1.1) if z < .955 else jacke, dick, 18, lambda z, w: 1.10 if dreieckig(z * 10 + abs(w) * .02) > 0 else .86, unten=False)
    for v in (1, -1):
        pts = [(z, v * (offen(z) + 4), dick(z, 14) + .002) for z in (.910, 1.0, 1.12, 1.24, 1.36, 1.46)]
        b.band(pts, .034, .006, ton(jacke, 1.45))
        b.band([(z, w - v * 3.5, a + .004) for z, w, a in pts], .008, .006, farbe('#c9ced6'))
        strich(b, [b.auf(1.10, v * 44, dick(1.1, 44) + .007), b.auf(1.03, v * 56, dick(1.03, 56) + .007)], .012, (v * .6, -1, 0), '#c9ced6', rumpfgewicht(1.06), 1, False)
        for i in range(5):
            w = v * (42 + i * 31)
            q = Vector((math.sin(math.radians(w)) * .116, .012 - math.cos(math.radians(w)) * .102, 1.510))
            b.t = 1.0 if i % 2 else .8
            b.kasten(q, (.064, .024, .054), ton(jacke, 1.35), 'UpperChest', rot=rot('x', -8, 'z', w), spitz=(.88, .8))
        b.t = 1.0
    d = dick(1.36, 180) + .012
    b.schrift('SECURITY', 1.36, 180, .062, 8.6, .0135, p.get('schrift', WEISS_), d)
    b.t = .9
    for z in (1.312, 1.408):
        b.linie(z, 134, 226, .009, p.get('schrift', WEISS_), d, 5)
    b.t = 1.0
    b.platte(1.345, 50, (.120, .036, .008), ton(jacke, .55), 0, dick(1.345, 50) + .006)
    b.schrift('SECURITY', 1.345, 50, .022, 3.0, .0062, p.get('schrift', WEISS_), dick(1.345, 50) + .012, luecke=.35)


def oben_steppweste(b, p, col):
    """Gesteppte Weste mit Querwülsten über dem Pulli"""
    shirt(b, farbe(p.get('unten', '#565a68')), .965, .002)
    offen = lambda z, w: 66 < abs(w) < 114 and z > 1.34
    zs = (.945, .975, 1.01, 1.045, 1.08, 1.115, 1.15, 1.185, 1.22, 1.255, 1.29, 1.33, 1.37, 1.41, 1.45, 1.48)
    dick = lambda z, w: .044 if min(range(len(zs)), key=lambda i: abs(zs[i] - z)) % 2 else .024
    b.tuch(zs, lambda z, w: None if offen(z, w) or abs(w) < 5 else col, dick, 14, lambda z, w: 1.0, teilen=False, unten=False)
    b.band([(z, 0, .036) for z in (.95, 1.10, 1.25, 1.40, 1.48)], .012, .006, farbe('#c9ced6'))
    b.linie(1.345, 126, 234, .094, ton(col, .6), .050, 7)
    b.schrift('SECURITY', 1.345, 180, .058, 8.2, .0130, p.get('schrift', WEISS_), .060)
    b.platte(1.345, 36, (.130, .044, .012), ton(col, .6), 0, .044)
    b.schrift('SECURITY', 1.345, 36, .025, 3.3, .0068, p.get('schrift', WEISS_), .054, luecke=.35)


def oben_kapuze(b, p, col):
    shirt(b, col, .940, .012, kante=1.0)
    zeichen(b, .024, p.get('schrift', WEISS_), 'quer', False, 1.36)
    # Kapuze liegt im Nacken
    b.loft([((0, .110, 1.390), .110, .040, 'UpperChest', .4), ((0, .132, 1.450), .140, .062, 'UpperChest', .4), ((0, .108, 1.512), .130, .066, 'UpperChest', .4), ((0, .080, 1.530), .100, .046, 'UpperChest', .4)], ton(col, 1.25))
    for v in (1, -1):
        strich(b, [(v * .038, -.112, 1.490), (v * .046, -.158, 1.420), (v * .044, -.168, 1.350)], .010, (0, -1, 0), '#d8d4cc', 'UpperChest', 1, False)
        b.loft([((v * .055, -.090, 1.500), .050, .024, 'UpperChest', .3), ((v * .105, -.020, 1.530), .030, .070, 'UpperChest', .3)], ton(col, 1.25), Z, Y)
    b.platte(1.055, 0, (.230, .090, .016), ton(col, 1.3), 0, .020, (.80, 1))


OBEN = dict(shirt=oben_shirt, polo=oben_polo, weste=oben_weste, warnweste=oben_warnweste, bomber=oben_bomber, steppweste=oben_steppweste, kapuze=oben_kapuze)


def tattoo(b, s, v, r, haut):
    """Dunkle Bänder und Zacken auf dem Unterarm"""
    blau = mischen(haut, '#22304a', .72)
    u = s + 'LowerArm'
    for d, art in ((.315, 0), (.365, 1), (.420, 0)):
        x = v * (.19 * b.sx + d)
        k = r * (1.24 - (d - .3) * .9)
        if art == 0:
            rohr(b, [((x - .010, 0, 1.45), k * 1.03, k * 1.06, u), ((x + .010, 0, 1.45), k * 1.02, k * 1.05, u)], blau, Z, Y, 7, None, False)
        else:
            for i in range(6):
                a = math.tau * i / 6
                n = Vector((0, math.sin(a), math.cos(a)))
                q = Vector((x, math.sin(a) * k * 1.12, 1.45 + math.cos(a) * k * 1.09))
                t = Vector((0, math.cos(a), -math.sin(a)))
                b.plaettchen([q - X * .020, q + t * .014, q + X * .022, q - t * .014], n, blau, u)


def arme(b, p, col):
    r = p.get('arm', .070)
    ob = p['oben']
    lang = p.get('aermel', .505 if ob in ('bomber', 'kapuze', 'steppweste') else .175)
    stoff_ = farbe(p.get('unten', '#565a68')) if ob in ('weste', 'steppweste') else col
    for s, v in (('Left', 1), ('Right', -1)):
        stoffarm(b, s, v, r, stoff_, lang, haut=p['haut'], weit=p.get('jackenweite', 1.0) * (1.10 if ob == 'bomber' else 1.0), buendchen=ton(stoff_, 1.4 if lang > .4 else .7))
        if p.get('tattoo') and lang < .3:
            tattoo(b, s, v, r, p['haut'])
        hs = p.get('handschuh')
        pranke(b, v, v * (.19 * b.sx + .52), s + 'Hand', hs or p['haut'], 'faust', p.get('hand', 1.20), hs)
        x = v * (.19 * b.sx + .120)
        if v > 0 and p.get('binde', '#d8b02e'):
            k = r * (1.42 if lang < .3 else 1.46 * p.get('jackenweite', 1.0) * (1.08 if ob == 'bomber' else 1.0))
            rohr(b, [((x - .034, 0, 1.45), k, k * 1.05, s + 'UpperArm'), ((x + .034, 0, 1.45), k * .97, k * 1.02, s + 'UpperArm')], p.get('binde', '#d8b02e'), Z, Y, 9, (1.0, .90), False)
        if v < 0 and p.get('uhr'):
            x = v * (.19 * b.sx + .490)
            rohr(b, [((x - .014, 0, 1.45), r * .86, r * .92, s + 'LowerArm'), ((x + .014, 0, 1.45), r * .85, r * .91, s + 'LowerArm')], '#26262c', Z, Y, 7, None, False)
            b.kasten((x, 0, 1.45 + r * .90), (.036, .040, .014), '#c9ced6', s + 'LowerArm')


# ---------- Kopf ----------
def haarboden(b, col, hoch=1.880, breit=1.0, hinten=1.0, tief=1.660):
    k = breit
    b.loft([((0, .050, tief), .089 * k, .062 * hinten, 'Head', .3), ((0, .036, 1.720), .109 * k, .085 * hinten, 'Head', .3), ((0, .030, 1.780), .1135 * k, .093 * hinten, 'Head', .3), ((0, .022, 1.836), .112 * k, .106, 'Head', .3), ((0, .014, hoch), .093 * k, .092, 'Head', .3), ((0, .012, hoch + .016), .060 * k, .062, 'Head', .3)], col)


def haare(b, p):
    art, c, haut = p.get('frisur'), p['haar'], p['haut']
    hell, dunkel = mischen(c, '#ffffff', .16), mischen(c, '#000000', .34)
    far = (c, hell, dunkel)
    g = 'Head'
    rasiert = mischen(haut, c, .62)
    if art is None:
        return
    if art == 'buerste':
        b.loft([((0, .050, 1.660), .088, .062, g, .3), ((0, .036, 1.720), .108, .084, g, .3), ((0, .030, 1.780), .1125, .092, g, .3), ((0, .022, 1.832), .111, .104, g, .3), ((0, .016, 1.868), .100, .096, g, .3)], mischen(haut, c, .72))
        for i in range(4):
            for j in range(4):
                b.t = .9 + .06 * ((i * 3 + j) % 4)
                b.kasten(((i - 1.5) * .046, -.062 + j * .050, 1.892 - abs(i - 1.5) * .005 - (j == 3) * .010), (.046, .050, .044 + .006 * ((i + j) % 2)), far[(i + 2 * j) % 3], g, rot=rot('x', -6), spitz=(.72, .72))
        b.t = 1.0
    elif art == 'kurz':
        haarboden(b, c)
        for i in range(6):
            keil(b, ((i - 2.5) * .032, -.078 + abs(i - 2.5) * .006, 1.862), ((i - 2.5) * .1, .5, 1), .050, .020, .022, far[i % 2], g, (0, .5, -.2))
    elif art == 'iro':
        haarboden(b, rasiert, 1.872)
        for i in range(7):
            y = -.078 + i * .034
            keil(b, (0, y, 1.880 - max(0, i - 4) * .026), (0, -.15 + i * .20, 1 - i * .06), .120 - abs(i - 2.5) * .010, .017, .046, far[i % 3], g, (0, .15, 0), quer=X)
    elif art == 'zopf':
        # streng nach hinten, hoher Pferdeschwanz
        haarboden(b, dunkel, 1.878)
        for i in range(7):
            x = (i - 3) * .030
            keil(b, (x, -.088 + abs(i - 3) * .008, 1.858 - abs(i - 3) * .006), (x * 1.2, 1, .28 - abs(i - 3) * .06), .175, .018, .020, far[i % 3], g, (0, 0, -.10))
        rohr(b, [((0, .108, 1.862), .026, .026, g), ((0, .160, 1.868), .044, .038, g), ((0, .196, 1.790), .048, .040, g, .92), ((0, .192, 1.680), .040, .032, g), ((0, .176, 1.570), .024, .020, {g: .5, 'UpperChest': .5}, .9), ((0, .168, 1.500), .006, .006, 'UpperChest')], c, X, Vector((0, .75, .66)).normalized(), 7, (1.0, 1.14, .86))
        b.kasten((0, .112, 1.864), (.058, .020, .058), '#c8402e', g)
    elif art == 'afro':
        haarboden(b, rasiert, 1.870)
        b.kugel((0, .030, 1.900), .098, c, g, 8, 6, skal=(1.10, 1.06, .74))
        zufall = random.Random(4)
        for i in range(24):
            w, h = math.radians(i * 137.5), .15 + .85 * (i / 23)
            q = Vector((math.sin(w) * .112 * math.cos(h * 1.35), .028 - math.cos(w) * .108 * math.cos(h * 1.35), 1.876 + .088 * math.sin(h * 1.5)))
            b.t = zufall.uniform(.85, 1.12)
            b.kasten(q, (.052, .052, .050), far[i % 3], g, rot=rot('x', zufall.uniform(-40, 40), 'z', math.degrees(w)), spitz=(.6, .6))
        b.t = 1.0
    elif art == 'bob':
        haarboden(b, c, 1.888, 1.05)
        for i in range(9):
            w = math.radians(58 + i * 30.5)
            a, s = Vector((math.sin(w), -math.cos(w), 0)), Vector((math.cos(w), math.sin(w), 0))
            q = Vector((math.sin(w) * .104, .020 - math.cos(w) * .098, 1.840))
            b.t = .92 + .06 * (i % 3)
            b.loft([(q, .036, .016, g, 0), (q + a * .022 - Z * .090, .040, .020, g, 0), (q + a * .020 - Z * .190, .038, .018, g, 0), (q + a * .002 - Z * .226, .026, .008, g, 0)], far[i % 2], s, a, unten=False)
        for i in range(5):
            keil(b, ((i - 2) * .036 + .010, -.076, 1.890), (.45 + (i - 2) * .12, -.55, -.75), .105, .022, .018, far[i % 3], g)
        b.t = 1.0
    elif art == 'dutt':
        # Seiten rasiert, oben zusammengebunden
        haarboden(b, rasiert, 1.866)
        for i in range(5):
            x = (i - 2) * .034
            keil(b, (x, -.082 + abs(i - 2) * .008, 1.868), (-x * 1.5, 1, .42), .150, .022, .024, far[i % 3], g, (0, 0, -.10))
        b.kugel((0, .088, 1.926), .042, c, g, 7, 5, skal=(1, 1, .9))
        b.ring((0, .070, 1.898), rot('x', -35), .030, .008, '#26262c', g, 7)
    elif art == 'vokuhila':
        haarboden(b, c, 1.886)
        for i in range(0 if p.get('kopf') else 6):
            keil(b, ((i - 2.5) * .034, -.080, 1.872), ((i - 2.5) * .10, -.35, 1), .060, .022, .022, far[i % 2], g, (0, .5, .1))
        for i in range(6):
            x = (i - 2.5) * .040
            b.loft([((x, .102 - abs(x) * .4, 1.780), .026, .020, g, 0), ((x * 1.05, .122 - abs(x) * .4, 1.640), .026, .022, g, 0), ((x * 1.1, .118 - abs(x) * .3, 1.500 + (i % 2) * .02), .012, .010, {'UpperChest': .8, g: .2}, 0)], far[i % 3])
    elif art == 'kranz':
        b.loft([((0, .056, 1.645), .092, .058, g, .3), ((0, .044, 1.700), .110, .082, g, .3), ((0, .042, 1.760), .1145, .088, g, .3), ((0, .046, 1.796), .108, .080, g, .3)], c)
        for i in range(3):
            keil(b, (-.028 + i * .028, -.040, 1.884), (.2, 1, .1), .120, .009, .008, far[i], g, (0, 0, -.2))
    elif art == 'zoepfe':
        # eng am Kopf geflochtene Reihen, hinten zwei kurze Zöpfe
        haarboden(b, rasiert, 1.874)
        for i in range(6):
            x = (i - 2.5) * .032
            b.t = 1.0 if i % 2 else .86
            for j in range(5):
                y = -.080 + j * .040
                z = 1.884 - (j - 1.6) ** 2 * .0044 - abs(i - 2.5) ** 2 * .0035
                b.kasten((x, y, z), (.024, .038, .022), far[(i + j) % 3], g, rot=rot('x', 14 - j * 9, 'z', 20 if j % 2 else -20), spitz=(.7, .8))
        b.t = 1.0
        for v in (1, -1):
            b.zopf([(v * .056, .106, 1.780), (v * .084, .118, 1.690), (v * .104, .096, 1.590), (v * .112, .010, 1.500), (v * .108, -.070, 1.430)], c, hell, '#e8b83a', .16, .058)
    elif art == 'scheitel':
        haarboden(b, c, 1.884, 1.02)
        for i in range(6):
            keil(b, (-.062 + i * .006, -.076 + i * .030, 1.884), (1, -.30 + i * .10, .10), .150, .026, .022, far[i % 3], g, (0, 0, -.42))


def kopfbedeckung(b, p):
    art, g = p.get('kopf'), 'Head'
    if art == 'muetze':
        c = p.get('muetzenfarbe', '#3a3f55')
        b.loft([((0, .012, 1.812), .121, .122, g, .3), ((0, .012, 1.850), .120, .120, g, .3), ((0, .016, 1.890), .106, .106, g, .3), ((0, .024, 1.926), .078, .080, g, .3), ((0, .030, 1.944), .040, .042, g, .3)], c)
        for i in range(12):
            w = math.tau * i / 12
            b.t = 1.06 if i % 2 else .86
            b.kasten((math.sin(w) * .121, .012 - math.cos(w) * .121, 1.822), (.062, .018, .052), mischen(c, '#ffffff', .12), g, rot=rot('z', math.degrees(w)), spitz=(.98, 1))
        b.t = 1.0
        b.kasten((.030, -.136, 1.822), (.040, .008, .030), GELB_, g)
    elif art == 'kappe':
        c = p.get('muetzenfarbe', '#26262f')
        b.loft([((0, .014, 1.810), .118, .118, g, .3), ((0, .014, 1.850), .117, .117, g, .3), ((0, .016, 1.892), .098, .100, g, .3), ((0, .018, 1.916), .060, .062, g, .3)], c)
        b.loft([((0, -.100, 1.822), .080, .010, g, .3), ((0, -.165, 1.814), .076, .008, g, .3), ((0, -.196, 1.804), .050, .007, g, .3)], mischen(c, '#ffffff', .12), X, Z)
        b.kasten((0, -.112, 1.856), (.120, .012, .036), c, g, rot=rot('x', -12))
        for i, z_ in enumerate('SECURITY'):
            for zug in STRICHE[z_]:
                strich(b, [(-.054 + i * .0142 + x * .010, -.1205 - (1.856 - (1.844 + y * .022)) * .2, 1.846 + y * .022) for x, y in zug], .0036, (0, -1, .1), WEISS_, g, 1, False)
        b.kugel((0, .018, 1.920), .010, c, g, 5, 3)


def gesicht(b, p):
    haut, haar = p['haut'], p['haar']
    frau = p['wer'] == 'f'
    ab = len(b.v)
    nacken(b, haut, p.get('hals', .84 if frau else 1.10), 0 if frau else 2)
    schatten = None if frau else mischen(haut, p.get('schattenfarbe', '#4a4048'), p.get('schatten', .26))
    f0, f1 = schaedel(b, haut, p.get('breit', .94 if frau else 1.0), p.get('kiefer', .88 if frau else 1.06), schatten, 1.66, kiefer_tief=p.get('kinn', 0))
    nase(b, haut, p.get('nase', .82 if frau else 1.08), p.get('nasenfarbe'), p.get('knick', 0), p.get('nasenlaenge', 1.0))
    # Auch hinter der Sonnenbrille, die Brauen schauen oben heraus
    blick(b, haut, p.get('auge', .0265 if frau else .0235), '#eee6da', p.get('iris', '#4a3a2a'), p.get('schau', (0, 0)), p.get('lid', 22 if frau else 18), p.get('unterlid', -26), 0, p.get('braue', haar), p.get('braue_w', 10 if frau else 14), p.get('braue_z', .004 if frau else -.002), p.get('braue_dick', .012 if frau else .020), None, frau)
    mund(b, haut, p.get('mund', 'strich'), p.get('mundbreite', .040 if frau else .046), 1.632, offen=p.get('zaehne'), lippe=p.get('lippe'))
    for v in (1, -1):
        ohr(b, v, (v * .103 * p.get('breit', 1.0), .016, 1.725), .066 if frau else .074, haut, 'Head', p.get('ohrweite', .26))
        if p.get('ohrring'):
            b.ring((v * .121, .010, 1.684), rot('y', 90, 'z', v * 20), .015, .004, p['ohrring'], 'Head', 6)
    haare(b, p)
    kopfbedeckung(b, p)
    bart = p.get('bart')
    bf = p.get('bartfarbe', haar)
    if bart == 'voll':
        vollbart(b, bf, p.get('bartlaenge', .9))
    elif bart in ('schnauzer', 'walross'):
        k = 1.35 if bart == 'walross' else 1.0
        for v in (1, -1):
            b.loft([((v * .004, -.128, 1.657), .015 * k, .017, 'Head', .3), ((v * .034, -.125, 1.650), .017 * k, .015, 'Head', .3), ((v * .058, -.112, 1.624), .013 * k, .012, 'Head', .3), ((v * .064, -.104, 1.590), .008, .009, 'Head', .3)], bf, Z, Y)
    elif bart == 'kinn':
        for i in range(3):
            keil(b, ((i - 1) * .022, -.108, 1.592), ((i - 1) * .3, -.35, -1), .066, .020, .018, bf, 'Head')
        # Breit und dünn, an den Mundwinkeln hinunter bis zum Kinn: ein Rahmen um den Mund
        for v in (1, -1):
            b.loft([((v * .006, -.125, 1.659), .004, .006, 'Head', .3), ((v * .040, -.121, 1.654), .006, .008, 'Head', .3), ((v * .060, -.110, 1.630), .008, .009, 'Head', .3), ((v * .056, -.108, 1.600), .010, .010, 'Head', .3), ((v * .036, -.110, 1.584), .010, .010, 'Head', .3)], bf, Z, Y)
    elif bart == 'koteletten':
        for v in (1, -1):
            b.loft([((v * .101, -.030, 1.720), .010, .024, 'Head', .3), ((v * .099, -.050, 1.660), .012, .032, 'Head', .3), ((v * .084, -.076, 1.622), .012, .020, 'Head', .3)], bf)
    if not frau and p.get('stoppeln', 40):
        stoppeln(b, f0, f1, p.get('stoppeln', 40), haar, 3)
    if p.get('brille') == 'dunkel':
        for v in (1, -1):
            b.loft([((v * .049, -.128, 1.732), .032, .010, 'Head', .3), ((v * .050, -.130, 1.774), .042, .012, 'Head', .3)], '#141418')
            b.loft([((v * .088, -.108, 1.764), .005, .010, 'Head', 0), ((v * .112, .012, 1.758), .005, .010, 'Head', 0)], '#26262c', X, Z)
            b.plaettchen([(v * .036, -.1425, 1.768), (v * .058, -.1425, 1.768), (v * .044, -.1405, 1.748), (v * .034, -.1405, 1.748)], (0, -1, 0), '#7a8498', 'Head')
        b.kasten((0, -.132, 1.766), (.030, .012, .010), '#26262c', 'Head')
        for v in (1, -1):
            b.kasten((v * .050, -.112, 1.800), (.074, .022, p.get('braue_dick', .020)), p.get('braue', haar), 'Head', rot=rot('y', -v * 12), spitz=(.88, .74))
    elif p.get('brille'):
        for v in (1, -1):
            b.ring((v * .049, -.140, 1.750), rot('x', 90), .034, .0045, '#26262f', 'Head', 8, (1, .8))
            b.loft([((v * .084, -.132, 1.756), .004, .004, 'Head', 0), ((v * .114, .012, 1.752), .004, .004, 'Head', 0)], '#26262f', X, Z)
        b.kasten((0, -.142, 1.752), (.026, .006, .006), '#26262f', 'Head')
    if p.get('narbe'):
        v = p['narbe']
        strich(b, [(v * .066, -.108, 1.796), (v * .076, -.106, 1.745), (v * .072, -.110, 1.690), (v * .060, -.112, 1.660)], .009, (v * .3, -1, 0), mischen(haut, '#f0c8b8', .55), 'Head', 1.1)
    if p.get('pflaster'):
        b.kasten((0, -.146, 1.722), (.066, .034, .024), '#e8d8b8', 'Head', rot=rot('y', 8))
    if p.get('sprossen'):
        zufall = random.Random(2)
        for i in range(14):
            x = zufall.uniform(-.070, .070)
            q = Vector((x, -.1135 + abs(x) * .12, zufall.uniform(1.685, 1.728)))
            if abs(x) > .024:
                b.plaettchen([q + Vector((dx * .0036, -.001, dz * .0036)) for dx, dz in ((-1, -1), (1, -1), (0, 1.2))], (0, -1, 0), mischen(haut, '#8a4a2a', .6), 'Head')
    if p.get('halstattoo'):
        for i in range(3):
            strich(b, [(p['halstattoo'] * .078, -.012 - i * .018, 1.600 - i * .006), (p['halstattoo'] * .076, -.022 - i * .014, 1.548 - i * .010)], .012, (p['halstattoo'], -.5, 0), mischen(haut, '#22304a', .75), 'Neck', 1, False)
    funk = p.get('funk', 'hoerer')
    if funk:
        ohrhoerer(b, 1)
    if funk == 'buegel':
        b.loft([(Vector((.118, -.004, 1.708)), .004, .004, 'Head'), (Vector((.096, -.090, 1.655)), .004, .004, 'Head')], '#26262f', X, Z, 0)
        b.kasten((.090, -.106, 1.648), (.022, .024, .020), '#1c1c22', 'Head', spitz=(.7, .7))
    kopfmass(b, ab, p.get('kopfmass', 1.0 if frau else 1.03))


def security(b, p):
    col, hose_ = farbe(p['hemd']), p['hose']
    m = p.get('bein', 1.10)
    bund(b, hose_, '#4a4248', p.get('schnalle', '#b8bcc6'), .945, .004, .044, 18)
    beine(b, hose_, m, 1.0, p.get('schuh', '#3c3840'), '#26242c', p.get('schuhart', 'stiefel'), gr=p.get('fuss', 1.12), taschen=p.get('cargo', True))
    OBEN[p['oben']](b, p, col)
    tief = {'bomber': .075, 'steppweste': .040}.get(p['oben'], .034)
    if p.get('ausweis'):
        for v in (1, -1):
            strich(b, [b.auf(1.490, v * 34, .014), b.auf(1.43, v * 24, .020), b.auf(1.34, v * 13, .022), b.auf(1.20, v * 1.5, .020)], .012, (0, -1, 0), p['ausweis'], lambda q: rumpfgewicht(q.z), 1, False)
        b.platte(1.160, 0, (.060, .080, .008), farbe('#e8e4d8'), 4, .020)
        b.platte(1.176, -2.5, (.024, .028, .010), farbe('#5a6a8a'), 4, .021)
    if p.get('funkgeraet', True):
        funkgeraet(b, -66, .925 if p['oben'] == 'bomber' else .945)
    if p.get('lampe'):
        q = b.auf(.925, 72, .034)
        rohr(b, [(q + Z * .045, .020, .020, 'Hips'), (q + Z * .022, .020, .020, 'Hips'), (q + Z * .012, .014, .014, 'Hips'), (q - Z * .070, .014, .014, 'Hips')], '#5a5a66', X, Y, 6)
    if p.get('schellen'):
        for k in (0, .036):
            b.ring(b.auf(.915, 118, .018) + Vector((k, 0, -k * .6)), b.lage(.92, 118), .024, .0045, '#b8bcc6', 'Hips', 6)
    if p.get('schluessel'):
        q, R = b.auf(.920, 40, .030), b.lage(.92, 40)
        b.ring(q, R, .022, .003, '#d8dce4', 'Hips', 6)
        for i in range(3):
            d = R @ Vector((math.sin(-.5 + i * .5), -1, 0))
            b.kasten(q + d * .038, (.010, .008, .042), ('#d0a648', '#b8bcc6', '#c9922e')[i], 'Hips', rot=rot('y', -20 + i * 20))
    arme(b, p, col)
    gesicht(b, p)


def S(nr, wer, haut, haar, frisur, oben, hemd='#30303c', hose='#3e3e4a', profil=PROFIL_BREIT, sx=1.38, **k):
    frau = wer == 'f'
    return dict(dict(arm=.056 if frau else .070, hand=1.0 if frau else 1.20, bein=.98 if frau else 1.10, fuss=1.0 if frau else 1.12), name='security_%d' % nr, bauen=security, wer=wer, haut=haut, haar=haar, frisur=frisur, oben=oben, hemd=hemd, hose=hose, profil=profil, relief=hemdfalten, sx=sx, **k)


LEUTE = (
    S(1, 'm', '#d99a78', '#4a3424', 'buerste', 'shirt', funk='buegel', ausweis='#c8402e', lampe=True, schellen=True, mund='strich'),
    S(2, 'm', '#8a5a3c', '#2a201c', 'kurz', 'steppweste', '#33404e', '#34343e', sx=1.42, unten='#3a3a44', bart='voll', mund='grimmig', braue_w=20, uhr=True, schellen=True),
    S(3, 'f', '#e8b898', '#d8b060', 'zopf', 'bomber', '#2c3648', '#34343e', PROFIL_FRAU, 1.16, unten='#8a8c98', ohrring='#c9ced6', iris='#4a86a8', lippe='#b0504a', braue='#a07a3c', braue_w=14, schuh='#26242c', lampe=True),
    S(4, 'm', '#dc9a80', '#a8a4a0', 'kranz', 'warnweste', '#30303c', '#4a4a56', PROFIL_FASS, 1.32, bart='walross', nase=1.35, nasenfarbe='#cc6a58', braue_dick=.026, lid=10, stoppeln=20, schluessel=True, lampe=True, binde=None, cargo=False),
    S(5, 'm', '#f0c4a8', '#c0602a', 'scheitel', 'bomber', '#26262f', '#3a4258', PROFIL_LANG, 1.12, unten='#a8442e', jackenweite=1.35, offen=12, breit=.93, kiefer=.94, hals=.86, nase=1.20, nasenlaenge=1.25, sprossen=True, ohrweite=.62, schatten=.06, stoppeln=0, arm=.058, hand=1.12, bein=.90, auge=.026, lid=34, braue_w=-8, braue_z=.006, braue_dick=.012, iris='#5a8a5a', schuhart='turn', schuh='#d8d0c4', cargo=False, funk='buegel', kopfmass=1.0),
    S(6, 'f', '#6a442e', '#1e1814', 'afro', 'weste', '#30303c', '#30323c', PROFIL_FRAU, 1.20, unten='#565a68', handschuh='#26262c', aermel=.175, ohrring='#d0a648', lippe='#a83a48', nase=.70, braue_dick=.009, breit=.90, kiefer=.86, braue_w=16, hals=.90, arm=.062, schellen=True),
    S(7, 'm', '#c88a68', '#2a2220', None, 'shirt', '#24242c', '#30303a', PROFIL_BERG, 1.52, aermel=.500, breit=1.05, kiefer=1.16, hals=1.36, brille='dunkel', halstattoo=1, mund='grimmig', vorn='quer', schrift=GELB_, bein=1.22, arm=.082, hand=1.40, fuss=1.22, bart='kinn', binde=None, uhr=True, kopfmass=.98),
    S(8, 'm', '#e0a886', '#8a2c2a', 'iro', 'shirt', '#3a3a44', '#43463c', sx=1.34, aermel=.130, tattoo=True, narbe=-1, braue_w=22, knick=.010, nase=1.18, ohrring='#c9ced6', bart='koteletten', mund='grimmig', zaehne=.016, schuh='#5a2a26', schellen=True, binde=None),
    S(9, 'm', '#d9a07c', '#6b4a2e', 'kurz', 'kapuze', '#3c4048', '#34343e', PROFIL_BREIT, 1.30, kopf='muetze', muetzenfarbe='#8a3f2a', bart='voll', bartlaenge=1.35, lid=30, braue_w=2, iris='#4a6a7a', mund='strich', stoppeln=0, funk=None, arm=.066, uhr=True, binde='#d8b02e'),
    S(10, 'f', '#e4ac90', '#9a9aa4', 'bob', 'bomber', '#3a2c34', '#3e3e4a', PROFIL_FRAU_BREIT, 1.24, unten='#d8d0c4', brille='schmal', breit=1.02, kiefer=1.04, nase=.98, hals=.96, lippe='#a03a48', braue='#6a6a74', braue_w=18, bein=1.12, arm=.064, schluessel=True, lampe=True, cargo=False, mund='grimmig'),
    S(11, 'm', '#d8a87c', '#16141a', 'dutt', 'polo', '#262a3a', '#26262f', PROFIL_BREIT, 1.30, handschuh='#1e1e24', kiefer=.98, breit=.98, nase=.94, braue_w=10, braue_dick=.016, lid=34, unterlid=-18, schatten=.12, stoppeln=16, ausweis='#e8b83a', arm=.066, bart='kinn'),
    S(12, 'm', '#d08e6c', '#b88a4a', 'vokuhila', 'warnweste', '#54303a', '#46546a', PROFIL_BREIT, 1.36, aermel=.500, kopf='kappe', bart='schnauzer', bartfarbe='#8a6030', nase=1.25, ohrweite=.40, braue_w=6, lid=12, mund='reden', schuhart='turn', schuh='#e0dcd2', cargo=False, ausweis='#2f6fb0', binde=None),
    S(13, 'f', '#8e5c3e', '#241a16', 'zoepfe', 'shirt', '#2e2e3a', '#46463a', PROFIL_FRAU, 1.24, arm=.066, hand=1.06, hals=.90, breit=.91, kiefer=.86, nase=.72, braue_dick=.009, tattoo=True, narbe=1, lippe='#b04a50', braue_w=20, funk='buegel', schellen=True, lampe=True, bein=1.02),
    S(14, 'm', '#e6b496', '#7a7470', None, 'weste', '#30303c', '#4a4640', PROFIL_LANG, 1.20, unten='#6a5a5e', aermel=.500, breit=.96, kiefer=.96, kinn=.014, nase=1.30, nasenlaenge=1.30, pflaster=True, braue='#8a8480', braue_dick=.030, braue_w=-4, braue_z=-.002, ohrweite=.60, lid=6, mund='grimmig', hals=.90, arm=.060, hand=1.16, bein=.96, schluessel=True, bart='schnauzer', bartfarbe='#9a9490'),
)
