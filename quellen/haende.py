"""Erzeugt die Hände von Fistus, je Haltung ein Netz für rechts und links. Aufruf: blender -b --python-exit-code 1 -P haende.py -- ZIELDATEI

Rechte Hand: Handgelenk im Ursprung, Finger nach +Y, Handfläche nach -Z, Daumen nach -X. Links ist gespiegelt.
Im Spiel zeigen die Finger damit nach -Z, die Handfläche nach unten.
"""
import sys, os, math, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bau import *
import fein

ZIEL = sys.argv[sys.argv.index('--') + 1]
HAUT, DUNKEL, ROT, NAGEL, DRECK, HAAR = '#dba583', '#c68c6c', '#d4937a', '#eec6ae', '#6a4a38', '#6b4a35'
INNEN, LINIE, SCHWIELE = '#e2a68c', '#a8644e', '#e8c096'

# Beugung je Fingerglied in Grad, vom Zeige- zum kleinen Finger. Zuletzt der Daumen: Richtung und Beugung
FAUST = [(78, 98, 62), (80, 100, 62), (82, 100, 62), (84, 100, 62)]
GRIFF = [(46, 62, 48), (50, 64, 48), (54, 66, 48), (58, 68, 48)]
OFFEN = [(4, 8, 6), (2, 6, 5), (4, 8, 6), (8, 12, 8)]
LOCKER = [(24, 30, 18), (30, 36, 22), (36, 42, 26), (42, 48, 28)]
HALTUNG = {
    'faust': (FAUST, ((-.10, .55, -.62), (.95, .22, -.22), (.96, .10, -.10)), 0),
    'griff': (GRIFF, ((-.35, .55, -.75), (.30, .62, -.72), (.62, .52, -.58)), 0),
    'offen': (OFFEN, ((-.78, .60, -.15), (-.60, .80, -.10), (-.48, .87, -.05)), 7),
    'locker': (LOCKER, ((-.50, .72, -.48), (-.20, .86, -.47), (.0, .88, -.47)), 2),
    # Um eine Flasche, einen Becher oder Döner gelegt
    'glas': ([(36, 46, 34), (38, 48, 34), (40, 50, 36), (44, 52, 36)], ((-.55, .45, -.72), (-.05, .55, -.84), (.35, .60, -.72)), 0),
    # Fest um einen Flaschenhals
    'hals': ([(62, 74, 50), (64, 74, 50), (66, 76, 50), (70, 78, 52)], ((-.35, .50, -.78), (.45, .45, -.77), (.85, .25, -.45)), 0),
    # Daumen und Zeigefinger halten etwas Kleines
    'spitz': ([(52, 42, 20), (60, 60, 30), (70, 78, 40), (78, 86, 50)], ((-.25, .50, -.75), (.05, .60, -.80), (.25, .75, -.60)), 0),
    # Hohle Hand, in der etwas liegt
    'teller': ([(14, 20, 12), (12, 18, 12), (14, 20, 14), (18, 24, 16)], ((-.80, .55, -.22), (-.55, .80, -.22), (-.40, .90, -.15)), 4),
    'mittelfinger': ([FAUST[0], (-4, 3, 2), FAUST[2], FAUST[3]], ((-.10, .55, -.62), (.95, .22, -.22), (.96, .10, -.10)), 0),
}
GLIED = [(.044, .028, .023), (.048, .032, .024), (.045, .029, .023), (.036, .022, .020)]
DICK = [.0140, .0145, .0138, .0122]
WURZELN = [(-.0395, .084, .001), (-.0130, .090, .003), (.0135, .087, .002), (.0385, .078, -.002)]


def schlauch(b, ringe, col, n=6, zu=True):
    """Wie loft, aber jeder Ring hat eigene Achsen: (mitte, u, v, ru, rv[, farbe])"""
    reihen = []
    for r in ringe:
        m, u, v, ru, rv = r[:5]
        reihen.append([b._punkt(m + u * ru * math.cos(math.tau * (i + .5) / n) + v * rv * math.sin(math.tau * (i + .5) / n), None) for i in range(n)])
    for i in range(len(reihen) - 1):
        c = ringe[i][5] if len(ringe[i]) > 5 else col
        for j in range(n):
            k = (j + 1) % n
            b._flaeche([reihen[i][j], reihen[i][k], reihen[i + 1][k], reihen[i + 1][j]], c, 'Farbe')
    if zu:
        b._flaeche(list(reversed(reihen[0])), col, 'Farbe')
        b._flaeche(list(reihen[-1]), col, 'Farbe')


