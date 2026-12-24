"""Erzeugt Mülleimer, Standaschenbecher, Zigarette, Kippe, Feuerlöscher, Zahn, Scherbe und Regenschirm
sowie die Bewegungen dazu. Aufruf: blender -b --python-exit-code 1 -P unfug.py -- ORDNER"""
import sys, os, math, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bau import *
import figuren
from figuren import rot, skelett, animieren, FAEUSTE, RUHE

ZIEL = sys.argv[sys.argv.index('--') + 1]


def dreh(profil, col, n=10, mat='Farbe', b=None, m=(0, 0, 0), oben=True, unten=True):
    b = b or Bau()
    m = Vector(m)
    return b.loft([(m + Vector((0, 0, z)), r, r, None, 0, c if c else col) for z, r, c in [(*p, None)[:3] for p in profil]], col, n=n, mat=mat, oben=oben, unten=unten)


def modelle():
    leeren()
    # Mülleimer: 0,45 breit, 0,8 hoch, der Müll ist ein eigenes Netz
    b = dreh([(0, .185), (.05, .195, '#3d4644'), (.09, .198), (.40, .212, '#46504e'), (.44, .213), (.72, .222, '#6a7673'), (.80, .225)], '#4f5a58', 12, oben=False)
    dreh([(.80, .225), (.795, .195), (.30, .180)], '#2a302f', 12, b=b, oben=True, unten=False)
    for w in (0, 180):
        a = math.radians(w)
        b.kasten((math.cos(a) * .222, math.sin(a) * .222, .62), (.03, .10, .03), '#39403f', rot=Matrix.Rotation(a, 3, 'Z'))
    b.objekt('muelleimer')
    random.seed(5)
    b = dreh([(.55, .190), (.70, .185), (.76, .10)], '#33302e', 9, unten=False)
    for i in range(16):
        w, d = random.uniform(0, math.tau), random.uniform(.02, .15)
        r = Matrix.Rotation(random.uniform(0, 3), 3, 'X') @ Matrix.Rotation(random.uniform(0, 3), 3, 'Y')
        c = ['#c4161c', '#e9dfc4', '#8a6a3a', '#d8d0c0', '#2456a8', '#5a7a3a', '#c98a3a'][i % 7]
        b.kasten((math.cos(w) * d, math.sin(w) * d, .755 + random.uniform(-.02, .06)), (random.uniform(.05, .12), random.uniform(.04, .09), random.uniform(.02, .07)), c, rot=r, spitz=(.8, .6))
    dreh([(.70, .026), (.92, .026), (.97, .012), (1.00, .012)], '#1f6b2c', 7, b=b, m=(.07, -.05, 0))
    b.kasten((-.06, .05, .84), (.16, .16, .03), '#d8b070', rot=rot('x', 38, 'z', 25), spitz=(.9, .9))
    b.objekt('muell')

    # Standaschenbecher: 0,25 breit, 0,95 hoch, Sand mit Kippen
    b = dreh([(0, .125), (.03, .125), (.035, .055, '#666c74'), (.72, .055), (.74, .100), (.93, .125), (.95, .125)], '#7d838c', 10, oben=False)
    dreh([(.95, .125), (.945, .108), (.90, .104)], '#c9b48a', 10, b=b, unten=False)
    b.kasten((0, -.057, .45), (.05, .008, .12), '#d8dce2')
    for i in range(7):
        w = i * 2.4
        d = .03 + .055 * ((i * 7) % 5) / 5
        q = Vector((math.cos(w) * d, math.sin(w) * d, .915))
        R = rot('x', 20 + i * 5, 'z', i * 77)
        b.loft([(q - R @ Z * .012, .004, .004, None), (q + R @ Z * .028, .004, .004, None)], '#d9a35a' if i % 2 else '#efe8d8', R @ X, R @ Y, n=5)
    b.objekt('standaschenbecher')

    # Zigarette liegt längs, Filter bei 0, Glut vorn. Mit eigenem Netz für die Glut
    b = dreh([(0, .0048), (.024, .0048)], '#d99a4e', 6)
    dreh([(.024, .0046), (.076, .0046)], '#f4efe4', 6, b=b)
    dreh([(.076, .0044), (.079, .0044)], '#4a4440', 6, b=b)
    dreh([(.079, .0046), (.085, .0030)], '#ff6a1c', 6, 'Leuchten', b)
    b.objekt('zigarette')
    b = dreh([(0, .0052), (.022, .0050)], '#d99a4e', 6)
    b.loft([((0, 0, .022), .0050, .0042, None), ((.004, 0, .034), .0046, .0034, None)], '#e6ddca', n=6)
    b.kasten((.005, 0, .036), (.008, .006, .004), '#2a2624')
    b.objekt('kippe')

    # Feuerlöscher mit Schlauch, 0,5 hoch
    b = dreh([(0, .068), (.02, .078), (.36, .078), (.41, .052), (.425, .028)], '#c4161c', 10)
    b.loft([((0, 0, .15), .0795, .0795, None), ((0, 0, .27), .0795, .0795, None)], '#f0ebe0', n=10, oben=False, unten=False)
    dreh([(.42, .024), (.46, .024)], '#2a2a30', 8, b=b)
    b.kasten((.02, 0, .485), (.13, .026, .014), '#1b1b20', rot=rot('y', -10))
    b.kasten((.015, 0, .458), (.11, .022, .010), '#1b1b20')
    weg = [(-.02, 0, .44), (-.09, 0, .43), (-.115, 0, .34), (-.112, 0, .18), (-.10, 0, .10)]
    for p, q in zip(weg, weg[1:]):
        p, q = Vector(p), Vector(q)
        d = (q - p).normalized()
        R = d.to_track_quat('Z', 'Y').to_matrix()
        b.loft([(p, .011, .011, None), (q + d * .006, .011, .011, None)], '#17171b', R @ X, R @ Y, n=6)
    b.loft([((-.10, 0, .11), .012, .012, None), ((-.094, 0, .02), .026, .026, None)], '#17171b', n=7)
    b.objekt('feuerloescher')

    # Zahn mit zwei Wurzeln, übertrieben groß, damit man ihn fliegen sieht
    b = Bau()
    b.loft([((0, 0, .010), .011, .009, None), ((0, 0, .024), .014, .012, None), ((0, 0, .032), .012, .010, None)], '#f4efdc', ch=.4)
    for v in (1, -1):
        b.zacke((v * .006, 0, .011), (v * .25, 0, -1), .0062, .024, '#d9c28a', n=4)
    b.kasten((.004, -.010, .026), (.008, .005, .008), '#5a4028')
    b.objekt('zahn')

    b = Bau()
    b.loft([((0, 0, 0), .034, .003, None, 0), ((.010, 0, .052), .004, .002, None, 0)], '#4fae5e', mat='Glas')
    b.objekt('scherbe')

    # Ausgezogene Hose, flach und zerknüllt. Die Farbe kommt vom Beklauten
    b = Bau()
    b.loft([((0, 0, .035), .20, .035, None), ((0, -.10, .045), .19, .04, None), ((0, -.20, .03), .18, .03, None)], '#f0f0f0', X, Z, ch=.4)
    for v in (1, -1):
        b.loft([((v * .10, -.18, .03), .095, .030, None), ((v * .15, -.38, .045), .085, .040, None), ((v * .12, -.52, .03), .075, .028, None), ((v * .19, -.74, .025), .07, .022, None)], '#e2e2e2', X, Z, ch=.4)
    b.loft([((0, .005, .035), .205, .037, None), ((0, -.028, .037), .203, .039, None)], '#8a8a8a', X, Z, ch=.4)
    b.objekt('hose')

    # Regenschirme in vier Farben, offen, Griff unten bei 0
    for i, c in enumerate(('#c4283a', '#f0c24a', '#2fb8b0', '#ff5fb0')):
        b = Bau()
        b.loft([((0, 0, .02), .010, .010, None), ((0, 0, .90), .008, .008, None)], '#3a3a42', n=6)
        b.loft([((0, 0, -.02), .016, .016, None), ((0, 0, .11), .014, .014, None)], '#5a3a28', n=6)
        n = 8
        spitze = b._punkt((0, 0, .95), None)
        innen = b._punkt((0, 0, .90), None)
        a = [b._punkt((math.cos(math.tau * j / n) * .32, math.sin(math.tau * j / n) * .32, .86), None) for j in range(n)]
        e = [b._punkt((math.cos(math.tau * j / n) * .55, math.sin(math.tau * j / n) * .55, .68), None) for j in range(n)]
        m = [b._punkt((math.cos(math.tau * (j + .5) / n) * .47, math.sin(math.tau * (j + .5) / n) * .47, .73), None) for j in range(n)]
        hell, dunkel = farbe(c), tuple(x * .72 for x in farbe(c)[:3]) + (1.0,)
        for j in range(n):
            k = (j + 1) % n
            f = hell if j % 2 else dunkel
            b._flaeche([spitze, a[j], a[k]], f, 'Farbe')
            b._flaeche([a[j], e[j], m[j]], f, 'Farbe')
            b._flaeche([a[j], m[j], a[k]], f, 'Farbe')
            b._flaeche([a[k], m[j], e[k]], f, 'Farbe')
            tief = tuple(x * .45 for x in farbe(c)[:3]) + (1.0,)
            # Unterseite als eigene Fläche knapp darunter
            u = [b._punkt(Vector(b.v[q]) - Z * .008, None) for q in (a[j], e[j], m[j], a[k], e[k])]
            b._flaeche([innen, u[3], u[0]], tief, 'Farbe')
            b._flaeche([u[0], u[2], u[1]], tief, 'Farbe')
            b._flaeche([u[0], u[3], u[2]], tief, 'Farbe')
            b._flaeche([u[3], u[4], u[2]], tief, 'Farbe')
        b.objekt('regenschirm_%d' % (i + 1))
    exportieren(os.path.join(ZIEL, 'unfug.glb'))
    print('UNFUG', len(bpy.data.objects))


