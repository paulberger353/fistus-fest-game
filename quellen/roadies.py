"""Die vierzehn Roadies: alle mit Bierbauch und in Schwarz, sonst jeder anders in Gesicht, Haaren, Bart, Statur und Kleidung.
Der Baukasten liest nur die Angaben aus ROADIES, neue Leute brauchen keine eigene Funktion."""
from kerle import *

STRICHE.update({
    'B': [[(0, 0), (0, 1), (.75, 1), (.9, .78), (.7, .54), (0, .54)], [(.7, .54), (1, .28), (.8, 0), (0, 0)]], 'D': [[(0, 0), (0, 1), (.6, 1), (1, .7), (1, .3), (.6, 0), (0, 0)]],
    'G': [[(1, .85), (.7, 1), (.2, 1), (0, .7), (0, .3), (.2, 0), (.8, 0), (1, .2), (1, .45), (.6, .45)]], 'P': [[(0, 0), (0, 1), (.8, 1), (1, .75), (.8, .48), (0, .48)]],
    'Z': [[(0, 1), (1, 1), (0, 0), (1, 0)]], 'F': [[(1, 1), (0, 1), (0, 0)], [(0, .5), (.8, .5)]], '!': [[(.5, 1), (.5, .35)], [(.5, .12), (.5, 0)]],
    '9': [[(.95, .55), (.2, .5), (0, .75), (.3, 1), (.8, 1), (1, .7), (.9, .2), (.5, 0)]], '4': [[(.7, 0), (.7, 1), (0, .35), (1, .35)]],
})


def fass(bauch=1.0, breit=1.0):
    """Rumpf mit Bierbauch. bauch schiebt ihn nach vorn, breit zieht ihn zur Seite."""
    grund = ((.80, (.172, .128, .138)), (.90, (.180, .140, .142)), (.95, (.206, .200, .146)), (1.02, (.226, .246, .150)), (1.10, (.232, .258, .150)), (1.19, (.226, .230, .146)), (1.29, (.226, .186, .144)), (1.38, (.232, .150, .144)), (1.45, (.208, .112, .126)), (1.485, (.155, .092, .104)), (1.51, (.108, .080, .088)))
    return tuple((z, (s * (1 + (breit - 1) * (1 if z < 1.45 else .3)), v * (1 + (bauch - 1) * gauss(z, 1.09, .15)), h)) for z, (s, v, h) in grund)


# ---------- Oberteile ----------
AB = .014  # so weit liegt ein Aufdruck über dem Rumpf


def ohne_aermel(b, col, haut):
    """Unterhemd mit weiten Armlöchern, darunter Haut"""
    def stoff_(z, w):
        s = abs(w)
        return z < 1.25 or z < 1.40 - .06 * max(0, 1 - s / 34) and s < 72 - (z - 1.25) * 170 or s > 114 + (z - 1.25) * 80 and z < 1.41 or z < 1.485 and (26 < s < 50 or 136 < s < 160)
    zs = (1.21, 1.26, 1.31, 1.36, 1.41, 1.46, 1.51)
    b.tuch(zs, lambda z, w: farbe(haut) if not (stoff_(z, w) and stoff_(z, w + 16) and stoff_(z, w - 16) and stoff_(z + .05, w)) else None, 0, 16, unten=False)
    b.tuch((1.010, 1.045, 1.11, 1.17, 1.235, 1.29, 1.34, 1.39, 1.44, 1.49), lambda z, w: col if stoff_(z, w) else None, .010, 20, lambda z, w: .78 if z < 1.04 else 1.06 if round(w / 18) % 2 else .94)


def kapuzenpulli(b, col):
    shirt(b, col, .955, .010)
    b.tuch((.945, .985), lambda z, w: ton(col, .7), .016, 16, teilen=False)
    # Bauchtasche, Kordeln, Kapuze im Nacken
    b.latz(((1.00, 24), (1.09, 22), (1.16, 14)), .016, .010, ton(col, 1.25))
    for v in (1, -1):
        strich(b, [b.auf(1.470, v * 16, .022), b.auf(1.40, v * 11, .020), b.auf(1.33, v * 12, .020)], .010, (0, -1, 0), '#d8d0c0', 'UpperChest', 1, False)
        b.kasten(b.auf(1.325, v * 12, .022), (.012, .022, .010), '#b8bcc6', 'UpperChest')
    g = 'UpperChest'
    b.loft([((0, .080, 1.400), .070, .030, g, .4), ((0, .118, 1.440), .118, .046, g, .4), ((0, .110, 1.500), .132, .062, g, .4), ((0, .080, 1.545), .120, .056, g, .4)], ton(col, 1.12))
    for v in (1, -1):
        b.loft([((v * .100, .060, 1.540), .036, .030, g, .3), ((v * .108, -.010, 1.520), .034, .026, g, .3), ((v * .062, -.086, 1.490), .026, .020, g, .3)], ton(col, 1.25), Z, X)


def kutte(b, col, kante, flicken=()):
    """Offene Weste ohne Ärmel, mit Aufnähern"""
    def da(z, w):
        s = abs(w)
        return s > 26 + max(0, z - 1.30) * 60 and not (z > 1.25 and 66 < s < 112)
    b.tuch((1.000, 1.04, 1.10, 1.17, 1.24, 1.31, 1.38, 1.44, 1.495), lambda z, w: col if da(z, w) else None, .026, 22, lambda z, w: .70 if z < 1.03 else 1.05 if round(w / 16) % 2 else .92, unten=False)
    for v in (1, -1):
        b.band([(1.002, v * 25, .030), (1.12, v * 25, .030), (1.24, v * 26, .030), (1.36, v * 31, .030), (1.46, v * 38, .028)], .022, .005, kante)
        b.platte(1.310, v * 46, (.070, .064, .008), ton(col, .8), 0, .032)
        b.platte(1.336, v * 46, (.074, .020, .008), kante, 0, .038)
        b.punkt(1.330, v * 46, .006, farbe('#b8bcc6'), 5, .044)
    for i, (z, w, br, h, c) in enumerate(flicken):
        b.platte(z, w, (br, h, .006), farbe(c), (i * 37 % 13) - 6, .033)
        b.platte(z, w, (br * .6, h * .28, .006), ton(c, .4), (i * 37 % 13) - 6, .037)


def warnweste(b, col='#e8d020'):
    def da(z, w):
        s = abs(w)
        return s > 20 + max(0, z - 1.32) * 60 and not (z > 1.27 and 68 < s < 110)
    silber = '#dfe4ea'
    b.tuch((.985, 1.03, 1.075, 1.13, 1.175, 1.24, 1.32, 1.40, 1.495), lambda z, w: farbe(silber) if da(z, w) and (1.03 < z < 1.075 or 1.13 < z < 1.175) else farbe(col) if da(z, w) else None, .024, 20, lambda z, w: 1.04 if round(w / 18) % 2 else .92, unten=False)
    for v in (1, -1):
        b.band([(1.18, v * 44, .032), (1.32, v * 42, .032), (1.44, v * 40, .030), (1.495, v * 44, .026)], .034, .004, farbe(silber))
    b.schrift('CREW', 1.395, 180, .058, 13, .015, '#26262f', .034)


