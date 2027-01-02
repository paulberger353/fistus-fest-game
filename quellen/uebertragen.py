"""Überträgt Clips einer fremden Animationsbibliothek auf das eigene Skelett.
Aufruf: blender -b --python-exit-code 1 -P uebertragen.py -- QUELLE.glb FIGUR.glb ZIEL.glb Clip=name Clip=name ...
Mit "Clip=name+spiegel" sind links und rechts vertauscht, "+boden" senkt schwebende Clips auf den Boden ab. Endet der Name auf _loop, schaltet Godot beim Import die Schleife ein.
Kennt die Knochennamen der Universal Animation Library 1 und 2 und von KayKit. Die Zieldatei enthält nur Skelett und Clips."""
import sys, bpy
from mathutils import Matrix, Quaternion, Vector
quelle, figur, ziel, *clips = sys.argv[sys.argv.index('--') + 1:]


def paare(rumpf, arm, seiten):
    """Eigener Knochen -> Knochen der Quelle. Fehlt der Quelle einer, nimmt sie den darüber."""
    p = dict(zip(('Hips', 'Spine', 'Chest', 'UpperChest', 'Neck', 'Head'), rumpf))
    for s, k in seiten:
        for a, b in zip(('Shoulder', 'UpperArm', 'LowerArm', 'Hand', 'UpperLeg', 'LowerLeg', 'Foot'), arm):
            p[s + a] = b % k if '%' in b else b
    return p


BIBLIOTHEKEN = {
    'DEF-hips': paare(('DEF-hips', 'DEF-spine.001', 'DEF-spine.002', 'DEF-spine.003', 'DEF-neck', 'DEF-head'),
                      ('DEF-shoulder.%s', 'DEF-upper_arm.%s', 'DEF-forearm.%s', 'DEF-hand.%s', 'DEF-thigh.%s', 'DEF-shin.%s', 'DEF-foot.%s'), (('Left', 'L'), ('Right', 'R'))),
    'pelvis': paare(('pelvis', 'spine_01', 'spine_02', 'spine_03', 'neck_01', 'Head'),
                    ('clavicle_%s', 'upperarm_%s', 'lowerarm_%s', 'hand_%s', 'thigh_%s', 'calf_%s', 'foot_%s'), (('Left', 'l'), ('Right', 'r'))),
    'hips': paare(('hips', 'spine', 'chest', 'chest', 'chest', 'head'),
                  ('chest', 'upperarm.%s', 'lowerarm.%s', 'hand.%s', 'upperleg.%s', 'lowerleg.%s', 'foot.%s'), (('Left', 'l'), ('Right', 'r'))),
}
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=quelle)
src = next(o for o in bpy.data.objects if o.type == 'ARMATURE')
PAARE = next(p for k, p in BIBLIOTHEKEN.items() if k in src.data.bones)
srcakt = {a.name: a for a in bpy.data.actions}
alt = set(bpy.data.objects)
bpy.ops.import_scene.gltf(filepath=figur)
tgt = next(o for o in bpy.data.objects if o.type == 'ARMATURE' and o not in alt)
eigene = [a for a in bpy.data.actions if a not in srcakt.values()]
sc = bpy.context.scene


def lesen(akt, bild):
    src.animation_data.action = akt
    if akt.slots:
        src.animation_data.action_slot = akt.slots[0]
    sc.frame_set(bild)
    W = src.matrix_world
    return {z: (W @ src.pose.bones[q].matrix) for z, q in PAARE.items()}


def spiegeln(D):
    """Drehungen an der Körpermitte spiegeln: links bekommt die von rechts und umgekehrt."""
    def gegenseite(n):
        return n.replace('Left', 'Right') if n.startswith('Left') else n.replace('Right', 'Left')
    return {n: Quaternion((q.w, q.x, -q.y, -q.z)) for n in D for q in [D[gegenseite(n)]]}


for o in (src, tgt):
    for t in list(o.animation_data.nla_tracks):
        o.animation_data.nla_tracks.remove(t)
ruhe = lesen(srcakt.get('A_TPose') or srcakt['T-Pose'], 1)
faktor = tgt.data.bones['Hips'].head_local.z / ruhe['Hips'].translation.z
rq = {k: m.to_quaternion() for k, m in ruhe.items()}
for c in clips:
    c, _, name = c.partition('=')
    name, _, zusatz = name.partition('+')
    a = srcakt[c]
    neu = bpy.data.actions.new(name or c.lower())
    neu.use_fake_user = True
    von, bis = (int(round(x)) for x in a.frame_range)
    vorher = {}
    for f in range(von, bis + 1, 2):
        p = lesen(a, f)
        D = {k: p[k].to_quaternion() @ rq[k].inverted() for k in PAARE}
        weg = p['Hips'].translation - ruhe['Hips'].translation
        if zusatz == 'spiegel':
            D = spiegeln(D)
            weg.x = -weg.x
        tgt.animation_data.action = neu
        for n in PAARE:
            pb = tgt.pose.bones[n]
            e = pb.parent
            R = (D[e.name].inverted() if e else Matrix.Identity(3).to_quaternion()) @ D[n]
            M = pb.bone.matrix_local.to_quaternion()
            pb.rotation_mode = 'QUATERNION'
            q = M.inverted() @ R @ M
            if n in vorher and q.dot(vorher[n]) < 0:  # q und -q drehen gleich, der Wechsel dazwischen gäbe ein Zucken
                q.negate()
            vorher[n] = q
            pb.rotation_quaternion = q
            pb.keyframe_insert('rotation_quaternion', frame=f - von)
            if n == 'Hips':
                pb.location = M.inverted() @ (weg * faktor)
                pb.keyframe_insert('location', frame=f - von)
        if zusatz == 'boden':  # tiefster Knochen höchstens 6 cm über dem Boden
            bpy.context.view_layer.update()
            tief = min(min(b.head.z, b.tail.z) for b in tgt.pose.bones)
            pb = tgt.pose.bones['Hips']
            pb.location += pb.bone.matrix_local.to_quaternion().inverted() @ Vector((0, 0, min(0, .06 - tief)))
            pb.keyframe_insert('location', frame=f - von)
    print('CLIP', name or c, bis - von)
for a in [*srcakt.values(), *eigene]:
    bpy.data.actions.remove(a)
for o in list(bpy.data.objects):
    if o is not tgt:
        bpy.data.objects.remove(o)
bpy.ops.export_scene.gltf(filepath=ziel, export_format='GLB', export_animation_mode='ACTIONS')
schrumpfen.schrumpfe(ziel)
