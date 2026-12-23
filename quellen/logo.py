"""Zeichnet Logo, Zonentitel, Heul- und Lach-Zeichen und kopiert das Titelbild (Pflichtenheft, Kapitel 21). Braucht Pillow.
Aufruf: python3 quellen/logo.py bilder [name ...]      ohne Namen entstehen alle"""
import math, os, random, sys
from PIL import Image, ImageDraw

FLAECHE, FLAECHE_2, SCHATTEN, RAND = '#fadeb8', '#f0ceaa', '#b98f6b', '#24082e'
ECKE = .055     # abgeschrägte Ecke, bezogen auf die Buchstabenhöhe
NEIGUNG = 5     # Grad, nach rechts ansteigend
FEIN = 3        # so viel größer wird gezeichnet, danach verkleinert

# Breite, Umriss, Löcher. Höhe 1, y nach unten
BUCHSTABEN = {
    'A': (.78, [(.1, 0), (.68, 0), (.78, .16), (.78, 1), (.47, 1), (.47, .74), (.31, .74), (.31, 1), (0, 1), (0, .16)], [[(.31, .25), (.47, .25), (.47, .49), (.31, .49)]]),
    'B': (.74, [(0, 0), (.7, 0), (.7, .43), (.63, .49), (.74, .56), (.74, 1), (0, 1)], [[(.31, .21), (.42, .21), (.42, .38), (.31, .38)], [(.31, .61), (.44, .61), (.44, .79), (.31, .79)]]),
    'D': (.76, [(0, 0), (.6, 0), (.76, .15), (.76, .85), (.6, 1), (0, 1)], [[(.32, .25), (.45, .25), (.45, .75), (.32, .75)]]),
    'E': (.66, [(0, 0), (.66, 0), (.66, .25), (.32, .25), (.32, .38), (.58, .38), (.58, .61), (.32, .61), (.32, .75), (.66, .75), (.66, 1), (0, 1)], []),
    'F': (.68, [(0, 0), (.68, 0), (.68, .25), (.33, .25), (.33, .41), (.61, .41), (.61, .65), (.33, .65), (.33, 1), (0, 1)], []),
    'H': (.78, [(0, 0), (.31, 0), (.31, .36), (.47, .36), (.47, 0), (.78, 0), (.78, 1), (.47, 1), (.47, .62), (.31, .62), (.31, 1), (0, 1)], []),
    'I': (.34, [(0, 0), (.34, 0), (.34, 1), (0, 1)], []),
    'N': (.8, [(0, 0), (.3, 0), (.5, .42), (.5, 0), (.8, 0), (.8, 1), (.5, 1), (.3, .58), (.3, 1), (0, 1)], []),
    'O': (.78, [(0, 0), (.78, 0), (.78, 1), (0, 1)], [[(.32, .25), (.46, .25), (.46, .75), (.32, .75)]]),
    'R': (.76, [(0, 0), (.72, 0), (.72, .52), (.62, .61), (.76, 1), (.43, 1), (.34, .7), (.31, .7), (.31, 1), (0, 1)], [[(.31, .23), (.43, .23), (.43, .45), (.31, .45)]]),
    'S': (.7, [(0, 0), (.7, 0), (.7, .25), (.33, .25), (.33, .38), (.7, .38), (.7, 1), (0, 1), (0, .75), (.37, .75), (.37, .62), (0, .62)], []),
    'T': (.76, [(0, 0), (.76, 0), (.76, .27), (.54, .27), (.54, 1), (.22, 1), (.22, .27), (0, .27)], []),
    'U': (.76, [(0, 0), (.31, 0), (.31, .74), (.45, .74), (.45, 0), (.76, 0), (.76, 1), (0, 1)], []),
}
# Zeile: Text, Höhe je Buchstabe, Einzug von links und Abstand zur Zeile darüber in Höhen des letzten Buchstabens
LOGO = [('FISTUS', (1.33, 1.08, 1.12, 1.05, .97, 1), 0, 0), ('FEST', (1.27, 1.13, 1.11, 1), .78, .2)]
TITEL = {'draussen': 'DRAUSSEN', 'drinnen': 'DRINNEN', 'hinten': 'HINTEN', 'oben': 'OBEN'}


