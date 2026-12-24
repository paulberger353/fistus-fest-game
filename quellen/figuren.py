"""Erzeugt alle Figuren mit Skelett und Animationen. Aufruf: blender -b --python-exit-code 1 -P figuren.py -- ZIELORDNER"""
import sys, os, math, random, json, struct
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy
from mathutils import Vector, Matrix
from bau import *
import fein

ZIEL = sys.argv[sys.argv.index('--') + 1]
BPS = 30
NUR_BEWEGUNG = '--bewegung' in sys.argv  # nur modelle/bewegung_4.glb neu schreiben
NUR_GAESTE = next((a.split('=')[1:] for a in sys.argv if a.split('=')[0] == '--gaeste'), None)  # --gaeste oder --gaeste=3,11: nur modelle/gast_*.glb
NUR_NAMEN = next((a.split('=')[1:] for a in sys.argv if a.split('=')[0] == '--namen'), None)  # --namen oder --namen=winge,kai: nur die Figuren mit Namen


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
            for i in range(p.get('zacken', 34)):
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


def hawaii(c1, c2, c3):
    def f(m, n, c):
        return c
    return f


def figur(name, p, anims, fleck=None, statisch=None, bauen=None, fein_=None, klasse=None):
    leeren()
    b = (klasse or Gastbau)(p) if bauen else Bau()
    if bauen:
        bauen(b, p)
    else:
        koerper(b, p)
        kleidung(b, p)
        kopf(b, p)
    if p.get('muster') and not bauen:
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
    ob = fein.objekt(b, name, **(fein_ or {}))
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
        if anims:
            animieren(sk, anims)
        exportieren(os.path.join(ZIEL, name + '.glb'), bool(anims))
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

# ---------- Gäste gast_01 bis gast_24 (Pflichtenheft, Kapitel 21) ----------
# Oberteile haben Alpha 0: Das Spiel malt dort die Hemdfarbe mal Vertexfarbe mal 4.

def H(f=1.0):
    """Fläche in der Hemdfarbe, f macht sie heller oder dunkler (höchstens 4)."""
    return (f / 4, f / 4, f / 4, 0.0)


def ton(hexwert, f):
    r, g, b, a = farbe(hexwert)
    return (min(1, r * f), min(1, g * f), min(1, b * f), a)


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
        self.glied = {'dünn': .80, 'normal': 1.0, 'dick': 1.15}[p['bau']] * (.90 if self.frau else 1.0)
        self.voll = p.get('bauch', 1.0 if p['bau'] == 'dick' else 0.0)

    def mass(self, z):
        g = 'f' if self.frau else 'm'
        a, b = weich(z, RUMPF[g]), weich(z, BAUCH[g])
        d = .87 if self.p['bau'] == 'dünn' else 1.0
        return tuple((u + (v - u) * self.voll) * d for u, v in zip(a, b))

    def auf(self, z, w, ab=0.0):
        """Punkt auf dem Rumpf. w in Grad: 0 vorn, 90 links, 180 hinten. ab: Abstand nach außen."""
        b, vo, hi = self.mass(z)
        s, c = math.sin(math.radians(w)), math.cos(math.radians(w))
        e = lambda x: math.copysign(abs(x) ** .82, x)
        return Vector((e(s) * (b + ab), .004 - e(c) * ((vo if c > 0 else hi) + ab), z))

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
        reihen = [[self.auf(z, w, ab + (weit(z, w) if weit else 0)) for w in wi] for z in hs]
        self.netz(reihen, [rumpfgewicht(z) for z in hs], lambda i, j: col((hs[i] + hs[i + 1]) / 2, (j + 1) * 360 / ECKEN - 180, i, j), unten, oben)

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
                self._flaeche(idx, c, m)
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
    if p.get('schulterstreifen'):
        for v in (1, -1):
            b.band([(1.43, v * 62, .010), (1.24, v * 74, .010), (1.08, v * 78, .010), (saum + .01, v * 80, .010)], .028, .005, F(2.8))