# Querschnitt eines Fingers: Kasten mit gebrochenen Kanten, oben ein flacher First. Dazu die Helligkeit je Seite
QUER = ((1, .42), (.58, 1), (-.58, 1), (-1, .42), (-1, -.52), (-.52, -1), (.52, -1), (1, -.52))
SEITEN = (.96, 1.10, .92, .74, .80, .72, .80, .74)


def kantig(b, ringe, zu=True):
    """Finger aus kantigen Ringen: (mitte, q, auf, rq, ra, farbe, helligkeit)"""
    n = len(QUER)
    reihen = [[b._punkt(m + q * rq * x + auf * ra * y, None) for x, y in QUER] for m, q, auf, rq, ra, _, _ in ringe]
    for i in range(len(reihen) - 1):
        for j in range(n):
            k = (j + 1) % n
            b.t = SEITEN[j] * ringe[i][6]
            b._flaeche([reihen[i][j], reihen[i][k], reihen[i + 1][k], reihen[i + 1][j]], ringe[i][5], 'Farbe')
    b.t = 1.0
    if zu:
        b._flaeche(list(reihen[-1]), ringe[-1][5], 'Farbe')
        b._flaeche(list(reversed(reihen[0])), ringe[0][5], 'Farbe')


def finger(b, wurzel, richtungen, laengen, r, quer, farbe_knoechel=ROT, daumen=False, pflaster=False):
    """Kette aus Gliedern. richtungen: Einheitsvektoren, quer: Achse, um die sich der Finger beugt."""
    p = Vector(wurzel)
    ringe, falten_ = [], []
    letzte = None
    for i, (d, l) in enumerate(zip(richtungen, laengen)):
        d = Vector(d).normalized()
        q = (Vector(quer) - d * d.dot(Vector(quer))).normalized()
        auf = q.cross(d)
        if auf.z < 0 and i == 0:
            auf = -auf
        if letzte and auf.dot(letzte) < 0:
            auf = -auf
        f = 1 - i * .075
        # Gelenk: dicker, rötlich, oben mit zwei dunklen Querfalten
        if i:
            m = (d + richtungen[i - 1].normalized()).normalized()
            am = (auf + letzte).normalized()
            ringe.append((p + am * r * .10, q, am, r * f * 1.10, r * f * 1.10, farbe_knoechel, 1.05))
            ringe.append((p + d * r * .45, q, auf, r * f * 1.05, r * f * 1.0, HAUT, 1.0))
            falten_.append((p + am * r * f * 1.215, q, m, am, r * f))
        else:
            ringe.append((p - d * r * .3, q, auf, r * f * 1.0, r * f * .98, HAUT, .92))
            ringe.append((p + d * l * .30, q, auf, r * f * 1.0, r * f * 1.0, HAUT, 1.0))
        ringe.append((p + d * l * (.66 if i < len(laengen) - 1 else .55), q, auf, r * f * .96, r * f * .93, HAUT, 1.0))
        p = p + d * l
        letzte = auf
        ende = (d, q, auf, f)
    d, q, auf, f = ende
    ringe.append((p, q, auf, r * f * .90, r * f * .84, HAUT, 1.04))
    ringe.append((p + d * r * .55, q, auf, r * f * .60, r * f * .52, HAUT, 1.06))
    kantig(b, ringe)
    for m, q_, dd, am, rr in falten_:
        for o in (-.02,):
            a, c = m + dd * rr * o - q_ * rr * .50, m + dd * rr * o + q_ * rr * .50
            h = dd * rr * .055
            b.t = .55
            b.plaettchen([x + am * .0006 for x in (a - h, c - h, c + h, a + h)], am, farbe_knoechel)
    b.t = 1.0
    # Nagel mit hellem Rand, Schmutz darunter und dunklem Nagelbett, nur Oberseiten
    m = p - d * r * .30 + auf * r * f * .88
    br = r * f * (.60 if daumen else .54)
    def platte(teile, hoch, col, t=1.0):
        b.t = t
        b.plaettchen([m + q * x * br + d * y * r + auf * r * hoch for x, y in teile], auf, col)
    platte(((-1.12, .62), (-1.12, -.62), (-.7, -.92), (.7, -.92), (1.12, -.62), (1.12, .62)), .030, ROT, .78)
    platte(((-.92, .60), (-.92, -.50), (-.5, -.76), (.5, -.76), (.92, -.50), (.92, .60)), .075, NAGEL, 1.0)
    platte(((-.92, .86), (-.92, .60), (.92, .60), (.92, .86)), .070, DRECK, .9)
    platte(((-.70, -.50), (-.35, -.70), (.35, -.70), (.70, -.50)), .085, '#f6dccb', 1.05)
    b.t = 1.0
    # Kuppe: innen ein geröteter Ballen, darunter je Gelenk eine Beugefalte
    k = p - d * r * .15 - auf * r * f * .90
    b.t = 1.02
    b.plaettchen([k + q * x * r * f * .50 + d * y * r - auf * r * .03 for x, y in ((-1, -.5), (-.55, -1.1), (.55, -1.1), (1, -.5), (.75, .35), (0, .6), (-.75, .35))], -auf, '#de8f78')
    b.t = 1.0
    if pflaster:
        o, dd = Vector(wurzel) + richtungen[0].normalized() * laengen[0] + richtungen[1].normalized() * laengen[1] * .52, richtungen[1].normalized()
        q = (Vector(quer) - dd * dd.dot(Vector(quer))).normalized()
        au = q.cross(dd)
        au = au if au.dot(auf) > 0 else -au
        kantig(b, [(o - dd * .0075, q, au, r * 1.02, r * 1.0, '#d8b48a', 1.0), (o + dd * .0075, q, au, r * 1.0, r * .98, '#d8b48a', 1.0)])
        b.kasten(o + au * r * 1.0, (.013, .009, .002), '#b5443c', rot=Matrix((q, dd, q.cross(dd))).transposed() if q.cross(dd).dot(au) > 0 else Matrix((-q, dd, au)).transposed(), spitz=(.8, .8))
    return p


