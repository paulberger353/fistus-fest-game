"""Erzeugt alle Figuren mit Skelett und Animationen. Aufruf: blender -b --python-exit-code 1 -P figuren.py -- ZIELORDNER"""
import sys, os, math, random, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy
from mathutils import Vector, Matrix
from bau import *
from gesicht import *
import fein, charakter

ZIEL = sys.argv[sys.argv.index('--') + 1]
BPS = 30
NUR_BEWEGUNG = '--bewegung' in sys.argv  # nur modelle/bewegung_4.glb neu schreiben
NUR_GAESTE = next((a.split('=')[1:] for a in sys.argv if a.split('=')[0] == '--gaeste'), None)  # --gaeste oder --gaeste=3,11: nur modelle/gast_*.glb
NUR_NAMEN = next((a.split('=')[1:] for a in sys.argv if a.split('=')[0] == '--namen'), None)  # --namen oder --namen=winge,kai: nur die Figuren mit Namen


def skelett(name, sx):
    arm = bpy.data.armatures.new(name)
    ob = bpy.data.objects.new(name, arm)
    bpy.context.scene.collection.objects.link(ob)
    bpy.context.view_layer.objects.active = ob
    bpy.ops.object.mode_set(mode='EDIT')
    def k(n, a, b, p=None):
        e = arm.edit_bones.new(n)
        e.head, e.tail = a, b
        if p:
            e.parent = arm.edit_bones[p]
    k('Hips', (0, 0, .95), (0, 0, 1.05))
    k('Spine', (0, 0, 1.05), (0, 0, 1.18), 'Hips')
    k('Chest', (0, 0, 1.18), (0, 0, 1.32), 'Spine')
    k('UpperChest', (0, 0, 1.32), (0, 0, 1.49), 'Chest')
    k('Neck', (0, 0, 1.49), (0, 0, 1.57), 'UpperChest')
    k('Head', (0, 0, 1.57), (0, 0, 1.88), 'Neck')
    for s, v in (('Left', 1), ('Right', -1)):
        k(s + 'Shoulder', (v * .04, 0, 1.45), (v * .19 * sx, 0, 1.45), 'UpperChest')
        k(s + 'UpperArm', (v * .19 * sx, 0, 1.45), (v * (.19 * sx + .27), 0, 1.45), s + 'Shoulder')
        k(s + 'LowerArm', (v * (.19 * sx + .27), 0, 1.45), (v * (.19 * sx + .52), 0, 1.45), s + 'UpperArm')
        k(s + 'Hand', (v * (.19 * sx + .52), 0, 1.45), (v * (.19 * sx + .68), 0, 1.45), s + 'LowerArm')
        k(s + 'UpperLeg', (v * .10, 0, .93), (v * .11, 0, .50), 'Hips')
        k(s + 'LowerLeg', (v * .11, 0, .50), (v * .11, .01, .09), s + 'UpperLeg')
        k(s + 'Foot', (v * .11, .01, .09), (v * .12, -.14, .03), s + 'LowerLeg')
    bpy.ops.object.mode_set(mode='OBJECT')
    return ob


def L(**k):
    return k

RUHE = dict(LeftUpperArm=rot('y', 74, 'x', -4), RightUpperArm=rot('y', -74, 'x', -4), LeftLowerArm=rot('z', -18), RightLowerArm=rot('z', 18), LeftUpperLeg=rot('y', -4), RightUpperLeg=rot('y', 4))
DECKUNG = dict(RUHE, LeftUpperArm=rot('y', 62, 'z', -28), LeftLowerArm=rot('z', -118, 'y', -20), RightUpperArm=rot('y', -58, 'z', 22), RightLowerArm=rot('z', 122, 'y', 20),
               LeftUpperLeg=rot('x', -14, 'y', -6), LeftLowerLeg=rot('x', 18), RightUpperLeg=rot('x', 12, 'y', 8), RightLowerLeg=rot('x', 16), Spine=rot('x', 6), Head=rot('x', -4))


def animationen():
    a = {}
    a['ruhe'] = (True, [(0, RUHE), (30, dict(RUHE, Chest=rot('x', -2.5), Head=rot('x', 2), LeftUpperArm=rot('y', 72, 'x', -3), RightUpperArm=rot('y', -72, 'x', -3))), (60, RUHE)])
    hoch = lambda l, r, k: dict(LeftUpperArm=rot('y', -l), RightUpperArm=rot('y', r), LeftLowerArm=rot('y', -22, 'z', -10), RightLowerArm=rot('y', 22, 'z', 10), Head=rot('x', -14, 'y', k), Spine=rot('y', k * .5),
                                LeftUpperLeg=rot('y', -5), RightUpperLeg=rot('y', 5), _hips=(0, 0, 0))
    a['jubeln'] = (True, [(0, hoch(62, 48, 6)), (6, dict(hoch(50, 66, 0), _hips=(0, 0, .07))), (12, hoch(48, 62, -6)), (18, dict(hoch(66, 50, 0), _hips=(0, 0, .07))), (24, hoch(62, 48, 6))])
    aus = dict(DECKUNG, Spine=rot('z', -14, 'x', 4), Chest=rot('z', -16), RightUpperArm=rot('y', -40, 'z', -20), RightLowerArm=rot('z', 128, 'y', 10), Head=rot('z', 22))
    treff = dict(DECKUNG, Spine=rot('z', 16, 'x', 10), Chest=rot('z', 20, 'x', 4), RightUpperArm=rot('y', 13, 'z', 50), RightLowerArm=rot('z', 4), Head=rot('z', -30), LeftUpperArm=rot('y', 66, 'z', -10),
                 LeftUpperLeg=rot('x', -30, 'y', -6), LeftLowerLeg=rot('x', 30), RightUpperLeg=rot('x', 26, 'y', 8), RightLowerLeg=rot('x', 14), _hips=(0, -.12, -.04))
    a['titelpose'] = (False, [(0, dict(treff, LeftUpperArm=rot('y', -44, 'z', 18), LeftLowerArm=rot('y', -28), Head=rot('z', -26, 'x', -6, 'y', 8))), (10, dict(treff, LeftUpperArm=rot('y', -44, 'z', 18), LeftLowerArm=rot('y', -28), Head=rot('z', -26, 'x', -6, 'y', 8)))])
    a['schlag'] = (False, [(0, DECKUNG), (5, aus), (8, treff), (12, treff), (20, DECKUNG)])
    flug = dict(Spine=rot('x', -14), Chest=rot('x', -12), Head=rot('x', 16, 'z', 12), LeftUpperArm=rot('y', -38, 'z', -25), LeftLowerArm=rot('y', -20), RightUpperArm=rot('y', 18, 'z', 30), RightLowerArm=rot('z', 20),
                LeftUpperLeg=rot('x', -62, 'y', -14), LeftLowerLeg=rot('x', 36), RightUpperLeg=rot('x', -28, 'y', 16), RightLowerLeg=rot('x', 52), _hips=(0, .55, .12), _kipp=62)
    liegt = dict(Head=rot('z', 25), LeftUpperArm=rot('y', 28), LeftLowerArm=rot('y', -30), RightUpperArm=rot('y', -20), RightLowerArm=rot('y', 40), LeftUpperLeg=rot('y', -14), RightUpperLeg=rot('y', 10), RightLowerLeg=rot('x', 8),
                 _hips=(0, 1.05, -.83), _kipp=90)
    a['umfallen'] = (False, [(0, RUHE), (3, dict(RUHE, Head=rot('x', 24), Chest=rot('x', 12))), (9, flug), (20, liegt), (23, dict(liegt, _hips=(0, 1.08, -.79))), (26, liegt)])
    a['drohen'] = (True, [(0, dict(LeftUpperArm=rot('y', 52), RightUpperArm=rot('y', -52), LeftLowerArm=rot('y', 14, 'z', -20), RightLowerArm=rot('y', -14, 'z', 20), LeftUpperLeg=rot('y', -14), RightUpperLeg=rot('y', 14), Head=rot('x', 10))),
                          (30, dict(LeftUpperArm=rot('y', 47), RightUpperArm=rot('y', -47), LeftLowerArm=rot('y', 14, 'z', -26), RightLowerArm=rot('y', -14, 'z', 26), LeftUpperLeg=rot('y', -14), RightUpperLeg=rot('y', 14), Chest=rot('x', -5), Head=rot('x', 6))),
                          (60, dict(LeftUpperArm=rot('y', 52), RightUpperArm=rot('y', -52), LeftLowerArm=rot('y', 14, 'z', -20), RightLowerArm=rot('y', -14, 'z', 20), LeftUpperLeg=rot('y', -14), RightUpperLeg=rot('y', 14), Head=rot('x', 10)))])
    return a


# Deckung in der Ich-Sicht: Fäuste vor den Schultern, unten links und rechts im Bild
FAEUSTE = dict(LeftUpperArm=rot('x', -13, 'y', 9, 'z', -56), LeftLowerArm=rot('x', -47, 'y', -50, 'z', -41), RightUpperArm=rot('x', 2, 'y', 18, 'z', 92), RightLowerArm=rot('x', -64, 'y', 10, 'z', 5))


def eigene():
    """Selbst gebaute Clips für alle Figuren (Pflichtenheft, Kapitel 23), Name -> (Schleife, Posen)."""
    a = {}
    wippe = dict(FAEUSTE, LeftUpperArm=rot('x', -13, 'y', 11, 'z', -58), RightUpperArm=rot('x', 2, 'y', 16, 'z', 94), Chest=rot('x', -2))
    a['faeuste_hoch'] = (True, [(0, FAEUSTE), (30, wippe), (60, FAEUSTE)])
    mund = dict(FAEUSTE, LeftUpperArm=rot('y', -26, 'z', -29), LeftLowerArm=rot('z', -134, 'y', 49))
    kipp = dict(mund, Head=rot('x', -20), Neck=rot('x', -4), LeftHand=rot('x', -25))
    a['trinken'] = (False, [(0, FAEUSTE), (10, mund), (14, kipp), (36, kipp), (48, FAEUSTE)])
    a['kopfnuss'] = (False, [(0, FAEUSTE), (10, dict(FAEUSTE, Spine=rot('x', -8), Chest=rot('x', -8), Head=rot('x', -30))), (12, dict(FAEUSTE, Spine=rot('x', -8), Chest=rot('x', -8), Head=rot('x', -30))),
                             (14, dict(FAEUSTE, Spine=rot('x', 20), Chest=rot('x', 16), Head=rot('x', 28))), (17, dict(FAEUSTE, Spine=rot('x', 20), Chest=rot('x', 16), Head=rot('x', 24))), (26, FAEUSTE)])
    links = dict(FAEUSTE, Spine=rot('z', -18, 'x', 8), Chest=rot('z', -18), LeftUpperArm=rot('y', 4, 'z', -72), LeftLowerArm=rot('z', -20), RightUpperArm=rot('y', -20, 'z', -30), RightLowerArm=rot('z', 60), Head=rot('z', 24))
    rechts = dict(FAEUSTE, Spine=rot('z', 18, 'x', 8), Chest=rot('z', 18), RightUpperArm=rot('y', -4, 'z', 72), RightLowerArm=rot('z', 20), LeftUpperArm=rot('y', 20, 'z', 30), LeftLowerArm=rot('z', -60), Head=rot('z', -24))
    beide = dict(FAEUSTE, Spine=rot('x', 22), Chest=rot('x', 10), LeftUpperArm=rot('y', 8, 'z', -66), RightUpperArm=rot('y', -8, 'z', 66), LeftLowerArm=rot('z', -30), RightLowerArm=rot('z', 30), Head=rot('x', -12))
    a['raserei'] = (True, [(0, FAEUSTE), (5, rechts), (10, links), (15, links), (20, rechts), (25, beide), (30, FAEUSTE)])
    # Kotzen: krümmen, zweimal würgen, Mund am Handrücken abwischen
    bauch = dict(LeftUpperArm=rot('y', 58, 'z', -18), LeftLowerArm=rot('z', -98), RightUpperArm=rot('y', -58, 'z', 18), RightLowerArm=rot('z', 98))
    def buecke(f, kopf, **mehr):
        return dict(bauch, Spine=rot('x', 34 * f), Chest=rot('x', 24 * f), Head=rot('x', kopf), LeftUpperLeg=rot('x', -34 * f, 'y', -6), RightUpperLeg=rot('x', -34 * f, 'y', 6),
                    LeftLowerLeg=rot('x', 52 * f), RightLowerLeg=rot('x', 52 * f), LeftFoot=rot('x', -18 * f), RightFoot=rot('x', -18 * f), _hips=(0, .13 * f, -.09 * f), **mehr)
    wisch = lambda k, z: dict(RUHE, RightUpperArm=rot('y', 24, 'z', 29 + z), RightLowerArm=rot('z', 134, 'y', -49), Head=rot('z', k, 'x', 6), Spine=rot('x', 6))
    a['kotzen'] = (False, [(0, RUHE), (9, buecke(.35, 12)), (15, buecke(.2, -8)), (23, buecke(1, -14)), (30, buecke(.86, 4)), (38, buecke(1.08, -18)), (46, buecke(.88, 4)), (55, buecke(1.05, -14)), (66, buecke(.8, 10)),
                           (77, wisch(-14, -6)), (84, wisch(16, 8)), (90, wisch(-10, -6)), (96, wisch(0, 0)), (105, RUHE)])
    # Essen: zweimal zum Mund, abbeißen, kauen
    biss = dict(mund, Head=rot('x', 10), Neck=rot('x', 4))
    kaut = lambda k: dict(FAEUSTE, LeftUpperArm=rot('y', -6, 'z', -44), LeftLowerArm=rot('z', -104, 'y', 22), Head=rot('x', k))
    a['essen'] = (False, [(0, FAEUSTE), (8, mund), (11, biss), (15, dict(mund, Head=rot('x', -8))), (19, kaut(2)), (22, kaut(-4)), (25, kaut(3)), (31, mund), (34, biss), (38, dict(mund, Head=rot('x', -8))),
                          (42, kaut(2)), (45, kaut(-4)), (48, kaut(3)), (51, kaut(-3)), (60, FAEUSTE)])
    # Pille und Pilz: hineinwerfen, der Kopf ruckt zurück
    a['einwerfen'] = (False, [(0, FAEUSTE), (7, dict(mund, Head=rot('x', 4))), (10, dict(mund, LeftHand=rot('x', -30), Head=rot('x', -30), Neck=rot('x', -8))), (14, dict(kaut(-22), Neck=rot('x', -4))), (21, FAEUSTE)])
    # Kokain: Handrücken unter die Nase, daran entlang, hochrucken
    nase = lambda k, x, n: dict(FAEUSTE, LeftUpperArm=rot('y', -30, 'z', -34), LeftLowerArm=rot('z', -128, 'y', 46), LeftHand=rot('y', 40), Head=rot('z', k, 'x', x), Neck=rot('x', n))
    a['schniefen'] = (False, [(0, FAEUSTE), (8, nase(14, 16, 8)), (12, nase(14, 18, 8)), (22, nase(-16, 18, 8)), (25, nase(-6, -24, -8)), (29, nase(2, -20, -6)), (36, FAEUSTE)])
    # Bong: über den Tisch gebeugt, beide Hände am Rohr, danach Husten
    def ueber(f, kopf_, vor=0):
        return dict(RUHE, Spine=rot('x', 26 * f + vor), Chest=rot('x', 18 * f + vor), Head=rot('x', kopf_), LeftUpperArm=rot('y', 40, 'z', -58), LeftLowerArm=rot('z', -96, 'y', -10), RightUpperArm=rot('y', -40, 'z', 58), RightLowerArm=rot('z', 96, 'y', 10),
                    LeftUpperLeg=rot('x', -22 * f, 'y', -5), RightUpperLeg=rot('x', -22 * f, 'y', 5), LeftLowerLeg=rot('x', 30 * f), RightLowerLeg=rot('x', 30 * f), LeftFoot=rot('x', -8 * f), RightFoot=rot('x', -8 * f), _hips=(0, .10 * f, -.05 * f))
    a['bong'] = (False, [(0, RUHE), (10, ueber(1, 12)), (38, ueber(1.05, 16)), (44, ueber(.35, -16)), (50, ueber(.3, -10)), (53, ueber(.35, 16, 9)), (57, ueber(.3, -4)), (60, ueber(.35, 18, 10)), (64, ueber(.25, 0)), (75, RUHE)])
    # Finger in den Hals: rechter Zeigefinger, zweimal würgen, endet gekrümmt wie der Anfang des Kotzens
    hals = lambda k, r: dict(FAEUSTE, RightUpperArm=rot('y', 26, 'z', 29), RightLowerArm=rot('z', 134, 'y', -49), RightHand=rot('x', -20), Head=rot('x', k), Spine=rot('x', r), Chest=rot('x', r * .7), LeftUpperArm=rot('y', 58, 'z', -18), LeftLowerArm=rot('z', -98))
    a['finger_im_hals'] = (False, [(0, FAEUSTE), (8, hals(-10, 2)), (13, hals(-14, 0)), (16, hals(16, 16)), (20, hals(-8, 4)), (24, hals(-14, 2)), (27, hals(20, 20)), (31, hals(4, 10)), (36, hals(12, 14))])
    # Entzug: Die Arme zittern vor dem Bauch
    zitter = lambda d: dict(LeftUpperArm=rot('y', 64 + d, 'z', -24), LeftLowerArm=rot('z', -78 - 2 * d, 'y', -12 + d), LeftHand=rot('x', 3 * d), RightUpperArm=rot('y', -64 + d, 'z', 24), RightLowerArm=rot('z', 78 - 2 * d, 'y', 12 + d), RightHand=rot('x', -3 * d))
    a['zittern'] = (True, [(i * 2, zitter(0 if i in (0, 15) else (-1) ** i * (1.6 + .8 * (i % 3)))) for i in range(16)])
    # Krampf: krümmt sich ruckartig
    a['krampf'] = (False, [(0, RUHE), (4, buecke(.62, 20)), (7, buecke(.45, -6)), (11, buecke(.72, 26)), (15, buecke(.55, 4)), (24, RUHE)])
    # Winken: rechter Arm hoch
    wink = lambda w: dict(RUHE, RightUpperArm=rot('y', 42), RightLowerArm=rot('y', 34 + w), RightHand=rot('y', w * .4), Head=rot('y', w * -.12), Spine=rot('y', -3))
    a['winken'] = (True, [(0, wink(-22)), (9, wink(26)), (18, wink(-22)), (27, wink(26)), (36, wink(-22))])
    return a


def bibliothek(datei):
    """Schreibt die eigenen Clips auf das Skelett von Fistus, ohne Netz."""
    leeren()
    bpy.context.scene.render.fps = BPS
    sk = skelett('fistus_skelett', 1)
    clips = {n + ('_loop' if schleife else ''): (schleife, k) for n, (schleife, k) in eigene().items()}
    animieren(sk, clips, clips)
    exportieren(os.path.join(ZIEL, datei), True)
    print('BEWEGUNG', len(clips))


def pose(ob, p):
    for pb in ob.pose.bones:
        pb.rotation_mode = 'QUATERNION'
        M = pb.bone.matrix_local.to_3x3()
        R = p.get(pb.name, Matrix.Identity(3))
        if pb.name == 'Hips' and '_kipp' in p:
            R = rot('x', -p['_kipp']) @ R
        pb.rotation_quaternion = (M.inverted() @ R @ M).to_quaternion()
        pb.location = M.inverted() @ Vector(p.get('_hips', (0, 0, 0))) if pb.name == 'Hips' else (0, 0, 0)


def animieren(ob, auswahl, clips=None):
    ob.animation_data_create()
    for name, (schleife, keys) in (clips or animationen()).items():
        if name not in auswahl:
            continue
        akt = bpy.data.actions.new(name)
        akt.use_fake_user = True
        ob.animation_data.action = akt
        for t, p in keys:
            pose(ob, p)
            for pb in ob.pose.bones:
                pb.keyframe_insert('rotation_quaternion', frame=t)
            ob.pose.bones['Hips'].keyframe_insert('location', frame=t)
    ob.animation_data.action = None
    pose(ob, {})


def figur(name, p, anims, bauen, fein_=None, klasse=None):
    """bauen(b, p) füllt den Baukasten. fein_: Angaben für fein.objekt. anims: eigene Bewegungen in derselben Datei."""
    leeren()
    b = (klasse or Gastbau)(p)
    bauen(b, p)
    ob = fein.objekt(b, name, **(fein_ or {}))
    sk = skelett(name + '_skelett', p.get('sx', 1))
    ob.parent = sk
    mod = ob.modifiers.new('Skelett', 'ARMATURE')
    mod.object = sk
    if anims:
        animieren(sk, anims)
    exportieren(os.path.join(ZIEL, name + '.glb'), bool(anims))
    print('FIGUR', name, 'Flächen', len(b.f), 'Dreiecke', sum(len(f) - 2 for f in b.f))


# ---------- Gäste gast_01 bis gast_24 (Pflichtenheft, Kapitel 21) ----------
# Oberteile haben Alpha 0: Das Spiel malt dort die Hemdfarbe mal Vertexfarbe mal 4.

def H(f=1.0):
    """Fläche in der Hemdfarbe, f macht sie heller oder dunkler (höchstens 4)."""
    return (f / 4, f / 4, f / 4, 0.0)


def weich(z, stufen):
    """Wert zwischen Stützstellen [(z, wert oder Tupel)], weich überblendet."""
    if z <= stufen[0][0]:
        return stufen[0][1]
    for (a, va), (b, vb) in zip(stufen, stufen[1:]):
        if z <= b:
            t = (z - a) / (b - a)
            t = t * t * (3 - 2 * t)
            return tuple(p + (q - p) * t for p, q in zip(va, vb)) if isinstance(va, tuple) else va + (vb - va) * t
    return stufen[-1][1]


def rumpfgewicht(z):
    stufen = (('Hips', .97), ('Spine', 1.10), ('Chest', 1.25), ('UpperChest', 1.38))
    if z <= stufen[0][1]:
        return {'Hips': 1.0}
    for (a, za), (b, zb) in zip(stufen, stufen[1:]):
        if z <= zb:
            t = (z - za) / (zb - za)
            return {a: 1 - t, b: t}
    return {'UpperChest': 1.0}


# Halbe Breite, Tiefe nach vorn, Tiefe nach hinten je Höhe
RUMPF = {
    'm': ((.80, (.150, .108, .112)), (.95, (.154, .112, .112)), (1.06, (.150, .108, .106)), (1.18, (.160, .112, .108)), (1.33, (.186, .124, .116)), (1.43, (.188, .108, .110)), (1.472, (.172, .090, .096)), (1.51, (.092, .070, .074))),
    'f': ((.80, (.162, .108, .118)), (.93, (.164, .110, .120)), (1.08, (.130, .096, .096)), (1.19, (.140, .106, .100)), (1.31, (.162, .136, .106)), (1.42, (.168, .102, .102)), (1.470, (.150, .084, .090)), (1.51, (.080, .064, .068))),
}
# Dicke: Der Bauch steht vorn und seitlich über und hängt über den Gürtel
BAUCH = {
    'm': ((.80, (.166, .118, .128)), (.905, (.172, .124, .130)), (.925, (.202, .196, .134)), (.965, (.232, .266, .140)), (1.05, (.248, .306, .142)), (1.14, (.240, .284, .138)), (1.24, (.222, .218, .134)), (1.33, (.210, .168, .128)), (1.43, (.206, .126, .118)), (1.472, (.186, .100, .102)), (1.51, (.100, .076, .078))),
    'f': ((.80, (.196, .130, .156)), (.905, (.200, .138, .158)), (.925, (.222, .188, .158)), (.965, (.242, .254, .154)), (1.05, (.240, .282, .140)), (1.14, (.222, .246, .132)), (1.24, (.198, .194, .126)), (1.33, (.190, .180, .122)), (1.43, (.186, .122, .112)), (1.472, (.166, .094, .096)), (1.51, (.088, .070, .072))),
}
ECKEN = 16
HOEHEN = (.93, .965, 1.005, 1.05, 1.095, 1.14, 1.185, 1.23, 1.275, 1.32, 1.365, 1.41, 1.45, 1.48, 1.51)