def hosentraeger(b, col):
    for v in (1, -1):
        b.band([(.965, v * 34, .022), (1.08, v * 33, .022), (1.22, v * 32, .022), (1.36, v * 33, .022), (1.47, v * 38, .020), (1.505, v * 62, .012), (1.47, v * 142, .020), (1.32, v * 156, .022), (1.14, v * 168, .022), (.965, v * 160, .022)], .040, .005, col)
        b.platte(.985, v * 34, (.036, .034, .010), farbe('#c9a13b'), 0, .028)
        b.platte(1.28, v * 32, (.046, .024, .010), farbe('#c9a13b'), 0, .028)


# ---------- Aufdrucke ----------
def aufdruck(b, p):
    hell, z0 = p['druck'], p.get('druckhoch', 1.228)
    P = lambda x, z: b.auf(z0 + z, x * 290, AB)
    dunkel, vorn = '#26262f', (0, -1, 0)
    g = rumpfgewicht(z0 + .02)
    if p.get('band'):
        t = p['band']
        breit = 9.0 if len(t) < 6 else 58 / len(t)
        b.schrift(t, p.get('bandhoch', 1.380), 0, .044 if len(t) < 6 else .036, breit, .011, hell, AB + (.010 if p.get('kleid') == 'pulli' else 0))
    m = p.get('motiv')
    if m == 'schaedel':
        u = ((-.045, .030), (-.030, .058), (.0, .066), (.030, .058), (.045, .030), (.036, .0), (.022, -.012), (.022, -.036), (-.022, -.036), (-.022, -.012), (-.036, 0))
        o = b.auf(z0, 0, AB + .001)
        for i in range(len(u)):
            b.plaettchen([o, P(*u[i]), P(*u[(i + 1) % len(u)])], vorn, hell, g)
        for x, z, r in ((-.018, .020, .012), (.018, .020, .012), (0, .000, .006)):
            b.plaettchen([b.auf(z0 + z + math.sin(a) * r, (x + math.cos(a) * r) * 290, AB + .003) for a in (.3, 1.4, 2.6, 3.8, 5.0)], vorn, dunkel, g)
        for x in (-.008, .008):
            strich(b, [P(x, -.016) + Vector((0, -.003, 0)), P(x, -.034) + Vector((0, -.003, 0))], .004, vorn, dunkel, g, 1, False)
        for v in (1, -1):
            strich(b, [P(v * .072, .050), P(-v * .072, -.062)], .012, vorn, hell, g, .8, False)
    elif m == 'box':
        for r, c in ((.062, hell), (.046, dunkel), (.034, '#c8402e'), (.014, hell)):
            b.plaettchen([b.auf(z0 + .007 + math.sin(a) * r, math.cos(a) * r * 290, AB + (.066 - r) * .06) for a in (math.tau * i / 9 for i in range(9))], vorn, c, g)
        for i in range(5):
            a = math.radians(30 + i * 30)
            b.plaettchen([b.auf(z0 + .007 + math.sin(a + da) * r, math.cos(a + da) * r * 290, AB) for r, da in ((.064, -.18), (.100 + .014 * (i % 2), 0), (.064, .18))], vorn, '#e07a2a', g)
    elif m == 'blitz':
        for q in (((.010, .075), (-.045, -.005), (-.005, -.005)), ((-.005, -.005), (.045, .012), (-.012, -.080)), ((.010, .075), (-.005, -.005), (.045, .012))):
            b.plaettchen([P(*k) for k in q], vorn, hell, g)
        b.ring(b.auf(z0, 0, AB), b.lage(z0, 0), .092, .0045, hell, g, 12)
    elif m == 'herz':
        u = ((0, .034), (.024, .058), (.052, .050), (.062, .022), (.046, -.014), (0, -.062), (-.046, -.014), (-.062, .022), (-.052, .050), (-.024, .058))
        o = b.auf(z0, 0, AB + .001)
        for i in range(len(u)):
            b.plaettchen([o, P(*u[i]), P(*u[(i + 1) % len(u)])], vorn, '#c8303a', g)
    elif m == 'stecker':
        for x, z, br, h, c in ((0, .010, .074, .060, hell), (-.020, .058, .012, .036, hell), (.020, .058, .012, .036, hell), (0, -.034, .040, .026, hell), (0, -.068, .014, .050, hell)):
            b.plaettchen([P(x - br / 2, z - h / 2), P(x + br / 2, z - h / 2), P(x + br / 2, z + h / 2), P(x - br / 2, z + h / 2)], vorn, c, g)
    elif m == 'pfeil':
        H_ = lambda x, z: P(x, z) + Vector((0, -.004, 0))
        for i in range(3):
            b.plaettchen([H_(-.018, .085 - i * .028), H_(.018, .085 - i * .028), H_(.018, .057 - i * .028), H_(-.018, .057 - i * .028)], vorn, hell, g)
        for q in (((-.056, .001), (0, .001), (-.028, -.030)), ((0, .001), (.056, .001), (.028, -.030)), ((0, .001), (.028, -.030), (0, -.062)), ((0, .001), (-.028, -.030), (0, -.062))):
            b.plaettchen([H_(*k) for k in q], vorn, hell, g)
    elif m == 'krone':
        for i in range(3):
            b.plaettchen([P(-.054 + i * .036, -.010), P(-.018 + i * .036, -.010), P(-.036 + i * .036, .050 + .014 * (i == 1))], vorn, hell, g)
        b.plaettchen([P(-.056, -.034), P(.056, -.034), P(.056, -.010), P(-.056, -.010)], vorn, hell, g)


def ruecken(b, p):
    """Hinten CREW und die Tourliste"""
    hell = p['druck']
    b.schrift('CREW', 1.385, 180, .056, 13, .015, hell, .020)
    for i in range(4):
        b.linie(1.320 - i * .030, 180 - 24 * (1 - .15 * (i % 3)), 180 + 24 * (1 - .15 * (i % 3)), .010, ton(hell, .8), AB, 2)