def ruecken(b, zu):
    """Handrücken und Handteller: Sehnen als Grate zu jedem Knöchel, dazwischen Rinnen."""
    reihen = []
    #        y, halbe Breite, Höhe oben, Grat, Tiefe unten, Verschiebung
    maße = ((-.040, .0290, .0215, .0000, .0225, 0), (-.012, .0300, .0215, .0006, .0220, 0), (.014, .0370, .0205, .0014, .0225, -.001), (.040, .0470, .0190, .0026, .0215, -.001), (.064, .0525, .0170, .0036, .0190, 0), (.084, .0530, .0150, .0046, .0160, 0))
    for y, br, h, g, t, o in maße:
        zug = min(1, max(0, (y + .02) / .10))
        pts = [Vector((o + br, y - abs(1) * .006, -.001)), Vector((o + br * .93, y - .004, h * .62))]
        for i in (3, 2, 1, 0):
            x = o + WURZELN[i][0] * (.50 + .50 * zug)
            # Der Bogen der Knöchel: Mitte höher als außen
            hh = h * (1.0 if i in (1, 2) else .86 if i == 0 else .80)
            pts += [Vector((x + .0062, y, hh)), Vector((x, y + .001, hh + g)), Vector((x - .0062, y, hh))]
        pts += [Vector((o - br * .93, y - .004, h * .62)), Vector((o - br, y - .006, -.001)),
                Vector((o - br * .80, y - .004, -t * .80)), Vector((o - br * .30, y, -t * .92)), Vector((o + br * .30, y, -t * .92)), Vector((o + br * .82, y - .004, -t * .84))]
        reihen.append([b._punkt(q, None) for q in pts])
    n = len(reihen[0])
    for i in range(len(reihen) - 1):
        for j in range(n):
            k = (j + 1) % n
            rinne = j in (4, 7, 10) and i > 0
            grat = j in (2, 5, 8, 11)
            b.t = .80 if rinne else 1.08 if grat else .86 if j > 13 else 1.0
            c = ROT if i == 4 and 2 <= j <= 12 and zu else INNEN if j > 14 else HAUT
            b._flaeche([reihen[i][j], reihen[i][k], reihen[i + 1][k], reihen[i + 1][j]], c, 'Farbe')
    b.t = .9
    b._flaeche(list(reversed(reihen[0])), HAUT, 'Farbe')
    b._flaeche(list(reihen[-1]), DUNKEL, 'Farbe')
    b.t = 1.0


