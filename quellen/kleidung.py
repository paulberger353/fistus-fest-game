"""Kleidung, die man Leuten abnimmt: Hut, Basecap, Fahrradhelm, Headset, Sonnenbrille, Blumenkette, Pulli, Armbinde, Bändchen,
dazu Partyhütchen und Verband für das Ende.
Maße wie an der stehenden Figur. Armbinde und Bändchen liegen um den Ursprung, der Arm läuft entlang x.
Aufruf: blender -b --python-exit-code 1 -P kleidung.py -- ZIELDATEI"""
import sys, os, math, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bau import *
from teile import rot

ZIEL = sys.argv[sys.argv.index('--') + 1]


def ring(b, m, r, dick, col, u=X, v=Y, n=16, g=1.0):
    """Reifen um m in der Ebene u, v; g staucht ihn entlang v."""
    m = Vector(m)
    for i in range(n):
        p = [m + u * math.cos(a) * r + v * math.sin(a) * r * g for a in (math.tau * i / n, math.tau * (i + 1) / n)]
        d = (p[1] - p[0]).normalized()
        q = d.orthogonal().normalized()
        b.loft([(p[0], dick, dick, None), (p[1], dick, dick, None)], col, q, d.cross(q), n=5)


def hut():
    b = Bau()
    filz, band = '#3a2e44', '#7a2f2d'
    # Krempe, vorn heruntergezogen, hinten hoch
    b.loft([((0, .004, 1.838), .118, .122, None, .3), ((0, .000, 1.832), .205, .215, None, .3), ((0, .000, 1.840), .208, .218, None, .3), ((0, .006, 1.852), .130, .134, None, .3)], filz)
    b.loft([((0, .008, 1.842), .131, .134, None, .3), ((0, .010, 1.930), .124, .128, None, .3), ((0, .012, 1.990), .112, .118, None, .3), ((0, .014, 2.012), .080, .092, None, .3)], filz)
    b.loft([((0, .008, 1.856), .1345, .1375, None, .3), ((0, .009, 1.892), .1315, .1350, None, .3)], band)
    # Kniff oben, Schleife und Feder an der Seite
    b.kasten((0, .010, 2.012), (.030, .150, .012), '#241c2c')
    b.kasten((.134, -.004, 1.874), (.016, .046, .040), '#9a4038')
    b.loft([((.140, .008, 1.870), .006, .012, None), ((.152, .040, 1.950), .004, .020, None), ((.150, .072, 2.040), .002, .004, None)], '#d8a04a', n=4)
    b.objekt('hut')


def basecap():
    b = Bau()
    hinten, vorn = '#6b2a3e', '#a8a29c'
    b.loft([((0, .016, 1.800), .126, .124, None, .3), ((0, .014, 1.862), .121, .119, None, .3), ((0, .010, 1.918), .092, .092, None, .3), ((0, .008, 1.940), .044, .046, None, .3)], hinten)
    b.loft([((0, -.050, 1.806), .098, .066, None, .4), ((0, -.046, 1.866), .090, .064, None, .4), ((0, -.032, 1.914), .064, .054, None, .4)], vorn)
    b.loft([((0, -.110, 1.806), .102, .012, None, 0), ((0, -.172, 1.800), .094, .010, None, 0), ((0, -.214, 1.788), .060, .008, None, 0)], '#26263a', X, Z)
    b.kugel((0, .008, 1.944), .010, vorn, None, 5, 3)
    b.loft([((0, .016, 1.798), .1275, .1255, None, .3), ((0, .016, 1.812), .1275, .1255, None, .3)], '#401826')
    # Nähte und ein aufgenähter Kronkorken
    for w in (-60, 0, 60, 120, 180):
        a = math.radians(w)
        b.loft([((math.sin(a) * .1245, .015 - math.cos(a) * .1225, 1.815), .003, .003, None), ((math.sin(a) * .094, .011 - math.cos(a) * .094, 1.918), .003, .003, None)], '#401826', n=4)
    b.loft([((0, -.114, 1.862), .026, .026, None), ((0, -.124, 1.864), .022, .022, None)], '#f0c24a', X, Z, n=10)
    b.objekt('basecap')