# ---------- Beine, Gürtel, Zubehör ----------
def kurze_beine(b, hose, haut, socke, stiefel, m=1.10):
    for s, v in (('Left', 1), ('Right', -1)):
        o, u = s + 'UpperLeg', s + 'LowerLeg'
        x = lambda z, y=0.0: (v * (.098 + .016 * (.93 - z) / .84), y, z)
        rohr(b, [(x(.115, .012), .058, .064, u, .8, socke), (x(.180, .013), .062, .070, u, 1.1, socke), (x(.235, .014), .064, .074, u, .7, socke), (x(.238, .014), .056 * m, .066 * m, u, 1.0, haut), (x(.340, .014), .064 * m, .076 * m, u, 1.04, haut), (x(.440, .004), .058 * m, .066 * m, {o: .2, u: .8}, .9, haut), (x(.500), .066 * m, .074 * m, {o: .6, u: .4}, 1.0, haut), (x(.570), .070 * m, .080 * m, o, 1.0, haut)],
             haut, X, Y, 8, (1.05, .98, .94, .91, .95, 1.06, 1.09, .98), False)
        ab = len(b.v)
        rohr(b, [(x(.470), .096 * m, .104 * m, {o: .7, u: .3}, .7), (x(.495), .098 * m, .106 * m, {o: .8, u: .2}, 1.05), (x(.590), .092 * m, .104 * m, o, .9), (x(.700), .096 * m, .108 * m, o), (x(.800), .100 * m, .114 * m, {o: .8, 'Hips': .2}, 1.02), (x(.915), .086 * m, .106 * m, {o: .4, 'Hips': .6})], hose, X, Y, 8, (1.05, .98, .94, .91, .95, 1.06, 1.09, .98), False)
        knittern(b, ab, .0070, 22, lambda p: Vector((x(p.z)[0], 0, p.z)))
        b.kasten((v * (.108 + .094 * m), .004, .610), (.024, .110, .120), hose, o, spitz=(1, .92))
        schuh(b, v, s + 'Foot', stiefel, '#3a3230', 'stiefel', 1.12, 1.05, None, '#8a8070', .118)


def werkzeug(b, art='voll'):
    """Werkzeuggürtel: Ledertaschen, Hammer, Schraubendreher, Schlüsselbund. art band: lauter Klebebandrollen. funk: nur Funkgerät."""
    g, leder = 'Hips', '#8a5a34'
    if art == 'band':
        for w, c in ((60, '#e0b030'), (84, '#26262f'), (108, '#d8dce4'), (-62, '#c8402e'), (-88, '#4a7a9a')):
            b.ring(b.auf(.915, w, .036), b.lage(.915, w), .040, .015, c, g, 7)
        return
    if art == 'funk':
        funkgeraet(b, -62)
        b.ring(b.auf(.915, 66, .034), b.lage(.915, 66), .040, .016, '#26262f', g, 7)
        return
    for w, br in ((58, .090), (-64, .100)):
        m, R = b.auf(.905, w, .034), b.lage(.905, w)
        b.kasten(m, (br, .120, .044), leder, g, rot=R, spitz=(.92, .92))
        strich(b, [m + R @ Vector((-br / 2, .020, .023)), m + R @ Vector((br / 2, .020, .023))], .008, R @ Z, leder, g, .55, False)
    m, R = b.auf(.950, 66, .040), b.lage(.92, 66)
    if art == 'zange':
        for v in (1, -1):
            b.kasten(m + R @ Vector((.010 + v * .014, -.020, .020)), (.014, .120, .014), '#c8402e', g, rot=R @ rot('z', v * 9))
        b.kasten(m + R @ Vector((.010, .056, .020)), (.030, .050, .016), '#8a929c', g, rot=R, spitz=(.5, .9))
    else:
        # Hammer steckt kopfüber mit dem Stiel nach unten
        b.kasten(m + R @ Vector((.010, -.075, .020)), (.018, .200, .018), '#c9a45a', g, rot=R)
        b.kasten(m + R @ Vector((.010, .036, .020)), (.090, .026, .028), '#8a929c', g, rot=R, spitz=(.9, .9))
    m, R = b.auf(.950, -58, .040), b.lage(.92, -58)
    for i, c in enumerate(('#d0402e', '#e0b030')):
        b.kasten(m + R @ Vector((-.022 + i * .036, .044, .004)), (.020, .062, .018), c, g, rot=R, spitz=(.8, .8))
    b.ring(b.auf(.910, 128, .030), b.lage(.910, 128), .038, .016, '#4a4a55', g, 6)
    m, R = b.auf(.925, 28, .032), b.lage(.925, 28)
    b.ring(m, R, .022, .003, '#d8dce4', g, 6)
    for i in range(3):
        a = math.radians(-40 + i * 38)
        d = Vector((math.sin(a), -math.cos(a), .1 * (i % 2)))
        q, D = m + R @ (d * .024), R @ d
        b.loft([(q, .008, .003, g), (q + D * .018, .010, .003, g), (q + D * .050, .0035, .003, g)], ('#d0a648', '#b8bcc6', '#c9922e')[i], D.cross(R @ Z).normalized(), R @ Z, 0)


def kabel_umgehaengt(b, col='#e07a2a'):
    """Aufgeschossenes Kabel quer über der Brust"""
    for i in range(3):
        a = .020 + .006 * (i % 2)
        w = i * 7
        b.band([(1.500, 52 - w, a), (1.40, 24 - w, a), (1.28, 0 - w, a), (1.15, -26 - w, a), (1.05, -56 - w, a), (1.02, -92, a + .01 * i), (1.06, -132 + w, a), (1.18, -160 + w, a), (1.32, 172 + w, a), (1.45, 142 + w, a)], .017, .008, ton(col, 1 - .14 * i))
    b.kasten(b.auf(1.09, -40, .045), (.024, .060, .024), '#b8bcc6', rumpfgewicht(1.09), rot=b.lage(1.09, -40))


def ausweis(b, col='#58a0c0'):
    for v in (1, -1):
        strich(b, [b.auf(1.490, v * 34, .016), b.auf(1.40, v * 20, .018), b.auf(1.28, v * 8, .018), b.auf(1.20, v * 1.5, .018)], .012, (0, -1, 0), col, lambda q: rumpfgewicht(q.z), 1, False)
    b.platte(1.155, 0, (.064, .086, .008), farbe('#e8e4d8'), 5, .018)
    b.platte(1.172, 0, (.050, .030, .010), farbe(col), 5, .019)


# ---------- Kopf ----------
def haube(b, col, z0=1.765, weit=1.0, hoch=0.0, vorn=0.0, t=1.0):
    """Kuppel über dem Schädel, für Mütze, Kappe und Kopftuch"""
    g = 'Head'
    b.t = t
    b.loft([((0, .004 + vorn, z0), .1235 * weit, .1255 * weit, g, .35), ((0, .004, 1.835), .121 * weit, .122 * weit, g, .35), ((0, .004, 1.886 + hoch * .6), .101 * weit, .104 * weit, g, .35), ((0, .006, 1.918 + hoch), .056 * weit, .060 * weit, g, .35)], col)
    b.t = 1.0


def straehnen(b, far, von, bis, n, lang, oben=1.770, breit=.040, dick=.014):
    g = 'Head'
    for i in range(n):
        w = math.radians(von + i * (bis - von) / max(1, n - 1))
        q = Vector((math.sin(w) * .118, .020 - math.cos(w) * .112, oben))
        l = lang * (1 + .13 * ((i * 5) % 3))
        a, s, u = Vector((math.sin(w), -math.cos(w), 0)), Vector((math.cos(w), math.sin(w), 0)), Vector((0, 0, -1))
        W = {'UpperChest': .7, g: .3}
        b.t = .92 + .05 * (i % 3)
        b.loft([(q, breit, dick, g, 0), (q + u * l * .33 + a * .012, breit * 1.03, dick * 1.2, g, 0), (q + u * l * .68 + a * .020 + Y * .010, breit * .95, dick * 1.1, W, 0), (q + u * l + a * .014 + Y * .016 + s * .010 * ((i % 3) - 1), .008, .005, 'UpperChest', 0)], far[i % len(far)], s, a, unten=False)
    b.t = 1.0