def gast_arme(b):
    p, haut, g = b.p, b.p['haut'], b.glied
    ae = p['aermel']
    r = .052 * g
    k = p.get('aermelfarbe')
    f1 = farbe(k) if k else farbe(p['fest']) if 'fest' in p else H(p.get('aermelton', 1.0))
    f2 = ton(k, .7) if k else ton(p['fest'], .5) if 'fest' in p else H(p.get('buendchenton', .5))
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
            b.loft(ringe, f1, Z, Y)
            m = {'kurz': (.150, .176, 1.45 * w), 'halb': (.215, .240, 1.44 * w), 'hoch': (.232, .292, 1.36), 'lang': (.462, .508, 1.02), 'ueberlang': (.605, .665, 1.22 * w)}[ae]
            if p.get('gerollt'):
                m = (.125, .180, 1.56)
            gw = o if m[1] < .2 else halb if m[1] < .4 else u if m[1] < .6 else h
            b.loft([(x(m[0]), r * m[2], r * m[2] * 1.03, gw), (x((m[0] + m[1]) / 2), r * m[2] * 1.05, r * m[2] * 1.08, gw), (x(m[1]), r * m[2] * .98, r * m[2] * 1.01, gw)], f2, Z, Y)
        hand(b, v, v * (.19 * b.sx + .52), 1.45, h, haut, 'offen', (.80 if b.frau else .95) * (1.06 if p['bau'] == 'dick' else 1))


def gast_beine(b):
    p, haut = b.p, b.p['haut']
    m = {'dünn': .82, 'normal': 1.0, 'dick': 1.18}[p['bau']] * (.95 if b.frau else 1.0)
    dick = b.voll > .6
    hose, schuh = p['hose'], p.get('schuh', '#cfc8bc' if p['nr'] % 2 else '#2b2b33')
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
    for s, v in (('Left', 1), ('Right', -1)):
        o, u, fu = s + 'UpperLeg', s + 'LowerLeg', s + 'Foot'
        weit = .078 if rock else .102 if dick else .088
        def x(z, y=0.0):
            t = (.93 - z) / .84
            return (v * (weit + (.112 - weit) * t), y, z)
        halb = {o: .5, u: .5}
        if art == 'lang' or art == 'hochwasser':
            unten = .07 if art == 'lang' else .20
            w = p.get('beinweite', 1.0)
            if art == 'hochwasser':
                b.loft([(x(.06, .012), .040, .044, u), (x(.24, .012), .046, .050, u)], '#8f3a34')
            b.loft([(x(unten, .012), .058 * m * w, .066 * m * w, u, .35, ton(hose, .62)), (x(unten + .035, .012), .057 * m * w, .064 * m * w, u), (x(.32, .012), .061 * m, .070 * m, u), (x(.47, .002), .065 * m, .073 * m, {o: .3, u: .7}),
                    (x(.54), .070 * m, .078 * m, {o: .8, u: .2}), (x(.70), .083 * m, .094 * m, o), (x(.86), .088 * m, .106 * m, {o: .7, 'Hips': .3}), (x(.92), .080 * m, .104 * m, {o: .4, 'Hips': .6})], hose)
            if p.get('flicken'):
                b.kasten(x(.50, -.074 * m), (.075 * m, .014, .085), ton(hose, p['flicken']), halb, spitz=(.8, .8))
        else:
            b.loft([(x(.09, .012), .036 * m, .040 * m, u), (x(.20, .014), .043 * m, .047 * m, u), (x(.34, .016), .054 * m, .060 * m, u), (x(.47, .002), .051 * m, .056 * m, {o: .3, u: .7}),
                    (x(.54), .055 * m, .060 * m, {o: .8, u: .2}), *(((x(.70 if art == 'rock_kurz' else .62), .068 * m, .074 * m, o), (x(.78 if art == 'rock_kurz' else .68), .050 * m, .050 * m, o)) if rock else ((x(.70), .072 * m, .078 * m, o), (x(.86), .078 * m, .088 * m, o)))], haut)
            if art == 'kurz':
                b.loft([(x(.665), .092 * m, .100 * m, o, .35, ton(hose, 1.5)), (x(.69), .092 * m, .100 * m, o), (x(.80), .092 * m, .104 * m, o), (x(.92), .082 * m, .104 * m, {o: .4, 'Hips': .6})], hose)
            if p.get('socken'):
                b.loft([(x(.07, .012), .045, .050, u), (x(p.get('sockenhoehe', .17), .014), .053 * m + .002, .058 * m + .002, u)], p['socken'])
        fx, gr = v * .115, .92 if b.frau else 1.0
        b.loft([((fx, -.045, 0), .050 * gr, .130 * gr, fu, .3, sohle), ((fx, -.045, .024), .051 * gr, .131 * gr, fu, .3), ((fx, -.030, .060), .046 * gr, .108 * gr, fu, .3), ((fx, .012, .105), .042 * gr, .056 * gr, fu, .3)], schuh)
        if p['nr'] % 2:
            b.kasten((fx, -.062, .070), (.050 * gr, .062, .012), '#8d877c', fu, rot=rot('x', 26), spitz=(.8, .9))
        else:
            b.kasten((fx, .080 * gr, .014), (.080 * gr, .034, .028), sohle, fu)


