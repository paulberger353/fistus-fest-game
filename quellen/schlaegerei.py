"""Erzeugt die Bewegungen der großen Prügelei und des Kampfs gegen Albrecht (Pflichtenheft, Kapitel 15 und 23).
Aufruf: blender -b --python-exit-code 1 -P schlaegerei.py -- ORDNER"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bau import *
from figuren import rot, skelett, animieren, RUHE, FAEUSTE

ZIEL = sys.argv[sys.argv.index('--') + 1]


def schultern(hoch):
    return dict(LeftShoulder=rot('y', -hoch), RightShoulder=rot('y', hoch))


def beide(ober, unter, hand=None):
    """Gleiche Haltung für beide Arme, angegeben für den linken als (y, z, x)."""
    p = dict(LeftUpperArm=rot('y', ober[0], 'z', ober[1], 'x', ober[2]), RightUpperArm=rot('y', -ober[0], 'z', -ober[1], 'x', ober[2]),
             LeftLowerArm=rot('y', unter[0], 'z', unter[1], 'x', unter[2]), RightLowerArm=rot('y', -unter[0], 'z', -unter[1], 'x', unter[2]))
    if hand:
        p.update(LeftHand=rot('y', hand[0], 'z', hand[1], 'x', hand[2]), RightHand=rot('y', -hand[0], 'z', -hand[1], 'x', hand[2]))
    return p


def clips():
    """Name -> (Schleife, Posen), 30 Bilder je Sekunde."""
    a = {}
    # Jannik hält Kais Schienbeine vor der Brust, die Ellbogen stehen seitlich ab
    unten = lambda h: dict(RUHE, **schultern(6 + h), **beide((52 + h, -28, 0), (0, -122, 0)), Chest=rot('x', 5 + h), Head=rot('x', -6))
    unten_ = lambda h: {k: v for k, v in dict(unten(h), LeftUpperArm=rot('y', 52 + h, 'z', -28), RightUpperArm=rot('y', -52 - h, 'z', 28)).items()}
    a['huckepack_unten'] = (True, [(0, unten_(0)), (15, unten_(4)), (30, unten_(0))])

    # Kai sitzt auf den Schultern: Knie nach vorn, die eine Hand im Haar, die andere fuchtelt
    def oben(w, r):
        return dict(Spine=rot('x', 6 + w), Chest=rot('x', 6, 'z', r * .3), Head=rot('x', 8, 'z', -r * .4),
                    LeftUpperLeg=rot('x', -84, 'y', -16), RightUpperLeg=rot('x', -84, 'y', 16), LeftLowerLeg=rot('x', 82 + w), RightLowerLeg=rot('x', 82 - w), LeftFoot=rot('x', 14), RightFoot=rot('x', 14),
                    LeftUpperArm=rot('y', 58, 'z', -52), LeftLowerArm=rot('z', -34, 'y', 20), RightUpperArm=rot('y', -20 + r, 'z', 40), RightLowerArm=rot('y', 48 + r * .6, 'z', 30))
    a['huckepack_oben'] = (True, [(0, oben(0, 0)), (8, oben(3, 22)), (15, oben(0, 0)), (22, oben(-3, 26)), (30, oben(0, 0))])

    # Kai klammert sich mit beiden Händen an Janniks Gesicht fest, genau über den Augen
    zu = lambda k: dict(Spine=rot('x', 26 + k), Chest=rot('x', 20), Head=rot('x', -16, 'z', k * 2), LeftUpperLeg=rot('x', -92, 'y', -12), RightUpperLeg=rot('x', -92, 'y', 12), LeftLowerLeg=rot('x', 104), RightLowerLeg=rot('x', 104),
                        LeftUpperArm=rot('y', 62, 'z', -66), RightUpperArm=rot('y', -62, 'z', 66), LeftLowerArm=rot('z', -44, 'y', 10), RightLowerArm=rot('z', 44, 'y', -10))
    a['augen_zuhalten'] = (True, [(0, zu(0)), (5, zu(4)), (10, zu(-3)), (15, zu(3)), (20, zu(-4)), (25, zu(3)), (30, zu(0))])

    # Jannik rennt blind: Beine in vollem Lauf, die Arme tasten in die Luft
    def blind(l, arm):
        vorn, hinten = rot('x', -52), rot('x', 26)
        kv, kh = rot('x', 34), rot('x', 78)
        return dict(Spine=rot('x', 14, 'z', l * 6), Chest=rot('x', -6, 'z', l * 6), Head=rot('x', -22, 'z', -l * 14), _hips=(0, 0, .03 * abs(arm) / 14),
                    LeftUpperLeg=vorn if l > 0 else hinten, RightUpperLeg=hinten if l > 0 else vorn, LeftLowerLeg=kv if l > 0 else kh, RightLowerLeg=kh if l > 0 else kv, LeftFoot=rot('x', -10), RightFoot=rot('x', -10),
                    LeftUpperArm=rot('y', 6 + arm, 'z', -74 + arm), RightUpperArm=rot('y', -6 + arm, 'z', 74 + arm), LeftLowerArm=rot('z', -22 - arm), RightLowerArm=rot('z', 22 - arm), LeftHand=rot('y', -34), RightHand=rot('y', 34))
    a['blind_rennen'] = (True, [(0, blind(1, 14)), (5, blind(1, -4)), (10, blind(-1, -14)), (16, blind(-1, 4)), (21, blind(1, 14))])

    # Hände in die Hüften, dann senkt sich die Glatze in den Laser und bleibt unten
    huefte = beide((40, 0, 0), (0, 0, 0))
    huefte = dict(LeftUpperArm=rot('y', 40, 'x', 24), RightUpperArm=rot('y', -40, 'x', 24), LeftLowerArm=rot('y', 84, 'z', -30), RightLowerArm=rot('y', -84, 'z', 30))
    stand = dict(LeftUpperLeg=rot('y', -12), RightUpperLeg=rot('y', 12), LeftLowerLeg=rot('x', 4), RightLowerLeg=rot('x', 4))
    stolz = dict(RUHE, **stand, **huefte) if False else dict(dict(RUHE, **huefte), **stand)
    blendet = lambda k: dict(stolz, Spine=rot('x', 22), Chest=rot('x', 22), Neck=rot('x', 16), Head=rot('x', 34, 'z', k), _hips=(0, .06, -.02))
    a['glatze_blenden'] = (False, [(0, RUHE), (9, dict(stolz, Chest=rot('x', -12), Head=rot('x', -14))), (18, dict(stolz, Chest=rot('x', -14), Head=rot('x', -16))), (24, blendet(0)), (34, blendet(9)), (44, blendet(-9)), (52, blendet(4)), (60, RUHE)])

    # Tief hinunter, rechte Schulter vor, ein Fuß scharrt
    tief = lambda k: dict(LeftUpperLeg=rot('x', -62, 'y', -8), LeftLowerLeg=rot('x', 74), LeftFoot=rot('x', -14), RightUpperLeg=rot('x', 14 + k, 'y', 8), RightLowerLeg=rot('x', 44 + k), RightFoot=rot('x', 18),
                          Spine=rot('x', 28, 'z', 20), Chest=rot('x', 16, 'z', 26), Head=rot('x', -34, 'z', -36), _hips=(0, .02, -.17),
                          RightUpperArm=rot('y', -52, 'z', 34), RightLowerArm=rot('z', 118), LeftUpperArm=rot('y', 44, 'z', 26), LeftLowerArm=rot('z', -72))
    a['rammen_ansetzen'] = (False, [(0, RUHE), (7, tief(0)), (13, tief(22)), (18, tief(-6)), (24, tief(4))])
    def rammt(l):
        v, h, kv, kh = rot('x', -66), rot('x', 34), rot('x', 58), rot('x', 40)
        return dict(tief(0), LeftUpperLeg=v if l > 0 else h, RightUpperLeg=h if l > 0 else v, LeftLowerLeg=kv if l > 0 else kh, RightLowerLeg=kh if l > 0 else kv, LeftFoot=rot('x', 6), RightFoot=rot('x', 6), _hips=(0, .06, -.09))
    a['rammen'] = (True, [(0, rammt(1)), (4, dict(rammt(1), _hips=(0, .06, -.04))), (8, rammt(-1)), (12, dict(rammt(-1), _hips=(0, .06, -.04))), (15, rammt(1))])

    # Greift sich ans Tanktop und reißt es auf, bis die Arme weit auseinander stehen
    greift = dict(RUHE, **schultern(8), Chest=rot('x', 14), Spine=rot('x', 6), Head=rot('x', 20), LeftUpperArm=rot('y', 56, 'z', -46), RightUpperArm=rot('y', -56, 'z', 46), LeftLowerArm=rot('z', -112, 'y', -14), RightLowerArm=rot('z', 112, 'y', 14))
    zieht = dict(greift, Chest=rot('x', 20), LeftLowerArm=rot('z', -100, 'y', -10), RightLowerArm=rot('z', 100, 'y', 10))
    offen = dict(RUHE, Chest=rot('x', -20), Spine=rot('x', -10), Head=rot('x', -30), LeftUpperArm=rot('y', 10, 'z', 16), RightUpperArm=rot('y', -10, 'z', -16), LeftLowerArm=rot('z', -30, 'y', -22), RightLowerArm=rot('z', 30, 'y', 22),
                 LeftUpperLeg=rot('x', -14, 'y', -12), LeftLowerLeg=rot('x', 22), RightUpperLeg=rot('x', -14, 'y', 12), RightLowerLeg=rot('x', 22), _hips=(0, 0, -.03))
    a['shirt_reissen'] = (False, [(0, RUHE), (7, greift), (14, zieht), (18, offen), (25, dict(offen, Head=rot('x', -34, 'z', 6))), (30, RUHE)])

    # Beide Hände vor dem Gesicht, die Schultern zucken
    heult = lambda z: dict(RUHE, **schultern(10 + z), Spine=rot('x', 14 + z * .5), Chest=rot('x', 14 + z), Head=rot('x', 26 - z), Neck=rot('x', 8), LeftUpperArm=rot('y', 40, 'z', -58), RightUpperArm=rot('y', -40, 'z', 58),
                           LeftLowerArm=rot('z', -112, 'y', -42), RightLowerArm=rot('z', 112, 'y', 42), LeftUpperLeg=rot('x', -10, 'y', -8), RightUpperLeg=rot('x', -10, 'y', 8), LeftLowerLeg=rot('x', 20), RightLowerLeg=rot('x', 20), _hips=(0, 0, -.02))
    a['schluchzen'] = (True, [(0, heult(0)), (4, heult(8)), (8, heult(1)), (12, heult(9)), (16, heult(0)), (22, heult(2)), (28, heult(10)), (32, heult(1)), (37, heult(8)), (45, heult(0))])

    # Blind im Kreis: ausgestreckte Arme, Kopf im Nacken, stampft
    def wild(l):
        return dict(LeftUpperArm=rot('y', -4 + l * 8, 'z', -12), RightUpperArm=rot('y', 4 + l * 8, 'z', 12), LeftLowerArm=rot('z', -14), RightLowerArm=rot('z', 14), Chest=rot('x', -8, 'z', l * 12), Spine=rot('x', 6), Head=rot('x', -30, 'z', l * 18),
                    LeftUpperLeg=rot('x', -40 if l > 0 else 4, 'y', -12), LeftLowerLeg=rot('x', 52 if l > 0 else 8), RightUpperLeg=rot('x', 4 if l > 0 else -40, 'y', 12), RightLowerLeg=rot('x', 8 if l > 0 else 52))
    a['blind_dreschen'] = (True, [(0, wild(1)), (7, wild(-1)), (14, wild(1))])

    # Zuschauer: klopft dem Sieger auf die Schulter
    klopft = lambda z: dict(RUHE, RightUpperArm=rot('y', -8, 'z', 72), RightLowerArm=rot('y', 14 + z, 'z', 10), Chest=rot('z', 12), Head=rot('x', -6))
    a['schulterklopfen'] = (False, [(0, RUHE), (7, klopft(-18)), (11, klopft(12)), (16, klopft(-18)), (20, klopft(12)), (25, klopft(-18)), (29, klopft(12)), (36, RUHE)])

    # Niederlage im Club: Er steckt kopfüber in der Schüssel (das Spiel dreht ihn um), stemmt sich an den Rand und strampelt
    def strampelt(l, r, w):
        return dict(LeftUpperLeg=rot('x', l, 'y', -16), RightUpperLeg=rot('x', r, 'y', 16), LeftLowerLeg=rot('x', 30 - l * .7), RightLowerLeg=rot('x', 30 - r * .7), LeftFoot=rot('x', 24), RightFoot=rot('x', 24),
                    Spine=rot('x', 6, 'z', w), Chest=rot('x', 4, 'y', w * .5), Head=rot('x', 10), LeftUpperArm=rot('y', 24 + w, 'z', -30), RightUpperArm=rot('y', -24 + w, 'z', 30), LeftLowerArm=rot('y', -64, 'z', -20), RightLowerArm=rot('y', 64, 'z', 20))
    a['kopfueber'] = (True, [(0, strampelt(-58, 14, 4)), (4, strampelt(-20, -34, 0)), (8, strampelt(16, -62, -5)), (12, strampelt(-40, -10, 2)), (15, strampelt(-66, 6, 6)), (19, strampelt(4, -48, -3)), (24, strampelt(-58, 14, 4))])

    # Die zwei Securitys dazu, 5 s am Stück: hochheben, eintunken, noch einmal, einer schlägt auf den Spülknopf, dann zurücktreten
    def haelt(h, tief=0):
        # h 0 bis 1: So hoch halten sie ihn gerade
        k = (1 - h) * 26
        return dict(RUHE, Spine=rot('x', 10 + k * .5), Chest=rot('x', 6 + tief), Head=rot('x', -4 + tief), LeftUpperLeg=rot('x', -k, 'y', -12), RightUpperLeg=rot('x', -k, 'y', 12), LeftLowerLeg=rot('x', k * 1.9), RightLowerLeg=rot('x', k * 1.9), LeftFoot=rot('x', -k * .9), RightFoot=rot('x', -k * .9), _hips=(0, 0, -k * .0042),
                    LeftUpperArm=rot('y', 40 - h * 16, 'z', -70), RightUpperArm=rot('y', -40 + h * 16, 'z', 70), LeftLowerArm=rot('z', -22, 'y', 8), RightLowerArm=rot('z', 22, 'y', -8))
    tunken = [(0, haelt(.8)), (10, haelt(1)), (15, haelt(0, 6)), (20, haelt(.05, 3)), (30, haelt(0, 6)), (40, haelt(0, 3)), (48, haelt(.9)), (53, haelt(1)), (58, haelt(0, 8))]
    ausholen = dict(haelt(.1), LeftUpperArm=rot('y', -58, 'z', -34), LeftLowerArm=rot('z', -40), Chest=rot('x', 2, 'z', 10), Head=rot('x', 4, 'z', 34))
    drauf = dict(haelt(0, 6), LeftUpperArm=rot('y', 44, 'z', -34), LeftLowerArm=rot('z', -6), Chest=rot('x', 12, 'z', 16), Head=rot('x', 14, 'z', 34))
    fertig = dict(RUHE, Chest=rot('x', -8), Head=rot('x', 12))
    ab = lambda n: [(92, haelt(0, 2)), (100, fertig), (108, dict(fertig, **{'LeftUpperArm': rot('y', 34, 'z', -52), 'RightUpperArm': rot('y', -34, 'z', 52), 'LeftLowerArm': rot('z', -72 - n), 'RightLowerArm': rot('z', 72 - n)}))]
    # Hände abklopfen
    klatsch = [(114 + i * 5, dict(ab(24 if i % 2 else -24)[2][1])) for i in range(3)]
    a['eintunken_rechts'] = (False, tunken + [(75, haelt(0, 3))] + ab(0) + klatsch + [(136, fertig), (156, fertig)])
    a['eintunken_links'] = (False, tunken + [(60, ausholen), (65, drauf), (74, drauf)] + ab(0) + klatsch + [(136, fertig), (156, fertig)])
    return a


if __name__ == '__main__':
    leeren()
    bpy.context.scene.render.fps = 30
    sk = skelett('schlaegerei_skelett', 1)
    liste = {n + ('_loop' if schleife else ''): (schleife, k) for n, (schleife, k) in clips().items()}
    animieren(sk, liste, liste)
    exportieren(os.path.join(ZIEL, 'bewegung_schlaegerei.glb'), True)
    print('BEWEGUNG', len(liste))
