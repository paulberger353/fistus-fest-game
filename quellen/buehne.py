"""Bewegungen für die Bühne und der einfache Fistus-Kopf für die Menge im Trip.
Bewegungen: robben, vorrat_kippen, einatmen, schnaufen, pose, auf_haenden.
Aufruf: blender -b --python-exit-code 1 -P quellen/buehne.py -- modelle"""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kerle import *
from vip import haltung

KOPFDREIECKE = 420


def clips():
    a = {}
    flach = Matrix.Identity(3)

    # Bäuchlings auf den Unterarmen, abwechselnd zieht einer. s: welche Seite vorn ist, -1 bis 1
    def robbe(s, kopf):
        v, h = .5 + .5 * s, .5 - .5 * s
        def arm(seite, vorn):
            return ((.42 * seite, -.62 - .34 * vorn, -.52 + .10 * vorn), (-.18 * seite + .10 * seite * vorn, -.96, -.16))
        def bein(seite, an):
            return ((.16 * seite + .52 * seite * an, .92 - .75 * an, -.16 - .06 * an), (.04 * seite - .30 * seite * an, .97, -.10), None)
        return haltung(dict(Hips=rot('x', 82, 'y', 7 * s), Spine=rot('x', -8, 'z', 9 * s), Chest=rot('x', -14, 'z', 7 * s), Neck=rot('x', -26), Head=rot('x', -26 + kopf, 'y', -8 * s, 'z', 5 * s)),
                       dict(Left=arm(1, v), Right=arm(-1, h)), dict(Left=bein(1, h), Right=bein(-1, v)), (0, .10, -.78 + .025 * abs(s)))
    a['robben'] = (True, [(0, robbe(1, 0)), (9, robbe(0, 6)), (18, robbe(-1, 0)), (27, robbe(0, 6)), (36, robbe(1, 0))])

    # Kniet, hebt den Beutel an und schüttelt ihn mit beiden Händen vor sich aus
    knie = dict(Left=((.16, -.22, -.96), (.02, .97, -.22), None), Right=((-.16, -.22, -.96), (-.02, .97, -.22), None))
    def kippe(hoch, vor, kopf):
        return haltung(dict(Hips=rot('x', 8), Spine=rot('x', 10 + vor), Chest=rot('x', 8 + vor), Neck=rot('x', 6), Head=rot('x', 8 + kopf)),
                       dict(Left=((.30, -.66, -.70 + hoch), (-.26, -.90, .02 + hoch * .7)), Right=((-.30, -.66, -.70 + hoch), (.26, -.90, .02 + hoch * .7))), knie, (0, .04, -.44))
    a['vorrat_kippen'] = (False, [(0, kippe(.10, 0, 0)), (8, kippe(.62, -8, -14)), (14, kippe(.46, 10, 6)), (18, kippe(.60, 8, 4)), (22, kippe(.42, 12, 8)), (26, kippe(.60, 8, 4)), (30, kippe(.40, 13, 8)), (35, kippe(.56, 9, 2)), (45, kippe(.30, 6, 0))])

    # Beide holen tief Luft: erst leer, dann hebt sich alles bis über die Schultern, dann sacken sie weg
    def luft(z, arm):
        return haltung(dict(Hips=rot('x', 10 - 14 * z), Spine=rot('x', 14 - 24 * z), Chest=rot('x', 12 - 26 * z), Neck=rot('x', 8 - 18 * z), Head=rot('x', 14 - 40 * z)),
                       dict(Left=((.30 + .34 * arm, -.24 + .30 * arm, -.92 + .30 * arm), (.10 + .22 * arm, -.52 + .30 * arm, -.84)), Right=((-.30 - .34 * arm, -.24 + .30 * arm, -.92 + .30 * arm), (-.10 - .22 * arm, -.52 + .30 * arm, -.84))),
                       dict(Left=((.12, -.18 * (1 - z), -1), (.04, .22 * (1 - z), -1), flach), Right=((-.12, -.18 * (1 - z), -1), (-.04, .22 * (1 - z), -1), flach)), (0, 0, -.05 * (1 - z)))
    a['einatmen'] = (False, [(0, luft(.15, .1)), (8, luft(-.15, 0)), (30, luft(1, 1)), (37, luft(1.06, 1)), (45, luft(.7, .7))])

    # Auf den Knien, die Hände auf den Schenkeln, die Schultern pumpen
    def pumpe(z):
        return haltung(dict(Hips=rot('x', 14), Spine=rot('x', 18 - 5 * z), Chest=rot('x', 16 - 8 * z), Neck=rot('x', 10 - 6 * z), Head=rot('x', 16 - 12 * z, 'y', 4)),
                       dict(Left=((.34, -.28 - .04 * z, -.90 + .06 * z), (-.08, -.62, -.76)), Right=((-.34, -.28 - .04 * z, -.90 + .06 * z), (.08, -.62, -.76))),
                       dict(Left=((.22, -.62, -.76), (.03, .99, -.10), None), Right=((-.22, -.62, -.76), (-.03, .99, -.10), None)), (0, .16, -.52 + .012 * z))
    a['schnaufen'] = (True, [(0, pumpe(0)), (11, pumpe(1)), (15, pumpe(.95)), (30, pumpe(0)), (36, pumpe(0))])

    # Udo vor seinem Publikum: Hüfte raus, Hand an der Sonnenbrille, die andere zeigt in die Menge
    def posiere(auf, wipp):
        return haltung(dict(Hips=rot('z', 14 * auf, 'y', 9 * auf), Spine=rot('y', -10 * auf, 'z', -6 * auf), Chest=rot('x', -8 * auf, 'y', -7 * auf), Neck=rot('x', -4), Head=rot('x', -6 * auf + wipp, 'z', 16 * auf, 'y', 6 * auf)),
                       dict(Left=((.30 + .56 * auf, -.10 - .10 * auf, -.94 + .98 * auf + wipp * .01), (.06 + .86 * auf, -.34 - .08 * auf, -.92 + 1.20 * auf + wipp * .015)), Right=((-.30 - .44 * auf, -.10 - .36 * auf, -.94 + .92 * auf), (-.06 + .80 * auf, -.34 + .12 * auf, -.92 + 1.38 * auf))),
                       dict(Left=((.10 + .10 * auf, -.02 - .16 * auf, -1), (.02 + .04 * auf, .06 + .16 * auf, -1), flach), Right=((-.10 - .08 * auf, 0, -1), (-.02 - .06 * auf, .04, -1), flach)), (.05 * auf, 0, -.02 * auf))
    a['pose'] = (False, [(0, posiere(.1, 0)), (9, posiere(1, 0)), (22, posiere(1, 4)), (34, posiere(1, -2)), (46, posiere(1, 4)), (58, posiere(1, -2)), (66, posiere(.95, 2)), (75, posiere(.1, 0))])

    # Rücklings auf vielen Händen: Alles hängt ein bisschen durch
    def getragen(w):
        return haltung(dict(Hips=rot('x', -86, 'y', 5 * w), Spine=rot('x', -10 + 3 * w), Chest=rot('x', -12 - 4 * w), Neck=rot('x', -16), Head=rot('x', -22 + 6 * w, 'z', 10 * w)),
                       dict(Left=((.86, .20 + .06 * w, -.30), (.62, .24, -.62 - .12 * w)), Right=((-.86, .20 - .06 * w, -.28), (-.66, .22, -.56 + .12 * w))),
                       dict(Left=((.26, -.94, -.10 + .10 * w), (.10, -.72, -.66 - .10 * w), None), Right=((-.20, -.96, -.02 - .10 * w), (-.10, -.88, -.44 + .12 * w), None)), (0, 0, -.72 + .02 * w))
    a['auf_haenden'] = (True, [(0, getragen(1)), (10, getragen(-.4)), (20, getragen(-1)), (30, getragen(.5)), (40, getragen(1))])
    return a


