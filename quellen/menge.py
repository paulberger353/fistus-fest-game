"""Dichte Menge: zwölf jubelnde Leute, jeder ist derselbe Mensch wie der Gast, gegen den er getauscht wird, wenn Fistus nah ist.
Nah 6.000, fern 1.500 Dreiecke, ein Netz ohne Knochen. Weiße Flächen färbt der Shader menge mit der Hemdfarbe ein."""
from figuren import *
from gesicht import *
import fein

WEISS = '#ffffff'


NAH, FERN, HALTUNG = 6000, 1500, 2400   # Dreiecke der genauen, der fernen und der übrigen Fassungen


class Fan(Gastbau):
    """Derselbe Mensch wie der Gast p, nur ohne Kleinkram und mit Bechern oder Fäusten"""

    def __init__(self, p):
        super().__init__(p)
        self.knapp = self.menge = True

    def hand(self, v, x0, g, haut, gr, zart):
        p = self.p
        if p['becher'] == v:
            becherhand(self, v, x0, g, haut, gr, p['becherfarbe'])
        else:
            pranke(self, v, x0, g, haut, 'zeigen' if p.get('zeigt') == v else 'offen' if p.get('klatscht') or p.get('zeigt') else 'faust', gr, zart=zart)
            if p.get('armband'):
                charakter.gelenk(self, v, .485, .040, .022, p['armband'], 8)


def becherhand(b, v, x0, g, haut, gr, farbe_):
    """Hand um einen Pappbecher, der in Richtung des Unterarms steht: So bleibt er bei erhobenem Arm aufrecht."""
    P = lambda x, y, z: Vector((x0 + v * x * gr, y * gr, 1.45 + z * gr))
    rohr(b, [(P(-.016, 0, 0), .026 * gr, .034 * gr, g), (P(.028, 0, 0), .029 * gr, .046 * gr, g), (P(.070, -.002, .001), .028 * gr, .054 * gr, g), (P(.108, -.004, .002), .018 * gr, .048 * gr, g)], haut, Z, Y, 8, (1.08, 1.0, .9, .84, .84, .92, 1.0, 1.06))
    for i in range(4):
        l = (.036, .038, .036, .030)[3 - i]
        finger(b, P(.028 + i * .0245, -.046, .012), (0, -1, 0), X, (18, 44, 52), (l * gr, .030 * gr, .022 * gr), .0125 * gr, haut, g, None, None, 5)
    glieder(b, [P(.020, -.020, -.020), P(.036, -.046, -.044), P(.054, -.078, -.066), P(.068, -.104, -.066)], [.016 * gr, .0165 * gr, .0140 * gr, .008 * gr], X, haut, g, 5)
    A = lambda a, k: (P(a, -.092, -.026), k, k, g)
    rohr(b, [A(-.022, .028), A(.040, .0325), A(.112, .0385), A(.116, .0405), A(.120, .0385), A(.119, .034)], farbe_, Y, Z, 12, (1.0, .92, 1.10, .95), False)
    rohr(b, [A(-.022, .027), A(-.020, .027)], farbe_, Y, Z, 12)
    rohr(b, [A(.062, .0355), A(.082, .0372)], '#e8e2d6', Y, Z, 12, None, False)
    rohr(b, [A(.106, .034), A(.124, .031), A(.134, .020), A(.137, .008)], '#efe6cc', Y, Z, 9)


def fan(b, p):
    """Baut den Gast p als Zuschauer: jubelndes Gesicht, das Hemd weiß, der Shader färbt es."""
    gast_oberteil(b)
    gast_arme(b)
    gast_beine(b)
    gast_extras(b)
    gastkopf(b)
    # Bei den Gästen steht im Hemd ein Grauwert mit Alpha 0. Die Menge kennt nur Weiß, der Rest geht in den Ton.
    for i, c in enumerate(b.ff):
        if c[3] < .5:
            b.ft[i] *= min(1.45, max(.35, (c[0] * 4) ** .6))
            b.ff[i] = farbe(WEISS)


def vorbild_(vorbild, nr, mehr):
    p = dict(next(q for q in GAESTE if 'gast_%02d' % q['nr'] == vorbild), schuhakzent=('#b8402e', '#2f6fb0', '#3f7d5a')[nr % 3], **mehr)
    g = p.get('gesicht', {})
    return dict(p, fein=True, art='aengstlich', gesicht=dict(g, mund='jubel', lid={1: .86, -1: .86}, braue_w={1: -9, -1: -9}))


