"""Erzeugt alle Figuren mit Skelett und Animationen. Aufruf: blender -b --python-exit-code 1 -P figuren.py -- ZIELORDNER"""
import sys, os, math, random, json, struct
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
        self.frau = p['wer'] == 'f'
        self.sx = {'dünn': .90, 'normal': 1.0, 'dick': 1.20}[p['bau']] * (.90 if self.frau else 1.0) * p.get('schultern', 1)
        self.glied = {'dünn': .80, 'normal': 1.0, 'dick': 1.15}[p['bau']] * (.90 if self.frau else 1.0) * p.get('mager', 1)
        self.voll = p.get('bauch', 1.0 if p['bau'] == 'dick' else 0.0)
        # Gäste aus der Nähe bekommen feinere Köpfe und Hände, die Doppelgänger in der Menge nicht
        self.c = charakter.CHARAKTER.get(p.get('name') or p['nr']) if p.get('fein') else None
        if self.c:
            self.flach = set()
        self.boss = self.c is not None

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
        ab += self.falte(z, w)
        return Vector((e(s) * (b + ab), .004 - e(c) * ((vo if c > 0 else hi) + ab), z))

    def falte(self, z, w):
        """Falten im Oberteil: von der Achsel zum Bund, quer über der Hüfte, Mulde am Rückgrat"""
        s = abs((w + 180) % 360 - 180)
        g = lambda x, m, b: math.exp(-((x - m) / b) ** 2)
        t = max(0, min(1, (1.40 - z) / .42))
        k = weich(z, ((.93, 0), (1.0, 1.0), (1.42, 1.0), (1.48, 0))) * (1 - .5 * self.voll)
        h = 0
        for w0, w1, q in ((80, 24, .011), (100, 62, .010), (112, 152, .011)):
            h += q * g(s, w0 + (w1 - w0) * t, 10) * math.sin(math.pi * min(1, t * 1.1 + .12))
        quer = abs((z * 9 + s * .012 + self.p['nr'] * .37) % 1.0 - .5) * 4 - 1
        return k * (h + .0065 * quer * g(z, 1.06, .09) - .008 * g(s, 180, 14))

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

    def rumpf(self, z0, z1, col, ab=0.0, weit=None, unten=None, oben=None):
        """Rumpfstück von z0 bis z1. col(z, w) -> Farbe, weit(z, w) -> Abstand zusätzlich."""
        hs = [z0] + [h for h in HOEHEN if z0 + .012 < h < z1 - .012] + [z1]
        wi = [(i + .5) * 360 / ECKEN - 180 for i in range(ECKEN)]
        idx = [[self._punkt(self.auf(z, w, ab + (weit(z, w) if weit else 0)), rumpfgewicht(z)) for w in wi] for z in hs]
        far = lambda i, j: col((hs[i] + hs[i + 1]) / 2, (j + 1) * 360 / ECKEN - 180, i, j)
        for i in range(len(hs) - 1):
            for j in range(ECKEN):
                k, z, w, c = (j + 1) % ECKEN, (hs[i] + hs[i + 1]) / 2, (j + 1) * 360 / ECKEN - 180, far(i, j)
                q = [idx[i][j], idx[i][k], idx[i + 1][k], idx[i + 1][j]]
                # Jedes Feld in zwei Dreiecke mit eigenem Ton, die Flanken der Falten dunkler oder heller
                t = 1 + 7 * (self.falte(z, w + 7) - self.falte(z, w - 7)) * (1 if (w + 180) % 360 > 180 else -1)
                for n, e in enumerate(((q[0], q[1], q[2]), (q[0], q[2], q[3])) if (i + j) % 2 else ((q[0], q[1], q[3]), (q[1], q[2], q[3]))):
                    self.t = t * (1.03 if n else .97)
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
            self.kasten(Vector(q) + X * v * .009, (dick * (1 - .045 * i), dick * (.82 - .036 * i), dick * 1.18), hell if i % 2 else c, g(q[2]), rot=rot('y', v * 26), spitz=(.72, .8))
        self.kasten(ende, (dick * .54, dick * .54, .020), band, g(ende.z))
        self.kasten(ende - Z * .034, (dick * .60, dick * .46, .052), c, g(ende.z), spitz=(.6, .8))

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
    rand = F(.5)
    dick = b.voll > .6
    if art in ('traeger', 'tank', 'unterhemd', 'bauchfrei'):
        # Haut an Brust, Schultern und Bauch, darüber der Stoff mit zwei Trägern
        z1 = {'traeger': 1.375, 'tank': 1.40, 'unterhemd': 1.40, 'bauchfrei': 1.375}[art]
        z0 = 1.16 if art == 'bauchfrei' else .945
        b.rumpf(z1 - .05, 1.51, lambda *a: farbe(haut))
        if art == 'bauchfrei':
            b.rumpf(.90, 1.20, lambda *a: farbe(haut))
            b.punkt(1.035, 0, .010, ton(haut, .45), 6)
        b.rumpf(z0, z1, col, .010)
        br = {'traeger': .030, 'bauchfrei': .040, 'tank': .062, 'unterhemd': .050}[art]
        for v in (1, -1):
            w = 38 if br < .05 else 42
            b.band([(z1 - .02, v * w, .008), (1.43, v * w, .008), (1.475, v * (w + 14), .008), (1.492, v * 90, .010), (1.475, v * (166 - w), .008), (1.43, v * (180 - w), .008), (z1 - .02, v * (180 - w), .008)], br, .006, F(1.0))
        b.band([(z1 - .012, w, .012) for w in range(-54, 55, 18)], .018, .004, F(2.2 if art == 'tank' else .55))
        if art == 'bauchfrei':
            b.rumpf(1.15, 1.178, lambda *a: rand, .013)
    else:
        weit = None
        if art == 'weste':
            weit = lambda z, w: .020 + .010 * (round((z - .9) / .045) % 2)  # Steppweste
            col = lambda z, w, i, j: H(1.0 if i % 2 else .62)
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
            b.rumpf(saum - .012, saum + .032, lambda z, w, i, j: F(.55 if j % 2 else .75), .010 if dick else .006)
    ab = .014 if p.get('locker') else {'weste': .030, 'weit': .034, 'pulli': .012, 'pulli_ohne': .012, 'bluse_weit': .016}.get(art, 0)
    hs = (.945, 1.02, 1.095, 1.17, 1.245, 1.32, 1.395, 1.45)
    # Halsausschnitt
    if p.get('ausschnitt') == 'rund':
        b.loft([((0, .002, 1.492), .080, .076, 'UpperChest'), ((0, .006, 1.522), .072, .069, 'UpperChest')], rand if p.get('buendchen') else F(.7))
    # Kragen aus zwei Ecken und einem Ring
    if p.get('kragen'):
        k = p['kragen'] if isinstance(p['kragen'], tuple) else F(1.5) if p['kragen'] is True else farbe(p['kragen'])
        b.loft([((0, .010, 1.484), .084, .078, 'UpperChest'), ((0, .014, 1.535), .074, .070, 'UpperChest')], k)
        if p.get('offen', True):
            b.kasten(b.auf(1.440, 0, .002), (.016, .014, .100), ton(haut, .95), 'UpperChest', rot=b.lage(1.45, 0) @ rot('x', -90), spitz=(4.2, 1))
        for v in (1, -1):
            b.kasten((v * .042, -.082, 1.497), (.072, .022, .050), k, 'UpperChest', rot=rot('y', v * 32, 'x', -22), spitz=(.9, .7))
    if p.get('knopfleiste'):
        oben = 1.40 if p.get('offen', True) else 1.45
        b.band([(z, 0, ab + .003) for z in ([saum + .006] + [h for h in hs if saum + .03 < h < oben - .02] + [oben])], .034, .005, F(1.45))
        for i in range(p.get('knoepfe', 6)):
            z = saum + .035 + i * (oben - saum - .05) / (p.get('knoepfe', 6) - 1)
            b.punkt(z, 0, p.get('knopf_r', .0085), farbe(p.get('knopffarbe', '#d8d0c0')), 6, ab + .009)
    if p.get('spannt'):
        # Zwischen den Knöpfen klafft das Hemd
        for z in (1.00, 1.09, 1.18):
            b.platte(z, 0, (.040, .040, .006), farbe('#c9c2b8'), 45, .009)
            for v in (1, -1):
                b.band([(z, v * 7, .002), (z + .012, v * 17, .002), (z + .030, v * 27, .001)], .008, .003, F(.42))
    if p.get('brusttasche'):
        for v in (1, -1) if p['brusttasche'] == 2 else (1,):
            b.platte(1.325, v * 36, (.070, .072, .008), F(.62), 0, ab + .001)
            b.platte(1.358, v * 36, (.074, .018, .011), F(.42), 0, ab + .002)
    if p.get('reissverschluss'):
        b.band([(z, 0, ab) for z in ([saum + .006] + [h for h in hs if h > saum + .03])], .014, .006, farbe('#b8b4ac'))
    if p.get('steppkragen'):
        b.loft([((0, .008, 1.478), .104, .096, 'UpperChest'), ((0, .012, 1.52), .098, .092, 'UpperChest'), ((0, .018, 1.558), .092, .086, 'UpperChest')], H(.8))
    if art in ('pulli', 'pulli_ohne'):
        # Kapuze im Nacken, Bändel, Bauchtasche
        b.loft([((0, .062, 1.435), .100, .056, 'UpperChest'), ((0, .078, 1.495), .122, .078, 'UpperChest'), ((0, .070, 1.548), .110, .066, 'UpperChest'), ((0, .056, 1.572), .080, .040, 'UpperChest')], H(.72))
        b.loft([((0, .004, 1.488), .088, .082, 'UpperChest'), ((0, .008, 1.532), .080, .074, 'UpperChest')], H(.72))
        for v in (1, -1):
            b.band([(1.462, v * 16, .014), (1.40, v * 13, .014), (1.33 - v * .02, v * 12, .014)], .009, .004, farbe('#d8d0c0'))
            b.punkt(1.32 - v * .02, v * 12, .009, farbe('#8d8478'), 4, .014)
        b.platte(1.03, 0, (.170, .115, .014), H(.62), 0, ab + .002, (.72, 1))
    if art == 'jacke':
        for v in (1, -1):
            b.band([(z, v * 30, .022) for z in ([saum + .004] + [h for h in hs if h > saum + .03 and h < 1.42] + [1.47])], .030, .008, F(.55))
            b.platte(1.02, v * 62, (.085, .075, .010), F(.62), 0, .020)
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