def haare(b, p, haut):
    g, c, art = 'Head', p['haar'], p['frisur']
    hell, dunkel = mischen(c, '#ffffff', .16), mischen(c, '#000000', .32)
    far = (c, hell, dunkel, c)
    def kappe(col=dunkel, k=1.0):
        b.loft([((0, .056, 1.640), .094 * k, .060 * k, g, .3), ((0, .036, 1.740), .1175 * k, .094 * k, g, .3), ((0, .024, 1.832), .115 * k, .110 * k, g, .3), ((0, .016, 1.880), .096 * k, .098 * k, g, .3), ((0, .014, 1.902), .060 * k, .064 * k, g, .3)], col)
    def kranz(col=dunkel, oben=1.806):
        b.loft([((0, .056, 1.640), .094, .060, g, .3), ((0, .042, 1.700), .113, .084, g, .3), ((0, .038, 1.765), .1175, .092, g, .3), ((0, .040, oben), .112, .086, g, .3)], col)
    def scheitel():
        for v in (1, -1):
            for i in range(3):
                keil(b, (v * .006, -.078 + i * .064, 1.900 - .004 * i), (v, -.14 + i * .10, -.10), .115, .034, .016, far[(i + (v > 0)) % 4], g, (v * .1, 0, -.55))
    if art == 'lang':
        kappe()
        scheitel()
        straehnen(b, far, 62, 298, 8, .30)
    elif art == 'zopf':
        kappe()
        scheitel()
        b.kasten((0, .124, 1.780), (.042, .036, .040), '#c8402e', g)
        for i, (y, z, r) in enumerate(((.142, 1.752, .040), (.158, 1.690, .044), (.160, 1.620, .042), (.156, 1.550, .036), (.152, 1.485, .026))):
            b.t = 1.0 if i % 2 else .88
            b.loft([((0, y, z + .040), r * .8, r * .7, g if z > 1.6 else 'UpperChest', .4), ((0, y + .004, z), r, r * .85, g if z > 1.65 else {g: .4, 'UpperChest': .6} if z > 1.5 else 'UpperChest', .4), ((0, y, z - .034), r * .72, r * .6, g if z > 1.7 else 'UpperChest', .4)], far[i % 2])
        b.t = 1.0
    elif art == 'halbglatze':
        kranz()
        for i in range(3):
            keil(b, (-.030 + i * .030, -.030, 1.884), (.25, 1, .15), .110, .010, .008, far[i], g, (0, 0, -.2))
        straehnen(b, far, 78, 282, 7, .22, 1.745)
    elif art == 'iro':
        kranz(mischen(haut, '#3a3440', .45), 1.840)
        for i in range(7):
            y = -.088 + i * .036
            z = 1.884 - .0035 * abs(i - 2) ** 2.2
            keil(b, (.004 * (-1) ** i, y, z), (.06 * (-1) ** i, -.45 + i * .20, 1), .150 - .008 * abs(i - 2), .034, .030, (c, hell)[i % 2], g, (0, .10, 0), (0, 1, 0))
    elif art == 'vokuhila':
        kappe(c)
        for i in range(5):
            keil(b, ((i - 2) * .036, -.076 + abs(i - 2) * .008, 1.880), ((i - 2) * .12, -.75, .55), .070, .024, .020, far[i % 4], g, (0, 0, -.35))
        for v in (1, -1):
            keil(b, (v * .112, .000, 1.800), (v * .1, .3, -1), .100, .026, .012, hell, g)
        straehnen(b, far, 122, 238, 6, .34, 1.780, .036)
    elif art == 'locken':
        kappe(dunkel, 1.06)
        zufall = random.Random(5)
        for i in range(36):
            h, w = zufall.uniform(-.25, 1), zufall.uniform(-2.35, 2.35) + math.pi
            q = Vector((math.sin(w) * math.sqrt(max(.05, 1 - max(0, h) ** 2)) * .140, .016 - math.cos(w) * math.sqrt(max(.05, 1 - max(0, h) ** 2)) * .136, 1.800 + h * .118))
            if q.y < -.080 and q.z < 1.860:
                q.z = 1.880
            b.t = .86 + .10 * (i % 4)
            b.kasten(q, (.062, .062, .058), far[i % 4], g, rot=rot('x', zufall.uniform(-40, 40), 'z', zufall.uniform(0, 90)), spitz=(.62, .62))
        b.t = 1.0
    elif art == 'dreads':
        kappe()
        for i in range(13):
            w = math.radians(58 + i * 20.3)
            lang = .26 + .05 * ((i * 5) % 3)
            q = Vector((math.sin(w) * .112, .018 - math.cos(w) * .108, 1.800))
            a = Vector((math.sin(w), -math.cos(w), 0))
            b.t = .88 + .10 * (i % 3)
            b.loft([(q, .023, .022, g, 0), (q - Z * lang * .5 + a * .022, .024, .023, {g: .7, 'UpperChest': .3}, 0), (q - Z * lang + a * .024 + Y * .010, .014, .014, 'UpperChest', 0)], (c, mischen(c, '#d8a860', .35), dunkel)[i % 3], X, Y, n=5, unten=False)
            if i % 4 == 1:
                b.kasten(q - Z * lang * .80 + a * .024, (.034, .034, .022), '#d0a648', 'UpperChest')
        for i in range(5):
            keil(b, ((i - 2) * .034, -.060, 1.898), ((i - 2) * .35, .9, .1), .120, .017, .016, far[i % 4], g, (0, 0, -.4))
        b.t = 1.0
    elif art == 'buerste':
        kranz(mischen(haut, c, .72), 1.868)
        for i in range(4):
            for j in range(4):
                b.t = .9 + .06 * ((i * 3 + j) % 4)
                b.kasten(((i - 1.5) * .046, -.062 + j * .050, 1.892 - abs(i - 1.5) * .005 - (j == 3) * .010), (.046, .050, .044 + .006 * ((i + j) % 2)), (c, hell, dunkel)[(i + 2 * j) % 3], g, rot=rot('x', -6), spitz=(.72, .72))
        b.t = 1.0
    elif art == 'muetze':
        m = p['kopfton']
        kranz(dunkel, 1.780)
        haube(b, m, 1.800, 1.03, .030)
        b.loft([((0, .002, 1.790), .131, .133, g, .35), ((0, .002, 1.822), .134, .136, g, .35), ((0, .002, 1.842), .128, .130, g, .35)], ton(m, 1.35))
        b.kasten((0, -.136, 1.816), (.048, .010, .030), '#d8d0c0', g)
    elif art == 'kappe':
        # Schirm nach hinten, vorn das offene Band
        m = p['kopfton']
        kranz(dunkel, 1.780)
        haube(b, m, 1.800)
        b.loft([((0, .128, 1.800), .088, .010, g, .4), ((0, .185, 1.788), .078, .009, g, .4), ((0, .225, 1.774), .044, .007, g, .4)], ton(m, 1.4), X, Z)
        b.kasten((0, -.122, 1.812), (.110, .010, .014), ton(m, .6), g)
        for v in (1, -1):
            keil(b, (v * .040, -.108, 1.838), (v * .5, -.6, .4), .050, .018, .010, hell, g)
        straehnen(b, far, 120, 240, 5, .12, 1.735, .034)
    elif art == 'hut':
        m = p['kopfton']
        kranz(dunkel, 1.780)
        straehnen(b, far, 78, 282, 8, .16, 1.755)
        b.loft([((0, .004, 1.812), .126, .132, g, .4), ((0, .004, 1.880), .114, .122, g, .4), ((0, .004, 1.945), .094, .104, g, .4), ((0, .004, 1.955), .040, .080, g, .4)], m)
        b.loft([((0, .004, 1.818), .130, .136, g, .4), ((0, .004, 1.842), .127, .133, g, .4)], '#8a5a34', oben=False, unten=False)
        # Krempe, an den Seiten hochgebogen
        n = 14
        oben_, unten_ = [], []
        for r, dz in ((1.0, 0), (1.82, .0)):
            reihe = [Vector((math.cos(a) * .124 * r, .004 + math.sin(a) * .132 * r * (1.06 if r > 1 else 1), 1.816 + (r > 1) * (.052 * math.cos(a) ** 4 - .022 * math.sin(a) ** 2))) for a in (math.tau * i / n for i in range(n))]
            oben_.append([b._punkt(q + Z * .005, g) for q in reihe])
            unten_.append([b._punkt(q - Z * .005, g) for q in reihe])
        for i in range(n):
            k = (i + 1) % n
            b.t = 1.1 if i % 2 else .95
            b._flaeche([oben_[0][i], oben_[1][i], oben_[1][k], oben_[0][k]], m, 'Farbe')
            b._flaeche([unten_[0][k], unten_[1][k], unten_[1][i], unten_[0][i]], ton(m, .7), 'Farbe')
            b._flaeche([oben_[1][i], unten_[1][i], unten_[1][k], oben_[1][k]], ton(m, .8), 'Farbe')
        b.t = 1.0
    elif art == 'tuch':
        m = p['kopfton']
        kranz(dunkel, 1.770)
        haube(b, m, 1.796, 1.0, -.004)
        b.kasten((0, .132, 1.800), (.040, .030, .034), ton(m, .8), g)
        for v in (1, -1):
            keil(b, (v * .012, .138, 1.790), (v * .35, .35, -1), .110, .024, .010, m, g)
        for i in range(9):
            w = math.radians(-120 + i * 30)
            z = 1.822 + .030 * (i % 2)
            r = .1245 - .018 * (i % 2)
            q = Vector((math.sin(w) * r, .004 - math.cos(w) * r, z))
            n_ = Vector((math.sin(w), -math.cos(w), .35)).normalized()
            s = n_.cross(Z).normalized()
            b.plaettchen([q + s * .009 + n_ * .004, q + n_.cross(s) * .010 + n_ * .004, q - s * .009 + n_ * .004, q - n_.cross(s) * .010 + n_ * .004], n_, '#efe6d2', g)
        straehnen(b, far, 100, 260, 6, .10, 1.735, .034)