def kopf_fuer_die_menge(ziel):
    """Fistus' Kopf der vierten Stufe mit wenigen Dreiecken: Zweihundert davon stehen im Trip vor der Bühne."""
    leeren()
    bpy.ops.import_scene.gltf(filepath=os.path.join(ziel, 'rausch.glb'))
    k = bpy.data.objects['kopf_stufe_4']
    for o in list(bpy.data.objects):
        if o != k:
            bpy.data.objects.remove(o)
    bpy.context.view_layer.objects.active = k
    k.select_set(True)
    k.name = 'kopf_menge'
    # Sein Gesicht steht still, er schaut nur
    k.shape_key_clear()
    # Jede Fläche hat eigene Ecken, erst verschweißt lässt sich das Netz ausdünnen
    bpy.ops.object.mode_set(mode='EDIT')
    bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.mesh.remove_doubles(threshold=.0008)
    bpy.ops.object.mode_set(mode='OBJECT')
    m = k.modifiers.new('duenn', 'DECIMATE')
    m.ratio = KOPFDREIECKE / sum(len(p.vertices) - 2 for p in k.data.polygons)
    bpy.ops.object.modifier_apply(modifier='duenn')
    exportieren(os.path.join(ziel, 'trip.glb'))
    print('KOPF', len(k.data.polygons))


if __name__ == '__main__':
    ZIEL = sys.argv[sys.argv.index('--') + 1]
    kopf_fuer_die_menge(ZIEL)
    leeren()
    bpy.context.scene.render.fps = 30
    sk = skelett('buehne_skelett', 1)
    liste = {n + ('_loop' if schleife else ''): (schleife, k) for n, (schleife, k) in clips().items()}
    animieren(sk, liste, liste)
    exportieren(os.path.join(ZIEL, 'bewegung_buehne.glb'), True)
    print('BEWEGUNG', len(liste))