def verringere(ob, ziel):
    """Fasst Dreiecke zusammen, bis ziel erreicht ist. Farbe und Ton bleiben je Fläche."""
    zahl = sum(len(f.vertices) - 2 for f in ob.data.polygons)
    if zahl > ziel:
        grob = ob.modifiers.new('grob', 'DECIMATE')
        # Augen bleiben, wie sie sind, sonst wird aus der Iris ein Stern
        me, auge = ob.data, set()
        for p in me.polygons:
            if round(1 - fein.KENNUNG - me.uv_layers[0].data[p.loop_start].uv[1]) == fein.GLAS:
                auge.update(p.vertices)
        ob.vertex_groups.clear()
        frei = ob.vertex_groups.new(name='frei')
        frei.add([i for i in range(len(me.vertices)) if i not in auge], 1.0, 'REPLACE')
        grob.vertex_group = 'frei'
        grob.ratio = ziel / zahl
        ob.data = bpy.data.meshes.new_from_object(ob.evaluated_get(bpy.context.evaluated_depsgraph_get()))
        ob.modifiers.clear()
    saeubern(ob.data)
    return sum(len(f.vertices) - 2 for f in ob.data.polygons)


def saeubern(me):
    """Nach dem Zusammenfassen: je Fläche eine Farbe und ein Ton, sonst verlaufen Hemd und Haut ineinander."""
    me.validate(verbose=False)
    ca, uv = me.color_attributes[0].data, me.uv_layers[0].data
    for p in me.polygons:
        li = list(p.loop_indices)
        farben = [tuple(round(x, 3) for x in ca[l].color) for l in li]
        k = max(range(len(li)), key=lambda i: farben.count(farben[i]))
        c, art = tuple(ca[li[k]].color), round(uv[li[k]].uv[1])
        t = sum(uv[l].uv[0] for l in li) / len(li)
        for l in li:
            ca[l].color, uv[l].uv = c, (t, art)


# Arme und Kopf je Figur: hoch gereckt, Becher hoch, klatschend, Faust in die Luft
def _pose(lo, lu, ro, ru, kopf=(0, 0), rumpf=0):
    return dict(LeftUpperArm=rot('y', -lo), LeftLowerArm=rot('y', -lu[0], 'z', -lu[1]), RightUpperArm=rot('y', ro), RightLowerArm=rot('y', ru[0], 'z', ru[1]), Head=rot('x', kopf[0], 'y', kopf[1]), Spine=rot('y', rumpf), LeftUpperLeg=rot('y', -6), RightUpperLeg=rot('y', 6))


POSEN = {
    'gast_05': _pose(62, (22, 10), 50, (26, 10), (-14, 6), 3),
    'gast_15': _pose(48, (40, 10), -52, (30, 95), (-10, -4), -4),
    'gast_22': _pose(-40, (20, 100), 58, (30, 8), (-12, 6), 4),
    'gast_01': _pose(66, (10, 14), 44, (52, 12), (-16, -6), -3),
    'gast_09': _pose(54, (34, 10), 60, (20, 10), (-12, 8), 5),
    'gast_19': _pose(38, (56, 20), 42, (50, 20), (-8, 0), 0),
    'gast_03': _pose(70, (6, 8), -46, (24, 92), (-10, 4), 4),
    'gast_06': _pose(30, (62, 34), 34, (58, 34), (-6, -8), -5),
    'gast_08': _pose(-52, (30, 96), 72, (4, 6), (-18, 0), -3),
    'gast_16': _pose(-30, (10, 118), -30, (10, 118), (-4, 10), 6),
    'gast_17': _pose(58, (-24, 30), 40, (40, 60), (-14, -8), 3),
    'gast_23': _pose(44, (44, 6), 44, (44, 6), (-10, 12), -6),
}
# Reihenfolge = menge1 bis menge12, dieselbe wie Menge.VORBILDER
FANS = (('gast_01', dict(becher=-1, becherfarbe='#2f6fb0', armband='#d0509a')), ('gast_05', dict(becher=1, becherfarbe='#c8322e', armband='#e0b030')), ('gast_09', dict(becher=0, armband='#3f9a5a')),
        ('gast_15', dict(becher=1, becherfarbe='#d8d0c4', armband='#26262f')), ('gast_19', dict(becher=0, armband='#e07a2a')), ('gast_22', dict(becher=-1, becherfarbe='#c8322e', armband='#2f6fb0')),
        ('gast_03', dict(becher=1, becherfarbe='#3f7d5a')), ('gast_06', dict(becher=0, klatscht=True, armband='#c9a45a')), ('gast_08', dict(becher=-1, becherfarbe='#d8b02e')),
        ('gast_16', dict(becher=0, klatscht=True, armband='#c8402e')), ('gast_17', dict(becher=0, armband='#e8b83a')), ('gast_23', dict(becher=1, becherfarbe='#2f6fb0')))