def bart(b, p, haut, f0, f1):
    g, c, art = 'Head', p.get('bartton', p['haar']), p.get('bart')
    hell, dunkel = mischen(c, '#ffffff', .14), mischen(c, '#000000', .30)
    def oberlippe(ende=1.630, dick=.013):
        for v in (1, -1):
            b.loft([((v * .004, -.126, 1.658), dick, dick * 1.1, g, .3), ((v * .034, -.123, 1.650), dick, dick, g, .3), ((v * .060, -.108, ende), dick * .7, dick * .7, g, .3)], hell, Z, Y)
    if art == 'voll':
        vollbart(b, c, 1.25)
    elif art == 'kurz':
        vollbart(b, c, .72)
    elif art in ('lang', 'geflochten'):
        vollbart(b, c, 1.0)
        gw = lambda z: g if z > 1.52 else {g: .5, 'UpperChest': .5} if z > 1.44 else 'UpperChest'
        if art == 'geflochten':
            for i in range(7):
                z = 1.560 - i * .038
                y = -.112 - .0155 * i
                b.t = 1.05 if i % 2 else .88
                b.kasten((.006 * (-1) ** i, y, z), (.074 - .006 * i, .056 - .003 * i, .056), (c, hell)[i % 2], gw(z), rot=rot('y', 20 * (-1) ** i), spitz=(.8, .85))
            b.t = 1.0
            b.kasten((0, -.214, 1.300), (.040, .038, .026), '#b8bcc6', 'UpperChest')
            keil(b, (0, -.216, 1.292), (0, -.1, -1), .050, .022, .018, hell, 'UpperChest')
        else:
            for i in range(5):
                x = (i - 2) * .036
                l = .27 - .035 * abs(i - 2)
                b.t = .90 + .07 * (i % 3)
                b.loft([((x, -.088 + abs(x) * .3, 1.590), .026, .026, g, 0), ((x * 1.05, -.140, 1.500), .028, .022, {g: .6, 'UpperChest': .4}, 0), ((x * .95, -.182, 1.500 - l * .5), .024, .017, 'UpperChest', 0), ((x * .7, -.212, 1.560 - l), .008, .006, 'UpperChest', 0)], (c, hell, dunkel)[i % 3], X, Y, unten=False)
            b.t = 1.0
    elif art == 'hufeisen':
        for v in (1, -1):
            b.loft([((v * .004, -.128, 1.657), .015, .017, g, .3), ((v * .034, -.125, 1.650), .017, .015, g, .3), ((v * .058, -.112, 1.622), .013, .012, g, .3), ((v * .062, -.104, 1.572), .010, .011, g, .3)], c, Z, Y)
        stoppeln(b, f0, f1, 24, c, 5)
    elif art == 'zwirbel':
        for v in (1, -1):
            b.loft([((v * .003, -.130, 1.656), .017, .017, g, .3), ((v * .036, -.128, 1.652), .016, .015, g, .3), ((v * .072, -.116, 1.656), .010, .010, g, .3), ((v * .096, -.108, 1.684), .005, .005, g, .3)], c, Z, Y)
        stoppeln(b, f0, f1, 16, c, 5)
    elif art == 'ziege':
        oberlippe(1.612, .009)
        b.loft([((0, -.100, 1.612), .030, .020, g, .3), ((0, -.112, 1.575), .032, .024, g, .3), ((0, -.112, 1.535), .018, .015, g, .3)], c)
        keil(b, (0, -.116, 1.548), (0, -.25, -1), .070, .018, .016, hell, g)
        stoppeln(b, f0, f1, 20, c, 5)
    elif art == 'koteletten':
        for v in (1, -1):
            b.loft([((v * .106, -.012, 1.745), .008, .024, g, .3), ((v * .108, -.024, 1.690), .012, .032, g, .3), ((v * .102, -.044, 1.640), .014, .038, g, .3), ((v * .088, -.064, 1.606), .010, .026, g, .3)], c)
        stoppeln(b, f0, f1, 24, c, 5)
    else:
        stoppeln(b, f0, f1, 60, p.get('bartton', p['haar']), 5)