def clips():
    """Pflichtenheft, Kapitel 23: Name -> (Schleife, Posen), 30 Bilder je Sekunde."""
    a = {}
    mund = dict(FAEUSTE, LeftUpperArm=rot('y', -26, 'z', -29), LeftLowerArm=rot('z', -134, 'y', 49))
    zug = dict(mund, Head=rot('x', -6), Chest=rot('x', -3))
    aus = dict(FAEUSTE, Head=rot('x', -16), Neck=rot('x', -4), LeftUpperArm=rot('y', 40, 'z', -20), LeftLowerArm=rot('z', -80, 'y', 20))
    a['rauchen'] = (False, [(0, RUHE), (10, mund), (24, zug), (32, aus), (45, RUHE)])
    # Harry nickt im Stehen ein: Kopf fällt, fängt sich, sackt in die Knie, kippt fast um, schreckt hoch und schaut sich um
    def sack(vor, kopf, knie, seite=0, **k):
        t = math.radians(knie)
        return dict(dict(RUHE, Spine=rot('x', vor * .55, 'y', seite), Chest=rot('x', vor * .45, 'y', seite * .5), Neck=rot('x', kopf * .3), Head=rot('x', kopf * .7, 'y', -seite),
                         LeftUpperArm=rot('y', 78, 'x', -4 - vor * .7), RightUpperArm=rot('y', -78, 'x', -4 - vor * .7), LeftLowerArm=rot('z', -10), RightLowerArm=rot('z', 10),
                         LeftUpperLeg=rot('x', -knie, 'y', -4), RightUpperLeg=rot('x', -knie, 'y', 4), LeftLowerLeg=rot('x', knie * 2), RightLowerLeg=rot('x', knie * 2), LeftFoot=rot('x', -knie), RightFoot=rot('x', -knie),
                         _hips=(0, 0, -.82 * (1 - math.cos(t)))), **k)
    schreck = dict(LeftUpperArm=rot('y', 22, 'z', -30), RightUpperArm=rot('y', -30, 'z', 24), LeftLowerArm=rot('z', -52, 'y', -30), RightLowerArm=rot('z', 46, 'y', 34))
    a['einnicken'] = (False, [(0, RUHE), (18, sack(5, 26, 3)), (26, sack(2, 6, 1)), (48, sack(14, 44, 9, 2)), (72, sack(34, 62, 22, 5)), (94, sack(46, 68, 32, 10)), (102, sack(52, 70, 37, 14)),
                              (107, sack(-14, -20, 2, 0, **schreck)), (112, sack(-8, -8, 6, 0, **dict(schreck, Head=rot('z', 34)))), (124, sack(0, 0, 3, 0, Head=rot('z', -32, 'x', 4))), (136, sack(4, 6, 1, 0, Head=rot('z', 8, 'x', 6))), (150, RUHE)])
    rmund = dict(RUHE, RightUpperArm=rot('y', 26, 'z', 29), RightLowerArm=rot('z', 134, 'y', -49))
    a['schnippen'] = (False, [(0, rmund), (4, dict(rmund, RightUpperArm=rot('y', 22, 'z', 34), RightLowerArm=rot('z', 120, 'y', -40))),
                              (8, dict(RUHE, RightUpperArm=rot('y', 8, 'z', 62), RightLowerArm=rot('z', 18), Chest=rot('z', 6))), (12, RUHE)])
    hoch = dict(RUHE, RightUpperArm=rot('y', 40, 'z', 40), RightLowerArm=rot('y', 62, 'z', 6), Head=rot('x', 8))
    a['regenschirm'] = (False, [(0, dict(RUHE, RightUpperArm=rot('y', -10, 'z', 60), RightLowerArm=rot('z', 70))), (6, dict(RUHE, RightUpperArm=rot('y', 10, 'z', 60), RightLowerArm=rot('y', 20, 'z', 50))), (12, hoch), (15, hoch)])
    a['regenschirm_halten'] = (True, [(0, hoch), (15, dict(hoch, RightUpperArm=rot('y', 38, 'z', 41))), (30, hoch)])
    steif = dict(LeftUpperArm=rot('y', 20), RightUpperArm=rot('y', -20), LeftLowerArm=rot('y', 10), RightLowerArm=rot('y', -10), Head=rot('x', -24), Chest=rot('x', -8), LeftUpperLeg=rot('y', -6), RightUpperLeg=rot('y', 6))
    a['rasensprenger'] = (True, [(0, steif), (4, dict(steif, LeftUpperArm=rot('y', -14), RightUpperArm=rot('y', -44), LeftLowerArm=rot('y', -30), Head=rot('x', -30, 'z', 10))),
                                 (8, dict(steif, LeftUpperArm=rot('y', 44), RightUpperArm=rot('y', 14), RightLowerArm=rot('y', 30), Head=rot('x', -30, 'z', -10))), (15, steif)])
    fl = lambda l, r, b, k: dict(LeftUpperArm=rot('y', l), RightUpperArm=rot('y', -r), LeftLowerArm=rot('y', l * .6), RightLowerArm=rot('y', -r * .6),
                                 LeftUpperLeg=rot('x', b, 'y', -18), RightUpperLeg=rot('x', -b, 'y', 18), LeftLowerLeg=rot('x', 30 + b * .5), RightLowerLeg=rot('x', 30 - b * .5), Head=rot('z', k, 'x', -12))
    a['luftballon'] = (True, [(0, fl(-50, 40, 40, 20)), (4, fl(40, -50, -40, -20)), (8, fl(-40, -40, 30, 25)), (12, fl(50, 50, -30, -25)), (15, fl(-50, 40, 40, 20))])
    # Löscher unter dem linken Arm, rechts schwenkt den Schlauch
    traegt = dict(LeftUpperArm=rot('y', 62, 'z', -14), LeftLowerArm=rot('z', -78, 'y', 10), Chest=rot('x', 6))
    sch = lambda w, h: dict(traegt, RightUpperArm=rot('y', -40, 'z', 58 + w), RightLowerArm=rot('z', 30, 'y', h), Spine=rot('z', w * .4))
    a['loeschen'] = (True, [(0, sch(-22, 0)), (8, sch(0, -8)), (15, sch(22, 0)), (22, sch(0, 8)), (30, sch(-22, 0))])
    return a


def bewegungen():
    leeren()
    bpy.context.scene.render.fps = 30  # sonst rechnet Blender die Bilder mit 24 je Sekunde um
    sk = skelett('unfug_skelett', 1)
    liste = {n + ('_loop' if schleife else ''): (schleife, k) for n, (schleife, k) in clips().items()}
    animieren(sk, liste, liste)
    exportieren(os.path.join(ZIEL, 'bewegung_unfug.glb'), True)
    print('BEWEGUNG', len(liste))


if __name__ == '__main__':
    modelle()
    bewegungen()
