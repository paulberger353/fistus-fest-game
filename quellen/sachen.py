"""Flaschen, Becher, Essen und Rauchwaren. Jede Funktion baut in einen Kram, fein steuert, ob es für die Hand vor der Kamera ist.

requisiten.py nimmt sie in den Maßen der Welt, handsachen.py in denen aus schauding.gd.
"""
from kram import *


# --- Bierflaschen --------------------------------------------------------------

BIER = {  # Glas in der Hand, Glas in der Welt, Etikett, Zeichen, Art des Verschlusses
    'flasche_gruen': ('#2f8a3a', '#1f6b2c', '#efe3c2', '#b3261e', 'buegel'),
    'flasche_braun': ('#8a4a18', '#6b3510', '#e8c24a', '#26456e', 'korken'),
    'flasche_radler': ('#c9a23a', '#8a6a1c', '#f7f0d0', '#5a9a2a', 'zitrone'),
    'flasche_alkoholfrei': ('#3a78c0', '#2a4f8a', '#e8eef4', '#2a5aa8', 'folie'),
}
# Höhe und Halbmesser außen, von der Standkante bis zur Lippe
BIERPROFIL = [(.0, .0300), (.003, .0332), (.009, .0340), (.076, .0340), (.146, .0340), (.154, .0330), (.164, .0300), (.174, .0258), (.183, .0204), (.192, .0166), (.205, .0156), (.246, .0140),
              (.2475, .0160), (.2505, .0164), (.2530, .0142), (.2552, .0142), (.2566, .0165), (.2618, .0165), (.265, .0148)]
BIERGROB = [(.0, .0300), (.006, .0340), (.146, .0340), (.162, .0306), (.183, .0204), (.194, .0162), (.246, .0140), (.2490, .0164), (.2545, .0142), (.2575, .0165), (.265, .0150)]


def emblem(b, r, n, mitte, z, k, papier, zeichen, fein, art):
    """Wappen auf dem Etikett: Schild, darin Hopfen, Stern, Zitrone oder Welle, darüber eine Krone"""
    w = lambda pts, c, hub: b.wickel([(x * k, y * k) for x, y in pts], r, n, c, mitte, hub, z)
    w([(-.015, .004), (-.012, -.012), (0, -.021), (.012, -.012), (.015, .004), (.014, .016), (-.014, .016)], zeichen, .0005)
    if fein:
        w([(-.0128, .0035), (-.0102, -.0108), (0, -.0185), (.0102, -.0108), (.0128, .0035), (.0120, .0140), (-.0120, .0140)], ton(papier, .35), .0008)
    if art == 'zitrone':
        w(kreis(.0092, 10), '#f2d024', .0011)
        w(kreis(.0074, 10), '#fbf0a0', .0014)
        for i in range(6 if fein else 3):
            a = TAU_ * i / (6 if fein else 3)
            w([(math.cos(a) * .0016, math.sin(a) * .0016), (math.cos(a - .38) * .0066, math.sin(a - .38) * .0066), (math.cos(a + .38) * .0066, math.sin(a + .38) * .0066)], '#f2c81a', .0017)
    elif art == 'folie':
        for i in range(3):
            w([(-.0095, .006 - i * .006), (-.003, .009 - i * .006), (.003, .006 - i * .006), (.0095, .009 - i * .006), (.0095, .0065 - i * .006), (.003, .0035 - i * .006), (-.003, .0065 - i * .006), (-.0095, .0035 - i * .006)][:4] + [(.0095, .0062 - i * .006), (-.0095, .0034 - i * .006)], zeichen, .0011 + i * .0002)
    elif art == 'korken':
        # Stern aus fünf Rauten
        for i in range(5):
            a = TAU_ * i / 5 + math.pi / 2
            p = lambda q, d: (math.cos(a + q) * d, math.sin(a + q) * d - .001)
            w([p(0, .0098), p(.6, .0042), (0, -.001), p(-.6, .0042)], zeichen, .0011)
    else:
        # Hopfendolde
        for i in range(4):
            for v in ((-1, 1) if i < 3 else (0,)):
                x, y = v * (.0040 - i * .0008), .0070 - i * .0052
                w([(x, y + .0034), (x - .0034, y), (x, y - .0044), (x + .0034, y)], ('#4f8a34', '#6aa84a')[(i + v) % 2], .0011 + i * .0002)
        w([(-.0008, .0095), (.0008, .0095), (.0012, .0135), (-.0004, .0138)], '#4f8a34', .0011)
    if fein:
        for v in (-1, 0, 1):
            w([(v * .0055 - .0026, .0170), (v * .0055 + .0026, .0170), (v * .0055, .0222 + (.0012 if v == 0 else 0))], '#d8a83a', .0009)
        w([(-.0085, .0158), (.0085, .0158), (.0085, .0176), (-.0085, .0176)], '#d8a83a', .0011)


