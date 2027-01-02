"""Erzeugt alle Requisiten in einer Datei. Aufruf: blender -b --python-exit-code 1 -P requisiten.py -- ZIELDATEI

Flaschen, Gläser, Essen und Rauchwaren kommen aus sachen.py, in der gröberen Stufe für die Welt. Was die Hand vor der Kamera hält, baut handsachen.py.
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import sachen
from sachen import *

ZIEL = sys.argv[sys.argv.index('--') + 1]
VORN = Matrix((X, Z, -Y)).transposed()  # x rechts, y nach oben, z nach vorn
LIEGT = Matrix((Y, -Z, -X)).transposed()  # aufrecht Gebautes liegt mit der Vorderseite nach oben, oben zeigt nach -x

# Außenmaße in Blenderachsen (x, y, z tief und hoch). Kollision, Griff und Aufstellung im Spiel rechnen damit.
MASSE = {
    'aschenbecher': ((-0.0758, -0.0758, 0), (0.0758, 0.0758, 0.0428)),
    'becher': ((-0.0454, -0.0454, 0), (0.0454, 0.0454, 0.12)),
    'bierkasten': ((-0.2, -0.15, 0), (0.2, 0.15, 0.3)),
    'bong': ((-0.078, -0.082, 0), (0.126, 0.082, 0.36)),
    'box_hoch': ((-0.31, -0.318, 0), (0.31, 0.275, 2.3)),
    'box_kurz': ((-0.31, -0.318, 0), (0.31, 0.275, 1.2)),
    'bratwurst': ((-0.09, -0.0175, 0.0025), (0.09, 0.0175, 0.0395)),
    'discokugel': ((-0.5726, -0.5725, -0.5635), (0.5684, 0.5725, 0.5635)),
    'djpult': ((-1.75, -0.52, 0), (1.75, 0.48, 1.285)),
    'doener': ((-0.075, -0.035, 0), (0.075, 0.035, 0.128)),
    'dose': ((-0.0325, -0.0325, 0), (0.0325, 0.0325, 0.126)),
    'einmachglas': ((-0.0457, -0.048, 0), (0.0457, 0.048, 0.15)),
    'fass': ((-0.1999, -0.205, 0), (0.1999, 0.205, 0.6)),
    'flasche_alkoholfrei': ((-0.0407, -0.0428, 0), (0.0407, 0.0428, 0.3)),
    'flasche_braun': ((-0.0407, -0.0428, 0), (0.0407, 0.0428, 0.3)),
    'flasche_gruen': ((-0.0407, -0.0428, 0), (0.0407, 0.0428, 0.3)),
    'flasche_radler': ((-0.0407, -0.0428, 0), (0.0407, 0.0428, 0.3)),
    'gin': ((-0.0446, -0.0469, 0), (0.0446, 0.0469, 0.27)),
    'handy': ((-0.04, -0.007, 0), (0.04, 0.005, 0.16)),
    'hugo': ((-0.0342, -0.036, 0), (0.0342, 0.036, 0.155)),
    'joint': ((-0.0069, -0.008, 0), (0.0069, 0.008, 0.092)),
    'kabeltrommel': ((-0.1739, -0.1739, 0), (0.1739, 0.1739, 0.22)),
    'ketchup': ((-0.0366, -0.0385, 0), (0.0366, 0.0385, 0.215)),
    'lampe': ((-0.1902, -0.2, 0), (0.1902, 0.2, 0.52)),
    'lauch': ((-0.08, -0.0761, 0), (0.0647, 0.0761, 1.4)),
    'messer': ((-0.0132, -0.0245, 0), (0.0132, 0.0215, 0.305)),
    'mikrofonstaender': ((-0.1386, -0.1386, 0), (0.1386, 0.1386, 1.6)),
    'pille': ((-0.0133, -0.0133, 0.0003), (0.0133, 0.0133, 0.0157)),
    'pillen': ((-0.1386, -0.0917, 0.0005), (0.1085, 0.0909, 0.0115)),
    'pilz': ((-0.0296, -0.0296, 0), (0.0296, 0.0296, 0.08)),
    'pilze': ((-0.0388, -0.0752, 0), (0.081, 0.051, 0.098)),
    'pizza': ((-0.11, -0.1126, 0), (0.055, 0.1126, 0.029)),
    'pommes': ((-0.0862, -0.0551, 0), (0.0862, 0.0547, 0.0555)),
    'pulver': ((-0.0676, -0.0676, 0), (0.2085, 0.0697, 0.035)),
    'schallplatte': ((-0.1471, -0.1471, 0), (0.1471, 0.1471, 0.006)),
    'schlagstock': ((-0.0222, -0.0222, 0), (0.0222, 0.0222, 0.55)),
    'schnaps': ((-0.0462, -0.0462, 0), (0.0462, 0.0462, 0.31)),
    'senf': ((-0.0366, -0.0385, 0), (0.0366, 0.0385, 0.215)),
    'shake': ((-0.0599, -0.0599, 0), (0.0599, 0.0599, 0.315)),
    'sofa': ((-1.17, -0.43, 0.05), (1.17, 0.55, 0.955)),
    'tisch': ((-0.95, -0.418, 0), (0.95, 0.418, 0.765)),
    'tuetchen': ((-0.025, -0.006, 0), (0.025, 0.006, 0.06)),
}

leeren()


def fertig(b, name, passe=True, **wie):
    """Auf die Außenmaße bringen und ablegen"""
    if passe:
        b.einpassen(*MASSE[name])
    b.objekt(name, **wie)
    print('NETZ', name, b.zahl())


def schraube(b, m, d, r, col='#c8ccd4'):
    m, R = Vector(m), richte(d)
    b.aus(METALL).dreh([(-.001, r), (r * .4, r * .8)], col, 6, m=m, R=R)
    b.aufdruck([(-r * .6, -r * .14), (r * .6, -r * .14), (r * .6, r * .14), (-r * .6, r * .14)], m + R @ Z * r * .4, R @ dreh_um('Z', m.x * 900), '#3a3c44', .0003)


# ---------- Flaschen und Gläser ----------
BIERGLAS = {'flasche_gruen': ('#1f6b2c', '#2c5a1c'), 'flasche_braun': ('#6b3510', '#4a240c'), 'flasche_radler': ('#8a6a1c', '#c9a63a'), 'flasche_alkoholfrei': ('#2a4f8a', '#3a6a9a')}
for name, (glas, fluss) in BIERGLAS.items():
    b = Kram(1)
    bierflasche(b, name, glas, .30, .042, False, fluss)
    fertig(b, name)
b = Kram(2)
schnaps(b, '#e0c89a', .31, .046, .046, False, '#c46a12')
fertig(b, 'schnaps')
b = Kram(3)
gin(b, '#3a8a9c', .27, .046, False, '#bfe6ea')
fertig(b, 'gin')
b = Kram(4)
einmachglas(b, '#cfe0c0', .15, .048, False, '#8a9a3a')
fertig(b, 'einmachglas')

# Abgeschlagen: ohne Boden mit gezackter Kante, Zacken ist nur noch der Hals. Beide sieht man in der Faust ganz nah
hals = lambda h, r: [(0, r), (h * .56, r), (h * .60, r * .95), (h * .65, r * .72), (h * .70, r * .44), (h * .76, r * .39), (h * .925, r * .36), (h * .93, r * .45), (h * .955, r * .47), (h * .96, r * .40), (h * .975, r * .43), (h, r * .42)]
for i, (name, (glas, _)) in enumerate(list(BIERGLAS.items()) + [('schnaps', ('#e0c89a', 0)), ('gin', ('#3a8a9c', 0)), ('einmachglas', ('#cfe0c0', 0))]):
    h, r = {'schnaps': (.31, .050), 'gin': (.27, .046), 'einmachglas': (.15, .048)}.get(name, (.30, .042))
    papier, zeichen = sachen.BIER[name][1:3] if name in sachen.BIER else {'schnaps': ('#f0e4c8', '#a8321c'), 'gin': ('#eef4f0', '#1c4a5a'), 'einmachglas': ('#f4efe0', '#4a7a2a')}[name]
    b = Kram(20 + i)
    flasche_ohne_boden(b, name, glas, hals(h, r), h, r, papier, zeichen, 3 + i, t0=.20 * h, t1=.56 * h)
    fertig(b, name + '_ohne_boden', False)
    b = Kram(40 + i)
    flasche_zacken(b, name, glas, hals(h, r), h, r, zeichen, 5 + i)
    fertig(b, name + '_zacken', False)

b = Kram(5)
becher(b, .120, .047, False, True)
fertig(b, 'becher')
b = Kram(6)
dose(b, .126, .0325, True, '#2456a8', 0)
fertig(b, 'dose')
b = Kram(7)
bong(b, .360, .078, False, '#36c9a0')
b.lege(0, R=dreh_um('Z', 90))
fertig(b, 'bong')
b = Kram(8)
hugo(b, .155, .036, False, '#e8d87a')
fertig(b, 'hugo')

b = Kram(9)
b.aus(LACK).dreh([(0, .044), (.004, .046), (.012, .0465), (.018, .044), (.10, .050), (.21, .0575), (.222, .0585), (.225, .0605), (.236, .0610), (.240, .0580)], '#8a5a3a', 16, welle=lambda w, z: 1 + (.018 if math.sin(w * 8) > 0 and .02 < z < .22 else 0))
b.dreh([(.2300, .0600), (.2330, .0620), (.2460, .0610), (.2480, .0560)], '#f2d24a', 16)
rr = halbmesser([(0, .045), (.10, .050), (.225, .0585)])
for m in (-90, 90):
    b.wickel(kreis(.026, 10, 0, .030), lambda z: rr(z) * 1.02, 16, '#f2d24a', m, .0005, .125)
    b.wickel([(-.014, .118), (.014, .118), (.011, .104), (-.011, .104)], lambda z: rr(z) * 1.02, 16, '#6a3a20', m, .0010)
    for x in (-.009, .009):
        b.wickel([(x + p, .136 + q) for p, q in kreis(.0036, 6)], lambda z: rr(z) * 1.02, 16, '#6a3a20', m, .0010)
for i in range(4):
    b.aus(NASS).rohr([(math.cos(i * 1.6) * .0615, math.sin(i * 1.6) * .0615, .240), (math.cos(i * 1.6) * .0600, math.sin(i * 1.6) * .0600, .205 - .012 * (i % 2))], [.0055, .0042], '#6a3a20', 6)
sahne(b, (0, 0, .245), 1.25, False)
b.aus(LACK).rohr([(.012, .004, .24), (.016, .006, .300), (.038, .010, .316)], .0048, ['#ff5fa0', '#fff4f8'], 8)
fertig(b, 'shake')

# ---------- Rauchwaren und Pulver ----------
b = Kram(10)
joint(b, .088)
b.aus(PUTZ).dreh([(.0860, .0074), (.0880, .0068)], '#6a6460', 7, oben=False, unten=False)
b.dreh([(.0870, .0066), (.0905, .0050), (.0920, .0018)], '#ff6a1c', 7, 'Leuchten')
fertig(b, 'joint')

b = Kram(11)
n = 18
b.aus(LACK).dreh([(0, .066), (.002, .072), (.006, .0745), (.028, .0785), (.0345, .0790), (.0365, .0770), (.0350, .0680), (.0150, .0610), (.0120, .0540)], '#1d1b22', n)
# Drei Mulden im Rand, Schrift ringsum
for i in range(3):
    w = TAU_ * i / 3 + .3
    d = Vector((math.cos(w), math.sin(w), 0))
    b.aus(LACK).ringe([[d * r + Z * .0372 + (d.cross(Z) * math.cos(TAU_ * j / 8) * g) + Z * (math.sin(TAU_ * j / 8) * g * .35) for j in range(8)] for r, g in ((.064, .0068), (.081, .0074))], '#3a3644')
for i in range(12):
    b.wickel([(-.006, .012), (.006, .012), (.005, .024 - .004 * (i % 3)), (-.005, .024 - .004 * (i % 2))], halbmesser([(.006, .0745), (.028, .0785)]), n, '#ff5fae', 30 * i, .0006)
b.aus(PUTZ).dreh([(.0125, .0520), (.0165, .0400), (.0200, .0180)], '#8a8480', 11, welle=lambda w, z: 1 + .12 * math.sin(w * 3))
for i in range(9):
    w = i * 2.4
    m, R = Vector((math.cos(w) * .026, math.sin(w) * .026, .0215 + i * .0010)), dreh_um('Z', math.degrees(w) + 40 * (i % 2)) @ dreh_um('Y', 78 + 5 * (i % 4))
    b.aus(PUTZ).dreh([(-.024, .0046), (-.007, .0046), (-.0068, .0043, '#e7dcc6'), (.004, .0044, '#e7dcc6'), (.010, .0036, '#d2c6b0')], ('#d9a35a', '#e7dcc6')[i % 3 == 0], 7, m=m, R=R)
    b.dreh([(.0098, .0040), (.0135, .0034), (.0150, .0014)], '#3a3432', 6, m=m, R=R)
for i in range(14):
    b.klumpen((math.cos(i * 2.4) * .045, math.sin(i * 2.4) * .045, .017), .0024, ('#b8b2ac', '#5a5450')[i % 2], 5, 3, .3)
b.aus(METALL).zahnrad([(0, .0135, .0120), (.005, .0125, .0118), (.0065, .0085, .0085)], 12, '#d8a83a', m=(-.034, .022, .020), R=dreh_um('X', 35))
fertig(b, 'aschenbecher')

b = Kram(12)
farben = ['#e2574c', '#4c9be2', '#f2c14e', '#6cc06a', '#d77fc4', '#f1ece2']
for i in range(46):
    w, d = b.z.uniform(0, TAU_), b.z.uniform(0, .13)
    m, c = (math.cos(w) * d, math.sin(w) * d * .7, .0060), farben[i % 6]
    b.aus(LACK)
    if i % 4 == 0:  # Kapsel aus zwei Hälften
        R = dreh_um('Z', i * 47) @ dreh_um('Y', 90)
        b.dreh([(-.0110, .0020), (-.0085, .0050), (0, .0052)], c, 7, m=m, R=R, oben=False)
        b.dreh([(-.0006, .0049), (.0085, .0047), (.0110, .0018)], farben[(i // 4 + 3) % 6], 7, m=m, R=R)
    else:  # Tablette mit Fase, Bruchrille oder Prägung
        um = kreis(.0098, 9) if i % 4 < 3 else [(-.0090, .003), (0, -.0098), (.0090, .003), (.0050, .0085), (0, .0050), (-.0050, .0085)]
        R = dreh_um('Z', i * 63)
        b.scheibe(um, .0066, c, (m[0], m[1], .0022), R, .0022 if i % 4 < 3 else 0)
        for g in ((0,) if i % 2 else (45, -45)):
            b.aufdruck([(-.0050, -.0008), (.0050, -.0008), (.0050, .0008), (-.0050, .0008)], (m[0], m[1], .0088), R @ dreh_um('Z', g), ton(c, -.35), .0002)
fertig(b, 'pillen')

b = Kram(13)
b.aus(PUTZ).dreh([(0, .068), (.003, .062), (.010, .050), (.017, .037), (.024, .024), (.031, .010), (.035, .002)], '#f7f6f2', 12, welle=lambda w, z: 1 + .07 * math.sin(w * 3 + z * 120) + .05 * math.sin(w * 7))
for i in range(4):
    m, R = Vector((.12 + i * .022, 0, 0)), dreh_um('Z', 17)
    for j in range(8):
        b.dreh([(0, .0062 - .0008 * (j % 2)), (.0035, .0042), (.0062 - .0010 * (j % 3) / 2, .0010)], '#f7f6f2', 6, m=m + R @ Vector((.0008 * (j % 2), -.056 + j * .0160, 0)), R=dreh_um('Z', 17 + (j * 37) % 25 - 12), platt=(1, 1.95))
for i in range(22):
    b.klumpen((b.z.uniform(-.066, .20), b.z.uniform(-.062, .064), .0012), .0018, '#f7f6f2', 4, 3, .3)
# Karte lehnt im Haufen
b.aus(LACK).scheibe(eckig(.0260, .0160, .003), .0014, '#3aa0c8', (.030, -.030, .017), dreh_um('Z', 40) @ dreh_um('X', 24), .0004)
b.aufdruck([(-.026, .004), (.026, .004), (.026, .010), (-.026, .010)], Vector((.030, -.030, .017)) + dreh_um('Z', 40) @ dreh_um('X', 24) @ Z * .0014, dreh_um('Z', 40) @ dreh_um('X', 24), '#1a2a4a')
fertig(b, 'pulver')

b = Kram(14)
for x, y, s in ((0, 0, 1), (.05, .02, .8), (.02, -.05, .65)):
    ab = len(b.v)
    pilz(b, .098 * s, .042 * s, s == 1, '#7a3d1e', '#e8d9bd')
    b.lege(ab, m=(x, y, 0), R=dreh_um('Z', x * 3000))
b.aus(PUTZ)
for i in range(9):
    b.klumpen((math.cos(i * 2.4) * .030 + .02, math.sin(i * 2.4) * .030 - .01, .003), .0040, ('#5a4030', '#4a7a34')[i % 2], 5, 3, .3)
fertig(b, 'pilze')
b = Kram(15)
pilz(b, .080, .032, True, '#7a3d1e', '#e8d9bd')
fertig(b, 'pilz')

b = Kram(16)
b.aus(LACK).dreh([(.0003, .0118), (.0025, .0140), (.0060, .0144), (.0095, .0144), (.0135, .0138), (.0157, .0115)], '#d77fc4', 14)
b.aufdruck(kreis(.0098, 12), (0, 0, .0157), Matrix.Identity(3), '#e896d4', .0002)
for x in (-.0036, .0036):
    b.aufdruck([(x + p, .0030 + q) for p, q in kreis(.0014, 6, 0, .0020)], (0, 0, .0157), Matrix.Identity(3), '#8a3a7a', .0004)
b.aufdruck([(-.0056, -.0018), (.0056, -.0018), (.0032, -.0058), (-.0032, -.0058)], (0, 0, .0157), Matrix.Identity(3), '#8a3a7a', .0004)
fertig(b, 'pille')

b = Kram(17)
beutel(b, Vector((0, 0, .028)), VORN, .025, True)
b.aus(PUTZ).dreh([(.003, .010), (.006, .018), (.018, .016), (.027, .007)], '#f7f6f2', 9, platt=(1, .30), welle=lambda w, z: 1 + .1 * math.sin(w * 3 + z * 300))
b.aus(LACK).aufdruck([(-.007, .001), (0, -.009), (.007, .001), (.004, .006), (0, .003), (-.004, .006)], (0, -.0052, .022), VORN, '#ff4fb4', .0006)
fertig(b, 'tuetchen')

# ---------- Essen ----------
b = Kram(18)
pizza(b, fein=False)
b.lege(0, R=LIEGT)
fertig(b, 'pizza')
b = Kram(19)
doener(b, fein=False)
fertig(b, 'doener')

b = Kram(20)
b.aus(LACK).rohr([(-.086, 0, .020), (-.082, 0, .020), (-.060, .001, .021), (0, -.001, .0205), (.060, .001, .021), (.082, 0, .020), (.086, 0, .020)], [.006, .0135, .0172, .0175, .0172, .0135, .006], ['#8a4a24', '#7a3e1c', '#94522a'], 12)
for i in range(7):  # eingeschnitten und gegrillt
    x = -.054 + i * .018
    R = dreh_um('Z', 28)
    b.aufdruck([(-.0022, -.010), (.0022, -.010), (.0014, .010), (-.0014, .010)], (x, 0, .0372), R, '#4a2210', .0005)
    b.aufdruck([(-.0009, -.008), (.0009, -.008), (.0005, .008), (-.0005, .008)], (x, 0, .0372), R, '#d88a5a', .0011)
b.aus(NASS).rohr([(-.066 + i * .012, .0075 * (1 if i % 2 else -1), .0390 - .0010 * (i % 2)) for i in range(12)], [.0016] + [.0030] * 10 + [.0014], '#e8b020', 6)
for x in (-.088, .088):
    b.aus(HAUT).rohr([(x * .97, 0, .020), (x * 1.02, .002, .021)], [.0032, .0014], '#c8875a', 5)
fertig(b, 'bratwurst')

b = Kram(21)
pommesschale(b, False)
for i in range(20):
    R = dreh_um('Z', i * 47) @ dreh_um('Y', 62 - 14 * (i % 4))
    fritte(b.aus(LACK), Vector((-.045 + (i % 7) * .015, (i % 3 - 1) * .016, .038 + .005 * (i % 3))), R, .062, .0095, ('#e8c04a', '#f2d060', '#dcae3a')[i % 3], False)
klecks(b, (.022, .004, .046), .021, .020, '#fdf4dc', fein=False)
klecks(b, (-.026, -.006, .045), .015, .017, '#c81e1e', fein=False)
fertig(b, 'pommes')

for name, haut, etikett, deckel, d2 in (('ketchup', '#c41f14', '#f2ead8', '#f4efe4', '#d8d2c4'), ('senf', '#e0ab20', '#7a2a18', '#b8301c', '#8a2010')):
    b = Kram(22)
    n = 14
    P = [(0, .029), (.003, .034), (.008, .0365), (.050, .0372), (.056, .0368), (.066, .0345), (.082, .0312), (.092, .0312), (.110, .0345), (.122, .0362), (.140, .0350), (.150, .0300), (.158, .0190)]
    b.aus(LACK).dreh(P, haut, n, welle=lambda w, z: 1 - (.035 if .078 < z < .096 and math.sin(w * 4) > 0 else 0))
    r = halbmesser(P)
    for i in range(3):  # Griffrillen
        b.dreh([(.0775 + i * .006, r(.0775 + i * .006) - .0002), (.0790 + i * .006, r(.079 + i * .006) + .0010), (.0805 + i * .006, r(.0805 + i * .006) - .0002)], ton(haut, -.15), n, oben=False, unten=False)
    b.aus(PUTZ).dreh([(.0145, .0372), (.0150, .0381), (.0480, .0384), (.0485, .0375)], etikett, n, oben=False, unten=False)
    kontrast = haut if name == 'ketchup' else '#ffd84a'
    for m in (-90, 90):
        w = lambda pts, c, hub=.0004: b.wickel(pts, .0384, n, c, m, hub)
        w([(-.019, .0165), (.019, .0165), (.019, .0195), (-.019, .0195)], kontrast)
        # Frucht oder Körner, dazu Buchstaben als Balken
        if name == 'ketchup':
            w([(x, .0385 + y) for x, y in kreis(.0066, 9)], '#d8261a', .0006)
            for g in (50, 90, 130):
                a = math.radians(g)
                w([(-.0012, .0440), (.0012, .0440), (math.cos(a) * .0052, .0440 + math.sin(a) * .0030)], '#3f8a30', .0010)
        else:
            for i in range(7):
                w([(-.009 + i * .003 + x, .0385 + .0022 * (-1) ** i + y) for x, y in kreis(.0017, 6)], '#ffd84a', .0008)
        for i in range(6):
            w([(-.0150 + i * .0052, .0225), (-.0112 + i * .0052, .0225), (-.0112 + i * .0052, .0300 - .0014 * (i % 2)), (-.0150 + i * .0052, .0300 - .0014 * ((i + 1) % 2))], kontrast, .0006)
    b.aus(LACK).zahnrad([(.1560, .0205, .0193), (.1700, .0198, .0186), (.1735, .0165, .0160)], 16, deckel)
    b.dreh([(.1725, .0130), (.1760, .0115), (.1830, .0085), (.1980, .0055), (.2060, .0045), (.2110, .0042), (.2150, .0030)], deckel, 10)
    b.dreh([(.2040, .0052), (.2060, .0060), (.2085, .0052)], d2, 10, oben=False, unten=False)
    # Rest an der Tülle, ein Tropfen läuft
    b.aus(NASS).klumpen((.002, -.003, .2110), .0032, haut, 6, 4, .1)
    b.rohr([(.004, -.004, .2080), (.0062, -.0068, .1960), (.0088, -.0100, .1850), (.0110, -.0125, .1770)], [.0014, .0020, .0018, .0034], haut, 6)
    b.rohr([(.017, -.031, .1480), (.018, -.0325, .130), (.018, -.0325, .1180)], [.0028, .0020, .0036], ton(haut, -.12), 6)
    fertig(b, name)

# ---------- Möbel und Technik ----------
b = Kram(23)
dielen = ('#5b3320', '#643a25', '#55301e')
for i in range(7):
    y, c = -.36 + i * .12, dielen[i % 3]
    b.aus(HOLZ).klotz((0, y, .74), (1.9, .114, .05), c, .006)
    for j in range(9):  # Maserung
        x, l = b.z.uniform(-.85, .75), b.z.uniform(.08, .26)
        yy = y + b.z.uniform(-.042, .042)
        b.blatt([(x, yy - .0012, .7655), (x + l * .5, yy - .0030 * b.z.random(), .7655), (x + l, yy + .0010, .7655), (x + l * .5, yy + .0028, .7655)], Z, ton(c, (-.30, .18)[j % 3 == 0]))
    if i % 2:
        x = b.z.uniform(-.7, .7)
        for r, t in ((.020, -.22), (.013, -.40), (.006, -.10)):
            b.aufdruck(kreis(r, 9, i, r * .6), (x, y, .7652), Matrix.Identity(3), ton(c, t), .0003 + (.020 - r) * .02)
    for x in (-.85, .85):
        schraube(b, (x, y - .025, .765), (0, 0, 1), .0065, '#8a8f98')
        schraube(b, (x, y + .025, .765), (0, 0, 1), .0065, '#8a8f98')
for x in (-.85, .85):
    b.aus(HOLZ).klotz((x, 0, .700), (.075, .74, .030), '#40241a', .005)
    for y in (-.34, .34):
        b.klotz((x, y, .37), (.082, .082, .70), '#40241a', .010)
        b.aus(GUMMI).klotz((x, y, .012), (.088, .088, .024), '#1a1a1e', .005)
        b.aus(METALL)
        for z in (.60, .66):
            schraube(b, (x, y + math.copysign(.041, y), z), (0, y, 0), .010, '#8a8f98')
        b.aus(HOLZ).rohr([(x, y, .45), (x - math.copysign(.24, x), y, .69)], .020, '#4a2a1e', 6)
    b.aus(HOLZ).klotz((x, 0, .18), (.050, .62, .060), '#4a2a1e', .006)
b.klotz((0, 0, .18), (1.66, .050, .050), '#4a2a1e', .006)
for y in (-.40, .40):
    b.klotz((0, y * .985, .665), (1.74, .028, .10), '#40241a', .005)
# Eingeritztes Herz, Brandloch, Ränder von Gläsern, Kaugummi unter der Kante
o = lambda pts, x, y, c, hub=.0008: b.aufdruck([(x + p, y + q) for p, q in pts], (0, 0, .7655), Matrix.Identity(3), c, hub)
for v in (1, -1):
    b.aus(HOLZ).rohr([(.42 + v * x, -.20 + y, .7650) for x, y in ((0, -.035), (.022, -.012), (.034, .012), (.026, .030), (.010, .030), (0, .016))], .0016, '#c89a6a', 4)
for i in range(4):
    x = .405 + i * .010
    b.rohr([(x, -.205, .7650), (x + .003 * (-1) ** i, -.190, .7650)], .0012, '#c89a6a', 4)
for x, y, r in ((-.35, .15, .040), (-.22, -.12, .036), (.62, .22, .042), (.10, .30, .030)):
    b.aus(NASS).rohr([(x + math.cos(TAU_ * i / 14) * r, y + math.sin(TAU_ * i / 14) * r, .7647) for i in range(14 if r > .035 else 11)], .0016, '#2e1810', 4, zu=r > .035)
for x, y in ((-.60, -.05), (.25, .05), (-.05, .22)):
    o(kreis(.012, 8, x), x, y, '#1a0e0a')
    o(kreis(.006, 7, y), x, y, '#6a5a50', .0012)
b.aus(NASS).klumpen((-.30, -.405, .712), .013, '#e88ab0', 7, 4, .2, (1.2, .8, .6))
b.aus(PUTZ).aufdruck([(-.055, -.030), (.052, -.034), (.056, .030), (-.050, .034)], (-.62, .24, .7655), dreh_um('Z', 14), '#ffd34d', .0006)
b.aufdruck([(-.012, .014), (.014, .016), (.004, -.002), (.016, -.004), (-.012, -.024), (-.004, -.006), (-.016, -.004)][:4], (-.62, .24, .7661), dreh_um('Z', 14), '#24242c', .0006)
b.aufdruck([(.014, -.002), (-.010, -.024), (-.004, -.002)], (-.62, .24, .7661), dreh_um('Z', 14), '#24242c', .0006)
fertig(b, 'tisch', weite=.10)


def box(name, h, saat):
    """Lautsprecher: Sicken und Staubkappen, Schrauben, Eckenschutz, Griffe, Hochtöner, Reflexrohre, Aufkleber und Leuchtringe"""
    b = Kram(saat)
    b.aus(PUTZ).klotz((0, 0, h / 2), (.604, .534, h - .010), '#1c1a26', .012)
    b.aus(LACK)
    for z in (.10, h - .045):
        b.klotz((0, -.268, z), (.56, .010, .024), '#2a2738', .003)
    for x in (-.292, .292):
        b.klotz((x, -.270, h / 2), (.016, .012, h - .14), '#2a2738', .003)
    n = int(h / .55)
    for i in range(n):
        z = .32 + i * .56
        m = Vector((0, -.264, z))
        b.aus(METALL).dreh([(0, .236), (.010, .236), (.013, .226), (.013, .212), (.004, .206)], '#3a3650', 22, m=m, R=VORN)
        b.dreh([(.0135, .234), (.0148, .230), (.0148, .222), (.0135, .218)], '#c23bff', 22, 'Leuchten', m + Vector((0, -.004, 0)), VORN, oben=False, unten=False)
        b.aus(GUMMI).dreh([(.006, .212), (.016, .204), (.022, .192), (.016, .180), (.008, .174)], '#0f0e16', 22, m=m, R=VORN, oben=False, unten=False)
        b.aus(PUTZ).dreh([(.009, .176), (.004, .150), (.0055, .147), (-.003, .118), (-.0015, .115), (-.010, .086), (-.013, .066)], ('#24222e'), 22, m=m + Vector((0, -.004, 0)), R=VORN, unten=False)
        b.aus(LACK).dreh([(-.012, .078), (.000, .072), (.012, .054), (.020, .030), (.023, .010)], '#4b4468', 16, m=m, R=VORN)
        b.aufdruck([(-.020, .012), (.004, .012), (.020, -.012), (-.004, -.012)], m + Vector((0, -.0232, 0)), VORN, '#c23bff', .0010)
        for j in range(8):
            w = TAU_ * (j + .5) / 8
            schraube(b, m + Vector((math.cos(w) * .2205, -.013, math.sin(w) * .2205)), (0, -1, 0), .0085, '#8a86a0')
        for x in (-1, 1):  # Reflexrohre in den Ecken zwischen den Tieftönern
            b.aus(GUMMI).dreh([(0, .032), (.006, .034), (.010, .030), (.004, .023), (-.004, .021)], '#0a0a10', 12, m=(x * .238, -.268, z - .245), R=VORN)
    # Eckenschutz, Griffmulden, Füße, Anschlussfeld
    for x in (-1, 1):
        for y in (-1, 1):
            for z in (.045, h - .045):
                b.aus(METALL).klotz((x * .285, y * .250, z), (.050, .050, .090), '#8a86a0', .010)
            for z in (.075, h - .075):
                schraube(b, (x * .302, y * .250, z if z < .1 else h - .020), (x, 0, 0), .006)
        for z in ([h * .62] if h < 2 else [h * .30, h * .72]):
            b.aus(GUMMI).klotz((x * .3035, .02, z), (.012, .20, .10), '#0f0e16', .004)
            b.rohr([(x * .300, -.065, z - .03), (x * .309, -.055, z + .012), (x * .309, .095, z + .012), (x * .300, .105, z - .03)], .0085, '#3a3650', 7)
            for y in (-.066, .106):
                schraube(b, (x * .3085, y, z + .036), (x, 0, 0), .006)
    b.aus(METALL).klotz((0, .268, .30), (.24, .012, .16), '#3a3650', .003)
    for i in range(4):
        b.dreh([(0, .020), (.004, .020), (.005, .012)], ('#c23bff', '#5a5670')[i % 2], 10, m=(-.075 + i * .05, .272, .30), R=richte((0, 1, 0)))
    # Aufkleber und Klebeband
    b.aus(PUTZ)
    b.aufdruck(kreis(.042, 12), (.215, -.2735, h - .115) if h < 2 else (.215, -.2735, h - .15), VORN @ dreh_um('Z', 12), '#ffd34d', .0008)
    b.aufdruck([(-.026, -.008), (.026, -.008), (.016, -.024), (-.016, -.024)], (.215, -.2735, h - .115) if h < 2 else (.215, -.2735, h - .15), VORN @ dreh_um('Z', 12), '#1c1a26', .0014)
    for x in (-.014, .014):
        b.aufdruck([(x + p, .012 + q) for p, q in kreis(.0065, 6)], (.215, -.2735, h - .115) if h < 2 else (.215, -.2735, h - .15), VORN @ dreh_um('Z', 12), '#1c1a26', .0014)
    b.aus(STOFF).aufdruck([(-.075, -.010), (.070, -.014), (.074, .010), (-.070, .013)], (-.19, -.2735, .062), VORN @ dreh_um('Z', -4), '#ff3fae', .0008)
    fertig(b, name, weite=.12)


box('box_hoch', 2.3, 24)
box('box_kurz', 1.2, 25)

b = Kram(26)
R, reihen = .55, 15
b.aus(METALL)
for i in range(1, reihen):
    tm = math.pi * i / reihen
    k = max(6, int(22 * math.sin(tm)))
    br, ho = TAU_ * R * math.sin(tm) / k * .88, math.pi * R / reihen * .88
    for j in range(k):
        a = TAU_ * (j + .5 * (i % 2)) / k
        d = Vector((math.sin(tm) * math.cos(a), math.sin(tm) * math.sin(a), math.cos(tm)))
        if (i * 31 + j * 17) % 53 == 0:
            continue  # da fehlt eine Scherbe
        q = d.to_track_quat('Z', 'Y').to_matrix() @ dreh_um('X', b.z.uniform(-2.5, 2.5)) @ dreh_um('Y', b.z.uniform(-2.5, 2.5))
        g = b.z.choice(('#dfe6f5', '#b8c4e0', '#9aa6cc', '#ffffff', '#c9a8e8', '#8fd8e0'))
        m = d * (R + .004)
        o_, u_ = [], []
        for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
            o_.append(m + q @ Vector((x * br * .42, y * ho * .42, .010)))
            u_.append(m + q @ Vector((x * br * .50, y * ho * .50, -.012)))
        b.ringe([u_, o_], [g], 'Spiegel', unten=False)
b.kugel((0, 0, 0), R * .985, '#4a4660', None, 14, 9)
# Kappe mit Öse und Schrauben am Pol
b.dreh([(.535, .100), (.552, .098), (.556, .060), (.560, .030)], '#8a90a4', 12)
b.rohr([(math.cos(TAU_ * i / 9) * .012, 0, .5515 + math.sin(TAU_ * i / 9) * .012) for i in range(9)], .0035, '#d8dce8', 5, zu=True)
for i in range(4):
    schraube(b, (math.cos(i * 1.571) * .078, math.sin(i * 1.571) * .078, .553), (0, 0, 1), .010)
fertig(b, 'discokugel', weite=.10)

b = Kram(27)
b.aus(LACK).klotz((0, 0, .555), (3.4, .9, 1.09), '#221a33', .018)
b.klotz((0, -.02, 1.130), (3.5, 1.0, .070), '#33264d', .010)
b.klotz((0, 0, .030), (3.42, .92, .060), '#15131c', .010)
for i in range(4):  # Felder mit Fase, dazwischen Leisten
    x = -1.24 + i * .827
    b.klotz((x, -.452, .56), (.80, .014, .94), '#2c2242', .006)
for i in range(12):
    x = -1.5 + i * .273
    c = ('#ff3fae', '#35e0d0')[i % 2]
    b.aus(METALL).klotz((x, -.461, .55), (.066, .012, .88), '#15131c', .003)
    b.klotz((x, -.468, .55), (.046, .012, .85), c, .004, mat='Leuchten')
    for z in (.10, 1.00):
        schraube(b, (x, -.467, z), (0, -1, 0), .007)
for i in range(24):  # Nieten an der Kante
    b.aus(METALL).dreh([(0, .009), (.004, .006)], '#8a86a0', 6, m=(-1.68 + i * .146, -.5195, 1.130), R=VORN)
tisch = 1.166
for x in (-.85, .85):
    b.aus(LACK).klotz((x, 0, 1.203), (.62, .56, .074), '#15131c', .008)
    for px in (-1, 1):
        for py in (-1, 1):
            b.aus(GUMMI).dreh([(0, .026), (.010, .026)], '#0a0a10', 10, m=(x + px * .27, py * .24, tisch - .002))
    m = Vector((x - .04, 0, 1.240))
    b.aus(METALL).zahnrad([(0, .224, .219), (.010, .224, .219), (.0115, .216, .214)], 40, '#9a96b0', m=m)
    b.aus(GUMMI).dreh([(.0110, .206), (.0140, .204)], '#14131a', 28, m=m)
    for r in (.190, .165, .140, .115):  # Rillen
        b.dreh([(.0140, r), (.0148, r - .003), (.0140, r - .006)], '#2b2838', 28, m=m, oben=False, unten=False)
    b.dreh([(.0142, .074), (.0156, .072)], '#ff9a3c', 16, 'Leuchten', m)
    b.aus(PUTZ).aufdruck([(-.050, .020), (.050, .020), (.040, .036), (-.040, .036)], m + Z * .0156, Matrix.Identity(3), '#24242c')
    b.aufdruck([(-.036, -.030), (.036, -.030), (.036, -.024), (-.036, -.024)], m + Z * .0156, Matrix.Identity(3), '#24242c')
    b.aus(METALL).dreh([(.0150, .006), (.0260, .005), (.0280, .002)], '#d8dce8', 8, m=m)
    # Tonarm mit Gegengewicht und Kopf
    a = Vector((x + .245, .200, 1.246))
    b.dreh([(0, .046), (.008, .046), (.010, .030), (.022, .026)], '#4a4660', 14, m=a)
    weg = [a + Vector((.012, .060, .024)), a + Vector((0, 0, .026)), a + Vector((-.020, -.140, .024)), a + Vector((-.060, -.250, .020)), a + Vector((-.095, -.290, .018))]
    b.rohr(weg, .0052, '#d8dce8', 7)
    b.rohr([weg[0] + Vector((.002, .010, 0)), weg[0] - Vector((.003, .026, 0))], .0125, '#2a2738', 10)
    b.aus(LACK).klotz(weg[-1] + Vector((-.012, -.014, -.002)), (.022, .040, .010), '#ff3fae', .002, dreh_um('Z', -42))
    # Tempo-Schieber mit Skala, Start, Punkte am Teller
    b.aus(METALL).klotz((x + .275, -.110, 1.2405), (.030, .190, .003), '#0a0a10', .001)
    b.klotz((x + .275, -.085, 1.2465), (.034, .016, .012), '#d8dce8', .003)
    for i in range(9):
        b.aus(LACK).aufdruck([(-.006, -.001), (.006, -.001), (.006, .001), (-.006, .001)], (x + .250, -.19 + i * .02, 1.2402), Matrix.Identity(3), '#d8dce8')
    for i, c in enumerate(('#35e0d0', '#ff3fae')):
        b.klotz((x - .275 + i * .050, -.245, 1.2435), (.040, .036, .008), c, .002, mat='Leuchten')
# Mischpult: vier Kanäle mit Reglern, Schiebern und Pegel
b.aus(LACK).klotz((0, 0, 1.209), (.60, .56, .086), '#1d1a28', .008)
for i in range(4):
    x = -.21 + i * .115
    c = ('#35e0d0', '#ff3fae', '#ffd34d', '#9a6aff')[i]
    b.aus(LACK).aufdruck([(-.052, -.26), (.052, -.26), (.052, .26), (-.052, .26)], (x, 0, 1.2522), Matrix.Identity(3), '#262236', .0004)
    for j in range(4):
        b.aus(GUMMI).zahnrad([(0, .0165, .0145), (.012, .0150, .0130), (.0145, .0110, .0110)], 9, ('#3a3650', '#5a5670')[j % 2], m=(x, .215 - j * .062, 1.2525))
        b.aus(LACK).aufdruck([(-.0016, .002), (.0016, .002), (.0016, .011), (-.0016, .011)], (x, .215 - j * .062, 1.267), dreh_um('Z', 40 * (i * 2 + j) - 130), '#ffffff')
        b.klotz((x + .036, .205 - j * .062, 1.2545), (.012, .012, .005), c if (i + j) % 3 else '#5fe08a', .0012, mat='Leuchten')
    b.aus(METALL).klotz((x, -.140, 1.2530), (.008, .150, .002), '#0a0a10')
    b.klotz((x, -.180 + .026 * i, 1.2620), (.034, .020, .018), '#d8dce8', .003)
    b.aus(LACK).klotz((x, -.180 + .026 * i, 1.2715), (.032, .003, .002), c, 0)
    for j in range(6):
        b.klotz((x + .036, -.205 + j * .022, 1.2535), (.012, .014, .003), ('#5fe08a', '#5fe08a', '#5fe08a', '#ffd34d', '#ffd34d', '#ff3f4a')[j], 0, mat='Leuchten')
for i in range(6):
    b.klotz((.258, -.20 + i * .046, 1.2560), (.034, .032, .008), ('#ff3fae', '#35e0d0')[i % 2], .002, mat='Leuchten')
b.aus(METALL).dreh([(0, .030), (.010, .030), (.014, .024)], '#d8dce8', 14, m=(.250, .160, 1.2520))
# Kabel hinten, Aufkleber vorn
for x in (-.5, .5):
    b.aus(GUMMI).rohr([(x, .27, 1.205), (x * .9, .36, 1.19), (x * .7, .42, 1.178), (x * .4, .28, 1.205)], .008, '#0a0a10', 6)
b.aus(PUTZ).aufdruck([(-.10, -.05), (.09, -.055), (.10, .05), (-.09, .045)], (-.62, -.4595, .72), VORN @ dreh_um('Z', 9), '#ffd34d', .0008)
for i in range(4):
    b.aufdruck([(-.070 + i * .036, -.026), (-.044 + i * .036, -.026), (-.044 + i * .036, .026 - .010 * (i % 2)), (-.070 + i * .036, .026 - .010 * ((i + 1) % 2))], (-.62, -.4603, .72), VORN @ dreh_um('Z', 9), '#24242c', .0008)
fertig(b, 'djpult', weite=.12)

b = Kram(28)
stoffe = ('#4a3a44', '#54424e', '#4f3e49', '#5d4a56')
b.aus(STOFF).klotz((0, .06, .235), (2.06, .84, .31), stoffe[0], .035)
b.klotz((0, .42, .60), (2.08, .25, .70), stoffe[1], .055)
for x in (-.98, .98):
    for y in (-.30, .44):
        b.aus(HOLZ).dreh([(.05, .026), (.058, .036), (.095, .042), (.105, .034)], '#2a1a14', 9, m=(x, y, 0))
kante = lambda pts: b.aus(STOFF).rohr(pts, .009, '#3a2c36', 5, zu=True)
for v in (1, -1):
    # Armlehne mit Rolle, Keder und Nägeln
    b.aus(STOFF).klotz((v * 1.05, .03, .36), (.21, .90, .52), stoffe[2], .030)
    b.rohr([(v * 1.05, -.42, .615), (v * 1.05, -.415, .615), (v * 1.05, .10, .620), (v * 1.05, .47, .615), (v * 1.05, .475, .615)], [.080, .098, .094, .098, .080], ton(stoffe[2], .08), 12)
    for r in (.080, .048):
        b.rohr([(v * 1.05 + math.cos(TAU_ * i / 12) * r, -.421, .615 + math.sin(TAU_ * i / 12) * r) for i in range(12)], .0065, '#3a2c36', 5, zu=True)
    b.aus(METALL).kugel((v * 1.05, -.422, .615), .014, '#c8a24a', None, 8, 5)
    for i in range(8):
        for s in (-1, 1):
            b.dreh([(0, .009), (.005, .005)], '#c8a24a', 6, m=(v * 1.05 + s * .088, -.4195, .16 + i * .046), R=VORN)
    # Sitzkissen, durchgesessen: Mulde, Naht, Knöpfe
    ab = len(b.v)
    nx, ny = 8, 6
    feld = lambda i, j: Vector((v * .465 + (i / nx - .5) * .90, -.03 + (j / ny - .5) * .72, .520 + .020 * math.sin(math.pi * i / nx) * math.sin(math.pi * j / ny) - .055 * math.exp(-((i / nx - .5) ** 2 + (j / ny - .45) ** 2) * 14) + .004 * ((i + j) % 2)))
    b.aus(STOFF).klotz((v * .465, -.03, .440), (.92, .74, .14), stoffe[3], .022)
    g = [[feld(i, j) for j in range(ny + 1)] for i in range(nx + 1)]
    for i in range(nx):
        for j in range(ny):
            b.blatt([g[i][j], g[i + 1][j], g[i + 1][j + 1], g[i][j + 1]], Z, stoffe[3])
    rand = [g[i][0] for i in range(nx)] + [g[nx][j] for j in range(ny)] + [g[i][ny] for i in range(nx, 0, -1)] + [g[0][j] for j in range(ny, 0, -1)]
    for p, q in zip(rand, rand[1:] + rand[:1]):
        aus = Vector((p.x + q.x - v * .93, p.y + q.y + .06, .1))
        b.blatt([p, q, Vector((q.x, q.y, .500)), Vector((p.x, p.y, .500))], aus, stoffe[3])
    kante(rand[::2])
    # Rückenkissen
    b.aus(STOFF).klotz((v * .465, .262, .700), (.90, .13, .40), ton(stoffe[1], .10), .045, dreh_um('X', -9))
    for x in (-.24, 0, .24):
        for z in (.63, .78):
            m = Vector((v * .465 + x, .200 + (z - .70) * .16, z))
            b.dreh([(-.004, .034), (.004, .022), (.001, .012)], ton(stoffe[1], -.18), 8, m=m, R=VORN)
            b.aus(LACK).kugel(m + Vector((0, -.004, 0)), .012, '#3a2c36', None, 7, 4)
            b.aus(STOFF)
# Flecken, Brandloch, Riss mit Schaumstoff, Klebeband, Münze in der Ritze
f = lambda x, y, r, c: b.aus(STOFF).aufdruck(kreis(r, 9, x, r * .7), (x, y, .528), Matrix.Identity(3), c, .0012)
f(-.62, -.22, .070, '#3a2c34'), f(-.60, -.23, .040, '#32242c'), f(.70, -.26, .055, '#6a5a3a')
b.aus(PUTZ).blatt([(-.30, -.401, .470), (-.16, -.401, .480), (-.14, -.402, .455), (-.28, -.402, .440)], (0, -1, 0), '#d8b84a')
for i in range(5):
    b.klumpen((-.28 + i * .030, -.398, .458 + .006 * (i % 2)), .014, '#e8cc6a', 6, 4, .25)
b.aus(STOFF).aufdruck([(-.09, -.022), (.09, -.030), (.095, .018), (-.085, .026)], (.55, -.3995, .30 + .14), VORN @ dreh_um('Z', 6), '#8a8f98', .0010)
b.aus(METALL).dreh([(0, .014), (.004, .014)], '#e0c060', 10, m=(0, -.15, .530), R=dreh_um('Y', 62))
fertig(b, 'sofa', weite=.14)

b = Kram(29)
b.aus(HOLZ).dreh([(0, .092), (.004, .100), (.014, .100), (.018, .092), (.024, .086), (.030, .060), (.036, .034), (.044, .024), (.060, .020), (.075, .030), (.095, .040), (.115, .034), (.130, .022), (.140, .028), (.148, .022), (.200, .018), (.250, .020), (.262, .030), (.270, .020), (.300, .016)], '#6b4a2a', 14)
for i in range(3):
    b.aus(GUMMI).dreh([(0, .012), (.004, .012)], '#1a1a1e', 8, m=(math.cos(i * 2.094) * .080, math.sin(i * 2.094) * .080, 0))
n = 22
b.aus(STOFF).dreh([(.27, .197), (.35, .172), (.43, .143), (.52, .108)], '#ffb347', n, 'Leuchten', oben=False, unten=False, welle=lambda w, z: 1 + (.022 if math.sin(w * n / 2) > 0 else -.010))
b.dreh([(.266, .194), (.268, .200), (.280, .197), (.282, .190)], '#a8642a', n, oben=False, unten=False)
b.dreh([(.506, .112), (.508, .118), (.518, .114), (.520, .106)], '#a8642a', n, oben=False, unten=False)
for i in range(n):  # Fransen
    w = TAU_ * (i + .5) / n
    b.rohr([(math.cos(w) * .193, math.sin(w) * .193, .268), (math.cos(w) * .194, math.sin(w) * .194, .246 - .005 * (i % 2))], [.0045, .0018], '#d88a3a', 4)
b.aus(METALL).kugel((0, 0, .36), .036, '#fff0c0', None, 9, 6, 'Leuchten')
b.dreh([(.298, .018), (.330, .016)], '#c8a24a', 9)
for i in range(3):
    w = i * 2.094
    b.rohr([(0, 0, .318), (math.cos(w) * .120, math.sin(w) * .120, .470)], .0024, '#c8a24a', 4)
b.rohr([(.024, 0, .31), (.040, -.010, .262), (.041, -.010, .200)], .0016, '#c8a24a', 4)
b.kugel((.041, -.010, .194), .0075, '#c8a24a', None, 7, 5)
fertig(b, 'lampe')

b = Kram(30)
b.aus(METALL)
P = [(0, .180), (.006, .188), (.040, .190), (.052, .203), (.068, .205), (.082, .203), (.094, .191), (.180, .1935), (.268, .191), (.280, .203), (.298, .205), (.318, .205), (.334, .203), (.346, .191), (.430, .1935), (.515, .191), (.527, .203), (.543, .205), (.556, .203), (.566, .191), (.590, .180), (.594, .160), (.575, .148), (.572, .060)]
b.dreh(P, '#8c93a3', 20, welle=lambda w, z: 1 - .045 * max(0.0, 1 - abs((w - 1.2 + math.pi) % TAU_ - math.pi) / .40) * max(0.0, 1 - abs(z - .20) / .07) * (z < .27))
b.dreh([(.571, .042), (.580, .040), (.583, .030), (.592, .028), (.5945, .014), (.590, .010)], '#c8ccd8', 12)
for i in range(3):  # Griffe im Rand
    w = TAU_ * i / 3
    d, t = Vector((math.cos(w), math.sin(w), 0)), Vector((-math.sin(w), math.cos(w), 0))
    b.rohr([d * .154 - t * .055 + Z * .574, d * .162 - t * .045 + Z * .5925, d * .162 + t * .045 + Z * .5925, d * .154 + t * .055 + Z * .574], .0075, '#b4bac8', 7)
    schraube(b, d * .100 + Z * .572, (0, 0, 1), .012)
r = halbmesser(P)
b.aus(PUTZ)
for m in (-90, 90):
    b.wickel(kreis(.062, 14), lambda z: .1945, 20, '#2f7a4a', m, .0010, .430)
    b.wickel(kreis(.052, 14), lambda z: .1945, 20, '#f0e8d0', m, .0016, .430)
    b.wickel([(-.024, .404), (.018, .404), (.018, .448), (-.024, .448)], lambda z: .1945, 20, '#e8a02a', m, .0022)
    b.wickel([(.018, .412), (.032, .412), (.032, .438), (.018, .438)], lambda z: .1945, 20, '#2f7a4a', m, .0022)
    b.wickel([(-.030, .444), (.024, .444), (.020, .462), (-.024, .462)], lambda z: .1945, 20, '#ffffff', m, .0026)
for i in range(16):  # Kratzer und Rost
    b.aus(METALL).wickel([(-.012, 0), (-.010, .0016), (.018, .010), (.017, .006)], lambda z: .1945, 20, ('#c8ccd8', '#8a5a3a')[i % 3 == 0], i * 137, .0008, (.12, .20, .235, .37, .47)[i % 5])
for i in range(5):
    b.aus(NASS).wickel([(-.003, 0), (.003, 0), (.004, .045 + .010 * i), (-.004, .045 + .010 * i)], lambda z: .206 if z > .515 else .1945, 20, '#6a7082', i * 80 + 20, .0008, .45)
fertig(b, 'fass', weite=.08)

b = Kram(31)
rot = '#c42a22'
b.aus(LACK).klotz((0, 0, .018), (.392, .292, .036), '#b3201c', .006)
for x in (-1, 1):
    for y in (-1, 1):
        b.klotz((x * .187, y * .137, .13), (.026, .026, .24), '#b3201c', .005)
for v in (1, -1):
    b.klotz((0, v * .142, .085), (.36, .014, .11), rot, .003)
    b.klotz((0, v * .142, .238), (.40, .018, .040), rot, .004)
    b.klotz((v * .192, 0, .075), (.014, .26, .09), rot, .003)
    b.klotz((v * .192, 0, .238), (.018, .30, .040), rot, .004)
    b.rohr([(v * .192, -.062, .222), (v * .192, -.050, .175), (v * .192, .050, .175), (v * .192, .062, .222)], .008, rot, 6)
    for x in (-.12, 0, .12):  # Rippen
        b.klotz((x, v * .147, .16), (.016, .006, .15), '#d8463c', .002)
    b.aus(PUTZ).aufdruck(eckig(.050, .030, .008), (0, v * .1495, .092), VORN if v < 0 else Matrix((-X, Z, Y)).transposed(), '#f0e4c8', .0006)
    b.aufdruck([(-.030, -.010), (.030, -.010), (.036, .006), (-.036, .006)], (0, v * .1501, .092), VORN if v < 0 else Matrix((-X, Z, Y)).transposed(), rot, .0006)
    b.aus(LACK)
for i in range(20):
    x, y, c = -.145 + (i % 5) * .0725, -.100 + (i // 5) * .067, '#1f6b2c' if i % 3 else '#6b3510'
    b.aus(GLAS).dreh([(.036, .026), (.170, .0265), (.196, .0230), (.222, .0130), (.278, .0112)], c, 7, m=(x, y, 0), unten=False, oben=False)
    b.aus(PUTZ).dreh([(.232, .0134), (.258, .0125)], '#e9dfc4', 7, m=(x, y, 0), oben=False, unten=False)
    if i in (7, 13):  # leer: man sieht den Rand der Öffnung
        b.aus(GLAS).dreh([(.276, .0130), (.290, .0130), (.290, .0070), (.270, .0070)], c, 7, m=(x, y, 0))
    else:
        b.aus(METALL).dreh([(.277, .0150), (.284, .0148), (.2895, .0105)], ('#d8b04a', '#c8ccd4', '#c4262c')[i % 3], 7, m=(x, y, 0), unten=False)
b.aus(LACK).klotz((0, 0, .299), (.002, .002, .002), rot)
fertig(b, 'bierkasten', weite=.05)

# ---------- Kleinkram und Schlagbares ----------


def messer():
    """Blondie: helles Holz mit drei Nieten, blanke Klinge mit Schliff. Schneide nach -Y, 0,30 lang"""
    b = Kram(32)
    hell, dunkel, stahl, glanz = '#dcb47c', '#b98a50', '#dfe6ee', '#ffffff'
    # Griff aus zwei Schalen, in der Mitte läuft der Erl als blanker Streifen durch
    lage = [(0, .0070, .0110, 0), (.003, .0105, .0150, 0), (.010, .0118, .0166, 0), (.022, .0121, .0154, .0008), (.036, .0120, .0154, .0006), (.055, .0115, .0168, -.001), (.070, .0113, .0156, 0), (.082, .0112, .0142, .001), (.096, .0116, .0154, .0004), (.104, .0118, .0158, 0), (.110, .0112, .0152, 0)]
    n = 14
    ringe = [[b._punkt((math.copysign(abs(math.cos(w)) ** .8, math.cos(w)) * rx, y + math.sin(w) * ry, z), None) for w in [TAU_ * (i + .5) / n for i in range(n)]] for z, rx, ry, y in lage]
    b.aus(HOLZ)
    for k, (u, o) in enumerate(zip(ringe, ringe[1:])):
        for i in range(n):
            erl = i in (3, 10)
            b._flaeche([u[i], u[(i + 1) % n], o[(i + 1) % n], o[i]], '#c4ccd6' if erl else (hell if k % 2 else '#d4a86c'), 'Spiegel' if erl else 'Farbe')
    b._flaeche(ringe[0][::-1], '#c89a5c', 'Farbe')
    for v in (1, -1):
        for i in range(9):
            y, z0, l = -.0085 + (i * 5 % 9) * .0021, .008 + (i * 4 % 9) * .009, .022 + .006 * (i % 3)
            b.plaettchen([(v * .0125, y, z0), (v * .0128, y + .0011, z0 + l / 2), (v * .0125, y + .0004, z0 + l), (v * .0128, y - .0008, z0 + l / 2)], (v, 0, 0), dunkel if i % 3 else '#a87a44')
        for z in (.022, .055, .088):
            b.dreh([(.0105, .0050), (.0126, .0048), (.0132, .0036), (.0128, .0018)], '#c9a04a', 9, 'Spiegel', (0, 0, z), richte((v, 0, 0)))
    # Kropf mit zwei Kehlen
    kropf = [(.1085, .0100, .0160, 0), (.1100, .0112, .0182, 0), (.1125, .0112, .0186, -.0004), (.1138, .0094, .0190, -.0006), (.1160, .0094, .0205, -.001), (.1185, .0060, .0216, -.0015), (.1215, .0028, .0225, -.002)]
    b.aus(METALL).ringe([[Vector((math.cos(w) * rx, y + math.sin(w) * ry, z)) for w in [TAU_ * (i + .5) / 12 for i in range(12)]] for z, rx, ry, y in kropf], ['#b8c0ca', '#dfe6ee', '#8a92a0', '#b8c0ca', '#dfe6ee', '#b8c0ca'], 'Spiegel')
    # Klinge: gerader Rücken, bauchige Schneide. Rücken gefast, Hohlschliff, helle Wate
    ruecken = lambda t: .0215 - .020 * max(0, (t - .55) / .45) ** 2
    schneide = lambda t: -.0245 + .0262 * max(0, (t - .35) / .65) ** 2.2
    m, reihen = 20, []
    for i in range(m):
        t = i / m
        z, d, o, u = .119 + .186 * t, .0016 * (1 - .5 * t), ruecken(t), schneide(t)
        h = o - u
        q = [(d * .6, o, z), (d, o - h * .06, z), (d, u + h * .42, z), (d * .62, u + h * .16, z), (0, u, z)]
        reihen.append([b._punkt(p, None) for p in q + [(-x, y, w) for x, y, w in q[3::-1]]])
    spitze = b._punkt((0, .0016, .305), None)
    farben = (glanz, stahl, '#cfd8e2', glanz, glanz, '#cfd8e2', stahl, glanz, '#aeb8c4')
    for r, q in zip(reihen, reihen[1:]):
        for j in range(9):
            k = (j + 1) % 9
            b._flaeche([r[j], q[j], q[k], r[k]], farben[j], 'Spiegel')
    for j in range(9):
        b._flaeche([reihen[-1][j], spitze, reihen[-1][(j + 1) % 9]], farben[j], 'Spiegel')
    b._flaeche(reihen[0], stahl, 'Spiegel')
    # Gravur: Blüte und Schriftzug, dazu feine Kratzer
    for v in (1, -1):
        g = lambda pts, c='#8a96a6': b.plaettchen([(v * .00172, y, z) for y, z in pts], (v, 0, 0), c, mat='Spiegel')
        for i in range(5):
            w = TAU_ * i / 5
            g([(.0060 + math.cos(w) * .0008, .142 + math.sin(w) * .0008), (.0060 + math.cos(w - .4) * .0036, .142 + math.sin(w - .4) * .0036), (.0060 + math.cos(w) * .0048, .142 + math.sin(w) * .0048), (.0060 + math.cos(w + .4) * .0036, .142 + math.sin(w + .4) * .0036)])
        for i in range(7):
            z = .152 + i * .0052
            g([(.0040, z), (.0040, z + .0012), (.0084 + .0012 * (i in (0, 1, 4)), z + .0012), (.0084 + .0012 * (i in (0, 1, 4)), z)])
            if i % 2 == 0:
                g([(.0056, z), (.0066, z), (.0066, z + .0038), (.0056, z + .0038)])
        for i in range(6):
            z = .135 + i * .020
            g([(-.004 + .002 * (i % 3), z), (-.0036 + .002 * (i % 3), z), (.001 + .001 * i, z + .013)], '#ffffff')
    fertig(b, 'messer', weite=.012)


messer()

b = Kram(33)
b.aus(METALL).dreh([(0, .142), (.003, .1485), (.009, .150), (.015, .1485), (.017, .136), (.019, .133), (.020, .100), (.0225, .097), (.024, .058), (.028, .030), (.040, .0170), (.050, .0140)], '#4a4d58', 20)
b.aus(GUMMI).dreh([(0, .146), (.002, .1512), (.007, .1512), (.009, .148)], '#1a1a20', 20, oben=False, unten=False)
b.aus(METALL).dreh([(.045, .0140), (.840, .0135)], '#5a5e6a', 9)
b.dreh([(.800, .0150), (.805, .0205), (.830, .0205), (.832, .0185), (.850, .0185), (.852, .0205), (.875, .0205), (.885, .0150)], '#2a2c34', 11)
b.rohr([(.018, 0, .840), (.040, 0, .840)], .0045, '#8a8f9c', 6)
b.aus(LACK).scheibe([(-.014, -.007), (.014, -.007), (.014, .007), (-.014, .007)], .008, '#2a2c34', (.036, 0, .840), dreh_um('Y', 90), .002)
b.aus(METALL).dreh([(.880, .0100), (1.400, .0100)], '#8a8f9c', 8)
b.aus(GUMMI).klotz((0, 0, 1.405), (.026, .022, .026), '#1a1a20', .005)
schraube(b, (.013, 0, 1.405), (1, 0, 0), .009)
b.dreh([(1.412, .018), (1.416, .0225), (1.440, .0245), (1.444, .0205)], '#1a1a20', 11)
b.aus(METALL).dreh([(1.420, .0165), (1.500, .0225), (1.516, .0250), (1.520, .0310), (1.527, .0325)], '#3a3c46', 12)
b.aus(LACK).klotz((0, -.0235, 1.475), (.009, .005, .020), '#c4262c', .0015)
b.aus(METALL).kugel((0, 0, 1.561), .0355, '#5a606c', None, 13, 8)
for i in range(9):
    d = Vector((math.cos(TAU_ * i / 9), math.sin(TAU_ * i / 9), 0))
    b.rohr([Vector((0, 0, 1.561)) + (d * math.sin(t) + Z * math.cos(t)) * .0372 for t in (.15, .7, 1.25, 1.8, 2.35)], .0016, '#b8bec8', 3)
b.dreh([(1.551, .0365), (1.553, .0395), (1.566, .0395), (1.568, .0365)], '#c8ccd4', 13, oben=False, unten=False)
b.aus(GUMMI).rohr([(0, .006, 1.43), (0, .036, 1.40)] + [(math.cos(i * 1.05) * .0175, math.sin(i * 1.05) * .0175, 1.36 - i * .055) for i in range(23)] + [(.05, .03, .045), (.10, .05, .022)], .0040, '#17171c', 5)
b.aus(STOFF).dreh([(.60, .0142), (.601, .0156), (.640, .0156), (.641, .0142)], '#ff3fae', 9, oben=False, unten=False)
fertig(b, 'mikrofonstaender', weite=.05)

b = Kram(34)
n = 26
b.aus(LACK).dreh([(0, .1440), (.0004, .1490), (.0016, .1500), (.0034, .1500), (.0042, .1485), (.0040, .1440)], '#1a1a20', n, oben=False)
stufen_ = [(.0040, .1440)]
for i in range(9):
    r = .1380 - i * .0092
    stufen_ += [(.0040, r + .0042, '#24242c'), (.0046, r + .0022, '#0e0e12' if i % 3 else '#33333e'), (.0040, r, '#24242c')]
b.dreh(stufen_ + [(.0040, .0540)], '#1a1a20', n, unten=False, oben=False)
b.aus(PUTZ).dreh([(.0040, .0545), (.0052, .0530), (.0054, .0510)], '#ff3fae', 20)
I = Matrix.Identity(3)
b.aufdruck(kreis(.0420, 16), (0, 0, .0054), I, '#ff6ac0', .0002)
for i in range(7):
    w = TAU_ * i / 7
    b.aufdruck([(math.cos(w - .16) * .020, math.sin(w - .16) * .020), (math.cos(w) * .040, math.sin(w) * .040), (math.cos(w + .16) * .020, math.sin(w + .16) * .020)], (0, 0, .0056), I, '#ffd34d', .0001)
b.aufdruck([(-.030, -.038), (.030, -.038), (.026, -.032), (-.026, -.032)], (0, 0, .0057), I, '#24242c', .0001)
b.aufdruck(kreis(.0150, 12), (0, 0, .0057), I, '#24242c', .0001)
b.aufdruck(kreis(.0042, 8), (0, 0, .0058), I, '#e8e8f0', .0002)
for i, w in enumerate((.6, 2.2, 3.9, 5.0)):  # Kratzer und Lichtstreif
    R = dreh_um('Z', math.degrees(w))
    b.aufdruck([(.062, -.0006), (.128, .003 + .002 * i), (.130, .0036 + .002 * i), (.062, .0004)], (0, 0, .0047), R, '#6a6a7a' if i < 2 else '#3a3a48', .0001)
fertig(b, 'schallplatte')

b = Kram(36)
o_ = '#d98a1c'
for z in (0, .190):
    b.aus(LACK).dreh([(z, .172), (z + .003, .178), (z + .010, .180), (z + .022, .180), (z + .028, .176), (z + .030, .168), (z + .026, .155), (z + .026, .100)], o_, 22)
    for i in range(6):  # Speichen und Löcher
        w = TAU_ * i / 6
        d = Vector((math.cos(w), math.sin(w), 0))
        if z:
            b.klotz(d * .128 + Z * .2185, (.050, .016, .004), ton(o_, -.2), .001, dreh_um('Z', math.degrees(w)))
            b.aus(GUMMI).aufdruck(kreis(.015, 8), (math.cos(w + .52) * .128, math.sin(w + .52) * .128, .2162), Matrix.Identity(3), '#2a1a0a')
            b.aus(LACK)
b.dreh([(.028, .070), (.192, .070)], ton(o_, -.25), 14, oben=False, unten=False)
for lage, (r, c) in enumerate(((.092, '#24242c'), (.106, '#1a1a20'))):  # Kabel in Windungen
    weg = [(math.cos(i * TAU_ / 14) * r, math.sin(i * TAU_ / 14) * r, .037 + i * .146 / 126) for i in range(127 if lage else 43)]
    b.aus(GUMMI).rohr(weg if lage else [(x, y, .040 + i * .0034) for i, (x, y, _) in enumerate(weg)], .0085, [c, ton(c, .06)], 5)
b.rohr([(math.cos(.2) * .114, math.sin(.2) * .114, .150), (.150, .060, .120), (.166, .040, .060), (.150, -.040, .036)], .0070, '#1a1a20', 6)
b.aus(LACK).dreh([(.206, .092), (.212, .096), (.2165, .092), (.2175, .080)], '#24242c', 16)
for i in range(4):  # Steckdosen mit Deckel
    w = i * TAU_ / 4 + .4
    m = Vector((math.cos(w) * .056, math.sin(w) * .056, .2150))
    b.dreh([(0, .0220), (.0030, .0215), (.0032, .0170), (.0008, .0160)], '#3a3c46', 12, m=m)
    for v in (1, -1):
        b.aufdruck([(v * .0065 + x, y) for x, y in kreis(.0026, 6)], m + Z * .0010, dreh_um('Z', math.degrees(w)), '#d8a83a')
b.klotz((0, 0, .2170), (.018, .018, .005), '#c4262c', .002)
b.aus(PUTZ).aufdruck([(-.016, -.010), (.016, -.010), (0, .018)], (-.128, .012, .2162), Matrix.Identity(3), '#ffe04a', .0006)
b.aus(LACK).rohr([(.150, -.02, .2155), (.150, -.02, .2165)], .010, '#24242c', 8)
fertig(b, 'kabeltrommel', weite=.05)

b = Kram(37)
b.aus(GUMMI).dreh([(0, .0150), (.002, .0205), (.009, .0212), (.012, .0190)] + [(.016 + i * .0088 + d, .0205 if d else .0186) for i in range(11) for d in (0, .0044)] + [(.114, .0195), (.118, .0235), (.126, .0240), (.130, .0205)], '#17171c', 12)
b.aus(LACK).dreh([(.128, .0205), (.140, .0215), (.300, .0212), (.520, .0218), (.538, .0205), (.547, .0150), (.550, .0070)], '#1e1e26', 12)
b.aus(METALL).dreh([(.150, .0214), (.152, .0224), (.160, .0224), (.162, .0214)], '#8a8f98', 12, oben=False, unten=False)
b.aus(LACK)
for i in range(5):
    b.wickel([(-.006, .190 + i * .016), (.006, .190 + i * .016), (.006, .201 + i * .016 - .003 * (i % 2)), (-.006, .201 + i * .016)], .0214, 12, '#c8ccd4', -90, .0004)
for i in range(18):  # Schrammen und Dellen
    b.wickel([(-.004, 0), (-.003, .0012), (.006, .008), (.005, .005)], .0217, 12, ('#4a4a56', '#0a0a0e')[i % 2], i * 137, .0005, .17 + i * .019)
b.aus(STOFF).rohr([(.018, 0, .010), (.021, .003, .001)], .0016, '#24242c', 4)
fertig(b, 'schlagstock')

b = Kram(38)
b.aus(HAUT).dreh([(.012, .020), (.018, .032), (.034, .0385), (.060, .0370), (.120, .0340), (.300, .0330)], '#f2f0e0', 14, welle=lambda w, z: 1 + .02 * math.sin(w * 5), oben=False)
for i in range(26):  # Wurzelbart
    w, r = i * 2.4, .020 * math.sqrt((i + .5) / 26)
    d = Vector((math.cos(w), math.sin(w), 0))
    b.rohr([d * r + Z * .016, d * (r + .008) + Z * .008, d * (r + .012 + .004 * (i % 3)) + Z * .001], [.0018, .0013, .0004], ('#e8dcc0', '#c8b890')[i % 2], 4)
b.aus(PUTZ)
for i in range(5):
    b.klumpen((math.cos(i * 1.3) * .024, math.sin(i * 1.3) * .024, .014), .0055, '#5a4030', 5, 3, .3)
# Blattscheiden: je eine Lage sitzt schräg auf der nächsten
for k, (z0, z1, r0, r1, c0, c1) in enumerate(((.10, .42, .0352, .0365, '#eef0d8', '#d8e4a8'), (.24, .56, .0360, .0390, '#e4ecc0', '#b8d07a'), (.38, .74, .0372, .0440, '#d0e09a', '#8cb85a'))):
    b.aus(HAUT).dreh([(z0, r0 - .003), (z0 + .006, r0), ((z0 + z1) / 2, (r0 + r1) / 2, c1), (z1, r1, c1)], c0, 14, oben=False, unten=False, welle=lambda w, z, k=k: 1 + .025 * math.sin(w * 3 + k * 2))
    for i in range(12):
        b.wickel([(-.0010, 0), (.0010, 0), (.0008, (z1 - z0) * .85), (-.0008, (z1 - z0) * .85)], halbmesser([(z0, r0 + .0006), (z1, r1 + .0006)]), 14, ton(c1, .22 if i % 2 else -.10), 30 * i, .0006, z0 + .02)
# Laub: gefaltete Blätter fächern auf, einige sind geknickt
for i in range(9):
    w = i * 2.4
    d, t = Vector((math.cos(w), math.sin(w), 0)), Vector((-math.sin(w), math.cos(w), 0))
    l = .62 + .075 * (i % 3)
    q = [(d * (.022 + .044 * s ** 1.5) + Z * (.62 + l * s), .030 * (1 - .75 * s ** 2)) for s in (0, .25, .5, .72, .88, 1)]
    if i % 4 == 1:
        q[-2] = (q[-2][0] + d * .014 - Z * .02, .016)
        q[-1] = (q[-1][0] + d * .020 - Z * .15, .004)
    c = ('#3f8a3a', '#4f9a42', '#357a34')[i % 3]
    for (a, g), (e, h) in zip(q, q[1:]):
        for s in (1, -1):
            p = [a, a + t * s * g + d * g * .35, e + t * s * h + d * h * .35, e]
            b.aus(STANDARD).blatt([x + d * .0006 for x in p], d + t * -s * .3, ton(c, .06 * s)).blatt([x - d * .0006 for x in p], -d + t * s * .3, ton(c, -.14))
        b.blatt([a - t * .0014 + d * .0014, a + t * .0014 + d * .0014, e + t * .0010 + d * .0014, e - t * .0010 + d * .0014], d, '#a8d08a')
fertig(b, 'lauch', weite=.06)

b = Kram(39)
b.aus(GUMMI).scheibe(eckig(.0400, .0800, .0085), .0098, '#17171c', (0, .0040, .080), VORN, .0022, '#24242c')
b.aus(LACK).scheibe(eckig(.0372, .0772, .0070), .0012, '#0a0a0e', (0, -.0050, .080), VORN, .0004)
s = lambda pts, x, y, c, hub=.0004, mat='Leuchten': b.aufdruck([(x + p, y + q) for p, q in pts], (0, -.0062, .080), VORN, c, hub, mat)
s(eckig(.0345, .0715, .0050), 0, 0, '#7ad0ff', .0002)
s([(-.0345, -.0715), (.0345, -.0715), (.0345, -.030), (.012, -.004), (-.014, -.022), (-.0345, -.012)], 0, 0, '#4a8ad8', .0003)
s([(-.0345, .062), (.0345, .062), (.0345, .0680), (-.0345, .0680)], 0, 0, '#2a5a9a')
for i in range(3):
    s([(0, 0), (.0022, 0), (.0022, .0014 + .0010 * i), (0, .0014 + .0010 * i)], .018 + i * .0032, .0632, '#ffffff', .0006)
for i, c in enumerate(('#ff5fae', '#5fe08a', '#ffd34d', '#ff7a3a', '#9a6aff', '#35e0d0', '#f4f0e8', '#c4262c')):
    x, y = -.024 + (i % 4) * .016, -.040 - (i // 4) * .016
    s(eckig(.0060, .0060, .0016), x, y, c)
    s([(-.003, -.003), (.003, -.003), (0, .0035)] if i % 2 else kreis(.0030, 6), x, y, '#ffffff', .0006)
for i in range(4):  # Uhrzeit
    s(eckig(.0044, .0090, .0010), -.0185 + i * .0115 + (.003 if i > 1 else 0), .040, '#ffffff')
s(eckig(.028, .0095, .003), 0, .012, '#f4f8ff')
s(kreis(.0055, 8), -.020, .012, '#5fe08a', .0006)
for i in range(2):
    s([(-.010, -.0010), (.022 - .008 * i, -.0010), (.022 - .008 * i, .0014), (-.010, .0014)], 0, .015 - i * .007, '#8a9ab0', .0006)
for p, q in (((.0372, .058), (.016, .040)), ((.016, .040), (.004, .046)), ((.016, .040), (.012, .018)), ((.024, .047), (.030, .030)), ((.012, .018), (-.004, .006))):  # Sprung
    p, q = Vector(p), Vector(q)
    t = Vector((-(q - p).y, (q - p).x)).normalized() * .0005
    b.aus(GLAS).aufdruck([tuple(p - t), tuple(p + t), tuple(q + t * .4), tuple(q - t * .4)], (0, -.0062, .080), VORN, '#e8f4ff', .0008)
R2 = Matrix((-X, Z, Y)).transposed()
b.aus(LACK).scheibe(eckig(.0130, .0150, .0040), .0008, '#33333e', (.020, .0042, .138), R2, .0002)
for y in (-.006, .006):
    b.aus(GLAS).aufdruck(kreis(.0048, 9), (.020, .0050, .138 + y), R2, '#0a0a12', .0002)
    b.aufdruck(kreis(.0018, 6), (.0195, .0050, .139 + y), R2, '#6a8ac0', .0004)
b.aus(PUTZ).aufdruck(kreis(.014, 10), (-.004, .0042, .070), R2 @ dreh_um('Z', 12), '#ff5fae', .0002)
b.aufdruck([(-.008, -.002), (.008, -.002), (.005, -.008), (-.005, -.008)], (-.004, .0044, .070), R2 @ dreh_um('Z', 12), '#24242c', .0002)
for z, l in ((.118, .018), (.092, .010), (.106, .010)):
    b.aus(METALL).klotz(((.0394 if l > .015 else -.0394), -.0010, z), (.0012, .0040, l), '#5a5a66', .0003)
fertig(b, 'handy')

exportieren(ZIEL)
print('REQUISITEN', len(bpy.data.objects))
