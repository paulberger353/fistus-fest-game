"""Fundgerichte in den Maßen von skripte/welt/gerichte.gd: aufrecht, unten die Griffstelle, oben die Seite, in die er beißt."""
from kram import *
from waffen import bogen, AUFRECHT


def sockengurke(b):
    """Gewürzgurke in einer getragenen Tennissocke: Bündchen gestrickt, Streifen, Loch mit Zeh, Flecken, Dillzweig"""
    P = [(.030, .018), (.050, .0215), (.080, .0240), (.110, .0258), (.130, .0262), (.155, .0252), (.175, .0225), (.190, .0170), (.200, .0100), (.205, .0040)]
    b.aus(NASS).dreh(P, '#5e8a2a', 12, welle=lambda w, z: 1 + .035 * math.sin(w * 4) + .02 * math.sin(z * 260 + w * 2))
    r = halbmesser(P)
    # Längsstreifen und Warzen mit hellem Kern
    for i in range(6):
        for h in (.114, .138, .160):
            b.wickel([(-.0014, h), (.0014, h), (.0008, h + .020), (-.0008, h + .020)], r, 12, ('#86a840', '#4a7220')[i % 2], 60 * i + 15 + h * 90, .0012)
    for i in range(30):
        h, w = .115 + b.z.random() * .078, i * 2.4
        d = Vector((math.sin(w), -math.cos(w), 0))
        q = d * r(h) + Z * h
        b.aus(LACK).klumpen(q, .0038 + .001 * (i % 2), '#86b040', 6, 4, .15)
        if i % 2:
            b.klumpen(q + d * .0030, .0014, '#d8e8a0', 5, 3, .1)
    b.rohr([(0, 0, .203), (.001, .001, .2055)], [.0040, .0030], '#8a8a3a', 6)
    # Dill klebt daran
    a = Vector((.018, -.018, .118))
    b.aus(STANDARD).rohr([a, a + Vector((.002, -.004, .02)), a + Vector((-.002, -.003, .044))], .0010, '#3a6a24', 4)
    for i in range(10):
        q = a + Vector((0, -.003, .006 + i * .0040))
        b.rohr([q, q + Vector(((.010 if i % 2 else -.010), -.002, .006))], [.0008, .0002], '#4a8230', 3)
    # Socke: Rippen am Bündchen, geringelte Falten
    c = '#e8e4d4'
    b.aus(STOFF).dreh([(.0, .008), (.004, .0190), (.010, .0245), (.018, .0262), (.024, .0250), (.032, .0278), (.038, .0264), (.046, .0288), (.052, .0276), (.060, .0296), (.066, .0290)], c, 14, welle=lambda w, z: 1 + .035 * math.sin(w * 3 + z * 150))
    b.zahnrad([(.064, .0296, .0282), (.0725, .0308, .0296, '#c4262c'), (.0825, .0320, .0306, c), (.0890, .0324, .0308, '#2a4a9a'), (.0985, .0332, .0314, c), (.1060, .0338, .0318, c), (.1100, .0330, .0312, ton(c, -.15)), (.1080, .0275, .0265, ton(c, -.25))], 20, c, oben=False, unten=False)
    # Fußteil hängt vorn herunter
    fuss = bogen([sp(0, .022, .012), sp(0, .024, .036), sp(0, .012, .058), sp(0, -.002, .072)], 2)
    b.rohr(fuss, [.0205, .0225, .0215, .0225, .0205, .0190, .0120], ['#d8d2bc', '#ccc6ae'], 12)
    b.rohr([fuss[5], fuss[6], fuss[6] + sp(0, -.004, .004)], [.0195, .0128, .0060], '#c4bca0', 12)
    m = sp(.004, .0165, .0720)
    b.rohr([m + AUFRECHT @ Vector((math.cos(TAU_ * i / 9) * .0098, math.sin(TAU_ * i / 9) * .0098, .001 * (i % 2))) for i in range(9)], .0018, '#b8b094', 4, zu=True)
    b.aus(HAUT).klumpen(m + sp(0, 0, .0020), .0098, '#e8b090', 9, 6, .03, (1, 1.05, 1))
    b.aus(LACK).aufdruck(kreis(.0046, 7, 0, .0040), m + sp(0, .0035, .0118), AUFRECHT, '#f4dcc8', .0004)
    # Flecken, Fusseln, Fliege
    b.aus(PUTZ)
    for w, h, g in ((-60, .040, .0085), (120, .050, .0110), (30, .030, .0080), (200, .056, .0060)):
        b.wickel(kreis(g, 7, w, g * .7), lambda z: .0290, 14, '#b8a468', w, .0012, h)
    for i in range(9):
        w = i * 2.4
        d = Vector((math.cos(w), math.sin(w), 0))
        b.aus(HAAR).rohr([d * .030 + Z * (.034 + i * .006), d * .035 + Z * (.038 + i * .006)], .0004, '#4a4038', 3)