def innenseite(b):
    """Handlinien, Schwielen und Falten am Handgelenk"""
    TIEFE = ((-.040, .0225), (-.012, .0220), (.014, .0225), (.040, .0215), (.064, .0190), (.084, .0160))
    def z(y):
        for (a, s), (c, u) in zip(TIEFE, TIEFE[1:]):
            if y <= c:
                return -(s + (u - s) * max(0, (y - a) / (c - a))) * .92 - .0009
        return -TIEFE[-1][1] * .92
    def linie(punkte, breit, col=LINIE, t=1.0):
        pts = [Vector((x, y, z(y))) for x, y in punkte]
        b.t = t
        for i, (a, c) in enumerate(zip(pts, pts[1:])):
            q = (c - a).cross(Z).normalized()
            ba, bc = breit * (.4 if i == 0 else 1), breit * (.3 if i == len(pts) - 2 else 1)
            b.plaettchen([a - q * ba, c - q * bc, c + q * bc, a + q * ba], -Z, col)
    linie(((-.022, .070), (-.012, .056), (-.006, .038), (-.006, .018), (-.012, -.002)), .0011)
    linie(((-.022, .068), (-.004, .054), (.012, .046), (.020, .034)), .0010)
    linie(((-.006, .076), (.004, .066), (.020, .062)), .0010)
    linie(((.004, .040), (.008, .022), (.006, .006)), .0006, t=1.15)
    for y in (-.024, -.031):
        linie(((-.018, y), (-.004, y - .0015), (.010, y - .001), (.022, y + .001)), .0008, t=1.1)
    for w, r in zip(WURZELN, (.0052, .0060, .0058, .0048)):
        m = Vector((w[0] * .82, w[1] - .008, z(w[1] - .008)))
        b.t = 1.0
        b.plaettchen([m + Vector((math.cos(math.tau * i / 6) * r, math.sin(math.tau * i / 6) * r * .7, 0)) for i in range(6)], -Z, SCHWIELE)
    # Schmutz und ein halb verschmierter Rest vom letzten Döner
    b.t = .95
    for x, y, r in ((.016, .012, .0060), (.006, .058, .0040), (-.004, -.012, .0046)):
        b.plaettchen([Vector((x + math.cos(math.tau * i / 5 + x * 90) * r * (1 + .3 * ((i * 7) % 3 - 1)), y + math.sin(math.tau * i / 5 + x * 90) * r, z(y) - .0002)) for i in range(5)], -Z, '#b07a5c')
    b.t = 1.0


def blatt(b, m, r, col, n=5, dreh=0.0, streck=1.0):
    """Flacher Fleck auf dem Handrücken"""
    m = Vector(m)
    pts = [m + Vector((math.cos(dreh + math.tau * i / n) * r * (1 + .3 * ((i * 7) % 3 - 1)), math.sin(dreh + math.tau * i / n) * r * streck, 0)) for i in range(n)]
    b.plaettchen(pts, Z, col)


