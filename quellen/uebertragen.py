"""Überträgt Clips einer fremden Animationsbibliothek auf eine eigene Figur.
Aufruf: blender -b --python-exit-code 1 -P uebertragen.py -- QUELLE.glb FIGUR.glb ZIEL.glb Clip1 Clip2 ..."""
import sys, bpy
from mathutils import Matrix, Vector
quelle, figur, ziel, *clips = sys.argv[sys.argv.index('--') + 1:]
PAARE = {'Hips': 'DEF-hips', 'Spine': 'DEF-spine.001', 'Chest': 'DEF-spine.002', 'UpperChest': 'DEF-spine.003', 'Neck': 'DEF-neck', 'Head': 'DEF-head'}
for s, k in (('Left', 'L'), ('Right', 'R')):
    for a, b in (('Shoulder', 'shoulder'), ('UpperArm', 'upper_arm'), ('LowerArm', 'forearm'), ('Hand', 'hand'), ('UpperLeg', 'thigh'), ('LowerLeg', 'shin'), ('Foot', 'foot')):
        PAARE[s + a] = 'DEF-%s.%s' % (b, k)
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=quelle)
src = next(o for o in bpy.data.objects if o.type == 'ARMATURE')
srcakt = {a.name.split('_Armature')[0]: a for a in bpy.data.actions}
alt = set(bpy.data.objects)
bpy.ops.import_scene.gltf(filepath=figur)
tgt = next(o for o in bpy.data.objects if o.type == 'ARMATURE' and o not in alt)
sc = bpy.context.scene

def lesen(akt, bild):
    src.animation_data.action = akt
    if akt.slots:
        src.animation_data.action_slot = akt.slots[0]
    sc.frame_set(bild)
    W = src.matrix_world
    return {z: (W @ src.pose.bones[q].matrix) for z, q in PAARE.items()}

for t in list(src.animation_data.nla_tracks):
    src.animation_data.nla_tracks.remove(t)
for t in list(tgt.animation_data.nla_tracks):
    tgt.animation_data.nla_tracks.remove(t)
ruhe = lesen(srcakt['A_TPose'], 1)
faktor = tgt.data.bones['Hips'].head_local.z / ruhe['Hips'].translation.z
rq = {k: m.to_quaternion() for k, m in ruhe.items()}
for c in clips:
    a = srcakt[c]
    neu = bpy.data.actions.new(c.lower())
    neu.use_fake_user = True
    von, bis = (int(round(x)) for x in a.frame_range)
    for f in range(von, bis + 1, 2):
        p = lesen(a, f)
        D = {k: p[k].to_quaternion() @ rq[k].inverted() for k in PAARE}
        tgt.animation_data.action = neu
        for n in PAARE:
            pb = tgt.pose.bones[n]
            e = pb.parent
            R = (D[e.name].inverted() if e else Matrix.Identity(3).to_quaternion()) @ D[n]
            M = pb.bone.matrix_local.to_quaternion()
            pb.rotation_mode = 'QUATERNION'
            pb.rotation_quaternion = M.inverted() @ R @ M
            pb.keyframe_insert('rotation_quaternion', frame=f - von)
            if n == 'Hips':
                pb.location = M.inverted() @ ((p[n].translation - ruhe[n].translation) * faktor)
                pb.keyframe_insert('location', frame=f - von)
    print('CLIP', c, bis - von)
for o in list(bpy.data.objects):
    if o in alt:
        bpy.data.objects.remove(o)
for a in srcakt.values():
    bpy.data.actions.remove(a)
bpy.ops.export_scene.gltf(filepath=ziel, export_format='GLB', export_animation_mode='ACTIONS', export_vertex_color='ACTIVE', export_all_vertex_colors=False)