def brille(b, art):
    g = 'Head'
    if art == 'sonne':
        for v in (1, -1):
            b.kasten((v * .050, -.132, 1.750), (.076, .012, .044), '#15151b', g, rot=rot('z', v * 9), spitz=(.88, .9))
            b.kasten((v * .056, -.139, 1.760), (.030, .003, .008), '#5a6a80', g, rot=rot('z', v * 9, 'y', v * 12))
            b.kasten((v * .104, -.060, 1.758), (.008, .130, .010), '#15151b', g)
        b.kasten((0, -.138, 1.758), (.030, .010, .010), '#15151b', g)
        return
    col = '#26222a' if art == 'eckig' else '#b8bcc6'
    for v in (1, -1):
        m = Vector((v * .050, -.134, 1.748))
        b.ring(m, rot('x', 90), .036, .005, col, g, 4 if art == 'eckig' else 8, (1.05, .86))
        b.kasten((v * .102, -.064, 1.758), (.007, .134, .008), col, g)
    b.kasten((0, -.137, 1.754), (.026, .008, .008), col, g)


def kopfkram(b, p, haut):
    g = 'Head'
    was = p.get('kram', ())
    if 'gehoerschutz' in was:
        # Hängt als Bügel um den Hals
        n = 9
        reihen = []
        for i in range(n):
            w = math.pi * i / (n - 1)
            a = Vector((math.cos(w), math.sin(w), 0))
            m = Vector((a.x * .128, .012 + a.y * .112, 1.505 + .022 * a.y))
            reihen.append([m + a * .008 + Z * .012, m - a * .008 + Z * .012, m - a * .008 - Z * .012, m + a * .008 - Z * .012])
        b.netz(reihen, ['UpperChest'] * n, lambda i, j: farbe('#26262f'))
        for v in (1, -1):
            b.loft([((v * .100, -.030, 1.500), .042, .030, 'UpperChest', .3), ((v * .128, -.040, 1.500), .046, .034, 'UpperChest', .3), ((v * .146, -.044, 1.500), .034, .024, 'UpperChest', .3)], '#d84a2a', Z, Y, n=7)
    if 'stirnlampe' in was:
        b.loft([((0, .004, 1.806), .127, .130, g, .35), ((0, .004, 1.830), .125, .128, g, .35)], '#c8402e', oben=False, unten=False)
        b.kasten((0, -.140, 1.820), (.052, .030, .038), '#26262f', g)
        b.kasten((0, -.157, 1.820), (.034, .006, .026), '#fff2c0', g)
    if 'headset' in was:
        b.loft([((.116, .012, 1.728), .036, .032, g), ((.142, .012, 1.728), .036, .032, g)], '#26262f', Z, Y, n=7)
        q, z = Vector((.138, -.010, 1.700)), Vector((.072, -.140, 1.632))
        d = (z - q).normalized()
        R = d.to_track_quat('Z', 'Y').to_matrix()
        b.loft([(q, .005, .005, g), (z, .005, .005, g)], '#26262f', R @ X, R @ Y, n=4)
        b.kugel(z, .015, '#c8402e', g, 5, 3)
    if 'pflaster' in was:
        b.kasten((0, -.152, 1.712), (.070, .010, .020), '#d8b48c', g, rot=rot('y', 14))
        b.kasten((0, -.158, 1.712), (.020, .004, .016), '#efdcc0', g, rot=rot('y', 14))
    if 'kippe' in was:
        b.kasten((.112, -.020, 1.772), (.009, .080, .009), '#efe8d8', g, rot=rot('x', 12))
        b.kasten((.112, .026, 1.782), (.0095, .024, .0095), '#c98a3a', g, rot=rot('x', 12))
    if 'nasenring' in was:
        b.ring((0, -.148, 1.664), rot('x', 78), .013, .003, '#d0a648', g, 6)
    if 'ohrringe' in was:
        for v in (1, -1):
            b.ring((v * .122, .010, 1.690), rot('y', 90, 'z', v * 20), .015, .0035, '#d8dce4', g, 6)
    if 'narbe' in was:
        strich(b, [(-.062, -.112, 1.790), (-.066, -.112, 1.745), (-.058, -.112, 1.700)], .008, (-.3, -1, 0), mischen(haut, '#f4d0c0', .6), g, 1.1)
    if 'stirnband' in was:
        b.loft([((0, .004, 1.800), .124, .127, g, .35), ((0, .004, 1.836), .122, .125, g, .35)], '#d84a7a', oben=False, unten=False)
        b.loft([((0, .004, 1.812), .1255, .1285, g, .35), ((0, .004, 1.823), .1255, .1285, g, .35)], '#efe6d2', oben=False, unten=False)


# ---------- Zusammenbau ----------
def arme(b, p, haut, col):
    art, dick = p.get('kleid', 'shirt'), p.get('arm', 1.0)
    x0 = .19 * b.sx
    for s, v in (('Left', 1), ('Right', -1)):
        u = s + 'LowerArm'
        if art == 'pulli':
            stoffarm(b, s, v, .070 * dick, col, .485, None, 1.06, ton(col, .7))
        elif art == 'unterhemd':
            stoffarm(b, s, v, .064 * dick, farbe(haut), .165, haut, .98, haut)
        else:
            stoffarm(b, s, v, .066 * dick, col, .095 if p.get('gerissen') else .165, haut, 1.05, ton(col, .7))
        if p.get('gerissen'):
            for i in range(6):
                a = math.tau * i / 6
                b.zacke((v * (x0 + .100), math.sin(a) * .086 * dick, 1.45 + math.cos(a) * .082 * dick), (v, 0, 0), .020, .040, ton(col, .8), s + 'UpperArm', 3)
        pranke(b, v, v * (x0 + .52), s + 'Hand', haut, 'faust', 1.16 * (.5 + .5 * dick), p.get('handschuh'))
        if art != 'pulli':
            f = p.get('armband', ('#c8402e', '#3a3230'))[v < 0]
            r = .5 + .5 * dick
            rohr(b, [((v * (x0 + .470), 0, 1.45), .054 * r, .058 * r, u), ((v * (x0 + .506), 0, 1.45), .052 * r, .056 * r, u)], f, Z, Y, 9, (1.0, .85), False)
            if p.get('nieten'):
                for i in range(6):
                    a = math.tau * i / 6
                    b.zacke((v * (x0 + .488), math.sin(a) * .056 * r, 1.45 + math.cos(a) * .052 * r), (0, math.sin(a), math.cos(a)), .010, .020, '#d8dce4', u, 4)
            # Tattoos auf dem Unterarm, bei freien Schultern auch oben
            blau = p.get('tinte', '#34507a')
            for i in range(1, 4):
                q = Vector((v * (x0 + .315 + i * .036), -.046 * dick, 1.45 + .062 * dick - i * .004))
                strich(b, [q, q + Vector((v * .010 * (-1) ** i, -.010, -.022))], .014 if i % 2 else .007, (0, -.7, .7), blau, u, 1, False)
            if art == 'unterhemd':
                R = .100 * dick
                for i in range(6):
                    a0, a1 = math.radians(-130 + i * 24), math.radians(-130 + (i + 1) * 24)
                    P = lambda d, a: Vector((v * (x0 + d), math.sin(a) * R, 1.45 + math.cos(a) * R * .97))
                    strich(b, [P(.075 + .035 * (i % 2), a0), P(.075 + .035 * ((i + 1) % 2), a1)], .014, P(0, (a0 + a1) / 2) - Vector((v * x0, 0, 1.45)), blau, s + 'UpperArm', 1, False)


