"""Till und das knutschende Pärchen, dazu die Bewegungen im Backstage: sitzen_wichtig, knutschen_1 und _2, wach_plattenkoffer, wach_portraet.
Figuren: blender -b --python-exit-code 1 -P quellen/figuren.py -- modelle --kerle=till,paar_1,paar_2
Bewegungen: blender -b --python-exit-code 1 -P quellen/vip.py -- modelle"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kerle import *
from roadies import haare, bart, brille, kopfkram, straehnen

SCHLANK = ((.80, (.142, .106, .112)), (.90, (.150, .112, .116)), (.98, (.146, .110, .110)), (1.06, (.142, .108, .106)), (1.18, (.158, .116, .112)), (1.31, (.182, .126, .122)), (1.40, (.186, .116, .122)), (1.45, (.166, .096, .110)), (1.485, (.124, .082, .094)), (1.51, (.094, .074, .082)))
KURVE = ((.80, (.158, .114, .134)), (.90, (.166, .118, .138)), (.98, (.146, .108, .112)), (1.08, (.124, .098, .098)), (1.18, (.136, .108, .102)), (1.29, (.156, .138, .108)), (1.36, (.162, .126, .108)), (1.42, (.158, .100, .104)), (1.46, (.136, .086, .096)), (1.51, (.086, .070, .076)))


def hosenbeine(b, col, m=1.0, ende=.10, falte=True, haut=None):
    """Schmale Hose, ab ende abwärts frei für Socken oder Schuhe"""
    for s, v in (('Left', 1), ('Right', -1)):
        o, u = s + 'UpperLeg', s + 'LowerLeg'
        x = lambda z, y=0.0: (v * (.098 + .016 * (.93 - z) / .84), y, z)
        ab = len(b.v)
        rohr(b, [(x(ende, .012), .058 * m, .066 * m, u, .74), (x(ende + .03, .012), .060 * m, .068 * m, u, 1.05), (x(.230, .013), .060 * m, .070 * m, u, .96), (x(.340, .014), .066 * m, .078 * m, u, 1.02), (x(.440, .004), .064 * m, .074 * m, {o: .2, u: .8}, .88), (x(.505), .068 * m, .078 * m, {o: .55, u: .45}, 1.05),
                 (x(.600), .078 * m, .090 * m, o), (x(.720), .088 * m, .102 * m, o, 1.03), (x(.830), .092 * m, .110 * m, {o: .8, 'Hips': .2}, .95), (x(.915), .082 * m, .102 * m, {o: .4, 'Hips': .6})], col, X, Y, 8, (1.05, .98, .94, .91, .95, 1.06, 1.09, .98), False)
        knittern(b, ab, .0055, 22, lambda p: Vector((x(p.z)[0], 0, p.z)))
        if falte:
            strich(b, [Vector((x(.86)[0], -.108 * m, .86)), Vector((x(.60)[0], -.092 * m, .60)), Vector((x(.50)[0], -.080 * m, .50))], .007, (0, -1, 0), col, {o: .8, u: .2}, 1.16)


def sockenfuss(b, v, col, streif):
    """Fuß in der Socke, mit Bündchen, Ferse und einem Loch für den großen Zeh"""
    s = 'Left' if v > 0 else 'Right'
    u, g = s + 'LowerLeg', s + 'Foot'
    x = v * .114
    rohr(b, [((x, .012, .055), .040, .046, {u: .4, g: .6}, .85), ((x, .012, .095), .042, .048, u, 1.0), ((x, .012, .150), .046, .054, u, 1.05), ((x, .012, .195), .049, .058, u, .9)], col, X, Y, 8, (1.0, .9), False)
    for z in (.150, .176):
        rohr(b, [((x, .012, z - .007), .049, .058, u), ((x, .012, z + .007), .050, .059, u)], streif, X, Y, 8, None, False)
    b.loft([((x, .074, .036), .028, .028, g, .4, streif), ((x, .046, .042), .040, .040, g, .4), ((x, -.010, .044), .041, .042, g, .4), ((x + v * .004, -.070, .034), .046, .031, g, .4), ((x + v * .004, -.118, .026), .046, .023, g, .4, streif), ((x, -.150, .022), .030, .016, g, .4, streif)], col, X, Z)
    b.kasten((x - v * .022, -.146, .030), (.022, .024, .018), b.p['haut'], g, spitz=(.8, .8))


def till(b, p):
    """Gründer: weißer Anzug, dunkles Hemd zu weit offen, zwei verschiedene Socken, keine Schuhe."""
    haut, anzug, hemd = p['haut'], farbe(p['hemd']), farbe(p['unter'])
    bund(b, p['hose'], '#6b4a2e', '#d0a648', .945, .002, .036, 18)
    hosenbeine(b, p['hose'], 1.0, .165)
    sockenfuss(b, 1, '#3f7d5a', '#e8e0c8')
    sockenfuss(b, -1, '#d89c25', '#7a3a5a')
    # Hemd, drei Knöpfe zu weit offen
    brust = lambda z, w: z > 1.30 and abs(w) < (z - 1.30) * 190
    b.tuch((.965, 1.06, 1.18, 1.30, 1.36, 1.42, 1.51), lambda z, w: None if abs(w) > 60 else farbe(haut) if brust(z, w) else hemd, .002, 18, lambda z, w: 1.12 if round(w / 18) % 2 else .92)
    for i in range(3):
        b.punkt(1.00 + i * .09, 0, .007, farbe('#d8d0c0'), 4, .006)
    for v in (1, -1):
        b.latz(((1.315, 3), (1.40, 6), (1.47, 7)), .008, .006, hemd, v * 17)
        b.kasten((v * .058, -.066, 1.520), (.070, .022, .060), ton(hemd, 1.25), 'UpperChest', rot=rot('x', 24, 'z', v * 34, 'y', v * 18), spitz=(.6, .8))
    strich(b, [b.auf(1.47, 20, .008), b.auf(1.36, 6, .010), b.auf(1.325, 0, .011), b.auf(1.36, -6, .010), b.auf(1.47, -20, .008)], .006, (0, -1, 0), '#d8b050', 'UpperChest', 1.1, False)
    b.platte(1.315, 0, (.020, .024, .008), farbe('#d8b050'), 45, .012)
    # Sakko: offen, mit Revers, Taschen und einer Socke als Einstecktuch
    offen = lambda z: weich(z, ((.84, 40), (.98, 25), (1.08, 16), (1.20, 21), (1.32, 33), (1.42, 42), (1.50, 46)))
    dick = lambda z, w: weich(z, ((.84, .040), (.96, .024), (1.08, .018), (1.25, .022), (1.42, .020), (1.5, .016))) + .004 * dreieckig(z * 8 + abs(w) * .02)
    zs = (.835, .875, .96, 1.05, 1.14, 1.24, 1.34, 1.42, 1.50)
    b.tuch(zs, lambda z, w: None if abs(w) < offen(z) or z < .95 and abs(w) > 172 else anzug, dick, 18, lambda z, w: (.82 if z < .86 else 1.05 if dreieckig(z * 8 + abs(w) * .02) > 0 else .93), unten=False)
    for v in (1, -1):
        b.band([(z, v * (offen(z) + 1), dick(z, 20) + .001) for z in (.840, .90, .98, 1.05)], .020, .005, ton(anzug, .90))
        for z0, w0, z1, w1, br in ((1.075, 17, 1.20, 25, .040), (1.20, 25, 1.33, 37, .062), (1.33, 37, 1.415, 42, .070)):
            b.band([(z0, v * w0, dick(z0, 20) + .006), ((z0 + z1) / 2, v * (w0 + w1) / 2, dick(z1, 30) + .007), (z1, v * w1, dick(z1, 30) + .006)], br, .005, ton(anzug, .84))
        b.band([(1.415, v * 44, .024), (1.465, v * 58, .024), (1.500, v * 92, .020), (1.505, v * 140, .020), (1.505, v * 178, .020)], .052, .007, ton(anzug, .88))
        b.platte(.985, v * 62, (.120, .048, .008), ton(anzug, .90), v * -4, dick(.985, 60) + .004)
        strich(b, [b.auf(1.006, v * 40, dick(1, 40) + .010), b.auf(1.002, v * 82, dick(1, 80) + .010)], .008, (v, -1, 0), anzug, rumpfgewicht(1.0), .55)
    b.punkt(1.075, 15, .012, farbe('#6b4a2e'), 6, .026)
    b.platte(1.335, 46, (.074, .014, .006), ton(anzug, .74), 6, .028)
    for i, (dw, h) in enumerate(((-4, .036), (0, .048), (4.5, .034))):
        b.platte(1.352, 46 + dw, (.024, h, .006), farbe(('#d89c25', '#c83a50', '#3f7d5a')[i]), -12 + i * 14, .031, (.5, 1))
    # Anstecker mit Socke am Revers
    b.punkt(1.345, -38, .021, farbe('#e84a7a'), 8, .036)
    b.platte(1.350, -38, (.010, .022, .006), farbe('#f2efe8'), 0, .044)
    b.platte(1.341, -39.5, (.018, .009, .006), farbe('#f2efe8'), 0, .044)
    for s, v in (('Left', 1), ('Right', -1)):
        stoffarm(b, s, v, .056, anzug, .470, None, 1.05, ton(anzug, .86))
        x0 = .19 * b.sx
        rohr(b, [((v * (x0 + .470), 0, 1.45), .046, .050, s + 'LowerArm'), ((v * (x0 + .505), 0, 1.45), .045, .049, s + 'LowerArm')], hemd, Z, Y, 6, None, False)
        pranke(b, v, v * (x0 + .52), s + 'Hand', haut, 'offen', .94)
        if v > 0:
            b.ring((x0 + .512, 0, 1.45), rot('y', 90), .044, .008, '#d0a648', s + 'LowerArm', 6)
            b.kasten((x0 + .512, 0, 1.497), (.034, .034, .012), '#26262f', s + 'LowerArm')
    # Kopf: zu glatt, zu weiße Zähne, nach hinten gegelt
    ab = len(b.v)
    nacken(b, haut, .90)
    f0, f1 = schaedel(b, haut, .95, .98, mischen(haut, '#7a5a50', .14), 1.655)
    b.loft([((0, -.030, 1.530), .056, .050, {'Neck': .4, 'Head': .6}, .4), ((0, -.032, 1.582), .074, .062, 'Head', .4)], haut)
    nase(b, haut, 1.02, mischen(haut, '#d86a5a', .30), .003, 1.06)
    blick(b, haut, .0238, '#f4efe8', '#4a7a86', (2, 2), 20, -20, 0, '#2d2018', -4, .006, .017, mischen(haut, '#8a5a60', .30))
    mund(b, haut, 'reden', .050, 1.634, '#ffffff', -.1125, .010, .019, .005)
    for v in (1, -1):
        ohr(b, v, (v * .099, .016, 1.725), .070, haut, 'Head', .24)
    c, hell, dunkel = p['haar'], mischen(p['haar'], '#c89a6a', .22), mischen(p['haar'], '#000000', .30)
    b.loft([((0, .054, 1.640), .086, .058, 'Head', .3), ((0, .040, 1.710), .106, .082, 'Head', .3), ((0, .034, 1.780), .110, .090, 'Head', .3), ((0, .024, 1.838), .106, .102, 'Head', .3), ((0, .016, 1.876), .088, .092, 'Head', .3)], mischen(haut, c, .80))
    for i in (1, 2, 3, 4, 5):
        x_ = (i - 3) * .036
        b.t = .94 + .06 * (i % 3)
        b.loft([((x_, -.094 + abs(i - 3) * .008, 1.852 - abs(i - 3) * .004), .017, .012, 'Head', .3), ((x_ * 1.05, -.066, 1.898 - abs(i - 3) * .006), .018, .016, 'Head', .3), ((x_ * 1.05, .010, 1.912 - abs(i - 3) * .008), .018, .014, 'Head', .3), ((x_ * .95, .085, 1.880 - abs(i - 3) * .006), .017, .013, 'Head', .3), ((x_ * .75, .136, 1.810), .013, .011, 'Head', .3), ((x_ * .8, .152, 1.764 - .010 * (i % 2)), .004, .004, 'Head', .3)], (c, hell, dunkel)[i % 3], X, Vector((0, .3, .95)).normalized())
    b.t = 1.0
    # Kopfhörer im Ohr, er telefoniert vielleicht
    b.kasten((-.112, -.004, 1.722), (.014, .016, .018), '#f4f1ea', 'Head')
    # Weißer Rest unter der Nase
    b.plaettchen([(-.020, -.1275, 1.660), (-.006, -.1310, 1.658), (-.008, -.1310, 1.664), (-.018, -.1275, 1.666)], (0, -1, 0), '#ffffff', 'Head')
    kopfmass(b, ab, 1.03)


def pfeilshirt(b, p):
    """Shirt mit weißem Pfeil auf jeder Seite, er läuft vom Rücken nach vorn und zeigt immer auf den anderen."""
    col, weiss = farbe(p['hemd']), '#f2efe6'
    saum = .930
    b.tuch([z for z in (saum, .965, 1.03, 1.10, 1.17, 1.235, 1.30, 1.36, 1.43, 1.51)], lambda z, w: col, lambda z, w: .012 if z < .95 else .010, 18, lambda z, w: .80 if z < .96 else 1.07 if round(w / 20) % 2 else .94)
    rohr(b, [((0, .006, 1.480), .096, .086, 'UpperChest'), ((0, .008, 1.508), .090, .080, 'UpperChest'), ((0, .010, 1.512), .080, .072, 'UpperChest', .6)], ton(col, .74), X, Y, 9, None, False)
    z0, a = p['pfeil'], .017
    for v in (1, -1):
        n = lambda w: b.lage(z0, w) @ Z
        for i in range(5):
            w0, w1 = 146 - i * 15, 146 - (i + 1) * 15
            b.plaettchen([b.auf(z0 - .021, v * w0, a), b.auf(z0 - .021, v * w1, a), b.auf(z0 + .021, v * w1, a), b.auf(z0 + .021, v * w0, a)], n(v * (w0 + w1) / 2), weiss, rumpfgewicht(z0))
        b.plaettchen([b.auf(z0 - .056, v * 72, a), b.auf(z0, v * 72, a), b.auf(z0 - .003, v * 46, a)], n(v * 62), weiss, rumpfgewicht(z0))
        b.plaettchen([b.auf(z0 + .056, v * 72, a), b.auf(z0, v * 72, a), b.auf(z0 - .003, v * 46, a)], n(v * 62), weiss, rumpfgewicht(z0))
    b.schrift(p['wort'], z0 + .075, 180, .060, 58 / len(p['wort']), .012, weiss, a)


def paar(b, p):
    haut, col = p['haut'], farbe(p['hemd'])
    bund(b, p['hose'], p['guertel'], '#b8bcc6', .930, .002, .036, 16)
    hosenbeine(b, p['hose'], p.get('bein', 1.0), .10, False)
    for v in (1, -1):
        schuh(b, v, ('Left' if v > 0 else 'Right') + 'Foot', p['schuh'], '#ece6d8', 'turn', p.get('fuss', 1.08), 1.0, weiss_akzent(p), '#f2efe8', .114)
    pfeilshirt(b, p)
    r = p.get('arm', .052)
    for s, v in (('Left', 1), ('Right', -1)):
        stoffarm(b, s, v, r, col, .165, haut, 1.05, ton(col, .74))
        pranke(b, v, v * (.19 * b.sx + .52), s + 'Hand', haut, 'offen', p.get('hand', .96))
        x0 = .19 * b.sx
        for i, c in enumerate(p['baender']):
            b.ring((v * (x0 + .492 - i * .016), 0, 1.45), rot('y', 90), r * .80, .006, c, s + 'LowerArm', 8)
    ab = len(b.v)
    nacken(b, haut, p.get('hals', .90))
    f0, f1 = schaedel(b, haut, *p['kopf'], None, 1.655)
    b.loft([((0, -.030, 1.530), .054, .048, {'Neck': .4, 'Head': .6}, .4), ((0, -.032, 1.582), .072, .060, 'Head', .4)], haut)
    nase(b, haut, p['nase'], None, 0)
    blick(b, haut, .0232, '#efe6da', '#3a2a20', (0, 0), 22, -20, 0, mischen(p['haar'], '#000000', .3), p['braue'], .006, p['brauendick'], None, p['frau'])
    mund(b, haut, 'strich', .040, 1.634, '#efe8dc', -.1125, .002, .004, 0, p['lippe'])
    for v in (1, -1):
        ohr(b, v, (v * .100, .016, 1.725), .066, haut, 'Head', .24)
    if p['frisur'] == 'dutt':
        krause(b, p, haut)
    else:
        haare(b, p, haut)
        bart(b, p, haut, f0, f1)
    if p['frau']:
        for v in (1, -1):
            b.ring((v * .112, .012, 1.664), rot('y', 90, 'z', v * 20), .026, .004, '#e0b84a', 'Head', 8)
    kopfmass(b, ab, 1.02)


def weiss_akzent(p):
    return '#d34d32' if p['frau'] else '#e8c040'


def krause(b, p, haut):
    """Hoher Dutt aus krausem Haar mit Tuch"""
    g, c = 'Head', p['haar']
    hell, dunkel = mischen(c, '#8a5a3c', .30), mischen(c, '#000000', .3)
    b.loft([((0, .056, 1.650), .088, .056, g, .3), ((0, .040, 1.740), .110, .086, g, .3), ((0, .028, 1.828), .110, .104, g, .3), ((0, .018, 1.874), .092, .092, g, .3)], c)
    b.loft([((0, .012, 1.836), .114, .114, g, .35), ((0, .016, 1.872), .098, .098, g, .35)], '#e8c040', oben=False, unten=False)
    zufall = random.Random(8)
    for i in range(30):
        h, w = zufall.uniform(-.5, 1), zufall.uniform(0, math.tau)
        r = math.sqrt(max(.05, 1 - h * h))
        b.t = .86 + .1 * (i % 4)
        b.kasten((math.cos(w) * r * .094, .046 + math.sin(w) * r * .090, 1.950 + h * .078), (.058, .058, .054), (c, hell, dunkel)[i % 3], g, rot=rot('x', zufall.uniform(-40, 40), 'z', zufall.uniform(0, 90)), spitz=(.62, .62))
    b.t = 1.0
    b.kugel((0, .046, 1.950), .080, dunkel, g, 8, 5)
    for v in (1, -1):
        keil(b, (v * .096, -.062, 1.790), (v * .15, -.1, -1), .090, .012, .010, c, g, (v * .15, .1, 0))


LEUTE = (
    dict(name='till', bauen=till, sx=1.02, haut='#e8b898', hemd='#f2efe8', unter='#2a2a34', hose='#f2efe8', haar='#2d2018', profil=SCHLANK),
    dict(name='paar_1', bauen=paar, sx=1.10, haut='#8a5a3c', hemd='#d34d32', hose='#2f3f5a', haar='#241a16', frisur='locken', bart='kurz', profil=SCHLANK, frau=False, guertel='#6b4a2e', schuh='#e8e2d6', wort='MEINS', pfeil=1.215, arm=.056,
         kopf=(.98, 1.04), nase=1.12, braue=4, brauendick=.022, lippe='#7a4038', baender=('#e8c040', '#3f7d5a')),
    dict(name='paar_2', bauen=paar, sx=.92, haut='#5f3d2a', hemd='#d34d32', hose='#2f3f5a', haar='#1c1412', frisur='dutt', bart=None, profil=KURVE, frau=True, guertel='#d8d0c0', schuh='#f0ece2', wort='MEINS', pfeil=1.170, arm=.046, hand=.86, hals=.80, bein=.94, fuss=.98,
         kopf=(.93, .92), nase=.90, braue=-6, brauendick=.014, lippe='#a83a44', baender=('#e84a7a', '#e8c040', '#58a0c0')),
)


# ---------- Bewegungen ----------
def nach(von, zu):
    return Vector(von).rotation_difference(Vector(zu).normalized()).to_matrix()


def haltung(rumpf=(), arme=(), beine_=(), huefte=(0, 0, 0), kopf=None, haende=None):
    """Haltung aus Richtungen im Raum statt aus Winkeln. rumpf: Drehungen für Hips, Spine, Chest, Neck, Head.
    arme und beine_: je Seite (oben, unten[, Fuß bleibt waagerecht])."""
    p, G = {}, {}
    eltern = Matrix.Identity(3)
    for n in ('Hips', 'Spine', 'Chest', 'UpperChest', 'Neck', 'Head'):
        R = dict(rumpf).get(n, Matrix.Identity(3))
        p[n] = R
        eltern = eltern @ R
        G[n] = eltern
    for s, (o, u) in dict(arme).items():
        x = (1, 0, 0) if s == 'Left' else (-1, 0, 0)
        Go = nach(x, o)
        Gu = nach(x, u)
        p[s + 'UpperArm'] = G['UpperChest'].inverted() @ Go
        p[s + 'LowerArm'] = Go.inverted() @ Gu
        if haende and s in haende:
            p[s + 'Hand'] = haende[s]
    for s, (o, u, fuss) in dict(beine_).items():
        Go, Gu = nach((0, 0, -1), o), nach((0, 0, -1), u)
        p[s + 'UpperLeg'] = G['Hips'].inverted() @ Go
        p[s + 'LowerLeg'] = Go.inverted() @ Gu
        p[s + 'Foot'] = Gu.inverted() @ (fuss if fuss is not None else Gu)
    p['_hips'] = huefte
    return p


def clips():
    a = {}
    flach = Matrix.Identity(3)

    # Till: ein Bein übergeschlagen, linker Arm auf der Lehne, die rechte Hand erklärt die Welt
    def wichtig(hand, nick, dreh, wippt=0):
        return haltung(dict(Hips=rot('x', -10), Spine=rot('x', 4), Chest=rot('x', 6, 'z', dreh * .3), Neck=rot('x', nick * .4), Head=rot('x', nick, 'z', dreh, 'y', dreh * .3)),
                       dict(Left=((.86, .30, -.18), (.90, .12, .30)), Right=hand),
                       dict(Left=((.14, -1, .02), (.06, -.16, -1), flach), Right=((-.36, -1, .16), (.93, -.10, -.06), rot('y', -76 + wippt, 'z', 10))), (0, 0, -.40))
    offen_ = ((-.42, -.34, -.82), (-.10, -.92, .34))
    zeigt = ((-.40, -.46, -.76), (.16, -.80, .62))
    weit = ((-.62, -.30, -.62), (-.66, -.66, .34))
    herz = ((-.44, -.20, -.84), (.72, -.62, .26))
    a['sitzen_wichtig'] = (True, [(0, wichtig(offen_, -4, 0)), (14, wichtig(zeigt, -8, 10, 8)), (24, wichtig(((-.40, -.46, -.76), (.10, -.88, .46)), 0, 12, -4)), (36, wichtig(zeigt, -6, 8, 6)), (54, wichtig(weit, -12, -14)), (66, wichtig(((-.60, -.34, -.60), (-.50, -.80, .30)), -6, -10, 8)),
                                  (84, wichtig(herz, 4, 4)), (98, wichtig(herz, 0, -6, 6)), (120, wichtig(offen_, -4, 0))])

    # Das Pärchen: eng umschlungen, alle 1,5 s wechselt der Kopf die Seite. Jeder steht in seinem eigenen Ursprung und schaut nach vorn.
    def er(k, w, druck):
        return haltung(dict(Hips=rot('x', 3, 'z', w), Spine=rot('x', 3), Chest=rot('x', 5 + druck), Neck=rot('x', 10, 'y', k * .35), Head=rot('x', 12 + druck, 'y', k * .65, 'z', -k * .35)),
                       dict(Left=((.52, -.52, -.68), (-.62, -.76, -.12 + w * .02)), Right=((-.52, -.56, -.62), (.66, -.74, .06 - w * .02))),
                       dict(Left=((.10, .02, -1), (.02, .10, -1), flach), Right=((-.12, -.10, -1), (-.04, .16, -1), flach)), (w * .003, -.01, -.012))
    a['knutschen_1'] = (True, [(0, er(17, 1, 0)), (12, er(20, 3, 2)), (26, er(15, 2, -1)), (38, er(17, 0, 1)), (45, er(0, -1, -7)), (52, er(-17, -2, 0)), (64, er(-20, -3, 2)), (76, er(-15, -1, -1)), (84, er(-17, 0, 1)), (90, er(17, 1, 0))])
    def sie(k, w, druck):
        return haltung(dict(Hips=rot('x', 4, 'z', w), Spine=rot('x', 2), Chest=rot('x', -2 + druck), Neck=rot('x', -8, 'y', k * .35), Head=rot('x', -14 + druck, 'y', k * .65, 'z', -k * .35)),
                       dict(Left=((.50, -.84, .30), (-.58, -.70, .40)), Right=((-.50, -.84, .34), (.62, -.62, .46 + w * .02))),
                       dict(Left=((.06, -.03, -1), (.02, .06, -1), rot('x', 10)), Right=((-.06, -.10, -1), (-.02, .74 + w * .02, -.70), None)), (w * .003, -.02, .018))
    a['knutschen_2'] = (True, [(0, sie(17, 0, 0)), (12, sie(20, -2, 2)), (26, sie(15, -1, -1)), (38, sie(17, 1, 1)), (45, sie(0, 2, -5)), (52, sie(-17, 2, 0)), (64, sie(-20, 3, 2)), (76, sie(-15, 1, -1)), (84, sie(-17, 0, 1)), (90, sie(17, 0, 0))])

    # Zusammengefaltet im Plattenkoffer: Knie neben den Ohren, die Schienbeine hängen über den Rand
    def falte(z, k):
        return haltung(dict(Hips=rot('x', 18), Spine=rot('x', 12 + z), Chest=rot('x', 10 + z), Neck=rot('x', -10), Head=rot('x', -16 - z, 'y', k)),
                       dict(Left=((.70, -.50, -.50), (.10, -.92, .20 + z * .01)), Right=((-.70, -.50, -.50), (-.10, -.92, .16 - z * .01))),
                       dict(Left=((.40, -.34, .85), (.10, -.80, -.62), rot('x', 34 + z)), Right=((-.40, -.34, .85), (-.12, -.84, -.55), rot('x', 26 - z))), (0, .06, -.78))
    a['wach_plattenkoffer'] = (True, [(0, falte(0, 8)), (22, falte(4, 12)), (45, falte(0, 5)), (68, falte(-3, -6)), (90, falte(0, 8))])

    # Ein Roadie drückt etwas in eine Kiste, holt den Deckel und wirft sich darauf
    def druck(tief, zieht=0.0):
        return haltung(dict(Hips=rot('x', 26 * tief), Spine=rot('x', 16 * tief), Chest=rot('x', 14 * tief), Neck=rot('x', -8 * tief), Head=rot('x', -12 * tief)),
                       dict(Left=((.30, -.55 - zieht * .3, -.78 + zieht), (-.08, -.42, -.90 + zieht * 1.1)), Right=((-.30, -.55 - zieht * .3, -.78 + zieht), (.08, -.42, -.90 + zieht * 1.1))),
                       dict(Left=((.16, -.34 * tief, -.94), (.04, .30 * tief, -.95), flach), Right=((-.16, -.34 * tief, -.94), (-.04, .30 * tief, -.95), flach)), (0, .05 * tief, -.05 * tief))
    a['entsorgen'] = (False, [(0, druck(.9)), (8, druck(1.15)), (15, druck(.85)), (24, druck(1.2)), (32, druck(.85)), (42, druck(1.25)), (52, druck(.8)), (62, druck(.35, .9)), (70, druck(.7, .4)), (76, druck(1.1)), (84, druck(.8)), (105, druck(.2))])

    # Steckt von hinten im Bild: Kopf und Hände sind durch, der Rest steht dahinter
    def bild(k, h):
        return haltung(dict(Hips=rot('x', 6), Spine=rot('x', 8), Chest=rot('x', 8), Neck=rot('x', 4), Head=rot('x', -24, 'y', k, 'z', k * .6)),
                       dict(Left=((.78, -.30, .10), (.22, -.90, .20 + h)), Right=((-.78, -.30, .10), (-.22, -.90, .20 - h))),
                       dict(Left=((.08, 0, -1), (.02, 0, -1), flach), Right=((-.08, 0, -1), (-.02, 0, -1), flach)), (0, 0, 0))
    a['wach_portraet'] = (True, [(0, bild(-10, 0)), (24, bild(-15, .12)), (45, bild(-6, 0)), (66, bild(8, -.12)), (90, bild(-10, 0))])
    return a


if __name__ == '__main__':
    ZIEL = sys.argv[sys.argv.index('--') + 1]
    leeren()
    bpy.context.scene.render.fps = 30  # sonst rechnet Blender die Bilder mit 24 je Sekunde um
    sk = skelett('backstage_skelett', 1)
    liste = {n + ('_loop' if schleife else ''): (schleife, k) for n, (schleife, k) in clips().items()}
    animieren(sk, liste, liste)
    exportieren(os.path.join(ZIEL, 'bewegung_backstage.glb'), True)
    print('BEWEGUNG', len(liste))
