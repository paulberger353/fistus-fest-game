"""Erzeugt die Bewegungen der großen Prügelei und des Kampfs gegen Albrecht (Pflichtenheft, Kapitel 15 und 23).
Aufruf: blender -b --python-exit-code 1 -P schlaegerei.py -- ORDNER"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bau import *
from figuren import rot, skelett, animieren, RUHE, FAEUSTE, DECKUNG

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

    # Kopfnuss mit Satz: Knie federn, Kopf in den Nacken, dann schnellt der ganze Kerl nach vorn und landet im Ausfallschritt
    lauert = dict(FAEUSTE, Spine=rot('x', -10), Chest=rot('x', -16), Neck=rot('x', -8), Head=rot('x', -32), LeftUpperLeg=rot('x', -34, 'y', -8), LeftLowerLeg=rot('x', 58), LeftFoot=rot('x', -22), RightUpperLeg=rot('x', -18, 'y', 8), RightLowerLeg=rot('x', 56), RightFoot=rot('x', -30), _hips=(0, .08, -.12))
    stoesst = dict(LeftUpperArm=rot('y', 48, 'z', 34), LeftLowerArm=rot('z', -52), RightUpperArm=rot('y', -48, 'z', -34), RightLowerArm=rot('z', 52), Spine=rot('x', 26), Chest=rot('x', 22), Neck=rot('x', 14), Head=rot('x', 22),
                   LeftUpperLeg=rot('x', -58, 'y', -6), LeftLowerLeg=rot('x', 46), LeftFoot=rot('x', 8), RightUpperLeg=rot('x', 34, 'y', 6), RightLowerLeg=rot('x', 14), RightFoot=rot('x', 30), _hips=(0, -.10, -.08))
    a['kopfnuss_satz'] = (False, [(0, FAEUSTE), (6, lauert), (8, lauert), (11, stoesst), (14, dict(stoesst, Head=rot('x', 14), Chest=rot('x', 26))), (22, FAEUSTE)])

    # Stich mit der abgebrochenen Flasche, linke Hand: an die Hüfte ziehen, gerade nach vorn rammen, herausreißen
    zieht_auf = dict(FAEUSTE, Spine=rot('z', 14, 'x', 4), Chest=rot('z', 24), Head=rot('z', -30), LeftUpperArm=rot('y', 46, 'z', 46), LeftLowerArm=rot('z', -116, 'y', 6), LeftUpperLeg=rot('x', 16, 'y', -8), LeftLowerLeg=rot('x', 26), RightUpperLeg=rot('x', -24, 'y', 8), RightLowerLeg=rot('x', 34))
    sticht = dict(FAEUSTE, Spine=rot('z', -18, 'x', 14), Chest=rot('z', -26, 'x', 8), Head=rot('z', 34, 'x', -8), LeftUpperArm=rot('y', 16, 'z', -62), LeftLowerArm=rot('z', -4), LeftHand=rot('z', -4), RightUpperArm=rot('y', -44, 'z', -20), RightLowerArm=rot('z', 96),
                  LeftUpperLeg=rot('x', -52, 'y', -6), LeftLowerLeg=rot('x', 48), RightUpperLeg=rot('x', 30, 'y', 8), RightLowerLeg=rot('x', 16), RightFoot=rot('x', 24), _hips=(0, -.16, -.09))
    a['stich_links'] = (False, [(0, FAEUSTE), (5, zieht_auf), (8, sticht), (11, dict(sticht, LeftLowerArm=rot('z', -10, 'y', -8), LeftHand=rot('x', 26))), (18, FAEUSTE)])

    # Amoklauf: beide Hände packen zu, hoch über den Kopf, mit dem ganzen Rücken nach vorn schleudern
    packt = dict(Spine=rot('x', 24), Chest=rot('x', 16), Head=rot('x', -16), LeftUpperArm=rot('y', 26, 'z', -76), RightUpperArm=rot('y', -26, 'z', 76), LeftLowerArm=rot('z', -26), RightLowerArm=rot('z', 26), LeftUpperLeg=rot('x', -46, 'y', -8), LeftLowerLeg=rot('x', 60), RightUpperLeg=rot('x', 8, 'y', 8), RightLowerLeg=rot('x', 40), _hips=(0, -.05, -.13))
    stemmt = dict(Spine=rot('x', -16), Chest=rot('x', -20), Head=rot('x', -18), LeftUpperArm=rot('y', -66, 'z', -20), RightUpperArm=rot('y', 66, 'z', 20), LeftLowerArm=rot('y', -14, 'z', -24), RightLowerArm=rot('y', 14, 'z', 24), LeftUpperLeg=rot('x', -8, 'y', -12), LeftLowerLeg=rot('x', 16), RightUpperLeg=rot('x', -8, 'y', 12), RightLowerLeg=rot('x', 16), _hips=(0, .05, -.02))
    wirft = dict(Spine=rot('x', 34), Chest=rot('x', 28), Head=rot('x', -30), LeftUpperArm=rot('y', 8, 'z', -84), RightUpperArm=rot('y', -8, 'z', 84), LeftLowerArm=rot('z', -4), RightLowerArm=rot('z', 4), LeftUpperLeg=rot('x', -54, 'y', -8), LeftLowerLeg=rot('x', 50), RightUpperLeg=rot('x', 30, 'y', 8), RightLowerLeg=rot('x', 18), RightFoot=rot('x', 26), _hips=(0, -.16, -.10))
    a['schleudern'] = (False, [(0, FAEUSTE), (4, packt), (9, stemmt), (12, stemmt), (15, wirft), (19, dict(wirft, Head=rot('x', -22))), (26, FAEUSTE)])

    # Amoklauf: hoch in die Luft, Knie an die Brust, mit beiden Füßen auf den Boden
    duckt = dict(FAEUSTE, Spine=rot('x', 22), Chest=rot('x', 12), Head=rot('x', -20), LeftUpperLeg=rot('x', -74, 'y', -12), RightUpperLeg=rot('x', -74, 'y', 12), LeftLowerLeg=rot('x', 104), RightLowerLeg=rot('x', 104), LeftFoot=rot('x', -30), RightFoot=rot('x', -30), _hips=(0, .04, -.27))
    springt = dict(LeftUpperArm=rot('y', -58, 'z', 8), RightUpperArm=rot('y', 58, 'z', -8), LeftLowerArm=rot('y', -20, 'z', -30), RightLowerArm=rot('y', 20, 'z', 30), Chest=rot('x', -10), Head=rot('x', -18), LeftUpperLeg=rot('x', -98, 'y', -16), RightUpperLeg=rot('x', -98, 'y', 16), LeftLowerLeg=rot('x', 112), RightLowerLeg=rot('x', 112), _hips=(0, 0, .42))
    kracht = dict(duckt, LeftUpperArm=rot('y', 34, 'z', -20), RightUpperArm=rot('y', -34, 'z', 20), LeftLowerArm=rot('y', 20, 'z', -10), RightLowerArm=rot('y', -20, 'z', 10), Spine=rot('x', 30), Head=rot('x', -34), _hips=(0, .02, -.33))
    a['stampfen'] = (False, [(0, FAEUSTE), (4, duckt), (9, springt), (12, dict(springt, _hips=(0, 0, .46))), (16, kracht), (21, dict(kracht, Spine=rot('x', 24))), (30, FAEUSTE)])

    # Amoklauf: Luft holen, dann brüllt der ganze Oberkörper nach vorn und zittert
    holt = dict(LeftUpperArm=rot('y', 50, 'z', 30), RightUpperArm=rot('y', -50, 'z', -30), LeftLowerArm=rot('z', -100), RightLowerArm=rot('z', 100), Spine=rot('x', -14), Chest=rot('x', -20), Head=rot('x', -26), LeftUpperLeg=rot('y', -12), RightUpperLeg=rot('y', 12))
    def bruellt(z):
        return dict(LeftUpperArm=rot('y', 24 + z, 'z', 22), RightUpperArm=rot('y', -24 - z, 'z', -22), LeftLowerArm=rot('y', -54, 'z', -34 + z), RightLowerArm=rot('y', 54, 'z', 34 - z), Spine=rot('x', 22), Chest=rot('x', 18 + z), Neck=rot('x', -6), Head=rot('x', -30 + z, 'z', z * 1.6),
                    LeftUpperLeg=rot('x', -30, 'y', -18), RightUpperLeg=rot('x', -30, 'y', 18), LeftLowerLeg=rot('x', 48), RightLowerLeg=rot('x', 48), LeftFoot=rot('x', -18), RightFoot=rot('x', -18), _hips=(0, .03, -.11))
    a['bruellen'] = (False, [(0, FAEUSTE), (7, holt), (10, holt), (13, bruellt(0))] + [(15 + i * 2, bruellt(4 if i % 2 else -4)) for i in range(9)] + [(42, FAEUSTE)])

    # Danach: Hände auf den Knien, der Rücken pumpt
    schnauft = lambda k: dict(Spine=rot('x', 44 - k), Chest=rot('x', 22 - k), Head=rot('x', -18 + k), LeftUpperArm=rot('y', 58, 'z', -46), RightUpperArm=rot('y', -58, 'z', 46), LeftLowerArm=rot('y', 10, 'z', -10), RightLowerArm=rot('y', -10, 'z', 10),
                              LeftUpperLeg=rot('x', -40, 'y', -10), RightUpperLeg=rot('x', -40, 'y', 10), LeftLowerLeg=rot('x', 46), RightLowerLeg=rot('x', 46), LeftFoot=rot('x', -8), RightFoot=rot('x', -8), _hips=(0, .14, -.11 + k * .003))
    a['schnaufen'] = (True, [(0, schnauft(0)), (8, schnauft(9)), (16, schnauft(0)), (24, schnauft(8)), (30, schnauft(0))])

    # Zwischengegner, Klammerer: Arme um den Gegner, Kopf an der Schulter, die Beine schleifen
    klammert = lambda w: dict(Spine=rot('x', 20, 'z', w), Chest=rot('x', 14, 'z', w), Head=rot('x', -6, 'z', 30 + w), LeftUpperArm=rot('y', 4, 'z', -70), RightUpperArm=rot('y', -4, 'z', 70), LeftLowerArm=rot('z', -84, 'y', 10), RightLowerArm=rot('z', 84, 'y', -10),
                              LeftUpperLeg=rot('x', -8 + w, 'y', -12), RightUpperLeg=rot('x', 26 - w, 'y', 12), LeftLowerLeg=rot('x', 30), RightLowerLeg=rot('x', 44), LeftFoot=rot('x', 10), RightFoot=rot('x', 26), _hips=(0, .06, -.09))
    a['umklammern'] = (True, [(0, klammert(0)), (7, klammert(8)), (15, klammert(-7)), (22, klammert(6)), (30, klammert(0))])
    greift_zu = dict(Spine=rot('x', -8), Chest=rot('x', -10), Head=rot('x', -6), LeftUpperArm=rot('y', -4, 'z', -18), RightUpperArm=rot('y', 4, 'z', 18), LeftLowerArm=rot('z', -34), RightLowerArm=rot('z', 34), LeftUpperLeg=rot('x', -20, 'y', -12), RightUpperLeg=rot('x', -20, 'y', 12), LeftLowerLeg=rot('x', 38), RightLowerLeg=rot('x', 38), _hips=(0, .06, -.06))
    a['umklammern_ansetzen'] = (False, [(0, RUHE), (10, greift_zu), (16, greift_zu), (20, klammert(0)), (24, klammert(5)), (32, RUHE)])

    # Treter: einmal um die eigene Achse, das rechte Bein fegt waagerecht mit
    dreht = dict(Spine=rot('z', 34, 'x', 6), Chest=rot('z', 30), Head=rot('z', -46), LeftUpperArm=rot('y', 20, 'z', -30), RightUpperArm=rot('y', -30, 'z', -26), LeftLowerArm=rot('z', -80), RightLowerArm=rot('z', 70), LeftUpperLeg=rot('x', -26, 'y', -8), LeftLowerLeg=rot('x', 44), RightUpperLeg=rot('x', 20, 'y', 14), RightLowerLeg=rot('x', 78), _hips=(0, 0, -.10))
    fegt = dict(Spine=rot('z', -20, 'x', -22), Chest=rot('z', -24, 'x', -8), Head=rot('z', 40, 'x', 10), LeftUpperArm=rot('y', 10, 'z', 20), RightUpperArm=rot('y', -20, 'z', -40), LeftLowerArm=rot('z', -40), RightLowerArm=rot('z', 30), LeftUpperLeg=rot('x', 6, 'y', -6), LeftLowerLeg=rot('x', 12), RightUpperLeg=rot('x', -88, 'y', 20), RightLowerLeg=rot('x', 6), RightFoot=rot('x', -20), _hips=(0, .06, 0))
    a['drehtritt'] = (False, [(0, DECKUNG), (8, dreht), (13, dreht), (17, fegt), (20, dict(fegt, RightUpperLeg=rot('x', -80, 'y', -24))), (30, DECKUNG)])

    # Werfer: weit nach hinten, der Arm peitscht über den Kopf
    spannt = dict(Spine=rot('z', -22, 'x', -14), Chest=rot('z', -26, 'x', -12), Head=rot('z', 44), RightUpperArm=rot('y', 22, 'z', -46), RightLowerArm=rot('y', 60, 'z', 40), LeftUpperArm=rot('y', 6, 'z', -56), LeftLowerArm=rot('z', -12), LeftUpperLeg=rot('x', -44, 'y', -6), LeftLowerLeg=rot('x', 40), RightUpperLeg=rot('x', 14, 'y', 8), RightLowerLeg=rot('x', 26), _hips=(0, .10, -.05))
    peitscht = dict(Spine=rot('z', 22, 'x', 26), Chest=rot('z', 26, 'x', 14), Head=rot('z', -40, 'x', -16), RightUpperArm=rot('y', -10, 'z', 78), RightLowerArm=rot('y', -8, 'z', 6), LeftUpperArm=rot('y', 50, 'z', 30), LeftLowerArm=rot('z', -60), LeftUpperLeg=rot('x', -40, 'y', -6), LeftLowerLeg=rot('x', 46), RightUpperLeg=rot('x', 32, 'y', 8), RightLowerLeg=rot('x', 24), RightFoot=rot('x', 28), _hips=(0, -.12, -.09))
    a['peitschenwurf'] = (False, [(0, DECKUNG), (9, spannt), (15, spannt), (18, peitscht), (22, dict(peitscht, Spine=rot('z', 26, 'x', 32))), (30, DECKUNG)])

    # Wegläufer: rutscht geduckt heran und schlägt aus dem Lauf von unten, dann ist er schon wieder weg
    huscht = dict(Spine=rot('x', 40, 'z', -16), Chest=rot('x', 18, 'z', -18), Head=rot('x', -40, 'z', 28), RightUpperArm=rot('y', -52, 'z', -52), RightLowerArm=rot('z', 60), LeftUpperArm=rot('y', 30, 'z', -50), LeftLowerArm=rot('z', -96), LeftUpperLeg=rot('x', -78, 'y', -8), LeftLowerLeg=rot('x', 88), RightUpperLeg=rot('x', 24, 'y', 8), RightLowerLeg=rot('x', 56), RightFoot=rot('x', 30), _hips=(0, 0, -.24))
    von_unten = dict(Spine=rot('x', -14, 'z', 20), Chest=rot('x', -16, 'z', 24), Head=rot('x', -8, 'z', -34), RightUpperArm=rot('y', 26, 'z', 58), RightLowerArm=rot('y', 40, 'z', 70), LeftUpperArm=rot('y', 48, 'z', 20), LeftLowerArm=rot('z', -80), LeftUpperLeg=rot('x', -22, 'y', -8), LeftLowerLeg=rot('x', 20), RightUpperLeg=rot('x', 12, 'y', 8), RightLowerLeg=rot('x', 22), RightFoot=rot('x', 22), _hips=(0, -.08, .02))
    a['huschhieb'] = (False, [(0, DECKUNG), (7, huscht), (12, huscht), (15, von_unten), (18, von_unten), (26, DECKUNG)])

    # Er steht im Weg: Brust raus, winkt ihn mit der flachen Hand heran
    winkt = lambda w: dict(RUHE, Spine=rot('x', -8), Chest=rot('x', -10), Head=rot('x', -12 + w * .3, 'z', w), RightUpperArm=rot('y', -28, 'z', 62), RightLowerArm=rot('y', 10, 'z', 20 + w * 3), RightHand=rot('x', w * 3), LeftUpperArm=rot('y', 44, 'x', 26), LeftLowerArm=rot('y', 80, 'z', -30), LeftUpperLeg=rot('y', -14), RightUpperLeg=rot('y', 14))
    a['heranwinken'] = (True, [(0, winkt(0)), (6, winkt(12)), (12, winkt(0)), (18, winkt(12)), (26, winkt(-4)), (36, winkt(-4)), (45, winkt(0))])
    return a


if __name__ == '__main__':
    leeren()
    bpy.context.scene.render.fps = 30
    sk = skelett('schlaegerei_skelett', 1)
    liste = {n + ('_loop' if schleife else ''): (schleife, k) for n, (schleife, k) in clips().items()}
    animieren(sk, liste, liste)
    exportieren(os.path.join(ZIEL, 'bewegung_schlaegerei.glb'), True)
    print('BEWEGUNG', len(liste))