def drehsinn(p):
    return sum(x1 * y2 - x2 * y1 for (x1, y1), (x2, y2) in zip(p, p[1:] + p[:1]))


def ecken_ab(p, z, c):
    """Schrägt alle nach außen stehenden Ecken ab, jede etwas anders"""
    aus, sinn = [], drehsinn(p)
    for a, b, n in zip(p[-1:] + p[:-1], p, p[1:] + p[:1]):
        l1, l2 = math.dist(a, b), math.dist(b, n)
        if ((b[0] - a[0]) * (n[1] - b[1]) - (b[1] - a[1]) * (n[0] - b[0])) * sinn <= 0:
            aus.append(b)
            continue
        for ziel, l in ((a, l1), (n, l2)):
            s = min(c * z.uniform(.55, 1.45), l * .42) / l
            aus.append((b[0] + (ziel[0] - b[0]) * s, b[1] + (ziel[1] - b[1]) * s))
    return aus


def huelle(punkte):
    """Konvexe Hülle"""
    p = sorted(set(punkte))
    def halb(q):
        h = []
        for a in q:
            while len(h) > 1 and (h[-1][0] - h[-2][0]) * (a[1] - h[-2][1]) - (h[-1][1] - h[-2][1]) * (a[0] - h[-2][0]) <= 0:
                h.pop()
            h.append(a)
        return h
    return halb(p)[:-1] + halb(p[::-1])[:-1]


def dick(d, p, r, farbe):
    """Füllt das Vieleck und einen eckigen Rand der Breite r darum"""
    acht = [(r * 1.04 * math.cos(math.pi / 8 + i * math.pi / 4), r * 1.04 * math.sin(math.pi / 8 + i * math.pi / 4)) for i in range(8)]
    d.polygon(p, fill=farbe)
    for a, b in zip(p, p[1:] + p[:1]):
        d.polygon(huelle([(q[0] + x, q[1] + y) for q in (a, b) for x, y in acht]), fill=farbe)


def innen(p, x, y):
    drin = False
    for (x1, y1), (x2, y2) in zip(p, p[1:] + p[:1]):
        if (y1 > y) != (y2 > y) and x < (x2 - x1) * (y - y1) / (y2 - y1) + x1:
            drin = not drin
    return drin


def riss(p, loecher, z):
    """Gezackter Riss vom Rand nach innen, läuft spitz zu"""
    for _ in range(80):
        i = z.randrange(len(p))
        a, b = p[i], p[(i + 1) % len(p)]
        l = math.dist(a, b)
        if l < .16:
            continue
        t = z.uniform(.25, .75)
        x, y = a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t
        nx, ny = (b[1] - a[1]) / l, -(b[0] - a[0]) / l
        if not innen(p, x + nx * .02, y + ny * .02):
            nx, ny = -nx, -ny
        mitte, w = [(x - nx * .01, y - ny * .01)], math.atan2(ny, nx) + z.uniform(-.4, .4)
        for k in range(z.randint(3, 4)):
            w += z.uniform(.45, .95) * (1 if k % 2 else -1)
            s = z.uniform(.035, .065)
            mitte.append((mitte[-1][0] + math.cos(w) * s, mitte[-1][1] + math.sin(w) * s))
        if all(innen(p, *q) and not any(innen(h, *q) for h in loecher) for q in mitte[1:]):
            seiten = [], []
            for k, (mx, my) in enumerate(mitte):
                b_ = .0085 * (1 - k / (len(mitte) - 1)) + .001
                seiten[0].append((mx - ny * b_, my + nx * b_))
                seiten[1].append((mx + ny * b_, my - nx * b_))
            return seiten[0] + seiten[1][::-1]
    return None