def roadie(b, p):
    haut, col, hose_ = p['haut'], farbe(p['hemd']), p['hose']
    art = p.get('kleid', 'shirt')
    bund(b, hose_, p.get('guertel', '#6b4a2e'), p.get('schnalle', '#b8bcc6'), .930, .004, .048, 18)
    if p.get('kurz'):
        kurze_beine(b, hose_, haut, p['kurz'], p.get('stiefel', '#7a5a38'))
    else:
        beine(b, hose_, 1.10 * p.get('bein', 1.0), 1.08, p.get('stiefel', '#7a5a38'), '#3a3230', 'stiefel', gr=1.12, taschen=p.get('taschen', True), knie=ton(hose_, 1.5) if p.get('knie', True) else None)
    if art != 'pulli':
        # Der Bauch schaut unter dem zu kurzen Shirt heraus
        b.tuch((.955, 1.0, 1.07), lambda z, w: farbe(haut) if abs(w) < 100 else None, -.006, 16, teilen=False)
        b.punkt(1.005, 0, .012, ton(haut, .4), 6, -.004)
    if art == 'pulli':
        kapuzenpulli(b, col)
    elif art == 'unterhemd':
        ohne_aermel(b, col, haut)
    else:
        shirt(b, col, 1.010, .004)
    aufdruck(b, p)
    ueber = p.get('ueber')
    if ueber == 'kutte':
        kutte(b, farbe(p['kutte']), ton(p['kutte'], .6), ((1.39, 180, .15, .060, p['druck']), (1.26, 180, .13, .110, '#a83028'), (1.10, 160, .06, .05, '#d8b030'), (1.10, -158, .07, .045, '#4a7a9a'), (1.20, 58, .050, .044, '#c8402e'), (1.17, -52, .052, .040, '#d8d0c0'), (1.08, -48, .044, .040, '#5a8a5a')))
    elif ueber == 'weste':
        warnweste(b, p['kutte'])
    else:
        ruecken(b, p)
    if ueber == 'traeger':
        hosentraeger(b, farbe(p['kutte']))
    if ueber == 'kabel':
        kabel_umgehaengt(b, p['kutte'])
    if p.get('pass'):
        ausweis(b, p['pass'])
    # Löcher und Farbspritzer
    for z, w, r, c in ((1.12, 34, .012, haut), (1.09, -40, .010, haut), (1.17, -30, .010, '#a8a49c')) if ueber not in ('kutte', 'weste') and art == 'shirt' else ():
        b.plaettchen([b.auf(z + math.sin(a) * r, w + math.cos(a) * r * 260, AB) for a in (0, 1.2, 2.4, 3.5, 4.9)], (math.sin(math.radians(w)), -math.cos(math.radians(w)), 0), c, rumpfgewicht(z))
    werkzeug(b, p.get('gurt', 'voll'))
    arme(b, p, haut, col)
    ab = len(b.v)
    nacken(b, haut, p.get('hals', 1.04), 1)
    k = p.get('kopf', {})
    schatten = mischen(haut, p.get('bartton', p['haar']), .22)
    f0, f1 = schaedel(b, haut, k.get('breit', 1.02), k.get('kiefer', 1.08), schatten, 1.66, kiefer_tief=k.get('kinn', 0))
    b.loft([((0, -.034, 1.530), .062, .056, {'Neck': .4, 'Head': .6}, .4), ((0, -.034, 1.580), .082, .068, 'Head', .4)], haut)
    nase(b, haut, k.get('nase', 1.25), mischen(haut, '#c8503e', k.get('rot', .42)), k.get('knick', 0), k.get('lang', 1.0))
    blick(b, haut, k.get('auge', .0245), '#eee0d4', k.get('iris', '#4a3a2a'), (0, -2), k.get('lid', 10), -18, 0, k.get('braue', mischen(p['haar'], '#000000', .25)), k.get('neigung', 2), .000, k.get('dick', .022), mischen(haut, '#7a4048', .40))
    mund(b, haut, k.get('mund', 'reden'), k.get('mundweite', .046), 1.636, k.get('zahn', '#dcc890'), schief=k.get('schief', 0))
    for v in (1, -1):
        ohr(b, v, (v * .105, .016, 1.725), k.get('ohr', .076), haut, 'Head', .30)
    haare(b, p, haut)
    bart(b, p, haut, f0, f1)
    if p.get('brille'):
        brille(b, p['brille'])
    kopfkram(b, p, haut)
    kopfmass(b, ab, k.get('gross', 1.04))


def R(nr, haut, hemd, hose, haar, frisur, bart_, **k):
    return dict(dict(name='roadie_%d' % nr, bauen=roadie, sx=1.32, haut=haut, hemd=hemd, hose=hose, haar=haar, frisur=frisur, bart=bart_, profil=fass(), relief=hemdfalten, druck='#e8e2d2'), **k)