def _zeigt(v, kopf):
    """Auslachen: ein Arm zeigt gestreckt nach vorn, die andere Hand hält den Bauch, Oberkörper 15 Grad vor"""
    l = dict(Spine=rot('x', 15), Head=rot('x', -8, 'y', kopf), LeftUpperLeg=rot('y', -5), RightUpperLeg=rot('y', 5))
    a, z = (('Left', 'Right') if v > 0 else ('Right', 'Left'))
    l[a + 'UpperArm'] = rot('x', -10, 'z', -v * 80)
    l[a + 'LowerArm'] = rot('z', -v * 8)
    l[z + 'UpperArm'] = rot('y', -v * 62, 'z', v * 22)
    l[z + 'LowerArm'] = rot('z', v * 100, 'y', -v * 12)
    return l


def _muede(v, kopf):
    """Schlussgag: Schultern hängen, ein schlaffer Arm kommt noch bis zur Schulter, der andere hängt"""
    a, z = (('Left', 'Right') if v > 0 else ('Right', 'Left'))
    return {'Spine': rot('x', 9), 'Neck': rot('x', 8), 'Head': rot('x', 6, 'y', kopf), a + 'UpperArm': rot('y', v * 24, 'z', -v * 40), a + 'LowerArm': rot('z', -v * 62, 'y', -v * 34),
            a + 'Hand': rot('y', v * 40), z + 'UpperArm': rot('y', v * -76), z + 'LowerArm': rot('y', -v * 6), 'LeftUpperLeg': rot('y', -3), 'RightUpperLeg': rot('y', 3)}


def _hiebe(v):
    """Schlägerei in vier Haltungen: ausholen, zuschlagen, Deckung, getroffen. v dreht links und rechts um."""
    a, z = (('Right', 'Left') if v > 0 else ('Left', 'Right'))
    stand = {a + 'UpperLeg': rot('x', 20, 'y', v * 8), a + 'LowerLeg': rot('x', 16), z + 'UpperLeg': rot('x', -26, 'y', -v * 8), z + 'LowerLeg': rot('x', 26)}
    faust = {z + 'UpperArm': rot('y', -v * 46, 'z', v * 40), z + 'LowerArm': rot('z', v * 118, 'y', -v * 22)}
    deckung = {a + 'UpperArm': rot('y', v * 46, 'z', -v * 40), a + 'LowerArm': rot('z', -v * 118, 'y', v * 22)}
    return {'hieb1_': dict(stand, **faust, **{'Spine': rot('z', -v * 14, 'x', 4), 'Chest': rot('z', -v * 18), 'Head': rot('z', v * 24), a + 'UpperArm': rot('y', -v * 6, 'z', v * 34), a + 'LowerArm': rot('z', -v * 112)}),
            'hieb2_': dict(stand, **faust, **{'Spine': rot('z', v * 16, 'x', 14), 'Chest': rot('z', v * 22, 'x', 6), 'Head': rot('z', -v * 28, 'x', -8), a + 'UpperArm': rot('z', -v * 74, 'y', v * 2), a + 'LowerArm': rot('z', -v * 6)}),
            'hieb3_': dict(stand, **faust, **deckung, Spine=rot('x', 16), Head=rot('x', 10)),
            'hieb4_': dict(stand, **{'Spine': rot('x', -16, 'z', v * 8), 'Chest': rot('x', -14), 'Head': rot('x', -26, 'z', v * 26), a + 'UpperArm': rot('y', v * 6, 'z', -v * 26), a + 'LowerArm': rot('z', -v * 30), z + 'UpperArm': rot('y', v * 10, 'z', v * 18), z + 'LowerArm': rot('z', v * 44)})}


