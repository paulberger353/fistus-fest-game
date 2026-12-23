"""Macht aus freien CC0-Modellen (Liste in docs/ASSETS.md) Häuser, Autos und Straßenmöbel im Stil des Spiels:
Meter als Maß, Farben je Ecke statt Texturen, bei den Häusern leuchten einzelne Fenster.
Aufruf: blender -b --python-exit-code 1 -P strasse.py -- QUELLORDNER ZIELDATEI"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bau import *

QUELLE, ZIEL = sys.argv[sys.argv.index('--') + 1:][:2]
WARM = ['#ffd27a', '#ffb454', '#ffe9b0', '#9fd8ff', '#ff8fd0']
_bilder = {}


def _bild(pfad):
    if pfad not in _bilder:
        b = bpy.data.images.load(pfad, check_existing=True)
        _bilder[pfad] = (b.size[0], b.size[1], list(b.pixels))
    return _bilder[pfad]


def _lin(c):
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def _textur(bild, me, p):
    """Farbe der Textur in der Mitte der Fläche"""
    w, h, px = bild
    uv = me.uv_layers.active.data
    u = sum(uv[i].uv.x for i in p.loop_indices) / p.loop_total
    v = sum(uv[i].uv.y for i in p.loop_indices) / p.loop_total
    i = (int((v % 1) * h) % h * w + int((u % 1) * w) % w) * 4
    return tuple(_lin(c) for c in px[i:i + 3]) + (1.0,)


def baue(name, datei, mass, farben=None, bild=None, dreh=0.0, fenster=0, lack=None):
    """farben: Material -> Farbe. mass: Zahl oder (x, y, z). fenster: so viele von zehn Scheiben leuchten. lack ersetzt das Blau der Karosserie."""
    vorher = set(bpy.data.objects)
    pfad = os.path.join(QUELLE, datei)
    if datei.endswith('.fbx'):
        bpy.ops.import_scene.fbx(filepath=pfad)
    else:
        bpy.ops.import_scene.gltf(filepath=pfad)
    neu = [o for o in bpy.data.objects if o not in vorher]
    bpy.context.view_layer.update()
    mass = mass if isinstance(mass, tuple) else (mass,) * 3
    v, f, ff, fm = [], [], [], []
    for o in [o for o in neu if o.type == 'MESH']:
        me, M = o.data, o.matrix_world
        ab = len(v)
        R = Matrix.Rotation(math.radians(dreh), 4, 'Z')
        v += [Vector(a * b for a, b in zip(R @ M @ e.co, mass)) for e in me.vertices]
        for p in me.polygons:
            m = me.materials[p.material_index] if me.materials else None
            grund = m.name.rsplit('.0', 1)[0].rstrip('.') if m else ''
            idx = [ab + i for i in p.vertices]
            f.append(idx if M.determinant() > 0 else idx[::-1])
            mat = 'Farbe'
            if farben and grund in farben:
                c = farbe(farben[grund])
            elif bild:
                c = _textur(_bild(os.path.join(QUELLE, bild)), me, p)
                if lack and c[2] > .4 and c[1] < c[2] * .6:
                    c = farbe(lack)
            else:
                tex = next((n.image for n in m.node_tree.nodes if n.type == 'TEX_IMAGE' and n.image), None)
                if tex:
                    if tex.name not in _bilder:
                        _bilder[tex.name] = (tex.size[0], tex.size[1], list(tex.pixels))
                    c = _textur(_bilder[tex.name], me, p)
                else:
                    c = (*next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED').inputs['Base Color'].default_value[:3], 1.0)
            if fenster and grund == 'Glass':
                q = sum((v[i] for i in idx), Vector()) / len(idx)
                r = (int(q.x / 1.1 + 50) * 7 + int(q.y / 1.1 + 50) * 13 + int(q.z / 2.9) * 29) * 2654435761 >> 7
                if r % 10 < fenster:
                    c, mat = farbe(WARM[(r // 10) % 5]), 'Leuchten'
                else:
                    c = farbe('#1c2238')
            ff.append(c)
            fm.append(mat)
    for o in neu:
        bpy.data.objects.remove(o)
    lo = [min(p[i] for p in v) for i in range(3)]
    hi = [max(p[i] for p in v) for i in range(3)]
    mitte = Vector(((lo[0] + hi[0]) / 2, (lo[1] + hi[1]) / 2, lo[2]))
    me = bpy.data.meshes.new(name)
    me.from_pydata([p - mitte for p in v], [], f)
    arten = list(dict.fromkeys(fm))
    for a in arten:
        me.materials.append(material(a))
    ca = me.color_attributes.new('Farbe', 'FLOAT_COLOR', 'CORNER')
    for p, c, m in zip(me.polygons, ff, fm):
        p.material_index = arten.index(m)
        for li in p.loop_indices:
            ca.data[li].color = c
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    print('TEIL', name, ' x '.join('%.2f' % (hi[i] - lo[i]) for i in (0, 1, 2)), sum(len(x) - 2 for x in f))


leeren()
Q = 'quaternius_textured_buildings/'
TON = {
    'rot': {'Main': '#8a4038', 'Bricks': '#a0544a', 'Dark': '#4a2a30', 'Light': '#d8b890'},
    'blau': {'Main': '#3f5684', 'Bricks': '#5470a0', 'Dark': '#2a3456', 'Light': '#b8c4d8'},
    'gelb': {'Main': '#b0803c', 'Bricks': '#c4974e', 'Dark': '#5a4030', 'Light': '#ecd8a8'},
    'lila': {'Main': '#6a4684', 'Bricks': '#8058a0', 'Dark': '#3a2850', 'Light': '#d0b0dc'},
    'gruen': {'Main': '#3f7464', 'Bricks': '#528c7a', 'Dark': '#284640', 'Light': '#c4d4a8'},
    'grau': {'Main': '#6a6874', 'Bricks': '#807e8c', 'Dark': '#3c3a46', 'Light': '#c4c0c8'},
}
for name, datei, ton in [
        ('haus_schild', '2Story_Sign', 'gelb'), ('haus_balkon', '3Story_Balcony', 'rot'), ('haus_schmal', '3Story_Slim', 'blau'),
        ('haus_mitte', '4Story_Center', 'gruen'), ('haus_vier', '4Story', 'lila'), ('haus_vier_rot', '4Story', 'rot'),
        ('haus_breit', '4Story_Wide_2Doors_Roof', 'grau'), ('haus_hoch', '6Story_Stack', 'blau')]:
    baue(name, Q + datei + '_Mat.fbx', 2.3, TON[ton], fenster=4)
A = 'quaternius_cars/'
baue('auto_flach', A + 'BasicCar.fbx', 1.0, bild=A + 'CarTexture.png')
baue('auto_kombi', A + 'SimpleCarHigh.fbx', 1.0, bild=A + 'CarTexture.png')
baue('auto_rot', A + 'SimpleCarHigh.fbx', 1.0, bild=A + 'CarTexture.png', lack='#a8382c')
baue('auto_silber', A + 'BasicCar.fbx', 1.0, bild=A + 'CarTexture.png', lack='#8a8c98')
baue('auto_taxi', A + 'Taxi.fbx', 1.0, bild=A + 'TaxiTexture.png')
N = 'quaternius_public_transport/'
baue('bus', N + 'Bus.fbx', (2.3, 1.5, 1.75), {'Bottom': '#c8b030', 'Top': '#e8d048', 'Bumper': '#2a2a30', 'Details': '#1a1a20', 'Lights': '#ffe9b0', 'Material': '#22222a', 'Windows': '#26324c'})
baue('fahrrad', N + 'Bicycle.fbx', .32, {'Bike': '#c23a5a', 'Handle': '#1a1a20', 'Material': '#9aa0a8', 'Wheel': '#1c1c22'})
baue('huetchen', N + 'TrafficCone.fbx', .42, {'Orange': '#f06a1c', 'White': '#f2efe8'})
baue('halteverbot', 'quaternius_streets/Sign_NoParking.fbx', 4.4)
baue('laterne', 'quaternius_streets/Streetlight_Single.fbx', 4.2, {'Glass': '#ffe2a0', 'Light': '#ffe2a0', 'Green': '#26303c'})
K = 'kaykit_city_builder/'
for name, datei, mass in [('bank', 'bench', 4.4), ('karton', 'box_A', 3.0), ('container', 'dumpster', 4.0), ('hydrant', 'firehydrant', 3.6), ('muellsack', 'trash_A', 5.0)]:
    baue(name, K + datei + '.gltf', mass)
baue('muellwagen', 'kenney_car/garbage-truck.glb', 1.75)
baue('lieferwagen', 'kenney_car/van.glb', 1.55)
baue('warnlicht', 'kenney_city-roads/construction-light.glb', 4.3)
baue('blumenkasten', 'kenney_city-suburban/planter.glb', 3.2)
baue('gitterzaun', 'kenney_graveyard/iron-fence.glb', (2.0, 1.4, 1.5))
baue('bretterzaun', 'kenney_survival/fence-fortified.glb', 3.6)
baue('klima_dach', 'kenney_modular-buildings/detail-ac-a.glb', 4.5)
baue('offener_karton', 'kenney_furniture/cardboardBoxOpen.glb', 1.8, {'wood': '#a8814e', 'woodDark': '#7c5c34'})
baue('tonne', 'kenney_furniture/trashcan.glb', 2.1, {'metal': '#6a7480', 'metalDark': '#3c4450'})
LAUB = {'leafsGreen': '#3c7a4a', 'woodBark': '#5a4030', 'grass': '#3a6c40'}
baue('baum', 'kenney_nature/tree_default.glb', 2.8, LAUB)
baue('baum_eiche', 'kenney_nature/tree_oak.glb', 3.8, {**LAUB, 'leafsGreen': '#54803a'})
baue('busch', 'kenney_nature/plant_bushLarge.glb', 3.2, LAUB)
baue('busch_breit', 'kenney_nature/plant_bushDetailed.glb', 2.4, LAUB)
baue('palette', 'kenney_retro-urban/pallet.glb', 1.2)
baue('betonsperre', 'kenney_retro-urban/detail-barrier-strong-type-a.glb', (3.0, 2.4, 2.6))
exportieren(ZIEL)
print('STRASSE', len(bpy.data.objects))