def gastkopf(b):
    p, g, h = b.p, 'Head', b.p['haut']
    dick, frau, art = p['bau'] == 'dick', b.frau, p['art']
    ab = len(b.v)
    ki = p.get('kiefer', 1.0) * (1.1 if art == 'schlaeger' else 1.0) * (.90 if frau else 1.0) * (1.12 if dick else 1.0)
    wa = (1.07 if dick else .97 if frau else 1.0) * (1 + (ki - 1) * .35)
    unter = ton(h, .80)
    vorn = -.108
    b.loft([((0, -.014, 1.575), .058 * ki, .056, g, .3, unter), ((0, -.012, 1.612), .088 * ki, .092, g, .3, ton(h, .92)), ((0, -.002, 1.678), .102 * wa, .107, g, .3),
            ((0, .004, 1.76), .110, .112, g, .3), ((0, .008, 1.83), .104, .108, g, .3), ((0, .012, 1.875), .078, .082, g, .3)], h)
    if dick or p.get('doppelkinn'):
        q = 1.0 if p.get('doppelkinn') else .55
        b.loft([((0, -.030, 1.528), .058 * (1 + q * .3), .050 + .012 * q, {'Neck': .4, g: .6}, .4), ((0, -.036, 1.560), .074 * (1 + q * .3), .056 + .018 * q, g, .4), ((0, -.030, 1.592), .076 * ki, .066, g, .4)], ton(h, .90))
    # Nase
    n = p.get('nase', 1.0)
    nf = farbe(p['nasenfarbe']) if 'nasenfarbe' in p else ton(h, 1.08)
    b.loft([((0, vorn - .002, 1.690 + .075), .012 * (1 + (n - 1) * .5), .012, g, 0), ((0, vorn - .028 * n, 1.690 - .004 * n), .021 * n, .026 * n, g, 0), ((0, vorn - .006, 1.690 - .018 * n), .018 * n, .012, g, 0)], nf)
    for v in (1, -1):
        b.kasten((v * .013 * n, vorn - .020 * n, 1.690 - .017 * n), (.009 * n, .012 * n, .006), ton(h, .35), g)
    # Augen, Lider, Brauen
    ar = .0265 * (1.25 if art == 'aengstlich' else 1.0) * (1.05 if frau else 1.0)
    ay, zz = vorn + .008, 1.752
    lid = ton(h, .72)
    braue = p.get('braue', p['haar'] if p['haar'] else '#3a2a1e')
    ges = p.get('gesicht', {})
    ar0 = ar
    for v in (1, -1):
        # Abweichungen je Seite: gesicht = {'auge': {1: Größe, -1: Größe}, 'blick', 'lid', 'braue_w', 'braue_z'}
        je = lambda n, sonst: ges[n].get(v, sonst) if n in ges else sonst
        ar = ar0 * je('auge', 1.0)
        blick = je('blick', (0, .001) if art != 'meckerer' else (v * .002, -.006))
        if 'iris' in ges:
            b.kugel((v * .048 + blick[0], ay - ar * .74, zz + blick[1]), ar * .56, ges['iris'], g, 8, 4, skal=(1, .5, 1))
        b.kugel((v * .048, ay, zz), ar, ges.get('augapfel', '#f1ebe0'), g, 8, 5)
        b.kugel((v * .048 + blick[0], ay - ar * .84, zz + blick[1]), ar * (.34 if art == 'aengstlich' else .42), '#141014', g, 6, 4, skal=(1, .6, 1))
        zu = je('lid', {'meckerer': .02, 'schlaeger': .42, 'aengstlich': .80}[art])
        b.loft([((v * .048, ay + .001, zz + ar * zu), ar * 1.14, ar * 1.12, g), ((v * .048, ay + .002, zz + ar * (zu + .55)), ar * (1.0 - zu * .3), ar * (.98 - zu * .3), g), ((v * .048, ay + .006, zz + ar * 1.18), ar * .45, ar * .4, g)], lid, n=8)
        if art == 'meckerer':
            b.kasten((v * .048, ay - .008, zz - ar * 1.12), (ar * 1.9, .016, ar * .35), ton(h, .78), g, rot=rot('x', 14), spitz=(1.05, .6))
        if frau:
            b.kasten((v * .050, ay - ar * 1.06, zz + ar * (zu + .10)), (ar * (1.8 if art == 'aengstlich' else 2.3), .008, .006), '#1c1418', g, rot=rot('y', v * (8 if art == 'aengstlich' else -6)))
        neig = je('braue_w', {'meckerer': 0, 'schlaeger': 20, 'aengstlich': -20}[art])
        bh = p.get('brauenhoehe', .012 if frau else .018)
        b.kasten((v * .050, vorn - .012, zz + ar0 * (1.55 if art != 'schlaeger' else 1.25) + je('braue_z', 0)), (.064, .020, bh), braue, g, rot=rot('y', -v * neig), spitz=(.95, .8))
        # Ohren
        oh = p.get('ohren', 1.0)
        b.kasten((v * (.112 + .010 * (oh - 1) * 2), .014, 1.722), (.024 * oh, .044 * oh, .066 * (1 + (oh - 1) * .5)), h, g, rot=rot('z', v * (18 if oh == 1 else 42)), spitz=(.9, .85))
        b.kasten((v * (.122 + .014 * (oh - 1) * 2), .008, 1.722), (.010 * oh, .022 * oh, .036 * oh), ton(h, .72), g, rot=rot('z', v * (18 if oh == 1 else 42)))
    ar = ar0
    if p.get('balken'):
        b.kasten((0, vorn - .014, zz + ar * 1.55), (.160, .024, .022), braue, g, spitz=(.96, .8))
    # Mund
    lippe = ton(misch(h, '#8a2430', .62 if frau else .38), .80)
    mund = ges.get('mund')
    if mund in ('grinsen', 'laecheln', 'schief'):
        # Mundwinkel oben, bei „schief" nur links im Gesicht
        gr = mund == 'grinsen'
        b.kasten((0, vorn - .001, 1.631), (.056, .018, .018 if gr else .010), '#3a0d12' if gr else lippe, g, spitz=(1.1, 1))
        if gr:
            for i in range(4):
                b.kasten(((i - 1.5) * .0138, vorn - .007, 1.635), (.0122, .012, .010), '#e2d9c0', g)
        for v in (1, -1):
            w = (.6 if gr else 1.0) * (1 if v > 0 or mund == 'laecheln' else -.7)
            b.kasten((v * .038, vorn + .001, 1.632 + .007 * w), (.030, .018, .010), lippe, g, rot=rot('y', -v * 34 * w))
        b.kasten((0, vorn, 1.617), (.044, .016, .007), lippe if gr else ton(h, .82), g)
    elif mund == 'offen':
        b.loft([((0, vorn + .002, 1.596), .024, .010, g, .4), ((0, vorn, 1.616), .034, .014, g, .4), ((0, vorn, 1.640), .036, .014, g, .4), ((0, vorn + .002, 1.648), .026, .010, g, .4)], '#3a0d12')
        b.kasten((0, vorn - .010, 1.640), (.054, .012, .011), '#e2d9c0', g)
        b.kasten((0, vorn - .008, 1.604), (.030, .012, .010), '#b04a4e', g)
        b.kasten((0, vorn - .001, 1.594), (.050, .018, .008), lippe, g)
    elif art == 'aengstlich':
        b.loft([((0, vorn + .004, 1.612), .014, .010, g, .4), ((0, vorn + .002, 1.628), .022, .012, g, .4), ((0, vorn + .002, 1.644), .015, .010, g, .4)], '#3a0d12')
        b.kasten((0, vorn - .001, 1.608), (.034, .018, .009), lippe, g, spitz=(.9, .8))
    elif art == 'meckerer':
        b.kasten((0, vorn - .001, 1.634), (.048, .018, .012), lippe, g)
        for v in (1, -1):
            b.kasten((v * .033, vorn + .002, 1.627), (.028, .018, .011), lippe, g, rot=rot('y', v * 34))
        b.kasten((0, vorn + .001, 1.616), (.040, .014, .010), ton(h, .82), g)
    else:
        b.kasten((0, vorn - .001, 1.632), (.078 * ki, .018, .020), '#3a0d12', g)
        for i in range(5):
            b.kasten(((i - 2) * .0142 * ki, vorn - .007, 1.633), (.0125 * ki, .012, .014), '#e2d9c0', g)
        b.kasten((0, vorn - .001, 1.618), (.082 * ki, .020, .009), lippe, g)
    # Bärte
    bart = p.get('bart')
    bf = p.get('bartfarbe', p['haar'])
    if bart == 'voll':
        b.loft([((0, -.032, 1.540), .052 * ki, .062, g, .3), ((0, -.022, 1.590), .096 * ki, .100, g, .3), ((0, -.010, 1.640), .108 * wa, .106, g, .3), ((0, .006, 1.690), .1115 * wa, .098, g, .3)], bf, oben=True)
        b.kasten((0, vorn - .016, 1.654), (.088, .024, .022), ton(bf, .8), g, spitz=(.7, .8))
        b.kasten((0, vorn - .013, 1.632), (.058, .016, .013), lippe, g)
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
    gast_haare(b)
    gast_kopfsachen(b, vorn, ar)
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
    b.loft([((0, .012, 1.44), .064 * d, .064 * d, 'UpperChest'), ((0, .010, 1.51), .058 * d, .060 * d, 'Neck'), ((0, .006, 1.60 + ho), .055 * d, .058 * d, g)], ton(h, .90))
    if p.get('adamsapfel'):
        b.kasten((0, -.048, 1.548), (.020, .026, .026), ton(h, 1.05), 'Neck', rot=rot('x', -10), spitz=(.7, .7))
    b.scheitel = 1.56 + (1.892 - 1.56) * k + ho


