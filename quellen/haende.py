"""Erzeugt die Hände von Fistus, je Haltung ein Netz für rechts und links. Aufruf: blender -b --python-exit-code 1 -P haende.py -- ZIELDATEI

Rechte Hand: Handgelenk im Ursprung, Finger nach +Y, Handfläche nach -Z, Daumen nach -X. Links ist gespiegelt.
Im Spiel zeigen die Finger damit nach -Z, die Handfläche nach unten.
"""
import sys, os, math, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bau import *

ZIEL = sys.argv[sys.argv.index('--') + 1]
HAUT, DUNKEL, ROT, NAGEL, DRECK, HAAR = '#dba583', '#c68c6c', '#d4937a', '#eec6ae', '#6a4a38', '#6b4a35'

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
    'mittelfinger': ([FAUST[0], (-4, 3, 2), FAUST[2], FAUST[3]], ((-.10, .55, -.62), (.95, .22, -.22), (.96, .10, -.10)), 0),
}
GLIED = [(.043, .027, .022), (.047, .031, .023), (.044, .028, .022), (.034, .021, .019)]
DICK = [.0125, .0130, .0122, .0105]


def ring(m, u, v, ru, rv):
    return m, u, v, ru, rv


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


def finger(b, wurzel, richtungen, laengen, r, quer, farbe_knoechel=ROT):
    """Kette aus Gliedern. richtungen: Einheitsvektoren, quer: Achse, um die sich der Finger beugt."""
    p = Vector(wurzel)
    ringe = []
    letzte = None
    for i, (d, l) in enumerate(zip(richtungen, laengen)):
        d = Vector(d).normalized()
        q = (Vector(quer) - d * d.dot(Vector(quer))).normalized()
        auf = q.cross(d)
        if auf.z < 0 and i == 0:
            auf = -auf
        if letzte and auf.dot(letzte) < 0:
            auf = -auf
        f = 1 - i * .09
        knick = r * f * (1.10 if i else 1.0)
        ringe.append((p, q, auf, knick, knick * 1.04, farbe_knoechel if i == 1 else HAUT))
        ringe.append((p + d * l * .30, q, auf, r * f * .97, r * f * .95, HAUT))
        ringe.append((p + d * l * .72, q, auf, r * f * .93, r * f * .92, HAUT))
        p = p + d * l
        letzte = auf
        ende = (d, q, auf, f)
    d, q, auf, f = ende
    ringe.append((p, q, auf, r * f * .82, r * f * .80, HAUT))
    ringe.append((p + d * r * .55, q, auf, r * f * .42, r * f * .40))
    schlauch(b, ringe, HAUT)
    # Nagel mit Dreckrand
    R = Matrix((q, d, auf)).transposed()
    if R.determinant() < 0:
        R = Matrix((-q, d, auf)).transposed()
    m = p - d * r * .15 + auf * r * f * .80
    b.kasten(m, (r * 1.15, r * 1.35, .0024), NAGEL, rot=R, spitz=(.85, .9))
    b.kasten(m + d * r * .74, (r * 1.0, r * .22, .0026), DRECK, rot=R)
    return p


def hand(haltung, name, links):
    b = Bau()
    beugen, daumen, spreizen = HALTUNG[haltung]
    zu = haltung in ('faust', 'mittelfinger')
    x, y, z = X, Y, Z
    # Handgelenk und Handrücken
    schlauch(b, [(Vector((0, -.030, 0)), x, z, .029, .023, HAUT), (Vector((0, .000, .000)), x, z, .031, .023, HAUT), (Vector((-.001, .022, .000)), x, z, .038, .021, HAUT),
                 (Vector((-.002, .050, .000)), x, z, .045, .019, HAUT), (Vector((-.001, .078, .000)), x, z, .046, .017, HAUT), (Vector((-.001, .092, -.002)), x, z, .043, .013)], HAUT, 12)
    # Daumenballen und Handkante
    b.kugel((-.026, .032, -.012), .021, HAUT, seg=7, ringe=4, skal=(.95, 1.45, .8))
    b.kugel((.028, .040, -.010), .017, HAUT, seg=7, ringe=4, skal=(.8, 1.8, .8))
    wurzeln = [(-.034, .086, .001), (-.0115, .091, .003), (.0115, .088, .002), (.033, .080, -.001)]
    for i, w in enumerate(wurzeln):
        s = math.radians((i - 1.4) * spreizen)
        a = 0
        richt = []
        for g in beugen[i]:
            a += g
            t = math.radians(a)
            richt.append(Vector((math.sin(s) * math.cos(t), math.cos(s) * math.cos(t), -math.sin(t))))
        finger(b, w, richt, GLIED[i], DICK[i], (math.cos(s), -math.sin(s), 0))
        # Knöchel und Sehne
        b.kugel((w[0], w[1] - .001, w[2] + .0075), .0110 - i * .0005, ROT if zu else HAUT, seg=7, ringe=4, skal=(1.05, 1.0, .62))
        schlauch(b, [(Vector((w[0] * .5, .030, .0165)), x, z, .0022, .0022), (Vector((w[0], w[1] - .012, .0145)), x, z, .0032, .0034)], HAUT, 5)
    wurzel = Vector((-.032, .030, -.006))
    finger(b, wurzel, daumen, (.040, .034, .026), .0148, (0, 1, .6) if zu else (.55, .1, .85), HAUT)
    # Adern und Haare auf dem Handrücken, ein Kratzer
    random.seed(4)
    ader = [Vector((.012, .012, .0225)), Vector((.018, .034, .0200)), Vector((.010, .052, .0190)), Vector((.022, .070, .0165))]
    for a, c in zip(ader, ader[1:]):
        d = (c - a).normalized()
        schlauch(b, [(a, d.cross(z).normalized(), z, .0018, .0016), (c, d.cross(z).normalized(), z, .0018, .0016)], '#b98f86', 5)
    for _ in range(8):
        q = Vector((random.uniform(-.020, .026), random.uniform(-.022, .034), .0215))
        b.zacke(q, (random.uniform(-.5, .5), 1, .35), .0008, random.uniform(.008, .013), HAAR, n=3)
    b.kasten((-.016, .050, .0190), (.0022, .024, .0018), '#a8433c', rot=Matrix.Rotation(math.radians(24), 3, 'Z'))
    ob = b.objekt(name)
    if links:
        for v in ob.data.vertices:
            v.co.x = -v.co.x
        ob.data.flip_normals()


leeren()
for h in HALTUNG:
    hand(h, h + '_rechts', False)
    hand(h, h + '_links', True)
exportieren(ZIEL)
print('HAENDE', len(HALTUNG))
