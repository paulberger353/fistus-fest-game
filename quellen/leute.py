"""Erzeugt die Bewegungen der Leute (Pflichtenheft, Kapitel 23): schnorren, petzen, auslachen, Rauswurf und mehr.
Aufruf: blender -b --python-exit-code 1 -P leute.py -- ORDNER"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bau import *
from figuren import rot, skelett, animieren, RUHE

ZIEL = sys.argv[sys.argv.index('--') + 1]


def schultern(hoch):
    return dict(LeftShoulder=rot('y', -hoch), RightShoulder=rot('y', hoch))


def clips():
    """Name -> (Schleife, Posen), 30 Bilder je Sekunde."""
    a = {}
    # Rechte Hand aufhalten, Schultern hoch
    bettelt = lambda h: dict(RUHE, **schultern(16), RightUpperArm=rot('y', -58, 'z', 30 + h), RightLowerArm=rot('z', 62 + h, 'y', 12), RightHand=rot('x', -80), Head=rot('x', -4, 'z', -8))
    a['schnorren'] = (False, [(0, RUHE), (9, bettelt(0)), (17, bettelt(9)), (25, bettelt(0)), (33, bettelt(9)), (38, bettelt(0)), (45, RUHE)])

    # Rechter Zeigefinger sticht dreimal nach vorn
    zurueck = dict(RUHE, RightUpperArm=rot('y', -34, 'z', 34), RightLowerArm=rot('z', 88), Chest=rot('z', -8, 'x', 3), Head=rot('x', 6))
    sticht = dict(RUHE, RightUpperArm=rot('y', -6, 'z', 78), RightLowerArm=rot('z', 8), Chest=rot('z', 10, 'x', 9), Head=rot('x', 10))
    a['beleidigen'] = (False, [(0, RUHE), (6, zurueck), (10, sticht), (14, zurueck), (18, sticht), (22, zurueck), (26, sticht), (30, sticht), (36, RUHE)])

    # Arme ausgebreitet, Kopf im Nacken, Oberkörper wippt
    groelt = lambda s: dict(RUHE, Spine=rot('y', s, 'x', -4), Chest=rot('y', s * .6, 'x', -6), Head=rot('x', -28, 'y', -s), LeftUpperArm=rot('y', -14 + s), RightUpperArm=rot('y', 14 + s),
                            LeftLowerArm=rot('y', -16, 'z', -8), RightLowerArm=rot('y', 16, 'z', 8))
    a['groelen'] = (False, [(0, RUHE), (9, groelt(8)), (22, groelt(-8)), (35, groelt(8)), (48, groelt(-8)), (62, groelt(6)), (75, RUHE)])

    # Waagerecht, Bauch nach unten, alles strampelt
    def getragen(l, arm):
        return dict(_kipp=-90, Head=rot('x', -38, 'z', arm * .3), Spine=rot('z', arm * .2),
                    LeftUpperArm=rot('y', 10, 'z', -50 + arm), RightUpperArm=rot('y', -10, 'z', 50 + arm), LeftLowerArm=rot('z', -30 + arm * .5), RightLowerArm=rot('z', 30 + arm * .5),
                    LeftUpperLeg=rot('x', l, 'y', -9), RightUpperLeg=rot('x', -l, 'y', 9), LeftLowerLeg=rot('x', 28 + l * .7), RightLowerLeg=rot('x', 28 - l * .7), LeftFoot=rot('x', 30), RightFoot=rot('x', 30))
    a['getragen_werden'] = (True, [(0, getragen(26, 24)), (7, getragen(-26, -24)), (15, getragen(26, 24)), (22, getragen(-26, -24)), (30, getragen(26, 24))])

    # Kopfüber, die Beine zappeln, ab dem Spülen bei 2,5 s schneller
    def kopfueber(l):
        return dict(_kipp=-172, Head=rot('x', 14), LeftUpperArm=rot('y', 20, 'z', -40), RightUpperArm=rot('y', -20, 'z', 40), LeftLowerArm=rot('z', -50), RightLowerArm=rot('z', 50),
                    LeftUpperLeg=rot('x', l, 'y', -12), RightUpperLeg=rot('x', -l, 'y', 12), LeftLowerLeg=rot('x', 34 + l), RightLowerLeg=rot('x', 34 - l), LeftFoot=rot('x', 24), RightFoot=rot('x', 24))
    zappeln = [(t, kopfueber(22 if i % 2 else -22)) for i, t in enumerate([*range(0, 75, 9), *range(75, 146, 5), 150])]
    a['niederlage_2'] = (False, zappeln)

    # Zwei halten je ein Bein über der Schüssel, a links, b rechts. b spült bei 2,5 s
    def entsorgt(v, ruck, spuelt=0.0):
        s, o = ('Left', 'Right') if v > 0 else ('Right', 'Left')   # innen hebt, außen hilft
        w = 1 if s == 'Left' else -1
        p = dict(RUHE, Spine=rot('x', 8), Chest=rot('x', 6), Head=rot('x', 12, 'z', w * 14))
        p[s + 'UpperArm'] = rot('y', w * (4 + ruck), 'z', -w * 62)
        p[s + 'LowerArm'] = rot('z', -w * 26, 'y', -w * 14)
        p[o + 'UpperArm'] = rot('y', -w * (4 + ruck) - w * 46 * spuelt, 'z', w * (84 - 70 * spuelt))
        p[o + 'LowerArm'] = rot('z', w * (34 - 26 * spuelt), 'y', w * 14)
        p['LeftUpperLeg'], p['RightUpperLeg'] = rot('x', -14, 'y', -8), rot('x', 12, 'y', 8)
        p['LeftLowerLeg'], p['RightLowerLeg'] = rot('x', 18), rot('x', 12)
        return p
    ruckt = [(t, 8 if i % 2 else -4) for i, t in enumerate(range(0, 151, 15))]
    a['entsorgen_2a'] = (False, [(t, entsorgt(1, r)) for t, r in ruckt])
    a['entsorgen_2b'] = (False, [(t, entsorgt(-1, r, {60: .5, 75: 1.0, 90: .6}.get(t, 0.0))) for t, r in ruckt])

    # Arme über dem Kopf, dazu rennen
    panik = lambda k: dict(LeftUpperArm=rot('y', -68 + k), RightUpperArm=rot('y', 68 + k), LeftLowerArm=rot('y', -24 - k, 'z', -14), RightLowerArm=rot('y', 24 - k, 'z', 14), Head=rot('x', -14, 'z', k), Chest=rot('z', k * .4))
    a['panik'] = (True, [(0, panik(16)), (5, panik(-16)), (10, panik(16)), (15, panik(-16)), (21, panik(16))])

    # Zieht links am Ärmel und zeigt rechts hinter sich
    petzt = lambda z: dict(RUHE, **schultern(8), LeftUpperArm=rot('y', 26, 'z', -70 + z), LeftLowerArm=rot('z', -12 - z * 2), RightUpperArm=rot('y', -14, 'z', -48), RightLowerArm=rot('y', -6), Chest=rot('z', -14, 'x', 6), Head=rot('z', 12, 'x', -6))
    a['petzen'] = (False, [(0, RUHE), (7, petzt(0)), (12, petzt(14)), (17, petzt(0)), (22, petzt(14)), (27, petzt(0)), (32, petzt(14)), (37, petzt(0)), (45, RUHE)])

    # Hände abwehrend, Kopf weggedreht
    ekel = lambda w: dict(RUHE, LeftUpperArm=rot('y', 22, 'z', -62), LeftLowerArm=rot('y', -58, 'z', -26), LeftHand=rot('y', -20), RightUpperArm=rot('y', -22, 'z', 62), RightLowerArm=rot('y', 58, 'z', 26), RightHand=rot('y', 20),
                          Head=rot('z', 48 + w, 'x', 6), Neck=rot('z', 12), Chest=rot('x', -12), Spine=rot('x', -6))
    a['angeekelt'] = (False, [(0, RUHE), (6, ekel(0)), (13, ekel(8)), (20, ekel(-4)), (28, ekel(4)), (36, RUHE)])

    # Linke Hand am Bauch, rechte zeigt, der Oberkörper wippt
    lacht = lambda v, z: dict(LeftUpperArm=rot('y', 58, 'z', -18), LeftLowerArm=rot('z', -100, 'y', 6), RightUpperArm=rot('y', -5 + v * .5, 'z', 84), RightLowerArm=rot('z', 4),
                              Spine=rot('x', v), Chest=rot('x', v * .8), Head=rot('x', z), LeftUpperLeg=rot('x', -8, 'y', -8), RightUpperLeg=rot('x', -8, 'y', 8), LeftLowerLeg=rot('x', 16), RightLowerLeg=rot('x', 16),
                              LeftFoot=rot('x', -8), RightFoot=rot('x', -8), _hips=(0, .02, -.02))
    a['auslachen'] = (True, [(0, lacht(4, -14)), (7, lacht(16, 2)), (15, lacht(6, -12)), (22, lacht(18, 4)), (30, lacht(3, -20)), (37, lacht(16, 0)), (45, lacht(6, -12)), (52, lacht(17, 3)), (60, lacht(4, -14))])

    # Beidbeinig, Fäuste oben, zwei Sprünge je Sekunde
    def sprung(hoch, knie, arm):
        return dict(LeftUpperArm=rot('y', -56 - arm), RightUpperArm=rot('y', 56 + arm), LeftLowerArm=rot('y', -28 + arm, 'z', -8), RightLowerArm=rot('y', 28 - arm, 'z', 8), Head=rot('x', -8),
                    LeftUpperLeg=rot('x', -knie, 'y', -5), RightUpperLeg=rot('x', -knie, 'y', 5), LeftLowerLeg=rot('x', 2 * knie), RightLowerLeg=rot('x', 2 * knie), LeftFoot=rot('x', -knie + hoch * 160), RightFoot=rot('x', -knie + hoch * 160),
                    _hips=(0, 0, hoch))
    a['huepfen'] = (True, [(0, sprung(-.07, 32, 0)), (4, sprung(.10, 4, 12)), (7, sprung(.18, 14, 16)), (11, sprung(.08, 4, 8)), (15, sprung(-.07, 32, 0)), (19, sprung(.10, 4, 12)), (22, sprung(.18, 14, 16)), (26, sprung(.08, 4, 8)), (30, sprung(-.07, 32, 0))])

    # 0,7 s Arme weit, greift, hält 0,6 s, wirft
    stand = dict(LeftUpperLeg=rot('x', -18, 'y', -10), LeftLowerLeg=rot('x', 22), RightUpperLeg=rot('x', 16, 'y', 10), RightLowerLeg=rot('x', 14))
    weit = dict(RUHE, **stand, LeftUpperArm=rot('y', 4, 'z', -14), RightUpperArm=rot('y', -4, 'z', 14), LeftLowerArm=rot('z', -24), RightLowerArm=rot('z', 24), Chest=rot('x', -4), Head=rot('x', 6))
    packt = dict(stand, LeftUpperArm=rot('y', 14, 'z', -72), RightUpperArm=rot('y', -14, 'z', 72), LeftLowerArm=rot('z', -42), RightLowerArm=rot('z', 42), Spine=rot('x', 14), Chest=rot('x', 8), Head=rot('x', -8), _hips=(0, -.08, -.03))
    wirft = dict(stand, LeftUpperArm=rot('y', -30, 'z', -78), RightUpperArm=rot('y', 30, 'z', 78), LeftLowerArm=rot('z', -4), RightLowerArm=rot('z', 4), Spine=rot('x', 18), Chest=rot('x', 14), Head=rot('x', -14), _hips=(0, -.12, -.03))
    a['griff_und_wurf'] = (False, [(0, RUHE), (10, weit), (17, weit), (21, packt), (39, dict(packt, Spine=rot('x', 4), Chest=rot('x', -2))), (44, wirft), (54, RUHE)])
    return a


if __name__ == '__main__':
    leeren()
    bpy.context.scene.render.fps = 30  # sonst rechnet Blender die Bilder mit 24 je Sekunde um
    sk = skelett('leute_skelett', 1)
    liste = {n + ('_loop' if schleife else ''): (schleife, k) for n, (schleife, k) in clips().items()}
    animieren(sk, liste, liste)
    exportieren(os.path.join(ZIEL, 'bewegung_leute.glb'), True)
    print('BEWEGUNG', len(liste))