def misch(a, b, t):
    p, q = (tuple(int(h.lstrip('#')[i:i + 2], 16) for i in (0, 2, 4)) for h in (a, b))
    return '#%02x%02x%02x' % tuple(round(x + (y - x) * t) for x, y in zip(p, q))


_ton = ton


def ton(hexwert, f):
    return tuple(min(1, c * f) for c in hexwert[:3]) + (hexwert[3],) if isinstance(hexwert, tuple) else _ton(hexwert, f)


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
        for z, rr, k in ((1.700, .118, 7), (1.765, .124, 9), (1.830, .116, 9), (1.885, .080, 6), (1.910, .02, 1)):
            for i in range(k):
                w = math.tau * (i + .5 * (n % 2)) / k
                x_, y_ = math.sin(w) * rr, .018 + math.cos(w) * rr
                if z < 1.80 and y_ < -.030:
                    continue
                b.kugel((x_, y_, z + random.uniform(-.008, .008)), random.uniform(.034, .042), (hell, c, dunkel)[(i + n) % 3], g, 5, 3, rot=rot('z', random.uniform(0, 60)))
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
        for i in range(-5, 6):
            w = i * 15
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
    name = p.get('name') or 'gast_%02d' % p['nr']
    b = Gastbau(p)
    gast_oberteil(b)
    gast_arme(b)
    gast_beine(b)
    gast_extras(b)
    if p.get('extra'):
        p['extra'](b)
    gastkopf(b)
    if p.get('buckel'):
        # Rücken rund, Kopf und Schultern nach vorn
        for q in b.v:
            q.y -= p['buckel'] * weich(q.z, ((1.12, 0), (1.45, .55), (1.62, 1.0)))
            q.z -= p['buckel'] * .4 * weich(q.z, ((1.30, 0), (1.60, 1.0)))
        b.scheitel -= p['buckel'] * .4
    mass = 1.8 / b.scheitel
    b.v = [q * mass for q in b.v]
    ob = b.objekt(name)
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
    G(10, 'f', 'dünn', '#5f3d2a', 'geflochten', '#2d2018', 'pulli', 'lang', '#2a2a33', unterteil='rock_kurz', stirnband='#73521f', aermelweite=1.12, socken='#17171d', sockenhoehe=.30),
    G(11, 'm', 'dick', '#e8b898', 'glatze', None, 'hemd', 'kurz', '#5a5048', bauch=1.18, kragen=True, knopfleiste=True, spannt=True, brusttasche=1, doppelkinn=True, braue='#8a6a4a'),
    G(12, 'm', 'normal', '#b87a58', 'kranz', '#4a4a55', 'pullunder', 'lang', '#4a4030', bauch=.50, muster='uni', rauten=True, unten='#b8b0a4', aermelfarbe='#b8b0a4', kragen='#c8c0b4', offen=False, nase=1.5),
    G(13, 'm', 'normal', '#d99a78', 'flach', '#2d2018', 'shirt', 'kurz', '#a07c4e', fest='#26324f', muster='fest', bauch=.38, ausschnitt='rund', aufdruck='brust', basecap=True, locker=True, bart='haengend'),
    G(14, 'm', 'normal', '#e8b898', 'wellig', '#573020', 'unterhemd', 'kein', '#2f3f5a', fest='#c9c2b8', muster='fest_rippen', bart='schmal', bartfarbe='#2d2018', muskel=1.08),
    G(15, 'm', 'normal', '#8a5a3c', 'igel', '#2d2018', 'tank', 'kein', '#3a3a44', schulterstreifen=True, schultern=1.08, muskel=1.18, nacken=1.35, bart='kinn'),
    G(16, 'f', 'dick', '#d99a78', 'zurueck', '#8a5a2e', 'shirt', 'kurz', '#2f3f5a', muster='quer_dunkel', ausschnitt='rund', gerollt=True, kiefer=1.18),
    G(17, 'f', 'normal', '#5f3d2a', 'geschoren', '#2d2018', 'weste', 'kein', '#4a4030', reissverschluss=True, steppkragen=True, flicken=1.5, nase=1.5, beinweite=1.1),
    G(18, 'f', 'dünn', '#b87a58', 'halb_lang', '#c79a55', 'pulli_ohne', 'kein', '#2a2a33', unterteil='rock_kurz', pflaster='#e0c8a8', falten=True, socken='#2a2a33', sockenhoehe=.24),
    G(19, 'f', 'normal', '#5f3d2a', 'pony_lang', '#573020', 'shirt', 'kurz', '#2f3f5a', muster='breit', aermelton=.55, ausschnitt='rund', unterteil='rock_knie', falten=True, tasche='#73521f', socken='#c9c2b8'),
    G(20, 'f', 'dick', '#8a5a3c', 'locken', '#4a4a55', 'strick', 'lang', '#4a3a44', muster='rippen', knopfleiste=True, knoepfe=5, knopf_r=.014, knopffarbe='#c9a45a', halstuch='#5a7a6a'),
    G(21, 'f', 'normal', '#d99a78', 'zopf_tief', '#c79a55', 'bluse', 'halb', '#3a3a44', muster='laengs_dunkel', kragen=True, knopfleiste=True, nase=1.5),
    G(22, 'm', 'normal', '#b87a58', 'pony_kurz', '#8a5a2e', 'shirt', 'kurz', '#2f3f5a', ausschnitt='rund', buendchen=True, aufdruck='geist', locker=True, brille='rund'),
    G(23, 'm', 'dünn', '#e8b898', 'duenn', '#8a5a2e', 'hemd', 'lang', '#5a5048', muster='karo', kragen=True, offen=False, knopfleiste=True, knoepfe=7, unterteil='hochwasser', nase=1.5, adamsapfel=True, hals=.015),
    G(24, 'm', 'dick', '#8a5a3c', 'glatze', None, 'jacke', 'lang', '#3a3a44', unten='#b8b0a4', ausschnitt='rund', ohren=1.6, braue='#2d2018', bauch=.95),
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