def gast_arme(b):
    p, haut, g = b.p, b.p['haut'], b.glied
    ae = p['aermel']
    r = .052 * g
    k = p.get('aermelfarbe')
    f1 = farbe(k) if k else farbe(p['fest']) if 'fest' in p else H(p.get('aermelton', 1.0))
    f2 = ton(k, .7) if k else ton(p['fest'], p.get('saumton', .5)) if 'fest' in p else H(p.get('buendchenton', .5))
    streifen = p.get('muster', '').startswith('quer')
    for s, v in (('Left', 1), ('Right', -1)):
        sch, o, u, h = s + 'Shoulder', s + 'UpperArm', s + 'LowerArm', s + 'Hand'
        x = lambda d: (v * (.19 * b.sx + d), 0, 1.45)
        halb = {o: .5, u: .5}
        def ansatz(hoch, tief):
            """Runde Schulter: Ringe von der Brust bis zum Oberarm, der Knochen wechselt allmählich."""
            return [((v * (.19 * b.sx + d), 0, z), r * a * hoch, r * c * tief, {sch: 1 - q, o: q} if q else sch) for d, z, a, c, q in
                    ((-.090, 1.424, .52, .80, 0), (-.062, 1.434, .88, 1.14, .15), (-.030, 1.440, 1.06, 1.32, .4), (0, 1.445, 1.14, 1.39, .65), (.030, 1.449, 1.18, 1.40, .88))]
        if ae == 'kein':
            mu = p.get('muskel', 1.0)
            b.loft([*ansatz(.98, .92), (x(.055), r * 1.17 * mu, r * 1.24 * mu, o), (x(.13), r * 1.08 * mu, r * 1.12 * mu, o), (x(.27), r * .86, r * .88, halb),
                    (x(.35), r * .96, r * .96, u), (x(.53), r * .66, r * .70, u)], haut, Z, Y)
        else:
            ende = {'kurz': .17, 'halb': .235, 'hoch': .27, 'lang': .505, 'ueberlang': .66}[ae]
            if ae == 'ueberlang':
                pass
            elif ae == 'lang':
                b.loft([(x(.46), r * .72, r * .74, u), (x(.53), r * .66, r * .70, u)], haut, Z, Y)
            else:
                b.loft([(x(ende - .06), r * .96, r * .98, o), (x(.27), r * .86, r * .88, halb), (x(.35), r * .96, r * .96, u), (x(.53), r * .66, r * .70, u)], haut, Z, Y)
            w = p.get('aermelweite', 1.0)
            ringe = [*ansatz(.97, 1.0), (x(.06), r * 1.25 * w, r * 1.36 * w, o), (x(.11), r * 1.28 * w, r * 1.36 * w, o)]
            if ae == 'kurz':
                ringe += [(x(.17), r * 1.40 * w, r * 1.44 * w, o)]
            elif ae == 'halb':
                ringe += [(x(.17), r * 1.34 * w, r * 1.38 * w, o), (x(.235), r * 1.38 * w, r * 1.42 * w, {o: .7, u: .3})]
            elif ae == 'hoch':
                ringe += [(x(.20), r * 1.18, r * 1.22, o), (x(.24), r * 1.16, r * 1.20, {o: .7, u: .3})]
            elif ae == 'ueberlang':
                ringe += [(x(.19), r * 1.42 * w, r * 1.44 * w, o), (x(.27), r * 1.26 * w, r * 1.30 * w, halb), (x(.35), r * 1.44 * w, r * 1.44 * w, u), (x(.44), r * 1.30 * w, r * 1.32 * w, u), (x(.50), r * 1.46 * w, r * 1.46 * w, u), (x(.56), r * 1.24 * w, r * 1.28 * w, {u: .4, h: .6}), (x(.61), r * 1.34 * w, r * 1.36 * w, h)]
            else:
                ringe += [(x(.19), r * 1.20 * w, r * 1.24 * w, o), (x(.27), r * 1.12 * w, r * 1.15 * w, halb), (x(.37), r * 1.12 * w, r * 1.14 * w, u), (x(.47), r * 1.02 * w, r * 1.04 * w, u)]
            if streifen:
                art = p['muster']
                ringe = [(*q, .35, (H(2.6) if art == 'quer' else H(.38)) if i % 2 else H()) for i, q in enumerate(ringe)]
            if p.get('aermelstreifen'):
                ringe = [(*q, .35, farbe(p['aermelstreifen'][i % 2])) for i, q in enumerate(ringe)]
            ab = len(b.v)
            b.loft(ringe, f1, Z, Y)
            knittern(b, ab + 16, .0065, 27, lambda q: Vector((q.x, 0, 1.45)))
            m = {'kurz': (.150, .176, 1.45 * w), 'halb': (.215, .240, 1.44 * w), 'hoch': (.232, .292, 1.36), 'lang': (.462, .508, 1.02), 'ueberlang': (.605, .665, 1.22 * w)}[ae]
            if p.get('gerollt'):
                m = (.125, .180, 1.56)
            gw = o if m[1] < .2 else halb if m[1] < .4 else u if m[1] < .6 else h
            b.loft([(x(m[0]), r * m[2], r * m[2] * 1.03, gw), (x((m[0] + m[1]) / 2), r * m[2] * 1.05, r * m[2] * 1.08, gw), (x(m[1]), r * m[2] * .98, r * m[2] * 1.01, gw)], f2, Z, Y)
        pranke(b, v, v * (.19 * b.sx + .52), h, haut, 'offen', (.80 if b.frau else .98) * (1.06 if p['bau'] == 'dick' else 1))