def bierflasche(b, name, glas, H=.265, R=.034, fein=True, fluss=None, nass=24):
    _, _, papier, zeichen, art = BIER[name]
    n, k, q = 12 if fein else 10, H / .265, R / .034
    P = [(z * k, r * q) for z, r in (BIERPROFIL if fein else BIERGROB)]
    rr = halbmesser(P)
    b.aus(GLAS)
    # Boden nach innen gewölbt, oben eine Lippe mit Glasdicke
    innen = [(.262, .0118), (.247, .0112)] if fein else [(.262, .0118)]
    b.dreh([(.0085 * k, .010 * q), (.0040 * k, .0235 * q)] + P + [(z * k, r * q) for z, r in innen], glas, n, 'Glas', oben=False)
    if fluss:
        # Füllstand bis in die Schulter, mit Schaumring
        b.aus(NASS).dreh([(.010 * k, .020 * q), (.012 * k, .0305 * q), (.146 * k, .0305 * q), (.158 * k, .0275 * q)], fluss, n)
        b.dreh([(.158 * k, .0277 * q), (.162 * k, .0268 * q)], '#f2e6c0', n)
    if fein:
        # Eingeprägte Perlen über dem Boden
        for i in range(n):
            a = TAU_ * (i + 1) / n
            for z in (.0125, .0185) if i % 2 else (.0155,):
                b.zacke(Vector((math.cos(a), math.sin(a), 0)) * R * .962 + Z * z * k, (math.cos(a), math.sin(a), 0), .0024 * k, .0022, ton(glas, .15), n=4, mat='Glas')
    # Etikett mit hochstehender Kante, zwei Bändern und Goldlinien
    b.aus(PUTZ)
    z0, z1 = .080 * k, .143 * k
    rand = [(z0, R * 1.001), (z0 + .0008, R + .0009), (z1 - .0008, R + .0009), (z1, R * 1.001)]
    b.dreh(rand, papier, n, oben=False, unten=False)
    E = R + .0009
    band = lambda a, e, c, hub: b.dreh([(z0 + a * k, E + hub), (z0 + e * k, E + hub)], c, n, oben=False, unten=False)
    band(.0040, .0105, zeichen, .0004)
    band(.0520, .0585, zeichen, .0004)
    if fein:
        for a in (.0118, .0500):
            band(a, a + .0010, '#d8a83a', .0003)
    for m in (-90, 90):
        emblem(b, E, n, m, z0 + .0312 * k, k, papier, zeichen, fein, art)
    if fein:
        for m in (0, 180):
            b.wickel([(-.0085, -.0015), (.0085, -.0015), (.0085, .0015), (-.0085, .0015)], E, n, zeichen, m, .0004, z0 + .044 * k)
            b.zeilen([.013, .015, .011, .014], .0009, .0024, E, n, ton(zeichen, -.25), m, z0 + .0395 * k)
        b.strichcode(.012, .0085, E, n, '#1c1a20', 0, z0 + .0165 * k)
        # Eine Ecke des Etiketts hat sich gelöst
        a = math.radians(205)
        d, t = Vector((math.cos(a), math.sin(a), 0)), Vector((-math.sin(a), math.cos(a), 0))
        p = [d * (E * .985) + Z * z1, d * (E * .985) + t * .012 + Z * z1, d * (E * .985) + Z * (z1 - .011), d * (E + .0055) + t * .003 + Z * (z1 - .0050)]
        b.blatt([p[1], p[3], p[2]], d, ton(papier, .4)).blatt([p[1], p[2], p[3]], -d, ton(papier, -.2))
    # Halsetikett
    h = lambda z: rr(z) + .0004
    if fein:
        b.dreh([(z * k, rr(z * k) + d) for z, d in ((.205, .0001), (.2055, .0008), (.2325, .0008), (.233, .0001))], zeichen, n, oben=False, unten=False)
        b.dreh([(z * k, rr(z * k) + .0010) for z in (.2285, .2300)], '#d8a83a', n, oben=False, unten=False)
        for m in (-90, 90):
            b.wickel([(-.0048, 0), (0, -.0062), (.0048, 0), (0, .0062)], h, n, papier, m, .0009, .2175 * k)
            b.wickel([(-.0022, 0), (0, -.0030), (.0022, 0), (0, .0030)], h, n, '#d8a83a', m, .0012, .2175 * k)
    else:
        b.dreh([(z * k, rr(z * k) + .0006) for z in (.207, .232)], zeichen, n, oben=False, unten=False)
    verschluss(b, art, rr, k, n, zeichen, fein)
    if nass:
        b.tropfen(lambda z: rr(z) + .0001, n, nass, .012 * k, .076 * k, .0015 * k)
        b.tropfen(lambda z: rr(z) + .0001, n, nass // 3, .148 * k, .166 * k, .0012 * k)


def verschluss(b, art, rr, k, n, zeichen, fein):
    """Was vom Verschluss am Hals hängen blieb"""
    if art == 'buegel':
        # Bügel aus Draht, der Porzellankopf baumelt an der Seite
        b.aus(METALL)
        z, r = .2420 * k, rr(.242 * k) + .0010
        m = 8 if fein else 6
        b.rohr([(math.cos(TAU_ * i / m) * r, math.sin(TAU_ * i / m) * r, z) for i in range(m)], .0008, '#c8ccd4', 4 if fein else 3, zu=True)
        if fein:
            for v in (1, -1):
                b.rohr([(.004, v * (r + .0006), z), (.0115, v * (r + .0010), z - .010 * k), (r + .0065, v * .0060, z - .019 * k)], .0008, '#c8ccd4', 4)
            R = dreh_um('Y', 112)
            b.aus(LACK).dreh([(-.0010, .0042), (.0006, .0066), (.0044, .0070), (.0080, .0052), (.0095, .0024)], '#f4efe4', 8, m=(r + .0052, 0, z - .0195 * k), R=R)
            b.aus(GUMMI).dreh([(-.0034, .0038), (-.0030, .0056), (-.0006, .0056)], '#d0342a', 8, m=(r + .0052, 0, z - .0195 * k), R=R)
    elif art == 'korken' and fein:
        # Rest vom Kronkorkenring, aufgebogen
        b.aus(METALL).zahnrad([(.2436 * k, .0168, .0152), (.2466 * k, .0170, .0158)], 14, '#d8a83a', oben=False, unten=False)
    elif art == 'zitrone' and fein:
        b.aus(LACK)
        for i in range(7):
            a = TAU_ * i / 7
            b.wickel([(-.0016, -.0034), (.0016, -.0034), (0, .0034)], lambda z: rr(z) + .0002, n, '#f2d024', math.degrees(a), .0004, .2385 * k)
    elif art == 'folie':
        # Silberfolie mit eingerissenem Rand
        z = [(.2350 + .0045 * ((i * 5) % 3) / 2) * k for i in range(n)]
        oben_ = .2462 * k
        reihen = [[Vector((math.cos(TAU_ * (i + .5) / n) * (rr(h) + .0009), math.sin(TAU_ * (i + .5) / n) * (rr(h) + .0009), h)) for i, h in enumerate(l)] for l in (z, [oben_] * n)]
        b.aus(METALL).ringe(reihen, '#c8d0dc', oben=False, unten=False)


# --- Kaputte Flaschen ----------------------------------------------------------

def kante(z, n, tief, hoch, saat):
    """Bruchkante: lange Splitter, dazwischen kleine Zacken. Je Spalte eine Höhe"""
    r = random.Random(saat)
    liste, j = [], 0
    while len(liste) < n:
        lang = j % 2 == 0
        spitze = tief + (hoch - tief) * (r.uniform(0, .18) if lang else r.uniform(.35, .6))
        liste += [hoch - (hoch - tief) * r.uniform(0, .22), spitze] + ([spitze + (hoch - tief) * r.uniform(.25, .4)] if r.random() < .5 else [])
        j += 1
    liste = liste[:n]
    liste[1] = tief
    return liste


def spruenge(b, r, n, tiefen, zone, col, lang):
    """Helle Risse laufen von den Kerben ins heile Glas"""
    for j in range(n):
        if tiefen[j] < max(tiefen[j - 1], tiefen[(j + 1) % n]) or b.z.random() < .25:
            continue
        w = math.degrees(TAU_ * (j + .5) / n) + b.z.uniform(4, 9)
        z, x = tiefen[j] + .002, 0
        for i in range(3):
            h, x1 = lang * b.z.uniform(.22, .4), x + b.z.uniform(-.0035, .0035)
            b.wickel([(x - .0005, z), (x + .0005, z), (x1 + .0002, z + h), (x1 - .0002, z + h)], r, n, col, w, .0005)
            z, x = z + h, x1


def flasche_ohne_boden(b, name, glas, P, H, R, papier=None, zeichen=None, saat=1, t0=.050, t1=.235):
    n, hell = 16, ton(glas, .55)
    rr = halbmesser(P)
    zone = H * .30
    tiefen = kante(0, n, H * t0, H * t1, saat)
    b.aus(GLAS).bruch([(0, R)] + [p for p in P if p[0] > H * .02], .0034, n, tiefen, zone, glas, hell)
    if papier:
        # Das Etikett ist mit abgerissen
        z1 = H * .54
        unten = [H * .335 + H * .045 * ((j * 7) % 5) / 4 for j in range(n)]
        reihen = [[Vector((math.cos(TAU_ * (j + .5) / n), math.sin(TAU_ * (j + .5) / n), 0)) * (R + .0009) + Z * h for j, h in enumerate(l)] for l in (unten, [z1 - .006] * n, [z1 - .0008] * n)]
        b.aus(PUTZ).ringe(reihen, [papier, zeichen], oben=False, unten=False)
        for m in (-90, 90):
            b.wickel([(-.013, 0), (0, -.012), (.013, 0), (0, .012)], R + .0009, n, zeichen, m, .0005, H * .45)
            b.wickel([(-.007, 0), (0, -.0065), (.007, 0), (0, .0065)], R + .0009, n, ton(papier, .3), m, .0008, H * .45)
    spruenge(b, rr, n, tiefen, zone, '#f4fbf6', H * .16)
    b.tropfen(lambda z: rr(z) + .0002, n, 10, H * .31, H * .54 if not papier else H * .335, .0018)
    return tiefen


def flasche_zacken(b, name, glas, P, H, R, zeichen=None, saat=2):
    n, hell = 14, ton(glas, .55)
    rr = halbmesser(P)
    zone = H * .69
    tiefen = kante(0, n, H * .46, H * .62, saat)
    b.aus(GLAS).bruch([p for p in P if p[0] > H * .02], .0034, n, tiefen, zone, glas, hell, stufen=3)
    if zeichen:
        b.aus(PUTZ).dreh([(z, rr(z) + .0008) for z in (H * .775, H * .87)], zeichen, n, oben=False, unten=False)
        for m in (-90, 90):
            b.wickel([(-.005, 0), (0, -.007), (.005, 0), (0, .007)], rr, n, '#d8a83a', m, .0012, H * .822)
    spruenge(b, rr, n, tiefen, zone, '#f4fbf6', H * .07)
    # Ein Splitter hängt noch, ein paar Tropfen auch
    w = math.degrees(TAU_ * .5 / n) + 40
    b.tropfen(lambda z: rr(z) + .0002, n, 7, H * .60, H * .76, .0018)


# --- Schnaps, Gin, Einmachglas ----------------------------------------------------

def schnaps(b, glas, H=.225, x=.050, y=.030, fein=True, fluss=None):
    """Kantige Klarglasflasche: breite Schultern, rotes Etikett mit Totenkopf, Schraubring"""
    k, kx, ky = H / .225, x / .050, y / .030
    e = lambda q, z: [Vector((a, c, z * k)) for a, c in eckig(x * q, y * q, .012 * min(kx, ky))]
    b.aus(GLAS)
    lagen = [(.55, .0065), (.84, .0020), (.92, 0), (1, .005), (1, .040), (1, .118), (.985, .126), (.90, .137), (.74, .145), (.52, .150)] if fein else [(.55, .0065), (.92, 0), (1, .006), (1, .126), (.88, .139), (.52, .150)]
    b.ringe([e(q, z) for q, z in lagen], glas, 'Glas')
    n, q = 12 if fein else 8, min(kx, ky)
    hals = [(.147, .0215), (.150, .0200), (.156, .0166), (.186, .0160), (.188, .0178), (.191, .0178), (.193, .0160), (.2105, .0155), (.2115, .0186), (.2125, .0200), (.2205, .0200), (.225, .0178), (.225, .0128), (.206, .0120)]
    if not fein:
        hals = [(.147, .0215), (.156, .0166), (.2105, .0155), (.2130, .0200), (.2215, .0200), (.225, .0170), (.225, .0128), (.215, .0120)]
    b.dreh([(z * k, r * q) for z, r in hals], glas, n, 'Glas', oben=False)
    if fluss:
        b.aus(NASS).ringe([[Vector((a, c, z * k)) for a, c in eckig(x * w, y * w, .010 * q)] for w, z in ((.70, .009), (.90, .011), (.90, .120), (.80, .131), (.76, .133))], [fluss, fluss, fluss, '#e6c27a'])
    b.aus(PUTZ)
    for v in (1, -1):
        R = Matrix((X * v, Z, Y * -v)).transposed()
        m = Vector((0, -v * (y + .0002), .066 * k))
        a = lambda pts, c, hub: b.aufdruck([(p * kx, h * k) for p, h in pts], m, R, c, hub)
        # Etikett als dünne Platte mit Kante
        b.scheibe([(p * kx, h * k) for p, h in eckig(.0385, .0430, .004)], .0010, '#c2141c', m, R)
        for s in (1, -1):
            a([(-.035, s * .0395 - .001), (.035, s * .0395 - .001), (.035, s * .0395 + .001), (-.035, s * .0395 + .001)], '#f4e6c0', .0014)
        if fein:
            for s in (1, -1):
                a([(s * .0345 - .0008, -.036), (s * .0345 + .0008, -.036), (s * .0345 + .0008, .036), (s * .0345 - .0008, .036)], '#f4e6c0', .0014)
                # Gekreuzte Knochen
                a([(-.0235, s * -.010 - .0022), (-.0215, s * -.010 + .0022), (.0235, s * .010 + .0022 - .004), (.0215, s * .010 - .0062)], '#e2d6b4', .0015 + .0001 * s)
        # Schädel mit Wangen, Augenhöhlen, Nase und Zähnen
        a([(-.0175, .004), (-.0165, .017), (-.009, .0265), (.009, .0265), (.0165, .017), (.0175, .004), (.0100, -.0045), (-.0100, -.0045)], '#f4efe2', .0018)
        a([(-.0095, -.004), (-.0085, -.0170), (.0085, -.0170), (.0095, -.004)], '#ece4d0', .0019)
        for s in (1, -1):
            a([(s * .0075 - .0045, .006), (s * .0075 + .0045, .0045), (s * .0075 + .0050, .012), (s * .0075 - .0040, .0145)], '#1a0a10', .0022)
            if fein:
                a([(s * .0075 - .0014, .0085), (s * .0075 + .0014, .0085), (s * .0075 + .0014, .0112), (s * .0075 - .0014, .0112)], '#e8302a', .0025)
        a([(-.0022, .0005), (.0022, .0005), (0, .0055)], '#1a0a10', .0022)
        for i in range(4 if fein else 2):
            p = -.0063 + i * (.0042 if fein else .0110)
            a([(p - .0006, -.0165), (p + .0006, -.0165), (p + .0006, -.0085), (p - .0006, -.0085)], '#1a0a10', .0022)
        if fein:
            a([(-.026, -.0265), (.026, -.0265), (.022, -.0225), (-.022, -.0225)], '#f4e6c0', .0014)
            for i, w in enumerate((.030, .022)):
                a([(-w / 2, -.0310 - i * .0030), (w / 2, -.0310 - i * .0030), (w / 2, -.0300 - i * .0030), (-w / 2, -.0300 - i * .0030)], '#f4e6c0', .0014)
    if fein:
        for v in (1, -1):
            # Riffeln an den Schmalseiten geben Halt
            for i in range(7):
                z = (.036 + i * .012) * k
                b.aus(GLAS).kasten((v * x, 0, z), (.0024, .022 * ky, .0040), ton(glas, .3), spitz=(1, .8), mat='Glas')
    # Rote Banderole mit Steuermarke, oben das Gewinde
    b.aus(LACK).dreh([((.196 + z) * k, (r * q)) for z, r in ((0, .0162), (.0006, .0171), (.0114, .0171), (.012, .0162))], '#c2141c', n, oben=False, unten=False)
    if fein:
        b.dreh([((.196 + z) * k, .0174 * q) for z in (.0045, .0075)], '#d8a83a', n, oben=False, unten=False)
        b.aus(PUTZ).wickel([(-.004, 0), (.004, 0), (.004, .038 * k), (-.004, .038 * k)], .0162 * q, n, '#e8ecd8', -90, .0006, .158 * k)
        for i in range(4):
            b.wickel([(-.0028, 0), (.0028, 0), (.0028, .0012), (-.0028, .0012)], .0162 * q, n, '#4a7a5a', -90, .0009, (.163 + i * .007) * k)
        b.tropfen(.0166 * q, n, 6, .160 * k, .184 * k, .0013)


def gin(b, glas, H=.215, R=.054, fein=True, fluss=None):
    """Bauchige türkise Flasche: Rippen am Fuß, Wacholder auf dem Etikett, Korken am Band"""
    k, q, n = H / .215, R / .054, 12 if fein else 10
    P = [(.0, .0400), (.003, .0455), (.010, .0490), (.024, .0505), (.028, .0520), (.060, .0540), (.080, .0526), (.095, .0495), (.108, .0425), (.120, .0335), (.129, .0235), (.137, .0190), (.150, .0176), (.193, .0165), (.1950, .0205), (.1965, .0222), (.2110, .0222), (.215, .0195)]
    if not fein:
        P = [(.0, .0400), (.006, .0480), (.060, .0540), (.095, .0495), (.120, .0335), (.137, .0190), (.193, .0165), (.1965, .0222), (.2115, .0222), (.215, .0190)]
    P = [(z * k, r * q) for z, r in P]
    rr = halbmesser(P)
    b.aus(GLAS).dreh([(.0095 * k, .014 * q), (.0040 * k, .0330 * q)] + P + [(.215 * k, .0148 * q), (.194 * k, .0140 * q)], glas, n, 'Glas', oben=False)
    if fluss:
        b.aus(NASS).dreh([(.011 * k, .030 * q), (.014 * k, .0450 * q), (.060 * k, .0500 * q), (.094 * k, .0455 * q), (.104 * k, .0400 * q)], fluss, n)
    if fein:
        for i in range(n * 2):
            a = TAU_ * (i + .5) / (n * 2)
            d = Vector((math.cos(a), math.sin(a), 0))
            b.scheibe([(-.0016, 0), (.0016, 0), (.0010, .014), (-.0010, .014)], .0012, ton(glas, .3), d * R * (.918 if i % 2 else .925) + Z * .010 * k, Matrix((Z.cross(d), Z, d)).transposed(), mat='Glas')
    b.aus(PUTZ)
    for m in (-90, 90) if fein else (-90, 90):
        w = lambda pts, c, hub: b.wickel(pts, rr, n, c, m, hub, .058 * k)
        w([(x * k, y * k) for x, y in kreis(.0265, 14 if fein else 8, 0, .0345)], '#c8a24a', .0006)
        w([(x * k, y * k) for x, y in kreis(.0245, 14 if fein else 8, 0, .0325)], '#1a2f4a', .0009)
        # Wacholderzweig mit Nadeln und Beeren
        w([(-.0008, -.022), (.0008, -.022), (.0006, .012), (-.0006, .012)], '#7a5a34', .0012)
        for i in range(8 if fein else 4):
            for v in (1, -1):
                y = -.020 + i * (.0042 if fein else .0085)
                w([(0, y), (v * .0125, y + .0070), (v * .0110, y + .0088), (0, y + .0022)], ('#8fd8a0', '#5fb87a')[i % 2], .0014)
        for x, y in ((-.007, -.004), (.0065, .002), (-.004, .009), (.008, -.012))[:4 if fein else 2]:
            w([(x + a, y + c) for a, c in kreis(.0032, 6)], '#3a4aa8', .0018)
            w([(x - .0010, y + .0004), (x + .0004, y + .0004), (x - .0002, y + .0018)], '#a8b8f0', .0021)
        if fein:
            w([(-.0045, .0165), (.0045, .0165), (.0060, .0235), (0, .0200)], '#e8c860', .0014)
            w([(-.0060, .0235), (0, .0200), (.0060, .0235), (0, .0275)][:3], '#e8c860', .0014)
            b.zeilen([.016, .012], .0010, .0028, rr, n, '#c8a24a', m, .0325 * k, .0012)
    # Korken mit Holzkopf am Band, das um den Hals geschlungen ist
    r = rr(.170 * k) + .0010
    m8 = 10 if fein else 6
    b.aus(STOFF).rohr([(math.cos(TAU_ * i / m8) * r, math.sin(TAU_ * i / m8) * r, (.168 + .002 * math.sin(i * 2)) * k) for i in range(m8)], .0013, '#d8c08a', 4 if fein else 3, zu=True)
    b.rohr([(r, -.001, .168 * k), (r + .006, -.003, .162 * k), (.0290, -.006, .153 * k), (.0335, -.0080, .148 * k)], .0012, '#d8c08a', 4)
    b.rohr([(r, .001, .168 * k), (r + .003, .004, .158 * k), (r + .007, .003, .150 * k)], .0011, '#c8ae74', 4)
    b.aus(HOLZ).dreh([(.1240, .0075), (.1255, .0086), (.1385, .0100)], '#c89a62', 9, m=(.0345, -.0080, 0))
    b.dreh([(.1385, .0118), (.1400, .0128), (.1465, .0128), (.1480, .0112)], '#6a4326', 9, m=(.0345, -.0080, 0))
    for i in range(8):
        a = i * 2.4
        b.blatt([Vector((.0345, -.008, .128 + (i % 3) * .0032)) + Vector((math.cos(a + d), math.sin(a + d), 0)) * .0095 + Z * e for d, e in ((0, 0), (.25, .0006), (.12, .0020))], (math.cos(a), math.sin(a), 0), '#8a6238')
    if fein:
        b.tropfen(rr, n, 16, .100 * k, .118 * k, .0014)
        b.tropfen(rr, n, 14, .012 * k, .028 * k, .0014)


def einmachglas(b, glas, H=.135, R=.047, fein=True, fluss=None):
    """Einmachglas für Gretas Hanfschnaps: Schraubrand, Drahtbügel, Leinenetikett mit gemaltem Blatt, im Glas schwimmt ein Zweig"""
    k, q, n = H / .135, R / .047, 12 if fein else 10
    P = [(.0, .0400), (.003, .0445), (.009, .0470), (.026, .0470), (.0265, .0462), (.0285, .0462), (.029, .0470), (.099, .0470), (.106, .0448), (.114, .0405), (.1165, .0400), (.1180, .0420), (.1205, .0420), (.1220, .0400), (.1240, .0420), (.1265, .0420), (.1280, .0400), (.1320, .0405), (.135, .0400)]
    if not fein:
        P = [(.0, .0400), (.007, .0470), (.100, .0470), (.114, .0405), (.1190, .0425), (.1240, .0400), (.1300, .0420), (.135, .0400)]
    P = [(z * k, r * q) for z, r in P]
    b.aus(GLAS).dreh([(.0080 * k, .012 * q), (.0040 * k, .033 * q)] + P + [(.135 * k, .0372 * q), (.116 * k, .0372 * q)], glas, n, 'Glas', oben=False)
    if fluss:
        b.aus(NASS).dreh([(.010 * k, .030 * q), (.012 * k, .0425 * q), (.086 * k, .0425 * q)], fluss, n)
        b.dreh([(.0862 * k, .0425 * q), (.0880 * k, .0400 * q)], ton(fluss, .3), n)
    E = R + .0008
    z0, z1 = .030 * k, .078 * k
    b.aus(STOFF).dreh([(z0, R), (z0 + .0008, E), (z1 - .0008, E), (z1, R)], '#d9c79a', n, oben=False, unten=False)
    if fein:
        # Ausgefranster Rand und Nähte
        for i in range(n * 2):
            a = 360 * i / (n * 2) + b.z.uniform(-4, 4)
            b.wickel([(-.0010, 0), (.0010, 0), (.0004, .0032)], R, n, '#c8b484', a, .0006, z1 - .0004)
            b.wickel([(-.0022, 0), (.0022, 0), (.0022, .0007), (-.0022, .0007)], E, n, '#8a5a34', a, .0003, z1 - .0050)
            b.wickel([(-.0022, 0), (.0022, 0), (.0022, .0007), (-.0022, .0007)], E, n, '#8a5a34', a, .0003, z0 + .0044)
    for m in (-90, 90):
        # Handgemaltes Hanfblatt, sieben Finger
        for i in range(7 if fein else 5):
            w = math.radians((i - (3 if fein else 2)) * (30 if fein else 38))
            lang = (.0250 - abs(i - (3 if fein else 2)) * .0042) * k
            d, s = (math.sin(w), math.cos(w)), (math.cos(w), -math.sin(w))
            p = lambda a, c: (d[0] * lang * a + s[0] * c, d[1] * lang * a + s[1] * c)
            b.wickel([p(0, 0), p(.5, .0034), p(1, 0), p(.5, -.0034)], E, n, ('#3f7a2a', '#4f8e36')[i % 2], m, .0005 + i * .0001, z0 + .016 * k)
            if fein:
                b.wickel([p(.05, .0003), p(.85, 0), p(.05, -.0003)], E, n, '#8ab85a', m, .0014, z0 + .016 * k)
        b.wickel([(-.0008, -.009 * k), (.0008, -.009 * k), (.0005, 0), (-.0005, 0)], E, n, '#3f7a2a', m, .0006, z0 + .016 * k)
    b.aus(METALL)
    if fein:
        b.rohr([(math.cos(TAU_ * i / 12) * .0425 * q, math.sin(TAU_ * i / 12) * .0425 * q, .1150 * k) for i in range(12)], .0011, '#b8a870', 4, zu=True)
        b.rohr([(.0425 * q, .006, .115 * k), (.0455 * q, .006, .106 * k), (.0468 * q, .004, .092 * k), (.0468 * q, -.004, .092 * k), (.0455 * q, -.006, .106 * k), (.0425 * q, -.006, .115 * k)], .0012, '#b8a870', 4)
        b.tropfen(lambda z: R + .0002, n, 18, .080 * k, .098 * k, .0014)
    else:
        b.dreh([(.1155 * k, .0412 * q), (.1175 * k, .0428 * q)], '#b8a870', n, oben=False, unten=False)


# --- Dose, Becher, Gläser ----------------------------------------------------------

def dose(b, H=.124, R=.0325, fein=True, blau='#2f63c0', nass=22):
    """Bierdose: gewölbter Boden, doppelter Rand, Deckel mit Lasche und Trinkloch, seitlich eine Delle"""
    k, q, n = H / .124, R / .0325, 16 if fein else 12
    hell, rot = '#e6ebf2', '#d8262c'
    lagen = [(.0030, .012, '#b8bec8'), (.0008, .0215, '#b8bec8'), (.0, .0245, '#c9ced6'), (.0030, .0268, '#c9ced6'), (.0095, .0318, blau), (.0120, .0325, blau), (.0300, .0325, ton(blau, .25)), (.0325, .0325, hell), (.0520, .0325, hell), (.0600, .0325, rot),
             (.0660, .0325, hell), (.0820, .0325, ton(blau, .25)), (.0845, .0325, blau), (.1040, .0325, blau), (.1085, .0312, '#c9ced6'), (.1150, .0282, '#c9ced6'), (.1175, .0272, '#c9ced6'), (.1185, .0284, '#dfe4ea'), (.1225, .0288, '#dfe4ea'), (.124, .0276, '#dfe4ea'), (.1235, .0262, '#aeb4be'), (.1200, .0254, '#c4c9d2')]
    if not fein:
        lagen = [(.0028, .012, '#b8bec8'), (.0, .0245, '#c9ced6'), (.0095, .0322, blau), (.0325, .0325, hell), (.0520, .0325, rot), (.0600, .0325, hell), (.0820, .0325, blau), (.1040, .0325, '#c9ced6'), (.1170, .0272, '#c9ced6'), (.1190, .0286, '#dfe4ea'), (.124, .0280, '#dfe4ea'), (.1205, .0254, '#c4c9d2')]
    # Delle hinten links, mit scharfem Knick
    wo = math.radians(58)
    def delle(w, z):
        d = abs((w - wo + math.pi) % TAU_ - math.pi) / .72
        h = abs(z - .062) / .036
        return 1 - .19 * max(0.0, 1 - math.hypot(d, h)) ** .8
    b.aus(METALL).dreh([(z, r * q, c) for z, r, c in lagen], blau, n, welle=delle)
    if k != 1:
        b.lege(0, s=(1, 1, k))
    z = lambda h: h * k
    b.aus(LACK)
    for m in (-90, 170) if fein else (-90,):
        # Krone im Schild
        w = lambda pts, c, hub: b.wickel(pts, R, n, c, m, hub, z(.058))
        w([(-.0135, .010), (-.0135, -.008), (0, -.020), (.0135, -.008), (.0135, .010)], blau, .0006)
        if fein:
            w([(-.0118, .0085), (-.0118, -.0070), (0, -.0175), (.0118, -.0070), (.0118, .0085)], ton(blau, -.35), .0009)
        for v in (-1, 0, 1):
            w([(v * .0060 - .0032, -.0010), (v * .0060 + .0032, -.0010), (v * .0066, .0060 + (.0015 if v == 0 else 0))], '#f0c23a', .0012)
        w([(-.0092, -.0050), (.0092, -.0050), (.0092, -.0010), (-.0092, -.0010)], '#f0c23a', .0013)
        if fein:
            for v in (-1, 0, 1):
                w([(v * .0055 + a, -.0030 + c) for a, c in kreis(.0011, 5)], rot, .0016)
            w([(-.0065, -.0105), (.0065, -.0105), (.0050, -.0085), (-.0050, -.0085)], hell, .0012)
    if fein:
        b.zeilen([.012, .015, .010, .014, .012], .0009, .0024, R, n, hell, -8, z(.0290))
        b.strichcode(.013, .010, R, n, '#141018', -8, z(.0355))
        # Kratzer und Knick um die Delle
        for a, h, l in ((52, .040, .018), (75, .072, .014), (30, .088, .010)):
            rw = lambda y, a=a: R * delle(math.radians(a), y / k)
            b.aus(METALL).wickel([(-.0004, 0), (.0004, 0), (.0012, l), (.0008, l)], rw, n, '#f2f6fa', a, .0007, z(h))
    # Deckel: Trinkloch mit Kragen, Niet und Lasche mit Öse
    d = z(.1200)
    b.aus(STANDARD).blatt([(x, .013 + y, d + .0004) for x, y in kreis(.0092, 10 if fein else 7, 0, .0078)], Z, '#140a06')
    b.aus(METALL)
    if fein:
        b.ringe([[Vector((x * f, .013 + y * f, d + h)) for x, y in kreis(.0098, 10, 0, .0084)] for f, h in ((1.06, 0), (1.03, .0009), (.96, .0009), (.93, 0))], '#dfe4ea', oben=False, unten=False)
        b.scheibe([(-.0062, .0045), (-.0068, -.0050), (-.0050, -.0130), (0, -.0155), (.0050, -.0130), (.0068, -.0050), (.0062, .0045), (0, .0062)], .0014, '#eef2f6', (0, .001, d + .0010), dreh_um('X', -9), .0004, '#c0c6d0')
        b.aus(STANDARD).blatt([(x, -.0072 + y, d + .0040 - (y + .003) * .16) for x, y in kreis(.0034, 7, 0, .0030)], Z, '#7a808c')
        b.aus(METALL).dreh([(0, .0030), (.0030, .0026), (.0034, .0012)], '#c0c6d0', 7, m=(0, .0005, d))
    else:
        b.klotz((0, -.004, d + .0018), (.012, .020, .0016), '#eef2f6', .0004)
    if nass:
        b.tropfen(R + .0001, n, nass, z(.014), z(.102), .0014)


def becher(b, H=.118, R=.0475, fein=True, inhalt=False):
    """Roter Partybecher: Sockel, Griffrillen, Stufen, Wulst am Rand, innen weiß"""
    k, q, n = H / .118, R / .0475, 18 if fein else 14
    rot, dunkel = '#d0202a', '#a81820'
    P = [(.0022, .0240, dunkel), (.0022, .0272, rot), (.0, .0290, rot), (.0050, .0296, rot), (.0065, .0288, dunkel), (.0080, .0302, rot), (.0290, .0332, rot), (.0305, .0350, rot), (.0325, .0350, dunkel), (.0340, .0342, rot), (.0600, .0374, rot), (.0615, .0392, rot), (.0635, .0392, dunkel), (.0650, .0384, rot),
         (.0800, .0402, rot), (.0815, .0398, dunkel), (.0835, .0406, rot), (.0960, .0422, rot), (.0975, .0418, dunkel), (.0995, .0426, rot), (.1110, .0440, rot), (.1125, .0462, '#e0424a'), (.1150, .0475, '#e0424a'), (.1172, .0470, '#e0424a'), (.118, .0452, '#f4eee6'), (.1165, .0436, '#f4eee6')]
    innen = [(.0800, .0380, '#ece4da'), (.0600, .0362, '#ece4da'), (.0050, .0272, '#e4dcd2')]
    if not fein:
        P = [(.0, .0290, rot), (.0300, .0335, dunkel), (.0320, .0346, rot), (.0640, .0386, dunkel), (.0660, .0394, rot), (.1110, .0445, '#e0424a'), (.1140, .0475, '#e0424a'), (.118, .0465, '#f4eee6'), (.1165, .0436, '#f4eee6')]
        innen = [(.0900, .0405, '#ece4da')] if inhalt else [(.0050, .0272, '#e4dcd2')]
    knick = lambda w, z: 1 - (.045 * max(0.0, 1 - abs((w - 2.2 + math.pi) % TAU_ - math.pi) / .5) if z > .10 else 0)
    b.aus(LACK).dreh([(z * k, r * q, c) for z, r, c in P + innen], rot, n, welle=(lambda w, z: knick(w, z / k)))
    if fein or inhalt:
        # Senkrechte Griffrippen im unteren Drittel und Pfandzeichen
        for i in range(n):
            w = TAU_ * (i + 1) / n
            d = Vector((math.cos(w), math.sin(w), 0))
            t = Vector((-d.y, d.x, 0))
            r = lambda z: (.0302 + (z - .008) * .1430) * q
            c = math.cos(math.pi / n)
            u, o = d * r(.011) * c + Z * .011 * k, d * r(.026) * c + Z * .026 * k
            b.ringe([[u - t * .0022, u + d * .0014, u + t * .0022, u - d * .001], [o - t * .0022, o + d * .0014, o + t * .0022, o - d * .001]], '#dc3038')
        r = (lambda z: (.0342 + (z / k - .034) * .123) * q) if fein else halbmesser([(z * k, r_ * q) for z, r_, _ in P[:6]])
        for m in (-90, 90):
            b.wickel(kreis(.0105, 10), r, n, '#f4eee6', m, .0004, .0470 * k)
            b.wickel(kreis(.0088, 10), r, n, rot, m, .0007, .0470 * k)
            for v in (-1, 0, 1):
                b.wickel([(v * .0048 - .0024, .0005), (v * .0048 + .0024, .0005), (v * .0052, .0052)], r, n, '#f4eee6', m, .0010, .0470 * k)
            b.wickel([(-.0070, -.0040), (.0070, -.0040), (.0070, .0005), (-.0070, .0005)], r, n, '#f4eee6', m, .0010, .0470 * k)
    if fein:
        # Schaumreste innen, außen ist etwas heruntergelaufen
        b.aus(NASS)
        for i in range(9):
            w = i * .72
            ri, z = .0405 * q, (.092 + .006 * (i % 3)) * k
            d = Vector((math.cos(w), math.sin(w), 0))
            b.klumpen(d * ri + Z * z, .0030 + .0012 * (i % 2), '#fbeed0', 5, 3, .2, (1, 1, .7))
        b.tropfen(lambda z: r(z) + .0002, n, 12, .036 * k, .058 * k, .0015, '#f0b44a', lauf=.6)
    if inhalt:
        b.aus(NASS).dreh([(.0895 * k, .0402 * q), (.0935 * k, .0405 * q)], '#d99a2b', n)
        for i in range(5):
            b.klumpen((math.cos(i * 2.4) * .018 * q, math.sin(i * 2.4) * .022 * q, .0935 * k), .0075, '#ffeecb', 5, 3, .15, (1.3, 1.1, .4))


def minze(b, m, gross, saat=1, blaetter=5):
    """Minzzweig: Stiel und gezackte Blätter, von beiden Seiten zu sehen"""
    m = Vector(m)
    b.aus(STANDARD).rohr([m - Z * gross, m + Z * gross * .6], gross * .07, '#4a8a3a', 4)
    for i in range(blaetter):
        w, hoch = i * 2.4 + saat, 34 + 14 * (i % 3)
        R = Matrix.Rotation(w, 3, 'Z') @ dreh_um('Y', hoch)
        o = m + Z * gross * (.1 + .12 * i)
        pts = [(0, 0), (.22, .20), (.30, .17), (.50, .27), (.58, .22), (.80, .14), (1, 0), (.80, -.14), (.58, -.22), (.50, -.27), (.30, -.17), (.22, -.20)]
        falz = lambda x, y: o + R @ Vector((x * gross, y * gross, (abs(y) * .55 - x * x * .25) * gross))
        for v in (1, -1):
            seite = [p for p in pts if p[1] * v >= 0]
            c = ('#3fae4a', '#2f8a3a')[(i + (v > 0)) % 2]
            b.blatt([falz(*p) for p in seite], R @ Z, c)
            b.blatt([falz(*p) - R @ Z * .0002 for p in seite], R @ -Z, ton(c, -.2))


def hugo(b, H=.180, R=.041, fein=True, fluss=None):
    """Weinglas auf dünnem Stiel: Minze, Limettenscheibe am Rand, Eiswürfel"""
    k, q, n = H / .180, R / .041, 14 if fein else 10
    P = [(.0, .0330), (.0012, .0342), (.0030, .0340), (.0055, .0200), (.0085, .0085), (.0130, .0052), (.0400, .0045), (.0440, .0062), (.0470, .0062), (.0510, .0045), (.0760, .0048), (.0830, .0085), (.0900, .0180), (.1000, .0290), (.1120, .0375), (.1300, .0408), (.1500, .0410), (.1680, .0375), (.180, .0342)]
    if not fein:
        P = [(.0, .0340), (.0045, .0250), (.0100, .0058), (.0760, .0048), (.0920, .0200), (.1120, .0375), (.1400, .0410), (.180, .0342)]
    b.aus(GLAS).dreh([(z * k, r * q) for z, r in P] + [(.1795 * k, .0322 * q), (.1680 * k, .0352 * q)], '#e6fff2' if fein else '#dff0e8', n, 'Glas', oben=False)
    if fluss:
        b.aus(NASS).dreh([(.086 * k, .010 * q), (.094 * k, .0190 * q), (.113 * k, .0345 * q), (.150 * k, .0378 * q)], fluss, n)
    for i, (x, y) in enumerate(((.014, .010), (-.013, .012), (.002, -.016))[:3 if fein else 2]):
        b.aus(GLAS).klotz((x * q, y * q, (.151 + .004 * i) * k), (.018 * q, .018 * q, .016 * q), '#e4f6fa', .002, dreh_um('Z', i * 35 + 10) @ dreh_um('X', 18 + i * 15), mat='Glas' if not fluss else 'Farbe')
    minze(b, (-.004 * q, .004 * q, .166 * k), .019 * q, 1, 6 if fein else 3)
    # Limettenscheibe steckt auf dem Rand
    R_ = Matrix((X, Z, -Y)).transposed()
    m = Vector((.0330 * q, 0, .1740 * k))
    s, g = 12 if fein else 8, .0105 * q
    b.aus(LACK).scheibe(kreis(g, s), .0028, '#7cc04a', m + Y * .0014, R_, .0004, '#3f9a34')
    for v in (1, -1):
        R2 = Matrix((X * v, Z, Y * -v)).transposed()
        mm = m - Y * v * .0014
        b.aufdruck(kreis(g * .86, s), mm, R2, '#e8f6c8', .0002)
        for i in range(6):
            w = TAU_ * i / 6
            b.aufdruck([(math.cos(w + a) * g * c, math.sin(w + a) * g * c) for a, c in ((0, .14), (-.42, .74), (0, .80), (.42, .74))], mm, R2, '#a8d85a', .0005)
    # Zuckerkristalle am Rand, Bläschen im Glas
    for i in range(16):
        w = TAU_ * i / 16 + .1
        if abs(math.sin(w / 2)) > .25:
            b.aus(NASS).kasten((math.cos(w) * .0338 * q, math.sin(w) * .0338 * q, .1788 * k), (.0026, .0026, .0022), '#ffffff', rot=dreh_um('Z', i * 40))
    b.tropfen(lambda z: halbmesser([(a * k, c * q) for a, c in P])(z) + .0002, n, 14, .112 * k, .160 * k, .0014)


def humpen(b, fein=True):
    """Glaskrug vom Zapfhahn: eingepresste Linsen, dicker Fuß, Henkel, Schaum am Rand"""
    n = 12
    P = [(.0, .0390), (.0025, .0425), (.0120, .0435), (.0150, .0405), (.0175, .0392), (.0600, .0402), (.1080, .0418), (.1120, .0436), (.1150, .0436), (.1180, .0422), (.1400, .0430), (.1520, .0440), (.155, .0432)]
    g = '#e2d2a4'
    b.aus(GLAS).dreh([(.0070, .012), (.0045, .030)] + P + [(.1545, .0408), (.1380, .0402)], g, n, 'Glas', oben=False)
    r = halbmesser(P)
    for lage, z in enumerate((.036, .062, .088)):
        for i in range(n):
            a = TAU_ * (i + 1) / n
            d = Vector((math.cos(a), math.sin(a), 0))
            R = Matrix((Z.cross(d), Z, d)).transposed()
            m = d * r(z) * math.cos(math.pi / n) + Z * z
            b.ringe([[m + R @ Vector((x * f, y * f, h)) for x, y in kreis(.0092, 6, math.pi / 6, .0118)] for f, h in ((1, .0002), (.62, .0016))], ['#c89a48', '#efdca8'], 'Glas', unten=False)
    # Henkel, unten dünner
    weg = [(.0400, 0, .1260), (.0560, 0, .1330), (.0690, 0, .1220), (.0730, 0, .0960), (.0690, 0, .0640), (.0560, 0, .0440), (.0390, 0, .0420)]
    b.rohr(weg, [.0075, .0068, .0066, .0064, .0062, .0058, .0062], ton(g, .1), 7, 'Glas')
    b.aus(NASS)
    for i in range(12):
        w = i * TAU_ / 12 + .2
        b.klumpen((math.cos(w) * .0400, math.sin(w) * .0400, .1535 + .0010 * (i % 3)), .0042 + .0014 * (i % 2), '#fff2cc', 6, 4, .15, (1.1, 1.1, .7))
    for i in range(3):
        b.klumpen((.0300 - .055 * i % .07, -.0425, .1440 - i * .010), .0038 - .0008 * i, '#fff2cc', 5, 3, .15, (.9, .5, 1.4))
    b.tropfen(lambda z: r(z) + .0002, n, 14, .116, .150, .0016)


def shake_glas(b, n=14):
    """Milchshake-Glas mit Fuß und Rippen, dazu der Strohhalm"""
    g = '#ffe8f0'
    P = [(.0, .0335), (.0015, .0365), (.0055, .0372), (.0090, .0330), (.0140, .0250), (.0190, .0225), (.0235, .0255), (.0320, .0305), (.0500, .0350), (.0800, .0402), (.1250, .0432), (.1680, .0458), (.1710, .0486), (.1760, .0492), (.1815, .0490), (.182, .0470)]
    b.aus(GLAS).dreh([(.0070, .010), (.0040, .026)] + P + [(.1810, .0456), (.1660, .0440)], g, n, 'Glas', oben=False)
    r = halbmesser(P)
    for i in range(n):
        a = TAU_ * (i + .5) / n
        d = Vector((math.cos(a), math.sin(a), 0))
        t = Vector((-d.y, d.x, 0))
        zz = (.036, .080, .125, .160)
        b.ringe([[d * (r(z) + w) + t * q + Z * z for w, q in ((-.001, -.0020), (.0016, 0), (-.001, .0020), (-.002, 0))] for z in zz], ton(g, .3), 'Glas')
    b.tropfen(lambda z: r(z) + .0002, n, 20, .040, .160, .0016)
    # Halm mit Knickgelenk
    b.aus(LACK)
    p = Vector((.012, 0, .04)).lerp(Vector((0, 0, .268)), .72)
    weg = [(.012, 0, .040), p] + [Vector((.012, 0, .04)).lerp(Vector((0, 0, .268)), .74 + i * .012) for i in range(8)] + [(0, 0, .268)]
    b.rohr(weg, [.0052, .0052] + [.0060 if i % 2 else .0049 for i in range(8)] + [.0052], '#ff3f8f', 8, oben=False)
    b.aus(STANDARD).blatt([Vector((0, 0, .2676)) + Vector((x, y, 0)) for x, y in kreis(.0045, 7)], Z, '#8a1040')


def shake_streifen(b):
    b.aus(LACK)
    a, e = Vector((.012, 0, .04)), Vector((0, 0, .268))
    R = richte(e - a)
    for i in range(4):
        z = .925 + i * .019
        m = a.lerp(e, z)
        for j in range(8):
            w = TAU_ * j / 8
            f = lambda q, h: m + R @ Vector((math.cos(q) * .0056, math.sin(q) * .0056, h))
            b.blatt([f(w, j * .0005), f(w + TAU_ / 8, (j + 1) * .0005), f(w + TAU_ / 8, (j + 1) * .0005 + .0020), f(w, j * .0005 + .0020)], R @ Vector((math.cos(w + .39), math.sin(w + .39), 0)), '#ffffff')


def sahne(b, m=(0, 0, .166), q=1.0, fein=True):
    """Sahnehaube in drei gedrehten Lagen, Kirsche mit Stiel, Streusel, Waffelstück"""
    m = Vector(m)
    n = 14 if fein else 8
    b.aus(STANDARD).dreh([(0, .0400 * q), (.006 * q, .0425 * q), (.010 * q, .0410 * q)], '#fff6ea', n, m=m)
    for lage, (z, r, h) in enumerate(((.008, .0400, .014), (.020, .0320, .013), (.030, .0220, .013))):
        sp_ = lambda w, zz, l=lage: 1 + (.10 if math.sin(w * 7 + l * .9 + zz * 90) > 0 else -.06)
        b.dreh([(z * q, r * .80 * q), ((z + h * .45) * q, r * q), ((z + h) * q, r * .62 * q)], ('#fff6ea', '#fffaf2', '#fff2e0')[lage], n, m=m, welle=sp_)
    b.zacke(m + Z * .040 * q, (.25, .1, 1), .011 * q, .016 * q, '#fffaf2', n=6)
    k = m + Vector((-.022 * q, -.010 * q, .039 * q))
    b.aus(LACK).kugel(k, .0115 * q, '#d0142a', None, 9 if fein else 6, 6 if fein else 4)
    b.rohr([k + Vector((0, 0, .010 * q)), k + Vector((-.004 * q, -.001, .020 * q)), k + Vector((-.012 * q, -.004 * q, .028 * q))], .0010 * q, '#3a7a2a', 4)
    if fein:
        b.blatt([k + Vector((-.0075, -.0055, .0066)) * q, k + Vector((-.0045, -.0085, .0066)) * q, k + Vector((-.0055, -.0080, .0040)) * q], (-.6, -.7, .4), '#ffb0b8')
        # Waffelröllchen und Schokosoße
        R = dreh_um('Y', 24)
        b.aus(PUTZ).rohr([m + Vector((.020, .006, .018)), m + Vector((.034, .010, .066))], .0068, '#d8a050', 8)
        for i in range(4):
            p = m + Vector((.020, .006, .018)).lerp(Vector((.034, .010, .066)), .35 + i * .18)
            b.rohr([p, p + Vector((.0006, .0001, .0020))], .0073, '#8a5424', 8)
        b.aus(NASS)
        for i in range(9):
            w = i * .698
            r0 = Vector((math.cos(w), math.sin(w), 0))
            h = .0125 if i % 2 else .020
            b.klumpen(m + r0 * .0400 + Z * (.022 - h * .5), .0040, '#5a2a14', 5, 4, .1, (.9, .9, h / .0085))
    for i in range(22 if fein else 8):
        w, h = b.z.random() * TAU_, b.z.uniform(.010, .036)
        r = (.0425 - (h - .010) * .85) * q
        b.aus(LACK).klotz(m + Vector((math.cos(w) * r, math.sin(w) * r, h * q)), (.0026 * q, .0026 * q, .0085 * q), ('#4fd8ff', '#ffd34d', '#5fe08a', '#a06aff')[i % 4], .0006, dreh_um('Z', b.z.uniform(0, 180)) @ dreh_um('X', b.z.uniform(40, 100)))


# --- Rauchwaren --------------------------------------------------------------------

def joint(b, L=.086, fein=True, stumpf=.0):
    """Gedreht: Filter mit Spirale, Klebekante, Papierfalten, oben schaut Kraut heraus"""
    n = 9 if fein else 7
    b.aus(PUTZ).dreh([(.0004, .0036), (0, .0042), (.017, .0044)], '#d9b98a', n)
    if fein:
        # Gerollte Pappe im Mundstück
        for i in range(7):
            a, c = i * .9, (i + 1) * .9
            f = lambda w, d: Vector((math.cos(w) * (.0034 - w * .0004 + d), math.sin(w) * (.0034 - w * .0004 + d), -.0002))
            b.blatt([f(a, 0), f(c, 0), f(c, -.0006), f(a, -.0006)], -Z, '#8a6a40')
    P = [(.0165, .0043), (.0175, .0048), (.030, .0056), (.045, .0064), (.062, .0072), (.074, .0076), (.084, .0078), (L, .0072)]
    if not fein:
        P = [(.0165, .0047), (.045, .0064), (.074, .0076), (L, .0072)]
    beule = lambda w, z: 1 + .05 * math.sin(w * 2 + z * 160) + .03 * math.sin(w * 3 - z * 90)
    b.dreh(P, '#f0ead8', n, welle=beule)
    if fein:
        # Klebekante läuft schräg herum, dazu Knitterfalten
        rr = halbmesser(P)
        for i in range(12):
            z = .019 + i * .0054
            b.wickel([(-.0004, 0), (.0004, 0), (.0008, .0056), (0, .0056)], lambda h: rr(h) * 1.06, n, '#c4b894', 200 + i * 9, .0003, z)
        for i in range(9):
            b.wickel([(-.0022, 0), (.0022, .0008), (.0020, .0012), (-.0022, .0006)], lambda h: rr(h) * 1.05, n, '#d2c9b0', i * 140, .0003, .021 + i * .0068)
        b.aus(STANDARD)
        for i in range(9):
            w = i * 2.4
            r = .0052 * math.sqrt((i + .5) / 9)
            b.klumpen((math.cos(w) * r, math.sin(w) * r, L + .0002), .0019, ('#6a7a34', '#4f5e26', '#8a7a3a')[i % 3], 5, 3, .25)


def zigarette(b, L=.076, fein=True):
    n = 10 if fein else 7
    b.aus(PUTZ).dreh([(.0008, .0034, '#f0e4cc'), (0, .0042), (.0238, .0042)], '#d98a3a', n)
    b.dreh([(.0238, .0044), (.0262, .0044)], '#e8c26a', n, oben=False, unten=False)
    b.dreh([(.024, .0043), (.050, .0043), (L, .0043)], '#f6f3ec', n, welle=lambda w, z: 1 + (.04 * math.sin(w * 2 + z * 300)))
    if fein:
        for i in range(14):
            b.wickel([(x, y) for x, y in kreis(.0005, 4)], .0042, n, '#f2c88a', i * 137, .0002, .004 + (i % 6) * .0030)
        b.dreh([(.0295, .0046), (.0303, .0046)], '#8a93a8', n, oben=False, unten=False)
        b.zeilen([.0042, .0030], .0006, .0014, .0044, n, '#5a6a9a', -90, .0350)
        b.aus(STANDARD)
        for i in range(6):
            b.kasten((math.cos(i * 1.1) * .0024, math.sin(i * 1.1) * .0024, L + .0002), (.0011, .0011, .0016), '#8a5a2c', rot=dreh_um('X', i * 30))


def asche(b, r):
    """Asche mit Rissen, wächst durch Strecken"""
    n = 9
    b.aus(PUTZ).dreh([(0, r * .92, '#5a5450'), (.0016, r * 1.0, '#a8a29c'), (.0032, r * .92, '#c4beb8'), (.0050, r * 1.0, '#a8a29c'), (.0072, r * .86, '#b8b2ac'), (.0092, r * .88, '#98928c'), (.0112, r * .66, '#c4beb8'), (.0132, r * .40, '#a8a29c')], '#a8a29c', n,
             welle=lambda w, z: 1 + .10 * math.sin(w * 3 + z * 700))
    for i in range(5):
        w = i * 1.3
        b.klumpen((math.cos(w) * r * .8, math.sin(w) * r * .8, .003 + i * .0016), r * .22, '#d2ccc6', 5, 3, .25)


# --- Essen, aufrecht wie in schauding.gd: unten die Hand, oben der Mund ------------------

def pizza(b, breit=.128, hoch=.170, fein=True):
    """Stück Salamipizza: blasiger Rand, Boden mit Backflecken, Käse läuft über die Kante, Salami wellt sich"""
    kx, ky = breit / .128, hoch / .170
    R = Matrix((X, Z, -Y)).transposed()
    teig = [(-.060, .014), (.060, .014), (.047, .056), (.026, .112), (.006, .164), (0, .170), (-.006, .164), (-.026, .112), (-.047, .056)]
    b.aus(PUTZ).scheibe(teig, .0070, '#d9a24a', sp(0, 0, -.0050), R, .0012, '#c08a38')
    if fein:
        R2 = Matrix((-X, Z, Y)).transposed()
        for i in range(10):
            y = b.z.uniform(.03, .14)
            x = b.z.uniform(-1, 1) * (.040 * (1 - y / .175))
            g = b.z.uniform(.003, .007)
            b.aufdruck([(x + a, y + c) for a, c in kreis(g, 6, i, g * .7)], sp(0, 0, -.0050), R2, ('#8a5a24', '#b07a34')[i % 2], .0003)
    # Soße schaut hervor, darauf der Käse mit gewelltem Rand und Nasen
    b.aus(NASS).scheibe([(x * .955, .024 + (y - .014) * .945) for x, y in teig], .0016, '#c03018', sp(0, 0, .0020), R, .0005)
    rand = []
    for (x0, y0), (x1, y1) in zip([(.053, .026), (.041, .060), (.022, .112), (.004, .158)], [(.041, .060), (.022, .112), (.004, .158), (0, .162)]):
        for t in ((0, .5) if fein else (0,)):
            w = .0022 * (1 if len(rand) % 2 else -1) if fein else 0
            rand.append((x0 + (x1 - x0) * t + w, y0 + (y1 - y0) * t))
    kaese = rand + [(-x, y) for x, y in reversed(rand)]
    b.aus(LACK).scheibe(kaese, .0030, '#ffc63a', sp(0, 0, .0034), R, .0012, '#f2b02a')
    if fein:
        for x, y, l in ((.046, .046, .012), (.030, .090, .015), (-.040, .064, .013), (-.018, .124, .010), (.012, .138, .009)):
            b.klumpen(sp(x, y - l * .25, .0025), .0042, '#ffcf52', 6, 4, .1, (.9, .8, l / .0084))
        for i in range(9):
            y = b.z.uniform(.034, .140)
            x = b.z.uniform(-1, 1) * .036 * (1 - y / .17)
            b.klumpen(sp(x, y, .0062), b.z.uniform(.004, .007), ('#ffd968', '#f0a83a', '#ffcf52')[i % 3], 6, 3, .2, (1.2, .28, 1))
    # Rand als Wulst mit Blasen und dunklen Stellen
    n = 9 if fein else 6
    weg = [sp(-.066 + .132 * i / (n - 1), .013 + .004 * math.sin(math.pi * i / (n - 1)), .001) for i in range(n)]
    b.aus(PUTZ).rohr(weg, [.0105] + [.0165 + .0022 * (i % 2) for i in range(n - 2)] + [.0105], ['#c98a3a' if i % 3 else '#d89c4c' for i in range(n)], 9 if fein else 6)
    if fein:
        for i in range(11):
            x = b.z.uniform(-.056, .056)
            w = b.z.uniform(.5, 2.6)
            b.klumpen(sp(x, .015 + math.cos(w) * .015, .001 + math.sin(w) * .0155), b.z.uniform(.004, .007), ('#e2ac5c', '#7a4a1c', '#c98a3a')[i % 3], 6, 4, .15, (1, .7, 1))
    # Salami: gewellter Rand, Fettaugen, dazu Basilikum, Olive, Peperoni
    for x, y, r in ((-.024, .048, .0130), (.024, .062, .0136), (-.006, .096, .0128), (.003, .134, .0092)):
        s = 10 if fein else 7
        dreh_ = b.z.random()
        pts = [(math.cos(TAU_ * i / s + dreh_) * r * b.z.uniform(.93, 1.06), math.sin(TAU_ * i / s + dreh_) * r * b.z.uniform(.93, 1.06)) for i in range(s)]
        m = sp(x, y, .0058)
        ring = lambda f, h, wl: [m + R @ Vector((p[0] * f, p[1] * f, h + (wl if i % 2 else 0))) for i, p in enumerate(pts)]
        b.aus(LACK).ringe([ring(.96, 0, 0), ring(1, .0016, .0014), ring(.94, .0034, .0014), ring(.78, .0020, 0)] if fein else [ring(1, 0, 0), ring(1, .003, 0)], ['#8a1814', '#b3221e', '#c43028', '#b3221e'] if fein else '#b3221e')
        if fein:
            for i in range(6):
                w, d = i * 2.4, r * .62 * math.sqrt((i + .5) / 6)
                b.aufdruck([(math.cos(w) * d + a, math.sin(w) * d + c) for a, c in kreis(.0015 + .0004 * (i % 2), 5, i)], m + sp(0, 0, .0020), R, '#f0a890', .0004)
    if fein:
        for x, y, w in ((.004, .040, 20), (.014, .112, 70), (-.026, .076, -40)):
            RR = R @ dreh_um('Z', w)
            m = sp(x, y, .0082)
            for v in (1, -1):
                b.aus(STANDARD).blatt([m + RR @ Vector(p) for p in ((-.009, 0, 0), (-.002, v * .0050, .0024), (.005, v * .0036, .0018), (.0100, 0, 0))], R @ Z, ('#3f8a3a', '#56a548')[v > 0])
        for x, y in ((.010, .078), (-.034, .034)):
            b.aus(LACK).rohr([sp(x, y, .0072) + R @ Vector((math.cos(TAU_ * i / 8) * .0042, math.sin(TAU_ * i / 8) * .0042, .0004)) for i in range(8)], .0018, '#2a2430', 5, zu=True)
        b.rohr([sp(.034, .034, .008), sp(.040, .040, .010), sp(.041, .049, .0085)], [.0028, .0024, .0008], '#e0361e', 6)
        # Käsefäden hängen an der Kante
        for x in (-.030, .012, .028):
            y = .085 - abs(x)
            b.aus(LACK).rohr([sp(x, y, .006), sp(x + .001, y - .010, .013), sp(x, y - .026, .012)], [.0022, .0011, .0004], '#ffd860', 4)
    b.lege(0, s=(kx, 1, ky))


def doener(b, fein=True):
    """Dönertasche im Papier: geröstetes Brot mit Sesam, Fleischstreifen, Salat, Rotkohl, Tomate, Zwiebel, Soße"""
    n = 14 if fein else 8
    b.aus(PUTZ)
    for s in (1, -1):
        lagen = ((.0, .030, .010), (.020, .043, .013), (.050, .053, .0142), (.085, .059, .0145), (.118, .061, .0138), (.142, .058, .0128), (.153, .054, .0095), (.157, .049, .0050)) if fein else ((.0, .030, .012), (.050, .052, .013), (.110, .060, .013), (.156, .052, .006))
        c = '#dcae68' if s > 0 else '#cf9c58'
        # Brot, innen heller
        reihen = [[sp(math.cos(TAU_ * i / n) * a * (1 + (.012 if (i + j) % 3 == 0 and fein else 0)), h, math.sin(TAU_ * i / n) * t + s * .023) for i in range(n)] for j, (h, a, t) in enumerate(lagen)]
        b.ringe(reihen, [c] * (len(lagen) - 2) + ['#f2dcae'])
        if fein:
            for i in range(16):
                h = b.z.uniform(.088, .146)
                x = b.z.uniform(-.042, .042)
                t = math.sqrt(max(.05, 1 - (x / .060) ** 2)) * .0142
                m = sp(x, h, s * (.023 + t))
                if i % 3:  # Sesam
                    b.klumpen(m, .0022, '#f6e8c0', 5, 3, .1, (.7, .45, 1.3), dreh_um('Y', i * 50))
                else:  # Grillstreifen
                    R = Matrix((X * s, Z, Y * -s)).transposed()
                    b.aufdruck([(-.010, -.0014), (.010, .0016), (.010, .0042), (-.010, .0012)], m + sp(0, 0, s * .0006), R, '#8a5a28', .0005)
    # Fleisch in gewellten Streifen
    b.aus(LEDER)
    for i in range(46 if fein else 14):
        x = b.z.uniform(-.047, .047)
        m = sp(x, .108 + b.z.random() * .050 - abs(x) * .3, b.z.uniform(-.011, .011))
        l, w = b.z.uniform(.016, .026), b.z.random() * math.pi
        d = sp(math.cos(w), math.sin(w), b.z.uniform(-.3, .3)) * l / 2
        q = sp(-math.sin(w), math.cos(w), 0) * .003
        c = ('#8a4a24', '#6e3818', '#a86030')[i % 3]
        if fein:
            b.rohr([m - d, m - d * .3 + q, m + d * .35 - q, m + d], [.0016, .0034, .0032, .0014], [c, ton(c, -.25), c], 4)
        else:
            b.kasten(m, (l, .006, .006), c, rot=dreh_um('Y', -math.degrees(w)))
    # Salat als krauses Band, Rotkohl als Fäden
    b.aus(STANDARD)
    m_ = 26 if fein else 10
    for lage, (z, c) in enumerate((((-.0150, '#6cc04a'), (.0140, '#8ad45e')) if fein else ((.012, '#6cc04a'),))):
        o, u = [], []
        for i in range(m_):
            x = -.054 + .108 * i / (m_ - 1)
            h = .148 + .010 * math.sin(i * 2.1 + lage) - abs(x) * .22
            o.append(sp(x, h + .008, z + .0050 * math.sin(i * 1.7)))
            u.append(sp(x, h - .012, z * .7))
        for i in range(m_ - 1):
            f = c if i % 2 else ton(c, -.22)
            b.blatt([u[i], u[i + 1], o[i + 1], o[i]], (0, -1, .2), f).blatt([p + Vector((0, .0004, 0)) for p in (u[i], o[i], o[i + 1], u[i + 1])], (0, 1, .2), ton(f, -.15))
    if fein:
        for i in range(16):
            x = b.z.uniform(-.044, .044)
            m = sp(x, .148 + b.z.random() * .012 - abs(x) * .25, b.z.uniform(-.008, .012))
            w = b.z.random() * math.pi
            d = sp(math.cos(w) * .008, math.sin(w) * .005, 0)
            b.aus(LACK).rohr([m - d, m + sp(0, .003, .001), m + d], .0011, ('#7a2a6a', '#a03a8a')[i % 2], 4)
    # Tomatenscheiben, Zwiebelringe, Soße
    b.aus(LACK)
    for i, x in enumerate((-.030, .006, .036)[:3 if fein else 2]):
        R = Matrix((X, Z, -Y)).transposed() @ dreh_um('Z', 20 + i * 30) @ dreh_um('X', 16 - i * 14)
        m = sp(x, .151 - abs(x) * .15, .0065)
        b.scheibe(kreis(.0110, 10 if fein else 6), .0032, '#e2483a', m, R, .0006, '#c41f1a')
        if fein:
            for j in range(4):
                a = TAU_ * j / 4 + .4
                b.aufdruck([(math.cos(a + q) * .0076 * f, math.sin(a + q) * .0076 * f) for q, f in ((0, .30), (-.5, .85), (0, 1), (.5, .85))], m + R @ Z * .0032, R, '#f4a070', .0003)
                b.aufdruck([(math.cos(a) * .0056 + x_, math.sin(a) * .0056 + y_) for x_, y_ in kreis(.0009, 4)], m + R @ Z * .0032, R, '#f8e8b0', .0007)
    if fein:
        for x, z in ((-.012, -.006), (.024, .002), (-.042, .004)):
            R = Matrix((X, Z, -Y)).transposed() @ dreh_um('X', 50)
            b.rohr([sp(x, .157 - abs(x) * .3, z) + R @ Vector((math.cos(TAU_ * i / 9) * .0085, math.sin(TAU_ * i / 9) * .0085, 0)) for i in range(9)], .0013, '#f2e2f0', 4, zu=True)
    b.aus(NASS)
    for i, x in enumerate((-.038, -.012, .006, .022, .042)[:: 1 if fein else 2]):
        b.klumpen(sp(x, .1590 - abs(x) * .30, .002 * (i % 3) - .002), .0082, '#fdf8ea', 8 if fein else 5, 5 if fein else 3, .12, (1.15, .9, .75))
    if fein:
        for x, h, l in ((-.026, .132, .020), (.030, .128, .028)):
            b.rohr([sp(x, h + .020, .034), sp(x, h, .0390), sp(x + .001, h - l * .8, .0400)], [.0030, .0026, .0036], '#fdf8ea', 6)
    # Papier: eigene Lagen mit gezacktem Rand, Falten und Aufdruck
    b.aus(PUTZ)
    k = 20 if fein else 10
    papier = []
    for h, a, t in ((-.006, .026, .026), (.006, .036, .037), (.040, .050, .0400), (.078, .0600, .0408)):
        papier.append([sp(math.cos(TAU_ * i / k) * a * (1 + (.03 if i % 2 else 0) * (h > 0)), h + (.0050 * ((i * 3) % 4 - 1.5) / 1.5 if h > .07 else 0), math.sin(TAU_ * i / k) * t * (1 + (.03 if i % 2 else 0) * (h > 0))) for i in range(k)])
    b.ringe(papier, ['#e8e2d4', '#f2eee4', '#f2eee4'], oben=False)
    b.ringe([[q * 1 + (Vector((0, 0, q.z)) - q) * .03 for q in papier[-1]], [q + (Vector((0, 0, q.z)) - q) * .05 - Z * .012 for q in papier[-1]]], '#d8d2c4', oben=False, unten=False)
    for s in (1, -1):
        R = Matrix((X * s, Z, Y * -s)).transposed()
        m = sp(0, .046, s * .0432)
        for i in range(5 if fein else 3):
            x = -.030 + i * (.015 if fein else .030)
            b.aufdruck([(x - .003, -.027), (x + .003, -.027), (x * 1.12 + .0034, .020), (x * 1.12 - .0034, .020)], m, R, '#d8302a', .0002)
        if fein:
            # Spieß mit Fleischkegel als Markenzeichen
            b.aufdruck(kreis(.0145, 12), m, R, '#f2eee4', .0008)
            b.aufdruck([(-.0035, -.0095), (.0035, -.0095), (.0085, .0060), (.0060, .0085), (-.0060, .0085), (-.0085, .0060)], m, R, '#a8562a', .0012)
            for j in range(3):
                b.aufdruck([(-.0045 - j * .0012, -.0050 + j * .0045), (.0045 + j * .0012, -.0040 + j * .0045), (.0045 + j * .0012, -.0028 + j * .0045), (-.0045 - j * .0012, -.0038 + j * .0045)], m, R, '#e09a5a', .0016)
            b.aufdruck([(-.0006, -.0130), (.0006, -.0130), (.0006, .0130), (-.0006, .0130)], m, R, '#5a5a62', .0010)


def bratwurst(b, fein=True):
    """Bratwurst im Brötchen: Grillstreifen, aufgeplatzte Pelle, Zipfel, Senf in Schlangenlinie, Brot mit Kruste"""
    n = 12 if fein else 8
    W = Vector((0, 0, 0))
    krumm = lambda h: .0028 * math.sin((h - .03) * 18)
    profil = [(.0, .0025), (.003, .0070), (.008, .0120), (.020, .0152), (.060, .0158), (.105, .0152), (.150, .0158), (.195, .0154), (.206, .0125), (.212, .0072), (.215, .0025)] if fein else [(.0, .004), (.012, .0140), (.105, .0156), (.200, .0150), (.215, .004)]
    b.aus(LACK).rohr([sp(krumm(h), h, .012) for h, _ in profil], [r for _, r in profil], ['#a8562a', '#b0602e'] * 6, n)
    if fein:
        for h, v in ((0, -1), (.215, 1)):
            b.zacke(sp(krumm(h), h - v * .001, .012), (0, 0, v), .0026, .0036 if v < 0 else .0001, '#7a3a1a', n=5)
    # Grillstreifen liegen schräg auf der Pelle
    for i in range(7 if fein else 4):
        h = .030 + i * (.026 if fein else .046)
        teil = [], []
        for j in range(7 if fein else 4):
            w = math.radians(-200 + (j / (6 if fein else 3)) * 220)
            r = .0166
            for k, dh in enumerate((0, .0055)):
                teil[k].append(sp(krumm(h) + math.cos(w) * r, h + dh + math.cos(w) * .008, .012 - math.sin(w) * r))
        for j in range(len(teil[0]) - 1):
            b.blatt([teil[0][j], teil[0][j + 1], teil[1][j + 1], teil[1][j]], sum((teil[0][j], teil[0][j + 1]), Vector()) / 2 - sp(krumm(h), h, .012), '#4a2210')
    if fein:
        # Pelle an zwei Stellen geplatzt, das Brät quillt heraus, dazu Fettperlen
        for h, x in ((.172, .006), (.118, -.007)):
            b.klumpen(sp(x + krumm(h), h, .0262), .0052, '#e0a070', 7, 4, .2, (.6, .45, 1.9))
        for i in range(10):
            w, h = b.z.uniform(.4, 2.7), b.z.uniform(.03, .20)
            b.aus(NASS).klumpen(sp(krumm(h) + math.cos(w) * .0156, h, .012 + math.sin(w) * .0156), .0016, '#e8b070', 5, 3, .1)
    # Brötchenhälften, innen hell, außen mit Kruste und Einschnitt
    b.aus(PUTZ)
    for s in (1, -1):
        c = '#e0b068' if s > 0 else '#d8a45c'
        lagen = [(.030, .008), (.034, .015), (.045, .0205), (.070, .0235), (.100, .0245), (.130, .0235), (.155, .0205), (.167, .015), (.172, .008)] if fein else [(.030, .010), (.045, .020), (.100, .024), (.155, .020), (.172, .010)]
        b.dreh([(h, r) for h, r in lagen], c, n, m=(s * .0155, .006, 0), welle=lambda w, z: 1 + (.03 * math.sin(w * 4 + z * 120) if fein else 0))
        if fein:
            for i in range(9):
                h, w = .040 + i * .0145, b.z.uniform(.3, 1.2)
                r = halbmesser(lagen)(h)
                q = Vector((s * .0155 + s * math.cos(w) * r, .006 + math.sin(w) * r, h))
                b.klumpen(q, .0044, ('#c08a40', '#ecc888', '#a87434')[i % 3], 6, 4, .2, (.7, .7, 1.2))
            # Mehlstaub an der Schnittkante
            for i in range(6):
                b.kasten((s * .021, -.0145 + .0006 * i, .050 + i * .019), (.006, .0030, .014), '#f6e2b4', rot=dreh_um('Z', s * 20))
    # Senf in einem Zug
    m = 25 if fein else 12
    weg = [sp(krumm(.026 + i * .168 / (m - 1)) + .0075 * math.sin(i * (1.35 if fein else 2.2)), .026 + i * .168 / (m - 1), .0284 - .0012 * abs(math.sin(i * 1.35))) for i in range(m)]
    b.aus(NASS).rohr(weg, [.0016] + [.0030 + .0006 * (i % 2) for i in range(m - 2)] + [.0010], '#f2b81a', 6 if fein else 4)
    if fein:
        b.klumpen(weg[0] - Z * .002, .0044, '#f2b81a', 7, 4, .1, (1, .6, 1.3))


def pommesschale(b, fein=True):
    """Pappschale mit Falz, gewelltem Rand, roten Streifen und Fettflecken"""
    lagen = lambda x, z, h, f=.006: [Vector((a, c, h)) for a, c in eckig(x, z, f)]
    b.aus(PUTZ)
    b.ringe([lagen(.049, .033, 0), lagen(.050, .034, .001), lagen(.058, .041, .022), lagen(.066, .048, .040), lagen(.0685, .0505, .0425), lagen(.0680, .0500, .0440), lagen(.0645, .0465, .0420), lagen(.0565, .0395, .022), lagen(.0485, .0325, .0035)], ['#f4efe6'] * 6 + ['#e2dccf'] * 3)
    # Streifen folgen der schrägen Wand
    p = lambda x, t, s, hub=.0005: Vector((x * (1 + .32 * t), s * (.0343 + .0140 * t + hub), .001 + .039 * t))
    for s in (1, -1):
        for i in range(9 if fein else 6):
            x = (-.040 + i * .010) if fein else (-.040 + i * .016)
            b.blatt([p(x - .0024, .10, s), p(x + .0024, .10, s), p(x + .0024, .90, s), p(x - .0024, .90, s)], (0, s, -.3), '#d8262c')
        if fein:
            for t in (.02, .94):
                b.blatt([p(-.043, t, s, .0008), p(.043, t, s, .0008), p(.043, t + .05, s, .0008), p(-.043, t + .05, s, .0008)], (0, s, -.3), '#d8262c')
            for v in (1, -1):
                # Eingesteckte Laschen an den Ecken
                b.scheibe([(0, 0), (.010, .004), (.010, .024), (0, .028)], .0012, '#e8e2d6', (v * .0535, s * .0385, .006), Matrix(((-v * .6, 0, v * .8), (s * .8, 0, s * .6), (0, 1, 0))), .0003)
        for i in range(3 if fein else 0):
            q = p(-.024 + i * .021, .30 + .2 * (i % 2), s, .0010)
            b.blatt([q + Vector((a, s * c * .34, c)) for a, c in kreis(.0040 - i * .0006, 6, i)], (0, s, -.3), '#dccfae')


def fritte(b, m, R, lang, dick=.008, col='#f6c83c', fein=True):
    """Eine Fritte: leicht gebogen, Kanten gebrochen, Enden dunkler"""
    m = Vector(m)
    if not fein:
        return b.klotz(m, (dick, dick, lang), col, .0015, R)
    bieg = b.z.uniform(-.0035, .0035)
    ring = lambda h, x, g: [m + R @ Vector((x + a, c, h)) for a, c in [(q[0], q[1]) for q in ((g, g * .55), (g * .55, g), (-g * .55, g), (-g, g * .55), (-g, -g * .55), (-g * .55, -g), (g * .55, -g), (g, -g * .55))][::2]]
    h, g = lang / 2, dick / 2 * 1.15
    b.ringe([ring(-h, 0, g * .7), ring(-h + .0015, 0, g), ring(-h * .1, bieg, g * b.z.uniform(.9, 1.1)), ring(h - .0015, 0, g), ring(h, 0, g * .65)], [ton(col, -.22), col, ton(col, .10), ton(col, -.22)])
    for v in (1, -1):
        w = v * b.z.uniform(.18, .34) * lang
        q = m + R @ Vector((bieg * .5 + g * .80, 0, w))
        b.blatt([q + R @ Vector((.0004, c, d)) for c, d in ((-g * .42, -g * .8), (g * .42, -g * .5), (g * .3, g * .9), (-g * .3, g * .6))], R @ X, ton(col, -.30))
        b.klumpen(m + R @ Vector((bieg * .5, -g * .82, -w)), g * .34, ton(col, .22), 4, 3, .2)


def klecks(b, m, r, h, col, glanz='#ffffff', fein=True):
    """Soßenklecks mit Kringel und Glanzpunkt"""
    m = Vector(m)
    n = 10 if fein else 7
    b.aus(NASS).dreh([(0, r * 1.0), (h * .28, r * 1.02), (h * .55, r * .78), (h * .78, r * .48), (h, r * .16)], col, n, m=m, welle=lambda w, z: 1 + .08 * math.sin(w * 3 + z * 260))
    if fein:
        b.rohr([m + Vector((math.cos(i * .8) * r * (.62 - i * .065), math.sin(i * .8) * r * (.62 - i * .065), h * (.62 + i * .055))) for i in range(9)], [r * .10] + [r * .13] * 7 + [r * .04], ton(col, .18), 5)


def pilz(b, H=.075, R=.034, fein=True, hut='#8a4a22', stiel='#ecdfc2'):
    """Pilz: Stiel mit Ring und Erde, Lamellen unter dem Hut, eingerollter Rand, Schuppen"""
    k, q, n = H / .075, R / .034, 12 if fein else 8
    krumm = lambda z: Vector((.0022 * math.sin(z * 55), 0, z))
    st = [(.0, .0085), (.003, .0122), (.010, .0104), (.022, .0086), (.034, .0082), (.0450, .0090)] if fein else [(.0, .0115), (.012, .009), (.045, .0085)]
    b.aus(HAUT).rohr([krumm(z * k) for z, _ in st], [r * q for _, r in st], [ton(stiel, -.25), stiel, stiel, ton(stiel, .15)], 9 if fein else 6)
    o = krumm(.040 * k)
    P = [(.0050, .010), (.0035, .022), (.0005, .0315), (.0010, .0335), (.0045, .0342), (.0110, .0332), (.0190, .0285), (.0265, .0200), (.0320, .0110), (.0350, .0040)] if fein else [(.003, .010), (.0010, .032), (.010, .034), (.024, .026), (.0350, .006)]
    farben = (['#e6d2a8', '#dcc496', ton(hut, .12), hut, hut, hut, ton(hut, .08), ton(hut, .14)] if fein else ['#e6d2a8', hut])
    b.dreh([(z * k, r * q, farben[min(i, len(farben) - 1)]) for i, (z, r) in enumerate(P)], hut, n, m=o, welle=lambda w, z: 1 + (.035 * math.sin(w * 3 + 1) if fein else 0))
    if fein:
        # Lamellen
        for i in range(20):
            w = TAU_ * i / 20
            d = Vector((math.cos(w), math.sin(w), 0))
            a, c = o + d * .0100 * q + Z * .0045 * k, o + d * .0300 * q + Z * .0012 * k
            t = Vector((-d.y, d.x, 0))
            b.aus(PUTZ).blatt([a, c, c - Z * .0022, a - Z * .0040], t, '#c8ae7c').blatt([a, a - Z * .0040, c - Z * .0022, c], -t, '#b89c6a')
        # Hautring am Stiel, ausgefranst
        z = krumm(.031 * k)
        b.aus(HAUT).ringe([[z + Vector((math.cos(TAU_ * i / 12) * r * q, math.sin(TAU_ * i / 12) * r * q, h - (.0022 if i % 2 and r > .01 else 0))) for i in range(12)] for r, h in ((.0082, .001), (.0132, -.0030), (.0128, -.0042), (.0080, -.0010))], ton(stiel, .2), oben=False, unten=False)
        for i in range(5):
            w = i * 1.3
            b.aus(PUTZ).klumpen((math.cos(w) * .0108 * q, math.sin(w) * .0108 * q, .0035 + .002 * (i % 2)), .0026, '#4a3424', 5, 3, .25)
    # Helle Schuppen
    rr = halbmesser([(r, z) for z, r in P if z > .004])
    for i in range(14 if fein else 5):
        w, r = i * 2.4 + .3, (.0050 + .0260 * math.sqrt(i / 14) if fein else .012 + .012 * (i % 2)) * q
        z = rr(r / q) * k
        d = Vector((math.cos(w), math.sin(w), 0))
        steil = (rr(r / q - .002) - rr(r / q + .002)) * k / .004
        nn = (d * steil + Z).normalized()
        b.aus(PUTZ).zacke(o + d * r + Z * z - nn * .0008, nn, (.0046 - .0012 * (i % 3)) * (1 if fein else 1.1), .0030, '#f0dcb0', n=5)


def bong(b, H=.360, R=.078, fein=True, glas='#38d8a8', kopf_vorn=True):
    """Bong: bauchiger Kolben, Eisring, Steckrohr mit Messingkopf, Kickloch, Aufkleber und Tropfen"""
    k, q, n = H / .360, R / .078, 14 if fein else 10
    P = [(.0, .0540), (.003, .0585), (.009, .0605), (.012, .0580), (.018, .0640), (.034, .0745), (.052, .0780), (.070, .0772), (.088, .0690), (.103, .0560), (.115, .0390), (.124, .0300), (.140, .0262), (.225, .0255), (.229, .0290), (.234, .0290), (.238, .0255), (.333, .0250), (.337, .0300), (.341, .0332), (.355, .0332), (.360, .0300)]
    if not fein:
        P = [(.0, .0580), (.010, .0600), (.034, .0745), (.060, .0780), (.092, .0660), (.120, .0330), (.140, .0262), (.335, .0250), (.341, .0332), (.355, .0332), (.360, .0300)]
    P = [(z * k, r * q) for z, r in P]
    rr = halbmesser(P)
    b.aus(GLAS).dreh([(.007 * k, .020 * q), (.004 * k, .044 * q)] + P + [(.3595 * k, .0268 * q), (.330 * k, .0222 * q)], glas, n, 'Glas', oben=False)
    if fein:
        # Eiszapfen im Rohr halten das Eis
        for i in range(3):
            w = TAU_ * i / 3 + .5
            b.zacke((math.cos(w) * .024 * q, math.sin(w) * .024 * q, .2315 * k), (-math.cos(w), -math.sin(w), .5), .0050, .0170, ton(glas, .3), n=5, mat='Glas')
        for i in range(9):
            w = TAU_ * i / 9
            b.kugel((math.cos(w) * .0745 * q, math.sin(w) * .0745 * q, .0720 * k), .0052, ton(glas, .25), None, 6, 4, 'Glas')
    b.aus(LACK)
    for z in (.150, .262):
        b.dreh([((z + h) * k, r * q) for h, r in ((0, .0258), (.0010, .0272), (.0090, .0272), (.0100, .0258))], '#ff4fb4', n, oben=False, unten=False)
    # Steckrohr mit Kopf, in der Hand zeigt er von der Kamera weg
    v = -1 if kopf_vorn else 1
    a, e = Vector((0, .050 * q * v, .060 * k)), Vector((0, .112 * q * v, .150 * k))
    b.aus(METALL).rohr([a, e], .0080, '#c0c6d0', 8 if fein else 6)
    d = (e - a).normalized()
    g = a + d * .026
    b.aus(GUMMI).rohr([g - d * .004, g, g + d * .006, g + d * .009], [.0100, .0135, .0125, .0095], '#1e1e26', 10)
    b.aus(METALL)
    for i in range(3):
        q_ = a.lerp(e, .55 + i * .10)
        b.rohr([q_, q_ + d * .0025], .0092, '#e2e6ec', 8)
    R_ = dreh_um('X', -20 * v)
    m = Vector((0, .112 * q * v, .148 * k))
    s = 11 if fein else 8
    b.dreh([(-.004, .0060), (0, .0085), (.006, .0135), (.014, .0190), (.0225, .0205), (.0250, .0198), (.0250, .0168), (.0190, .0140)] if fein else [(0, .007), (.010, .017), (.024, .020), (.025, .016), (.020, .013)], '#d8a03a', s, m=m, R=R_)
    b.aus(STANDARD).dreh([(.0185, .0142), (.0205, .0136), (.0220, .0080)], '#4f7a2a', s, m=m, R=R_)
    for i in range(8):
        w = i * 2.4
        b.klumpen(m + R_ @ Vector((math.cos(w) * .0085 * math.sqrt(i / 8), math.sin(w) * .0085 * math.sqrt(i / 8), .0222)), .0034, ('#5f8a34', '#3f6420', '#8a7a34')[i % 3], 5, 3, .25)
    b.aus(METALL).rohr([m + R_ @ Vector((.019, 0, .016)), m + R_ @ Vector((.026, 0, .019)), m + R_ @ Vector((.031, 0, .026))], [.0024, .0020, .0030], '#d8a03a', 6)
    # Aufkleber: grinsendes Gesicht vorn hinten am Rohr
    b.aus(LACK)
    zr = lambda z: .0253 * q
    for mitte in (90, -90) if fein else (90,):
        w = lambda pts, c, hub: b.wickel(pts, zr, n, c, mitte, hub, .200 * k)
        w(kreis(.0150, 12 if fein else 8), '#ffd83a', .0006)
        for x in (-.0052, .0052):
            w([(x + a, .0040 + c) for a, c in kreis(.0020, 5, 0, .0032)], '#1a1408', .0010)
        w([(-.0085, -.0030), (.0085, -.0030), (.0050, -.0085), (-.0050, -.0085)], '#1a1408', .0010)
        if fein:
            w([(-.0028, -.0068), (.0028, -.0068), (.0020, -.0110), (-.0020, -.0110)], '#f0506a', .0014)
    if fein:
        b.tropfen(rr, n, 24, .016 * k, .100 * k, .0022)
        b.tropfen(rr, n, 14, .165 * k, .225 * k, .0018)
        b.tropfen(rr, n, 14, .280 * k, .330 * k, .0018)


def kapsel(b):
    """Zweifarbige Kapsel: Naht, eingeprägtes Lachgesicht, Glanzstreifen"""
    R, m = dreh_um('Y', 90), sp(0, .009, 0)
    b.aus(LACK).dreh([(-.0190, .0022), (-.0176, .0050), (-.0150, .0074), (-.0110, .0090), (-.0014, .0092), (-.0010, .0088)], '#ff3f9a', 14, m=m, R=R)
    b.dreh([(-.0010, .0086), (.0100, .0085), (.0140, .0072), (.0168, .0050), (.0190, .0020)], '#5fe8ff', 14, m=m, R=R)
    b.dreh([(-.0024, .0092), (-.0020, .0096), (-.0008, .0096), (-.0004, .0092)], '#ffa0cc', 14, m=m, R=R)
    b.aus(STANDARD)
    auf = lambda x, y, pts: b.aufdruck([(x + a, y + d) for a, d in pts], (0, 0, .0183 - (.0006 if x > 0 else 0)), Matrix.Identity(3), '#ffffff', .0003)
    for v in (1, -1):
        auf(-.0075 + v * .0016, .0010, kreis(.0007, 6, 0, .0010))
        auf(.0065, v * .0014, [(-.0040, -.0005), (.0040, -.0005), (.0040, .0005), (-.0040, .0005)])
    auf(-.0075, -.0014, [(-.0026, .0006), (.0026, .0006), (.0014, -.0010), (-.0014, -.0010)])
    for x0, x1, r, c in ((-.011, -.004, .0094, '#ffc0de'), (.001, .010, .0088, '#d0fbff')):
        p = lambda x, w: m + Vector((x, -math.cos(w) * r, math.sin(w) * r))
        b.blatt([p(x0, .62), p(x1, .62), p(x1 - .001, .80), p(x0 + .001, .80)], (0, -1, 1), c)


def beutel(b, m, R, g, hoch=False):
    """Tütchen mit Zip und Pulver darin, liegt in der Ebene x, y von R"""
    f = g / .013
    for v in (1, -1) if hoch else (1,):
        ix = []
        for i in range(9):
            for j in range(5):
                x, y = -.013 + .026 * i / 8, -.013 + .026 * j / 4
                h = .0050 * max(0.0, 1 - (x / .013) ** 2) * max(0.0, 1 - ((y + .004) / .0105) ** 2) + .0006 * ((i + j) % 2) + .0004
                ix.append(m + R @ Vector((x * f, y * f, v * h * f)))
        for i in range(8):
            for j in range(4):
                q = [ix[i * 5 + j], ix[i * 5 + 5 + j], ix[i * 5 + 6 + j], ix[i * 5 + 1 + j]]
                b.aus(GLAS).blatt(q, R @ (Z * v), ('#ffffff', '#eef2f8')[(i + j) % 2] if j < 3 else '#b8d0e4')
        b.aus(GLAS).blatt([m + R @ Vector((x * f, y * f, v * .0005 * f)) for x, y in ((-.0132, .0125), (.0132, .0125), (.0132, .0172), (-.0132, .0172))], R @ (Z * v), '#cfe0ee')
    b.aus(LACK).klotz(m + R @ Vector((0, .0135 * f, 0)), (.0275 * f, .0022 * f, .0018 * f), '#4a8ae0', .0005, R)
    b.klotz(m + R @ Vector((0, .0165 * f, 0)), (.0275 * f, .0012 * f, .0012 * f), '#dfe8f0', .0003, R)


def pommeslage(b, g):
    """Eine Lage Fritten, oben mit Mayo, Ketchup, Salz und Gabel"""
    b.z.seed(20 + g)
    for i in range(15):
        ort = sp(b.z.uniform(-.044, .044), .028 + (2 - g) * .012 + b.z.uniform(0, .006), b.z.uniform(-.026, .026))
        R = dreh_um('Z', b.z.uniform(0, 360)) @ dreh_um('Y', b.z.uniform(-42, 42) + 90 * (i % 3 == 0)) @ dreh_um('X', b.z.uniform(-32, 32))
        fritte(b.aus(LACK), ort, R, b.z.uniform(.052, .066), .0082, ('#f6c83c', '#eebb30', '#fad860')[i % 3])
    if g == 0:
        for i in range(26):
            b.aus(NASS).kasten(sp(b.z.uniform(-.045, .045), b.z.uniform(.056, .068), b.z.uniform(-.026, .026)), (.0014, .0014, .0014), '#ffffff', rot=dreh_um('X', i * 30))
        klecks(b, sp(.012, .050, 0), .026, .024, '#fdf4dc')
        klecks(b, sp(-.026, .048, .008), .018, .021, '#c81e1e')
        R = Matrix((X, Z, -Y)).transposed() @ dreh_um('Z', -38)
        b.aus(LACK).scheibe([(-.0020, 0), (.0020, 0), (.0024, .024), (.0052, .028), (.0052, .040), (.0032, .040), (.0032, .031), (.0011, .031), (.0011, .040), (-.0011, .040), (-.0011, .031), (-.0032, .031), (-.0032, .040), (-.0052, .040), (-.0052, .028), (-.0024, .024)], .0016, '#ff5a7a', sp(.026, .046, -.012), R)