def raucher_extra(b):
    # Holzperlenkette
    for i in range(-5, 6):
        z, w = 1.405 - .075 * math.cos(math.radians(i * 16)), i * 7.5
        b.punkt(z, w, .012, farbe(REGGAE[i % 3]), 6, .018)


def raucher_kopf(b, vorn, ar):
    """Dicke Strickmütze in Ringen, darunter verfilzte Zöpfe. Lider und Tränensäcke sind geschwollen."""
    g = 'Head'
    random.seed(4)
    ringe = [(1.800, .119, .122, .010), (1.826, .126, .130, .014), (1.856, .138, .144, .024), (1.890, .142, .150, .036), (1.924, .130, .140, .048), (1.952, .100, .110, .056), (1.970, .050, .056, .060)]
    for i in range(len(ringe) - 1):
        (z0, x0, y0, m0), (z1, x1, y1, m1) = ringe[i], ringe[i + 1]
        b.loft([((0, m0, z0), x0, y0, g), ((0, m1, z1), x1, y1, g)], ('#17171d', *REGGAE, '#17171d', REGGAE[0])[i], n=12)
    for w in (*range(62, 180, 17), *range(-62, -180, -17)):
        a = math.radians(w)
        x, y, l = math.sin(a) * .114, .012 - math.cos(a) * .114, random.uniform(.24, .36)
        d = random.uniform(.013, .017)
        fuss = {g: .5, 'UpperChest': .5}
        b.loft([((x, y, 1.812), d, d, g), ((x * 1.16, y * 1.14 + .004, 1.70), d * 1.1, d * 1.1, g), ((x * 1.22, y * 1.24 + .008, 1.815 - l * .72), d, d, fuss), ((x * 1.20, y * 1.26 + .008, 1.815 - l), d * .6, d * .6, fuss)], ton('#2a1a12', random.uniform(.8, 1.5)), n=5)
    for v in (1, -1):
        r = farbe('#7a2620')
        b.loft([((v * .049, vorn - .004, 1.716), .022, .010, g, .4), ((v * .049, vorn - .010, 1.727), .031, .017, g, .4), ((v * .049, vorn - .002, 1.737), .028, .012, g, .4)], r, n=8)
        b.loft([((v * .049, vorn - .010, 1.763), .031, .018, g, .4), ((v * .049, vorn - .008, 1.775), .032, .020, g, .4), ((v * .049, vorn + .004, 1.787), .024, .012, g, .4)], r, n=8)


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
        m, R = b.auf(z, w, .0250), b.lage(z, w)
        k = 7
        o = b._punkt(m + R @ Z * .0035, rumpfgewicht(z))
        rand = [b._punkt(m + R @ Vector((math.cos(math.tau * i / k), math.sin(math.tau * i / k), 0)) * r * random.uniform(.65, 1.15), rumpfgewicht(z)) for i in range(k)]
        for i in range(k):
            b._flaeche([rand[i], rand[(i + 1) % k], o], farbe(c), 'Farbe')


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
    b.rumpf(.872, .945, lambda z, w_, i, j: ton(c, 1.9 if j % 2 else 1.2), .012)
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