ROADIES = (
    # 1: der Klassiker, Mähne und Vollbart
    R(1, '#e8b898', '#2a2a34', '#6a5a42', '#6b4a2e', 'lang', 'voll', band='KROM', motiv='schaedel'),
    # 2: klein und rund, rotes Kopftuch, gelber Lautsprecher
    R(2, '#8a5a3c', '#2c262a', '#4e5260', '#2a1e18', 'tuch', 'hufeisen', profil=fass(1.10, 1.06), sx=1.26, kopfton='#a8302c', band='WUMMS', motiv='box', druck='#e0b030', gurt='zange', kopf=dict(breit=1.05, kiefer=1.14, nase=1.45, mund='grimmig', neigung=14)),
    # 3: grauer Tontechniker mit Brille und Gehörschutz
    R(3, '#b87a58', '#24282c', '#5a5048', '#8a8a94', 'halbglatze', 'kurz', profil=fass(.94, .96), sx=1.24, arm=.92, band='LAUT', motiv=None, druck='#d8d0c0', brille='rund', **{'pass': '#58a0c0'}, kram=('gehoerschutz',), gurt='funk', knie=False, kopf=dict(breit=.98, kiefer=1.0, nase=1.35, lid=18, mund='strich', neigung=-6)),
    # 4: Riese mit Glatze, geflochtenem Bart und Kutte
    R(4, '#d99a78', '#26262e', '#3a3c46', '#a8502a', 'glatze', 'geflochten', kleid='unterhemd', ueber='kutte', kutte='#46536e', profil=fass(1.06, 1.12), sx=1.46, arm=1.20, hals=1.2, motiv=None, stiefel='#2c2a2e', kram=('ohrringe', 'narbe'), knie=False, gurt='zange', kopf=dict(breit=1.07, kiefer=1.18, kinn=.008, nase=1.15, knick=.008, mund='grimmig', neigung=20, dick=.026, gross=1.06)),
    # 5: Punk mit grünem Kamm, Ärmel abgerissen
    R(5, '#e8b898', '#28242e', '#3a2a34', '#5aa03a', 'iro', '', bartton='#4a3a2a', profil=fass(.90, .94), sx=1.24, arm=.94, gerissen=True, nieten=True, armband=('#26262f', '#26262f'), band='NEIN', motiv='blitz', druck='#e84a7a', stiefel='#7a2a2a', guertel='#26262f', kram=('nasenring', 'ohrringe'), gurt='band', kopf=dict(breit=.97, kiefer=1.02, nase=1.05, rot=.25, lid=4, neigung=16, braue='#4a3a2a', schief=.007)),
    # 6: kleiner Kistenschlepper mit Mütze und Kapuzenpulli
    R(6, '#d99a78', '#262a30', '#5a4a34', '#573020', 'muetze', 'ziege', kopfton='#5a6a3a', kleid='pulli', profil=fass(1.08, 1.04), sx=1.28, band='TON', bandhoch=1.245, motiv=None, druck='#8fc0b0', handschuh='#c8903a', gurt='funk', kopf=dict(breit=1.04, kiefer=1.10, nase=1.30, lid=22, neigung=-10, mund='strich')),
    # 7: Lichtmann mit Warnweste, Kappe verkehrt herum und Stirnlampe
    R(7, '#5f3d2a', '#24242c', '#4a4e58', '#1e1614', 'kappe', '', kopfton='#26262f', ueber='weste', kutte='#e07a20', motiv=None, druckhoch=1.2, kram=('stirnlampe',), handschuh='#5a5a66', armband=('#e0b030', '#e0b030'), kopf=dict(breit=1.0, kiefer=1.12, nase=1.40, rot=.15, mund='reden', neigung=4, zahn='#f0ead8')),
    # 8: Veteran mit Hut, weißem Bart und Sonnenbrille
    R(8, '#d99a78', '#26242a', '#5a4632', '#d8d4cc', 'hut', 'lang', kopfton='#5a4030', profil=fass(1.02, .96), sx=1.22, arm=.92, band=None, motiv='krone', druck='#d8b050', druckhoch=1.13, brille='sonne', guertel='#3a2a22', schnalle='#e0b84a', stiefel='#8a5a34', knie=False, taschen=False, gurt='funk', kopf=dict(nase=1.45, kiefer=1.0, neigung=0)),
    # 9: Lockenkopf mit Hosenträgern, Headset und eckiger Brille
    R(9, '#5f3d2a', '#2a2a30', '#6a6456', '#241a16', 'locken', 'kurz', ueber='traeger', kutte='#c83a30', profil=fass(1.05, 1.0), band=None, motiv='stecker', druck='#e8e2d2', brille='eckig', kram=('headset',), armband=('#3a3230', '#d8b030'), kopf=dict(breit=.99, nase=1.35, rot=.12, lid=6, neigung=-4)),
    # 10: Vokuhila, Unterhemd, kurze Hose und Tennissocken
    R(10, '#e8b898', '#2a262e', '#3e4a5e', '#c79a55', 'vokuhila', 'zwirbel', kleid='unterhemd', kurz='#e8e2d2', profil=fass(1.12, 1.0), sx=1.36, arm=1.08, band=None, motiv='pfeil', druck='#e8c040', druckhoch=1.18, kram=('stirnband',), gurt='zange', armband=('#efe6d2', '#d84a7a'), stiefel='#6a5a48', kopf=dict(breit=1.02, kiefer=1.16, kinn=.006, nase=1.10, neigung=10, mund='grimmig')),
    # 11: Kabelmann mit Dreads
    R(11, '#8a5a3c', '#262c2a', '#5a5a4a', '#3a2820', 'dreads', 'ziege', ueber='kabel', kutte='#e07a2a', profil=fass(.96, .94), sx=1.22, arm=.90, band=None, motiv=None, druck='#c8d06a', kram=('nasenring',), gurt='band', knie=False, kopf=dict(breit=.97, kiefer=1.0, nase=1.20, rot=.15, lid=28, neigung=-12, mund='reden')),
    # 12: Muttersöhnchen mit Bürstenschnitt und Pflaster
    R(12, '#e8b898', '#28262c', '#54503e', '#8a4a26', 'buerste', 'koteletten', profil=fass(1.0, 1.08), sx=1.40, arm=1.10, band='MUTTI', motiv='herz', druck='#e8e2d2', kram=('pflaster', 'kippe'), gurt='band', kopf=dict(breit=1.06, kiefer=1.20, kinn=.010, nase=1.05, knick=-.006, lid=8, neigung=22, dick=.026, ohr=.092, mund='grimmig')),
    # 13: Hüne mit silbernem Zopf, Vollbart und Kutte in Weinrot
    R(13, '#b87a58', '#2a282c', '#3e4236', '#b8b4ac', 'zopf', 'voll', ueber='kutte', kutte='#6e2a34', profil=fass(1.04, 1.10), sx=1.44, arm=1.14, hals=1.12, motiv=None, druck='#d8b050', guertel='#26262f', schnalle='#e0b84a', stiefel='#3a2a22', kram=('ohrringe',), armband=('#26262f', '#8a5a34'), gurt='voll', knie=False, kopf=dict(breit=1.03, kiefer=1.12, nase=1.38, rot=.55, lid=14, mund='grimmig', neigung=12)),
    # 14: Jungspund mit Schnauzer, Kapuzenpulli, kurzer Hose und Stirnband
    R(14, '#8a5a3c', '#2c2a34', '#4a5a4e', '#1e1816', 'vokuhila', 'hufeisen', kleid='pulli', kurz='#d84a7a', profil=fass(.98, .92), sx=1.18, arm=.88, band='BASS', bandhoch=1.245, motiv=None, druck='#e8c040', brille='rund', kram=('kippe',), handschuh='#4a7a9a', gurt='funk', stiefel='#c8b48a', kopf=dict(breit=.96, kiefer=.98, nase=1.15, rot=.10, lid=16, neigung=-8, mund='reden')),
)