def buchstabe(zeichen, z):
    """Umriss, Löcher, dunklere Flächen und Risse in Höhe 1"""
    breite, umriss, loecher = BUCHSTABEN[zeichen]
    schief = z.uniform(-.025, .025)
    def verzogen(p):
        return [(x + schief * (y - .5) + z.uniform(-.008, .008), y + z.uniform(-.008, .008)) for x, y in p]
    umriss = ecken_ab(verzogen(umriss), z, ECKE)
    loecher = [ecken_ab(verzogen(h), z, ECKE * .5) for h in loecher]
    y = z.uniform(.72, .84)
    flaechen = [[(-.2, y + z.uniform(-.06, .06)), (breite + .2, y + z.uniform(-.06, .06)), (breite + .2, 1.2), (-.2, 1.2)]]
    risse = [r for r in (riss(umriss, loecher, z) for _ in range(z.randint(2, 4))) if r]
    return breite, umriss, loecher, flaechen, risse


def schriftzug(zeilen, breite_px, start, zeilenhoehe=1.12):
    """Zeilen aus Buchstaben als durchsichtiges Bild. Jede Zeile steigt an, die Unterkanten folgen der Neigung."""
    z = random.Random(start)
    teile, oben = [], 0.
    for text, hoehen, einzug, abstand in zeilen:
        x = einzug
        oben += abstand
        for zeichen, h in zip(text, hoehen):
            b = buchstabe(zeichen, z)
            y = oben + (max(hoehen) - h) * .42 + z.uniform(-.015, .015)
            teile.append((b, x, y, h))
            x += b[0] * h + .075
        oben += max(hoehen) * .5 + zeilenhoehe * .5
    w = math.radians(-NEIGUNG)
    rand, tief = .135, .05
    def lage(p, x, y, h):
        # Die ganze Zeile ist gedreht: Sie steigt an, senkrechte Kanten lehnen oben nach links
        aus = []
        for px, py in p:
            X, Y = x + px * h, y + py * h
            aus.append((X - Y * math.sin(w), Y + X * math.sin(w)))
        return aus
    alle = [q for b, x, y, h in teile for q in lage(b[1], x, y, h)]
    x0, x1 = min(q[0] for q in alle) - rand - .02, max(q[0] for q in alle) + rand + .02
    y0, y1 = min(q[1] for q in alle) - rand - .02, max(q[1] for q in alle) + rand + tief + .02
    f = breite_px * FEIN / (x1 - x0)
    groesse = breite_px * FEIN, int(round((y1 - y0) * f / FEIN)) * FEIN
    def px(p, dy=0.):
        return [((X - x0) * f, (Y - y0 + dy) * f) for X, Y in p]
    bild = Image.new('RGBA', groesse, (0x24, 0x08, 0x2e, 0))
    d = ImageDraw.Draw(bild)
    for b, x, y, h in teile:
        for dy in (0, tief / 2, tief):
            dick(d, px(lage(b[1], x, y, h), dy), rand * f, RAND)
    for b, x, y, h in teile:
        _, umriss, loecher, flaechen, risse = b
        maske = Image.new('L', groesse, 0)
        m = ImageDraw.Draw(maske)
        m.polygon(px(lage(umriss, x, y, h)), fill=255)
        for loch in loecher:
            m.polygon(px(lage(loch, x, y, h)), fill=0)
        kasten = maske.getbbox()
        # Schatten: dieselbe Form, ein Stück nach unten gezogen
        for i in range(1, 9):
            bild.paste(SCHATTEN, (0, int(tief * f * i / 8)), maske)
        farbe = Image.new('RGB', groesse, FLAECHE)
        c = ImageDraw.Draw(farbe)
        for fl in flaechen:
            c.polygon(px(lage(fl, x, y, h)), fill=FLAECHE_2)
        for r in risse:
            c.polygon(px(lage(r, x, y, h)), fill=SCHATTEN)
        bild.paste(farbe.crop(kasten), kasten[:2], maske.crop(kasten))
    return bild.resize((breite_px, groesse[1] // FEIN), Image.LANCZOS)


# ---------------------------------------------------------------- Zeichen
def zeichen(art):
    """Gelbes Achteck, weint oder lacht"""
    s = 256 * 4
    bild = Image.new('RGBA', (s, s), (0x24, 0x08, 0x2e, 0))
    d = ImageDraw.Draw(bild)
    def v(punkte, farbe):
        d.polygon([(x * s, y * s) for x, y in punkte], fill=farbe)
    def achteck(r):
        return [(.5 + r * math.cos(math.pi / 8 + i * math.pi / 4), .5 + r * math.sin(math.pi / 8 + i * math.pi / 4)) for i in range(8)]
    def strich(punkte, b):
        for a, c in zip(punkte, punkte[1:]):
            dick(d, [(a[0] * s, a[1] * s), (c[0] * s, c[1] * s), (a[0] * s, a[1] * s + 1)], b * s / 2, RAND)
    def beide(p):
        return p, [(1 - x, y) for x, y in p]
    v(achteck(.5), RAND)
    v(achteck(.5 - 18 / 256 / math.cos(math.pi / 8)), '#fdce64')
    if art == 'lachen':
        for p in beide([(.2, .32), (.36, .4), (.2, .48)]):  # zugekniffen: > <
            strich(p, .045)
        v([(.24, .55), (.76, .55), (.7, .76), (.58, .85), (.42, .85), (.3, .76)], '#5c1a24')
        v([(.28, .55), (.72, .55), (.7, .635), (.3, .635)], '#f2e9e4')
        for p in beide([(.1, .5), (.2, .56), (.17, .68), (.08, .7), (.04, .6)]):
            v([(.5 + (x - .11) * 1.35 - .39, .6 + (y - .6) * 1.25) if x < .5 else (.5 + (x - .89) * 1.35 + .39, .6 + (y - .6) * 1.25) for x, y in p], RAND)
            v(p, '#84defd')
    else:
        for p in beide([(.2, .4), (.28, .45), (.4, .42)]):  # zu, hängende Lider
            strich(p, .045)
        for p in beide([(.2, .48), (.36, .48), (.34, .88), (.2, .84)]):
            v([(x + (.018 if x > (.28 if x < .5 else .72) else -.018), y) for x, y in p], RAND)
            v(p, '#84defd')
        v([(.41, .6), (.59, .6), (.61, .8), (.56, .86), (.44, .86), (.39, .8)], '#5c1a24')
        v([(.42, .6), (.58, .6), (.585, .65), (.415, .65)], '#f2e9e4')
    return bild.resize((256, 256), Image.LANCZOS)


def machen(name):
    if name == 'logo':
        return schriftzug(LOGO, 2048, 4)
    if name in ('heulen', 'lachen'):
        return zeichen(name)
    if name == 'titelbild':
        return Image.open(os.path.join(os.path.dirname(__file__), '../docs/referenz/bild1_rot.png')).convert('RGB')
    text = TITEL[name.removeprefix('titel_')]
    z = random.Random(name)
    return schriftzug([(text, [z.uniform(.96, 1.16) for _ in text], 0, 0)], 1024, name)


if __name__ == '__main__':
    import musik
    ordner = sys.argv[1]
    os.makedirs(ordner, exist_ok=True)
    dateien = []
    for name in sys.argv[2:] or ['logo', *('titel_' + t for t in TITEL), 'heulen', 'lachen', 'titelbild']:
        datei = f'{ordner}/{name}.png'
        machen(name).save(datei, optimize=True)
        dateien.append(datei)
    musik.eintragen(dateien, 'logo.py')
    print(len(dateien), 'Bilder')