def detlef_extra(b):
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
        b.kasten(b.auf(z, w, .016), (.024, .017, .012), gold if i % 2 else '#c9922e', rumpfgewicht(z), rot=b.lage(z, w) @ rot('z', -40 if i < 0 else 40 if i > 0 else 0))
    m, R, g = b.auf(1.248, 0, .018), b.lage(1.248, 0), rumpfgewicht(1.248)
    b.loft([(m, .034, .034, g), (m + R @ Z * .010, .031, .031, g)], '#c9922e', R @ X, R @ Y, n=10)
    b.loft([(m + R @ Z * .010, .022, .022, g), (m + R @ Z * .013, .020, .020, g)], '#ffe08a', R @ X, R @ Y, n=6)
    # Breite Ringe an den Fingern, Uhr am linken Handgelenk
    d = .19 * b.sx + .515
    b.loft([((d - .012, 0, 1.45), .046, .050, 'LeftLowerArm'), ((d + .012, 0, 1.45), .044, .048, 'LeftLowerArm')], gold, Z, Y)
    b.kasten((d, 0, 1.500), (.034, .036, .012), '#1c1c24', 'LeftLowerArm')


def detlef_kopf(b, vorn, ar):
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


REGGAE = ('#c8281e', '#e8b020', '#2f8a3a')