def gast_beine(b):
    p, haut = b.p, b.p['haut']
    m = {'dünn': .82, 'normal': 1.0, 'dick': 1.18}[p['bau']] * (.95 if b.frau else 1.0) * (1 + (p.get('mager', 1) - 1) * .6)
    dick = b.voll > .6
    hose, schuhe = p['hose'], p.get('schuh', '#cfc8bc' if p['nr'] % 2 else ('#4a342a', '#34343e', '#6a4a30')[p['nr'] // 2 % 3])
    sohle = '#eceae4' if p['nr'] % 2 else '#18181e'
    art = p.get('unterteil', 'lang')
    rock = art.startswith('rock')
    bund = .905 if dick else .955
    gurt = farbe(p.get('guertel', '#2b211c'))
    # Hüfte mit Bund
    if rock:
        ende, breit = {'rock_knie': (.50, 1.30), 'rock_kurz': (.67, 1.24)}[art]
        hs = [ende, (ende + .74) / 2, .76, .85, bund]
        reihen, gew = [], []
        wi = [(i + .5) * 360 / ECKEN - 180 for i in range(ECKEN)]
        for z in hs:
            t = max(0, (bund - z) / (bund - ende))
            bb, vo, hi = b.mass(min(max(z, .82), .90) if dick else max(z, .86))
            fa = lambda i: .012 * t * (1 if i % 2 else -1) if p.get('falten') else 0
            reihen.append([Vector((math.sin(math.radians(w)) * (bb * (1 + (breit - 1) * t) + .006 + fa(i)), -math.cos(math.radians(w)) * ((vo if abs(w) < 90 else hi) * (1 + (breit - .92) * t) + .008 + fa(i)), z)) for i, w in enumerate(wi)])
            def g(i, t=t):
                l = min(1, max(0, .5 + math.sin(math.radians(wi[i])) * (1.6 if abs(wi[i]) > 90 else .9)))
                a = min(.96, t * (2.4 if abs(wi[i]) > 90 else 1.9))
                return {'Hips': 1 - a, 'LeftUpperLeg': a * l, 'RightUpperLeg': a * (1 - l)}
            gew.append(g)
        b.netz(reihen, gew, lambda i, j: ton(hose, .60 if i == 0 else (1.25 if p.get('falten') and j % 2 else 1.0)), unten=ton(hose, .35))
    else:
        b.rumpf(.80, bund, lambda *a: farbe(hose), .002, unten=ton(hose, .7))
    b.rumpf(bund - .036, bund + .002, lambda *a: gurt if not rock else ton(hose, .7), .014)
    if not rock:
        if p.get('schnalle'):
            b.ring(b.auf(bund - .017, 0, .016), b.lage(bund - .017, 0), .030, .009, p['schnalle'], 'Hips', 8, (1.25, .85))
            b.platte(bund - .017, 0, (.012, .040, .012), farbe(p['schnalle']), 0, .016)
        elif not dick and not p.get('locker') and p['oberteil'] != 'weit':
            b.platte(bund - .017, 0, (.038, .032, .010), farbe('#9a958a'), 0, .012)
        for v in (1, -1):
            b.platte(bund - .075, v * 48, (.012, .075, .008), ton(hose, .55), v * 24, .004)
            b.platte(bund - .085, v * 145, (.085, .085, .008), ton(hose, .72), 0, .004)
    if not rock:
        for w in (-62, 62, 122, -122):
            b.kasten(b.auf(bund - .017, w, .020), (.014, .050, .008), hose, 'Hips', rot=b.lage(bund - .017, w))
        strich(b, [b.auf(bund - .040, 3, .008), b.auf(.87, 3, .008), b.auf(.825, 0, .006)], .007, (0, -1, 0), hose, 'Hips', .5)
    for s, v in (('Left', 1), ('Right', -1)):
        o, u, fu = s + 'UpperLeg', s + 'LowerLeg', s + 'Foot'
        weit = .078 if rock else .102 if dick else .088
        def x(z, y=0.0):
            t = (.93 - z) / .84
            return (v * (weit + (.112 - weit) * t), y, z)
        halb = {o: .5, u: .5}
        if art == 'lang' or art == 'hochwasser':
            unten = p.get('beinenden', {}).get(v, .07 if art == 'lang' else .20)
            w = p.get('beinweite', 1.0)
            if unten > .10:
                strumpf = p.get('strumpf', haut if art == 'lang' else '#8f3a34')
                b.loft([(x(.06, .012), .040 * p.get('mager', 1), .044 * p.get('mager', 1), u), (x(unten + .04, .012), .046 * p.get('mager', 1), .050 * p.get('mager', 1), u)], strumpf)
            ab = len(b.v)
            rohr(b, [(x(unten, .012), .060 * m * w, .068 * m * w, u, 1.0, ton(hose, .62)), (x(unten + .030, .012), .060 * m * w, .067 * m * w, u, 1.04), (x(unten + .075, .012), .054 * m * w, .060 * m * w, u, .93), (x(.27, .012), .061 * m * w, .069 * m * w, u, 1.0), (x(.37, .012), .061 * m, .071 * m, u, .96),
                     (x(.455, .002), .067 * m, .076 * m, {o: .25, u: .75}, 1.06), (x(.51), .064 * m, .072 * m, {o: .55, u: .45}, .91), (x(.57), .072 * m, .081 * m, {o: .9, u: .1}, 1.04), (x(.70), .083 * m, .094 * m, o, 1.0), (x(.83), .089 * m, .104 * m, {o: .75, 'Hips': .25}, .94), (x(.92), .080 * m, .104 * m, {o: .4, 'Hips': .6})],
                 hose, X, Y, 8, (1.04, 1.0, .95, .91, .95, 1.05, 1.08, .99), False)
            knittern(b, ab, .0065, 24, lambda q: Vector((x(q.z)[0], 0, q.z)))
            for a, c in ((.845, .775), (.800, .735)):
                strich(b, [(x(a)[0] - v * .050 * m, -.098 * m, a), (x(c)[0] + v * .022, -.110 * m, c)], .011, (0, -1, 0), hose, o, .62)
            strich(b, [(x(.54)[0] - .045 * m, .068 * m, .540), (x(.54)[0], .083 * m, .530), (x(.54)[0] + .045 * m, .068 * m, .544)], .012, (0, 1, 0), hose, halb, .58)
            if p.get('flicken'):
                b.kasten(x(.50, -.074 * m), (.075 * m, .014, .085), ton(hose, p['flicken']), halb, spitz=(.8, .8))
        else:
            b.loft([(x(.09, .012), .036 * m, .040 * m, u), (x(.20, .014), .043 * m, .047 * m, u), (x(.34, .016), .054 * m, .060 * m, u), (x(.47, .002), .051 * m, .056 * m, {o: .3, u: .7}),
                    (x(.54), .055 * m, .060 * m, {o: .8, u: .2}), *(((x(.70 if art == 'rock_kurz' else .62), .068 * m, .074 * m, o), (x(.78 if art == 'rock_kurz' else .68), .050 * m, .050 * m, o)) if rock else ((x(.70), .072 * m, .078 * m, o), (x(.86), .078 * m, .088 * m, o)))], haut)
            if art == 'kurz':
                b.loft([(x(.665), .092 * m, .100 * m, o, .35, ton(hose, 1.5)), (x(.69), .092 * m, .100 * m, o), (x(.80), .092 * m, .104 * m, o), (x(.92), .082 * m, .104 * m, {o: .4, 'Hips': .6})], hose)
            if p.get('socken'):
                b.loft([(x(.07, .012), .045, .050, u), (x(p.get('sockenhoehe', .17), .014), .053 * m + .002, .058 * m + .002, u)], p['socken'])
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
        b.loft([((0, -.030, 1.528), .058 * (1 + q * .3), .050 + .012 * q, {'Neck': .4, g: .6}, .4), ((0, -.036, 1.560), .074 * (1 + q * .3), .056 + .018 * q, g, .4), ((0, -.030, 1.592), .076 * ki, .066, g, .4)], ton(h, .90))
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
                   math.degrees(math.asin(min(.95, zu))), {'meckerer': -16, 'schlaeger': -22, 'aengstlich': -44}[art], 0, braue, neig, je('braue_z', 0) + (.004 if art == 'aengstlich' else 0), p.get('brauenhoehe', .012 if frau else .018), None, frau, .048)
        oh = p.get('ohren', 1.0)
        if c:
            charakter.gastohr(b, v, (v * .102, .012, 1.722), .068 * (1 + (oh - 1) * .5), h, .22 + (oh - 1) * .45, 1.0 if frau else 1.4)
        else:
            ohr(b, v, (v * .102, .016, 1.722), .068 * (1 + (oh - 1) * .5), h, g, .22 + (oh - 1) * .45)
    ar = ar0
    if p.get('balken'):
        ab_ = len(b.v)
        b.kasten((0, vorn - .014, 1.752 + ar * 1.35 + .012), (.160, .024, .022), braue, g, spitz=(.96, .8))
        braue_formen(b, ab_)
    # Mund: (Art, halbe Breite, Bogen, Öffnung, Schieflage)
    m = ges.get('mund') or art
    a_, w_, c_, o_, s_ = {'grinsen': ('zahn', .042, .013, .014, 0), 'laecheln': ('strich', .038, .009, .003, 0), 'schief': ('strich', .036, .002, .004, .010), 'offen': ('reden', .034, .002, .034, 0),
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
        b.kasten((0, vorn - .016, 1.657), (.080, .024, .022), bf, g, spitz=(.75, .8))
        for v in (1, -1):
            b.kasten((v * .047, vorn - .008, 1.630), (.022, .024, .062), bf, g, rot=rot('y', v * -8), spitz=(.9, 1))
    elif bart == 'schmal':
        for v in (1, -1):
            b.kasten((v * .023, vorn - .010, 1.654), (.046, .018, .010), bf, g, rot=rot('y', v * 10), spitz=(.9, .8))
    elif bart == 'schnauzer':
        for v in (1, -1):
            b.loft([((v * .004, vorn - .016, 1.657), .013, .017, g, .3), ((v * .034, vorn - .014, 1.650), .016, .016, g, .3), ((v * .060, vorn - .004, 1.634), .011, .012, g, .3), ((v * .070, vorn + .002, 1.622), .004, .005, g, .3)], bf, Z, Y)
    elif bart == 'kinn':
        b.kasten((0, vorn + .012, 1.578), (.056, .050, .046), bf, g, spitz=(1.15, .9))
        b.kasten((0, vorn - .004, 1.606), (.026, .016, .018), bf, g)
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
        p['kopf_extra'](b, vorn, ar)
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
    b.loft([((0, .012, 1.44), .064 * d, .064 * d, 'UpperChest'), ((0, .010, 1.51), .058 * d, .060 * d, 'Neck'), ((0, .006, 1.60 + ho), .055 * d, .058 * d, g)], h)
    if p.get('adamsapfel'):
        b.kasten((0, -.048, 1.548), (.020, .026, .026), ton(h, 1.05), 'Neck', rot=rot('x', -10), spitz=(.7, .7))
    b.scheitel = 1.56 + (1.892 - 1.56) * k + ho


def misch(a, b, t):
    p, q = (tuple(int(h.lstrip('#')[i:i + 2], 16) for i in (0, 2, 4)) for h in (a, b))
    return '#%02x%02x%02x' % tuple(round(x + (y - x) * t) for x, y in zip(p, q))


def gast_haare(b):
    p, g = b.p, 'Head'
    art, c = p['frisur'], p['haar']
    if art == 'glatze':
        return
    hell, dunkel = ton(c, 1.45), ton(c, .68)
    random.seed(p['nr'])
    def kappe(d=0.0, hoch=0.0, tief=1.64, col=c):
        b.loft([((0, .056, tief), .092 + d, .056 + d, g, .3), ((0, .040, 1.700), .112 + d, .082 + d, g, .3), ((0, .030, 1.762), .117 + d, .096 + d, g, .3), ((0, .020, 1.832), .115 + d, .110 + d, g, .3), ((0, .014, 1.878 + hoch * .6), .098 + d, .100 + d, g, .3),
                ((0, .014, 1.898 + hoch), .062 + d, .066 + d, g, .3)], col)
    def pony(z, tiefe=.05, breite=.19, teile=5, schraeg=0):
        for i in range(teile):
            t = (i + .5) / teile - .5
            b.kasten((t * breite, -.098 + abs(t) * .036, z + tiefe / 2 + abs(t) * schraeg), (breite / teile * 1.08, .030, tiefe * (1 + .22 * (i % 2))), hell if i % 2 else c, g, rot=rot('x', 8, 'z', -t * 34, 'y', t * 14), spitz=(1.0, .9))
    def seiten(z, breite=.028, tiefe=.085, unten=1.0, gew=None):
        for v in (1, -1):
            b.loft([((v * .112 * unten, .018, z), breite * .7, tiefe * .72, gew or g), ((v * .121, .012, (z + 1.76) / 2 + .02), breite, tiefe, g), ((v * .110, .012, 1.80), breite * .9, tiefe, g), ((v * .088, .012, 1.862), breite * .8, tiefe * .7, g)], c)
    def straehne(q, r, l, d, col, breit=1.6):
        q = Vector(q)
        r = Vector(r).normalized()
        R = r.to_track_quat('Z', 'Y').to_matrix()
        b.loft([(q, d * breit, d, g), (q + r * l * .6, d * breit * .95, d * .9, g), (q + r * l, d * breit * .4, d * .4, g)], col, R @ X, R @ Y)
    if art == 'zopf_hoch':
        kappe()
        pony(1.835, .030, .17, 5, .02)
        b.loft([((0, .090, 1.862), .030, .030, g), ((0, .112, 1.880), .034, .034, g)], '#c9465a')
        b.loft([((0, .105, 1.880), .026, .026, g), ((0, .160, 1.880), .046, .040, g), ((0, .188, 1.800), .052, .040, g), ((0, .180, 1.690), .044, .034, g), ((0, .168, 1.600), .030, .022, g), ((0, .172, 1.540), .010, .008, g)], c, X, Vector((0, .75, .66)).normalized())
    elif art == 'bob':
        kappe(.004)
        seiten(1.605, .026, .098)
        b.loft([((0, .078, 1.590), .114, .046, g), ((0, .078, 1.70), .124, .056, g), ((0, .050, 1.82), .118, .080, g)], c)
        pony(1.800, .062, .20, 6)
    elif art == 'seitenscheitel':
        kappe(.002, .004)
        for i in range(5):
            straehne((.050 - i * .004, -.052 + i * .030, 1.897), (-1, -.10 + i * .06, .06), .135, .017, hell if i % 2 else c)
        straehne((.052, -.072, 1.885), (-.95, -.16, -.10), .120, .020, c)
        straehne((.058, -.050, 1.888), (1, -.2, -.55), .065, .016, c)
        for v in (1, -1):
            b.kasten((v * .110, -.032, 1.735), (.016, .040, .075), dunkel, g)
    elif art == 'locken':
        kappe(-.004)
        n = 0
        for z, rr, k in ((1.700, .118, 6), (1.765, .124, 7), (1.830, .116, 7), (1.885, .078, 5), (1.910, .02, 1)):
            for i in range(k):
                w = math.tau * (i + .5 * (n % 2)) / k
                x_, y_ = math.sin(w) * rr, .018 + math.cos(w) * rr
                if z < 1.80 and y_ < -.030:
                    continue
                b.kugel((x_, y_, z + random.uniform(-.008, .008)), random.uniform(.038, .046), (hell, c, dunkel)[(i + n) % 3], g, 5, 3, rot=rot('z', random.uniform(0, 60)))
            n += 1
    elif art == 'hochstehend':
        kappe(-.002, 0, 1.655)
        for i in range(5):
            for j in range(2):
                straehne(((i - 2) * .036, -.066 + j * .040, 1.862 + j * .014), ((i - 2) * .12, -.28 + j * .16, 1), .092 - abs(i - 2) * .010 - j * .018, .020, hell if (i + j) % 2 else c, 1.25)
    elif art == 'wellen':
        kappe(.006, .006)
        for v in (1, -1):
            b.loft([((v * .104, .010, 1.572), .022, .060, g), ((v * .132, .010, 1.612), .032, .082, g), ((v * .116, .012, 1.660), .028, .078, g), ((v * .138, .012, 1.712), .034, .088, g), ((v * .118, .010, 1.766), .032, .090, g), ((v * .126, .006, 1.812), .030, .092, g), ((v * .084, .006, 1.880), .040, .080, g)], c)
        b.loft([((0, .090, 1.575), .104, .036, g), ((0, .110, 1.625), .120, .048, g), ((0, .092, 1.680), .118, .046, g), ((0, .104, 1.740), .124, .056, g), ((0, .060, 1.830), .118, .080, g)], c)
        for v, l in ((1, .15), (-1, .10)):
            straehne((-.025, -.076, 1.892), (v, -.14, -.42 if v > 0 else -.75), l, .022, hell)
    elif art == 'mittelscheitel':
        kappe(.002)
        for v in (1, -1):
            b.loft([((v * .124, -.034, 1.672), .014, .036, g), ((v * .130, -.022, 1.740), .022, .064, g), ((v * .112, -.026, 1.815), .026, .076, g), ((v * .064, -.030, 1.888), .042, .066, g), ((v * .020, -.026, 1.908), .020, .056, g)], c)
            straehne((v * .012, -.080, 1.892), (v, -.24, -.62), .118, .017, hell)
        b.loft([((0, .090, 1.640), .100, .034, g), ((0, .088, 1.74), .120, .050, g)], c)
    elif art == 'lang':
        kappe(.003)
        b.loft([((0, .128, 1.270), .070, .018, {'UpperChest': 1}), ((0, .132, 1.36), .108, .028, {'UpperChest': 1}), ((0, .122, 1.47), .124, .036, {'UpperChest': .6, g: .4}), ((0, .100, 1.58), .126, .046, {g: 1}), ((0, .080, 1.72), .126, .060, g), ((0, .050, 1.84), .116, .080, g)], c)
        for v in (1, -1):
            b.loft([((v * .096, -.108, 1.330), .018, .012, 'UpperChest'), ((v * .106, -.108, 1.400), .032, .018, 'UpperChest'), ((v * .118, -.060, 1.500), .028, .040, {'UpperChest': .5, g: .5}), ((v * .124, -.022, 1.62), .024, .066, g), ((v * .122, -.012, 1.76), .024, .078, g), ((v * .074, -.030, 1.876), .044, .066, g), ((v * .020, -.026, 1.906), .022, .056, g)], hell)
    elif art == 'geflochten':
        kappe(-.001)
        b.zopf([(0, y, 1.735 - i * .058) for i, y in enumerate((.146, .158, .172, .180, .176, .166, .160, .156))], c, hell, '#c9a45a', .38)
    elif art == 'kranz':
        b.loft([((0, .062, 1.645), .096, .058, g, .3), ((0, .046, 1.700), .117, .080, g, .3), ((0, .042, 1.765), .121, .086, g, .3), ((0, .044, 1.800), .113, .080, g, .3)], c)
        for v in (1, -1):
            b.kasten((v * .114, .000, 1.768), (.022, .050, .058), hell, g, spitz=(.8, .8))
        for i in range(3):
            straehne((-.070, -.030 + i * .030, 1.862), (1, -.05, .28), .105, .004, dunkel, 2.0)
    elif art == 'alt':
        # Weißer Kranz, tiefe Geheimratsecken, vorn ein Rest, am Hinterkopf ein Loch
        b.loft([((0, .062, 1.640), .098, .060, g, .3), ((0, .046, 1.700), .119, .082, g, .3), ((0, .040, 1.765), .124, .090, g, .3), ((0, .040, 1.825), .116, .084, g, .3), ((0, .046, 1.850), .103, .070, g, .3)], c)
        b.loft([((0, -.070, 1.872), .030, .026, g, .3), ((0, -.050, 1.897), .036, .040, g, .3), ((0, -.030, 1.904), .026, .034, g, .3)], c)
        b.kugel((0, .110, 1.822), .056, ton(b.p['haut'], 1.04), g, 9, 5, skal=(1.05, .52, .92))
        for i in range(4):
            straehne(((i - 1.5) * .016, -.060, 1.896), ((i - 1.5) * .35 + .3, .8, .06), .075, .010, hell if i % 2 else c)
        for v in (1, -1):
            b.kasten((v * .118, -.026, 1.760), (.022, .052, .070), hell, g, spitz=(.8, .8))
            for i in range(3):
                straehne((v * .112, .010 + i * .040, 1.790), (v * .8, .35, -.5 + i * .2), .052, .014, dunkel if i == 1 else hell)
    elif art == 'zoepfe':
        kappe(.002, .002)
        b.kasten((0, -.074, 1.884), (.046, .044, .040), dunkel, g, rot=rot('x', 34), spitz=(.6, 1))
        for v in (1, -1):
            straehne((v * .008, -.082, 1.890), (v, .02, -.50), .125, .022, hell)
            straehne((v * .010, -.050, 1.904), (v, .15, -.42), .125, .024, c)
            b.kasten((v * .114, .002, 1.690), (.040, .062, .060), c, g, spitz=(1.0, .9))
            b.zopf([(v * x_, y, z) for x_, y, z in ((.128, -.010, 1.650), (.138, -.028, 1.598), (.140, -.060, 1.546), (.130, -.094, 1.494), (.118, -.126, 1.442), (.110, -.146, 1.390), (.104, -.160, 1.338), (.100, -.168, 1.286))], c, hell, ('#2f5f9a', '#e0b030')[v > 0], .22)
    elif art == 'gel':
        kappe(.001, .002)
        for i in range(7):
            straehne(((i - 3) * .030, -.086 + abs(i - 3) * .006, 1.862 - abs(i - 3) * .005), ((i - 3) * .06, .8, .46 - abs(i - 3) * .05), .125, .015, (hell, c, ton(c, 2.6))[i % 3], 1.2)
        for i in range(4):
            straehne(((i - 1.5) * .046, .040, 1.900), ((i - 1.5) * .12, 1, -.10), .105, .017, hell if i % 2 else c, 1.3)
        for v in (1, -1):
            b.kasten((v * .112, -.036, 1.730), (.016, .040, .080), c, g, spitz=(1, 1))
    elif art == 'vokuhila':
        kappe(.003, .002)
        for i in range(5):
            for j in range(2):
                straehne(((i - 2) * .034, -.076 + j * .046, 1.866 + j * .018), ((i - 2) * .22, -.10 + j * .5, 1), .058 - abs(i - 2) * .006, .020, hell if (i + j) % 2 else c, 1.3)
        W = {'UpperChest': 1.0}
        b.loft([((0, .134, 1.375), .080, .012, W), ((0, .138, 1.42), .112, .028, {'UpperChest': .8, g: .2}), ((0, .128, 1.50), .128, .040, {'UpperChest': .4, g: .6}), ((0, .104, 1.60), .124, .050, g), ((0, .078, 1.72), .124, .062, g), ((0, .050, 1.83), .116, .080, g)], c)
        for i in range(6):
            b.zacke(((i - 2.5) * .036, .146, 1.415), ((i - 2.5) * .10, .30 if i % 2 else .12, -1), .022, .075, hell if i % 2 else c, W, 4)
        for v in (1, -1):
            b.kasten((v * .114, -.030, 1.722), (.018, .040, .100), c, g, spitz=(1, 1))
    elif art == 'flach':
        kappe(.002, -.012)
    elif art == 'wellig':
        kappe(.002, .002)
        for i in range(4):
            for j in range(4):
                x_ = (i - 1.5) * .046 + (.012 if j % 2 else -.012)
                b.kugel((x_, -.066 + j * .046, 1.884 + (.014 if 0 < j < 3 else 0) - abs(i - 1.5) * .010), .034, hell if (i + j) % 2 else c, g, 5, 3, skal=(1.15, 1, .72))
        for v in (1, -1):
            b.kasten((v * .110, -.030, 1.735), (.016, .036, .062), dunkel, g)
    elif art == 'igel':
        kappe(-.004, -.012, 1.665)
        for z, rr, k in ((1.800, .104, 10), (1.850, .084, 9), (1.878, .046, 6), (1.884, .0, 1)):
            for i in range(k):
                w = math.tau * (i + (.5 if z == 1.850 else 0)) / k
                x_, y_ = math.sin(w) * rr, .014 + math.cos(w) * rr
                if z < 1.82 and y_ < -.05:
                    continue
                b.zacke((x_, y_, z), (x_ * 6, (y_ - .014) * 6, 1), .024, .048, hell if i % 2 else c, g, 4)
    elif art == 'zurueck':
        kappe(.003, .004)
        for i in range(1, 5):
            straehne(((i - 2.5) * .034, -.084 + abs(i - 2.5) * .008, 1.868 - abs(i - 2.5) * .006), ((i - 2.5) * .10, 1, .17), .165, .016, hell if i % 2 else c, 1.3)
        b.loft([((0, .112, 1.640), .070, .020, g), ((0, .114, 1.700), .095, .032, g)], dunkel)
    elif art == 'geschoren':
        kappe(-.006, -.012, 1.66, dunkel)
    elif art == 'halb_lang':
        kappe(-.003, 0, 1.66, dunkel)
        b.loft([((.108, -.028, 1.470), .012, .024, {'UpperChest': .5, g: .5}), ((.128, -.014, 1.550), .022, .052, g), ((.134, -.006, 1.660), .028, .078, g), ((.128, -.006, 1.770), .030, .086, g), ((.088, -.004, 1.880), .046, .088, g), ((.010, -.002, 1.914), .044, .084, g), ((-.034, 0, 1.900), .020, .078, g)], c)
        for i in range(3):
            straehne((-.020 + i * .010, -.084, 1.900 - i * .004), (1, -.10 - i * .05, -.55 - i * .22), .130, .017, hell if i % 2 else c)
        b.kasten((-.116, .020, 1.752), (.006, .090, .008), hell, g)
        b.kasten((-.114, .020, 1.776), (.006, .090, .008), hell, g)
    elif art == 'pony_lang':
        kappe(.003)
        seiten(1.500, .024, .080, .96)
        b.loft([((0, .090, 1.490), .100, .030, {'UpperChest': .3, g: .7}), ((0, .100, 1.60), .120, .044, g), ((0, .080, 1.72), .124, .058, g), ((0, .050, 1.84), .116, .080, g)], c)
        pony(1.795, .066, .205, 7)
    elif art == 'zopf_tief':
        kappe(.002)
        for v in (1, -1):
            straehne((v * .010, -.078, 1.892), (v, .10, -.62), .130, .020, hell)
        b.loft([((0, .118, 1.655), .030, .024, g), ((0, .140, 1.650), .028, .024, g)], '#3a4560')
        b.loft([((0, .148, 1.665), .024, .022, g), ((0, .166, 1.600), .040, .032, g), ((0, .166, 1.500), .042, .030, {g: .5, 'UpperChest': .5}), ((0, .166, 1.400), .032, .022, 'UpperChest'), ((0, .166, 1.330), .010, .008, 'UpperChest')], c)
    elif art == 'pony_kurz':
        kappe(.005, .004)
        pony(1.782, .078, .205, 6)
        for v in (1, -1):
            b.kasten((v * .117, -.030, 1.752), (.022, .058, .092), c, g, spitz=(.9, 1))
        for i in range(4):
            straehne(((i - 1.5) * .040, .030, 1.900), ((i - 1.5) * .3, -1, .10), .110, .015, hell if i % 2 else c)
    elif art == 'zottel':
        # Fettiges, dünnes Haar klebt am Kopf, oben licht, einzelne Büschel stehen ab
        b.loft([((0, .058, 1.650), .092, .054, g, .3), ((0, .046, 1.700), .111, .078, g, .3), ((0, .036, 1.768), .115, .090, g, .3), ((0, .030, 1.838), .110, .092, g, .3), ((0, .024, 1.884), .084, .080, g, .3), ((0, .018, 1.900), .050, .056, g, .3)], dunkel)
        ab = len(b.v)
        for i in range(17):
            w = math.radians(56 + i * 248 / 16)
            x_, y_ = math.sin(w), -math.cos(w)
            q, l = Vector((x_ * .113, .024 + y_ * .100, 1.806 - .034 * (i % 3))), random.uniform(.11, .27)
            keil(b, q, (x_ * random.uniform(.0, .30) + random.uniform(-.22, .22), y_ * random.uniform(.0, .25), -1), l, random.uniform(.018, .034), .010, (c, hell, dunkel)[i % 3], g, (0, 0, 0))
        # Die Spitzen liegen am Hals und stehen beim Nicken nicht nach oben
        for i in range(ab, len(b.v)):
            if b.v[i].z < 1.70:
                b.gew[i] = {'Head': .25, 'Neck': .45, 'Chest': .30} if b.v[i].z < 1.62 else {'Head': .60, 'Neck': .40}
        for i in range(13):
            w = -2.6 + i * .43
            keil(b, (math.sin(w) * .080, .024 - math.cos(w) * .078, 1.872), (math.sin(w) * .8 + random.uniform(-.4, .4), -math.cos(w) * .8, random.uniform(.1, 1.1)), random.uniform(.045, .092), .021, .010, (hell, c)[i % 2], g, (0, 0, -.3))
        for x_, r_, l_ in ((-.040, -.45, .075), (-.012, -.15, .100), (.020, .30, .070), (.046, .50, .085)):
            keil(b, (x_, -.080, 1.884), (r_, -.34, -.95), l_, .015, .007, c, g, (0, 0, 0))
    elif art == 'duenn':
        b.loft([((0, .060, 1.650), .096, .056, g, .3), ((0, .044, 1.710), .115, .080, g, .3), ((0, .040, 1.780), .117, .088, g, .3), ((0, .046, 1.840), .108, .078, g, .3), ((0, .052, 1.878), .080, .058, g, .3)], c)
        for i in range(6):
            straehne((.082 - i * .003, -.060 + i * .026, 1.858), (-1, -.10, .24), .150, .006, hell if i % 2 else c, 1.5)


def gast_kopfsachen(b, vorn, ar):
    p, g = b.p, 'Head'
    if p.get('brille') == 'schmal':
        c = '#1c1c24'
        for v in (1, -1):
            for dz in (.018, -.018):
                b.kasten((v * .048, vorn - .026, 1.746 + dz), (.076, .009, .008), c, g, rot=rot('y', v * -5))
            for dx in (-.036, .036):
                b.kasten((v * .048 + dx, vorn - .026, 1.746), (.008, .009, .040), c, g)
            b.kasten((v * .106, -.060, 1.752), (.007, .140, .008), c, g, rot=rot('z', v * -9))
        b.kasten((0, vorn - .028, 1.752), (.026, .009, .008), c, g)
    elif p.get('brille') == 'rund':
        c = '#1c1c24'
        for v in (1, -1):
            b.ring((v * .049, vorn - .030, 1.750), rot('x', 90), .036, .0055, c, g, 10)
            b.kasten((v * .107, -.066, 1.754), (.007, .146, .008), c, g, rot=rot('z', v * -9))
        b.kasten((0, vorn - .032, 1.756), (.028, .009, .008), c, g)
    if p.get('ohrringe'):
        for v in (1, -1):
            b.ring((v * .126, .008, 1.655), rot('y', 90, 'z', v * 20), .030, .0055, p['ohrringe'], g, 10)
    if p.get('stirnband'):
        b.loft([((0, .006, 1.800), .121, .124, g, .3), ((0, .008, 1.836), .117, .122, g, .3)], p['stirnband'])
        b.loft([((0, .006, 1.812), .1225, .1255, g, .3), ((0, .007, 1.823), .1215, .125, g, .3)], ton(p['stirnband'], 2.2))
    if p.get('pflaster'):
        b.kasten((0, vorn - .030, 1.722), (.074, .012, .026), p['pflaster'], g, rot=rot('y', 8, 'x', -18), spitz=(1, .7))
        b.kasten((0, vorn - .037, 1.722), (.024, .010, .022), ton(p['pflaster'], .72), g, rot=rot('y', 8, 'x', -18))
    if p.get('basecap'):
        d = '#6b2a3e'
        b.loft([((0, .016, 1.800), .124, .122, g, .3), ((0, .014, 1.862), .118, .116, g, .3), ((0, .010, 1.912), .088, .088, g, .3), ((0, .008, 1.930), .044, .046, g, .3)], d)
        b.loft([((0, -.050, 1.806), .096, .064, g, .4), ((0, -.046, 1.864), .088, .062, g, .4), ((0, -.032, 1.908), .062, .052, g, .4)], '#a8a29c')
        b.loft([((0, -.110, 1.806), .100, .012, g, 0), ((0, -.170, 1.800), .092, .010, g, 0), ((0, -.212, 1.788), .060, .008, g, 0)], '#26263a', X, Z)
        b.kugel((0, .008, 1.932), .010, '#a8a29c', g, 5, 3)
        b.loft([((0, .016, 1.798), .1255, .1235, g, .3), ((0, .016, 1.812), .1255, .1235, g, .3)], ton(d, .6))


def gast_extras(b):
    p = b.p
    if p.get('kette'):
        for i in range(-3, 4):
            w = i * 22
            q = b.auf(1.468 - .034 * math.cos(math.radians(w)) ** 2, w, .010)
            b.kugel(q, .0130, p['kette'], 'UpperChest', 5, 3)
    if p.get('halstuch'):
        c = p['halstuch']
        b.loft([((0, .000, 1.476), .108, .100, 'UpperChest'), ((0, .002, 1.510), .104, .098, 'UpperChest'), ((0, .008, 1.548), .078, .076, 'UpperChest')], c, oben=True)
        b.loft([((0, .000, 1.494), .110, .1025, 'UpperChest'), ((0, .000, 1.504), .108, .101, 'UpperChest')], ton(c, 1.6))
        b.kasten((.036, -.112, 1.478), (.046, .034, .040), ton(c, .7), 'UpperChest', rot=rot('y', 20))
        b.band([(1.462, 16, .012), (1.41, 20, .014), (1.355, 25, .016)], .050, .006, farbe(c))
        b.band([(1.460, 12, .010), (1.40, 8, .012), (1.345, 6, .014)], .042, .006, ton(c, 1.35))
    if p.get('tasche'):
        c = p['tasche']
        # Riemen von der linken Schulter zur rechten Hüfte, vorn und hinten
        b.band([(1.488, 100, .014), (1.468, 60, .012), (1.40, 34, .012), (1.30, 8, .012), (1.19, -22, .012), (1.08, -52, .014), (.97, -80, .020)], .030, .005, ton(c, .7))
        b.band([(1.488, 100, .014), (1.468, 122, .012), (1.40, 146, .010), (1.30, 172, .010), (1.19, 202, .010), (1.08, 232, .012), (.97, 262, .020)], .030, .005, ton(c, .7))
        q = b.auf(.90, -84, .050)
        b.kasten(q, (.080, .190, .165), c, 'Hips', rot=rot('z', 4), spitz=(.8, .92))
        b.kasten(q + Vector((-.014, 0, .040)), (.070, .198, .095), ton(c, .72), 'Hips', rot=rot('z', 4), spitz=(1.0, .96))
        b.kasten(q + Vector((-.050, 0, .002)), (.012, .030, .030), '#c9a45a', 'Hips')


def verdichte(pfad):
    """Farben und Knochengewichte mit 8 statt 16 und 32 Bit ablegen, mehr nutzt Godot nicht."""
    roh = open(pfad, 'rb').read()
    n = struct.unpack('<I', roh[12:16])[0]
    j, daten = json.loads(roh[20:20 + n]), roh[28 + n:]
    acc, sichten = j['accessors'], j['bufferViews']
    teile = [daten[s.get('byteOffset', 0):s.get('byteOffset', 0) + s['byteLength']] for s in sichten]
    for prim in (q for m in j['meshes'] for q in m['primitives']):
        for name in ('COLOR_0', 'WEIGHTS_0'):
            a = acc[prim['attributes'][name]]
            art, teiler = ('H', 65535) if a['componentType'] == 5123 else ('f', 1)
            werte = struct.unpack('<%d%s' % (a['count'] * 4, art), teile[a['bufferView']])
            aus = bytearray()
            for i in range(0, len(werte), 4):
                q = [round(w / teiler * 255) for w in werte[i:i + 4]]
                if name == 'WEIGHTS_0':
                    q[q.index(max(q))] += 255 - sum(q)
                aus += bytes(q)
            teile[a['bufferView']] = bytes(aus)
            a.update(componentType=5121, normalized=True)
            a.pop('min', None), a.pop('max', None)
    neu = b''
    for s, t in zip(sichten, teile):
        s.update(byteOffset=len(neu), byteLength=len(t))
        neu += t + b'\0' * (-len(t) % 4)
    j['buffers'][0]['byteLength'] = len(neu)
    kopf_ = json.dumps(j, separators=(',', ':')).encode()
    kopf_ += b' ' * (-len(kopf_) % 4)
    with open(pfad, 'wb') as f:
        f.write(struct.pack('<4sIII4s', b'glTF', 2, 28 + len(kopf_) + len(neu), len(kopf_), b'JSON') + kopf_ + struct.pack('<I4s', len(neu), b'BIN\0') + neu)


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
        p['extra'](b)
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
    verdichte(os.path.join(ZIEL, name + '.glb'))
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
    b.band([(z, w, ab + .003) for z, w, ab in weg], .022, .006, farbe('#8f3a34'))


def spitzer_kopf(b, vorn, ar):
    g, h = 'Head', b.p['haut']
    falte = ton(h, .74)
    for i, br in enumerate((.074, .088, .070)):
        b.kasten((0, vorn - .001 + i * .0015, 1.812 + i * .013), (br, .006, .0035), falte, g)
    for v in (1, -1):
        # Tränensäcke, Krähenfüße, Falten zum Mund
        b.loft([((v * .048, vorn + .006, 1.716), ar * .55, .006, g, .4), ((v * .048, vorn + .001, 1.722), ar * 1.05, .012, g, .4), ((v * .048, vorn + .004, 1.734), ar * 1.05, .010, g, .4)], ton(h, .86))
        for i in range(3):
            b.kasten((v * .086, vorn + .007, 1.752 + (i - 1) * .010), (.016, .010, .003), falte, g, rot=rot('y', v * (1 - i) * 18, 'z', v * 28))
        b.kasten((v * .040, vorn - .001, 1.660), (.006, .008, .044), falte, g, rot=rot('y', -v * 24))
        # Buschige Brauen
        for i in range(4):
            b.zacke((v * (.026 + i * .015), vorn - .018, 1.794 + .002 * (i % 2)), (v * (.5 + i * .25), -.7, .55 - i * .2), .010, .024, (b.p['haar'], '#c4c0b8')[i % 2], g, 4)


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
    b.platte(1.165, 0, (.105, .080, .008), ton(blau, .72), 0, .018)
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
            b.kasten((v * .124 + q * .024, -.034, 1.664), (.044, .016, .034), ('#e0b030', '#2f5f9a')[v > 0], g, rot=rot('y', q * 70), spitz=(1.5, 1))
        b.kasten((v * .124, -.040, 1.664), (.018, .020, .020), ('#2f5f9a', '#e0b030')[v > 0], g)
    b.kasten((0, vorn - .029, 1.694), (.005, .004, .005), '#b8764e', g)


TARN = ('#58683a', '#58683a', '#3c4a2c', '#3c4a2c', '#6a4a2e', '#6a4a2e', '#1c1c18', '#8a8a5c')


def maurice_kopf(b, vorn, ar):
    """Schlapphut mit Fleckentarn: Krempe ringsum, etwas wellig und nach hinten gekippt."""
    g, n = 'Head', 18
    random.seed(11)
    def reihe(rx, ry, z, welle=0):
        return [Vector((math.sin(w) * rx, .012 - math.cos(w) * ry, z + .010 + math.cos(w) * .034 + welle * (.010 * math.sin(3 * w + 1) - .012 * abs(math.sin(w)) + .004 * math.sin(7 * w)))) for w in (math.tau * i / n for i in range(n))]
    ab = len(b.f)
    reihen = [reihe(.112, .112, 1.806), reihe(.162, .165, 1.794, .5), reihe(.208, .214, 1.776, 1), reihe(.208, .214, 1.783, 1), reihe(.165, .168, 1.803, .5), reihe(.127, .128, 1.818), reihe(.126, .127, 1.846), reihe(.122, .122, 1.878), reihe(.110, .110, 1.908), reihe(.070, .070, 1.922), reihe(.022, .022, 1.914)]
    b.netz(reihen, [g] * len(reihen), lambda i, j: farbe('#58683a'))
    b.splitter(ab, [farbe(c) for c in TARN])
    # Band mit Schlaufen und Lüftungslöcher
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
    for i, br in enumerate((.070, .092, .080, .056)):
        strich(b, [(-br / 2, vorn + .001, 1.806 + i * .013), (random.uniform(-.01, .01), vorn - .003, 1.803 + i * .013 + .003 * (i % 2)), (br / 2, vorn + .001, 1.807 + i * .013)], .0055, (0, -1, 0), falte, g)
    for v in (1, -1):
        # Lider rot und dick, darunter dunkle Ringe in zwei Stufen
        b.loft([((v * .049, vorn - .006, 1.771), .029, .015, g, .4), ((v * .049, vorn + .002, 1.784), .025, .011, g, .4)], '#a8605a', n=7)
        b.loft([((v * .049, vorn - .005, 1.723), .025, .010, g, .4), ((v * .049, vorn - .004, 1.733), .027, .011, g, .4)], '#a04a46', n=7)
        b.loft([((v * .052, vorn + .005, 1.697), .020, .007, g, .4), ((v * .050, vorn - .001, 1.710), .033, .012, g, .4), ((v * .049, vorn + .001, 1.725), .034, .011, g, .4)], '#4a3846', n=7)
        strich(b, [(v * .022, vorn - .010, 1.712), (v * .046, vorn - .008, 1.698), (v * .076, vorn + .012, 1.706)], .007, (0, -1, -.2), '#6e5460', g)
        # Krähenfüße
        for i in range(3):
            b.kasten((v * .082, vorn + .009, 1.752 + (i - 1) * .011), (.016, .008, .0035), falte, g, rot=rot('y', v * (1 - i) * 20, 'z', v * 30))
        # Schatten in der eingefallenen Wange, Falte von der Nase zum Mund
        strich(b, [(v * .084, -.062, 1.690), (v * .078, -.080, 1.668), (v * .062, -.100, 1.648)], .022, (v * .8, -1, 0), '#77625a', g)
        strich(b, [(v * .026, vorn - .010, 1.684), (v * .044, vorn - .006, 1.662), (v * .050, vorn - .002, 1.640)], .008, (v * .3, -1, 0), falte, g)
    # Dreck im Gesicht
    for x, z, r, c in ((.066, 1.700, .011, 0), (-.058, 1.822, .015, 1), (-.080, 1.690, .012, 2), (.030, 1.838, .010, 0)):
        y = vorn + .001 + max(0, abs(x) - .045) * .75
        b.plaettchen([(x + math.cos(math.tau * k / 6) * r, y - .003 + (abs(x + math.cos(math.tau * k / 6) * r) - abs(x)) * .75, z + math.sin(math.tau * k / 6) * r * .7) for k in range(6)], (x * 6, -1, 0), mischen(h, DRECK[c], .55), g)
    # Bart: Büschel in verschiedenen Längen, dazwischen graue
    col = b.p['bartfarbe_']
    farben = (col, ton(col, 1.7), ton(col, .7), '#6a635c')
    b.loft([((0, -.034, 1.556), .050, .056, g, .35), ((0, -.022, 1.606), .090, .092, g, .35), ((0, .000, 1.664), .094, .082, g, .35)], ton(col, .8), oben=False)
    for z, n, r, l in ((1.640, 7, .092, .036), (1.606, 7, .090, .052), (1.572, 6, .070, .062)):
        for i in range(n):
            w = math.radians((i - (n - 1) / 2) * 152 / (n - 1)) + random.uniform(-.06, .06)
            if z > 1.62 and abs(w) < .72:
                continue
            q = Vector((math.sin(w) * r, -.006 - math.cos(w) * r, z))
            keil(b, q, (math.sin(w) * .6 + random.uniform(-.22, .22), -math.cos(w) * .55, -1), l * random.uniform(.75, 1.2), .022, .015, farben[random.choice((0, 0, 1, 2, 0, 3))], g, (random.uniform(-.2, .2), .15, -.1))
    for v in (1, -1):
        for i in range(3):
            keil(b, (v * (.008 + i * .018), vorn - .014 + i * .003, 1.664 - i * .003), (v * (.35 + i * .22), -.25, -1), random.uniform(.020, .030), .017, .012, farben[(i + (v > 0)) % 4], g)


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
    # Taschentuch, Fett, Ketchup und Senf
    random.seed(8)
    for z, w, r, c in ((1.27, 8, .026, '#a8322e'), (1.235, 13, .012, '#a8322e'), (1.17, -20, .034, '#8a6a42'), (1.10, 18, .030, '#c99a2e'), (1.075, 26, .013, '#c99a2e'), (1.04, -10, .040, '#8a6a42'), (1.00, 34, .024, '#a8322e'), (1.02, -42, .026, '#6a4a30'), (1.31, -14, .014, '#6a4a30'), (1.14, -2, .012, '#a8322e')):
        spritzer(b, z, w, r, c, .0250)


def winge_kopf(b, vorn, ar):
    g = 'Head'
    # Rote Wangen
    for v in (1, -1):
        b.loft([((v * .064, vorn + .004, 1.672), .016, .008, g, .4), ((v * .066, vorn - .003, 1.690), .023, .014, g, .4), ((v * .066, vorn + .003, 1.710), .015, .008, g, .4)], '#c8503e')
    # Papierschiffchen, schräg aufgesetzt
    ab = len(b.v)
    papier = '#eae6da'
    b.loft([((0, .012, 1.846), .112, .126, g, .45), ((0, .012, 1.896), .088, .132, g, .45), ((0, .012, 1.950), .012, .124, g, .2)], papier)
    for v in (1, -1):
        b.loft([((v * .056, .012, 1.838), .064, .136, g, .5), ((v * .054, .012, 1.896), .052, .142, g, .5)], ton(papier, .90))
        b.kasten((v * .1150, .012, 1.862), (.009, .124, .010), '#a8322e', g)
        b.kasten((v * .1115, .012, 1.880), (.009, .124, .005), '#a8322e', g)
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
    b.band([(z, 0, w(z) + .008 if z > .95 else .020) for z in hs], .010, .005, farbe('#b8b4ac'))
    for v in (1, -1):
        b.platte(1.08, v * 42, (.012, .110, .010), farbe('#b8b4ac'), v * -24, w(1.08) + .002)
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
    # Breite Ringe an den Fingern, Uhr am linken Handgelenk
    d = .19 * b.sx + .515
    b.loft([((d - .012, 0, 1.45), .046, .050, 'LeftLowerArm'), ((d + .012, 0, 1.45), .044, .048, 'LeftLowerArm')], gold, Z, Y)
    b.kasten((d, 0, 1.500), (.034, .036, .012), '#1c1c24', 'LeftLowerArm')


def udo_kopf(b, vorn, ar):
    g, gold = 'Head', '#e0b040'
    for v in (1, -1):
        # Große Pilotenbrille
        b.loft([((v * .050, vorn - .020, 1.716), .020, .007, g, .4), ((v * .052, vorn - .024, 1.732), .038, .008, g, .4), ((v * .052, vorn - .026, 1.764), .042, .008, g, .4), ((v * .050, vorn - .024, 1.776), .036, .007, g, .4)], '#1a1220')
        b.kasten((v * .052, vorn - .028, 1.779), (.090, .012, .008), gold, g, rot=rot('y', v * 3))
        b.kasten((v * .096, vorn - .022, 1.752), (.007, .012, .044), gold, g, rot=rot('y', v * 6))
        b.kasten((v * .060, vorn - .0345, 1.756), (.012, .003, .034), '#6a4a8a', g, rot=rot('y', 28))
        b.kasten((v * .108, -.060, 1.768), (.007, .140, .008), gold, g, rot=rot('z', v * -9))
    b.kasten((0, vorn - .028, 1.768), (.026, .010, .007), gold, g)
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
            b.platte(z, v * w, (br, h, .022), ton(c, .78), 0, .026)
            b.platte(z + h * .36, v * w, (br * 1.06, h * .34, .010), ton(c, 1.35), 0, .040)
            b.punkt(z + h * .30, v * w, .006, farbe('#d8d0c0'), 5, .046)
        b.platte(1.02, v * 86, (.060, .080, .020), ton(c, .78), 0, .026)
        b.platte(1.05, v * 86, (.064, .028, .010), ton(c, 1.35), 0, .038)
        b.platte(1.02, v * 148, (.090, .100, .018), ton(c, .78), 0, .026)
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
    n = 9
    reihen = []
    for i in range(n):
        w = math.pi * i / (n - 1)
        a = Vector((math.cos(w), 0, math.sin(w)))
        m = Vector((0, .014, 1.768)) + Vector((a.x * .134, 0, a.z * .166))
        reihen.append([m + a * .007 + Y * .013, m - a * .007 + Y * .013, m - a * .007 - Y * .013, m + a * .007 - Y * .013])
    b.netz(reihen, [g] * n, lambda i, j: farbe(c))
    for v in (1, -1):
        b.loft([((v * .112, .012, 1.728), .040, .036, g), ((v * .136, .012, 1.728), .042, .038, g), ((v * .150, .012, 1.728), .030, .027, g)], c, Z, Y, n=8)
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
        b.zopf([b.auf(1.42 - i * .055, v * 24, .006) for i in range(8)], farbe(wolle), ton(wolle, 1.5), wolle, .9, .030)
    # Rollkragen
    b.loft([((0, .008, 1.480), .086, .080, 'UpperChest'), ((0, .012, 1.522), .082, .077, 'UpperChest'), ((0, .014, 1.548), .078, .074, 'UpperChest')], ton(wolle, .72))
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
    ecken = lambda c: [farbe(c), ton(c, .82), farbe(c), ton(c, 1.12), farbe(c), ton(c, .82)] * 2
    bogen = lambda z: .10 * ((z - 1.25) / .75) ** 2
    zs = ((.56, .150, .140), (.70, .205, .185), (.90, .245, .215), (1.12, .262, .225), (1.32, .255, .210), (1.46, .225, .185), (1.535, .160, .150))
    b.loft([((0, bogen(z) - .012, z), rx, ry, 'Hips' if z < .95 else rumpfgewicht(z), .2) for z, rx, ry in zs], farbe(gelb))
    b.loft([((0, bogen(.55) - .012, .545), .154, .144, 'Hips', .2), ((0, bogen(.57) - .012, .590), .172, .158, 'Hips', .2)], farbe(braun))
    g = 'Head'
    b.loft([((0, .060, 1.520), .150, .125, g, .2), ((0, .062, 1.620), .156, .128, g, .2), ((0, .062, 1.760), .152, .128, g, .2), ((0, .064, 1.870), .132, .140, g, .2), ((0, .076, 1.960), .092, .100, g, .2), ((0, .098, 2.040), .046, .050, g, .2)], farbe(gelb))
    b.loft([((0, .096, 2.030), .050, .054, g, .2), ((0, .120, 2.090), .034, .036, g, .2), ((0, .140, 2.120), .030, .030, g, .2)], farbe(braun))
    # Kanten der Schale und braune Druckstellen
    for w in (-120, -60, 0, 60, 120, 180):
        a = math.radians(w)
        reihe = []
        for z, rx, ry in zs[1:-1]:
            reihe.append(((math.sin(a) * rx * 1.0, bogen(z) - .012 - math.cos(a) * ry, z), .012, .012, 'Hips' if z < .95 else rumpfgewicht(z)))
        b.loft(reihe, ton(gelb, .70), n=4)
    random.seed(7)
    for i in range(9):
        z, a = random.uniform(.72, 1.40), random.uniform(-1.9, 1.9)
        q = (z - .56) / .9
        rx, ry = .248, .212
        b.kasten((math.sin(a) * rx, bogen(z) - .012 - math.cos(a) * ry, z), (random.uniform(.03, .07), .012, random.uniform(.03, .08)), farbe(braun), 'Hips' if z < .95 else rumpfgewicht(z), rot=rot('z', math.degrees(a), 'y', random.uniform(-40, 40)), spitz=(.6, .7))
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
    N('udo', 'm', 'dick', '#c47a4a', 'vokuhila', '#c9a45a', 'offen', 'kurz', '#f2efe8', fest='#5a2a8a', muster='fest', bauch=1.08, extra=udo_extra, kopf_extra=udo_kopf, guertel='#2a1a14', schnalle='#f0c24a', schuh='#e8e4da', doppelkinn=True,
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
    if '--menge' in sys.argv:
        import menge
        if '--hiebe' in sys.argv:
            menge.haltungen('hieb')
            sys.exit()
        menge.baue()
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
