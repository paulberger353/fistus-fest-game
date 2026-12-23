"""Erzeugt alle Figuren mit Skelett und Animationen. Aufruf: blender -b --python-exit-code 1 -P figuren.py -- ZIELORDNER"""
import sys, os, math, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy
from mathutils import Vector, Matrix
from bau import *

ZIEL = sys.argv[sys.argv.index('--') + 1]
BPS = 30
NUR_BEWEGUNG = '--bewegung' in sys.argv  # nur modelle/bewegung_4.glb neu schreiben


def rot(*teile):
    """rot('y', 30, 'z', -20): nacheinander um Achsen der Figur drehen (Grad)."""
    R = Matrix.Identity(3)
    for a, w in zip(teile[::2], teile[1::2]):
        R = Matrix.Rotation(math.radians(w), 3, a.upper()) @ R
    return R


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


def hand(b, v, x0, z, g, haut, art, gr=1.0):
    """Hand ab Handgelenk x0 nach außen (Richtung v)."""
    d = X * v
    if art == 'faust':
        b.loft([((x0, 0, z), .034 * gr, .040 * gr, g), ((x0 + v * .035 * gr, 0, z), .052 * gr, .060 * gr, g),
                ((x0 + v * .10 * gr, 0, z), .054 * gr, .064 * gr, g)], haut, Z, Y, .3)
        for i in range(4):
            y = (-.049 + i * .0325) * gr
            b.kasten((x0 + v * .122 * gr, y, z + .004 * gr), (.062 * gr, .030 * gr, .108 * gr - i * .004), haut, g, spitz=(.75, .95))
            b.kasten((x0 + v * .085 * gr, y, z - .052 * gr), (.075 * gr, .030 * gr, .036 * gr), haut, g)
        b.kasten((x0 + v * .080 * gr, -.078 * gr, z - .022 * gr), (.095 * gr, .040 * gr, .044 * gr), haut, g, rot=rot('z', v * 14), spitz=(.9, .8))
    else:
        b.loft([((x0, 0, z), .022 * gr, .036 * gr, g), ((x0 + v * .04 * gr, 0, z), .026 * gr, .052 * gr, g),
                ((x0 + v * .11 * gr, 0, z), .022 * gr, .056 * gr, g)], haut, Z, Y, .3)
        for i in range(4):
            w = (i - 1.5) * 11
            r = rot('y', v * 90, 'z', v * w)
            y = (-.042 + i * .028) * gr
            l = (.085, .095, .09, .07)[i] * gr
            m = Vector((x0 + v * .105 * gr, y, z)) + (r @ Z) * l / 2
            b.kasten(m, (.026 * gr, .025 * gr, l), haut, g, rot=r, spitz=(.8, .8))
        r = rot('y', v * 90, 'z', -v * 55)
        b.kasten(Vector((x0 + v * .05 * gr, -.05 * gr, z)) + (r @ Z) * .035 * gr, (.03 * gr, .03 * gr, .085 * gr), haut, g, rot=r, spitz=(.8, .8))


