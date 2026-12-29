"""Bewegungen für das Ende: cancan, polonaise, geschunkelt, kleben_feiern, kleben_haengen, muede, schmieren, flasche_klopfen, stolz, liegen_sofa, sofa_ruelpser.
Aufruf: blender -b --python-exit-code 1 -P quellen/party.py -- modelle"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kerle import *
from vip import haltung

FLACH = Matrix.Identity(3)


def clips():
    a = {}

    # Vier Schläge zu 15 Bildern: Knie hoch, Tritt, Knie hoch, Tritt. s: welches Bein, hoch: wie weit es oben ist, tritt: wie gestreckt
    def can(s, hoch, tritt, hopp, wackel):
        def bein(seite):
            if seite != s:
                k = .10 * (1 - hopp)
                return ((.10 * seite, -.05 - k, -1), (.03 * seite, .06 + k, -1), FLACH)
            o = (.14 * seite, -.10 - .92 * hoch, -1 + 1.12 * hoch + .22 * tritt)
            u = (.04 * seite, .10 + .10 * hoch - 1.0 * tritt * hoch, -1 + 1.36 * tritt * hoch)
            return (o, u, None)
        # Beide Fäuste raffen einen Rock, den es nicht gibt, und wedeln damit
        def arm(seite, w):
            return ((.62 * seite, -.30, -.62 + .10 * w), (.34 * seite, -.62, .52 + .34 * w))
        return haltung(dict(Hips=rot('x', -5 * hoch, 'z', 4 * s * hoch), Spine=rot('x', 3 + 4 * tritt, 'y', 3 * wackel), Chest=rot('x', -6, 'y', 5 * wackel), Neck=rot('x', -4), Head=rot('x', -8 + 6 * tritt, 'y', -9 * wackel)),
                       dict(Left=arm(1, wackel), Right=arm(-1, -wackel)), dict(Left=bein(1), Right=bein(-1)), (0, 0, -.03 + .07 * hopp))
    zug = []
    for i, (s, w) in enumerate([(1, 1), (-1, -1)]):
        b = i * 30
        zug += [(b, can(s, .05, 0, 0, -w * .3)), (b + 5, can(s, .95, 0, 1, w)), (b + 9, can(s, .9, 0, .4, w)), (b + 14, can(s, .35, 0, 0, w * .2)),
                (b + 20, can(s, 1, 1, 1, -w)), (b + 24, can(s, .92, .9, .5, -w))]
    a['cancan'] = (True, zug + [(60, zug[0][1])])

    # Hände auf den Schultern des Vordermanns, abwechselnd fliegt ein Bein zur Seite
    def zieht(s, wurf, tief):
        def bein(seite):
            if seite != s:
                return ((.08 * seite, -.10 * tief, -1), (.02 * seite, .16 * tief, -1), FLACH)
            return ((.10 * seite + .62 * wurf * seite, -.42 * wurf, -1 + .34 * wurf), (.06 * seite + .55 * wurf * seite, -.30 * wurf, -1 + .30 * wurf), None)
        return haltung(dict(Hips=rot('y', 7 * s * wurf), Spine=rot('x', 5, 'y', -5 * s * wurf), Chest=rot('x', 4, 'y', -7 * s * wurf), Neck=rot('x', -4), Head=rot('x', -10, 'y', 9 * s * wurf)),
                       dict(Left=((.16, -.96, -.14), (-.06, -.98, .10)), Right=((-.16, -.96, -.14), (.06, -.98, .10))), dict(Left=bein(1), Right=bein(-1)), (.03 * -s * wurf, 0, -.02 * tief + .03 * wurf))
    a['polonaise'] = (True, [(0, zieht(1, 0, 1)), (7, zieht(1, 1, 0)), (15, zieht(-1, 0, 1)), (22, zieht(-1, 1, 0)), (30, zieht(1, 0, 1))])

    # Die Arme liegen auf den Schultern der Nachbarn, der Rest macht nicht mehr mit
    def haengt(w):
        return haltung(dict(Hips=rot('x', 10, 'y', 6 * w), Spine=rot('x', 8, 'y', 6 * w), Chest=rot('x', 8, 'y', 5 * w), Neck=rot('x', 26, 'y', 8 * w), Head=rot('x', 30, 'y', 14 * w, 'z', 6 * w)),
                       dict(Left=((.70, -.52, .40), (.10, -.96, -.16 + .06 * w)), Right=((-.70, -.52, .40), (-.10, -.96, -.16 - .06 * w))),
                       dict(Left=((.10 + .05 * w, .10, -1), (.04 + .08 * w, .58, -.86), None), Right=((-.10 + .05 * w, .04, -1), (-.04 + .08 * w, .50, -.90), None)), (.05 * w, 0, -.08))
    a['geschunkelt'] = (True, [(0, haengt(1)), (8, haengt(.2)), (15, haengt(-1)), (23, haengt(-.2)), (30, haengt(1))])

    # Greta: Die linke Hand klebt vorn auf der Theke, sonst hält sie nichts
    klebt = ((.20, -.86, -.46), (.02, -.98, .10))
    def feiert(z, arm):
        return haltung(dict(Hips=rot('z', 6 * arm), Spine=rot('x', -4 * z, 'z', -5 * arm), Chest=rot('x', -7 * z, 'z', -6 * arm), Neck=rot('x', -5), Head=rot('x', -12 * z, 'z', 10 * arm)),
                       dict(Left=klebt, Right=((-.50, -.12, .55 + .30 * z), (-.12 - .20 * arm, -.10, .98))),
                       dict(Left=((.12, -.22 * (1 - z), -1), (.04, .30 * (1 - z), -1), FLACH), Right=((-.12, -.22 * (1 - z), -1), (-.04, .30 * (1 - z), -1), FLACH)), (0, 0, -.06 + .16 * z))
    a['kleben_feiern'] = (True, [(0, feiert(0, 1)), (7, feiert(1, .2)), (15, feiert(0, -1)), (22, feiert(1, -.2)), (30, feiert(0, 1))])
    def sackt(z):
        return haltung(dict(Hips=rot('x', 14 * z, 'z', 16 * z), Spine=rot('x', 10 * z), Chest=rot('x', 10 * z, 'y', -12 * z), Neck=rot('x', 22 * z), Head=rot('x', 34 * z, 'y', -14 * z)),
                       dict(Left=((.24, -.60 - .10 * z, -.40 + 1.10 * z), (.04, -.60, .20 + .80 * z)), Right=((-.18, -.10, -1), (-.10, -.18, -1))),
                       dict(Left=((.14, -.70 * z, -1 + .30 * z), (.05, .85 * z, -1 + .55 * z), None), Right=((-.14, -.62 * z, -1 + .24 * z), (-.12, .90 * z, -1 + .62 * z), None)), (0, -.06 * z, -.46 * z))
    a['kleben_haengen'] = (False, [(0, sackt(0)), (12, sackt(.55)), (20, sackt(1.05)), (30, sackt(1))])

    # Zum fünften Mal dasselbe Lied: Ein Arm geht noch bis zur Schulter, die Hand hängt
    def matt(z):
        return haltung(dict(Hips=rot('z', 3 * z), Spine=rot('x', 9 + z), Chest=rot('x', 10 + z, 'y', 2 * z), Neck=rot('x', 6), Head=rot('x', 8 + 2 * z, 'y', 15)),
                       dict(Left=((.22, -.06, -.98), (.10, -.14, -.98)), Right=((-.62, -.44, -.12 + .10 * z), (-.30, -.60, .52 + .14 * z))),
                       dict(Left=((.12, -.03, -1), (.03, .08, -1), FLACH), Right=((-.10, -.08, -1), (-.04, .14, -1), FLACH)), (.015 * z, 0, -.02))
    p = matt(1); p['RightHand'] = rot('x', 0, 'y', 55)
    q = matt(-1); q['RightHand'] = rot('x', 0, 'y', 70)
    a['muede'] = (True, [(0, p), (38, q), (75, p)])

    # Arbeit an der Wand: rechts die Flasche auf Augenhöhe, links hält er sich an der Wand, er drückt und schwankt
    def malt(s, h):
        return haltung(dict(Hips=rot('z', 4 * s), Spine=rot('x', -3 + 2 * h, 'y', 4 * s), Chest=rot('x', -6 + 2 * h, 'y', 5 * s, 'z', -7), Neck=rot('x', -6), Head=rot('x', -12 + 5 * h, 'z', -10, 'y', 8 * s)),
                       dict(Left=((.42, -.74, -.10), (.10, -.86, .40)), Right=((-.44, -.80, .12 + .14 * h), (.02 + .10 * s, -.80, .60 + .10 * h))),
                       dict(Left=((.16, -.06 - .08 * max(s, 0), -1), (.03, .10, -1), FLACH), Right=((-.16, -.06 + .08 * min(s, 0), -1), (-.03, .10, -1), FLACH)), (.03 * s, 0, -.02))
    a['schmieren'] = (True, [(0, malt(-1, 0)), (9, malt(-.2, 1)), (18, malt(1, .2)), (27, malt(.3, -.8)), (36, malt(-1, 0))])

    # Flasche schütteln und mit dem Handballen auf den Boden hauen, weil nichts mehr kommt
    def klopf(z):
        return haltung(dict(Spine=rot('x', 8), Chest=rot('x', 10), Neck=rot('x', 8), Head=rot('x', 14)),
                       dict(Left=((.40, -.50, -.72 + .30 * z), (-.42, -.80, .30 + .50 * z)), Right=((-.34, -.50, -.78), (.20, -.92, .16))),
                       dict(Left=((.13, -.04, -1), (.03, .08, -1), FLACH), Right=((-.13, -.04, -1), (-.03, .08, -1), FLACH)), (0, 0, -.01))
    a['flasche_klopfen'] = (False, [(0, klopf(.4)), (5, klopf(1)), (9, klopf(-.4)), (14, klopf(1)), (18, klopf(-.4)), (23, klopf(1)), (27, klopf(-.4)), (32, klopf(.3))])

    # Zwei Schritte zurück, Hände in die Hüften, stolz den Kopf schief
    def stolz(z):
        return haltung(dict(Hips=rot('z', 5), Spine=rot('x', -5 * z), Chest=rot('x', -9 * z), Neck=rot('x', -4), Head=rot('x', -7 * z + 5, 'y', 11 * z)),
                       dict(Left=((.80, .12, -.58), (-.46, -.52, -.52)), Right=((-.80, .12, -.58), (.46, -.52, -.52))),
                       dict(Left=((.20, -.02, -1), (.06, .06, -1), FLACH), Right=((-.16, 0, -1), (-.04, .04, -1), FLACH)), (0, 0, -.01))
    a['stolz'] = (True, [(0, stolz(1)), (22, stolz(.6)), (45, stolz(1))])

    # Hauptmenü: völlig weggetreten auf dem Rücken, der rechte Arm hängt über die Sofakante, der Kopf rollt zur Seite. Gebaut im Stehen, hinten ist unten
    def liegt(z):
        return haltung(dict(Spine=rot('x', 5 + 7 * z), Chest=rot('x', 5 + 10 * z), Neck=rot('x', 10 + 6 * z, 'z', -14), Head=rot('x', 6 + 10 * z, 'z', -38, 'y', -6)),
                       dict(Left=((.50, -.20 - .06 * z, -.84), (-.66, -.44, -.36)), Right=((-.86, .42, -.18 - .10 * z), (-.10, .96, -.12))),
                       dict(Left=((.22, -.62, -.72), (.10, .62, -.78), None), Right=((-.20, -.04, -.98), (-.06, .06, -.98), None)))
    a['liegen_sofa'] = (True, [(0, liegt(0)), (30, liegt(0))])
    a['sofa_ruelpser'] = (False, [(0, liegt(0)), (4, liegt(1)), (7, liegt(.6)), (18, liegt(0))])
    return a


if __name__ == '__main__':
    ZIEL = sys.argv[sys.argv.index('--') + 1]
    leeren()
    bpy.context.scene.render.fps = 30
    sk = skelett('party_skelett', 1)
    liste = {n + ('_loop' if schleife else ''): (schleife, k) for n, (schleife, k) in clips().items()}
    animieren(sk, liste, liste)
    exportieren(os.path.join(ZIEL, 'bewegung_party.glb'), True)
    print('BEWEGUNG', len(liste))