def fahrradhelm():
    b = Bau()
    c, dunkel, hell = '#3f7d5a', '#1a2620', '#5a9a72'
    b.loft([((0, .012, 1.822), .132, .148, None, .3), ((0, .014, 1.850), .136, .154, None, .3), ((0, .018, 1.895), .124, .142, None, .3), ((0, .022, 1.940), .090, .110, None, .3), ((0, .024, 1.958), .040, .056, None, .3)], c)
    b.loft([((0, .012, 1.812), .1345, .1505, None, .3), ((0, .013, 1.828), .1350, .1520, None, .3)], '#1c2a22')
    for q in (-2, -1, 0, 1, 2):
        w = q * 24
        for y, z, k in ((-.105, 1.892, -48), (-.030, 1.943, -14), (.070, 1.941, 16), (.130, 1.894, 50)):
            x = math.sin(math.radians(w)) * (.122 if abs(y) < .1 else .102)
            b.kasten((x, y, z - abs(q) * .012), (.016, .070, .014), dunkel if q % 2 else hell, rot=rot('x', -k, 'y', w * .8))
    for v in (1, -1):
        b.loft([((v * .126, -.020, 1.815), .004, .009, None), ((v * .120, -.040, 1.700), .004, .009, None), ((v * .074, -.062, 1.590), .004, .009, None)], '#1a1a22')
    b.kasten((0, -.066, 1.572), (.140, .012, .014), '#1a1a22')
    b.kasten((.030, -.074, 1.572), (.026, .012, .022), '#e07a2a')
    b.objekt('fahrradhelm')


def headset():
    b = Bau()
    c, n = '#1a1a22', 10
    punkte = [Vector((math.cos(math.pi * i / n) * .138, .014, 1.768 + math.sin(math.pi * i / n) * .176)) for i in range(n + 1)]
    for p, q in zip(punkte, punkte[1:]):
        d = (q - p).normalized()
        b.loft([(p, .015, .008, None), (q, .015, .008, None)], c, Y, d.cross(Y), n=6)
    for v in (1, -1):
        b.loft([((v * .114, .012, 1.728), .040, .036, None), ((v * .138, .012, 1.728), .042, .038, None), ((v * .152, .012, 1.728), .030, .027, None)], c, Z, Y, n=8)
        b.loft([((v * .152, .012, 1.728), .018, .016, None), ((v * .155, .012, 1.728), .016, .014, None)], '#d0402e', Z, Y, n=6)
    w = [Vector(q) for q in ((.148, -.006, 1.706), (.136, -.070, 1.666), (.100, -.126, 1.632), (.052, -.150, 1.616))]
    for q, z in zip(w, w[1:]):
        R = (z - q).normalized().to_track_quat('Z', 'Y').to_matrix()
        b.loft([(q, .0045, .0045, None), (z, .0045, .0045, None)], c, R @ X, R @ Y, n=5)
    b.kugel(w[-1], .014, '#3a3a44', None, 6, 4)
    b.objekt('headset')


def sonnenbrille():
    b = Bau()
    rahmen, glas = '#1a1a22', '#3a2a55'
    for v in (1, -1):
        b.kasten((v * .051, -.146, 1.751), (.088, .014, .058), rahmen, rot=rot('z', v * 8, 'y', v * -5), spitz=(1.10, 1), ch=.25)
        b.kasten((v * .051, -.1535, 1.750), (.074, .006, .044), glas, rot=rot('z', v * 8, 'y', v * -5), spitz=(1.10, 1), ch=.25)
        # Glanzstreifen
        b.kasten((v * .051 - .016, -.1575, 1.757), (.007, .003, .030), '#8a70b8', rot=rot('y', 28))
        b.kasten((v * .110, -.062, 1.760), (.008, .160, .012), rahmen, rot=rot('z', v * -7))
        b.kasten((v * .119, .024, 1.748), (.008, .030, .012), rahmen, rot=rot('x', -40))
    b.kasten((0, -.152, 1.762), (.030, .012, .010), rahmen)
    b.objekt('sonnenbrille')