def kopf(b, p):
    g, h = 'Head', p['haut']
    schatten = p.get('kinnfarbe', h)
    b.loft([((0, -.012, 1.575), .062, .058, g, .3, schatten), ((0, -.012, 1.615), .092, .092, g, .3, schatten), ((0, 0, 1.68), .104, .108, g, .3),
            ((0, .004, 1.76), .110, .112, g, .3), ((0, .008, 1.83), .104, .108, g, .3), ((0, .012, 1.875), .080, .084, g, .3)], h)
    b.loft([((0, .01, 1.47), .058, .060, 'Neck'), ((0, .008, 1.60), .054, .058, g)], h)
    vorn = -.108
    # Nase
    b.loft([((0, vorn - .004, 1.765), .013, .012, g, 0), ((0, vorn - .030, 1.690), .024, .030, g, 0), ((0, vorn - .006, 1.672), .020, .012, g, 0)], p.get('nase', h))
    for v in (1, -1):
        # Augen, Lider, Ringe, Brauen
        ar = p.get('auge_r', .026)
        ay = vorn + .006
        b.kugel((v * .050, ay, 1.752), ar, p.get('auge', '#f4efe6'), g, 10, 6)
        blick = p.get('blick', {1: (0, 0), -1: (0, 0)})[v]
        b.kugel((v * .050 + blick[0], ay - ar * .83, 1.752 + blick[1]), ar * .40, '#141014', g, 8, 5, skal=(1, .55, 1))
        if p.get('ringe'):
            b.kasten((v * .050, ay - .006, 1.752 - ar * 1.02), (ar * 2.5, .024, ar * 1.0), p['ringe'], g, rot=rot('x', 14, 'y', v * 8), spitz=(1.05, .6))
            b.kasten((v * .050, ay - .002, 1.752 + ar * .98), (ar * 2.4, .026, ar * .7), p['ringe'], g, rot=rot('x', -14), spitz=(.8, .7))
        bw = p.get('braue_w', 8)
        b.kasten((v * .050, vorn - .014, 1.752 + ar * 1.75), (.064, .020, .018), p['haar'], g, rot=rot('y', -v * bw), spitz=(.9, .8))
        # Ohren
        b.kasten((v * .114, .012, 1.725), (.026, .046, .070), h, g, rot=rot('z', v * 18), spitz=(.9, .8))
    # Mund
    if p.get('mund', 'offen') == 'offen':
        b.kasten((0, vorn + .008, 1.632), (.092, .024, .036), '#3a0d12', g, spitz=(1.15, 1))
        luecke = p.get('luecke', ())
        for i in range(6):
            if i not in luecke:
                b.kasten(((i - 2.5) * .0148, vorn - .005, 1.644), (.0132, .010, .013), '#efe6c8', g)
        for i in range(5):
            if i + 10 not in luecke:
                b.kasten(((i - 2) * .0148, vorn - .004, 1.621), (.0130, .010, .010), '#e6dab6', g)
    else:
        b.kasten((0, vorn - .001, 1.632), (.070, .014, .010), '#5a2a26', g)
    if p.get('pulver'):
        b.kasten((.004, vorn - .012, 1.664), (.052, .010, .012), '#ffffff', g, spitz=(.6, .8))
    if p.get('stoppeln'):
        random.seed(3)
        for _ in range(120):
            x, z = random.uniform(-.088, .088), random.uniform(1.582, 1.672)
            if abs(x) < .056 and 1.610 < z < 1.655:
                continue
            y = vorn + .013 if z > 1.61 else vorn + .034
            y += max(0, abs(x) - .066) * 1.0
            b.kasten((x, y, z), (.0038, .010, .0042), '#5b4030', g)
    if p.get('joint'):
        d = Vector((.55, -.8, .10)).normalized()
        a = Vector((.034, vorn - .006, 1.634))
        r = d.to_track_quat('Z', 'Y').to_matrix()
        b.loft([(a, .0045, .0045, g), (a + d * .085, .0085, .0085, g)], '#efe9da', r @ X, r @ Y, n=6)
        b.loft([(a + d * .085, .0088, .0088, g), (a + d * .097, .006, .006, g)], '#ff7a1a', r @ X, r @ Y, n=6, mat='Leuchten')
    # Haare
    art = p.get('frisur', 'wild')
    if art != 'glatze':
        b.loft([((0, .030, 1.755), .117, .096, g, .3), ((0, .022, 1.83), .117, .108, g, .3), ((0, .018, 1.892), .092, .096, g, .3)], p['haar'])
        random.seed(p.get('saat', 1))
        if art == 'wild':
            for i in range(34):
                w = random.uniform(0, math.tau)
                hoch = random.uniform(0, 1)
                q = Vector((math.cos(w) * .094 * (1 - hoch * .5), .018 + math.sin(w) * .094 * (1 - hoch * .5), 1.835 + hoch * .055))
                r = Vector((math.cos(w) * (1.1 - hoch), math.sin(w) * (1.1 - hoch) - .15, .55 + hoch * .8))
                b.zacke(q, r, random.uniform(.030, .044), random.uniform(.055, .095), p['haar'], g)
        elif art == 'lang':
            b.loft([((0, .062, 1.50), .095, .040, g), ((0, .058, 1.70), .118, .070, g), ((0, .040, 1.84), .112, .090, g)], p['haar'])
        elif art == 'kurz':
            for i in range(12):
                b.zacke(((i % 4 - 1.5) * .045, -.055 + (i // 4) * .055, 1.875), (random.uniform(-.3, .3), -.4, 1), .036, .05, p['haar'], g)
    if p.get('bart'):
        b.loft([((0, -.030, 1.545), .060, .060, g, .3), ((0, -.024, 1.60), .098, .098, g, .3), ((0, -.012, 1.655), .109, .104, g, .3)], p['bart'])
        b.kasten((0, vorn - .010, 1.628), (.056, .010, .012), '#5a2a26', g)


def koerper(b, p):
    sx, mu, bauch = p.get('sx', 1), p.get('muskel', 1), p.get('bauch', 1)
    hemd, hose, haut = p['hemd'], p['hose'], p['haut']
    saum = p.get('saum', .90)
    b.loft([((0, 0, saum), .162, .118 * bauch, 'Hips'), ((0, 0, 1.05), .152 * (1 + (sx - 1) * .5), .112 * bauch, {'Hips': .5, 'Spine': .5}),
            ((0, 0, 1.18), .160 * sx, .112 * bauch, {'Spine': .5, 'Chest': .5}), ((0, -.004, 1.34), .188 * sx, .122 * mu, {'Chest': .5, 'UpperChest': .5}),
            ((0, 0, 1.45), .182 * sx, .106 * mu, 'UpperChest'), ((0, .006, 1.51), .090 * sx, .072, 'UpperChest')], hemd)
    b.loft([((0, 0, .83), .150, .108, 'Hips'), ((0, 0, min(.985, saum + .03)), .152, .108 * bauch, 'Hips')], hose)
    for s, v in (('Left', 1), ('Right', -1)):
        o, u, h = s + 'UpperArm', s + 'LowerArm', s + 'Hand'
        x = lambda d: v * (.19 * sx + d)
        ae = p.get('aermel', 'kurz')
        r = .052 * mu
        if ae == 'kein':
            b.loft([((x(-.055), 0, 1.450), r * 1.30, r * 1.35, s + 'Shoulder'), ((x(.03), 0, 1.45), r * 1.42, r * 1.42, o), ((x(.13), 0, 1.45), r * 1.22, r * 1.25, o),
                    ((x(.27), 0, 1.45), r * .90, r * .90, {o: .5, u: .5}), ((x(.35), 0, 1.45), r * 1.02, r * 1.0, u), ((x(.53), 0, 1.45), r * .66, r * .70, u)], haut, Z, Y)
        else:
            ende = {'kurz': .17, 'hoch': .27, 'lang': .50}[ae]
            b.loft([((x(ende - .05), 0, 1.45), r * .92, r * .92, o if ende < .3 else u), ((x(.27), 0, 1.45), r * .82, r * .82, {o: .5, u: .5}) if ende < .3 else ((x(.47), 0, 1.45), r * .8, r * .8, u),
                    ((x(.35 if ende < .3 else .49), 0, 1.45), r * .92 if ende < .3 else r * .75, r * .90 if ende < .3 else r * .75, u), ((x(.53), 0, 1.45), r * .66, r * .70, u)], haut, Z, Y)
            ringe = [((x(-.06), 0, 1.445), r * 1.25, r * 1.45, s + 'Shoulder'), ((x(.03), 0, 1.45), r * 1.32, r * 1.38, o), ((x(.15), 0, 1.45), r * 1.25, r * 1.30, o)]
            if ae == 'kurz':
                ringe[-1] = ((x(.17), 0, 1.45), r * 1.42, r * 1.45, o)
            elif ae == 'hoch':
                ringe += [((x(.235), 0, 1.45), r * 1.18, r * 1.22, o)]
                b.loft([((x(.225), 0, 1.45), r * 1.38, r * 1.40, o), ((x(.262), 0, 1.45), r * 1.42, r * 1.44, {o: .6, u: .4}), ((x(.300), 0, 1.45), r * 1.28, r * 1.30, {o: .4, u: .6})], hemd, Z, Y)
            else:
                ringe += [((x(.27), 0, 1.45), r * 1.12, r * 1.15, {o: .5, u: .5}), ((x(.50), 0, 1.45), r * .98, r * 1.0, u)]
            b.loft(ringe, hemd, Z, Y)
        if p.get('hand') != 'eigene':
            hand(b, v, x(.52), 1.45, h, haut, p.get('hand', 'offen'), p.get('hand_gr', 1.0))
        # Beine
        ob, un, fu = s + 'UpperLeg', s + 'LowerLeg', s + 'Foot'
        bx = v * .088
        m2 = 1 + (mu - 1) * .45
        kurz = p.get('kurze_hose')
        def bein(z):
            t = (.93 - z) / .84
            return bx + v * .024 * t
        if kurz:
            b.loft([((bein(.56), 0, .58), .064 * m2, .068 * m2, ob), ((bein(.50), 0, .50), .056 * m2, .060 * m2, {ob: .5, un: .5}), ((bein(.36), .012, .36), .056 * m2, .062 * m2, un), ((bein(.13), .01, .10), .038 * m2, .042 * m2, un)], haut)
            b.loft([((bein(.50), 0, .50), .092 * m2, .098 * m2, {ob: .7, un: .3}), ((bein(.70), 0, .70), .090 * m2, .100 * m2, ob), ((bein(.92), 0, .92), .080 * m2, .104, {ob: .5, 'Hips': .5})], hose)
            b.loft([((bein(.11), .01, .07), .044, .050, un), ((bein(.18), .01, .17), .046, .050, un)], '#f1eee6')
        else:
            b.loft([((bein(.09), .012, .06), .058 * m2, .064 * m2, un), ((bein(.30), .010, .30), .062 * m2, .070 * m2, un), ((bein(.50), 0, .50), .066 * m2, .074 * m2, {ob: .5, un: .5}),
                    ((bein(.70), 0, .70), .080 * m2, .092 * m2, ob), ((bein(.92), 0, .92), .080 * m2, .104, {ob: .5, 'Hips': .5})], hose)
        fx = v * .115
        b.loft([((fx, -.045, 0), .050, .130, fu, .3, '#eceae4'), ((fx, -.045, .022), .050, .130, fu, .3), ((fx, -.030, .060), .046, .108, fu, .3), ((fx, .012, .105), .042, .056, fu, .3)], p.get('schuh', '#2b2b33'))


def kleidung(b, p):
    if p.get('kragen'):
        for v in (1, -1):
            b.kasten((v * .050, -.082, 1.500), (.078, .020, .050), p['kragen'], 'UpperChest', rot=rot('y', v * 34, 'x', -14), spitz=(.9, .7))
        b.loft([((0, .012, 1.485), .080, .078, 'UpperChest'), ((0, .016, 1.535), .072, .070, 'UpperChest')], p['kragen'], oben=False, unten=False)
        b.kasten((0, -.110, 1.452), (.060, .012, .100), p['haut'], 'UpperChest', rot=rot('x', -10), spitz=(1.5, 1))
    if p.get('krawatte'):
        k = p['krawatte']
        b.loft([((.004, -.122, 1.418), .017, .013, 'UpperChest', 0), ((0, -.112, 1.458), .025, .016, 'UpperChest', 0)], k)
        b.loft([((.030, -.140, 1.02), .003, .004, {'Spine': 1}, 0), ((.026, -.140, 1.065), .044, .006, {'Spine': 1}, 0), ((.012, -.140, 1.25), .032, .006, {'Chest': 1}, 0),
                ((.004, -.132, 1.415), .015, .006, 'UpperChest', 0)], k)
    if p.get('guertel'):
        b.loft([((0, 0, .945), .166, .122 * p.get('bauch', 1), 'Hips'), ((0, 0, .985), .164, .121 * p.get('bauch', 1), 'Hips')], p['guertel'])
        b.kasten((0, -.124 * p.get('bauch', 1), .965), (.044, .012, .034), '#c9a13b', 'Hips')
    if p.get('knoepfe'):
        for i, z in enumerate((1.00, 1.10, 1.20, 1.30)):
            b.kasten((-.034 + i * .004, -.116 if z > 1.05 else -.121, z), (.013, .008, .013), '#8d8478', 'Spine' if z < 1.18 else 'Chest')
        b.kasten((-.095, -.118, 1.335), (.062, .010, .058), '#cfc7ba', 'UpperChest', rot=rot('z', 14), spitz=(1, .8))
    if p.get('schnuersenkel'):
        for s, v in (('Left', 1), ('Right', -1)):
            for i in range(4):
                b.kasten((v * .115, -.052 - i * .021, .083 - i * .010), (.056, .007, .007), '#d9d2c4', s + 'Foot', rot=rot('x', 24, 'y', (-1) ** i * 12))
            for q in (1, -1):
                b.kasten((v * .115 + q * .024, -.036, .094), (.040, .008, .006), '#d9d2c4', s + 'Foot', rot=rot('y', q * 28))
    if p.get('kapuze'):
        b.loft([((0, .050, 1.46), .100, .075, 'UpperChest'), ((0, .062, 1.54), .115, .075, 'UpperChest'), ((0, .055, 1.585), .090, .055, 'UpperChest')], p['kapuze'])


# ---------- Animationen ----------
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
    return a


def bibliothek(datei):
    """Schreibt die eigenen Clips auf das Skelett von Fistus, ohne Netz."""
    leeren()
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


def hawaii(c1, c2, c3):
    def f(m, n, c):
        return c
    return f


def figur(name, p, anims, fleck=None, statisch=None):
    leeren()
    b = Bau()
    koerper(b, p)
    kleidung(b, p)
    kopf(b, p)
    if p.get('muster'):
        random.seed(7)
        for _ in range(p['muster'][1]):
            # kleine Blüten bzw. Flecken auf Vorder- und Rückseite des Hemds
            z = random.uniform(.96, 1.40)
            v = random.choice((1, -1))
            x = random.uniform(-.115, .115)
            br = .112 * p.get('bauch', 1) + max(0, (z - 1.18)) * .06 + .0035
            kn = 'Spine' if z < 1.18 else 'Chest'
            for q in range(p['muster'][2]):
                w = q * math.tau / p['muster'][2]
                r = p['muster'][3]
                c = p['muster'][0][_ % len(p['muster'][0])]
                b.kasten((x + math.cos(w) * r, -v * br, z + math.sin(w) * r), (r * 1.5, .008, r * 1.5), c, kn, rot=rot('y', math.degrees(-w)), spitz=(.6, 1))
            if p['muster'][2] > 1:
                b.kasten((x, -v * (br + .002), z), (p['muster'][3] * 1.1, .009, p['muster'][3] * 1.1), '#ffe27a', kn)
    ob = b.objekt(name)
    sk = skelett(name + '_skelett', p.get('sx', 1))
    ob.parent = sk
    mod = ob.modifiers.new('Skelett', 'ARMATURE')
    mod.object = sk
    if statisch:
        pose(sk, animationen()[statisch][1][0][1])
        bpy.context.view_layer.update()
        dg = bpy.context.evaluated_depsgraph_get()
        me = bpy.data.meshes.new_from_object(ob.evaluated_get(dg))
        neu = bpy.data.objects.new(name, me)
        bpy.context.scene.collection.objects.link(neu)
        bpy.data.objects.remove(ob)
        bpy.data.objects.remove(sk)
        neu.name = name
        exportieren(os.path.join(ZIEL, name + '.glb'))
    else:
        animieren(sk, anims)
        exportieren(os.path.join(ZIEL, name + '.glb'), True)
    print('FIGUR', name, 'Flächen', len(b.f), 'Dreiecke', sum(len(f) - 2 for f in b.f))


HAUT = '#d9a07a'
FISTUS = dict(haut='#dba583', kinnfarbe='#c08f73', nase='#d8665a', hemd='#ddd6cb', hose='#2e2c36', haar='#4a2f20', schuh='#231f26', kragen='#e6e0d6', krawatte='#c2141c', aermel='hoch', hand='eigene', knoepfe=True, schnuersenkel=True, guertel='#3a2418',
              auge='#e88f92', auge_r=.038, ringe='#6b4166', blick={1: (-.006, -.004), -1: (.010, .003)}, braue_w=-10, luecke=(2, 12, 14), pulver=True, stoppeln=True, joint=True, frisur='wild', saat=5,
              muster=(('#a8835c', '#b7966f'), 26, 1, .010), saum=.86)
GAST = dict(haut=HAUT, hemd='#1f8c9a', hose='#8a7a4b', haar='#5a3a22', schuh='#e9e6df', aermel='kurz', kurze_hose=True, guertel='#4a2f1f', kragen='#1b7c8c', auge_r=.031, braue_w=-14, frisur='kurz',
            muster=(('#f2b21c', '#f27a1c', '#f2d04a'), 26, 5, .013), hand='offen', saum=.86)
CHEF = dict(haut='#c98a66', kinnfarbe='#b57a59', hemd='#2a2a33', hose='#23232b', haar='#3a2a22', schuh='#17171c', aermel='kein', sx=1.55, muskel=1.75, bauch=1.15, frisur='glatze', mund='zu', braue_w=22, auge_r=.018, hand='faust', hand_gr=1.45, guertel='#15151a')
MENGE = dict(haut='#c78f70', hemd='#ffffff', hose='#2d3350', haar='#2a1c1a', aermel='kurz', hand='faust', hand_gr=.95, frisur='kurz')
MENGE2 = dict(MENGE, frisur='lang', haar='#5a2230', kurze_hose=True, hose='#26304c')

if __name__ == '__main__':
    os.makedirs(ZIEL, exist_ok=True)
    bibliothek('bewegung_4.glb')
    if NUR_BEWEGUNG:
        sys.exit()
    figur('fistus', FISTUS, ('ruhe', 'schlag', 'titelpose'))
    figur('gast', GAST, ('ruhe', 'umfallen'))
    figur('chef', CHEF, ('drohen',))
    figur('menge1', MENGE, (), statisch='jubeln')
    figur('menge2', MENGE2, (), statisch='jubeln')