# Wer in der großen Prügelei am Rand mitmischt: Nummern der Menge
SCHLAEGER = (1, 2, 3, 4, 7, 8, 9, 10)


def haltungen(nur=None):
    """menge_lacht1 bis 12, menge_muede1 bis 12 und menge_hieb1_1 bis menge_hieb4_10: dieselben Leute in anderer Haltung, nur in der groben Fassung"""
    groessen = {'gast_01': 1.68, 'gast_05': 1.78, 'gast_09': 1.72, 'gast_15': 1.86, 'gast_19': 1.66, 'gast_22': 1.75, 'gast_03': 1.80, 'gast_06': 1.65, 'gast_08': 1.90, 'gast_16': 1.74, 'gast_17': 1.70, 'gast_23': 1.88}
    for nr, (vorbild, mehr) in enumerate(FANS, 1):
        v = 1 if nr % 3 else -1
        lagen = {'lacht': _zeigt(v, (nr % 5 - 2) * 4), 'muede': _muede(-v, 15 if nr % 2 else -15)}
        if nr in SCHLAEGER:
            lagen.update(_hiebe(v))
        for art, lage in lagen.items():
            if nur and nur not in art:
                continue
            leeren()
            p = vorbild_(vorbild, nr, dict(mehr, becher=0, zeigt=v if art == 'lacht' else 0, klatscht=art == 'muede'))
            name = 'menge_%s%d' % (art, nr)
            b = Fan(p)
            fan(b, p)
            b.formen = {}
            ob = fein.objekt(b, name, weite=.12, kraft=.62, streuung=.05, saat=nr, putzen=True)
            sk = skelett(name + '_skelett', b.sx)
            ob.parent = sk
            ob.modifiers.new('Skelett', 'ARMATURE').object = sk
            pose(sk, lage)
            bpy.context.view_layer.update()
            me = bpy.data.meshes.new_from_object(ob.evaluated_get(bpy.context.evaluated_depsgraph_get()))
            for e in me.vertices:
                e.co *= groessen[vorbild] / b.scheitel
            neu = bpy.data.objects.new(name, me)
            bpy.context.scene.collection.objects.link(neu)
            bpy.data.objects.remove(ob)
            bpy.data.objects.remove(sk)
            neu.name = name
            print('MENGE', name, verringere(neu, HALTUNG))
            exportieren(os.path.join(ZIEL, name + '.glb'))


def baue(nur=None):
    groessen = {'gast_01': 1.68, 'gast_05': 1.78, 'gast_09': 1.72, 'gast_15': 1.86, 'gast_19': 1.66, 'gast_22': 1.75, 'gast_03': 1.80, 'gast_06': 1.65, 'gast_08': 1.90, 'gast_16': 1.74, 'gast_17': 1.70, 'gast_23': 1.88}  # wie Gast.MODELLE
    for nr, (vorbild, mehr) in enumerate(FANS, 1):
        if nur and nr not in nur:
            continue
        leeren()
        p = vorbild_(vorbild, nr, mehr)
        name = 'menge%d' % nr
        b = Fan(p)
        fan(b, p)
        b.formen = {}  # die Menge hat keine Mimik, das spart Speicher
        ob = fein.objekt(b, name, weite=.12, kraft=.62, streuung=.05, saat=nr, putzen=True)
        sk = skelett(name + '_skelett', b.sx)
        ob.parent = sk
        ob.modifiers.new('Skelett', 'ARMATURE').object = sk
        pose(sk, POSEN[vorbild])
        bpy.context.view_layer.update()
        me = bpy.data.meshes.new_from_object(ob.evaluated_get(bpy.context.evaluated_depsgraph_get()))
        k = groessen[vorbild] / b.scheitel
        for v in me.vertices:
            v.co *= k
        neu = bpy.data.objects.new(name, me)
        bpy.context.scene.collection.objects.link(neu)
        bpy.data.objects.remove(ob)
        bpy.data.objects.remove(sk)
        neu.name = name
        print('MENGE', name, vorbild, 'gebaut', sum(len(f) - 2 for f in b.f), 'nah', verringere(neu, NAH))
        exportieren(os.path.join(ZIEL, name + '.glb'))
        # Für die hinteren Reihen reicht ein Viertel der Dreiecke
        neu.name = name + '_fern'
        print('MENGE', name + '_fern', verringere(neu, FERN))
        exportieren(os.path.join(ZIEL, name + '_fern.glb'))