def hand(haltung, name, links):
    b = Bau()
    beugen, daumen, spreizen = HALTUNG[haltung]
    zu = haltung in ('faust', 'mittelfinger')
    ruecken(b, zu)
    innenseite(b)
    # Daumenballen und Handkante, kantig
    b.loft([(Vector((-.030, -.004, -.010)), .012, .012, None), (Vector((-.036, .022, -.013)), .021, .019, None), (Vector((-.034, .050, -.012)), .018, .016, None), (Vector((-.028, .066, -.010)), .010, .010, None)], HAUT, X, Z, .4)
    b.loft([(Vector((.026, .004, -.010)), .010, .011, None), (Vector((.034, .030, -.011)), .017, .016, None), (Vector((.036, .062, -.010)), .014, .013, None)], HAUT, X, Z, .4)
    for i, w in enumerate(WURZELN):
        s = math.radians((i - 1.4) * spreizen)
        a = 0
        richt = []
        for g in beugen[i]:
            a += g
            t = math.radians(a)
            richt.append(Vector((math.sin(s) * math.cos(t), math.cos(s) * math.cos(t), -math.sin(t))))
        finger(b, w, richt, GLIED[i], DICK[i], (math.cos(s), -math.sin(s), 0), pflaster=i == 2)
        # Knöchel als flache Pyramide, bei der Faust hoch und gerötet, vorn aufgeschürft
        r = DICK[i]
        spitze = Vector((w[0], w[1] + (.004 if zu else -.002), w[2] + r * (1.62 if zu else 1.22)))
        rand = [b._punkt(Vector((w[0] + x * r, w[1] + y * r, w[2] + z * r)), None) for x, y, z in ((1.02, -.2, .62), (.55, -1.5, .88), (-.55, -1.5, .88), (-1.02, -.2, .62), (-.62, .95, .55), (.62, .95, .55))]
        o = b._punkt(spitze, None)
        for j in range(6):
            b.t = (1.04, 1.14, 1.04, .96, 1.0, .92)[j]
            b._flaeche([rand[j], rand[(j + 1) % 6], o], ROT if zu or j in (1, 3) else HAUT, 'Farbe')
        b.t = 1.0
        if zu and i in (1, 2):
            b.t = .9
            b.kasten(spitze + Vector((.001, -.002, -.0009)), (r * .75, r * .55, .0022), '#a8433c', rot=Matrix.Rotation(.5 + i, 3, 'Z'), spitz=(.6, .7))
            b.t = 1.0
        # Schwimmhaut zwischen den Fingern
        if i < 3:
            n = WURZELN[i + 1]
            b.t = .72
            b.kasten(((w[0] + n[0]) / 2, (w[1] + n[1]) / 2 - .006, -.002), (.012, .018, .020), HAUT, spitz=(.8, .8))
            b.t = 1.0
    finger(b, Vector((-.036, .032, -.007)), [Vector(d) for d in daumen], (.042, .035, .027), .0165, (0, 1, .6) if zu else (.55, .1, .85), ROT, daumen=True)
    # Adern, Haare, Kratzer und Dreck auf dem Handrücken
    random.seed(4)
    b.t = .93
    for ader in ([(.004, -.030, .0218), (.012, .004, .0216), (.021, .034, .0190), (.026, .060, .0168)], [(.012, .004, .0216), (.002, .030, .0212), (.000, .052, .0200)]):
        pts = [Vector(q) for q in ader]
        for a, c in zip(pts, pts[1:]):
            d = (c - a).normalized()
            q = d.cross(Z).normalized()
            schlauch(b, [(a, q, Z, .0030, .0019), (c, q, Z, .0026, .0019)], '#c9947c', 4)
    b.t = 1.0
    for _ in range(7):
        q = Vector((random.uniform(-.020, .024), random.uniform(-.034, .030), .0212))
        b.zacke(q, (random.uniform(-.6, .6), 1, .30), .0008, random.uniform(.008, .013), HAAR, n=3)
    b.kasten((-.017, .050, .0212), (.0024, .026, .0018), '#a8433c', rot=Matrix.Rotation(math.radians(28), 3, 'Z'), spitz=(.6, .9))
    for x, y, z, r in ((.026, .018, .0212, .0062), (.033, .044, .0186, .0046), (-.030, .000, .0202, .0052), (.012, -.026, .0224, .0070), (-.006, .070, .0218, .0036)):
        b.t = .9
        blatt(b, (x, y, z), r, '#9a6c50', 5, x * 90, 1.3)
    b.t = 1.0
    # Der gespiegelten Hand fehlt nichts, darum werden beide erst nach dem Spiegeln schattiert
    if links:
        for v in b.v:
            v.x = -v.x
        b.f = [list(reversed(f)) for f in b.f]
    print('HAND', name, fein.dreiecke(b))
    b.haut = HAUT
    fein.objekt(b, name, weite=.034, kraft=.85, streuung=.045, oben=.05)


leeren()
for h in HALTUNG:
    hand(h, h + '_rechts', False)
    hand(h, h + '_links', True)
exportieren(ZIEL)
print('HAENDE', len(HALTUNG))