# Farben sind fest, nichts hat Alpha 0
NAMEN = (
    N('raucher', 'm', 'dünn', '#2c1b14', 'glatze', '#1c120d', 'shirt', 'kurz', '#4f5a35', fest='#2f8a3a', muster='reifen', karo=(*REGGAE, '#1c1c1f'), ausschnitt='rund', locker=True, aermelweite=1.2, beinweite=1.2,
      extra=raucher_extra, kopf_extra=raucher_kopf, bart='kinn', bartfarbe='#1c120d', braue='#120b08', nase=1.15, schuh='#8a6a42', gesicht=dict(auge={1: 1.22, -1: 1.22}, augapfel='#e8180c', lid={1: .30, -1: .22}, blick={1: (0, -.002), -1: (0, -.002)}, braue_w={1: -8, -1: -8}, braue_z={1: .022, -1: .022}, mund='laecheln')),
    N('spitzer', 'm', 'normal', '#dca488', 'alt', '#e4e0d8', 'hemd', 'hoch', '#5a4028', fest='#7a3a28', muster='karo_fest', karo=('#8f4630', '#6a3a26', '#3e2418'), aermelstreifen=('#8f4630', '#5a3022'),
      bauch=.52, buckel=.050, kragen='#8f4630', knopfleiste=True, guertel='#4a3420', nase=1.3, ohren=1.25, kopf_extra=spitzer_kopf, extra=spitzer_extra, brauenhoehe=.020, schuh='#3a2a20', gesicht=dict(lid={1: .15, -1: .15})),
    N('greta', 'f', 'normal', '#f0c4a4', 'zoepfe', '#e2c678', 'shirt', 'kurz', '#2f5f9a', fest='#e0b030', muster='fest', saum=.94, ausschnitt='rund', extra=greta_extra, kopf_extra=greta_kopf, schuh='#6b4a2e', braue='#c09a50', guertel='#24497a',
      gesicht=dict(iris='#4a86b8', lid={1: .85, -1: .85}, blick={1: (0, .001), -1: (0, .001)}, braue_w={1: -4, -1: -4}, mund='laecheln')),
    N('maurice', 'm', 'normal', '#dfae8c', 'flach', '#5a4028', 'shirt', 'kurz', '#2f3f5a', fest='#7a7c82', muster='fest', bauch=.20, locker=True, ausschnitt='rund', kopf_extra=maurice_kopf, schuh='#cfc8bc',
      gesicht=dict(auge={1: 1.28, -1: .90}, blick={1: (.011, .005), -1: (-.008, -.004)}, lid={1: .85, -1: .35}, braue_w={1: -16, -1: 8}, braue_z={1: .016, -1: -.004}, mund='schief')),
    N('winge', 'm', 'dick', '#dc8a70', 'kranz', '#6a4a30', 'hemd', 'hoch', '#3a3a44', fest='#7a8a9a', muster='laengs_fest', karo=('#a8b4be', '#6a7c90'), kragen='#a8b4be', knopfleiste=True, bart='schnauzer', bartfarbe='#5a3a24', nase=1.35, nasenfarbe='#cc4a3a', doppelkinn=True,
      extra=winge_extra, kopf_extra=winge_kopf, gesicht=dict(lid={1: .12, -1: .02})),
    N('kai', 'm', 'dünn', '#e8b898', 'gel', '#1a1418', 'bomber', 'ueberlang', '#17171d', fest='#1c1c24', muster='fest', saum=.92, aermelweite=1.34, schultern=1.16, extra=kai_extra, kopf_extra=kai_kopf, nase=1.15, ohren=1.2, schuh='#101014',
      gesicht=dict(auge={1: 1.12, -1: 1.12}, blick={1: (-.006, .001), -1: (-.006, .001)}, lid={1: .70, -1: .45}, braue_w={1: -14, -1: 14}, braue_z={1: .010, -1: -.004}, mund='grinsen')),
    N('detlef', 'm', 'dick', '#c47a4a', 'vokuhila', '#c9a45a', 'offen', 'kurz', '#f2efe8', fest='#5a2a8a', muster='fest', bauch=1.08, extra=detlef_extra, kopf_extra=detlef_kopf, guertel='#2a1a14', schnalle='#f0c24a', schuh='#e8e4da', doppelkinn=True,
      gesicht=dict(mund='grinsen')),
    N('holger', 'm', 'dünn', '#b87a58', 'wellig', '#4a3428', 'jacke', 'kurz', '#4a4438', fest='#6b6a45', muster='fest', unten='#8fa0a8', aermelfarbe='#8fa0a8', kragen='#8fa0a8', extra=holger_extra, kopf_extra=holger_kopf, schultern=1.04, nase=1.2,
      gesicht=dict(lid={1: .75, -1: .75}, blick={1: (0, 0), -1: (0, 0)}, braue_w={1: 14, -1: 14}, mund='offen')),
)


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
        figur('fistus', dict(fistus.MASS), ('ruhe', 'schlag', 'titelpose'), bauen=fistus.koerper_fistus, fein_=fistus.FEIN)
        sys.exit()
    kerle_ = next((a.split('=')[1:] for a in sys.argv if a.split('=')[0] == '--kerle'), None)  # --kerle oder --kerle=chef,security
    if kerle_ is not None:
        import kerle
        kerle.baue(kerle_[0].split(',') if kerle_ else None)
        sys.exit()
    bibliothek('bewegung_4.glb')
    if NUR_BEWEGUNG:
        sys.exit()
    import fistus
    figur('fistus', dict(fistus.MASS), ('ruhe', 'schlag', 'titelpose'), bauen=fistus.koerper_fistus, fein_=fistus.FEIN)
    figur('gast', GAST, ('ruhe', 'umfallen'))
    import kerle
    kerle.baue()
    figur('menge1', MENGE, (), statisch='jubeln')
    figur('menge2', MENGE2, (), statisch='jubeln')
    for p in GAESTE + NAMEN:
        gast(p)