def blumenkette():
    b = Bau()
    random.seed(3)
    n = 15
    for i in range(n):
        w = math.tau * i / n
        vorn = (1 - math.cos(w)) / 2  # vorn hängt sie tiefer
        m = Vector((math.sin(w) * .158, .006 + math.cos(w) * .138 - vorn * .040, 1.535 - vorn * .150))
        nach = (Vector((m.x, m.y, 0)).normalized() + Vector((0, 0, .75))).normalized()
        R = nach.to_track_quat('Z', 'Y').to_matrix() @ rot('z', random.uniform(0, 72))
        c = ('#d8457a', '#f0b030', '#f2efe8')[i % 3]
        for k in range(5):
            a = math.tau * k / 5
            b.kasten(m + R @ Vector((math.cos(a) * .021, math.sin(a) * .021, .004)), (.026, .021, .008), c, rot=R @ rot('z', math.degrees(a), 'y', -18), spitz=(.7, .8))
        b.kasten(m + R @ Vector((0, 0, .011)), (.014, .014, .012), '#f0b030' if i % 3 != 1 else '#8a3a20', rot=R)
        if i % 2:
            b.kasten(m + R @ Vector((.030, .010, -.004)), (.040, .016, .005), '#4f8a4a', rot=R @ rot('z', 20), spitz=(.3, 1))
    b.objekt('blumenkette')


def pulli():
    """Über die Schultern gelegt, die Ärmel vorn verknotet."""
    b = Bau()
    c, dunkel = '#f0ead8', '#cfc6ae'
    b.loft([((0, .150, 1.240), .150, .022, None, .3), ((0, .156, 1.340), .185, .030, None, .3), ((0, .142, 1.440), .200, .040, None, .3), ((0, .100, 1.510), .170, .050, None, .3), ((0, .075, 1.540), .120, .034, None, .3)], c)
    b.kasten((0, .152, 1.232), (.300, .040, .030), dunkel)
    for v in (1, -1):
        weg = [Vector(q) for q in ((v * .150, .080, 1.500), (v * .168, -.010, 1.490), (v * .120, -.100, 1.430), (v * .030, -.150, 1.360))]
        for p, q in zip(weg, weg[1:]):
            R = (q - p).normalized().to_track_quat('Z', 'Y').to_matrix()
            b.loft([(p, .040, .034, None), (q, .036, .030, None)], c, R @ X, R @ Y, n=7)
        # Ärmelenden hängen aus dem Knoten
        R = Vector((v * .35, -.15, -1)).normalized().to_track_quat('Z', 'Y').to_matrix()
        p = Vector((v * .020, -.160, 1.345))
        b.loft([(p, .028, .022, None), (p + R @ Z * .110, .036, .026, None), (p + R @ Z * .135, .034, .025, None)], c, R @ X, R @ Y, n=7)
        b.loft([(p + R @ Z * .128, .037, .028, None), (p + R @ Z * .160, .035, .026, None)], dunkel, R @ X, R @ Y, n=7)
    b.kasten((0, -.172, 1.352), (.064, .050, .058), dunkel, rot=rot('y', 20), ch=.3)
    b.objekt('pulli')


def armbinde():
    b = Bau()
    b.loft([((-.048, 0, 0), .070, .070, None, 0), ((.048, 0, 0), .070, .070, None, 0)], '#e0b030', Y, Z, n=12, oben=False, unten=False)
    b.loft([((-.048, 0, 0), .067, .067, None, 0), ((.048, 0, 0), .067, .067, None, 0)], '#a87c1c', Y, Z, n=12)
    for x in (-.043, .043):
        b.loft([((x - .004, 0, 0), .0715, .0715, None, 0), ((x + .004, 0, 0), .0715, .0715, None, 0)], '#17171d', Y, Z, n=12)
    # „ORDNER" als dunkle Balken rundherum
    for i in range(12):
        w = math.tau * (i + .5) / 12
        b.kasten((0, math.cos(w) * .070, math.sin(w) * .070), ((.040, .046, .034, .046)[i % 4], .020, .006), '#17171d', rot=Matrix.Rotation(w - math.pi / 2, 3, 'X'))
    b.objekt('armbinde')


def baendchen():
    b = Bau()
    for i, c in enumerate(('#ff5fb0', '#2fb8b0', '#f0c24a', '#8fc43a')[:3]):
        x = (i - 1) * .024
        b.loft([((x - .009, 0, 0), .049, .049, None, 0), ((x + .009, 0, 0), .048, .048, None, 0)], c, Y, Z, n=10)
        b.kasten((x, .006 * (i - 1), .053), (.016, .020, .010), '#f2efe8')
        b.kasten((x, .026, .052), (.012, .030, .003), c, rot=rot('x', 25))
    b.objekt('baendchen')


