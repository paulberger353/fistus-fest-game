"""Erzeugt die Haltungen vor dem Club (Pflichtenheft, Kapitel 14 und 23): Art der Gäste, Feuertonne, Kälte, Eisbeutel.
Aufruf: blender -b --python-exit-code 1 -P platzleute.py -- ORDNER"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bau import *
from figuren import rot, skelett, animieren, RUHE
from leute import schultern

ZIEL = sys.argv[sys.argv.index('--') + 1]


def clips():
    """Name -> (Schleife, Posen), 30 Bilder je Sekunde. Alles Schleifen, die Nähte liegen auf gleichen Posen."""
    a = {}
    # Schläger: Beine weit, Arme ab vom Körper, Brust raus, Kinn runter
    breit = lambda s, k: dict(LeftUpperLeg=rot('y', -15 + s, 'x', -3), RightUpperLeg=rot('y', 15 + s, 'x', -3), LeftLowerLeg=rot('x', 5), RightLowerLeg=rot('x', 5), LeftFoot=rot('y', 10, 'x', -2), RightFoot=rot('y', -10, 'x', -2),
                              LeftUpperArm=rot('y', 56, 'x', -6), RightUpperArm=rot('y', -56, 'x', -6), LeftLowerArm=rot('y', 16, 'z', -34), RightLowerArm=rot('y', -16, 'z', 34),
                              Spine=rot('x', -4, 'y', -s), Chest=rot('x', -7), Head=rot('x', 13, 'z', k), _hips=(s * .006, 0, -.030))
    a['breitbeinig'] = (True, [(0, breit(0, 0)), (24, breit(3, -10)), (48, breit(3, -14)), (72, breit(-3, 12)), (96, breit(-3, 6)), (120, breit(0, 0))])

    # Ängstliche: Schultern an den Ohren, Hände vor dem Bauch, Knie zusammen, der Blick springt
    bang = lambda k, z, h: dict(schultern(17 + h), LeftUpperArm=rot('y', 72, 'z', -20), RightUpperArm=rot('y', -72, 'z', 20), LeftLowerArm=rot('z', -96, 'y', -4), RightLowerArm=rot('z', 92, 'y', 4),
                                Spine=rot('x', 8), Chest=rot('x', 7), Neck=rot('x', 8), Head=rot('z', k, 'x', z), LeftUpperLeg=rot('y', 3, 'x', -7), RightUpperLeg=rot('y', -3, 'x', -7), LeftLowerLeg=rot('x', 13, 'y', 3), RightLowerLeg=rot('x', 13, 'y', -3),
                                LeftFoot=rot('x', -6), RightFoot=rot('x', -6), _hips=(0, .01, -.012))
    a['aengstlich'] = (True, [(0, bang(0, -4, 0)), (14, bang(0, -4, 1)), (18, bang(34, -6, 5)), (38, bang(32, -4, 3)), (43, bang(-36, -6, 6)), (66, bang(-34, -4, 3)), (72, bang(-6, 14, 0)), (92, bang(-4, 14, 0)), (100, bang(0, -4, 0))])

    # Feuertonne: Handflächen zur Glut, dann aneinander reiben
    warm = lambda v, k: dict(RUHE, Spine=rot('x', 7), Chest=rot('x', 6), Head=rot('x', 12, 'z', k), LeftUpperArm=rot('y', 36, 'z', -66 + v), RightUpperArm=rot('y', -36, 'z', 66 - v), LeftLowerArm=rot('z', -20), RightLowerArm=rot('z', 20), LeftHand=rot('y', -40), RightHand=rot('y', 40))
    reibt = lambda d: dict(RUHE, **schultern(8), Spine=rot('x', 5), Chest=rot('x', 5), Head=rot('x', 14), LeftUpperArm=rot('y', 52, 'z', -44), RightUpperArm=rot('y', -52, 'z', 44), LeftLowerArm=rot('z', -84 + d, 'y', -8), RightLowerArm=rot('z', 84 + d, 'y', 8))
    a['haende_waermen'] = (True, [(0, warm(0, 0)), (30, warm(5, 10)), (58, warm(0, -8)), (68, reibt(5)), (72, reibt(-5)), (76, reibt(5)), (80, reibt(-5)), (84, reibt(5)), (88, reibt(-5)), (100, warm(0, 0))])

    # Getränk halten: nur der linke Arm zählt, der Unterarm liegt waagerecht, die Hand hält die Flasche fast senkrecht
    haelt = lambda h: dict(RUHE, LeftUpperArm=rot('y', 68, 'z', -12), LeftLowerArm=rot('z', -82 + h, 'y', -4), LeftHand=rot('x', -16, 'y', -15, 'z', -28))
    a['halten'] = (True, [(0, haelt(0)), (45, haelt(3)), (90, haelt(0))])

    # Handy: rechts vor der Brust, zum Gesicht gekippt, der Kopf hängt darüber, der Daumen wischt
    tippt = lambda d, k: dict(RUHE, RightUpperArm=rot('y', -60, 'z', 30), RightLowerArm=rot('z', 100, 'y', -14), RightHand=rot('z', -25, 'y', d), Neck=rot('x', 8), Head=rot('x', 20, 'z', k), Chest=rot('x', 3))
    a['handy'] = (True, [(0, tippt(0, -6)), (12, tippt(5, -6)), (20, tippt(-2, -7)), (40, tippt(4, -5)), (48, tippt(-2, -6)), (74, tippt(3, -6)), (90, tippt(0, -6))])

    # Jannik: die Faust in der anderen Hand, zweimal drücken, dann den Nacken nach beiden Seiten
    faust = lambda d, k: dict(RUHE, **schultern(4), LeftUpperArm=rot('y', 50, 'z', -52), RightUpperArm=rot('y', -50, 'z', 52), LeftLowerArm=rot('z', -94 - d, 'y', -2), RightLowerArm=rot('z', 94 + d, 'y', 2), Spine=rot('x', 3), Chest=rot('x', 4), Head=rot('x', 8, 'y', k))
    a['knoechel'] = (True, [(0, faust(-8, 0)), (8, faust(6, 0)), (13, faust(0, 0)), (17, faust(8, 0)), (24, faust(4, 0)), (31, faust(4, 20)), (36, faust(4, 20)), (44, faust(4, -20)), (49, faust(4, -20)), (56, faust(-8, 0))])

    # Komm her: Unterarm hoch, die Hand klappt dreimal zu ihm hin
    lockt = lambda h: dict(RUHE, RightUpperArm=rot('y', -50, 'z', 40), RightLowerArm=rot('y', 62, 'z', 54), RightHand=rot('y', h), LeftUpperArm=rot('y', 62, 'z', -10), LeftLowerArm=rot('z', -30), Chest=rot('x', -4), Head=rot('x', -5, 'y', -6))
    a['heranwinken'] = (True, [(0, lockt(-10)), (7, lockt(58)), (14, lockt(-8)), (21, lockt(58)), (28, lockt(-8)), (35, lockt(60)), (48, lockt(0))])

    # Frieren: Arme um den Körper, von einem Bein aufs andere
    kalt = lambda s, h: dict(schultern(12), LeftUpperArm=rot('y', 58, 'z', -46), RightUpperArm=rot('y', -58, 'z', 46), LeftLowerArm=rot('z', -112, 'y', -14), RightLowerArm=rot('z', 112, 'y', 14), Spine=rot('x', 8, 'y', s * 3), Chest=rot('x', 6), Head=rot('x', 8, 'y', -s * 3),
                             LeftUpperLeg=rot('x', -22 if s > 0 else 0, 'y', -4), LeftLowerLeg=rot('x', 38 if s > 0 else 0), RightUpperLeg=rot('x', -22 if s < 0 else 0, 'y', 4), RightLowerLeg=rot('x', 38 if s < 0 else 0), _hips=(-s * .035, 0, h))
    a['frieren'] = (True, [(0, kalt(0, 0)), (5, kalt(1, .012)), (10, kalt(0, 0)), (15, kalt(-1, .012)), (20, kalt(0, 0)), (25, kalt(1, .012)), (30, kalt(0, 0)), (35, kalt(-1, .012)), (40, kalt(0, 0)), (70, kalt(0, .002)), (80, kalt(0, 0))])

    # Eisbeutel an der Schläfe, der Kopf kippt dagegen
    eis = lambda k: dict(RUHE, RightUpperArm=rot('y', 20, 'z', 60), RightLowerArm=rot('y', 60, 'z', 140), RightHand=rot('y', 14), Head=rot('y', 16 + k, 'x', 10), Neck=rot('y', 5), Spine=rot('x', 9), Chest=rot('x', 6), LeftUpperArm=rot('y', 66, 'z', -14), LeftLowerArm=rot('z', -70))
    a['eisbeutel'] = (True, [(0, eis(0)), (40, eis(4)), (52, eis(-3)), (60, eis(3)), (90, eis(0))])

    # Nach oben zum Dach oder zum Neonschild gucken und hinzeigen
    zeigt = lambda h, k: dict(RUHE, RightUpperArm=rot('y', 30 + h, 'z', 58), RightLowerArm=rot('z', 8), Head=rot('x', -16, 'z', k), Chest=rot('x', -4, 'z', 6))
    a['zeigen'] = (True, [(0, RUHE), (40, RUHE), (50, zeigt(0, -6)), (62, zeigt(5, -6)), (74, zeigt(0, 24)), (90, zeigt(3, 26)), (102, RUHE), (130, RUHE)])

    # Gitarre: die linke Hand liegt am Hals, die rechte schlägt einmal an und wartet, bis es verklungen ist
    spielt = lambda h, k: dict(LeftUpperArm=rot('y', 40, 'z', -34), LeftLowerArm=rot('y', -20, 'z', -70), RightUpperArm=rot('y', -52, 'z', 26), RightLowerArm=rot('z', 74, 'y', 6 + h), RightHand=rot('y', h),
                               LeftUpperLeg=rot('y', -5), RightUpperLeg=rot('y', 5, 'x', -10), RightLowerLeg=rot('x', 16), Spine=rot('x', 5, 'y', k * .3), Head=rot('x', 14, 'y', k))
    a['gitarre'] = (True, [(0, spielt(-22, 0)), (5, spielt(20, 4)), (24, spielt(14, 9)), (60, spielt(-6, -8)), (92, spielt(-24, 5)), (105, spielt(-22, 0))])
    # Bio-Bernd: Zeigefinger hoch, die andere Hand kreist dazu
    from math import sin, cos, pi
    lehrt = lambda w, k: dict(RUHE, RightUpperArm=rot('y', -28 + 4 * sin(w * 2), 'z', 40), RightLowerArm=rot('y', 96, 'z', 24), RightHand=rot('y', 10 * sin(w * 2)), LeftUpperArm=rot('y', 52 + 8 * sin(w), 'z', -36 + 8 * cos(w)), LeftLowerArm=rot('z', -62 + 14 * cos(w), 'y', 10 * sin(w)),
                              LeftHand=rot('x', 40), Head=rot('x', -8 + 5 * sin(w * 2), 'z', k), Chest=rot('x', -5, 'z', 4 * sin(w)), Spine=rot('y', 2 * sin(w)))
    a['vortrag'] = (True, [(i * 10, lehrt(i * pi / 3, [0, 10, 14, 0, -12, -10, 0][i])) for i in range(7)])

    # Schreck: Beide Hände fliegen vor den Mund, er weicht mit dem Oberkörper zurück und schüttelt dann den Kopf
    schreck = lambda k, z: dict(schultern(14), LeftUpperArm=rot('y', -6, 'z', -40), RightUpperArm=rot('y', 6, 'z', 40), LeftLowerArm=rot('z', -126, 'y', 46), RightLowerArm=rot('z', 126, 'y', -46), Spine=rot('x', -7), Chest=rot('x', -5), Head=rot('x', z, 'z', k),
                                LeftUpperLeg=rot('y', -3, 'x', -9), RightUpperLeg=rot('y', 3, 'x', -9), LeftLowerLeg=rot('x', 16), RightLowerLeg=rot('x', 16), _hips=(0, .03, -.02))
    a['erschrecken'] = (True, [(0, schreck(0, 2)), (8, schreck(0, 6)), (14, schreck(16, 8)), (20, schreck(-16, 8)), (26, schreck(14, 8)), (32, schreck(-10, 8)), (40, schreck(0, 4)), (60, schreck(0, 2))])

    # Streit: fuchtelt mit beiden Händen, bei 1,2 s stößt er den anderen
    ficht = lambda l, r, k: dict(RUHE, LeftUpperArm=rot('y', 40 - l, 'z', -44), LeftLowerArm=rot('z', -40, 'y', -l), RightUpperArm=rot('y', -40 + r, 'z', 44), RightLowerArm=rot('z', 40, 'y', r), Spine=rot('x', 8, 'z', k * .4), Chest=rot('x', 5, 'z', k * .4), Head=rot('x', -4, 'y', k),
                                 LeftUpperLeg=rot('y', -9), RightUpperLeg=rot('y', 9))
    holt = dict(ficht(0, 0, 0), LeftUpperArm=rot('y', 58, 'z', -8), RightUpperArm=rot('y', -58, 'z', 8), LeftLowerArm=rot('z', -112), RightLowerArm=rot('z', 112), Spine=rot('x', -5), Chest=rot('x', -4))
    stoss = dict(ficht(0, 0, 0), LeftUpperArm=rot('y', -12, 'z', -72), RightUpperArm=rot('y', 12, 'z', 72), LeftLowerArm=rot('z', -8), RightLowerArm=rot('z', 8), LeftHand=rot('y', 60), RightHand=rot('y', -60), Spine=rot('x', 16), Chest=rot('x', 10), _hips=(0, -.07, -.02))
    a['streiten'] = (True, [(0, ficht(46, 0, 8)), (8, ficht(4, 40, -8)), (16, ficht(44, 8, 6)), (24, ficht(10, 48, -6)), (31, holt), (36, stoss), (41, stoss), (50, ficht(20, 20, 0)), (60, ficht(46, 0, 8))])

    # Kai kniet und umschlingt mit beiden Armen das Bein vor sich, der Kopf liegt daran und ruckelt mit
    haengt = lambda z, k: dict(LeftUpperArm=rot('y', 26, 'z', -62 + z), RightUpperArm=rot('y', -40, 'z', 62 - z), LeftLowerArm=rot('z', -76, 'y', 8), RightLowerArm=rot('z', 76, 'y', -8), Spine=rot('x', 15 + z * .5), Chest=rot('x', 13), Neck=rot('x', -6), Head=rot('x', -8, 'y', 20 + k, 'z', 12),
                               LeftUpperLeg=rot('x', -34, 'y', -12), RightUpperLeg=rot('x', -20, 'y', 12), LeftLowerLeg=rot('x', 118), RightLowerLeg=rot('x', 112), LeftFoot=rot('x', 40), RightFoot=rot('x', 40), _hips=(0, .16, -.46 + z * .002))
    a['bein_klammern'] = (True, [(0, haengt(0, 0)), (7, haengt(7, 6)), (15, haengt(-3, -5)), (22, haengt(6, 4)), (30, haengt(0, 0))])

    # Aufwachen im umgekippten Dixi: Er hängt rücklings aus der Tür, die Beine klemmen drinnen, die Arme liegen, wie sie gefallen sind
    klemmt = lambda h: dict(_kipp=90, _hips=(0, 1.05, -.80), Spine=rot('x', -4), Chest=rot('x', -3 + h), Neck=rot('x', -8), Head=rot('x', -10, 'z', 34), LeftUpperArm=rot('y', -38, 'x', 6), LeftLowerArm=rot('y', -58), LeftHand=rot('x', 30), RightUpperArm=rot('y', 14, 'x', 6), RightLowerArm=rot('y', 26),
                            LeftUpperLeg=rot('x', -74, 'y', -12), LeftLowerLeg=rot('x', 40), RightUpperLeg=rot('x', -92, 'y', 10), RightLowerLeg=rot('x', 96), LeftFoot=rot('x', 26), RightFoot=rot('x', 18))
    a['wach_dixi'] = (True, [(0, klemmt(0)), (45, klemmt(-5)), (90, klemmt(0))])

    # Zugedeckt im Lastenrad: auf der Seite, die Beine angezogen, die Hände unter der Backe
    kauert = lambda h: dict(_kipp=88, Hips=rot('z', 46), _hips=(0, .60, -.74), Spine=rot('x', 14), Chest=rot('x', 12 + h), Neck=rot('x', -4), Head=rot('x', -12, 'z', -14), LeftUpperArm=rot('y', 40, 'z', -84), LeftLowerArm=rot('z', -122), RightUpperArm=rot('y', -40, 'z', 84), RightLowerArm=rot('z', 122),
                            LeftUpperLeg=rot('x', -98), LeftLowerLeg=rot('x', 118), RightUpperLeg=rot('x', -88), RightLowerLeg=rot('x', 124), LeftFoot=rot('x', 20), RightFoot=rot('x', 20))
    a['wach_lastenrad'] = (True, [(0, kauert(0)), (45, kauert(-6)), (90, kauert(0))])
    return a


if __name__ == '__main__':
    leeren()
    bpy.context.scene.render.fps = 30
    sk = skelett('platz_skelett', 1)
    liste = {n + '_loop': (schleife, k) for n, (schleife, k) in clips().items()}
    animieren(sk, liste, liste)
    exportieren(os.path.join(ZIEL, 'bewegung_platz.glb'), True)
    print('BEWEGUNG', len(liste))