def keule(b):
    """Hähnchenkeule: Knochen mit Gelenkkopf, knusprige Haut, Biss mit Fleischfasern, Pflaster, Soße"""
    b.aus(PUTZ).rohr([(0, 0, z) for z in (.004, .012, .030, .055, .075, .090)], [.0098, .0106, .0082, .0074, .0086, .0110], ['#f2ead8', '#e6dcc4'], 9)
    for s in (-1, 1):
        b.klumpen(sp(s * .0088, .0035, 0), .0112, '#f2ead8', 9, 6, .06, (1, 1.1, 1))
        b.klumpen(sp(s * .0060, .010, .006), .0060, '#d8c8a4', 6, 4, .1)
    b.aus(LACK).rohr([(.002, 0, .010), (.006, -.006, .030), (.004, -.008, .060)], [.0024, .0016, .0024], '#c89068', 5)
    P = [(.076, .010), (.081, .0175), (.090, .0240), (.104, .0345), (.122, .0425), (.140, .0465), (.158, .0480), (.172, .0440), (.184, .0350), (.193, .0240), (.200, .0090)]
    b.dreh(P, '#b8641e', 14, welle=lambda w, z: 1 + .035 * math.sin(w * 5 + z * 70) + .025 * math.sin(w * 2 - z * 140), platt=(1, .94))
    r = halbmesser(P)
    for i in range(40):
        w, h = i * 2.4, .088 + .104 * ((i * 7) % 40) / 40
        d = Vector((math.sin(w), -math.cos(w) * .94, 0))
        b.klumpen(d * r(h) * .985 + Z * h, b.z.uniform(.0045, .0095), ('#d88a34', '#8a4212', '#c87426', '#e8a048')[i % 4], 6, 4, .22, (1, 1, .8))
    # Hautzipfel am Knochen
    for i in range(8):
        w = TAU_ * i / 8
        d = Vector((math.cos(w), math.sin(w), 0))
        b.zacke(d * .0130 + Z * .080, d * .5 - Z, .0052, .013 + .005 * (i % 2), '#a8541a', n=4)
    # Angebissen: Zahnbögen, helles Fleisch in Fasern
    m = sp(.030, .150, .026)
    R = richte(sp(.72, .1, .62))
    b.aus(NASS).dreh([(.004, .0240, '#8a4212'), (.0125, .0250, '#e8b080'), (.0145, .0215, '#f4dcc0'), (.0100, .0100, '#f0d0ac')], '#f4dcc0', 14, m=m, R=R, welle=lambda w, z: 1 + .10 * abs(math.sin(w * 3.5)))
    for i in range(11):
        x = -.017 + i * .0034
        l = math.sqrt(max(0, .0200 ** 2 - x * x))
        b.rohr([m + R @ Vector((x, -l, .0125)), m + R @ Vector((x + .001, 0, .0142 + .0010 * (i % 2))), m + R @ Vector((x, l, .0125))], [.0008, .0021, .0008], ('#fbe8d0', '#e8c4a0', '#f4d8b8')[i % 3], 4)
    # Pflaster mit Wundkissen und Löchern
    R = AUFRECHT @ dreh_um('Z', 24)
    m = sp(-.012, .138, .0480)
    b.aus(STOFF).scheibe([(-.022, -.0045), (-.019, -.0070), (.019, -.0070), (.022, -.0045), (.022, .0045), (.019, .0070), (-.019, .0070), (-.022, .0045)], .0022, '#e0b088', m, R, .0006)
    b.scheibe(eckig(.0070, .0055, .0012), .0010, '#f4ecdc', m + R @ Z * .0022, R, .0003)
    b.aus(NASS).aufdruck(kreis(.0032, 7, 0, .0026), m + R @ Z * .0032, R, '#c03028', .0004)
    for s in (1, -1):
        for i in range(6):
            b.aus(STOFF).aufdruck([(s * (.0105 + (i // 2) * .0036) + a, (.0025 if i % 2 else -.0025) + c) for a, c in kreis(.0008, 5)], m + R @ Z * .0022, R, '#8a5a3a', .0003)
    # Barbecuesoße läuft, Petersilie
    for x, h, l in ((-.026, .176, .036), (.010, .186, .026)):
        b.aus(NASS).rohr([sp(x, h, .036), sp(x * 1.1, h - l * .5, .0455), sp(x * 1.12, h - l, .0470)], [.0055, .0036, .0052], '#7a2410', 7)
    for i in range(12):
        w, h = i * 2.4 + 1, b.z.uniform(.12, .185)
        d = Vector((math.sin(w), -math.cos(w) * .94, 0))
        b.aus(STANDARD).kasten(d * (r(h) + .0040) + Z * h, (.0050, .0012, .0034), '#4a9a3a', rot=dreh_um('Z', w * 57) @ dreh_um('Y', i * 40))


def trittburger(b):
    """Burger mit Sohlenabdruck: aufgeplatztes Brot, Fladen, Käse mit Zipfeln, Salat, Gurken, gequetschte Soße"""
    # Gebaut im Liegen (z nach oben), danach aufgestellt wie im Spiel
    b.aus(PUTZ).dreh([(0, .044), (.0015, .051), (.005, .0580), (.0085, .0600), (.0100, .0580)], '#c88a44', 18, welle=lambda w, z: 1 + .05 * math.sin(w * 3 + .6) + .03 * math.sin(w * 7))
    b.aus(LEDER).dreh([(.0095, .0600), (.0110, .0645), (.0170, .0655), (.0210, .0630), (.0225, .0560)], '#5a3018', 20, welle=lambda w, z: 1 + .035 * math.sin(w * 9) + .02 * math.sin(w * 4 + z * 400))
    for i in range(18):
        w = i * 2.4
        b.klumpen((math.cos(w) * .0640, math.sin(w) * .0640, .0125 + .0060 * (i % 3) / 2), .0042, ('#7a4424', '#40200e')[i % 2], 5, 3, .25)
    # Käse, vier Zipfel hängen herunter
    ecken = []
    for i in range(16):
        w = TAU_ * i / 16
        zipfel = max(abs(math.cos(w)), abs(math.sin(w)))
        g = .060 / zipfel * (.93 if i % 4 == 2 else 1)
        ecken.append((w, min(g, .080), .0235 - max(0, g - .063) * .75))
    b.aus(LACK).ringe([[Vector((math.cos(w) * g * f - .003, math.sin(w) * g * f, h + d)) for w, g, h in ecken] for f, d in ((.5, .0005), (1, -.0015), (1.01, .0008), (.5, .0030))], '#ffc63a')
    # Salat: krauses Band in zwei Tönen
    for lage, (h, r0, c) in enumerate(((.0260, .0635, '#7ac048'), (.0285, .0600, '#96d85e'))):
        n = 34
        innen = [Vector((math.cos(TAU_ * i / n) * .045, math.sin(TAU_ * i / n) * .045, h)) for i in range(n)]
        aussen = [Vector((math.cos(TAU_ * i / n) * (r0 + .004 * math.sin(i * 1.9)), math.sin(TAU_ * i / n) * (r0 + .004 * math.sin(i * 1.9)), h + (.0035 if i % 2 else -.0035))) for i in range(n)]
        for i in range(n):
            k = (i + 1) % n
            q = [innen[i], innen[k], aussen[k], aussen[i]]
            f = c if i % 2 else ton(c, -.18)
            b.aus(STANDARD).blatt(q, Z, f).blatt([p - Z * .0004 for p in q], -Z, ton(f, -.15))
    for i in range(4):
        w = i * 1.7 + .5
        b.aus(LACK).scheibe(kreis(.0140, 10), .0026, '#a8c860', (math.cos(w) * .050, math.sin(w) * .050, .0262), dreh_um('X', 6), .0006, '#4a7a24')
    # Deckelbrot, platt und gerissen
    b.aus(PUTZ).dreh([(.0290, .0540), (.0310, .0590), (.0370, .0602), (.0420, .0570), (.0460, .0480), (.0480, .0360), (.0485, .0200), (.0478, .0100)], '#d89a4c', 20, welle=lambda w, z: 1 + .035 * math.sin(w * 4 + 2) + .025 * math.sin(w * 9))
    for w0, l in ((.6, .030), (2.3, .024), (4.4, .034)):
        d, t = Vector((math.cos(w0), math.sin(w0), 0)), Vector((-math.sin(w0), math.cos(w0), 0))
        b.blatt([d * .0575 + Z * .0420 - t * .0045, d * .0575 + Z * .0420 + t * .0045, d * (.0575 - l * .5) + Z * .0485 + t * .0028, d * (.0575 - l) + Z * .0495, d * (.0575 - l * .5) + Z * .0484 - t * .0020], d * .3 + Z, '#f4dca8')
    # Soße quillt zwischen den Lagen heraus und tropft
    b.aus(NASS)
    for i in range(13):
        w = i * .483
        r, c = .0600 + .004 * (i % 2), ('#d8302a', '#f2c028', '#d8302a', '#f8f0dc')[i % 4]
        b.klumpen((math.cos(w) * r, math.sin(w) * r, .0180 + .002 * (i % 3)), .0075 + .0030 * (i % 3) / 2, c, 8, 5, .15, (1.1, 1.1, .75))
        if i % 3 == 0:
            d = Vector((math.cos(w), math.sin(w), 0))
            b.rohr([d * r + Z * .018, d * (r + .009) + Z * .012, d * (r + .010) + Z * .002], [.0050, .0036, .0048], c, 6)
    # Sesam
    for i in range(24):
        w, r = i * 2.4, .052 * math.sqrt((i + .5) / 24)
        b.aus(PUTZ).klumpen((math.cos(w) * r, math.sin(w) * r, .0488 - max(0, r - .035) * .28), .0030, '#f4e8c0', 5, 3, .1, (1.4, .8, .5), dreh_um('Z', i * 50))
    b.lege(0, R=dreh_um('X', 90), m=sp(0, .066, -.026))
    # Abdruck der Turnschuhsohle: Ränder, Rillen, Stern in der Mitte
    b.aus(GUMMI)
    for i in range(8):
        h = .024 + i * .0115
        x = .026 - abs(i - 3.0) * .0028
        b.aufdruck([(-x, 0), (-x * .33, .0040), (x * .33, 0), (x, .0040), (x, .0085), (x * .33, .0045), (-x * .33, .0085), (-x, .0045)][:0] or [(-x, .000), (0, .0045), (x, .000), (x, .0045), (0, .0090), (-x, .0045)][:0] or [(-x, 0), (0, .0040), (0, .0085), (-x, .0045)], sp(.002, h, .0226), AUFRECHT @ dreh_um('Z', 8), '#3a2c26', .0010)
        b.aufdruck([(x, 0), (0, .0040), (0, .0085), (x, .0045)], sp(.002, h, .0226), AUFRECHT @ dreh_um('Z', 8), '#3a2c26', .0010)
    um = [(-.030, .022), (-.034, .055), (-.030, .092), (-.018, .112), (0, .118), (.018, .112), (.030, .092), (.034, .055), (.030, .022), (.014, .012), (-.014, .012)]
    b.rohr([sp(.002, .066, .0228) + AUFRECHT @ dreh_um('Z', 8) @ Vector((x, y - .066, 0)) for x, y in um], .0018, '#4a382e', 4, zu=True)


def fischbroetchen(b):
    """Matjes schaut oben heraus: Schuppen, Maul, trübe Augen, Zwiebelringe, Gurke, Remoulade, Kruste und grüner Pelz"""
    platt = lambda f: (1.0, f)
    P = [(.020, .009), (.035, .0170), (.055, .0250), (.085, .0280), (.115, .0285), (.140, .0260), (.160, .0200), (.172, .0140), (.180, .0090), (.186, .0060)]
    b.aus(LACK).dreh([(h, r, '#8aa0b0' if i % 2 else '#7a92a4') for i, (h, r) in enumerate(P)], '#8aa0b0', 12, platt=platt(.5))
    b.dreh([(.056, .010), (.075, .0170), (.110, .0185), (.150, .0120), (.166, .0050)], '#d0dce0', 10, m=(.012, 0, 0), platt=platt(.64))
    r = halbmesser(P)
    tief = lambda x, h: math.sqrt(max(.03, 1 - (x / r(h)) ** 2)) * r(h) * .5
    for s in (1, -1):
        for i in range(4):
            for j in range(4):
                x, h = -.020 + j * .0085 + .004 * (i % 2), .130 + i * .0095
                if abs(x) < r(h) * .75:
                    z = lambda a, d, hub: sp(x + a, h + d, s * (tief(x + a, h + d) + hub))
                    b.blatt([z(-.0040, .0030, .0003), z(.0040, .0030, .0003), z(.0030, -.0030, .0012), z(0, -.0052, .0018), z(-.0030, -.0030, .0012)], sp(0, 0, s), ('#a8bcc8', '#90a8b8', '#c0d0d8')[(i + j) % 3])
        a = sp(-.004, .172, s * .0066)
        b.kugel(a, .0072, '#f8f4e4', None, 9, 6, skal=(1, .75, 1))
        b.rohr([a + sp(math.cos(TAU_ * i / 9) * .0074, math.sin(TAU_ * i / 9) * .0074, s * .0008) for i in range(9)], .0011, '#c8a24a', 4, zu=True)
        b.kugel(a + sp(.0006, .0008, s * .0042), .0036, '#1a1a1e', None, 7, 4, skal=(1, .6, 1))
        b.kugel(a + sp(.0018, .0024, s * .0060), .0010, '#ffffff', None, 5, 3)
        b.rohr([sp(.010, .164, s * .0075), sp(.004, .157, s * .0100), sp(-.006, .156, s * .0100)], [.0006, .0015, .0006], '#5a7080', 4)
    # Maul
    b.rohr([sp(math.cos(TAU_ * i / 8) * .0056, .1870 + .0012 * (i % 2), math.sin(TAU_ * i / 8) * .0034) for i in range(8)], .0017, '#c8848a', 5, zu=True)
    b.aus(NASS).blatt([sp(math.cos(TAU_ * i / 8) * .0050, .1866, math.sin(TAU_ * i / 8) * .0030) for i in range(8)], Z, '#4a1a20')
    # Schwanz unten mit Strahlen
    b.aus(LACK)
    for s in (-1, 1):
        b.scheibe([(0, .022), (s * .006, .000), (s * .013, -.004), (s * .020, -.005), (s * .026, -.009), (s * .034, -.010), (s * .028, .000), (s * .020, .008), (s * .010, .018)], .004, '#6a8090', sp(0, 0, .000), AUFRECHT, .0008)
        for i in range(3):
            b.rohr([sp(s * .004, .014, .0044), sp(s * (.012 + i * .008), -.002 - i * .002, .0044)], [.0010, .0004], '#4a6070', 3)
    # Brötchenhälften mit Krume, Mohn und Mehl
    B = [(.024, .010), (.029, .020), (.038, .0295), (.055, .0340), (.084, .0362), (.108, .0350), (.129, .0315), (.140, .0230), (.146, .0140)]
    rb = halbmesser(B)
    for s in (1, -1):
        c = '#d8a050' if s > 0 else '#c08a40'
        b.aus(PUTZ).dreh(B, c, 14, m=sp(0, 0, s * .020), platt=platt(.55), welle=lambda w, z: 1 + .025 * math.sin(w * 4 + z * 130))
        for i in range(16):
            h, x = b.z.uniform(.042, .130), b.z.uniform(-.7, .7)
            x *= rb(h)
            z = .020 + math.sqrt(1 - (x / rb(h)) ** 2) * rb(h) * .55
            b.klumpen(sp(x, h, s * z), .0014 if i % 2 else .0030, ('#24242c', '#f0d8a0')[1 - i % 2], 5, 3, .2, (1, .6, 1))
        # Kruste platzt längs auf
        b.blatt([sp(x, h, s * (.0205 + math.sqrt(1 - (x / rb(h)) ** 2) * rb(h) * .55)) for x, h in ((-.003, .050), (.004, .058), (.006, .085), (.003, .112), (-.003, .104), (-.005, .078))], sp(0, 0, s), '#f4e0b0')
    # Zwiebelringe, Gurkenscheiben, Remoulade
    for i in range(5):
        x = -.030 + i * .015
        R = AUFRECHT @ dreh_um('X', -35 + i * 16)
        m = sp(x, .143 + .005 * (i % 2), .012)
        if i % 2 == 0:
            for g, c in ((.0095, '#f4eef8'), (.0066, '#e2c8e8')):
                b.aus(LACK).rohr([m + R @ Vector((math.cos(TAU_ * j / 10) * g, math.sin(TAU_ * j / 10) * g, .001 * (j % 2))) for j in range(10)], .0014, c, 5, zu=True)
        else:
            b.aus(LACK).scheibe(kreis(.0095, 10), .0026, '#a8d060', m, R, .0006, '#4a8228')
            for j in range(5):
                w = TAU_ * j / 5
                b.aufdruck([(math.cos(w) * .0050 + p, math.sin(w) * .0050 + q) for p, q in kreis(.0010, 5, w, .0016)], m + R @ Z * .0026, R, '#e8f0b8', .0003)
    for i in range(6):
        w = i * 1.05
        b.aus(NASS).klumpen(sp(math.cos(w) * .030, .138 - .004 * (i % 2), math.sin(w) * .016), .0070, '#fbf0c8', 7, 5, .15, (1.1, .9, .8))
    b.rohr([sp(.018, .136, .034), sp(.019, .122, .0410), sp(.0195, .104, .0425)], [.0040, .0034, .0052], '#fbf0c8', 7)
    # Grüner Pelz: Polster mit Härchen
    for x, y, g in ((-.018, .070, .0100), (.016, .100, .0090), (.022, .056, .0100), (-.024, .092, .0060)):
        z = .020 + math.sqrt(1 - (x / rb(y)) ** 2) * rb(y) * .55
        b.aus(STOFF).klumpen(sp(x, y, z), g, '#6a9a78', 8, 5, .15, (1.2, .45, 1))
        for i in range(9):
            w, d = i * 2.4, g * .9 * math.sqrt((i + .5) / 9)
            b.zacke(sp(x + math.cos(w) * d, y + math.sin(w) * d, z + g * .30), sp(math.cos(w) * .5, math.sin(w) * .5, 1), .0011, .0062, ('#9ac0a0', '#c8dccc')[i % 2], n=3)


def mettigel(b):
    """Igel aus Mett: Fleischwolfstränge, Salzstangen mit Salz, Zwiebelwürfel, Olivenaugen, Schnauze, Pfoten, Papptellerrand"""
    b.aus(PUTZ).zahnrad([(0, .0520, .0510), (.003, .0555, .0535, '#e8e2d4'), (.0075, .0585, .0550, '#f4efe4'), (.0060, .0500, .0495, '#e8e2d4')], 20, '#d8d2c4')
    b.aus(STANDARD)
    for i in range(9):
        w = i * .698
        R = dreh_um('Z', math.degrees(w)) @ dreh_um('Y', 12)
        m = Vector((math.cos(w) * .046, math.sin(w) * .046, .0085))
        for v in (1, -1):
            b.blatt([m + R @ Vector(p) for p in ((-.008, 0, 0), (0, v * .0110, .0030), (.010, v * .0060, .0010), (.0130, 0, .0036))], R @ Z, ('#6cb04a', '#8ac860')[v > 0])
    P = [(.008, .044), (.016, .0500), (.030, .0540), (.048, .0525), (.065, .0490), (.082, .0400), (.096, .0265), (.106, .0120), (.110, .0050)]
    b.aus(NASS).dreh(P, '#e0685c', 14, welle=lambda w, z: 1 + .035 * math.sin(w * 6 + z * 160))
    r = halbmesser(P)
    # Mett in kurzen Strängen
    for i in range(36):
        w, h = i * 2.4, .014 + .088 * ((i * 11) % 36) / 36
        d, t = Vector((math.sin(w), -math.cos(w), 0)), Vector((math.cos(w), math.sin(w), 0))
        a = b.z.uniform(-1, 1)
        e = (t * math.cos(a) + Z * math.sin(a)) * b.z.uniform(.0060, .0105)
        m = d * r(h) + Z * h
        b.rohr([m - e, m + d * .0026, m + e], [.0026, .0040, .0024], ('#f08a7c', '#c8483e', '#f4c4b8', '#e87468')[i % 4], 4)
    for i in range(14):
        w, h = i * 2.4 + .7, b.z.uniform(.02, .092)
        d = Vector((math.sin(w), -math.cos(w), 0))
        b.aus(LACK).kasten(d * (r(h) + .0020) + Z * h, (.0056, .0040, .0050), ('#fff8ec', '#f0e4f4')[i % 2], rot=dreh_um('Z', i * 40) @ dreh_um('X', i * 25))
    # Schnauze mit Nase, Nasenlöchern und Lächeln
    b.aus(NASS).rohr([sp(0, .040, .040), sp(0, .041, .054), sp(0, .042, .066), sp(0, .043, .074)], [.0245, .0210, .0130, .0070], ['#e87a6c', '#ee8a7c'], 11)
    b.aus(LACK).klumpen(sp(0, .0445, .0765), .0082, '#2a2420', 9, 6, .04, (1.15, .9, .9))
    b.blatt([sp(-.003, .048, .0838), sp(.001, .049, .0838), sp(-.001, .0465, .0842)], sp(0, 0, 1), '#c8c0b8')
    b.rohr([sp(-.013, .036, .0610), sp(-.007, .0315, .0645), sp(0, .0325, .0675), sp(.007, .0315, .0645), sp(.013, .036, .0610)], [.0008, .0014, .0014, .0014, .0008], '#8a2a24', 5)
    for s in (-1, 1):
        # Olive mit Paprika, Wimpern aus Schnittlauch
        a = sp(s * .020, .062, .0485)
        b.kugel(a, .0094, '#5a7a2a', None, 9, 6)
        b.kugel(a + sp(s * .001, .001, .0072), .0046, '#c8302a', None, 7, 4, skal=(1, .7, 1))
        b.kugel(a + sp(s * .001 + .0015, .0028, .0098), .0011, '#ffb0a0', None, 5, 3)
        for i in range(3):
            b.rohr([a + sp(s * (.003 + i * .003), .0080, .003), a + sp(s * (.006 + i * .005), .0165 - i * .002, .006)], [.0011, .0005], '#3f8a30', 4)
        # Ohr und Pfoten
        b.aus(NASS).klumpen(sp(s * .034, .078, .024), .0095, '#e87a6c', 7, 4, .08, (1, .55, 1.1))
        for z in (.034, -.030):
            b.klumpen(sp(s * .036, .010, z + .010), .0098, '#d85a4e', 7, 4, .08, (1, 1.2, .6))
            for i in range(3):
                b.aus(LACK).klumpen(sp(s * .036 + (i - 1) * .0055, .0095, z + .0215), .0030, '#fff8ec', 4, 3, .05)
            b.aus(NASS)
        b.aus(LACK)
    # Salzstangen mit Salzkörnern, eine ist abgebrochen
    for i in range(26):
        w = math.pi * .32 + (i % 9) * math.pi * 1.36 / 8 + (.08 if (i // 9) % 2 else 0)
        h = .042 + (i // 9) * .022
        d = Vector((math.sin(w), -math.cos(w), 0))
        q = (d + Z * (.75 + .10 * (i // 9))).normalized()
        a = d * .038 + Z * h
        l = .050 if i != 13 else .030
        b.aus(PUTZ).rohr([a, a + q * l * .96, a + q * l], [.0026, .0029, .0016], [('#9a5a24', '#8a4c1c')[i % 2], '#b87434'], 5)
        for j in range(2 + i % 2):
            u = q.orthogonal().normalized()
            u = Matrix.Rotation(j * 2.4 + i, 3, q) @ u
            b.aus(LACK).kasten(a + q * (l * (.45 + j * .19)) + u * .0029, (.0017, .0017, .0017), '#ffffff', rot=dreh_um('X', i * 30 + j * 50))


def kippentorte(b):
    """Tortenstück: Böden mit Poren, Cremeschichten mit Wulst, Sahnetupfer, Kirsche, Streusel, Kerbe vom Finger, Kippe mit Glut"""
    b.aus(PUTZ).zahnrad([(0, .0560, .0545), (.0015, .0600, .0580), (.0050, .0610, .0580), (.0045, .0520, .0510)], 28, '#f4efe4')
    ecke = [(-.040, .040), (.040, .040), (.006, -.062), (-.006, -.062)]

    def keil(z, h, c, g=0.0, seiten=5, rau=0.0):
        """Schicht des Stücks, um g übergequollen, die Wände in Felder geteilt"""
        um = []
        for i in range(4):
            a, e = Vector(ecke[i]), Vector(ecke[(i + 1) % 4])
            m = seiten if (e - a).length > .02 else 1
            nach = Vector(((e - a).y, -(e - a).x)).normalized() * -1
            um += [(a.lerp(e, j / m), nach) for j in range(m)]
        ring = lambda hh, gg: [Vector((p.x, p.y, hh)) + Vector((n.x, n.y, 0)) * (gg + (b.z.uniform(-rau, rau) if rau else 0)) for p, n in um]
        b.ringe([ring(z, 0), ring(z + h * .3, g), ring(z + h * .7, g), ring(z + h, 0)], [c, ton(c, .06), c, c])
    b.aus(STOFF)
    keil(.005, .028, '#6a3a20', .0004, 7, .0008)
    keil(.045, .028, '#6a3a20', .0004, 7, .0008)
    b.aus(LACK)
    keil(.033, .012, '#f8b8d0', .0026, 6, .0008)
    keil(.073, .012, '#f8b8d0', .0026, 6, .0008)
    keil(.085, .016, '#fff4e4', .0022, 6, .0004)
    # Krume: Löcher und Krümel an den Schnittflächen, Kirschstücke in der Creme
    for s in (1, -1):
        a, e = Vector((s * .040, .040, 0)), Vector((s * .006, -.062, 0))
        d = (e - a).normalized()
        n = Vector((d.y, -d.x, 0)) * (1 if s < 0 else -1)
        n = n if n.x * s > 0 else -n
        R = Matrix((d * (-s), Z, (d * (-s)).cross(Z))).transposed()
        R = R if (R @ Z).dot(n) > 0 else Matrix((d * s, Z, (d * s).cross(Z))).transposed()
        for i in range(26):
            p = a.lerp(e, b.z.uniform(.05, .95)) + Z * ((.008 if i % 2 else .048) + b.z.uniform(.002, .021))
            if i % 3:
                b.aus(STOFF).aufdruck(kreis(b.z.uniform(.0011, .0026), 5, i, .0014), p + n * .0010, R, ('#4a2410', '#8a5230')[i % 2], .0005)
            else:
                b.klumpen(p + n * .001, .0018, '#8a5230', 5, 3, .3)
        for i in range(5):
            b.aus(NASS).klumpen(a.lerp(e, .12 + i * .18) + Z * (.039 if i % 2 else .079) + n * .0022, .0038, '#c81e34', 6, 4, .15)
        # Creme läuft
        for t, l in ((.22, .016), (.62, .022)):
            q = a.lerp(e, t) + n * .0024
            b.aus(LACK).rohr([q + Z * .097, q + Z * (.094 - l * .6) + n * .0015, q + Z * (.094 - l) + n * .0015], [.0040, .0030, .0040], '#fff4e4', 6)
    # Sahnetupfer, gedreht
    for x, y in ((-.026, .026), (.026, .026), (0, .030)):
        b.aus(LACK).dreh([(0, .0135), (.003, .0155), (.006, .0135), (.008, .0142), (.012, .0112), (.014, .0116), (.018, .0070), (.024, .0012)], '#fff4e4', 14, m=(x, y, .100), welle=lambda w, z: 1 + (.10 if math.sin(w * 7 + z * 300) > 0 else -.06))
    b.kugel(sp(0, .114, .010), .0120, '#c81e34', None, 11, 8)
    b.rohr([sp(0, .124, .010), sp(.003, .134, .009), sp(.012, .142, .006)], [.0012, .0009, .0014], '#4a7a2a', 5)
    b.blatt([sp(-.005, .120, .0185), sp(-.002, .122, .0185), sp(-.003, .117, .0200)], sp(-.3, .3, 1), '#ffb8c0')
    # Fingerabdruck in der Glasur
    b.aus(LACK).blatt([sp(.014 + x, .1016, .026 + y) for x, y in kreis(.0062, 8, .4, .0085)], Z, '#e8d4bc')
    b.rohr([sp(.014 + math.cos(TAU_ * i / 8) * .0068, .1018, .026 + math.sin(TAU_ * i / 8) * .0090) for i in range(8)], .0014, '#fffaf0', 5, zu=True)
    # Kippe schief, zerdrückt, mit Papierfalten, Glut und Asche
    d = sp(math.sin(.24), math.cos(.24), 0)
    p = sp(-.012, .100, -.006)
    R = richte(d)
    b.aus(PUTZ).dreh([(0, .0052), (.0155, .0053), (.0160, .0055, '#e8c26a'), (.0172, .0055, '#e8c26a'), (.0174, .0050, '#f4f0e8'), (.0240, .0052, '#f4f0e8'), (.0275, .0047, '#e6e0d4'), (.0340, .0052, '#f4f0e8'), (.0385, .0049, '#8a6a50'), (.0402, .0051, '#4a3a34')], '#d8903c', 10, m=p, R=R)
    b.aus(STANDARD).dreh([(.0400, .0053), (.0420, .0055), (.0440, .0050)], '#ff6a20', 10, m=p, R=R)
    b.aus(PUTZ).dreh([(.0438, .0050), (.0455, .0054), (.0475, .0046), (.0500, .0048), (.0525, .0036), (.0540, .0026)], '#8a8684', 9, m=p, R=R, welle=lambda w, z: 1 + .12 * math.sin(w * 3 + z * 900))
    for i in range(9):
        b.klumpen(sp(b.z.uniform(-.022, .012), .1018, b.z.uniform(-.014, .010)), .0016, ('#b8b2ac', '#6a6460')[i % 2], 5, 3, .3)
    for i in range(22):
        b.aus(LACK).klotz(sp(b.z.uniform(-.024, .024), .1020, b.z.uniform(-.030, .034)) * 1.0, (.0078, .0020, .0020), ('#e83a5a', '#3aa0e8', '#f2c028', '#5ac84a')[i % 4], 0, dreh_um('Z', i * 63))


ARTEN = {'sockengurke': sockengurke, 'keule': keule, 'trittburger': trittburger, 'fischbroetchen': fischbroetchen, 'mettigel': mettigel, 'kippentorte': kippentorte}