def partyhut():
    """Pappkegel mit Gummiband, sitzt schief über der Stirn."""
    b = Bau()
    rosa, gelb = '#ff3fae', '#fdce64'
    fuss, spitze = Vector((.012, -.018, 1.868)), Vector((.052, -.040, 2.108))
    achse = (spitze - fuss).normalized()
    u = achse.orthogonal().normalized()
    v = achse.cross(u)
    b.loft([(fuss, .088, .088, None), (fuss + achse * .004, .090, .090, None), (spitze, .007, .007, None)], rosa, u, v, n=14)
    b.loft([(fuss - achse * .002, .093, .093, None), (fuss + achse * .012, .091, .091, None)], gelb, u, v, n=14)
    for i in range(16):
        z = .14 + .66 * (i % 4) / 3
        w = math.tau * (i * .25 + (i // 4) * .07 + (i % 4) * .13)
        weg = u * math.cos(w) + v * math.sin(w)
        m = fuss.lerp(spitze, z) + weg * (.0895 * (1 - z) + .007 * z)
        b.kugel(m, .0105 * (1.15 - .5 * z), gelb, None, 6, 4)
    # Puschel an der Spitze
    for i in range(9):
        w = math.tau * i / 9
        b.kasten(spitze + (u * math.cos(w) + v * math.sin(w)) * .014 + achse * .006 * (i % 3), (.030, .007, .007), (gelb, '#f2efe8', '#2fb8b0')[i % 3], rot=rot('z', math.degrees(w), 'y', -30 + 25 * (i % 3)))
    # Gummi unter dem Kinn
    for s in (-1, 1):
        b.loft([((s * .086, -.012, 1.868), .0022, .0022, None), ((s * .094, -.018, 1.760), .0022, .0022, None), ((s * .052, -.060, 1.655), .0022, .0022, None), ((0, -.070, 1.640), .0022, .0022, None)], '#e8e0d0', n=4)
    b.objekt('partyhut')


def verband():
    """Mull um die Stirn, schief gewickelt, mit Blutfleck und losem Ende."""
    b = Bau()
    mull, dunkel, blut = '#efe6da', '#d3c7b6', '#a3191e'
    for i, (h, k, g) in enumerate(((1.772, 5, 1.0), (1.792, -4, 1.012), (1.812, 7, 1.004))):
        R = rot('y', k, 'x', -4 + 3 * i)
        u, v = R @ X, R @ Y
        n = R @ Z
        m = Vector((0, .010, h))
        b.loft([(m - n * .017, .1235 * g, .1255 * g, None, .3), (m - n * .013, .1275 * g, .1295 * g, None, .3), (m + n * .013, .1270 * g, .1290 * g, None, .3), (m + n * .017, .1230 * g, .1250 * g, None, .3)], mull if i != 1 else '#e6dccd', u, v, n=18)
        b.loft([(m - n * .0182, .1272 * g, .1292 * g, None, .3), (m - n * .0165, .1276 * g, .1296 * g, None, .3)], dunkel, u, v, n=18)
    # Quer über den Kopf, damit es hält
    b.loft([((-.122, .012, 1.800), .004, .018, None), ((-.100, .012, 1.878), .004, .018, None), ((-.050, .012, 1.928), .018, .018, None), ((.010, .012, 1.940), .018, .018, None), ((.070, .012, 1.914), .010, .018, None), ((.110, .012, 1.860), .004, .018, None), ((.124, .012, 1.800), .004, .018, None)], mull, n=6)
    # Fleck über der rechten Augenbraue, drei Tropfen drumherum
    for x, z, r in ((-.050, 1.800, .024), (-.030, 1.812, .013), (-.066, 1.782, .011), (-.046, 1.770, .008)):
        y = -math.sqrt(max(.1305 ** 2 - x * x, 0)) + .009
        b.kugel((x, y, z), r, blut, None, 8, 5, skal=(1, .22, 1))
    b.kasten((.128, .060, 1.752), (.004, .026, .075), mull, rot=rot('x', 14, 'y', -12))
    b.objekt('verband')


if __name__ == '__main__':
    leeren()
    for teil in (hut, basecap, fahrradhelm, headset, sonnenbrille, blumenkette, pulli, armbinde, baendchen, partyhut, verband):
        teil()
    exportieren(ZIEL)
    print('KLEIDUNG', len(bpy.data.objects))