class Gastbau(Bau):
    """Baukasten für die Gäste. p: Angaben aus GAESTE."""

    def __init__(self, p):
        super().__init__()
        self.p = p
        self.knapp = not p.get('name') and p.get('knapp', True)
        self.frau = p['wer'] == 'f'
        self.sx = {'dünn': .90, 'normal': 1.0, 'dick': 1.20}[p['bau']] * (.90 if self.frau else 1.0) * p.get('schultern', 1)
        self.glied = {'dünn': .80, 'normal': 1.0, 'dick': 1.15}[p['bau']] * (.90 if self.frau else 1.0) * p.get('mager', 1)
        self.voll = p.get('bauch', 1.0 if p['bau'] == 'dick' else 0.0)
        # Gäste aus der Nähe bekommen feinere Köpfe und Hände, die Doppelgänger in der Menge nicht
        self.c = charakter.CHARAKTER.get(p.get('name') or p['nr']) if p.get('fein') else None
        if self.c:
            self.flach = set()
        self.boss = self.c is not None

    def hand(self, v, x0, g, haut, gr, zart):
        pranke(self, v, x0, g, haut, 'offen', gr, zart=zart, ringe_=self.p.get('ringe', {}).get(v), schmutz=self.p.get('schmutz', False))

    weich = False

    def loft(self, ringe, col, u=X, v=Y, ch=0.35, n=0, mat='Farbe', unten=True, oben=True):
        """Große runde Teile der Figuren mit Namen werden feine, leicht unruhige Formen, solange weich gesetzt ist."""
        if self.weich and n == 0 and ch > 0 and len(ringe) > 1 and max(max(r[1], r[2]) for r in ringe) > .040 and all(len(r) < 6 for r in ringe):
            gross = max(max(r[1], r[2]) for r in ringe)
            weichform(self, [r[:4] for r in ringe], col, u, v, n=28 if gross > .11 else 20 if gross > .06 else 14, stufen=2, eckig=.86, unten=unten, oben=oben, rau=.0035, nr=self.p.get('nr', 1))
            return self
        return super().loft(ringe, col, u, v, ch, n, mat, unten, oben)

    def mass(self, z):
        g = 'f' if self.frau else 'm'
        a, b = weich(z, RUMPF[g]), weich(z, BAUCH[g])
        d = (.87 if self.p['bau'] == 'dünn' else 1.0) * (1 + (self.p.get('mager', 1) - 1) * weich(z, ((.80, .8), (1.12, 1.0), (1.36, .35))))
        return tuple((u + (v - u) * self.voll) * d for u, v in zip(a, b))

    def auf(self, z, w, ab=0.0):
        """Punkt auf dem Rumpf. w in Grad: 0 vorn, 90 links, 180 hinten. ab: Abstand nach außen."""
        b, vo, hi = self.mass(z)
        s, c = math.sin(math.radians(w)), math.cos(math.radians(w))
        e = lambda x: math.copysign(abs(x) ** .82, x)
        ab += self.falte(z, w) + self.koerper(z, w)
        return Vector((e(s) * (b + ab), .004 - e(c) * ((vo if c > 0 else hi) + ab), z))

    def koerper(self, z, w):
        """Was unter dem Stoff steckt: Brustkorb, Schulterblätter, Rinne am Rücken, Speckrolle, Gesäß."""
        if hasattr(self, 'profil'):
            return 0.0  # die Breiten bringen ihr eigenes Relief mit
        s, v = abs((w + 180) % 360 - 180), self.voll
        g = glocke_
        h = .0075 * g(z, 1.345, .050) * g(s, 150, 20) - .0060 * g(s, 180, 12) * sanft_((1.44 - z) / .06)
        if self.frau:
            h += .0050 * g(z, 1.300, .045) * g(s, 30, 18) - .0050 * g(z, 1.300, .045) * g(s, 0, 11)
        else:
            k = self.p.get('muskel', 1.0)
            h += (.0070 * k * g(z, 1.355, .042) * g(s, 27, 20) - .0045 * k * g(z, 1.290, .016) * g(s, 27, 26) - .0045 * g(z, 1.350, .055) * g(s, 0, 8)) * (1 - .4 * v)
        h += v * (.010 * g(z, 1.325, .040) * g(s, 32, 22) - .012 * g(z, 1.258, .016) * g(s, 40, 46) - .008 * g(z, 1.120, .016) * g(s, 122, 34) + .008 * g(z, 1.075, .030) * g(s, 110, 30) - .006 * g(z, 1.040, .024) * g(s, 0, 9))
        h += .010 * g(z, .895, .040) * g(s, 142, 26)
        return h

    def falte(self, z, w):
        """Falten im Oberteil: von der Achsel zum Bund, quer über der Hüfte, Stauchung am Saum, Mulde am Rückgrat"""
        s = abs((w + 180) % 360 - 180)
        g = glocke_
        t = max(0, min(1, (1.40 - z) / .42))
        k = weich(z, ((.93, 0), (1.0, 1.0), (1.42, 1.0), (1.48, 0))) * (1 - .5 * self.voll)
        h = 0
        for w0, w1, q in ((80, 24, .011), (100, 62, .010), (112, 152, .011)):
            h += q * g(s, w0 + (w1 - w0) * t, 10) * math.sin(math.pi * min(1, t * 1.1 + .12))
        nr = self.p['nr']
        quer = abs((z * 9 + s * .012 + nr * .37) % 1.0 - .5) * 4 - 1
        # Kleine Stauchfalten in der Taille, links und rechts verschieden
        klein = math.sin(z * 118 + w * .045 + nr * 1.7) * (.5 + .5 * math.sin(w * .071 + nr * 2.3 + z * 9))
        zug = g(z, 1.372, .040) * g(s, 78, 16) * math.sin(s * .42 + z * 60) * .0040  # Falten an der Achsel
        return k * (h + .0065 * quer * g(z, 1.06, .09) - .008 * g(s, 180, 14) + .0042 * klein * g(z, 1.03, .085) + zug)

    def lage(self, z, w):
        """Drehung mit z nach außen und y nach oben, senkrecht auf dem Rumpf."""
        q = self.auf(z, w + 4) - self.auf(z, w - 4)
        h = self.auf(z + .02, w) - self.auf(z - .02, w)
        n = q.cross(h).normalized()
        q = h.cross(n).normalized()
        return Matrix((q, n.cross(q), n)).transposed()

    def netz(self, reihen, gewichte, farben, unten=None, oben=None):
        """Geschlossener Schlauch aus Punktreihen. farben(reihe, ecke) -> Farbe."""
        n = len(reihen[0])
        idx = [[self._punkt(p, g(i) if callable(g) else g) for i, p in enumerate(r)] for r, g in zip(reihen, gewichte)]
        for i in range(len(idx) - 1):
            for j in range(n):
                k = (j + 1) % n
                self._flaeche([idx[i][j], idx[i][k], idx[i + 1][k], idx[i + 1][j]], farben(i, j), 'Farbe')
        self._flaeche(list(reversed(idx[0])), unten or farben(0, 0), 'Farbe')
        self._flaeche(list(idx[-1]), oben or farben(len(idx) - 2, 0), 'Farbe')

    def saum(self, z, ab, col, breit=.022, faden=None, gew=None, dick=.0040, nr=0):
        """Umgeschlagener Saum rund um den Rumpf mit Steppnaht darüber. ab: Abstand oder ab(z, w)."""
        n, a = 24 if self.knapp else 36, ab if callable(ab) else (lambda z, w: ab)
        g = gew or rumpfgewicht(z)
        welle = lambda i: .0035 * math.sin(math.tau * i / n * 5 + nr)
        ringe = [[self._punkt(self.auf(z + dz, i * 360 / n, a(z, i * 360 / n) + d) + Z * welle(i), g) for i in range(n)] for dz, d in ((.004, -.010), (-.001, dick * .6), (.003, dick), (breit * .86, dick), (breit, -.001))]
        for i in range(4):
            for j in range(n):
                k = (j + 1) % n
                self.t = (.40, .92, 1.03, .86)[i] * (1.02 if j % 2 else .98)
                self._flaeche([ringe[i][j], ringe[i][k], ringe[i + 1][k], ringe[i + 1][j]], col, 'Farbe')
        self.t = 1.0
        if faden is not None:
            naht(self, [self.auf(z + breit * .70, i * 10, a(z, i * 10) + dick + .0011) + Z * welle(i * n / 36) for i in range(37)], lambda q: Vector((q.x, q.y, 0)), faden, g, .012, .0022, .9)

    def rumpf(self, z0, z1, col, ab=0.0, weit=None, unten=None, oben=None):
        """Rumpfstück von z0 bis z1. col(z, w) -> Farbe, weit(z, w) -> Abstand zusätzlich."""
        grob = [z0] + [h for h in HOEHEN if z0 + .012 < h < z1 - .012] + [z1]
        # Jedes Feld des Musters ist zwei mal zwei Felder des Netzes groß
        halb = lambda a, c: c - a > .016 and not (self.knapp and a > 1.16)
        hs = [q for a, c in zip(grob, grob[1:]) for q in ((a, (a + c) / 2) if halb(a, c) else (a,))] + [z1]
        feld = [i for i, (a, c) in enumerate(zip(grob, grob[1:])) for _ in range(2 if halb(a, c) else 1)]
        n = ECKEN * 2
        wi = [(i + .5) * 360 / n - 180 for i in range(n)]
        r = lambda z, w: self.auf(z, w, ab + (weit(z, w) if weit else 0))
        idx = [[self._punkt(r(z, w), rumpfgewicht(z)) for w in wi] for z in hs]
        far = lambda i, j: col((hs[i] + hs[i + 1]) / 2, (j + 1) * 360 / n - 180, feld[i], (j + 1) // 2 % ECKEN)
        for i in range(len(hs) - 1):
            for j in range(n):
                k, z, w, c = (j + 1) % n, (hs[i] + hs[i + 1]) / 2, (j + 1) * 360 / n - 180, far(i, j)
                q = [idx[i][j], idx[i][k], idx[i + 1][k], idx[i + 1][j]]
                # Jedes Feld in zwei Dreiecke mit eigenem Ton, die Flanken der Falten dunkler oder heller
                fa = self.falte(z, w)
                t = 1 + 6 * (self.falte(z, w + 6) - self.falte(z, w - 6)) * (1 if (w + 180) % 360 > 180 else -1) + 9 * (fa - (self.falte(z - .014, w) + self.falte(z + .014, w)) / 2)
                for m, e in enumerate(((q[0], q[1], q[2]), (q[0], q[2], q[3])) if (i + j) % 2 else ((q[0], q[1], q[3]), (q[1], q[2], q[3]))):
                    self.t = max(.7, min(1.25, t)) * (1.02 if m else .98)
                    self._flaeche(list(e), c, 'Farbe')
        self.t = .5
        self._flaeche(list(reversed(idx[0])), unten or far(0, 0), 'Farbe')
        self.t = 1.0
        self._flaeche(list(idx[-1]), oben or far(len(hs) - 2, 0), 'Farbe')

    def band(self, punkte, breite, dicke, col, auf=None):
        """Flacher Streifen über den Rumpf durch Punkte (z, w[, ab])."""
        reihen, gew = [], []
        for i, q in enumerate(punkte):
            a, b = punkte[max(0, i - 1)], punkte[min(len(punkte) - 1, i + 1)]
            m = self.auf(q[0], q[1], q[2] if len(q) > 2 else 0)
            d = (self.auf(*b[:2], b[2] if len(b) > 2 else 0) - self.auf(*a[:2], a[2] if len(a) > 2 else 0)).normalized()
            n = (m - Vector((0, 0, min(m.z, 1.40)))).normalized()
            s = d.cross(n).normalized() * breite / 2
            n = s.cross(d).normalized()
            n = n if n.dot(m - Vector((0, 0, min(m.z, 1.40)))) > 0 else -n
            reihen.append([m + s + n * dicke, m - s + n * dicke, m - s - n * dicke, m + s - n * dicke])
            gew.append(rumpfgewicht(q[0]))
        self.netz(reihen, gew, lambda i, j: col)

    def linie(self, z, w0, w1, breit, col, ab=.002, n=4):
        """Waagerechter Balken als Aufdruck"""
        pts = [(z, w0 + (w1 - w0) * i / n) for i in range(n + 1)]
        for a, c in zip(pts, pts[1:]):
            strich(self, [self.auf(*a, ab), self.auf(*c, ab)], breit, self.lage(z, (a[1] + c[1]) / 2) @ Z, col, rumpfgewicht(z), 1, False)

    def schrift(self, text, z, w, hoch, breit, dick, col, ab=.002, hinten=False, luecke=.30, t=1.0):
        """Text auf den Rumpf. breit: Winkel je Buchstabe."""
        ganz = breit * len(text) + breit * luecke * (len(text) - 1)
        for i, z_ in enumerate(text):
            # Von vorn gelesen läuft der Winkel von rechts nach links (+90 ist seine linke Seite)
            w0 = w - ganz / 2 + i * breit * (1 + luecke)
            for zug in STRICHE.get(z_, []):
                pts = [(z - hoch / 2 + y * hoch, w0 + x * breit) for x, y in zug]
                fein_ = [pts[0]]
                for a, c in zip(pts, pts[1:]):
                    if abs(a[1] - c[1]) > 9:
                        fein_.append(((a[0] + c[0]) / 2, (a[1] + c[1]) / 2))
                    fein_.append(c)
                m = self.lage(z, w0 + breit / 2) @ Z
                strich(self, [self.auf(a, b_, ab) for a, b_ in fein_], dick, m, col, rumpfgewicht(z), t, False)

    def platte(self, z, w, groesse, col, dreh=0, ab=0.0, spitz=(1, 1)):
        """Flaches Teil auf dem Rumpf: Breite, Höhe, Dicke."""
        self.kasten(self.auf(z, w, ab), (groesse[0], groesse[1], groesse[2]), col, rumpfgewicht(z), rot=self.lage(z, w) @ rot('z', dreh), spitz=spitz)

    def punkt(self, z, w, r, col, n=5, ab=0.0):
        m, R, g = self.auf(z, w, ab - .002), self.lage(z, w), rumpfgewicht(z)
        o = self._punkt(m + R @ Z * .008, g)
        rand = [self._punkt(m + R @ Vector((math.cos(i * math.tau / n) * r, math.sin(i * math.tau / n) * r, 0)), g) for i in range(n)]
        for i in range(n):  # ohne Boden, der steckt im Stoff
            self._flaeche([rand[i], rand[(i + 1) % n], o], col, 'Farbe')

    def stern(self, z, r1, r2, col, ab=0.0):
        m, R, g = self.auf(z, 0, ab), self.lage(z, 0), rumpfgewicht(z)
        rand = [self._punkt(m + R @ Vector((math.sin(i * math.pi / 5) * (r2 if i % 2 else r1), math.cos(i * math.pi / 5) * (r2 if i % 2 else r1), .002)), g) for i in range(10)]
        o, u = self._punkt(m + R @ Z * .014, g), self._punkt(m - R @ Z * .004, g)
        for i in range(10):
            k = (i + 1) % 10
            self._flaeche([rand[i], rand[k], o], col, 'Farbe')
            self._flaeche([rand[k], rand[i], u], col, 'Farbe')

    def zopf(self, punkte, c, hell, band, lang, dick=.056):
        """Geflochtener Zopf durch die Punkte. Ein durchgehender Kern hält ihn beim Rennen zusammen."""
        def g(z):
            t = min(1, max(0, (1.66 - z) / lang))
            return 'Head' if t == 0 else 'UpperChest' if t == 1 else {'Head': 1 - t, 'UpperChest': t}
        n = len(punkte)
        ende = Vector(punkte[-1]) - Z * .045
        self.loft([(q, dick * (.42 - .012 * i), dick * (.36 - .010 * i), g(q[2])) for i, q in enumerate(punkte)] + [(ende, dick * .20, dick * .18, g(ende.z))], ton(c, .8))
        for i, q in enumerate(punkte):
            v = 1 if i % 2 else -1
            self.kugel(Vector(q) + X * v * .009, dick * .56, hell if i % 2 else c, g(q[2]), 8, 5, skal=(1 - .045 * i, .82 - .036 * i, 1.28), rot=rot('y', v * 30))
            strich(self, [Vector(q) + Vector((v * dick * (.42 - a * .55), -dick * (.44 - .02 * i) * (1.05 - abs(a - .5) * .4) * (-1 if self.p['nr'] == 10 else 1), dick * (.55 - a * 1.0))) for a in (.1, .5, .9)], .004, (0, 1 if self.p['nr'] == 10 else -1, 0), ton(c, .55), g(q[2]))
        self.kasten(ende, (dick * .54, dick * .54, .020), band, g(ende.z))
        bueschel(self, ende - Z * .008, -Z, .062, dick * .75, dick * .46, c, g(ende.z), (0, .1, 0), 5, X, .5)

    def latz(self, reihen, ab, dicke, col, mitte=0, fall=None, gewicht=None):
        """Stoffstück auf dem Rumpf: reihen (z, halber Winkel) von unten nach oben. Unter fall hängt es senkrecht."""
        n = 9
        aus, gew = [], []
        zs = {z for z, _ in reihen} | {h for h in HOEHEN if (fall or 0) < h and reihen[0][0] + .012 < h < reihen[-1][0] - .012}
        for z in sorted(zs):
            W = weich(z, reihen)
            zr = z if fall is None else max(z, fall)
            a = []
            for d in (dicke, 0):
                q = [self.auf(zr, mitte + W * (2 * i / (n - 1) - 1), ab + d) for i in range(n)]
                a += q if d else q[::-1]
            aus.append([Vector((q.x, q.y, z)) for q in a])
            gew.append((lambda i, z=z, q=aus[-1]: gewicht(q[i], z)) if gewicht else rumpfgewicht(z))
        self.netz(aus, gew, lambda i, j: col)

    def splitter(self, ab, farben, nur=None):
        """Zerlegt Vierecke ab Fläche ab in Dreiecke mit zufälligen Farben: Glitzer und Tarnflecken."""
        f, ff, fm = self.f[ab:], self.ff[ab:], self.fm[ab:]
        del self.f[ab:], self.ff[ab:], self.fm[ab:], self.ft[ab:]
        for idx, c, m in zip(f, ff, fm):
            if nur is not None and c != nur or len(idx) != 4:
                self._flaeche(idx, random.choice(farben) if len(idx) == 3 and nur is not None and c == nur else c, m)
                continue
            a = random.randrange(2)
            for d in ((0, 1, 2), (0, 2, 3)) if a else ((0, 1, 3), (1, 2, 3)):
                self._flaeche([idx[k] for k in d], random.choice(farben), m)

    def ring(self, m, R, r, d, col, g, n=8, skal=(1, 1)):
        """Reifen um m in der x-y-Ebene von R, d ist die halbe Dicke."""
        m = Vector(m)
        idx = []
        for i in range(n):
            w = math.tau * (i + .5) / n
            a = R @ Vector((math.cos(w) * skal[0], math.sin(w) * skal[1], 0))
            idx.append([self._punkt(m + a * (r + d), g), self._punkt(m + a * r + R @ Z * d, g), self._punkt(m + a * (r - d), g), self._punkt(m + a * r - R @ Z * d, g)])
        for i in range(n):
            k = (i + 1) % n
            for j in range(4):
                l = (j + 1) % 4
                self._flaeche([idx[i][j], idx[k][j], idx[k][l], idx[i][l]], farbe(col) if isinstance(col, str) else col, 'Farbe')


def stoff(b, art):
    """Muster des Oberteils als hellere und dunklere Flächen: (z, Winkel, Reihe, Ecke) -> Farbe."""
    return {
        'uni': lambda z, w, i, j: H(),
        'quer': lambda z, w, i, j: H(1.0 if i % 2 else 2.6),
        'quer_dunkel': lambda z, w, i, j: H(1.0 if i % 3 else .38),
        'breit': lambda z, w, i, j: H(2.5 if 1.19 < z < 1.33 else 1.0),
        'laengs': lambda z, w, i, j: H(1.0 if j % 2 else 1.9),
        'laengs_dunkel': lambda z, w, i, j: H(1.0 if j % 2 else .5),
        'karo': lambda z, w, i, j: H((1.0, 1.9, .45)[(i % 2) + (j % 2)] if (i % 2) + (j % 2) != 1 else 1.0),
        'karo_hell': lambda z, w, i, j: H((2.4, 1.2, .55)[(i % 2) + (j % 2)]),
        'rippen': lambda z, w, i, j: H(1.15 if j % 2 else .72),
        'fest': lambda z, w, i, j: farbe(b.p['fest']),
        'fest_rippen': lambda z, w, i, j: ton(b.p['fest'], 1.0 if j % 2 else .80),
        'karo_fest': lambda z, w, i, j: farbe(b.p['karo'][(i % 2) + (j % 2)]),
        'laengs_fest': lambda z, w, i, j: farbe(b.p['karo'][j % 2]),
        'reifen': lambda z, w, i, j: farbe(b.p['karo'][i % len(b.p['karo'])]),
    }[art]


def gast_oberteil(b):
    p = b.p
    art, haut = p['oberteil'], p['haut']
    col = stoff(b, p.get('muster', 'uni'))
    F = (lambda f: ton(p['fest'], f)) if 'fest' in p else H
    saum = p.get('saum', .925 if b.voll > .6 else .865 if p.get('locker') or p['oberteil'] == 'weit' else .94 if p.get('unterteil', '').startswith('rock') else .90)
    # In die Hose gesteckt: das Hemd endet unter dem Bund
    drin = 'saum' not in p and saum == .90 and art not in ('weste', 'pulli', 'pulli_ohne', 'bomber', 'jacke', 'bluse_weit', 'strick', 'pullunder', 'offen')
    if drin:
        saum = .932
    rand = F(.5)
    dick = b.voll > .6
    b.klasse = fein.STOFF
    faden = F(1.7)
    if art in ('traeger', 'tank', 'unterhemd', 'bauchfrei'):
        # Haut an Brust, Schultern und Bauch, darüber der Stoff mit zwei Trägern
        z1 = {'traeger': 1.375, 'tank': 1.40, 'unterhemd': 1.40, 'bauchfrei': 1.375}[art]
        z0 = 1.16 if art == 'bauchfrei' else .945
        b.klasse = fein.HAUT
        b.rumpf(z1 - .05, 1.51, lambda *a: farbe(haut))
        for v in (1, -1):  # Schlüsselbeine
            q = [b.auf(z, v * w, .0015) for z, w in ((1.468, 12), (1.462, 28), (1.468, 50), (1.480, 74))]
            glieder(b, q, [.003, .0065, .0060, .003], Z, haut, 'UpperChest', 6, (1.12, 1.06, .9, .8, .9, 1.06))
        if art == 'bauchfrei':
            b.rumpf(.90, 1.20, lambda *a: farbe(haut))
            m, L = b.auf(1.035, 0, .0012), b.lage(1.035, 0)
            b.klasse = fein.HAUT
            for k, c_ in ((1.0, .80), (.55, .40)):
                b.plaettchen([m + L @ Vector((math.cos(math.tau * i / 7) * .0072 * k, math.sin(math.tau * i / 7) * .0100 * k, .0009 * (1 - k))) for i in range(7)], L @ Z, ton(haut, c_), rumpfgewicht(1.035))
            b.klasse = fein.STOFF
        b.klasse = fein.STOFF
        b.rumpf(z0, z1, col, .010)
        b.saum(z1 - .016, .0095, F(1.0), .018, faden)
        if art != 'bauchfrei':
            b.saum(z0 - .004, .0095, F(1.0), .024, faden, nr=p['nr'])
        br = {'traeger': .030, 'bauchfrei': .040, 'tank': .062, 'unterhemd': .050}[art]
        for v in (1, -1):
            w = 38 if br < .05 else 42
            b.band([(z1 - .02, v * w, .008), (1.43, v * w, .008), (1.475, v * (w + 14), .008), (1.492, v * 90, .010), (1.475, v * (166 - w), .008), (1.43, v * (180 - w), .008), (z1 - .02, v * (180 - w), .008)], br, .0035, F(1.0))
            for k in (-1, 1):  # Kantennaht auf dem Träger
                q = [b.auf(z, v * (w_ + k * br * 105), .0128) for z, w_ in ((z1 + .004, w), (1.41, w), (1.44, w + 1))]
                naht(b, q, b.lage(1.40, v * w) @ Z, faden, 'UpperChest', .010, .0020)
            if art == 'traeger':  # Schieber
                b.klasse = fein.METALL
                b.kasten(b.auf(1.425, v * w, .0125), (br * 1.25, .013, .004), '#b8b4ac', 'UpperChest', rot=b.lage(1.425, v * w))
                b.klasse = fein.STOFF
        b.band([(z1 - .012, w, .012) for w in range(-54, 55, 18)], .018, .004, F(2.2 if art == 'tank' else .55))
        if art == 'bauchfrei':
            b.saum(1.148, .012, rand, .032, faden, nr=2)
    else:
        weit = None
        if art == 'weste':
            weit = lambda z, w: .016 + .017 * abs(math.sin(math.pi * (z - .96) / .045)) ** .7 * (1 if z > .95 else .5)  # Steppweste: Wülste zwischen den Nähten
            col = lambda z, w, i, j: H(1.0 if i % 2 else .80)
        elif art in ('pulli', 'pulli_ohne'):
            weit = lambda z, w: .012 if z > .95 else .004
        elif p.get('locker'):
            weit = lambda z, w: .020 * min(1, max(0, (1.35 - z) / .30))
        elif art == 'weit':
            weit = lambda z, w: .034 * min(1, max(0, (1.45 - z) / .25))
        elif art == 'bluse_weit':
            weit = lambda z, w: .012 + .010 * (1 if round(w / 22.5 + .5) % 2 else -1) * max(0, (1.25 - z) / .35)
        elif art == 'jacke':
            hell = farbe(p['unten'])
            weit = lambda z, w: .020 if abs(w) > 30 else .0
            stoff_ = col
            col = lambda z, w, i, j: hell if abs(w) < 30 else stoff_(z, w, i, j)
        elif art == 'bomber':
            weit = lambda z, w: weich(z, ((.93, .010), (1.0, .088), (1.28, .070), (1.45, .026), (1.50, .016)))
        elif art == 'offen':
            weit = lambda z, w: .012 if abs(w) > 12 else 0
            stoff_ = col
            col = lambda z, w, i, j: farbe(haut) if z > 1.04 and abs(w) < 11 or z > 1.24 and abs(w) < 33 else stoff_(z, w, i, j)
        elif art == 'pullunder':
            hell = farbe(p['unten'])
            stoff_ = col
            col = lambda z, w, i, j: hell if z > 1.40 and abs(w) < 30 else stoff_(z, w, i, j)
        b.rumpf(saum, 1.51, col, 0, weit, unten=F(.3))
        if art in ('pulli', 'pulli_ohne', 'strick', 'pullunder'):
            # Rippbund
            for i, z in enumerate((saum - .012, saum + .010)):
                b.saum(z, (.010 if dick else .006) + (.010 if art != 'strick' and art != 'pullunder' else 0), F(.62 if i else .55), .024, None, nr=p['nr'], dick=.0050)
        elif drin:
            pass
        elif art not in ('bomber', 'jacke', 'weste'):
            b.saum(saum - .004, (lambda z, w: weit(z, w) if weit else 0), F(.92), .024, faden, nr=p['nr'])
        else:
            b.saum(saum - .008, (lambda z, w: weit(z, w)), F(.55), .034, faden, nr=p['nr'], dick=.0060)
    ab = .014 if p.get('locker') else {'weste': .030, 'weit': .034, 'pulli': .012, 'pulli_ohne': .012, 'bluse_weit': .016}.get(art, 0)
    hs = (.945, 1.02, 1.095, 1.17, 1.245, 1.32, 1.395, 1.45)
    # Halsausschnitt
    if p.get('ausschnitt') == 'rund':
        kr = rand if p.get('buendchen') else F(.7)
        n = 26
        ringe = [[b._punkt((math.sin(w) * ru, .004 - math.cos(w) * rv, z - .012 * max(0, math.cos(w)) ** 2), 'UpperChest') for w in (math.tau * i / n for i in range(n))] for z, ru, rv in ((1.486, .086, .077), (1.494, .0885, .0815), (1.510, .0820, .0765), (1.520, .0755, .0720), (1.514, .0700, .0670))]
        for i in range(4):
            for j in range(n):
                k = (j + 1) % n
                b.t = (.85, 1.0, 1.08, .55)[i] * (1.07 if j % 2 else .90)
                b._flaeche([ringe[i][j], ringe[i][k], ringe[i + 1][k], ringe[i + 1][j]], kr, 'Farbe')
        b.t = 1.0
        naht(b, [Vector((math.sin(w) * .0920, .004 - math.cos(w) * .0850, 1.4815 - .012 * max(0, math.cos(w)) ** 2)) for w in (math.tau * i / 26 for i in range(27))], lambda q: Vector((q.x, q.y, .06)), faden, 'UpperChest', .010, .0020, .8)
    # Kragen aus zwei Ecken und einem Ring
    if p.get('kragen'):
        k = p['kragen'] if isinstance(p['kragen'], tuple) else F(1.5) if p['kragen'] is True else farbe(p['kragen'])
        offen_ = p.get('offen', True)
        if offen_:  # Ausschnitt, darin die Haut mit Schlüsselbein
            b.klasse = fein.HAUT
            oben_ = [Vector((math.sin(math.radians(40 * k / 2)) * .062, .010 - math.cos(math.radians(40 * k / 2)) * .058, 1.514)) for k in (-2, -1, 0, 1, 2)]
            rand_ = [b.auf(1.509, 19 * k, ab + .0045) + Z * .0035 for k in (-2, -1, 0, 1, 2)]
            lappen(b, [oben_, rand_] + [[b.auf(z, w * k / 2, ab + .0042) for k in (-2, -1, 0, 1, 2)] for z, w in ((1.496, 32), (1.480, 23), (1.455, 13), (1.430, 7), (1.408, .5))], (0, -1, .5), ton(haut, .97), 'UpperChest', 1, (.80, .86, .92, .97, 1.0, 1.0))
            b.klasse = fein.STOFF
        hemdkragen(b, k, (0, .012, 1.484), .086 * (1.08 if dick else 1), .080 * (1.08 if dick else 1), offen=30 if offen_ else 9, innen=ton(k, .7), huelle=lambda z, w: b.auf(z, w, ab + .008), faden=ton(k, .62) if sum(farbe(k)[:3] if isinstance(k, str) else k[:3]) > .5 else ton(k, 2.0))
    if p.get('knopfleiste'):
        oben = 1.40 if p.get('offen', True) else 1.45
        b.band([(z, 0, ab + .003) for z in ([saum + .006] + [h for h in hs if saum + .03 < h < oben - .02] + [oben])], .034, .005, F(1.30))
        zs = [saum + .008] + [h for h in hs if saum + .03 < h < oben - .02] + [oben]
        for v in (1, -1):
            naht(b, [b.auf(z, 0, ab + .0092) + X * v * .0130 for z in zs], (0, -1, 0), faden if art != 'strick' else F(.6), rumpfgewicht, .011, .0022)
        for i in range(p.get('knoepfe', 6)):
            z = saum + .035 + i * (oben - saum - .05) / (p.get('knoepfe', 6) - 1)
            b.klasse = fein.STANDARD
            knopf(b, b.auf(z, 0, ab + .0082), b.lage(z, 0), p.get('knopf_r', .0085), p.get('knopffarbe', '#d8d0c0'), rumpfgewicht(z))
            b.klasse = fein.STOFF
    if p.get('spannt'):
        # Zwischen den Knöpfen klafft das Hemd
        for z in (1.00, 1.09, 1.18):
            b.platte(z, 0, (.040, .040, .006), farbe('#c9c2b8'), 45, .009)
            for v in (1, -1):
                b.band([(z, v * 7, .002), (z + .012, v * 17, .002), (z + .030, v * 27, .001)], .008, .003, F(.42))
    if p.get('brusttasche'):
        for v in (1, -1) if p['brusttasche'] == 2 else (1,):
            tasche(b, b.auf(1.332, v * 35, ab + .001), b.lage(1.332, v * 35), .074, .084, F(.86), 'UpperChest', knopf_='#d8d0c0', faden=faden, dick=.0055)
    if p.get('reissverschluss'):
        reissverschluss(b, [b.auf(z, 0, ab + .002) for z in ([1.44] + [h for h in reversed(hs) if saum + .03 < h < 1.42] + [saum + .006])], (0, -1, 0), F(.45), g=lambda q: rumpfgewicht(q.z))
    if p.get('steppkragen'):
        weichform(b, [((0, .008, 1.466), .100, .090, 'UpperChest'), ((0, .009, 1.486), .111, .103, 'UpperChest'), ((0, .012, 1.506), .099, .092, 'UpperChest'), ((0, .013, 1.524), .106, .100, 'UpperChest'), ((0, .016, 1.543), .093, .087, 'UpperChest'), ((0, .017, 1.556), .097, .091, 'UpperChest'), ((0, .018, 1.566), .088, .082, 'UpperChest'), ((0, .018, 1.556), .078, .072, 'UpperChest')], H(.8), n=26, stufen=2, rau=.004)
    if art in ('pulli', 'pulli_ohne'):
        # Kapuze im Nacken, Bändel, Bauchtasche
        weichform(b, [((0, .070, 1.415), .070, .046, 'UpperChest'), ((0, .076, 1.440), .112, .066, 'UpperChest'), ((0, .082, 1.485), .130, .086, 'UpperChest'), ((0, .078, 1.530), .122, .082, 'UpperChest'), ((0, .070, 1.560), .108, .068, 'UpperChest'), ((0, .058, 1.572), .084, .046, 'UpperChest'), ((0, .052, 1.552), .066, .030, 'UpperChest')], H(.72), n=24, stufen=3, rau=.012, nr=p['nr'])
        weichform(b, [((0, .004, 1.480), .092, .086, 'UpperChest'), ((0, .005, 1.500), .098, .092, 'UpperChest'), ((0, .008, 1.526), .088, .083, 'UpperChest'), ((0, .009, 1.534), .078, .073, 'UpperChest'), ((0, .009, 1.518), .072, .067, 'UpperChest')], H(.72), n=26, stufen=2, rau=.005)
        for v in (1, -1):
            # Kordel mit Öse und Knoten
            q = [b.auf(z, v * w, a) for z, w, a in ((1.462, 15, .018), (1.430, 14, .020), (1.390, 13, .019), (1.355, 12.5, .020), (1.33 - v * .02, 12, .019))]
            glieder(b, q, [.0036] * 5, X, '#d8d0c0', rumpfgewicht(1.40), 6, (1.1, 1.0, .8, .7, .8, 1.0))
            b.kugel(q[-1], .0072, '#d8d0c0', rumpfgewicht(1.32), 6, 4)
            bueschel(b, q[-1] - Z * .004, (0, -.1, -1), .020, .010, .006, '#d8d0c0', rumpfgewicht(1.32))
            b.klasse = fein.METALL
            b.ring(b.auf(1.466, v * 15, .017), b.lage(1.45, v * 15), .0060, .0018, '#8d8478', 'UpperChest', 8)
            b.klasse = fein.STOFF
        # Beuteltasche mit schrägen Eingriffen
        um = ((-24, 1.090), (24, 1.090), (29, 1.070), (36, .985), (0, .985), (-36, .985), (-29, 1.070))
        vorn_ = [b._punkt(b.auf(z, w, ab + .013), rumpfgewicht(z)) for w, z in um]
        rand_ = [b._punkt(b.auf(1.035 + (z - 1.035) * 1.06, w * 1.07, ab - .004), rumpfgewicht(z)) for w, z in um]
        mitte_ = [b._punkt(b.auf(z, w, ab + .017), rumpfgewicht(z)) for w, z in ((-12, 1.040), (12, 1.040))]
        for i in range(7):
            k = (i + 1) % 7
            b.t = .62 if i in (2, 6) else .84
            b._flaeche([rand_[i], rand_[k], vorn_[k], vorn_[i]], H(.72), 'Farbe')
        b.t = .97
        for f_ in ((0, 1, 'b', 'a'), (1, 2, 3, 'b'), (3, 4, 'b'), (4, 'a', 'b'), (4, 5, 'a'), (5, 6, 0, 'a')):
            b._flaeche([mitte_['ab'.index(q)] if isinstance(q, str) else vorn_[q] for q in f_], H(.72), 'Farbe')
        b.t = 1.0
        naht(b, [b.auf(1.035 + (z - 1.035) * .90, w * .92, ab + .0165) for w, z in ((-36, .985), (-29, 1.070), (-24, 1.090), (0, 1.090), (24, 1.090), (29, 1.070), (36, .985))], (0, -1, 0), H(1.5), rumpfgewicht(1.03), .012, .0024)
    if art == 'jacke':
        for v in (1, -1):
            b.band([(z, v * 30, .022) for z in ([saum + .004] + [h for h in hs if h > saum + .03 and h < 1.42] + [1.47])], .030, .008, F(.55))
            naht(b, [b.auf(z, v * 26.5, .0318) for z in ([saum + .02] + [h for h in hs if saum + .03 < h < 1.42])], b.lage(1.2, v * 30) @ Z, faden, rumpfgewicht, .012, .0022)
            tasche(b, b.auf(1.030, v * 62, .021), b.lage(1.030, v * 62), .094, .090, F(.80), rumpfgewicht(1.03), knopf_='#b8a070', faden=faden, spitz=False)
            tasche(b, b.auf(1.335, v * 47, .021), b.lage(1.335, v * 47), .068, .074, F(.80), 'UpperChest', knopf_='#b8a070', faden=faden)
    if art == 'pullunder':
        for v in (1, -1):
            b.band([(1.355, v * 2, .008), (1.41, v * 20, .008), (1.478, v * 48, .010), (1.50, v * 110, .012)], .022, .006, F(.45))
    if p.get('rauten'):
        for z in (1.02, 1.12, 1.22, 1.32):
            for w in (-44, 0, 44):
                b.platte(z, w, (.052, .052, .006), F(2.4 if w else .42), 45, .001)
    if p.get('punkte'):
        f, r = p['punkte']
        for i, z in enumerate(h for h in (.955, 1.02, 1.085, 1.15, 1.215, 1.28, 1.345, 1.41) if h > saum + .02):
            for k in range(12):
                w = k * 30 + (15 if i % 2 else 0) - 180
                if abs(w) > 150 and i % 2 or abs(w) < 14 and p.get('knopfleiste') or z > 1.33 and 60 < abs(w) < 120:
                    continue
                b.punkt(z, w, r, F(f), 4 if r < .012 else 5, ab)
    if p.get('aufdruck') == 'stern':
        b.stern(1.265, .072, .030, F(3.2), ab)
    elif p.get('aufdruck') == 'kreis':
        b.zacke(b.auf(1.26, 0, ab - .001), b.lage(1.26, 0) @ Z, .066, .007, F(3.2), rumpfgewicht(1.26), 10)
        b.zacke(b.auf(1.26, 0, ab + .002), b.lage(1.26, 0) @ Z, .042, .010, F(.5), rumpfgewicht(1.26), 10)
        b.zacke(b.auf(1.26, 0, ab + .007), b.lage(1.26, 0) @ Z, .020, .008, F(3.2), rumpfgewicht(1.26), 6)
    elif p.get('aufdruck') == 'geist':
        # Kleiner Klotzgeist aus einem alten Videospiel
        for dz, br in ((.047, .060), (.022, .092), (-.004, .104), (-.030, .104)):
            b.platte(1.27 + dz, 0, (br, .027, .010), F(3.4), 0, ab + .002)
        for w in (-10, 0, 10):
            b.platte(1.27 - .052, w, (.022, .020, .010), F(3.4), 0, ab + .002)
        for w in (-4, 4):
            b.platte(1.288, w, (.018, .024, .014), F(.2), 0, ab + .003)
    elif p.get('aufdruck') == 'blitz':
        for dz, w, d in ((.045, 5, -28), (.0, 0, 62), (-.045, -5, -28)):
            b.platte(1.27 + dz, w, (.030, .075, .010), F(3.2), d, ab + .002)
    elif p.get('aufdruck') == 'brust':
        b.platte(1.345, 34, (.046, .030, .008), F(3.0), 0, ab + .001)
    if p.get('spruch'):
        text, wo = p['spruch']
        b.schrift(text, 1.30 if wo else 1.235 if art == 'tank' else 1.275, wo, .066 if wo else .056, (38 if wo else 26 if art == 'jacke' else 46) / len(text), .015 if wo else .013, F(3.2) if art != 'jacke' else '#4a3a4a', (.036 if art == 'jacke' else .030) + ab, luecke=.32)
    if p.get('schulterstreifen'):
        for v in (1, -1):
            b.band([(1.43, v * 62, .010), (1.24, v * 74, .010), (1.08, v * 78, .010), (saum + .01, v * 80, .010)], .028, .005, F(2.8))
    b.klasse = None


def armgewicht(s, d):
    """Gewichte längs des Arms, d: Abstand vom Schultergelenk nach außen"""
    sch, o, u, h = s + 'Shoulder', s + 'UpperArm', s + 'LowerArm', s + 'Hand'
    if d < .06:
        q = sanft_((d + .095) / .150)
        return {sch: 1 - q, o: q} if q > .01 else {sch: 1.0}
    if d < .49:
        q = sanft_((d - .205) / .130)
        return {o: 1 - q, u: q} if .01 < q < .99 else {(u if q > .5 else o): 1.0}
    q = sanft_((d - .49) / .06) * .6
    return {u: 1 - q, h: q} if q > .01 else {u: 1.0}


# Nackter Arm je Abstand vom Schultergelenk: nach oben und unten, nach vorn, nach hinten, Höhe der Mitte. Vielfache von r
ARMFORM = ((-.095, (.50, .72, .82, -.028)), (-.062, (.86, 1.10, 1.16, -.017)), (-.030, (1.05, 1.28, 1.34, -.010)), (0, (1.13, 1.34, 1.40, -.005)), (.035, (1.15, 1.32, 1.36, -.001)), (.080, (1.08, 1.18, 1.24, 0)), (.130, (1.05, 1.16, 1.14, 0)), (.180, (1.00, 1.08, 1.02, 0)), (.230, (.90, .90, .92, 0)), (.270, (.88, .84, .96, 0)), (.300, (.94, .94, .96, 0)), (.345, (.98, 1.06, .98, 0)), (.400, (.88, .98, .90, 0)), (.460, (.68, .82, .78, 0)), (.505, (.56, .70, .70, 0)), (.535, (.55, .69, .69, 0)))


def nacktarm(b, s, v, r, haut, von=-.095, bis=.535, muskel=1.0, n=12):
    """Arm mit Schulter, Bizeps vorn, Trizeps hinten, Ellbogen und zwei Adern"""
    alt, b.klasse = b.klasse, fein.HAUT
    n = 10 if b.knapp else n
    ds = [von] + [d for d in (-.095, -.070, -.045, -.018, .010, .040, .075, .110, .145, .180, .210, .235, .255, .275, .300, .330, .365, .400, .440, .480, .510, .535) if von + .008 < d < bis - .008] + [bis]
    def ort(d, w):
        o, vo, hi, z = kurve(d, ARMFORM)
        si, c = math.sin(w), math.cos(w)
        mu = 1 + (muskel - 1) * glocke_(d, .10, .12)
        ell = .12 * glocke_(d, .272, .020) * max(0, si) ** 3 - .05 * glocke_(d, .255, .012) * max(0, -si) ** 2
        return Vector((v * (.19 * b.sx + d), si * r * ((vo if si < 0 else hi) * mu + ell), 1.45 + z + c * r * o * mu))
    reihen = [[b._punkt(ort(d, math.tau * (j + .5) / n), armgewicht(s, d)) for j in range(n)] for d in ds]
    for i in range(len(ds) - 1):
        for j in range(n):
            k, w, d = (j + 1) % n, math.tau * (j + 1) / n, (ds[i] + ds[i + 1]) / 2
            t = 1 + .05 * math.cos(w) - .09 * glocke_(d, .250, .012) * (math.sin(w) < -.2) + .05 * glocke_(d, .12, .05) * (math.sin(w) < -.5) - .07 * glocke_(d, .055, .012) * abs(math.sin(w))
            viereck(b, [reihen[i][j], reihen[i][k], reihen[i + 1][k], reihen[i + 1][j]], haut, t, .022)
    b._flaeche(list(reihen[0]), haut, 'Farbe')
    b._flaeche(list(reihen[-1]), haut, 'Farbe')
    # Falte in der Armbeuge und Adern am Unterarm
    for d in (.246, .256):
        if von < d < bis:
            q = [ort(d + .003 * abs(k - 2), math.radians(-90 + (k - 2) * 24)) for k in range(5)]
            strich(b, [x + Vector((0, -.0012, 0)) for x in q], .0036, (0, -1, 0), haut, armgewicht(s, d), .72)
    if bis > .5 and not b.frau:
        for zug in (((.330, -38), (.375, -26), (.430, -34), (.485, -16)), ((.370, 12), (.420, 2), (.470, 10), (.505, 4))):
            q = [ort(d, math.radians(w)) for d, w in zug]
            strich(b, [x + (x - Vector((x.x, 0, 1.45))).normalized() * .0014 for x in q], .0042, q[1] - Vector((q[1].x, 0, 1.45)), mischen(haut, '#6a5a78', .20) if isinstance(haut, str) else haut, armgewicht(s, .40), 1.03)
    b.klasse = alt
    return ort


# Ende des Ärmels, Weite je Abstand
AERMEL = {
    'kurz': (.165, ((-.095, (.52, .84)), (-.062, (.90, 1.20)), (-.030, (1.10, 1.38)), (0, (1.20, 1.45)), (.040, (1.25, 1.44)), (.100, (1.30, 1.40)), (.165, (1.42, 1.48)))),
    'halb': (.232, ((-.095, (.52, .84)), (-.062, (.90, 1.20)), (-.030, (1.10, 1.38)), (0, (1.20, 1.45)), (.040, (1.25, 1.42)), (.120, (1.30, 1.38)), (.232, (1.42, 1.46)))),
    'hoch': (.272, ((-.095, (.52, .84)), (-.062, (.90, 1.20)), (-.030, (1.10, 1.38)), (0, (1.20, 1.45)), (.040, (1.25, 1.40)), (.120, (1.24, 1.32)), (.200, (1.18, 1.24)), (.272, (1.18, 1.24)))),
    'lang': (.500, ((-.095, (.52, .84)), (-.062, (.90, 1.20)), (-.030, (1.10, 1.38)), (0, (1.20, 1.45)), (.040, (1.24, 1.42)), (.120, (1.24, 1.32)), (.200, (1.16, 1.20)), (.270, (1.16, 1.18)), (.340, (1.18, 1.20)), (.430, (1.06, 1.10)), (.500, (.90, .96)))),
    'ueberlang': (.660, ((-.095, (.52, .84)), (-.062, (.90, 1.20)), (-.030, (1.10, 1.38)), (0, (1.22, 1.46)), (.060, (1.34, 1.44)), (.200, (1.40, 1.42)), (.270, (1.28, 1.30)), (.350, (1.42, 1.42)), (.480, (1.34, 1.34)), (.560, (1.28, 1.30)), (.660, (1.24, 1.26)))),
}


def aermel(b, s, v, r, art, w, col, ringfarbe=None, n=14, falte=1.0):
    """Ärmel mit Zug an der Achsel, Stauchfalten in der Armbeuge und am Bündchen. Liefert Mitte, Weiten und Ende."""
    ende, form = AERMEL[art]
    alt, b.klasse = b.klasse, fein.STOFF
    n = 12 if b.knapp else n
    ds, d = [-.095, -.072, -.046, -.018, .008, .034], .058
    while d < ende - .010:
        ds.append(d)
        d += (.023 if b.knapp else .021) if .195 < d < .335 or d > ende - .09 else .036 if b.knapp else .032
    ds.append(ende)
    nr = b.p['nr']
    hoch = lambda d: weich(d, ((-.095, -.026), (-.062, -.016), (-.030, -.010), (0, -.005), (.03, -.001), (.06, 0)))
    def h(d, a):
        k = .0068 * glocke_(d, .268, .062) * math.sin(d * 165 + 1.5 * math.sin(a) + nr) * (1.0 if math.sin(a) < 0 else .55)  # Armbeuge liegt vorn
        k += .0050 * sanft_((d - ende + .11) / .07) * math.sin(d * 150 + math.cos(a + nr) * 1.6 + v) * (art not in ('kurz', 'halb'))
        k += .0050 * glocke_(d, .060, .040) * math.sin(a * 3 + d * 55 + nr) + .0036 * math.sin(a * 2 + d * 38 + nr * 1.3 + v) * sanft_((d - .05) / .05)
        return k * falte
    def ort(d, a):
        ru, rv = kurve(d, form)
        k = 1 + (w - 1) * sanft_((d + .02) / .08)
        q = h(d, a)
        return Vector((v * (.19 * b.sx + d + .004 * math.sin(a * 2 + d * 40) * (0 < d < ende)), math.sin(a) * (r * rv * k + q), 1.45 + hoch(d) + math.cos(a) * (r * ru * k + q)))
    reihen = [[b._punkt(ort(d, math.tau * (j + .5) / n), armgewicht(s, d)) for j in range(n)] for d in ds]
    for i in range(len(ds) - 1):
        dm = (ds[i] + ds[i + 1]) / 2
        c = ringfarbe(dm) if ringfarbe else col
        for j in range(n):
            k, a = (j + 1) % n, math.tau * (j + 1) / n
            t = max(.72, min(1.2, 1 + 16 * h(dm, a))) * (1 + .04 * math.cos(a))
            viereck(b, [reihen[i][j], reihen[i][k], reihen[i + 1][k], reihen[i + 1][j]], c, t, .022)
    b._flaeche(list(reihen[0]), col, 'Farbe')
    b.t = .35
    b._flaeche(list(reihen[-1]), col, 'Farbe')
    b.t = 1.0
    # Ansatznaht rund um die Schulter
    q = [ort(-.022 + .012 * math.sin(a), a) + (ort(-.022, a) - Vector((v * (.19 * b.sx - .022), 0, 1.44))).normalized() * .0012 for a in (math.tau * j / 16 for j in range(17))]
    for x, y in zip(q, q[1:]):
        strich(b, [x, y], .0045, x - Vector((x.x, 0, 1.44)), col, armgewicht(s, -.02), .66, False)
    b.klasse = alt
    ru, rv = kurve(ende, form)
    return ort, ende, r * ru * w, r * rv * w


def gast_arme(b):
    p, haut, g = b.p, b.p['haut'], b.glied
    ae = p['aermel']
    r = .052 * g
    k = p.get('aermelfarbe')
    f1 = farbe(k) if k else farbe(p['fest']) if 'fest' in p else H(p.get('aermelton', 1.0))
    f2 = ton(k, .7) if k else ton(p['fest'], p.get('saumton', .5)) if 'fest' in p else H(p.get('buendchenton', .5))
    streifen = p.get('muster', '').startswith('quer')
    for s, v in (('Left', 1), ('Right', -1)):
        h = s + 'Hand'
        x = lambda d: (v * (.19 * b.sx + d), 0, 1.45)
        if ae == 'kein':
            nacktarm(b, s, v, r, haut, muskel=p.get('muskel', 1.0))
        else:
            ende = AERMEL[ae][0]
            if p.get('gerollt'):
                ende = .150
            if ae != 'ueberlang':
                nacktarm(b, s, v, r, haut, von=ende - .035)
            w = p.get('aermelweite', 1.0)
            ringfarbe = None
            if streifen:
                dunkel = H(2.6) if p['muster'] == 'quer' else H(.38)
                ringfarbe = lambda d: dunkel if int((d + .10) / .046) % 2 else H()
            if p.get('aermelstreifen'):
                ringfarbe = lambda d: farbe(p['aermelstreifen'][int((d + .10) / .046) % 2])
            ort, ende_, ru, rv = aermel(b, s, v, r, ae, w, f1, ringfarbe)
            gw = armgewicht(s, ende_)
            rippen = p['oberteil'] in ('pulli', 'strick', 'bomber', 'weit') or p.get('buendchen')
            if p.get('gerollt') or ae == 'hoch':
                # Umgeschlagen: drei Wülste übereinander
                for i in range(3):
                    d = ende_ - .004 - i * .017
                    buendchen(b, x(d), Z, Y, X * v, ru * 1.0 + .003 + .003 * i, rv + .003 + .003 * i, .020, f2, armgewicht(s, d), 14, False, .006)
            elif ae in ('kurz', 'halb'):
                buendchen(b, x(ende_ - .006), Z, Y, X * v, ru + .001, rv + .001, .022, f2, gw, 16, rippen, .0040)
                naht(b, [Vector(x(ende_ - .021)) + Vector((0, math.sin(math.tau * i / 14) * (rv + .0045), math.cos(math.tau * i / 14) * (ru + .0045))) for i in range(15)], lambda q: Vector((0, q.y, q.z - 1.45)), f2, gw, .011, .0022, .8)
            elif p['oberteil'] in ('hemd', 'bluse', 'pullunder', 'bluse_weit') and ae == 'lang':
                # Manschette mit Knopf und Schlitz
                buendchen(b, x(ende_ - .010), Z, Y, X * v, ru + .002, rv + .002, .046, f2, gw, 14, False, .0045)
                m = Vector(x(ende_ - .010)) + Vector((0, rv * .72, -ru * .72 - .003))
                n_ = Vector((0, .7, -.7)).normalized()
                knopf(b, m + n_ * .004, n_.to_track_quat('Z', 'X').to_matrix(), .0060, p.get('knopffarbe', '#d8d0c0'), gw)
            else:
                buendchen(b, x(ende_ - .012), Z, Y, X * v, ru + .001, rv + .001, .048 if ae != 'ueberlang' else .056, f2, gw, 18, True, .0045)
        b.hand(v, v * (.19 * b.sx + .52), h, haut, (.80 if b.frau else .98) * (1.06 if p['bau'] == 'dick' else 1), .90 if b.frau else 1.0)


def beinachse(v, z, weit=.088):
    """Mitte des Beins in Höhe z, weit: Abstand der Hüftgelenke von der Mitte"""
    q = max(0, (.93 - z) / .84)
    return v * (weit + (.112 - weit) * q)


def beingewicht(z, x, v=None):
    """Hüfte, Oberschenkel, Unterschenkel. In der Mitte teilen sich beide Beine den Schritt, so reißt er in keiner Haltung."""
    a = sanft_((.965 - z) / .165)
    mitte = glocke_(x, 0, .030) * sanft_((z - .755) / .035)
    a *= 1 - .52 * mitte
    l = 1.0 if v == 1 and z < .77 else 0.0 if v == -1 and z < .77 else min(1, max(0, .5 + x / .070))
    if z < .60:
        u = sanft_((.572 - z) / .132)
        s = 'Left' if v == 1 or v is None and x > 0 else 'Right'
        return {s + 'UpperLeg': 1 - u, s + 'LowerLeg': u} if 0 < u < 1 else {s + ('LowerLeg' if u else 'UpperLeg'): 1.0}
    g = {'Hips': 1 - a, 'LeftUpperLeg': a * l, 'RightUpperLeg': a * (1 - l)}
    return {k: w for k, w in g.items() if w > .004}


# Halbe Breite, Tiefe vorn und hinten des Hosenbeins je Höhe, für ein normales Bein
HOSENBEIN = ((.055, (.060, .066, .070)), (.14, (.056, .062, .066)), (.24, (.059, .062, .076)), (.34, (.062, .064, .084)), (.43, (.064, .070, .076)), (.50, (.066, .078, .068)), (.56, (.069, .080, .074)), (.66, (.078, .090, .086)), (.76, (.085, .100, .098)), (.84, (.088, .106, .110)))


def hose(b, col, bund, m=1.0, enden=None, w=1.0, weit=.088, ab=.007, nahtton=.62, saum=True, falten_=1.0, form=HOSENBEIN, glatt=False):
    """Hose aus einem Stück: vom Bund über Hüfte und Schritt in beide Beine, ohne Fuge. Falten strahlen vom Schritt aus,
    stauchen sich in der Kniekehle und über dem Schuh. enden: {Seite: Höhe der Unterkante}. m: Dicke, w: Weite der Beine.
    Die Farbe bleibt überall gleich, Schatten stehen nur im Ton, daran erkennt das Spiel die Hose. glatt: nacktes Bein ohne Nähte."""
    enden = enden or {1: .065, -1: .065}
    n, teilung, tief = 20 if b.knapp else 28, .842, .030
    nr = b.p.get('nr', 1) if hasattr(b, 'p') else 1
    dick = getattr(b, 'voll', 0) > .6
    alt = b.klasse
    b.klasse = fein.HAUT if glatt else fein.STOFF
    e = lambda x, k: math.copysign(abs(x) ** k, x)

    def bein(z, phi, v):
        """Punkt auf dem Bein. phi in Grad um die Beinachse: 0 vorn, 90 außen, 180 hinten, -90 innen."""
        br, vo, hi = kurve(z, form)
        k = m * (1 + (w - 1) * (1 - sanft_((z - .45) / .35)))
        s, c = math.sin(math.radians(phi)), math.cos(math.radians(phi))
        f = falten_
        # Kniekehle, Knie, Stauchung über dem Schuh, langer Zug am Oberschenkel
        h = f * glocke_(z, .497, .062) * math.sin(z * 150 + s * 1.4 + nr) * (.0062 if c < 0 else .0030)
        h += .0045 * glocke_(z, .512, .030) * glocke_(phi, 0, 40)
        ende = enden[v]
        h += f * .0062 * sanft_((ende + .20 - z) / .12) * math.sin(z * 128 + 1.5 * math.cos(math.radians(phi + 40)) + nr * 2 + v)
        h += f * .0042 * math.sin(math.radians(phi * 3) + z * 26 + v + nr) * sanft_((z - .20) / .1) * sanft_((.86 - z) / .1)
        x = beinachse(v, z, weit) + v * e(s, .94) * (br * k + h)
        y = .012 * sanft_((.40 - z) / .2) - e(c, .94) * ((vo if c > 0 else hi) * k + h)
        if x * v < .0035:
            x = v * .0035
        return Vector((x, y, z)), h

    def becken(z, wi):
        """Hüfte: oben der Rumpf, unten die Hülle um beide Beine, dazwischen Gesäß und Züge vom Schritt her"""
        t = sanft_((bund - .022 - z) / (bund - teilung - .010))
        s, c = math.sin(math.radians(wi)), math.cos(math.radians(wi))
        q = b.auf(z, wi, ab)
        br, vo, hi = kurve(z, form)
        breit = beinachse(1, z, weit) + br * m
        u = Vector((e(s, .80) * breit, -e(c, .86) * (vo if c > 0 else hi) * m, z))
        p = q.lerp(u, t)
        a = abs(wi)
        h = .013 * m * glocke_(z, .872, .036) * glocke_(a, 146, 26) - .009 * glocke_(a, 180, 10) * sanft_((.93 - z) / .05)
        # Strahlen vom Schritt zur Hüfte, vorn stärker als hinten
        r = math.hypot(p.x, z - .826)
        th = math.atan2(z - .826, abs(p.x) + .004)
        h += falten_ * (.0060 if c > 0 else .0036) * math.sin(th * 8.5 + nr * .9 + (1 if wi > 0 else 0)) * glocke_(r, .078, .044)
        d = Vector((p.x, p.y, 0)).normalized()
        return p + d * h, h

    hs = [bund] + [z for z in (.936, .917, .899, .881, .861) if z < bund - .010] + [teilung]
    wi = [j * 360 / n if j <= n / 2 else j * 360 / n - 360 for j in range(n)]
    ringe, hoehe = [], []
    for z in hs:
        ps = [becken(z, x) for x in wi]
        # der Schritt sitzt tiefer als die Hüfte: die letzte Reihe hängt in der Mitte durch
        ringe.append([b._punkt(p, beingewicht(p.z, p.x)) for p, _ in ps])
        hoehe.append([h for _, h in ps])
    ton_ = lambda h, z: 1.0 if glatt else max(.72, min(1.18, 1 + 17 * h)) * (1 - .10 * glocke_(z, .83, .03))
    for i in range(len(hs) - 1):
        for j in range(n):
            k = (j + 1) % n
            viereck(b, [ringe[i][k], ringe[i][j], ringe[i + 1][j], ringe[i + 1][k]], col, ton_((hoehe[i][j] + hoehe[i][k] + hoehe[i + 1][j] + hoehe[i + 1][k]) / 4 - .002, (hs[i] + hs[i + 1]) / 2), .022)
    b.t = .5
    b._flaeche(list(ringe[0]), col, 'Farbe')
    b.t = 1.0
    unten = ringe[-1]
    vorn, hinten = b.v[unten[0]], b.v[unten[n // 2]]
    naht_ = []
    zwischen = 3 if b.knapp else 5
    for i in range(1, zwischen + 1):
        t = i / (zwischen + 1)
        p = vorn.lerp(hinten, t)
        p.z -= tief * math.sin(math.pi * t) ** .55
        naht_.append(b._punkt(p, beingewicht(p.z, 0)))
    for v in (1, -1):
        aussen = [unten[(j if v > 0 else -j) % n] for j in range(n // 2 + 1)]
        ring = aussen + naht_[::-1]
        zahl = len(ring)
        m0 = beinachse(v, teilung, weit)
        start = []
        for i in ring:
            q = b.v[i]
            start.append(math.degrees(math.atan2((q.x - m0) * v, -q.y)))
        for i in range(1, zahl):  # läuft von vorn außen herum nach hinten und innen zurück
            while start[i] < start[i - 1] - 1e-6:
                start[i] += 360
        ziel = [start[0] + (start[0] + 360 - start[0]) * i / zahl for i in range(zahl)]
        ende = enden[v]
        zs, z = [], teilung - .030
        while z > ende + .012:
            zs.append(z)
            z -= (.025 if b.knapp else .023) if .425 < z < .58 or z < ende + .15 else .048 if b.knapp else .040
        zs.append(ende)
        letzte, lh = ring, [0.0] * zahl
        for r, z in enumerate(zs):
            t = sanft_((r + 1) / 5)
            neu, nh = [], []
            for i in range(zahl):
                phi = start[i] + (ziel[i] - start[i]) * t
                innen = max(0, -math.sin(math.radians(phi))) ** 2
                zz = z - .022 * innen * (1 - sanft_((r + 1) / 6)) if r < len(zs) - 1 else z
                p, h = bein(zz, phi, v)
                neu.append(b._punkt(p, beingewicht(zz, p.x, v)))
                nh.append(h)
            for i in range(zahl):
                k = (i + 1) % zahl
                q = [letzte[k], letzte[i], neu[i], neu[k]]
                viereck(b, q if v > 0 else q[::-1], col, ton_((lh[i] + lh[k] + nh[i] + nh[k]) / 4, z), .022)
            letzte, lh = neu, nh
        b.t = .35
        b._flaeche(list(letzte), col, 'Farbe')
        b.t = 1.0
        # Umschlag mit Steppnaht, außen die Seitennaht
        br, vo, hi = kurve(ende, form)
        k = m * w
        mitte = Vector((beinachse(v, ende, weit), .012 * sanft_((.40 - ende) / .2) + (hi - vo) * k / 2, ende + .011))
        g = beingewicht(ende, mitte.x, v)
        if saum:
            buendchen(b, mitte, X * v, Y, -Z, br * k + .003, (vo + hi) * k / 2 + .003, .026, col, g, 20, False, .0035)
            naht(b, [mitte + Vector((math.sin(math.tau * i / 20) * (br * k + .0072), -math.cos(math.tau * i / 20) * ((vo + hi) * k / 2 + .0072), .008)) for i in range(21)], lambda q: Vector((q.x - mitte.x, q.y - mitte.y, 0)), col, g, .012, .0024, .55)
        if glatt:
            continue
        for phi in (92,):
            pts = [bein(z, phi, v)[0] + X * v * .0010 for z in [q for q in zs if q > ende + .02]]
            for a_, c_ in zip(pts, pts[1:]):
                strich(b, [a_, c_], .0050, X * v, col, beingewicht((a_.z + c_.z) / 2, a_.x, v), nahtton, False)
        pts = [becken(z, v * 90)[0] + X * v * .0010 for z in hs[1:]] + pts[:1]
        for a_, c_ in zip(pts, pts[1:]):
            strich(b, [a_, c_], .0050, X * v, col, beingewicht((a_.z + c_.z) / 2, a_.x), nahtton, False)
    b.klasse = alt
    return becken, bein


def gast_guertel(b, bund, col, dick_=1.0, breit=.036, schnalle_=None, hose_=None, faden=None):
    """Gürtel mit Kanten und Löchern, Schnalle, Schlaufen aus dem Stoff der Hose."""
    n, z = 28 if b.knapp else 36, bund - breit / 2 + .002
    alt, b.klasse = b.klasse, fein.LEDER
    ab = .013
    ringe = [[b._punkt(b.auf(z, i * 360 / n, a) + Z * dz * breit, 'Hips') for i in range(n)] for dz, a in ((-.5, -.002), (-.5, ab * .75), (-.40, ab), (.40, ab), (.5, ab * .75), (.5, -.002)) if not b.knapp or abs(dz) < .5 or a == -.002]
    for i in range(len(ringe) - 1):
        for j in range(n):
            k = (j + 1) % n
            b.t = ((.55, .80, 1.0, 1.25, 1.05) if not b.knapp else (.62, 1.0, 1.2))[i] * (1.03 if j % 2 else .97)
            b._flaeche([ringe[i][j], ringe[i][k], ringe[i + 1][k], ringe[i + 1][j]], col, 'Farbe')
    b.t = 1.0
    if schnalle_:
        c, gr = schnalle_
        R = b.lage(z, 0)
        b.klasse = fein.METALL
        schnalle(b, b.auf(z, 0, ab), R, .046 * gr, breit * 1.22 * gr, c, 'Hips')
        b.klasse = fein.LEDER
        # Lasche und Löcher
        b.kasten(b.auf(z, 24, ab + .003), (.050, breit * .84, .005), ton(col, 1.15), 'Hips', rot=b.lage(z, 24), spitz=(.98, .95))
        b.kasten(b.auf(z, 16, ab + .004), (.009, breit * 1.12, .008), ton(col, .75), 'Hips', rot=b.lage(z, 16))
        for w in (20.5, 24, 27.5):
            m, L = b.auf(z, w, ab + .0068), b.lage(z, w)
            b.plaettchen([m + L @ Vector((math.cos(math.tau * i / 6) * .0021, math.sin(math.tau * i / 6) * .0021, 0)) for i in range(6)], L @ Z, '#0e0a0a', 'Hips')
    b.klasse = fein.STOFF
    if hose_:
        for w in (-44, 58, 118, 180, -118, -84):
            schlaufe(b, b.auf(z, w, ab), b.lage(z, w), .013, breit * 1.42, hose_, 'Hips', .005, faden)
    b.klasse = alt


def nacktbein(b, haut, v, m, oben, weit, unten=.075, hoch=.46):
    """Bein mit Wade, Kniescheibe und Knöchel, die Ringe liegen waagerecht (daran misst Entkleidung.gd den Ansatz)."""
    s = 'Left' if v > 0 else 'Right'
    form = ((.055, (.036, .040, .040, .012)), (.10, (.034, .037, .038, .012)), (.17, (.040, .042, .050, .014)), (.27, (.050, .048, .066, .014)), (.35, (.0535, .052, .070, .014)), (.42, (.050, .053, .060, .008)), (.468, (.0505, .060, .052, .002)), (.505, (.0525, .066, .051, 0)), (.545, (.053, .061, .054, 0)), (.62, (.062, .068, .064, 0)), (.72, (.072, .079, .076, 0)), (.86, (.079, .089, .090, 0)))
    zs = [z for z in (.075, .11, .15, .195, .24, .285, .33, .375, .415, .445, .468, .488, .505, .522, .545, .58, .625, .67, .715, .76, .81, .86) if unten <= z < oben - .012 and not (b.knapp and z in (.11, .195, .285, .375, .625, .715, .81))] + [oben]
    n, alt = 16, b.klasse
    b.klasse = fein.HAUT
    reihen = []
    for z in zs:
        br, vo, hi, y = kurve(z, form)
        r = []
        for j in range(n):
            w = math.tau * (j + .5) / n
            si, c = math.sin(w), math.cos(w)
            h = .0050 * glocke_(z, .497, .017) * max(0, c) ** 3 - .0040 * glocke_(z, .465, .010) * max(0, c) ** 2 + .0045 * glocke_(z, .085, .012) * abs(si) ** 6
            h += .0035 * glocke_(z, .33, .05) * glocke_(math.degrees(w) % 360, 215 if v > 0 else 145, 28)
            r.append(b._punkt((beinachse(v, z, weit) + v * si * (br * m + h), y - c * ((vo if c > 0 else hi) * m + h), z), beingewicht(z, v * .1, v)))
        reihen.append(r)
    for i in range(len(zs) - 1):
        for j in range(n):
            k = (j + 1) % n
            z = (zs[i] + zs[i + 1]) / 2
            c = math.cos(math.tau * (j + 1) / n)
            t = 1 - .10 * glocke_(z, .462, .014) * (c > .3) + .06 * glocke_(z, .500, .016) * (c > .5) - .08 * glocke_(z, .500, .02) * (c < -.5)
            q = [reihen[i][j], reihen[i][k], reihen[i + 1][k], reihen[i + 1][j]]
            viereck(b, q if v > 0 else q[::-1], haut, t, .022)
    b._flaeche(list(reihen[0]), haut, 'Farbe')
    b._flaeche(list(reihen[-1]), haut, 'Farbe')
    b.klasse = alt


def gast_beine(b):
    p, haut = b.p, b.p['haut']
    m = {'dünn': .82, 'normal': 1.0, 'dick': 1.18}[p['bau']] * (.95 if b.frau else 1.0) * (1 + (p.get('mager', 1) - 1) * .6)
    dick = b.voll > .6
    hose_, schuhe = p['hose'], p.get('schuh', '#cfc8bc' if p['nr'] % 2 else ('#4a342a', '#34343e', '#6a4a30')[p['nr'] // 2 % 3])
    sohle = '#eceae4' if p['nr'] % 2 else '#18181e'
    art = p.get('unterteil', 'lang')
    rock = art.startswith('rock')
    bund = .905 if dick else .955
    gurt = p.get('guertel', '#2b211c')
    weit = .078 if rock else .102 if dick else .088
    faden = mischen(hose_, '#d8a860', .45)
    if rock:
        ende, breit = {'rock_knie': (.50, 1.30), 'rock_kurz': (.67, 1.24)}[art]
        n = 40
        hs = [ende, ende + .012, ende + (.74 - ende) * .33, ende + (.74 - ende) * .66, .75, .79, .83, .875, .92, bund] if bund > .93 else [ende, ende + .012, ende + (.74 - ende) * .33, ende + (.74 - ende) * .66, .75, .79, .83, .87, bund]
        reihen, gew = [], []
        wi = [(i + .5) * 360 / n - 180 for i in range(n)]
        kellner = p.get('falten')
        for z in hs:
            t = max(0, (bund - z) / (bund - ende))
            bb, vo, hi = b.mass(min(max(z, .82), .90) if dick else max(z, .86))
            def fa(i):
                if kellner:  # gelegte Falten: Kante, Rücken, Sprung
                    return t * (.013, .010, .006, -.006)[i % 4] + .002
                return t * (.0105 * math.sin(math.radians(wi[i] * 7) + p['nr']) + .005 * math.sin(math.radians(wi[i] * 11) + z * 14))
            reihen.append([Vector((math.sin(math.radians(w)) * (bb * (1 + (breit - 1) * t) + .006 + fa(i)), -math.cos(math.radians(w)) * ((vo if abs(w) < 90 else hi) * (1 + (breit - .92) * t) + .008 + fa(i)), z + (.006 * math.sin(math.radians(w * 5)) if z == ende else 0))) for i, w in enumerate(wi)])
            def g(i, t=t):
                l = min(1, max(0, .5 + math.sin(math.radians(wi[i])) * (1.6 if abs(wi[i]) > 90 else .9)))
                a = min(.96, t * (2.4 if abs(wi[i]) > 90 else 1.9))
                return {'Hips': 1 - a, 'LeftUpperLeg': a * l, 'RightUpperLeg': a * (1 - l)}
            gew.append(g)
        b.klasse = fein.STOFF
        idx = [[b._punkt(q, g(i)) for i, q in enumerate(r)] for r, g in zip(reihen, gew)]
        for i in range(len(hs) - 1):
            for j in range(n):
                k = (j + 1) % n
                # links und rechts vom Berg fällt das Licht verschieden
                t = .62 if i == 0 else (1.16, 1.06, .96, .70)[j % 4] if kellner else 1 + .16 * math.cos(math.radians(wi[j] * 7 + 360 / n * 3.5) + p['nr'])
                viereck(b, [idx[i][j], idx[i][k], idx[i + 1][k], idx[i + 1][j]], hose_, t, .02)
        b.t = .35
        b._flaeche(list(reversed(idx[0])), hose_, 'Farbe')
        b.t = 1.0
        b.rumpf(bund - .036, bund + .002, lambda *a: ton(hose_, .7), .012)
        naht(b, [b.auf(bund - .030, i * 12, .0135) for i in range(31)], lambda q: Vector((q.x, q.y, 0)), faden, 'Hips', .012, .0022)
        z = bund - .017
        knopf(b, b.auf(z, 92, .013), b.lage(z, 92), .0085, ton(hose_, 2.0), 'Hips')
        b.klasse = None
    else:
        enden = {v: p.get('beinenden', {}).get(v, .065 if art == 'lang' else .20) if art in ('lang', 'hochwasser') else .655 for v in (1, -1)}
        becken, _ = hose(b, hose_, bund, m, enden, p.get('beinweite', 1.0) * (1.10 if art == 'kurz' else 1.0), weit, saum=True)
        sicht = not p.get('locker') and p['oberteil'] != 'weit'
        s_ = (p['schnalle'], 1.25) if p.get('schnalle') else ('#9a958a', 1.0) if not dick and sicht else None
        gast_guertel(b, bund, gurt, schnalle_=s_, hose_=hose_, faden=faden)
        # Hosenstall, Knopf, Eingriffe, Gesäßtaschen
        b.klasse = fein.STOFF
        def an(z, w, ab):
            q = becken(z, w)[0]
            return q + Vector((q.x, q.y, 0)).normalized() * ab
        def lage_(z, w):
            q, h = an(z, w + 5, 0) - an(z, w - 5, 0), an(z + .012, w, 0) - an(z - .012, w, 0)
            nn = q.cross(h).normalized()
            q = h.cross(nn).normalized()
            return Matrix((q, nn.cross(q), nn)).transposed()
        o = bund - .040
        lappen(b, [[an(z, w, .0030) for w in (-1, 5, 10)] for z in (o, .895, .872, .856)], (0, -1, 0), hose_, 'Hips', 1.05)
        naht(b, [an(o, 10, .0042), an(.892, 10, .0042), an(.868, 8.5, .0042), an(.852, 3, .0042)], (0, -1, 0), faden, 'Hips', .009, .0022)
        strich(b, [an(o, -1.5, .0034), an(.89, -1.5, .0034), an(.848, 0, .0034)], .0045, (0, -1, 0), hose_, 'Hips', .45)
        for v in (1, -1):
            zug = [(o + .004, 24), (.898, 30), (.880, 42), (.870, 58), (.866, 74)]
            strich(b, [an(z, v * w, .0030) for z, w in zug], .0075, b.lage(.89, v * 48) @ Z, hose_, 'Hips', .42)
            for d in (.006, .011):
                naht(b, [an(z - d, v * (w - d * 300), .0026) for z, w in zug], b.lage(.89, v * 48) @ Z, faden, 'Hips', .010, .0020)
            if sicht or not dick:
                zz = .872 if bund > .93 else .862
                tasche(b, an(zz, v * 146, .0015), lage_(zz, v * 146), .082, .078, hose_, beingewicht(zz, an(zz, v * 146, 0).x), klappe=p['nr'] % 3 == 0, knopf_=None if p['nr'] % 3 else '#b8a070', faden=faden, dick=.0050, t=.94)
                if p['nr'] % 3:
                    b.klasse = fein.METALL
                    for dx in (-.036, .036):
                        q = an(zz, v * 146, .0015) + lage_(zz, v * 146) @ Vector((dx, .034, .0060))
                        b.kasten(q, (.0045, .0045, .002), '#a8743a', 'Hips', rot=lage_(zz, v * 146))
                    b.klasse = fein.STOFF
        b.klasse = None
    for s, v in (('Left', 1), ('Right', -1)):
        o, u, fu = s + 'UpperLeg', s + 'LowerLeg', s + 'Foot'
        halb = {o: .5, u: .5}
        x = lambda z, y=0.0: (beinachse(v, z, weit), y, z)
        if art in ('lang', 'hochwasser'):
            if enden[v] > .10:
                strumpf = p.get('strumpf', haut if art == 'lang' else '#8f3a34')
                nacktbein(b, strumpf, v, p.get('mager', 1) * (.96 if m < 1 else 1.05), enden[v] + .06, weit)
                if strumpf != haut:
                    buendchen(b, x(enden[v] - .028, .014), X, Y, Z, .0445 * p.get('mager', 1), .0490 * p.get('mager', 1), .026, strumpf, u, 18)
            if p.get('flicken'):
                # Aufgesetzter Flicken mit Heftstichen
                q, f = Vector(x(.505, -.088 * m)), ton(hose_, p['flicken'])
                b.klasse = fein.STOFF
                b.kasten(q, (.070 * m, .010, .086), f, halb, rot=rot('y', v * 6), spitz=(.94, 1.0))
                R = rot('y', v * 6)
                ek = [q + R @ Vector((a * .029 * m, -.0062, c * .036)) for a, c in ((-1, -1), (1, -1), (1, 1), (-1, 1), (-1, -1))]
                naht(b, ek, (0, -1, 0), '#e8dcc0', halb, .013, .0030)
                b.klasse = None
        else:
            ab_ = len(b.v)
            nacktbein(b, haut, v, m, {'kurz': .72, 'rock_kurz': .76, 'rock_knie': .66}[art], weit)
            if rock:  # bleibt auch unter Rock und Strumpf ganz, siehe Entkleidung.gd
                b.sicher.update(range(ab_, len(b.v)))
            if p.get('socken'):
                hoch, c = p.get('sockenhoehe', .17), p['socken']
                b.klasse = fein.STOFF
                form = ((.06, (.040, .046, .012)), (.12, (.039, .044, .012)), (.20, (.047, .053, .013)), (.30, (.056, .062, .014)))
                k = max(m, .9) * 1.04
                zs = [.065 + (hoch - .065) * i / max(2, round((hoch - .065) / .026)) for i in range(max(2, round((hoch - .065) / .026)) + 1)]
                stoffrohr(b, [(x(z, kurve(z, form)[2] + .003), kurve(z, form)[0] * k + .002, kurve(z, form)[1] * k + .004, u) for z in zs], c, X, Y, 14, .0016, (1.04, .94))
                buendchen(b, x(hoch, kurve(hoch, form)[2] + .003), X, Y, Z, kurve(hoch, form)[0] * k + .003, kurve(hoch, form)[1] * k + .005, .030, c, u, 20)
                if c.startswith('#') and sum(farbe(c)[:3]) > .9:
                    for d in (.030, .044):
                        buendchen(b, x(hoch - d, kurve(hoch - d, form)[2] + .003), X, Y, Z, kurve(hoch - d, form)[0] * k + .0025, kurve(hoch - d, form)[1] * k + .0045, .008, p.get('schuhakzent', '#b8402e'), u, 14, False, .002)
                b.klasse = None
        if p.get('fuesse'):
            p['fuesse'](b, v, fu)
            continue
        art_ = p.get('schuhart', 'turn' if p['nr'] % 2 else 'leder')
        akzent = p.get('schuhakzent', ('#b8402e', '#2f6fb0', '#3f7d5a', '#8a8f98')[p['nr'] // 2 % 4]) if art_ == 'turn' else None
        schuh(b, v, fu, schuhe, sohle, art_, .94 if b.frau else 1.0, 1.0, akzent, '#e8e2d6' if art_ == 'turn' else ton(schuhe, 1.9))


def gastkopf(b):
    p, g, h = b.p, 'Head', b.p['haut']
    dick, frau, art = p['bau'] == 'dick', b.frau, p['art']
    ab = len(b.v)
    ki = p.get('kiefer', 1.0) * (1.1 if art == 'schlaeger' else 1.0) * (.90 if frau else 1.0) * (1.12 if dick else 1.0)
    wa = (1.07 if dick else .97 if frau else 1.0) * (1 + (ki - 1) * .35)
    vorn = -.108
    f0, f1 = schaedel(b, h, .97 if frau else 1.0, ki)
    c = b.c
    if c:
        charakter.forme_schaedel(b, ab, c)
    if p.get('eingefallen'):
        # Wangen und Schläfen nach innen, Jochbeine stehen vor
        for i in range(ab, len(b.v)):
            q = b.v[i]
            k = max(0, min(1, (abs(q.x) - .035) / .035)) * (1 if q.y < .03 else .25)
            tief = math.exp(-((q.z - 1.642) / .034) ** 2) * .024 + math.exp(-((q.z - 1.800) / .040) ** 2) * .008 - math.exp(-((q.z - 1.706) / .022) ** 2) * .008
            b.v[i] = Vector((q.x - math.copysign(tief * k * p['eingefallen'], q.x), q.y + max(0, tief) * k * .5, q.z))
    if dick or p.get('doppelkinn'):
        q = 1.0 if p.get('doppelkinn') else .55
        weichform(b, [((0, -.026, 1.520), .048 * (1 + q * .3), .040 + .012 * q, {'Neck': .4, g: .6}), ((0, -.032, 1.534), .064 * (1 + q * .3), .053 + .014 * q, {'Neck': .3, g: .7}), ((0, -.035, 1.552), .074 * (1 + q * .3), .057 + .018 * q, g), ((0, -.034, 1.570), .076 * (1 + q * .22), .058 + .016 * q, g), ((0, -.028, 1.592), .072 * ki, .060, g)],
                  h, n=18 if b.knapp else 24, stufen=1, eckig=.86, rau=.003, nr=p['nr'], toene=(.92,))
    n = p.get('nase', 1.0)
    if c:
        charakter.gastnase(b, h, c.get('nase', 'gerade'), (.90 if frau else 1.0) * (1 + (n - 1) * .35), p.get('nasenfarbe'), 0 if frau or p['nr'] % 3 else .005)
    else:
        nase(b, h, (.88 if frau else 1.0) * (1 + (n - 1) * .75), p.get('nasenfarbe'), 0 if frau or p['nr'] % 3 else .005, 1 + (n - 1) * .25)
    # Augen, Lider, Brauen
    ar0 = ar = .0255 * (1.22 if art == 'aengstlich' else 1.0) * (1.05 if frau else 1.0)
    braue = p.get('braue', p['haar'] if p['haar'] else '#3a2a1e')
    ges = p.get('gesicht', {})
    for v in (1, -1):
        # Abweichungen je Seite: gesicht = {'auge': {1: Größe, -1: Größe}, 'blick', 'lid', 'braue_w', 'braue_z'}
        je = lambda n, sonst: ges[n].get(v, sonst) if n in ges else sonst
        ar = ar0 * je('auge', 1.0)
        bx, bz = je('blick', (0, .001) if art != 'meckerer' else (v * .002, -.004))
        zu = je('lid', {'meckerer': .22, 'schlaeger': .40, 'aengstlich': .80}[art])
        neig = je('braue_w', {'meckerer': 4, 'schlaeger': 20, 'aengstlich': -20}[art])
        blickseite(b, h, v, ar, ges.get('augapfel', '#efe8dc'), ges.get('iris', ('#4a3424', '#3f5a4a', '#46607a', '#5a4030')[p['nr'] % 4]), (math.degrees(math.asin(max(-.8, min(.8, bx / ar)))), math.degrees(math.asin(max(-.8, min(.8, bz / ar))))),
                   math.degrees(math.asin(min(.95, zu))), {'meckerer': -16, 'schlaeger': -22, 'aengstlich': -44}[art], 0, braue, neig, je('braue_z', 0) + (.004 if art == 'aengstlich' else 0), p.get('brauenhoehe', .012 if frau else .018), ges.get('sack'), frau, .048, saecke=c.get('saecke', .4) if c else .5)
        oh = p.get('ohren', 1.0)
        if c:
            charakter.gastohr(b, v, (v * .102, .012, 1.722), .068 * (1 + (oh - 1) * .5), h, .22 + (oh - 1) * .45, 1.0 if frau else 1.4)
        else:
            ohr(b, v, (v * .102, .016, 1.722), .068 * (1 + (oh - 1) * .5), h, g, .22 + (oh - 1) * .45)
    ar = ar0
    if p.get('balken'):
        ab_ = len(b.v)
        for i in range(13):
            x_ = (i - 6) * .0098
            q = Vector((x_, hautpunkt(b, x_, 1.796).y - .004 - .004 * (abs(x_) < .02), 1.7935 + (.004 if i % 2 else -.002) - abs(x_) * .03))
            bueschel(b, q, (.9 if x_ >= 0 else -.9, -.35, .55 + .2 * (i % 2)), .030, .020, .013, braue, g, (0, .10, -.30), 3, Z, .5, i)
        braue_formen(b, ab_)
    # Mund: (Art, halbe Breite, Bogen, Öffnung, Schieflage)
    m = ges.get('mund') or art
    a_, w_, c_, o_, s_ = {'grinsen': ('zahn', .042, .013, .014, 0), 'laecheln': ('strich', .038, .009, .003, 0), 'schief': ('strich', .036, .002, .004, .010), 'offen': ('reden', .034, .002, .034, 0), 'jubel': ('reden', .037, .009, .038, 0),
                          'aengstlich': ('loch', .020, .001, .020, 0), 'meckerer': ('strich', .034, -.009, .003, 0), 'schlaeger': ('zahn', .038, -.009, .010, 0)}[m]
    ab_ = len(b.v)
    mund(b, h, a_, w_ * (.92 if frau else 1.0) * (1 + (ki - 1) * .5), 1.634, bogen=c_, offen=o_, schief=s_, lippe=mischen(h, '#a02a3c', .60) if frau else None, voll=c.get('lippen', 1.0) if c else 1.0)
    if c:
        b.flach.update(range(ab_, len(b.v)))
        haut_ = charakter.Haut(b, f0)
        haut_.nicht = farbe(braue) if isinstance(braue, str) else braue
        charakter.falten(b, haut_, h, dict(c, augenmass=ar0))
    # Bärte
    bart = p.get('bart')
    bf = p.get('bartfarbe', p['haar'])
    if bart == 'voll':
        vollbart(b, bf, .85)
    elif bart == 'haengend':
        for v in (1, -1):
            schnurrbart(b, bf, v, ((.004, 1.659, .9, -.25, .026), (.014, 1.660, 1.0, -.12, .028), (.026, 1.658, 1.0, -.45, .026), (.036, 1.654, .55, -1.0, .034), (.043, 1.645, .22, -1.0, .036), (.046, 1.628, .05, -1.0, .034), (.040, 1.634, .10, -1.0, .034)))
    elif bart == 'schmal':
        for v in (1, -1):
            schnurrbart(b, bf, v, ((.003, 1.656, 1.0, -.18, .020), (.013, 1.656, 1.0, -.16, .021), (.024, 1.654, 1.0, -.22, .021), (.034, 1.651, 1.0, -.10, .022)), .0062)
    elif bart == 'schnauzer':
        for v in (1, -1):
            b.loft([((v * .004, vorn - .016, 1.657), .013, .017, g, .3), ((v * .034, vorn - .014, 1.650), .016, .016, g, .3), ((v * .060, vorn - .004, 1.634), .011, .012, g, .3), ((v * .070, vorn + .002, 1.622), .004, .005, g, .3)], bf, Z, Y)
    elif bart == 'kinn':
        for i, (z, zahl, br, l) in enumerate(((1.606, 3, .020, .022), (1.594, 5, .044, .028), (1.578, 5, .052, .034), (1.564, 4, .038, .032))):
            for j in range(zahl):
                x = (j - (zahl - 1) / 2) / max(1, zahl - 1) * br
                q = hautpunkt(b, x, max(1.572, z), -.108)
                bueschel(b, (q.x, q.y + .003, z), (x * 6, -.22, -1), l * (1 - abs(x) * 5), .017, .012, (bf, ton(bf, 1.5), ton(bf, .75))[(i + j) % 3], g, (0, .1, 0), 3, X, .2, i * 7 + j)
    elif not frau and p['nr'] % 3 != 1:
        stoppeln(b, f0, f1, c.get('stoppeln', 34) if c else 24, mischen(bf or '#4a3a30', h, .25), p['nr'])
    haar_ab = len(b.f)
    gast_haare(b)
    if c and p['haar'] and len(b.f) > haar_ab:
        charakter.straehnen(b, haar_ab, p['haar'], p['frisur'], p['nr'], c.get('haar', 1.0))
    gast_kopfsachen(b, vorn, ar)
    for q in c.get('kopf', ()) if c else ():
        charakter.kram_kopf(b, haut_, *q)
    if p.get('kopf_extra'):
        b.weich = True
        p['kopf_extra'](b, vorn, ar)
        b.weich = False
    # Größe des Kopfs und langer Hals
    k = (1.09 if dick else 1.0) * p.get('kopf', 1.0)
    fuss = Vector((0, 0, 1.560))
    for i in range(ab, len(b.v)):
        if g in b.gew[i] or 'Neck' in b.gew[i]:
            t = b.gew[i].get(g, 0) + b.gew[i].get('Neck', 0)
            b.v[i] = b.v[i] + ((fuss + (b.v[i] - fuss) * k + Z * p.get('hals', 0)) - b.v[i]) * t
    # Hals
    d = p.get('nacken', 1.0) * (.86 if frau else 1.0) * (1.18 if dick else .90 if p['bau'] == 'dünn' else 1.0)
    ho = p.get('hals', 0)
    b.klasse = fein.HAUT
    weichform(b, [((0, .016, 1.470), .104 * d, .080 * d, 'UpperChest'), ((0, .014, 1.500), .080 * d, .070 * d, 'UpperChest'), ((0, .011, 1.526), .0600 * d, .061 * d, 'Neck'), ((0, .008, 1.560 + ho * .6), .0560 * d, .058 * d, {'Neck': .5, g: .5}), ((0, .006, 1.610 + ho), .0560 * d, .058 * d, g)], h, n=18, stufen=2, eckig=.95)
    for v in (1, -1):
        # Halsmuskel vom Ohr zum Brustbein, Kehle dazwischen dunkler
        q = [(v * .050 * d, -.018 * d, 1.600 + ho), (v * .038 * d, -.037 * d, 1.560 + ho * .6), (v * .022 * d, -.046 * d, 1.522), (v * .010 * d, -.052 * d, 1.488)]
        glieder(b, q, [.004 * d, .0085 * d, .0080 * d, .004 * d], X, h, 'Neck', 6, (1.04, 1.02, .97, .95, .97, 1.02), kappen=(False, False))
    if p.get('adamsapfel') or not frau and not dick:
        kehle = 1.0 if p.get('adamsapfel') else .62
        weichform(b, [((0, -.046 * d, 1.522 + ho * .6), .004, .005, 'Neck'), ((0, -.052 * d - .006 * kehle, 1.538 + ho * .6), .0085, .0085 * kehle + .002, 'Neck'), ((0, -.050 * d - .002 * kehle, 1.556 + ho * .6), .006, .006, 'Neck')], ton(h, 1.04), n=8, stufen=2)
    b.klasse = None
    b.scheitel = 1.56 + (1.892 - 1.56) * k + ho


def misch(a, b, t):
    p, q = (tuple(int(h.lstrip('#')[i:i + 2], 16) for i in (0, 2, 4)) for h in (a, b))
    return '#%02x%02x%02x' % tuple(round(x + (y - x) * t) for x, y in zip(p, q))


def schnurrbart(b, col, v, stellen, breit=.0090):
    """Halber Schnurrbart aus Büscheln: (x, Höhe, Richtung quer, Richtung hoch, Länge)"""
    for i, (x, z, rx, rz, l) in enumerate(stellen):
        q = hautpunkt(b, v * x, z, -.112)
        bueschel(b, q + Vector((0, -.003, 0)), (v * rx, -.10, rz), l, breit * 1.5, breit * 1.3, (col, ton(col, 1.45), ton(col, .75))[i % 3], 'Head', (0, .12, -.10), 3, (0, .2, 1) if abs(rz) < .5 else X, .18, i)


def gast_haare(b):
    p, g = b.p, 'Head'
    art, c = p['frisur'], p['haar']
    if art == 'glatze':
        return
    hell, dunkel = ton(c, 1.45), ton(c, .68)
    random.seed(p['nr'])
    def kappe(d=0.0, hoch=0.0, tief=1.64, col=c):
        form([((0, .056, tief), .092 + d, .056 + d, g, .3), ((0, .040, 1.700), .112 + d, .082 + d, g, .3), ((0, .030, 1.762), .117 + d, .096 + d, g, .3), ((0, .020, 1.832), .115 + d, .110 + d, g, .3), ((0, .014, 1.878 + hoch * .6), .098 + d, .100 + d, g, .3),
                ((0, .014, 1.898 + hoch), .062 + d, .066 + d, g, .3)], col)
    def form(ringe, col, u=X, v=Y):
        """Haarmasse mit Rillen, läuft glatt durch die Ringe"""
        if len(ringe) > 1 and ringe[-1][0][2] > 1.89 and abs(ringe[-1][0][0]) < .001:
            m, ru, rv = ringe[-1][:3]
            ringe = [*ringe, ((m[0], m[1], m[2] + .004), ru * .45, rv * .45, g)]
        gross = max(max(q[1], q[2]) for q in ringe)
        weichform(b, [q[:4] for q in ringe], col, u, v, n=(24 if b.knapp else 30) if gross > .10 else (15 if b.knapp else 18) if gross > .05 else 11, stufen=2 if len(ringe) > 5 or b.knapp else 3, rille=.0030 if gross > .05 else .0018, eckig=.84, rau=.004, nr=p['nr'])
    def lappen_(m, groesse, col, g_=g, rot=None, spitz=(1, 1)):
        """Flaches Haarstück als Büschel, das von der Oberkante nach unten fällt"""
        R, m = rot or Matrix.Identity(3), Vector(m)
        gx, gy, gz = groesse
        quer = X if gx > gy else Y
        bueschel(b, m + R @ Z * gz * .5, R @ -Z, gz * 1.12, max(gx, gy) * 1.05, min(gx, gy) * 1.1, col, g_, (0, 0, 0), 4 if max(gx, gy) > .03 else 3, R @ quer, .10, p['nr'])
    def pony(z, tiefe=.05, breite=.19, teile=5, schraeg=0):
        for i in range(teile):
            t = (i + .5) / teile - .5
            oben_ = z + tiefe * .95 + abs(t) * schraeg + .014
            hq = hautpunkt(b, t * breite * .9, min(1.86, oben_), -.095)
            q = Vector((t * breite, hq.y - .004, oben_))
            bueschel(b, q, (t * .5 + .12, -.10, -1), tiefe * (1.05 + .34 * ((i * 7 + p['nr']) % 3) / 2) + .012, breite / teile * 1.45, .016, hell if i % 2 else c, g, (.10, .02, 0), 4, X, .16, p['nr'] + i)
    def seiten(z, breite=.028, tiefe=.085, unten=1.0, gew=None):
        for v in (1, -1):
            form([((v * .112 * unten, .018, z), breite * .7, tiefe * .72, gew or g), ((v * .121, .012, (z + 1.76) / 2 + .02), breite, tiefe, g), ((v * .110, .012, 1.80), breite * .9, tiefe, g), ((v * .088, .012, 1.862), breite * .8, tiefe * .7, g)], c)
    def straehne(q, r, l, d, col, breit=1.6):
        q, r = Vector(q), Vector(r).normalized()
        n_ = Vector((q.x, q.y - .015, (q.z - 1.76) * 1.2)).normalized()
        quer = r.cross(n_)
        bueschel(b, q, r, l, d * breit * 1.5, d * 1.05, col, g, -n_ * .16 if r.dot(n_) < .7 else (0, .10, -.12), 4, quer if quer.length > .1 else None, .30, p['nr'])
    if art == 'zopf_hoch':
        kappe()
        pony(1.835, .030, .17, 5, .02)
        form([((0, .090, 1.862), .030, .030, g), ((0, .112, 1.880), .034, .034, g)], '#c9465a')
        form([((0, .105, 1.880), .026, .026, g), ((0, .160, 1.880), .046, .040, g), ((0, .188, 1.800), .052, .040, g), ((0, .180, 1.690), .044, .034, g), ((0, .168, 1.600), .030, .022, g), ((0, .172, 1.540), .010, .008, g)], c, X, Vector((0, .75, .66)).normalized())
    elif art == 'bob':
        kappe(.004)
        seiten(1.605, .026, .098)
        form([((0, .078, 1.590), .114, .046, g), ((0, .078, 1.70), .124, .056, g), ((0, .050, 1.82), .118, .080, g)], c)
        pony(1.800, .062, .20, 6)
    elif art == 'seitenscheitel':
        kappe(.002, .004)
        for i in range(5):
            straehne((.050 - i * .004, -.052 + i * .030, 1.897), (-1, -.10 + i * .06, .06), .135, .017, hell if i % 2 else c)
        straehne((.052, -.072, 1.885), (-.95, -.16, -.10), .120, .020, c)
        straehne((.058, -.050, 1.888), (1, -.2, -.55), .065, .016, c)
        for v in (1, -1):
            q = hautstrahl(b, v * 66, 1.735)
            lappen_((q.x, q.y, 1.735), (.012, .040, .100), dunkel, g)
    elif art == 'locken':
        kappe(-.004)
        n = 0
        for z, rr, k in ((1.700, .118, 6), (1.765, .124, 7), (1.830, .116, 7), (1.885, .078, 5), (1.910, .02, 1)):
            for i in range(k):
                w = math.tau * (i + .5 * (n % 2)) / k
                x_, y_ = math.sin(w) * rr, .018 + math.cos(w) * rr
                if z < 1.80 and y_ < -.030:
                    continue
                b.kugel((x_, y_, z + random.uniform(-.008, .008)), random.uniform(.038, .046), (hell, c, dunkel)[(i + n) % 3], g, 8, 5, rot=rot('z', random.uniform(0, 60)))
            n += 1
    elif art == 'hochstehend':
        kappe(-.002, 0, 1.655)
        for i in range(5):
            for j in range(2):
                straehne(((i - 2) * .036, -.066 + j * .040, 1.862 + j * .014), ((i - 2) * .12, -.28 + j * .16, 1), .092 - abs(i - 2) * .010 - j * .018, .020, hell if (i + j) % 2 else c, 1.25)
    elif art == 'wellen':
        kappe(.006, .006)
        for v in (1, -1):
            form([((v * .104, .010, 1.572), .022, .060, g), ((v * .132, .010, 1.612), .032, .082, g), ((v * .116, .012, 1.660), .028, .078, g), ((v * .138, .012, 1.712), .034, .088, g), ((v * .118, .010, 1.766), .032, .090, g), ((v * .126, .006, 1.812), .030, .092, g), ((v * .084, .006, 1.880), .040, .080, g)], c)
        form([((0, .090, 1.575), .104, .036, g), ((0, .110, 1.625), .120, .048, g), ((0, .092, 1.680), .118, .046, g), ((0, .104, 1.740), .124, .056, g), ((0, .060, 1.830), .118, .080, g)], c)
        for v, l in ((1, .15), (-1, .10)):
            straehne((-.025, -.076, 1.892), (v, -.14, -.42 if v > 0 else -.75), l, .022, hell)
    elif art == 'mittelscheitel':
        kappe(.002)
        for v in (1, -1):
            form([((v * .124, -.034, 1.672), .014, .036, g), ((v * .130, -.022, 1.740), .022, .064, g), ((v * .112, -.026, 1.815), .026, .076, g), ((v * .064, -.030, 1.888), .042, .066, g), ((v * .020, -.026, 1.908), .020, .056, g)], c)
            straehne((v * .012, -.080, 1.892), (v, -.24, -.62), .118, .017, hell)
        form([((0, .090, 1.640), .100, .034, g), ((0, .088, 1.74), .120, .050, g)], c)
    elif art == 'lang':
        kappe(.003)
        form([((0, .128, 1.270), .070, .018, {'UpperChest': 1}), ((0, .132, 1.36), .108, .028, {'UpperChest': 1}), ((0, .122, 1.47), .124, .036, {'UpperChest': .6, g: .4}), ((0, .100, 1.58), .126, .046, {g: 1}), ((0, .080, 1.72), .126, .060, g), ((0, .050, 1.84), .116, .080, g)], c)
        for v in (1, -1):
            form([((v * .096, -.108, 1.330), .018, .012, 'UpperChest'), ((v * .106, -.108, 1.400), .032, .018, 'UpperChest'), ((v * .118, -.060, 1.500), .028, .040, {'UpperChest': .5, g: .5}), ((v * .124, -.022, 1.62), .024, .066, g), ((v * .122, -.012, 1.76), .024, .078, g), ((v * .074, -.030, 1.876), .044, .066, g), ((v * .020, -.026, 1.906), .022, .056, g)], hell)
    elif art == 'geflochten':
        kappe(-.001)
        b.zopf([(0, y, 1.735 - i * .058) for i, y in enumerate((.146, .158, .172, .180, .176, .166, .160, .156))], c, hell, '#c9a45a', .38)
    elif art == 'kranz':
        form([((0, .062, 1.645), .096, .058, g, .3), ((0, .046, 1.700), .117, .080, g, .3), ((0, .042, 1.765), .121, .086, g, .3), ((0, .044, 1.800), .113, .080, g, .3)], c)
        for v in (1, -1):
            lappen_((v * .114, .000, 1.768), (.022, .050, .058), hell, g, spitz=(.8, .8))
        for i in range(3):
            straehne((-.070, -.030 + i * .030, 1.862), (1, -.05, .28), .105, .004, dunkel, 2.0)
    elif art == 'alt':
        # Weißer Kranz, tiefe Geheimratsecken, vorn ein Rest, am Hinterkopf ein Loch
        form([((0, .062, 1.640), .098, .060, g, .3), ((0, .046, 1.700), .119, .082, g, .3), ((0, .040, 1.765), .124, .090, g, .3), ((0, .040, 1.825), .116, .084, g, .3), ((0, .046, 1.850), .103, .070, g, .3)], c)
        form([((0, -.070, 1.872), .030, .026, g, .3), ((0, -.050, 1.897), .036, .040, g, .3), ((0, -.030, 1.904), .026, .034, g, .3)], c)
        b.kugel((0, .110, 1.822), .056, ton(b.p['haut'], 1.04), g, 9, 5, skal=(1.05, .52, .92))
        for i in range(4):
            straehne(((i - 1.5) * .016, -.060, 1.896), ((i - 1.5) * .35 + .3, .8, .06), .075, .010, hell if i % 2 else c)
        for v in (1, -1):
            lappen_((v * .118, -.026, 1.760), (.022, .052, .070), hell, g, spitz=(.8, .8))
            for i in range(3):
                straehne((v * .112, .010 + i * .040, 1.790), (v * .8, .35, -.5 + i * .2), .052, .014, dunkel if i == 1 else hell)
    elif art == 'zoepfe':
        kappe(.002, .002)
        lappen_((0, -.074, 1.884), (.046, .044, .040), dunkel, g, rot=rot('x', 34), spitz=(.6, 1))
        for v in (1, -1):
            straehne((v * .008, -.082, 1.890), (v, .02, -.50), .125, .022, hell)
            straehne((v * .010, -.050, 1.904), (v, .15, -.42), .125, .024, c)
            lappen_((v * .114, .002, 1.690), (.040, .062, .060), c, g, spitz=(1.0, .9))
            b.zopf([(v * x_, y, z) for x_, y, z in ((.128, -.010, 1.650), (.138, -.028, 1.598), (.140, -.060, 1.546), (.130, -.094, 1.494), (.118, -.126, 1.442), (.110, -.146, 1.390), (.104, -.160, 1.338), (.100, -.168, 1.286))], c, hell, ('#2f5f9a', '#e0b030')[v > 0], .22)
    elif art == 'gel':
        kappe(.001, .002)
        for i in range(7):
            straehne(((i - 3) * .030, -.086 + abs(i - 3) * .006, 1.862 - abs(i - 3) * .005), ((i - 3) * .06, .8, .46 - abs(i - 3) * .05), .125, .015, (hell, c, ton(c, 2.6))[i % 3], 1.2)
        for i in range(4):
            straehne(((i - 1.5) * .046, .040, 1.900), ((i - 1.5) * .12, 1, -.10), .105, .017, hell if i % 2 else c, 1.3)
        for v in (1, -1):
            lappen_((v * .112, -.036, 1.730), (.016, .040, .080), c, g, spitz=(1, 1))
    elif art == 'vokuhila':
        kappe(.003, .002)
        for i in range(5):
            for j in range(2):
                straehne(((i - 2) * .034, -.076 + j * .046, 1.866 + j * .018), ((i - 2) * .22, -.10 + j * .5, 1), .058 - abs(i - 2) * .006, .020, hell if (i + j) % 2 else c, 1.3)
        W = {'UpperChest': 1.0}
        form([((0, .134, 1.375), .080, .012, W), ((0, .138, 1.42), .112, .028, {'UpperChest': .8, g: .2}), ((0, .128, 1.50), .128, .040, {'UpperChest': .4, g: .6}), ((0, .104, 1.60), .124, .050, g), ((0, .078, 1.72), .124, .062, g), ((0, .050, 1.83), .116, .080, g)], c)
        for i in range(6):
            bueschel(b, ((i - 2.5) * .036, .140, 1.425), ((i - 2.5) * .10, .30 if i % 2 else .12, -1), .085, .044, .020, hell if i % 2 else c, W, (0, .15, .05), 4, X, .3, i)
        for v in (1, -1):
            lappen_((v * .114, -.030, 1.722), (.018, .040, .100), c, g, spitz=(1, 1))
    elif art == 'flach':
        kappe(.002, -.012)
    elif art == 'wellig':
        kappe(.002, .002)
        for i in range(4):
            for j in range(4):
                x_ = (i - 1.5) * .046 + (.012 if j % 2 else -.012)
                b.kugel((x_, -.066 + j * .046, 1.884 + (.014 if 0 < j < 3 else 0) - abs(i - 1.5) * .010), .034, hell if (i + j) % 2 else c, g, 8, 5, skal=(1.15, 1, .72))
        for v in (1, -1):
            lappen_((v * .110, -.030, 1.735), (.016, .036, .062), dunkel, g)
    elif art == 'igel':
        kappe(-.004, -.012, 1.665)
        for z, rr, k in ((1.800, .104, 9), (1.850, .084, 8), (1.878, .046, 5), (1.884, .0, 1)):
            for i in range(k):
                w = math.tau * (i + (.5 if z == 1.850 else 0)) / k
                x_, y_ = math.sin(w) * rr, .014 + math.cos(w) * rr
                if z < 1.82 and y_ < -.05:
                    continue
                bueschel(b, (x_, y_, z), (x_ * 6, (y_ - .014) * 6, 1), .050, .036, .016, hell if i % 2 else c, g, (0, 0, .05), 3, None, .5, i)
    elif art == 'zurueck':
        kappe(.003, .004)
        for i in range(1, 5):
            straehne(((i - 2.5) * .034, -.084 + abs(i - 2.5) * .008, 1.868 - abs(i - 2.5) * .006), ((i - 2.5) * .10, 1, .17), .165, .016, hell if i % 2 else c, 1.3)
        form([((0, .112, 1.640), .070, .020, g), ((0, .114, 1.700), .095, .032, g)], dunkel)
    elif art == 'geschoren':
        kappe(-.006, -.012, 1.66, dunkel)
    elif art == 'halb_lang':
        kappe(-.003, 0, 1.66, dunkel)
        form([((.108, -.028, 1.470), .012, .024, {'UpperChest': .5, g: .5}), ((.128, -.014, 1.550), .022, .052, g), ((.134, -.006, 1.660), .028, .078, g), ((.128, -.006, 1.770), .030, .086, g), ((.088, -.004, 1.880), .046, .088, g), ((.010, -.002, 1.914), .044, .084, g), ((-.034, 0, 1.900), .020, .078, g)], c)
        for i in range(3):
            straehne((-.020 + i * .010, -.084, 1.900 - i * .004), (1, -.10 - i * .05, -.55 - i * .22), .130, .017, hell if i % 2 else c)
        lappen_((-.116, .020, 1.752), (.006, .090, .008), hell, g)
        lappen_((-.114, .020, 1.776), (.006, .090, .008), hell, g)
    elif art == 'pony_lang':
        kappe(.003)
        seiten(1.500, .024, .080, .96)
        form([((0, .090, 1.490), .100, .030, {'UpperChest': .3, g: .7}), ((0, .100, 1.60), .120, .044, g), ((0, .080, 1.72), .124, .058, g), ((0, .050, 1.84), .116, .080, g)], c)
        pony(1.795, .066, .205, 7)
    elif art == 'zopf_tief':
        kappe(.002)
        for v in (1, -1):
            straehne((v * .010, -.078, 1.892), (v, .10, -.62), .130, .020, hell)
        form([((0, .118, 1.655), .030, .024, g), ((0, .140, 1.650), .028, .024, g)], '#3a4560')
        form([((0, .148, 1.665), .024, .022, g), ((0, .166, 1.600), .040, .032, g), ((0, .166, 1.500), .042, .030, {g: .5, 'UpperChest': .5}), ((0, .166, 1.400), .032, .022, 'UpperChest'), ((0, .166, 1.330), .010, .008, 'UpperChest')], c)
    elif art == 'pony_kurz':
        kappe(.005, .004)
        pony(1.782, .078, .205, 6)
        for v in (1, -1):
            lappen_((v * .117, -.030, 1.752), (.022, .058, .092), c, g, spitz=(.9, 1))
        for i in range(4):
            straehne(((i - 1.5) * .040, .030, 1.900), ((i - 1.5) * .3, -1, .10), .110, .015, hell if i % 2 else c)
    elif art == 'zottel':
        # Fettiges, dünnes Haar klebt am Kopf, oben licht, einzelne Büschel stehen ab
        form([((0, .058, 1.650), .092, .054, g, .3), ((0, .046, 1.700), .111, .078, g, .3), ((0, .036, 1.768), .115, .090, g, .3), ((0, .030, 1.838), .110, .092, g, .3), ((0, .024, 1.884), .084, .080, g, .3), ((0, .018, 1.900), .050, .056, g, .3)], dunkel)
        ab = len(b.v)
        for i in range(26):
            w = math.radians(56 + i * 248 / 25)
            x_, y_ = math.sin(w), -math.cos(w)
            q, l = Vector((x_ * .113, .024 + y_ * .100, 1.806 - .034 * (i % 3))), random.uniform(.11, .27)
            bueschel(b, q, (x_ * random.uniform(.0, .30) + random.uniform(-.22, .22), y_ * random.uniform(.0, .25), -1), l, random.uniform(.018, .034), .010, (c, hell, dunkel)[i % 3], g, (0, 0, 0))
        # Die Spitzen liegen am Hals und stehen beim Nicken nicht nach oben
        for i in range(ab, len(b.v)):
            if b.v[i].z < 1.70:
                b.gew[i] = {'Head': .25, 'Neck': .45, 'Chest': .30} if b.v[i].z < 1.62 else {'Head': .60, 'Neck': .40}
        for i in range(13):
            w = -2.6 + i * .43
            bueschel(b, (math.sin(w) * .080, .024 - math.cos(w) * .078, 1.872), (math.sin(w) * .8 + random.uniform(-.4, .4), -math.cos(w) * .8, random.uniform(.1, 1.1)), random.uniform(.045, .092), .021, .010, (hell, c)[i % 2], g, (0, 0, -.3))
        for x_, r_, l_ in ((-.040, -.45, .075), (-.012, -.15, .100), (.020, .30, .070), (.046, .50, .085)):
            bueschel(b, (x_, -.080, 1.884), (r_, -.34, -.95), l_, .015, .007, c, g, (0, 0, 0))
    elif art == 'duenn':
        form([((0, .060, 1.650), .096, .056, g, .3), ((0, .044, 1.710), .115, .080, g, .3), ((0, .040, 1.780), .117, .088, g, .3), ((0, .046, 1.840), .108, .078, g, .3), ((0, .052, 1.878), .080, .058, g, .3)], c)
        for i in range(6):
            straehne((.082 - i * .003, -.060 + i * .026, 1.858), (-1, -.10, .24), .150, .006, hell if i % 2 else c, 1.5)


def brille(b, um, c, dick=.0032, y=-.134, glas='#9ab0b8', tiefe=.016):
    """Brillengestell aus rundem Draht: Ränder nach dem Umriss um [(x, z)], Steg, Nasenpolster, Scharniere, Bügel hinter das Ohr."""
    g = 'Head'
    b.klasse = fein.STANDARD
    for v in (1, -1):
        y_ = lambda x: y + tiefe * max(0, x / .085) ** 2
        ring = [Vector((v * x, y_(x), z)) for x, z in um]
        n = len(ring)
        m = sum(ring, Vector()) / n
        reihen = []
        for i, q in enumerate(ring):
            a = (q - m)
            a.y = 0
            a = a.normalized()
            reihen.append([b._punkt(q + a * dick * k + Y * dick * l, g) for k, l in ((1.1, -.7), (1.1, .9), (-.7, .9), (-.7, -.7))])
        for i in range(n):
            k = (i + 1) % n
            for j in range(4):
                b.t = (1.0, .7, .6, 1.25)[j]
                b._flaeche([reihen[i][j], reihen[i][(j + 1) % 4], reihen[k][(j + 1) % 4], reihen[k][j]], c, 'Farbe')
        b.t = 1.0
        # Scharnier und Bügel
        aussen = max(ring, key=lambda q: q.x * v + q.z * .4)
        b.kasten(aussen + Vector((v * .004, .003, .001)), (.010, .008, .009), c, g)
        q = [aussen + Vector((v * .007, .004, .001)), Vector((v * .1035, -.070, aussen.z + .002)), Vector((v * .1095, .000, 1.766)), Vector((v * .1110, .026, 1.758)), Vector((v * .1090, .044, 1.728))]
        glieder(b, q, [(.0024, .0040)] * 3 + [(.0026, .0034), (.0022, .0030)], X, c, g, 4, (1.2, .9, .7, .9))
        innen = min(ring, key=lambda q: q.x * v)
        glieder(b, [innen + Vector((0, .004, .004)), innen + Vector((-v * .004, .012, 0)), innen + Vector((-v * .004, .016, -.006))], [.0014, .0014, .0030], X, '#c8c0b0', g, 5)
        b.klasse = fein.GLAS
        # Lichtkante im Glas statt einer Scheibe, die Augen bleiben frei
        for d, br in ((-.004, .0036), (.006, .0018)):
            o, u = m + Vector((v * (.010 + d), -.0005, .013)), m + Vector((v * (-.008 + d), -.0005, -.012))
            strich(b, [o, u], br, (0, -1, 0), '#dce8ee', g, 1.0, False)
        b.klasse = fein.STANDARD
    i_ = min(x for x, _ in um)
    zi = max(z for x, z in um if x < i_ + .010)
    glieder(b, [(-i_, y, zi - .003), (-i_ * .4, y - .003, zi + .002), (i_ * .4, y - .003, zi + .002), (i_, y, zi - .003)], [dick] * 4, Z, c, g, 5, (1.1, .9, .7, .7, .9))
    b.klasse = None


def gast_kopfsachen(b, vorn, ar):
    p, g = b.p, 'Head'
    if p.get('brille') == 'schmal':
        brille(b, [(.012, 1.757), (.018, 1.765), (.050, 1.7665), (.080, 1.7635), (.0855, 1.756), (.082, 1.738), (.072, 1.730), (.030, 1.728), (.016, 1.736)], '#1c1c24', .0034, vorn - .028)
    elif p.get('brille') == 'rund':
        brille(b, [(.049 + math.cos(math.tau * i / 14) * .0355, 1.749 + math.sin(math.tau * i / 14) * .0355) for i in range(14)], '#1c1c24', .0036, vorn - .030)
    if p.get('ohrringe'):
        b.klasse = fein.METALL
        for v in (1, -1):
            b.ring((v * .126, .008, 1.655), rot('y', 90, 'z', v * 20), .030, .0042, p['ohrringe'], g, 18)
            b.kugel((v * .1235, .006, 1.686), .0052, p['ohrringe'], g, 6, 4)
            b.kugel((v * .127, .008, 1.624), .0070, ton(p['ohrringe'], 1.3), g, 7, 4)
        b.klasse = None
    if p.get('stirnband'):
        b.klasse = fein.STOFF
        c = p['stirnband']
        weichform(b, [((0, .006, 1.796), .117, .119, g), ((0, .006, 1.800), .1225, .1255, g), ((0, .007, 1.818), .1235, .1265, g), ((0, .008, 1.836), .119, .124, g), ((0, .008, 1.840), .113, .118, g)], c, n=24 if b.knapp else 30, stufen=1, rille=.0018)
        for z, k in ((1.810, 0), (1.826, -.0012)):
            weichform(b, [((0, .0065, z - .003), .1240 + k, .1272 + k, g), ((0, .0065, z), .1255 + k, .1287 + k, g), ((0, .0067, z + .003), .1240 + k, .1272 + k, g)], ton(c, 2.2), n=24 if b.knapp else 30, stufen=1, unten=False, oben=False)
        # Knoten hinten mit zwei Enden
        b.kugel((0, .138, 1.818), .016, c, g, 7, 4, skal=(1.1, .7, .9))
        for v in (1, -1):
            weichform(b, [((v * .008, .140, 1.812), .008, .003, g), ((v * .022, .146, 1.782), .013, .003, g), ((v * .030, .142, 1.748), .010, .003, g)], ton(c, 1.15), n=8, stufen=2)
        b.klasse = None
    if p.get('pflaster'):
        b.klasse = fein.STOFF
        R = rot('y', 8, 'x', -18)
        m, c = Vector((0, vorn - .036, 1.722)), p['pflaster']
        # quer über den Nasenrücken geknickt
        for v in (1, -1):
            lappen(b, [[m + Vector((v * x, y, z + dz + v * x * .14)) for x, y in ((0, 0), (.012, .003), (.022, .015), (.033, .025))] for z, dz in ((-.011, 0), (.011, 0))], (v * .3, -1, .2), c, g)
            for i in range(4):
                q = m + Vector((v * (.024 + .006 * (i % 2)), .016 + .006 * (i % 2) - .0016, v * .004 - .005 + .010 * (i // 2)))
                b.plaettchen([q + Vector((a * .0012, 0, c_ * .0012)) for a, c_ in ((-1, -1), (1, -1), (1, 1), (-1, 1))], (v * .4, -1, 0), ton(c, .6), g)
        lappen(b, [[m + Vector((x, y - .0022, z + x * .14)) for x, y in ((-.012, .003), (0, 0), (.012, .003))] for z in (-.008, .008)], (0, -1, .2), ton(c, 1.25), g)
        b.klasse = None
    if p.get('basecap'):
        muetze(b, '#6b2a3e', '#a8a29c', '#26263a')


def muetze(b, d, front, schirm, z0=1.800):
    """Schirmmütze: sechs Bahnen mit Nähten, Frontfeld, Knopf, Luftlöcher, gewölbter Schirm mit Steppnähten, Verschluss hinten."""
    g = 'Head'
    b.klasse = fein.STOFF
    n = 24
    form = ((z0 - .006, (.122, .120, .124)), (z0 + .020, (.1235, .1215, .1250)), (z0 + .060, (.1170, .1160, .1160)), (z0 + .098, (.0960, .0960, .0960)), (z0 + .122, (.0600, .0600, .0600)), (z0 + .131, (.0220, .0220, .0220)))
    def ort(z, w, ab=0.0):
        br, vo, hi = kurve(z, form)
        s, c = math.sin(w), math.cos(w)
        k = .0024 * abs(math.sin(w * 3)) ** .5  # zwischen den Nähten wölbt sich die Bahn
        return Vector((s * (br + k + ab), .012 - c * ((vo if c > 0 else hi) + k + ab), z))
    hs = [z0 - .006, z0 + .008, z0 + .026, z0 + .045, z0 + .064, z0 + .082, z0 + .098, z0 + .112, z0 + .123, z0 + .130]
    reihen = [[b._punkt(ort(z, math.tau * i / n), g) for i in range(n)] for z in hs]
    for i in range(len(hs) - 1):
        for j in range(n):
            k = (j + 1) % n
            vorn = j < 4 or j >= 20
            viereck(b, [reihen[i][j], reihen[i][k], reihen[i + 1][k], reihen[i + 1][j]], front if vorn and i > 0 else d if i else ton(d, .65), 1.0 if j % 4 in (1, 2) else .90)
    b._flaeche(list(reihen[-1]), d, 'Farbe')
    b._flaeche(list(reversed(reihen[0])), ton(d, .4), 'Farbe')
    for i in range(6):
        w = math.tau * i / 6
        for s in (-1, 1):
            naht(b, [ort(z, w + s * .035 * min(3, .12 / max(.03, kurve(z, form)[0])), .0016) for z in hs[1:-1]], lambda q: Vector((q.x, q.y - .012, .02)), ton(d, 1.9), g, .010, .0020)
        w += math.tau / 12
        o = ort(z0 + .078, w, .0014)
        nn = Vector((o.x, o.y - .012, .06)).normalized()
        R = nn.to_track_quat('Z', 'Y').to_matrix()
        for r_, c in ((.0052, ton(d, 1.7)), (.0026, '#120c10')):
            b.plaettchen([o + nn * (.001 if r_ < .004 else 0) + R @ Vector((math.cos(a) * r_, math.sin(a) * r_, 0)) for a in (math.tau * k / 6 for k in range(6))], nn, c, g)
    b.kugel((0, .012, z0 + .133), .010, front, g, 8, 4, skal=(1, 1, .6))
    # Schirm: gewölbtes Blatt mit Ober- und Unterseite
    def blatt(q, l, dz):
        """q von -1 bis 1 quer, l von 0 bis 1 nach vorn"""
        w = q * 1.05
        a = ort(z0 + .004, w)
        vorn = .098 * (1 - .32 * q * q) * l
        return Vector((a.x * (1 + .02 * l), a.y - vorn, z0 + .004 - .020 * q * q * (.4 + l) - .014 * l * l + dz))
    qs = [-1, -.78, -.55, -.3, 0, .3, .55, .78, 1]
    ls = [0, .22, .45, .68, .88, 1.0]
    lappen(b, [[blatt(q, l, .004 * (1 - (l > .95))) for q in qs] for l in ls], Z, schirm, g, 1.08)
    lappen(b, [[blatt(q, l, -.003 * (1 - (l > .95))) for q in qs] for l in ls], -Z, schirm, g, .55)
    for l in (.30, .50, .70, .86):
        naht(b, [blatt(q, l, .0056) for q in qs[1:-1]], Z, ton(schirm, 2.4), g, .010, .0020)
    b.klasse = None


def gast_extras(b):
    p = b.p
    if p.get('kette'):
        for i in range(-9, 10):  # Perlen, vorn dicker
            w = i * 9.5
            q = b.auf(1.468 - .034 * math.cos(math.radians(w)) ** 2, w, .012)
            b.kugel(q, .0098 - .0003 * abs(i), p['kette'], 'UpperChest', 6, 4)
    if p.get('halstuch'):
        c = p['halstuch']
        b.klasse = fein.STOFF
        weichform(b, [((0, .000, 1.470), .100, .092, 'UpperChest'), ((0, .000, 1.486), .112, .104, 'UpperChest'), ((0, .001, 1.500), .102, .095, 'UpperChest'), ((0, .002, 1.514), .107, .100, 'UpperChest'), ((0, .004, 1.530), .094, .089, 'UpperChest'), ((0, .006, 1.543), .090, .086, 'UpperChest'), ((0, .007, 1.550), .080, .077, 'UpperChest')], c, n=26, stufen=2, rille=.0030, rau=.007)
        weichform(b, [((0, .000, 1.4835), .1145, .1065, 'UpperChest'), ((0, .000, 1.4875), .1155, .1075, 'UpperChest'), ((0, .000, 1.4915), .1130, .1055, 'UpperChest')], ton(c, 1.6), n=26, stufen=1, unten=False, oben=False, rau=.007)
        weichform(b, [((.036, -.100, 1.500), .012, .012, 'UpperChest'), ((.037, -.112, 1.488), .024, .018, 'UpperChest'), ((.038, -.114, 1.474), .023, .018, 'UpperChest'), ((.040, -.108, 1.458), .013, .012, 'UpperChest')], ton(c, .85), n=10, stufen=2, rille=.002)
        b.band([(1.462, 16, .012), (1.41, 20, .014), (1.355, 25, .016)], .050, .006, farbe(c))
        b.band([(1.460, 12, .010), (1.40, 8, .012), (1.345, 6, .014)], .042, .006, ton(c, 1.35))
    if p.get('tasche'):
        c = p['tasche']
        # Riemen von der linken Schulter zur rechten Hüfte, vorn und hinten
        b.band([(1.488, 100, .014), (1.468, 60, .012), (1.40, 34, .012), (1.30, 8, .012), (1.19, -22, .012), (1.08, -52, .014), (.97, -80, .020)], .030, .005, ton(c, .7))
        b.band([(1.488, 100, .014), (1.468, 122, .012), (1.40, 146, .010), (1.30, 172, .010), (1.19, 202, .010), (1.08, 232, .012), (.97, 262, .020)], .030, .005, ton(c, .7))
        q = b.auf(.90, -84, .050)
        # Umhängetasche: weicher Beutel, Klappe mit Naht, zwei Riemchen mit Schnallen, Fach außen
        L, alt = rot('z', 4), b.klasse
        b.klasse = fein.LEDER
        weichform(b, [(q + Vector((0, 0, -.084)), .030, .082, 'Hips'), (q + Vector((0, 0, -.072)), .040, .094, 'Hips'), (q + Vector((-.004, 0, -.020)), .044, .098, 'Hips'), (q + Vector((0, 0, .050)), .036, .094, 'Hips'), (q + Vector((.004, 0, .082)), .026, .088, 'Hips')], c, L @ X, L @ Y, n=20, stufen=3, eckig=.55, rau=.006)
        ka = [(z, x) for z, x in ((.088, .004), (.080, -.030), (.052, -.0445), (.014, -.0515), (-.020, -.0525))]
        kl = [[q + L @ Vector((x, y * (1 if z > 0 else .97), z - (.010 * abs(y / .1) ** 3 if z < 0 else 0) * -1)) for y in (-.098, -.066, -.033, 0, .033, .066, .098)] for z, x in ka]
        lappen(b, kl, lambda m_: Vector((-1, 0, .3)) if m_.z < q.z + .07 else Z, ton(c, .78), 'Hips', 1.05)
        naht(b, [x + Vector((-.0016, 0, .006)) for x in kl[-1]], (-1, 0, 0), '#e0c890', 'Hips', .012, .0024)
        for y in (-.050, .050):
            strich(b, [q + L @ Vector((x - .0022, y, z)) for z, x in ka[1:]] + [q + L @ Vector((-.050, y, -.052))], .016, (-1, 0, .1), ton(c, .55), 'Hips', 1, False)
            b.klasse = fein.METALL
            schnalle(b, q + L @ Vector((-.0535, y, -.028)), L @ Matrix(((0, 0, -1), (-1, 0, 0), (0, 1, 0))), .026, .022, '#c9a45a', 'Hips', .004)
            b.klasse = fein.LEDER
        b.klasse = alt


def gast(p):
    """Baut einen Gast und schreibt modelle/gast_NN.glb oder modelle/NAME.glb, 1,80 m bis zum Scheitel."""
    leeren()
    p = dict(p, fein=not p.get('name') or p['name'] in charakter.CHARAKTER)
    name = p.get('name') or 'gast_%02d' % p['nr']
    b = Gastbau(p)
    gast_oberteil(b)
    gast_arme(b)
    gast_beine(b)
    gast_extras(b)
    if p.get('extra'):
        b.weich = True
        p['extra'](b)
        b.weich = False
    if b.c:
        charakter.naehte(b)
        for q in b.c.get('kram', ()):
            charakter.kram(b, *q)
    gastkopf(b)
    if p.get('buckel'):
        # Rücken rund, Kopf und Schultern nach vorn
        for q in b.v:
            q.y -= p['buckel'] * weich(q.z, ((1.12, 0), (1.45, .55), (1.62, 1.0)))
            q.z -= p['buckel'] * .4 * weich(q.z, ((1.30, 0), (1.60, 1.0)))
        b.scheitel -= p['buckel'] * .4
    mass = 1.8 / b.scheitel
    b.v = [q * mass for q in b.v]
    ob = fein.objekt(b, name, weite=.11, kraft=.60, streuung=.045, saat=p['nr'], putzen=True, frei=lambda m, c: .76 < m.z < .89 and abs(m.x) < .15)
    sk = skelett(name + '_skelett', b.sx)
    bpy.context.view_layer.objects.active = sk
    bpy.ops.object.mode_set(mode='EDIT')
    for e in sk.data.edit_bones:
        e.use_connect = False
    lagen = {e.name: (e.head * mass, e.tail * mass) for e in sk.data.edit_bones}
    for e in sk.data.edit_bones:
        e.head, e.tail = lagen[e.name]
    bpy.ops.object.mode_set(mode='OBJECT')
    ob.parent = sk
    ob.modifiers.new('Skelett', 'ARMATURE').object = sk
    exportieren(os.path.join(ZIEL, name + '.glb'))
    print('GAST', name, 'Dreiecke', sum(len(f) - 2 for f in b.f))


def G(nr, wer, bau, haut, frisur, haar, oberteil, aermel, hose, **k):
    return dict(k, nr=nr, wer=wer, bau=bau, haut=haut, frisur=frisur, haar=haar, oberteil=oberteil, aermel=aermel, hose=hose, art='meckerer' if nr <= 12 else 'schlaeger' if nr <= 18 else 'aengstlich')


GAESTE = (
    G(1, 'f', 'normal', '#d99a78', 'zopf_hoch', '#573020', 'traeger', 'kein', '#2f3f5a', muster='laengs', ohrringe='#c9a45a'),
    G(2, 'f', 'dünn', '#e8b898', 'bob', '#c79a55', 'bluse', 'lang', '#3a3a44', kragen=True, knopfleiste=True, punkte=(2.8, .009), brille='schmal'),
    G(3, 'm', 'dick', '#b87a58', 'seitenscheitel', '#4a4a55', 'hemd', 'kurz', '#5a4632', muster='karo_hell', kragen=True, knopfleiste=True, brusttasche=1, flicken=.75, bart='voll'),
    G(4, 'f', 'normal', '#5f3d2a', 'locken', '#2d2018', 'shirt', 'kurz', '#4a4030', ausschnitt='rund', aufdruck='stern', locker=True, nase=1.5),
    G(5, 'm', 'normal', '#e8b898', 'hochstehend', '#573020', 'shirt', 'kurz', '#2f3f5a', muster='quer', locker=True, ausschnitt='rund', ohren=1.6),
    G(6, 'f', 'dick', '#8a5a3c', 'wellen', '#4a4a55', 'bluse_weit', 'halb', '#3a2a3e', saum=.88, punkte=(2.8, .018), ausschnitt='rund', unterteil='rock_knie', kette='#d8cfc0', aermelweite=1.12),
    G(7, 'm', 'normal', '#d99a78', 'glatze', '#2d2018', 'hemd', 'hoch', '#3a3a44', bauch=.50, muster='laengs', kragen=True, knopfleiste=True, balken=True, brauenhoehe=.026, buendchenton=1.7),
    G(8, 'm', 'dünn', '#8a5a3c', 'mittelscheitel', '#8a5a2e', 'weit', 'halb', '#4a4030', ausschnitt='rund', aufdruck='kreis', aermelweite=1.35, nase=1.5, hals=.035, beinweite=1.2),
    G(9, 'f', 'normal', '#b87a58', 'lang', '#2d2018', 'bauchfrei', 'kein', '#3a4560', muster='uni', unterteil='kurz', guertel='#3a2418', schnalle='#c9a45a', socken='#d8d0c0'),
    G(10, 'f', 'dünn', '#5f3d2a', 'geflochten', '#2d2018', 'pulli', 'lang', '#2a2a33', unterteil='rock_kurz', stirnband='#73521f', aermelweite=1.12, socken='#17171d', sockenhoehe=.30, spruch=('RUHE', 180)),
    G(11, 'm', 'dick', '#e8b898', 'glatze', None, 'hemd', 'kurz', '#5a5048', bauch=1.18, kragen=True, knopfleiste=True, spannt=True, brusttasche=1, doppelkinn=True, braue='#8a6a4a'),
    G(12, 'm', 'normal', '#b87a58', 'kranz', '#4a4a55', 'pullunder', 'lang', '#4a4030', bauch=.50, muster='uni', rauten=True, unten='#b8b0a4', aermelfarbe='#b8b0a4', kragen='#c8c0b4', offen=False, nase=1.5),
    G(13, 'm', 'normal', '#d99a78', 'flach', '#2d2018', 'shirt', 'kurz', '#a07c4e', fest='#26324f', muster='fest', bauch=.38, ausschnitt='rund', aufdruck='brust', locker=True, bart='haengend', spruch=('TEAM', 180)),
    G(14, 'm', 'normal', '#e8b898', 'wellig', '#573020', 'unterhemd', 'kein', '#2f3f5a', fest='#c9c2b8', muster='fest_rippen', bart='schmal', bartfarbe='#2d2018', muskel=1.08, spruch=('AUA', 0)),
    G(15, 'm', 'normal', '#8a5a3c', 'igel', '#2d2018', 'tank', 'kein', '#3a3a44', schulterstreifen=True, schultern=1.08, muskel=1.18, nacken=1.35, bart='kinn', spruch=('HART', 0)),
    G(16, 'f', 'dick', '#d99a78', 'zurueck', '#8a5a2e', 'shirt', 'kurz', '#2f3f5a', muster='quer_dunkel', ausschnitt='rund', gerollt=True, kiefer=1.18),
    G(17, 'f', 'normal', '#5f3d2a', 'geschoren', '#2d2018', 'weste', 'kein', '#4a4030', reissverschluss=True, steppkragen=True, flicken=1.5, nase=1.5, beinweite=1.1),
    G(18, 'f', 'dünn', '#b87a58', 'halb_lang', '#c79a55', 'pulli_ohne', 'kein', '#2a2a33', unterteil='rock_kurz', pflaster='#e0c8a8', falten=True, socken='#2a2a33', sockenhoehe=.24),
    G(19, 'f', 'normal', '#5f3d2a', 'pony_lang', '#573020', 'shirt', 'kurz', '#2f3f5a', muster='breit', aermelton=.55, ausschnitt='rund', unterteil='rock_knie', falten=True, tasche='#73521f', socken='#c9c2b8'),
    G(20, 'f', 'dick', '#8a5a3c', 'locken', '#4a4a55', 'strick', 'lang', '#4a3a44', muster='rippen', knopfleiste=True, knoepfe=5, knopf_r=.014, knopffarbe='#c9a45a', halstuch='#5a7a6a'),
    G(21, 'f', 'normal', '#d99a78', 'zopf_tief', '#c79a55', 'bluse', 'halb', '#3a3a44', muster='laengs_dunkel', kragen=True, knopfleiste=True, nase=1.5),
    G(22, 'm', 'normal', '#b87a58', 'pony_kurz', '#8a5a2e', 'shirt', 'kurz', '#2f3f5a', ausschnitt='rund', buendchen=True, aufdruck='geist', locker=True, brille='rund'),
    G(23, 'm', 'dünn', '#e8b898', 'duenn', '#8a5a2e', 'hemd', 'lang', '#5a5048', muster='karo', kragen=True, offen=False, knopfleiste=True, knoepfe=7, unterteil='hochwasser', nase=1.5, adamsapfel=True, hals=.015),
    G(24, 'm', 'dick', '#8a5a3c', 'glatze', None, 'jacke', 'lang', '#3a3a44', unten='#b8b0a4', ausschnitt='rund', ohren=1.6, braue='#2d2018', bauch=.95, spruch=('OH', 0)),
)



# ---------- Figuren mit Namen ----------

def spitzer_extra(b):
    leder = '#4a2f22'
    for v in (1, -1):
        b.band([(.945, v * 27, .012), (1.03, v * 27, .010), (1.12, v * 28, .010), (1.22, v * 30, .010), (1.32, v * 33, .010), (1.42, v * 38, .010), (1.476, v * 54, .010), (1.490, v * 92, .012), (1.468, v * 128, .010), (1.40, v * 148, .010), (1.30, v * 163, .010), (1.20, v * 175, .010)], .032, .005, leder)
        b.platte(.972, v * 27, (.030, .034, .010), farbe('#b8b4ac'), 0, .016)
    b.band([(1.21, 180, .012), (1.12, 180, .010), (1.03, 180, .010), (.945, 180, .012)], .036, .006, leder)
    b.platte(1.20, 180, (.050, .050, .012), farbe('#6a4632'), 45, .012)
    # Geschirrtuch über der rechten Schulter
    weg = [(1.17, -40, .020), (1.26, -40, .022), (1.36, -43, .022), (1.44, -52, .022), (1.482, -72, .022), (1.494, -98, .022), (1.462, -124, .024), (1.38, -140, .022), (1.28, -144, .020)]
    b.band(weg, .110, .006, farbe('#d8d2c4'))
    for d in (-.047, .047):
        b.band([(z, w + d * 300, ab + .002) for z, w, ab in weg], .006, .0055, farbe('#4a6a9a'))
    for i, (z, w, ab) in enumerate((weg[0], weg[-1])):
        for k in range(9):
            bueschel(b, b.auf(z - .004, w + (k - 4) * 4.0, ab), (0, -.1 if i == 0 else .1, -1), .022, .010, .005, '#e8e2d4', rumpfgewicht(z), zahl=2)
    b.band([(z, w, ab + .003) for z, w, ab in weg], .022, .006, farbe('#8f3a34'))


def spitzer_kopf(b, vorn, ar):
    # Buschige Brauen, Haare aus Ohr und Nase
    g = 'Head'
    for v in (1, -1):
        for i in range(7):
            x_ = .020 + i * .0095
            bueschel(b, (v * x_, vorn - .016 + .1 * max(0, x_ - .05), 1.793 + .003 * (i % 2)), (v * (.35 + i * .13), -.75, .75 - i * .16), .030 - .001 * i, .014, .010, (b.p['haar'], '#c4c0b8')[i % 2], g, (0, .1, -.35), 3, None, .6, i)
        bueschel(b, (v * .112, -.004, 1.722), (v * .9, -.4, .1), .018, .012, .008, '#d8d4cc', g, (0, 0, -.3), 4, Z, .8)


def greta_extra(b):
    blau = b.p['hose']
    # Latz vorn und hinten, Träger über die Schultern
    b.latz([(.935, 74), (1.00, 70), (1.07, 58), (1.14, 40), (1.22, 34), (1.30, 32), (1.355, 33)], .006, .010, farbe(blau))
    b.latz([(.935, 74), (1.00, 66), (1.08, 46), (1.15, 26)], .006, .010, farbe(blau), 180)
    b.band([(1.345, w, .019) for w in range(-30, 31, 12)], .020, .004, ton(blau, .6))
    for v in (1, -1):
        b.band([(1.325, v * 27, .022), (1.40, v * 33, .014), (1.462, v * 52, .012), (1.480, v * 92, .013), (1.455, v * 128, .012), (1.38, v * 148, .012), (1.27, v * 162, .012), (1.13, v * 174, .016)], .034, .005, ton(blau, 1.25))
        b.punkt(1.335, v * 27, .013, farbe('#e0b030'), 7, .030)
        b.platte(.985, v * 74, (.010, .080, .008), farbe('#e0b030'), 0, .010)
    # Brusttasche und selbst gemalte Buttons: Blume, Sonne, Blatt
    tasche(b, b.auf(1.165, 0, .017), b.lage(1.165, 0), .110, .092, ton(blau, .86), rumpfgewicht(1.165), klappe=False, faden='#e0b030', dick=.006)
    naht(b, [b.auf(z, w, .0175) for z, w in ((1.15, -36), (1.24, -31), (1.335, -30), (1.335, 0), (1.335, 30), (1.24, 31), (1.15, 36))], (0, -1, 0), '#e0b030', rumpfgewicht, .012, .0024)
    def knopf(z, w, r, grund):
        m, R, g = b.auf(z, w, .017), b.lage(z, w), rumpfgewicht(z)
        b.loft([(m, r, r, g), (m + R @ Z * .007, r * .94, r * .94, g)], farbe(grund), R @ X, R @ Y, n=9)
        return m + R @ Z * .009, R, g
    m, R, g = knopf(1.285, -19, .023, '#f2efe8')
    for i in range(5):
        q = R @ Vector((math.cos(math.tau * i / 5), math.sin(math.tau * i / 5), 0))
        b.kasten(m + q * .010, (.009, .009, .004), '#d0509a', g, rot=R)
    b.kasten(m, (.007, .007, .006), '#e0b030', g, rot=R)
    m, R, g = knopf(1.270, 13, .027, '#3f7d5a')
    for i in range(4):
        b.kasten(m, (.034, .005, .003), '#f0d050', g, rot=R @ rot('z', i * 45))
    b.loft([(m, .009, .009, g), (m + R @ Z * .004, .007, .007, g)], '#f0d050', R @ X, R @ Y, n=8)
    m, R, g = knopf(1.215, -9, .020, '#e0b030')
    b.kasten(m, (.014, .014, .004), '#3f7d5a', g, rot=R @ rot('z', 45))
    b.kasten(m - R @ Y * .009, (.003, .012, .004), '#2a5a3c', g, rot=R)
    for s, v in (('Left', 1), ('Right', -1)):
        for i, c in enumerate(('#e0b030', '#2f5f9a')):
            d = v * (.19 * b.sx + .455 + i * .022)
            b.loft([((d - v * .010, 0, 1.45), .040, .041, s + 'LowerArm'), ((d + v * .010, 0, 1.45), .039, .040, s + 'LowerArm')], c, Z, Y)


def greta_kopf(b, vorn, ar):
    g = 'Head'
    random.seed(4)
    for v in (1, -1):
        for i in range(8):
            b.kasten((v * random.uniform(.022, .074), vorn - .0015, random.uniform(1.682, 1.716)), (.0055, .004, .005), '#b8764e', g, rot=rot('y', 45))
        # Schleifen an den Zöpfen in der jeweils anderen Farbe
        for q in (1, -1):
            weichform(b, [((v * .124 + q * .006, -.036, 1.664), .006, .006, g), ((v * .124 + q * .022, -.036, 1.668), .017, .010, g), ((v * .124 + q * .040, -.032, 1.666), .021, .008, g), ((v * .124 + q * .046, -.030, 1.665), .015, .004, g)], ('#e0b030', '#2f5f9a')[v > 0], Z, Y, n=10, stufen=2, rille=.002)
        b.kasten((v * .124, -.040, 1.664), (.018, .020, .020), ('#2f5f9a', '#e0b030')[v > 0], g)
    b.kasten((0, vorn - .029, 1.694), (.005, .004, .005), '#b8764e', g)


TARN = ('#58683a', '#58683a', '#3c4a2c', '#3c4a2c', '#6a4a2e', '#6a4a2e', '#1c1c18', '#8a8a5c')


def maurice_kopf(b, vorn, ar):
    """Schlapphut mit Fleckentarn: Krempe ringsum, etwas wellig und nach hinten gekippt."""
    g, n = 'Head', 32
    random.seed(11)
    def reihe(rx, ry, z, welle=0):
        return [Vector((math.sin(w) * rx, .012 - math.cos(w) * ry, z + .010 + math.cos(w) * .034 + welle * (.010 * math.sin(3 * w + 1) - .012 * abs(math.sin(w)) + .004 * math.sin(7 * w)))) for w in (math.tau * i / n for i in range(n))]
    ab = len(b.f)
    reihen = [reihe(.112, .112, 1.806), reihe(.138, .140, 1.801, .3), reihe(.162, .165, 1.794, .5), reihe(.186, .190, 1.786, .8), reihe(.208, .214, 1.776, 1), reihe(.208, .214, 1.783, 1), reihe(.186, .190, 1.794, .8), reihe(.165, .168, 1.803, .5), reihe(.145, .147, 1.811, .3), reihe(.127, .128, 1.818), reihe(.127, .128, 1.832), reihe(.126, .127, 1.846), reihe(.124, .125, 1.862), reihe(.122, .122, 1.878), reihe(.117, .117, 1.895), reihe(.108, .108, 1.909), reihe(.088, .088, 1.918), reihe(.060, .060, 1.920), reihe(.022, .022, 1.914)]
    b.netz(reihen, [g] * len(reihen), lambda i, j: farbe('#58683a'))
    b.splitter(ab, [farbe(c) for c in TARN])
    # Steppkreise auf der Krempe, Kinnriemen, Band und Lüftungslöcher
    for k in (.145, .165, .186, .200):
        q = reihe(k, k * 1.02, 1.8105 - (k - .127) * .40 + .0045, max(0, (k - .127) / .081))
        naht(b, q + q[:1], Z, '#2c3420', g, .013, .0022)
    for v in (1, -1):
        glieder(b, [(v * .118, .010, 1.812), (v * .114, -.014, 1.70), (v * .078, -.052, 1.585), (v * .010, -.074, 1.548)], [.0028] * 4, Y, '#2c3420', g, 5)
    b.kugel((0, -.076, 1.548), .009, '#1c1c18', g, 7, 4)
    b.loft([((0, .012, 1.830), .1300, .1310, g), ((0, .012, 1.848), .1292, .1302, g)], '#2c3420', n=n)
    for v in (1, -1):
        for d in (-.018, .018):
            b.kasten((v * .124, .012 + d, 1.872), (.012, .010, .010), '#1c1c18', g)


DRECK = ('#4c4336', '#3c352b', '#5a5040')


def harry_fuesse(b, v, g):
    """Links ein alter Schuh, vorn aufgerissen. Rechts nackt und dreckig."""
    haut, x = b.p['haut'], v * .115
    P = lambda dx, y, z: (x + v * dx, y, z)
    def zehen(y, z, n, col, lang, dreck):
        for i in range(n):
            dx, r = -.034 + i * .0165, (.0135, .0105, .0098, .0090, .0080)[i]
            vorn = y - lang + i * .0065
            b.loft([(P(dx, y + .012, z), r * .9, r * .85, g), (P(dx * 1.05, vorn - r * .5, z - .002), r * .9, r * .75, g)], col[i % len(col)], X, Z, n=5)
            b.kasten(P(dx * 1.05, vorn - .001, z + r * .72), (r * 1.2, r * 1.1, .003), dreck, g)
    if v > 0:
        ab = len(b.f)
        schuh(b, v, g, '#4a3a2c', '#8a7f6c', 'leder', 1.02, 1.0, None, '#7a6a50')
        # Die Kappe klafft: dunkles Loch, Zehen schauen heraus, die Sohle hängt herunter
        b.loft([(P(0, -.118, .040), .044, .020, g), (P(0, -.176, .034), .036, .014, g)], '#15100c', X, Z, n=8)
        zehen(-.158, .040, 4, (mischen(haut, '#6a5238', .35), mischen(haut, '#5a4430', .5)), .034, '#3a2c1c')
        b.loft([(P(0, -.120, .010), .046, .006, g), (P(.002, -.176, .010), .043, .005, g), (P(.006, -.222, .004), .030, .004, g)], '#75694f', X, Z, n=6)
        for i, dx in enumerate((-.036, -.018, .004, .024, .040)):
            b.zacke(P(dx, -.128, .054 - abs(dx) * .3), (dx * 8, -.8, .75 - .3 * (i % 2)), .010, .026 + .008 * (i % 2), ('#5a4836', '#3a2c20')[i % 2], g, 3)
        # Klebeband hält den Rest zusammen
        b.loft([(P(0, -.066, .046), .052, .046, g), (P(0, -.092, .042), .053, .040, g)], '#8d9094', X, Z, n=8)
        strich(b, [P(.012, -.030, .104), P(.040, -.052, .088), P(.066, -.050, .040), P(.080, -.085, .008)], .006, (v * .6, -.3, 1), '#7a6a50', g, spitz=False)
        return
    dunkel = mischen(haut, '#4a3826', .55)
    b.loft([(P(0, .078, .030), .026, .026, g), (P(0, .050, .040), .034, .038, g), (P(0, .004, .052), .034, .046, g), (P(-.002, -.050, .040), .040, .034, g), (P(-.004, -.106, .026), .046, .022, g), (P(-.004, -.128, .020), .043, .016, g)], mischen(haut, '#4e3e2c', .66), X, Z, n=8)
    b.loft([(P(0, .080, .007), .028, .007, g), (P(0, .010, .007), .036, .007, g), (P(-.003, -.060, .007), .043, .007, g), (P(-.004, -.128, .007), .046, .007, g)], '#2c2218', X, Z, n=6)
    zehen(-.126, .018, 5, (mischen(haut, '#5a4a38', .45), dunkel), .036, '#1e1610')
    random.seed(12)
    for i in range(6):
        y, dx = random.uniform(-.115, .05), random.uniform(-.026, .026)
        z = .052 + .046 * (1 - abs(y) / .06) * .9 if abs(y) < .045 else .066 - (abs(y) - .045) * .42
        b.kasten(P(dx, y, z - abs(dx) * .35), (random.uniform(.012, .026), random.uniform(.012, .030), .008), DRECK[i % 3], g, rot=rot('z', random.uniform(0, 90), 'y', v * dx * 900))


def harry_extra(b):
    """Flecken und Löcher im Unterhemd, Schlüsselbeine, zerrissene Knie, Dreck auf Hose und Armen."""
    haut, hemd, hose = b.p['haut'], b.p['fest'], b.p['hose']
    random.seed(21)
    def lache(z, w, r, c, n):
        # Mehrere Kleckse über- und nebeneinander wirken wie ein eingetrockneter Fleck
        for i in range(n):
            spritzer(b, z + random.uniform(-.7, .7) * r, w + random.uniform(-.7, .7) * r * 330, r * random.uniform(.55, 1.0), mischen(hemd, c, random.uniform(.72, 1.0)), .0112 + .0006 * i, 6)
    for z, w, r, c, n in ((1.27, 16, .058, '#7d6c3a', 4), (1.13, -14, .062, '#5e4e36', 4), (1.03, 26, .058, '#4e4434', 4), (1.33, -20, .020, '#6e2a22', 3), (1.05, -48, .050, '#5a4e3a', 2), (1.27, 90, .055, '#857238', 2), (1.27, -90, .055, '#857238', 2), (1.20, 176, .070, '#6a5c40', 3), (1.03, 196, .055, '#4e4434', 2)):
        lache(z, w, r, c, n)
    # Löcher: Haut mit dunklem Rand
    for z, w, r in ((1.165, 30, .023), (1.045, -30, .028), (1.12, 172, .026)):
        spritzer(b, z, w, r * 1.3, ton(hemd, .42), .0145, 7)
        spritzer(b, z, w, r, haut, .0170, 7)
    # Fransen am Saum
    for i in range(11):
        q = b.auf(.952, i * 32.7 + 6, .013)
        b.zacke(q, (0, 0, -1), .010, random.uniform(.016, .045), ton(hemd, .8 if i % 2 else .6), 'Hips', 3)
    # Schlüsselbeine und Rippen am Ausschnitt
    for v in (1, -1):
        strich(b, [b.auf(1.462, v * 12, .004), b.auf(1.468, v * 34, .006), b.auf(1.478, v * 58, .005)], .011, (0, -1, .5), haut, 'UpperChest', 1.10)
        strich(b, [b.auf(1.448, v * 12, .003), b.auf(1.453, v * 34, .004), b.auf(1.462, v * 58, .003)], .010, (0, -1, .3), haut, 'UpperChest', .60)
        for z in (1.420,):
            strich(b, [b.auf(z, v * 5, .002), b.auf(z + .004, v * 17, .002), b.auf(z + .010, v * 27, .002)], .006, (0, -1, 0), haut, 'UpperChest', .70)
    m = .82 * (1 + (b.p['mager'] - 1) * .6)
    for s, v in (('Left', 1), ('Right', -1)):
        o, u = s + 'UpperLeg', s + 'LowerLeg'
        x = lambda z: v * (.088 + .024 * (.93 - z) / .84)
        knie = {o: .45, u: .55}
        def riss(z, br, h, g, y, faeden):
            """Loch in der Hose: dunkler Rand, Haut, helle Fäden quer, Fransen oben und unten"""
            n = 9
            for f, c, tiefe in ((1.22, ton(hose, .45), 0), (1.0, mischen(haut, '#6a5238', .22), .004)):
                rand = []
                for i in range(n):
                    a = math.tau * i / n
                    dx, dz = math.cos(a) * br * f * random.uniform(.85, 1.1), math.sin(a) * h * f * random.uniform(.8, 1.15)
                    rand.append((x(z) + dx, y - tiefe + abs(dx) * abs(dx) * 9, z + dz))
                b.plaettchen(rand, (0, -1, 0), c, g)
            for i in range(faeden):
                dz = h * (.75 - 1.5 * i / max(1, faeden - 1))
                strich(b, [(x(z) - br * .95, y - .003, z + dz), (x(z), y - .009, z + dz - .006), (x(z) + br * .95, y - .003, z + dz + .003)], .0045, (0, -1, 0), '#b9c0c4', g, 1, False)
        riss(.505, .044, .044 if v > 0 else .034, knie, -.084 * m, 4)
        riss(.690, .026, .020, o, -.101 * m, 2) if v > 0 else riss(.640, .036, .026, o, -.096 * m, 3)
        riss(.330, .026, .030, u, -.066 * m, 2) if v > 0 else None
        # Dreck
        for i in range(8):
            z, a = random.uniform(.24, .84), random.uniform(-1.4, 1.4)
            r = (.062 + .030 * (z - .2)) * m * 1.04
            mitte = Vector((x(z) + math.sin(a) * r, -math.cos(a) * r * 1.10, z))
            nach = Vector((math.sin(a), -math.cos(a), 0))
            quer = nach.cross(Z)
            gr = random.uniform(.030, .058)
            b.plaettchen([mitte + nach * .004 + quer * math.cos(math.tau * k / 6) * gr * random.uniform(.7, 1.1) + Z * math.sin(math.tau * k / 6) * gr * random.uniform(.8, 1.4) for k in range(6)], nach, mischen(hose, DRECK[i % 3], random.uniform(.7, 1.0)), knie if .42 < z < .58 else o if z > .5 else u)
        # Fransen am Hosenbein
        ende = b.p['beinenden'].get(v, .07)
        for i in range(7):
            a = math.tau * i / 7
            b.zacke((x(ende) + math.cos(a) * .058 * m, .012 + math.sin(a) * .066 * m, ende + .006), (math.cos(a) * .2, math.sin(a) * .2, -1), .012, random.uniform(.018, .050), (ton(hose, .62), '#8f9aa2')[i % 2], u, 3)
        # Schmutz an den Armen
        r = .052 * b.glied
        for i in range(4):
            d = random.uniform(.30, .50)
            a = random.uniform(0, math.tau)
            nach = Vector((0, math.cos(a), math.sin(a)))
            mitte = Vector((v * (.19 * b.sx + d), 0, 1.45)) + nach * (r * weich(d, ((.27, .90), (.35, .99), (.53, .72))) + .002)
            quer = nach.cross(X)
            gr = random.uniform(.013, .026)
            b.plaettchen([mitte + X * math.cos(math.tau * k / 6) * gr * 1.6 + quer * math.sin(math.tau * k / 6) * gr * .8 for k in range(6)], nach, mischen(haut, DRECK[i % 3], .6), s + 'LowerArm')


def harry_kopf(b, vorn, ar):
    """Augenringe, geschwollene Lider, tiefe Falten und ein struppiger Bart von etwa 5 cm."""
    g, h = 'Head', b.p['haut']
    falte = ton(h, .50)
    random.seed(9)
    # Dunkle Ringe um die Augen, Schatten in der eingefallenen Wange
    for v in (1, -1):
        charakter.roete(b, 0, Vector((v * .050, -.100, 1.716)), .026, mischen(h, '#4a3846', .52), h)
        charakter.roete(b, 0, Vector((v * .049, -.100, 1.752)), .040, mischen(h, '#8a4a50', .38), h)
        charakter.roete(b, 0, Vector((v * .080, -.070, 1.660)), .022, mischen(h, '#5a4a48', .35), h)
    # Dreck im Gesicht
    for x, z, r, c in ((.066, 1.700, .011, 0), (-.058, 1.822, .015, 1), (-.080, 1.690, .012, 2), (.030, 1.838, .010, 0)):
        y = vorn + .001 + max(0, abs(x) - .045) * .75
        b.plaettchen([(x + math.cos(math.tau * k / 6) * r, y - .003 + (abs(x + math.cos(math.tau * k / 6) * r) - abs(x)) * .75, z + math.sin(math.tau * k / 6) * r * .7) for k in range(6)], (x * 6, -1, 0), mischen(h, DRECK[c], .55), g)
    # Bart: Büschel in verschiedenen Längen, dazwischen graue
    col = b.p['bartfarbe_']
    farben = (col, ton(col, 1.7), ton(col, .7), '#6a635c')
    bartgrund(b, ton(col, .8), .8)
    for z, n, r, l in ((1.650, 9, .096, .036), (1.624, 11, .094, .046), (1.596, 11, .088, .056), (1.572, 8, .070, .062)):
        for i in range(n):
            w = math.radians((i - (n - 1) / 2) * 152 / (n - 1)) + random.uniform(-.06, .06)
            if z > 1.62 and abs(w) < .72:
                continue
            q = Vector((math.sin(w) * r, -.006 - math.cos(w) * r, z))
            bueschel(b, q, (math.sin(w) * .6 + random.uniform(-.22, .22), -math.cos(w) * .55, -1), l * random.uniform(.75, 1.2), .022, .015, farben[random.choice((0, 0, 1, 2, 0, 3))], g, (random.uniform(-.2, .2), .15, -.1))
    for v in (1, -1):
        for i in range(3):
            bueschel(b, (v * (.008 + i * .018), vorn - .014 + i * .003, 1.664 - i * .003), (v * (.35 + i * .22), -.25, -1), random.uniform(.020, .030), .017, .012, farben[(i + (v > 0)) % 4], g)


def spritzer(b, z, w, r, c, ab, k=7):
    """Unregelmäßiger Fleck auf dem Stoff"""
    m, R = b.auf(z, w, ab), b.lage(z, w)
    o = b._punkt(m + R @ Z * .0035, rumpfgewicht(z))
    rand = [b._punkt(m + R @ Vector((math.cos(math.tau * i / k), math.sin(math.tau * i / k), 0)) * r * random.uniform(.65, 1.15), rumpfgewicht(z)) for i in range(k)]
    for i in range(k):
        b._flaeche([rand[i], rand[(i + 1) % k], o], farbe(c) if isinstance(c, str) else c, 'Farbe')


def winge_extra(b):
    weiss = farbe('#ded6c4')
    def g(q, z):
        a = min(.5, max(0, (.90 - z) * 1.6))
        l = min(1, max(0, .5 + q.x * 4))
        return {'Hips': 1 - a, 'LeftUpperLeg': a * l, 'RightUpperLeg': a * (1 - l)} if z < .93 else rumpfgewicht(z)
    b.latz([(.60, 66), (.72, 66), (.84, 68), (.93, 70), (.98, 70), (1.05, 66), (1.13, 56), (1.21, 42), (1.29, 32), (1.37, 28)], .012, .012, weiss, 0, 1.03, g)
    b.band([(.985, w, .012) for w in range(66, 296, 20)], .026, .005, ton(weiss, .8))
    for q in (1, -1):
        b.platte(.985, 180 + q * 9, (.060, .030, .016), ton(weiss, .9), q * 24, .020)
        b.platte(.930, 180 + q * 6, (.020, .100, .008), ton(weiss, .9), -q * 10, .020)
        b.band([(1.355, q * 25, .016), (1.42, q * 30, .014), (1.476, q * 52, .013), (1.500, q * 110, .016), (1.500, q * 160, .020)], .020, .005, ton(weiss, .8))
    b.band([(1.358, w, .021) for w in range(-26, 27, 13)], .022, .004, farbe('#a8322e'))
    for v in (1, -1):  # abgesteppte Kante, unten eine Tasche mit Lappen
        naht(b, [b.auf(z, v * w, .0255) for z, w in ((.98, 65), (1.05, 61), (1.13, 51), (1.21, 38), (1.29, 28), (1.34, 25))], lambda q: Vector((q.x, q.y, 0)), '#a8322e', rumpfgewicht, .013, .0026)
    # Taschentuch, Fett, Ketchup und Senf
    random.seed(8)
    for z, w, r, c in ((1.27, 8, .026, '#a8322e'), (1.235, 13, .012, '#a8322e'), (1.17, -20, .034, '#8a6a42'), (1.10, 18, .030, '#c99a2e'), (1.075, 26, .013, '#c99a2e'), (1.04, -10, .040, '#8a6a42'), (1.00, 34, .024, '#a8322e'), (1.02, -42, .026, '#6a4a30'), (1.31, -14, .014, '#6a4a30'), (1.14, -2, .012, '#a8322e')):
        spritzer(b, z, w, r, c, .0250)


def winge_kopf(b, vorn, ar):
    g = 'Head'
    b.weich = False  # Papier knickt
    # Papierschiffchen, schräg aufgesetzt
    ab = len(b.v)
    papier = '#eae6da'
    b.loft([((0, .012, 1.846), .112, .126, g, .45), ((0, .012, 1.896), .088, .132, g, .45), ((0, .012, 1.950), .012, .124, g, .2)], papier)
    for v in (1, -1):
        b.loft([((v * .056, .012, 1.838), .064, .136, g, .5), ((v * .054, .012, 1.896), .052, .142, g, .5)], ton(papier, .90))
        b.kasten((v * .1150, .012, 1.862), (.009, .124, .010), '#a8322e', g)
        b.kasten((v * .1115, .012, 1.880), (.009, .124, .005), '#a8322e', g)
        for i in range(5):  # Knicke im Papier
            y_ = -.085 + i * .046
            strich(b, [(v * .1195, y_, 1.846), (v * .1130, y_ + .014, 1.872), (v * .1070, y_ + .004, 1.893)], .0030, (v, 0, .1), ton(papier, .72), g)
    R = rot('y', 7, 'x', -5)
    for i in range(ab, len(b.v)):
        b.v[i] = Vector((0, 0, 1.85)) + R @ (b.v[i] - Vector((0, 0, 1.85)))


def kai_extra(b):
    c = b.p['fest']
    ab = weich
    w = lambda z: weich(z, ((.93, .010), (1.0, .088), (1.28, .070), (1.45, .026), (1.50, .016)))
    # Bündchen, Reißverschluss mit Leiste, Taschen, Kragen, etwas orange Futter
    b.rumpf(.872, .945, lambda z, w_, i, j: ton(c, 1.7 if j % 2 else 1.15), .012)
    hs = (.885, .945, 1.0, 1.06, 1.14, 1.22, 1.30, 1.38, 1.45)
    b.band([(z, 0, w(z) + .004 if z > .95 else .016) for z in hs], .040, .005, ton(c, 1.7))
    reissverschluss(b, [b.auf(z, 0, w(z) + .0105 if z > .95 else .0225) for z in reversed(hs)], (0, -1, .1), ton(c, .5), '#c8c4b8', lambda q: rumpfgewicht(q.z))
    for v in (1, -1):
        q = [b.auf(z, v * w_, w(z) + .003) for z, w_ in ((1.135, 36), (1.08, 42), (1.025, 48))]
        strich(b, q, .030, b.lage(1.08, v * 42) @ Z, ton(c, .55), rumpfgewicht(1.08), 1, False)
        reissverschluss(b, [x + b.lage(1.08, v * 42) @ Z * .002 for x in q], b.lage(1.08, v * 42) @ Z, ton(c, .4), '#c8c4b8', rumpfgewicht(1.08), .012)
        b.band([(1.475, v * 60, .020), (1.40, v * 70, .050), (1.30, v * 74, .074)], .012, .005, ton(c, 2.4))
    b.loft([((0, .006, 1.478), .112, .104, 'UpperChest'), ((0, .010, 1.520), .106, .098, 'UpperChest'), ((0, .014, 1.548), .098, .092, 'UpperChest')], ton(c, 1.6))
    b.loft([((0, .012, 1.530), .088, .083, 'UpperChest'), ((0, .014, 1.551), .088, .083, 'UpperChest')], '#c8642a')
    # Reißverschlusstasche am linken Ärmel
    d = .19 * b.sx + .115
    b.kasten((d, -.088, 1.452), (.075, .012, .050), ton(c, 1.8), 'LeftUpperArm')
    b.kasten((d, -.095, 1.462), (.060, .008, .006), '#b8b4ac', 'LeftUpperArm')


def kai_kopf(b, vorn, ar):
    g = 'Head'
    b.kasten((.128, .002, 1.698), (.010, .012, .012), '#c9a45a', g)
    # Schweißtropfen und dünner Flaum
    for x, z in ((-.082, 1.800), (.078, 1.812), (-.092, 1.770)):
        b.zacke((x, vorn + .012, z), (0, -.25, 1), .006, .016, '#a8c8d8', g, 5)
    for i in range(6):
        b.kasten(((i - 2.5) * .010, vorn - .002, 1.6555), (.0035, .006, .006), '#3a2a22', g)


GLITZER = ('#5a2a8a', '#5a2a8a', '#7a3ab0', '#3c1a64', '#9a5ad0', '#d8a838', '#f0cc60', '#b08020')


def udo_extra(b):
    p, haut = b.p, b.p['haut']
    gold, lila = '#f0c24a', farbe('#5a2a8a')
    random.seed(5)
    b.splitter(0, [farbe(c) for c in GLITZER], farbe(p['fest']))
    # Aufschläge am offenen Hemd, spitzer Kragen
    for v in (1, -1):
        b.band([(1.030, v * 6, .014), (1.10, v * 10, .015), (1.18, v * 14, .016), (1.245, v * 24, .016), (1.32, v * 33, .016), (1.40, v * 37, .014), (1.468, v * 50, .014)], .046, .006, farbe('#3c1a64'))
        b.kasten((v * .112, -.108, 1.440), (.100, .014, .120), farbe('#7a3ab0'), 'UpperChest', rot=rot('y', v * 200, 'x', 24, 'z', v * 20), spitz=(.25, 1))
        b.loft([((v * .052, .028, 1.488), .046, .070, 'UpperChest'), ((v * .056, .032, 1.530), .036, .062, 'UpperChest')], lila)
    for z in (1.005, .960):
        b.punkt(z, 0, .010, farbe(gold), 6, .014)
    b.punkt(1.075, 0, .009, ton(haut, .45), 6, .001)
    # Brusthaar
    for i in range(30):
        z, w = random.uniform(1.30, 1.42), random.uniform(-26, 26)
        b.zacke(b.auf(z, w, -.003), b.lage(z, w) @ Vector((random.uniform(-.7, .7), -1, .45)), .0045, .026, ('#7a5a34', '#a8824a')[i % 2], rumpfgewicht(z), 3)
    # Goldkette mit Anhänger
    for i in range(-8, 9):
        t = abs(i) / 8
        z, w = 1.285 + .195 * t ** .8, i * 7.5
        b.kasten(b.auf(z, w, .021), (.026, .019, .013), gold if i % 2 else '#c9922e', rumpfgewicht(z), rot=b.lage(z, w) @ rot('z', -40 if i < 0 else 40 if i > 0 else 0))
    m, R, g = b.auf(1.248, 0, .018), b.lage(1.248, 0), rumpfgewicht(1.248)
    b.loft([(m, .034, .034, g), (m + R @ Z * .010, .031, .031, g)], '#c9922e', R @ X, R @ Y, n=10)
    b.loft([(m + R @ Z * .010, .022, .022, g), (m + R @ Z * .013, .020, .020, g)], '#ffe08a', R @ X, R @ Y, n=6)
    # Dicke Uhr am linken Handgelenk, Gliederarmband
    d = .19 * b.sx + .497
    for i in range(14):
        w = math.tau * i / 14
        b.kasten((d, math.sin(w) * .0475, 1.45 + math.cos(w) * .0415), (.024, .019, .008), gold if i % 2 else '#c9922e', 'LeftLowerArm', rot=rot('x', -math.degrees(w)))
    b.loft([((d, 0, 1.490), .024, .024, 'LeftLowerArm'), ((d, 0, 1.503), .022, .022, 'LeftLowerArm')], gold, n=12)
    b.loft([((d, 0, 1.503), .017, .017, 'LeftLowerArm'), ((d, 0, 1.5045), .017, .017, 'LeftLowerArm')], '#1c1c24', n=12)
    b.kasten((d + .003, .003, 1.5055), (.013, .0018, .001), '#f0f0e8', 'LeftLowerArm', rot=rot('z', 40))
    b.kasten((d - .002, .003, 1.5055), (.009, .0018, .001), '#f0f0e8', 'LeftLowerArm', rot=rot('z', 130))


PILOT = ((.013, 1.768), (.020, 1.776), (.050, 1.779), (.082, 1.776), (.0885, 1.768), (.086, 1.748), (.075, 1.728), (.058, 1.717), (.040, 1.718), (.024, 1.732), (.016, 1.750))


def udo_kopf(b, vorn, ar):
    g, gold = 'Head', '#e0b040'
    for v in (1, -1):
        # Getönte Gläser der Pilotenbrille, oben dunkel, unten heller
        um = PILOT
        m = Vector((v * .052, vorn - .0265, 1.748))
        q = [Vector((v * x, vorn - .0268 + .016 * max(0, x / .085) ** 2, z)) for x, z in um]
        b.klasse = fein.GLAS
        o = [b._punkt(p_, g) for p_ in q]
        k = b._punkt(m - Y * .006, g)
        for i in range(len(o)):
            l = (i + 1) % len(o)
            b.t = 1.3 if (q[i].z + q[l].z) / 2 < 1.742 else .9
            b._flaeche([o[i], o[l], k] if v < 0 else [o[l], o[i], k], '#2a1a34', 'Farbe')
        b.t = 1.0
        b.klasse = None
    brille(b, PILOT, gold, .0034, vorn - .027)
    b.kasten((0, vorn - .030, 1.7785), (.060, .005, .005), gold, g)
    b.ring((.128, .008, 1.688), rot('y', 90), .013, .004, gold, g, 8)
    random.seed(3)
    for _ in range(46):
        x, z = random.uniform(-.080, .080), random.uniform(1.596, 1.664)
        if abs(x) > .050 or z < 1.610 or z > 1.654:
            b.kasten((x, vorn + (.001 if z > 1.625 else .012) + max(0, abs(x) - .066) * .8, z), (.004, .008, .004), '#7a5a3a', g)


BAENDCHEN = ('#d0402e', '#e0b030', '#3f9a5a', '#2f6fb0', '#d0509a', '#e07a2a', '#f2efe8', '#7a4ab0')


def holger_extra(b):
    c = b.p['fest']
    # Westentaschen in drei Reihen, mit Klappe und Knopf
    for v in (1, -1):
        for z, w, br, h in ((1.02, 52, .092, .090), (1.165, 47, .076, .070), (1.315, 44, .070, .062)):
            tasche(b, b.auf(z, v * w, .024), b.lage(z, v * w), br, h * 1.1, ton(c, .84), rumpfgewicht(z), knopf_='#d8d0c0', faden=ton(c, 1.9), dick=.016, spitz=False)
        tasche(b, b.auf(1.02, v * 92, .024), b.lage(1.02, v * 92), .062, .088, ton(c, .84), rumpfgewicht(1.02), knopf_='#d8d0c0', faden=ton(c, 1.9), dick=.014, spitz=False)
        tasche(b, b.auf(1.02, v * 148, .024), b.lage(1.02, v * 148), .095, .110, ton(c, .84), rumpfgewicht(1.02), knopf_='#d8d0c0', faden=ton(c, 1.9), dick=.012)
    # Stifte, Klebeband am Gürtel, Zettel
    for i, f in enumerate(('#2f6fb0', '#d0402e', '#1a1a22')):
        b.platte(1.362, -36 - i * 7, (.009, .055, .010), farbe(f), 0, .040)
    b.ring(b.auf(.925, 96, .034), b.lage(.96, 96), .032, .014, '#1a1a22', 'Hips', 10)
    b.platte(1.225, 45, (.044, .050, .004), farbe('#f2efe8'), 10, .036)
    # Umhängeband mit Ausweis
    for v in (1, -1):
        b.band([(1.495, v * 80, .014), (1.455, v * 40, .010), (1.38, v * 18, .008), (1.26, v * 6, .008), (1.17, v * 2, .008)], .014, .004, farbe('#d0402e'))
    b.platte(1.115, 0, (.064, .090, .006), farbe('#f2efe8'), 0, .012)
    b.platte(1.140, 0, (.054, .024, .008), farbe('#d0402e'), 0, .014)
    b.platte(1.100, -4, (.024, .032, .008), farbe('#8fa0a8'), 0, .014)
    # Bändchen an beiden Unterarmen
    r = .052 * b.glied
    for s, v in (('Left', 1), ('Right', -1)):
        for i in range(8):
            d = .315 + i * .0265
            k = r * weich(d, ((.27, .90), (.35, 1.00), (.53, .72))) + .006 + .002 * (i % 2)
            x = v * (.19 * b.sx + d)
            b.loft([((x - v * .010, 0, 1.45), k, k * 1.02, s + 'LowerArm'), ((x + v * .010, 0, 1.45), k * .98, k, s + 'LowerArm')], BAENDCHEN[(i * 3 + (v < 0) * 5) % 8], Z, Y)
            if i % 3 == 0:
                b.kasten((x, -k - .010, 1.45 + .008 * (i % 2)), (.012, .030, .004), BAENDCHEN[(i * 3 + (v < 0) * 5) % 8], s + 'LowerArm', rot=rot('x', 20))


def holger_kopf(b, vorn, ar):
    g, c = 'Head', '#1a1a22'
    # Headset: Bügel über den Kopf, zwei Muscheln, Mikrofon links
    n = 19
    reihen = []
    for i in range(n):
        w = math.pi * i / (n - 1)
        a = Vector((math.cos(w), 0, math.sin(w)))
        m = Vector((0, .014, 1.768)) + Vector((a.x * .134, 0, a.z * .166))
        reihen.append([m + a * .007 + Y * .013, m - a * .007 + Y * .013, m - a * .007 - Y * .013, m + a * .007 - Y * .013])
    b.netz(reihen, [g] * n, lambda i, j: farbe(c))
    for v in (1, -1):
        b.loft([((v * .112, .012, 1.728), .040, .036, g), ((v * .136, .012, 1.728), .042, .038, g), ((v * .150, .012, 1.728), .030, .027, g)], c, Z, Y, n=16)
        weichform(b, [((v * .108, .012, 1.728), .034, .030, g), ((v * .112, .012, 1.728), .043, .039, g), ((v * .121, .012, 1.728), .044, .040, g), ((v * .125, .012, 1.728), .038, .034, g)], '#3a3a44', Z, Y, n=16, stufen=2, rille=.001)
        b.kasten((v * .1385, .012, 1.775), (.008, .018, .060), '#4a4a56', g, rot=rot('y', v * -5))
        b.loft([((v * .150, .012, 1.728), .018, .016, g), ((v * .153, .012, 1.728), .016, .014, g)], '#d0402e', Z, Y, n=6)
    w = [Vector(q) for q in ((.146, -.006, 1.706), (.134, -.070, 1.666), (.098, -.124, 1.636), (.050, -.146, 1.622))]
    for q, z in zip(w, w[1:]):
        d = (z - q).normalized()
        R = d.to_track_quat('Z', 'Y').to_matrix()
        b.loft([(q, .0045, .0045, g), (z + d * .003, .0045, .0045, g)], c, R @ X, R @ Y, n=5)
    b.kugel(w[-1], .014, '#3a3a44', g, 6, 4)


def N(name, wer, bau, haut, frisur, haar, oberteil, aermel, hose, **k):
    return dict(dict(nr=2, art='meckerer'), name=name, wer=wer, bau=bau, haut=haut, frisur=frisur, haar=haar, oberteil=oberteil, aermel=aermel, hose=hose, **k)


def malte_extra(b):
    """Selbst gestrickter Pulli mit Zopfmuster, Buttons, Jutebeutel an langer Schulterschnur."""
    wolle = b.p['fest']
    for v in (1, -1):
        b.zopf([b.auf(1.42 - i * .055, v * 24, .017) for i in range(8)], farbe(wolle), ton(wolle, 1.5), wolle, .9, .030)
    # Rollkragen
    weichform(b, [((0, .006, 1.472), .088, .080, 'UpperChest'), ((0, .008, 1.490), .100, .092, 'UpperChest'), ((0, .010, 1.512), .098, .091, 'UpperChest'), ((0, .012, 1.532), .094, .088, 'UpperChest'), ((0, .013, 1.546), .083, .078, 'UpperChest'), ((0, .013, 1.538), .072, .068, 'UpperChest')], ton(wolle, .80), n=36, stufen=2, rille=.0032, rau=.004)
    # Buttons: Becher durchgestrichen, Blatt, Sonne
    for z, w, r, grund, bild in ((1.385, 44, .025, '#f2efe8', '#c0342a'), (1.330, 52, .021, '#3f7d5a', '#f0d050'), (1.325, 34, .018, '#e0b030', '#7a3a20')):
        m, R, g = b.auf(z, w, .012), b.lage(z, w), rumpfgewicht(z)
        b.loft([(m, r, r, g), (m + R @ Z * .007, r * .94, r * .94, g)], farbe(grund), R @ X, R @ Y, n=9)
        b.kasten(m + R @ Z * .009, (r * 1.3, r * .32, .004), bild, g, rot=R @ rot('z', 45))
        if grund == '#f2efe8':
            b.kasten(m + R @ Z * .008, (r * .55, r * .85, .003), '#8a8a94', g, rot=R, spitz=(.75, 1))
        else:
            b.kasten(m + R @ Z * .009, (r * 1.1, r * .30, .004), bild, g, rot=R @ rot('z', -45))
    # Schnur von der linken Schulter zur rechten Hüfte, vorn und hinten
    jute = '#b99a62'
    b.band([(1.462, 52, .014), (1.40, 34, .016), (1.31, 10, .018), (1.21, -18, .018), (1.10, -46, .018), (1.00, -72, .020)], .030, .006, farbe(jute))
    b.band([(1.470, 118, .014), (1.40, 146, .016), (1.31, 172, .016), (1.21, -160, .016), (1.10, -130, .018), (1.00, -104, .020)], .030, .006, farbe(jute))
    # Der Beutel hängt voll und schief an der Hüfte
    x = -(.185 * b.sx + .055)
    b.loft([((x - .006, .005, .700), .030, .095, 'Hips', .3), ((x - .020, .005, .760), .052, .135, 'Hips', .3), ((x - .012, .005, .880), .044, .140, 'Hips', .3), ((x, .005, .985), .022, .130, 'Hips', .3)], farbe(jute))
    b.loft([((x - .001, .005, .970), .027, .134, 'Hips', .3), ((x + .001, .005, .992), .025, .132, 'Hips', .3)], ton(jute, .7))
    # Aufdruck: ein Blatt
    b.kasten((x - .066, .005, .845), (.006, .075, .075), '#3f7d5a', 'Hips', rot=rot('x', 45))
    b.kasten((x - .067, .005, .800), (.006, .010, .060), '#2a5a3c', 'Hips')
    # Pilze gucken heraus
    for y, z, c in ((-.055, 1.020, '#8a4a2a'), (.010, 1.036, '#a85a32'), (.062, 1.016, '#8a4a2a')):
        b.loft([((x, y, z - .05), .009, .009, 'Hips'), ((x, y, z), .010, .010, 'Hips')], '#e8dcc0', n=6)
        b.loft([((x, y, z - .004), .030, .030, 'Hips'), ((x, y, z + .012), .022, .022, 'Hips'), ((x, y, z + .024), .006, .006, 'Hips')], c, n=7)


def malte_kopf(b, vorn, ar):
    """Hinten unter dem Helm hängt der Dutt, der Helm selbst liegt in kleidung.py."""
    g, haar = 'Head', b.p['haar']
    b.loft([((0, .130, 1.785), .022, .022, g), ((0, .160, 1.775), .046, .044, g), ((0, .190, 1.768), .052, .050, g), ((0, .220, 1.762), .036, .034, g), ((0, .232, 1.760), .010, .010, g)], farbe(haar), X, Z)
    b.loft([((0, .146, 1.782), .030, .030, g), ((0, .158, 1.779), .032, .032, g)], '#e0b030', X, Z)
    for w in (20, 140, 260):
        b.kasten((math.cos(math.radians(w)) * .036, .200, 1.767 + math.sin(math.radians(w)) * .036), (.040, .034, .010), ton(haar, 1.4), g, rot=rot('y', -w - 90))


def banane_extra(b):
    """Bananenkostüm: ein gebogener Schlauch bis zu den Knien, die Kapuze lässt das Gesicht frei."""
    gelb, braun = '#f2cf3a', '#5a3a1c'
    bogen = lambda z: .10 * ((z - 1.25) / .75) ** 2
    zs = ((.56, .150, .140), (.62, .185, .168), (.70, .208, .188), (.90, .245, .215), (1.12, .262, .225), (1.32, .255, .210), (1.42, .238, .196), (1.49, .205, .172), (1.535, .160, .150))
    random.seed(7)
    # Druckstellen: Ort als (Höhe, Winkel, Größe)
    dellen = [(random.uniform(.68, 1.44), random.uniform(-2.4, 2.4), random.uniform(.020, .052)) for _ in range(17)]
    b.klasse = fein.STOFF
    def schale_(st, mitte, n, reihen_, g_, eck, stelle=True):
        """Sechs Kanten wie bei einer Banane, dazwischen flache Bahnen mit feinen Längsfasern"""
        st_ = [(z, w_) for z, *w_ in st]
        st_ = [(z, tuple(w_)) for z, w_ in st_]
        zz = [st[0][0] + (st[-1][0] - st[0][0]) * i / reihen_ for i in range(reihen_ + 1)]
        idx, orte = [], []
        for i, z in enumerate(zz):
            rx, ry = kurve(z, st_)
            r = []
            for j in range(n):
                a = math.tau * j / n
                k = 1 + eck * (math.cos(a * 6) - .4) * .5 + .006 * math.sin(a * 17 + z * 5)
                k *= 1 - .012 * glocke_((z * 9) % 1.0, .5, .12) * (abs(math.sin(a)) > .5)  # Knicke an den Seiten
                p = Vector((math.sin(a) * rx * k, mitte(z) - math.cos(a) * ry * k, z))
                r.append(b._punkt(p, g_(z)))
            idx.append(r)
            orte.append([math.tau * j / n for j in range(n)])
        for i in range(reihen_):
            for j in range(n):
                k = (j + 1) % n
                a, z = math.tau * (j + .5) / n, (zz[i] + zz[i + 1]) / 2
                kante = .80 + .22 * abs(math.sin(a * 3)) ** .5
                viereck(b, [idx[i][j], idx[i][k], idx[i + 1][k], idx[i + 1][j]], gelb, kante * (1.05 if j % 2 else .97), .03)
        b.t = .6
        b._flaeche(list(reversed(idx[0])), braun, 'Farbe')
        b.t = 1.0
        b._flaeche(list(idx[-1]), gelb, 'Farbe')
    w_ = lambda z: 'Hips' if z < .95 else rumpfgewicht(z)
    schale_(zs, lambda z: bogen(z) - .012, 36, 22, w_, .055)
    # Braune Druckstellen, unregelmäßig und je mit dunklerem Kern
    st = [(z, (rx, ry)) for z, rx, ry in zs]
    for z0, a0, gr in dellen:
        form_ = [gr * random.uniform(.55, 1.1) for _ in range(11)]
        for k, c_, h in ((1.0, '#8a5f22', .0045), (.62, braun, .0062)):
            q = []
            for i in range(11):
                w = math.tau * i / 11
                z, a = z0 + math.sin(w) * form_[i] * k * 1.2, a0 + math.cos(w) * form_[i] * k / .23
                rx, ry = kurve(z, st)
                e_ = 1 + .055 * (math.cos(a * 6) - .4) * .5
                q.append(Vector((math.sin(a) * (rx * e_ + h), bogen(z) - .012 - math.cos(a) * (ry * e_ + h), z)))
            m = sum(q, Vector()) / 11
            aus = Vector((math.sin(a0), -math.cos(a0), 0))
            m += aus * .004
            for i in range(11):
                b.plaettchen([q[i], q[(i + 1) % 11], m], aus, c_, w_(z0))
    weichform(b, [((0, bogen(.55) - .012, .543), .140, .130, 'Hips'), ((0, bogen(.55) - .012, .552), .158, .148, 'Hips'), ((0, bogen(.57) - .012, .575), .172, .158, 'Hips'), ((0, bogen(.57) - .012, .592), .176, .162, 'Hips'), ((0, bogen(.57) - .012, .604), .166, .152, 'Hips')], farbe(braun), n=30, stufen=1, rille=.004)
    g = 'Head'
    schale_(((1.520, .150, .125), (1.620, .157, .129), (1.760, .152, .129), (1.870, .132, .138), (1.960, .092, .100), (2.040, .046, .050)), lambda z: .060 + .002 * sanft_((z - 1.5) / .3) + .036 * sanft_((z - 1.86) / .2), 30, 13, lambda z: g, .05, False)
    weichform(b, [((0, .094, 2.024), .046, .050, g), ((0, .098, 2.036), .054, .057, g), ((0, .112, 2.066), .040, .043, g), ((0, .124, 2.094), .033, .035, g), ((0, .137, 2.116), .034, .034, g), ((0, .142, 2.124), .027, .027, g)], farbe(braun), n=14, stufen=2, rille=.003)
    b.klasse = None
    # Aufkleber wie im Supermarkt
    b.kasten((.085, bogen(1.24) - .012 - .216, 1.24), (.085, .012, .060), '#2f6fb0', rumpfgewicht(1.24), rot=rot('z', 22))
    b.kasten((.086, bogen(1.24) - .012 - .223, 1.24), (.060, .010, .012), '#f2efe8', rumpfgewicht(1.24), rot=rot('z', 22))


# Farben sind fest, nichts hat Alpha 0
NAMEN = (
    N('raucher', 'm', 'dünn', '#cbb7a4', 'zottel', '#241a15', 'unterhemd', 'kein', '#46566a', fest='#b0a68c', muster='fest_rippen', mager=.74, muskel=.88, schultern=1.03, buckel=.052, beinweite=1.16, beinenden={-1: .20}, strumpf='#a08a72', fuesse=harry_fuesse, eingefallen=1.0, kiefer=.90, nase=1.25, adamsapfel=True, hals=.012,
      extra=harry_extra, kopf_extra=harry_kopf, bart='eigener', bartfarbe_='#2a201a', braue='#2a1e18', brauenhoehe=.015, guertel='#3a3a34', gesicht=dict(auge={1: 1.16, -1: 1.16}, augapfel='#e8180c', iris='#3a2418', lid={1: .50, -1: .34}, blick={1: (.004, -.006), -1: (-.003, -.003)}, braue_w={1: -14, -1: -10}, braue_z={1: .012, -1: .015}, mund='schief')),
    N('spitzer', 'm', 'normal', '#dca488', 'alt', '#e4e0d8', 'hemd', 'hoch', '#5a4028', fest='#7a3a28', muster='karo_fest', karo=('#8f4630', '#6a3a26', '#3e2418'), aermelstreifen=('#8f4630', '#5a3022'),
      bauch=.52, buckel=.050, kragen='#8f4630', knopfleiste=True, guertel='#4a3420', nase=1.3, ohren=1.25, kopf_extra=spitzer_kopf, extra=spitzer_extra, brauenhoehe=.020, schuh='#3a2a20', gesicht=dict(lid={1: .15, -1: .15})),
    N('greta', 'f', 'normal', '#f0c4a4', 'zoepfe', '#e2c678', 'shirt', 'kurz', '#2f5f9a', fest='#e0b030', muster='fest', saum=.94, ausschnitt='rund', extra=greta_extra, kopf_extra=greta_kopf, schuh='#6b4a2e', braue='#c09a50', guertel='#24497a',
      gesicht=dict(iris='#4a86b8', lid={1: .85, -1: .85}, blick={1: (0, .001), -1: (0, .001)}, braue_w={1: -4, -1: -4}, mund='laecheln')),
    N('maurice', 'm', 'normal', '#dfae8c', 'flach', '#5a4028', 'shirt', 'kurz', '#2f3f5a', fest='#7a7c82', muster='fest', bauch=.20, locker=True, ausschnitt='rund', kopf_extra=maurice_kopf, schuh='#cfc8bc',
      gesicht=dict(auge={1: 1.28, -1: .90}, blick={1: (.011, .005), -1: (-.008, -.004)}, lid={1: .85, -1: .35}, braue_w={1: -16, -1: 8}, braue_z={1: .016, -1: -.004}, mund='schief')),
    N('winge', 'm', 'dick', '#dc8a70', 'kranz', '#6a4a30', 'hemd', 'hoch', '#3a3a44', fest='#7a8a9a', muster='laengs_fest', karo=('#a8b4be', '#6a7c90'), kragen='#a8b4be', knopfleiste=True, bart='schnauzer', bartfarbe='#5a3a24', nase=1.35, nasenfarbe='#cc4a3a', doppelkinn=True,
      extra=winge_extra, kopf_extra=winge_kopf, gesicht=dict(lid={1: .12, -1: .02})),
    N('kai', 'm', 'dünn', '#e8b898', 'gel', '#1a1418', 'bomber', 'ueberlang', '#2b2b38', fest='#2a2a36', muster='fest', saum=.92, aermelweite=1.34, schultern=1.16, extra=kai_extra, kopf_extra=kai_kopf, nase=1.15, ohren=1.2, schuh='#3a2a2e',
      gesicht=dict(auge={1: 1.12, -1: 1.12}, blick={1: (-.006, .001), -1: (-.006, .001)}, lid={1: .70, -1: .45}, braue_w={1: -14, -1: 14}, braue_z={1: .010, -1: -.004}, mund='grinsen')),
    N('udo', 'm', 'dick', '#c47a4a', 'vokuhila', '#c9a45a', 'offen', 'kurz', '#f2efe8', fest='#5a2a8a', muster='fest', bauch=1.08, ringe={1: (0, 2), -1: (0, 1, 3)}, extra=udo_extra, kopf_extra=udo_kopf, guertel='#2a1a14', schnalle='#f0c24a', schuh='#e8e4da', doppelkinn=True,
      gesicht=dict(mund='grinsen')),
    N('holger', 'm', 'dünn', '#b87a58', 'wellig', '#4a3428', 'jacke', 'kurz', '#4a4438', fest='#6b6a45', muster='fest', unten='#8fa0a8', aermelfarbe='#8fa0a8', kragen='#8fa0a8', extra=holger_extra, kopf_extra=holger_kopf, schultern=1.04, nase=1.2,
      gesicht=dict(lid={1: .75, -1: .75}, blick={1: (0, 0), -1: (0, 0)}, braue_w={1: 14, -1: 14}, mund='offen')),
    N('malte', 'm', 'dünn', '#e8b898', 'zurueck', '#8a5230', 'strick', 'lang', '#6a5a3a', fest='#a8552e', muster='karo_fest', karo=('#a8552e', '#8a4424', '#c4703c'), aermelstreifen=('#a8552e', '#d8a04a'), locker=True, extra=malte_extra, kopf_extra=malte_kopf, brille='rund', bart='voll', bartfarbe='#8a5230', braue='#7a4628', schuh='#6b4a2e', hals=.010,
      gesicht=dict(auge={1: 1.08, -1: 1.08}, lid={1: .90, -1: .80}, braue_w={1: 12, -1: 12}, braue_z={1: .010, -1: .006}, mund='offen')),
    N('banane', 'm', 'normal', '#b87a58', 'glatze', '#2a201a', 'shirt', 'lang', '#4a3a28', fest='#e0c890', muster='fest', extra=banane_extra, bart='schmal', bartfarbe='#2a201a', schuh='#5a3a1c',
      gesicht=dict(lid={1: .02, -1: .02}, mund='offen')),
)


# Der letzte in der Schlange. Hemd, Kragen und Blüten haben genau die Farben aus hawaiigast.gd
HAWAII = N('hawaiigast', 'm', 'normal', '#d9a07a', 'wellig', '#5a3a22', 'hemd', 'kurz', '#8a7a4b', nr=5, art='aengstlich', fest='#1f8c9a', muster='fest', saumton=1.0, kragen='#1b7c8c', unterteil='kurz', guertel='#4a2f1f', schnalle='#c9a45a', bauch=.42, fein=True,
           saum=.875, aermelweite=1.12, socken='#e9e6df', schuh='#e9e6df', schuhakzent='#f27a1c', gesicht=dict(mund='grinsen', auge={1: 1.12, -1: 1.05}, lid={1: .62, -1: .74}, braue_w={1: -14, -1: -14}))


def hawaii_koerper(b, p):
    gast_oberteil(b)
    gast_arme(b)
    gast_beine(b)
    random.seed(7)
    orte = []
    while len(orte) < 26:
        z, w = random.uniform(.93, 1.44), random.uniform(-180, 180)
        if abs(w) < 9 or z > 1.34 and 62 < abs(w) < 118 or any(abs(z - a) < .055 and abs((w - c + 180) % 360 - 180) < 22 for a, c in orte):
            continue
        orte.append((z, w))
        col = ('#f2b21c', '#f27a1c', '#f2d04a')[len(orte) % 3]
        gr, d = random.uniform(.017, .024), random.uniform(0, 1.2)
        P = lambda a, r_, ab: b.auf(z + math.sin(a) * r_, w + math.cos(a) * r_ * 330, ab)
        n = b.lage(z, w) @ Z
        for i in range(5):
            a = d + math.tau * i / 5
            b.t = 1.06 if i % 2 else .94
            b.plaettchen([P(a, .003, .013), P(a - .42, gr, .012), P(a, gr * 1.35, .013), P(a + .42, gr, .012)], n, col, rumpfgewicht(z))
        b.t = 1.0
        b.plaettchen([P(d + math.tau * i / 4, .007, .016) for i in range(4)], n, '#ffe27a', rumpfgewicht(z))
    for i in range(6):
        b.punkt(.915 + i * .092, 0, .0085, farbe('#ffe27a'), 5, .010)
    for q in b.c.get('kram', ()):
        charakter.kram(b, *q)
    gastkopf(b)


HAWAII_ART = dict(putzen=True, streuung=.045, frei=lambda m, c: .80 < m.z < .935 and abs(m.x) < .16)


if __name__ == '__main__':
    os.makedirs(ZIEL, exist_ok=True)
    if NUR_NAMEN is not None:
        for p in NAMEN:
            if not NUR_NAMEN or p['name'] in NUR_NAMEN[0].split(','):
                gast(p)
        if NUR_GAESTE is None:
            sys.exit()
    if NUR_GAESTE is not None:
        nummern = [int(n) for n in NUR_GAESTE[0].split(',')] if NUR_GAESTE else range(1, 25)
        for p in GAESTE:
            if p['nr'] in nummern:
                gast(p)
        sys.exit()
    if '--fistus' in sys.argv:
        import fistus
        figur('fistus', dict(fistus.MASS), ('ruhe', 'schlag', 'titelpose'), fistus.koerper_fistus, fein_=fistus.FEIN)
        sys.exit()
    if '--hawaii' in sys.argv:
        figur('hawaiigast', HAWAII, ('ruhe', 'umfallen'), hawaii_koerper, fein_=HAWAII_ART)
        sys.exit()
    if any(a.split('=')[0] == '--menge' for a in sys.argv):
        import menge
        if '--hiebe' in sys.argv:
            menge.haltungen('hieb')
            sys.exit()
        nur = next(([int(n) for n in a.split('=')[1].split(',')] for a in sys.argv if a.startswith('--menge=')), None)
        menge.baue(nur)
        if not nur:
            menge.haltungen()
        sys.exit()
    kerle_ = next((a.split('=')[1:] for a in sys.argv if a.split('=')[0] == '--kerle'), None)  # --kerle oder --kerle=albrecht,security
    if kerle_ is not None:
        import kerle
        kerle.baue(kerle_[0].split(',') if kerle_ else None)
        sys.exit()
    bibliothek('bewegung_4.glb')
    if NUR_BEWEGUNG:
        sys.exit()
    import fistus
    figur('fistus', dict(fistus.MASS), ('ruhe', 'schlag', 'titelpose'), fistus.koerper_fistus, fein_=fistus.FEIN)
    figur('hawaiigast', HAWAII, ('ruhe', 'umfallen'), hawaii_koerper, fein_=HAWAII_ART)
    import kerle
    kerle.baue()
    import menge
    menge.baue()
    menge.haltungen()
    for p in GAESTE + NAMEN:
        gast(p)
