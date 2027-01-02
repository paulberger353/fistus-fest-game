"""Feinschliff für eckige Figuren: Verborgenes entfernen, Schatten je Fläche einbacken.

Die Helligkeit steht in der Texturkoordinate (Wert, 3), die Vertexfarbe bleibt genau, wie sie ist:
Das Spiel erkennt daran Hemd, Hose und Haut. Die Shader farbe, flecken und menge rechnen sie ein.
"""
import math, random
import bpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree

KENNUNG = 3.0
# Stoffklassen, siehe shader/stoffe.gdshaderinc
STANDARD, METALL, LACK, LEDER, STOFF, HAUT, HOLZ, GLAS, NASS, GUMMI, HAAR, PUTZ = range(12)
GOLD = ('#c9a13b', '#d0a648', '#f0cc70', '#c9a45a', '#d8b04a', '#e0b84a')
RICHTUNGEN = []
for _i in range(28):  # gleichmäßig über die Halbkugel, zur Mitte hin dichter
    _r = math.sqrt((_i + .5) / 28)
    _w = _i * 2.399963
    RICHTUNGEN.append(Vector((_r * math.cos(_w), _r * math.sin(_w), math.sqrt(1 - _r * _r))))


def gleich(a, b):
    return all(abs(x - y) < .004 for x, y in zip(a[:3], b[:3]))


def dreiecke(b):
    return sum(len(f) - 2 for f in b.f)


def ohne_verborgene(b, name):
    """Entfernt Flächen, die ganz im Inneren anderer Teile stecken: Böden von Kästen, Rumpf unter der Jacke, Schädel unter dem Haar."""
    ob = b.objekt(name)
    me = ob.data
    baum = BVHTree.FromPolygons([v.co for v in me.vertices], [list(p.vertices) for p in me.polygons])
    bleibt = []
    for p in me.polygons:
        n = p.normal
        u = n.orthogonal().normalized()
        v = n.cross(u)
        innen = True
        for q in [p.center] + [p.center.lerp(me.vertices[k].co, .84) for k in p.vertices]:
            treffer = 0
            for r in RICHTUNGEN[::2]:
                d = u * r.x + v * r.y + n * r.z
                _, m, _, weg = baum.ray_cast(q + n * .0012, d, .5)
                treffer += weg is not None and m.dot(d) > 0
            if treffer < 11:
                innen = False
                break
        if not innen or all(k in b.sicher for k in p.vertices):
            bleibt.append(p.index)
    bpy.data.objects.remove(ob)
    bpy.data.meshes.remove(me)
    vorher = dreiecke(b)
    b.f, b.ff, b.fm, b.ft = ([a[i] for i in bleibt] for a in (b.f, b.ff, b.fm, b.ft))
    print('VERBORGEN', name, vorher - dreiecke(b))


def _anteil(c):
    s = sum(c[:3]) + 1e-6
    return c[0] / s, c[1] / s


def ist_haut(c, haut, eng=.045):
    if haut is None:
        return False
    a, h = _anteil(c), _anteil(haut)
    hell = sum(c[:3]) / (sum(haut[:3]) + 1e-6)
    return abs(a[0] - h[0]) < eng and abs(a[1] - h[1]) < eng and .32 < hell < 1.9


def klasse(b, idx, mitte, c, gross):
    """Woraus eine Fläche ist, geraten aus Farbe, Knochen und Lage. b.stoffe = [(Farbe, Klasse)] oder b.klasse beim Bauen legt es fest.
    gross: mittlere Fläche des Teils, zu dem sie gehört."""
    from bau import farbe
    for f, k in getattr(b, 'stoffe', ()):
        if gleich(c, farbe(f) if isinstance(f, str) else f):
            return k
    if any(i in b.glas for i in idx):
        return GLAS
    if idx[0] in getattr(b, 'sorte', ()):
        return b.sorte[idx[0]]
    if c[3] < .5:
        return STOFF
    haut = getattr(b, 'haut', None) or getattr(b, 'p', {}).get('haut')
    haut = farbe(haut) if isinstance(haut, str) else haut
    g = b.gew[idx[0]]
    knochen = max(g, key=g.get) if g else ''
    if any(gleich(c, farbe(q)) for q in GOLD) or gross < .0004 and knochen != 'Head' and max(c[:3]) - min(c[:3]) < .06 and .22 < c[1] < .75:
        return METALL
    if knochen == 'Head':
        if ist_haut(c, haut, .07) or c[0] > c[1] * 1.7 and c[0] > .12 and mitte.z < 1.80:
            return HAUT
        if max(c[:3]) < .02 and 1.70 < mitte.z < 1.80 and mitte.y < -.09:
            return GLAS
        return HAAR
    if knochen == 'Neck' or 'Hand' in knochen or 'Arm' in knochen:
        return HAUT if ist_haut(c, haut) else STOFF
    if 'Foot' in knochen or 'Toe' in knochen:
        return HAUT if ist_haut(c, haut, .02) else GUMMI if mitte.z < .025 else LEDER
    return HAUT if ist_haut(c, haut, .015) else STOFF


def kiefer(b):
    """Kinn, Bart und Stoppeln gehen mit, wenn der Mund aufgeht."""
    if not hasattr(b, 'kinn') or not b.formen:
        return
    k, fertig = b.v[b.kinn], set(b.formen['mund_auf'])
    for i, q in enumerate(b.v):
        if i in fertig or b.gew[i].get('Head', 0) < .9 or i in b.glas:
            continue
        tief = min(1.0, (k.z + .010 - q.z) / .022) * max(0.0, 1 - max(0.0, q.y - k.y - .04) / .08)
        if tief > 0 and abs(q.x) < .13:
            b.forme('mund_auf', i, (0, 0, -.022 * tief))


def teilgroesse(b):
    """Je Fläche die mittlere Seitenfläche ihres zusammenhängenden Teils. Kleines Graues ist Metall, ein feines Stück Stoff nicht."""
    chef = list(range(len(b.v)))
    def finde(i):
        while chef[i] != i:
            chef[i] = chef[chef[i]]
            i = chef[i]
        return i
    for f in b.f:
        for i in f[1:]:
            chef[finde(i)] = finde(f[0])
    summe, zahl = {}, {}
    for f in b.f:
        n = Vector()
        for i in range(len(f)):
            n += b.v[f[i]].cross(b.v[f[(i + 1) % len(f)]])
        k = finde(f[0])
        summe[k] = summe.get(k, 0) + n.length / 2
        zahl[k] = zahl.get(k, 0) + 1
    return [summe[finde(f[0])] / min(6, zahl[finde(f[0])]) for f in b.f]


def ohne_doppelte(b):
    """Zusammengefallene Lippen und Zähne ergeben zweimal dieselbe Fläche, damit kommt der Export nicht zurecht."""
    schon, bleibt = set(), []
    for i, f in enumerate(b.f):
        k = frozenset(f)
        if len(k) == len(f) and k not in schon:
            schon.add(k)
            bleibt.append(i)
    b.f, b.ff, b.fm, b.ft = ([a[i] for i in bleibt] for a in (b.f, b.ff, b.fm, b.ft))


def objekt(b, name, weite=.11, kraft=.62, streuung=.055, saat=1, oben=.07, frei=None, putzen=False):
    """Wie b.objekt, dazu je Fläche: Töne nach Richtung, Streuung, Schatten in Achseln, Falten und Fugen."""
    ohne_doppelte(b)
    kiefer(b)
    if putzen:
        ohne_verborgene(b, name)
    ob = b.objekt(name)
    me = ob.data
    # Flaches auf der Haut (Falten, Nähte, Lippen) wirft keinen Schatten, sonst wird die Fläche darunter als Ganzes dunkel
    flach = getattr(b, 'flach', ())
    baum = BVHTree.FromPolygons([v.co for v in me.vertices], [list(p.vertices) for p in me.polygons if not (flach and all(i in flach for i in p.vertices))])
    zufall = random.Random(saat)
    uv = me.uv_layers.new(name='UV')
    gross = teilgroesse(b)
    for p, t in zip(me.polygons, b.ft):
        n = p.normal
        u = n.orthogonal().normalized()
        v = n.cross(u)
        start = p.center + n * .0012
        dunkel = 0.0
        for r in RICHTUNGEN if not (frei and frei(p.center, b.ff[p.index])) else ():
            d = u * r.x + v * r.y + n * r.z
            _, m, _, weg = baum.ray_cast(start, d, weite)
            # Verzogene Vierecke wölben sich über ihre eigene Mitte. Das ist kein Schatten
            if weg is not None and not (weg < .008 and m.dot(d) > 0):
                dunkel += 1 - weg / weite * .75
        f = t * (1 - kraft * min(1.0, dunkel / len(RICHTUNGEN) * 1.25)) * (1 + oben * max(-1.0, min(1.0, n.z * .9 - n.y * .35)))
        f *= 1 + zufall.uniform(-streuung, streuung)
        art = klasse(b, b.f[p.index], p.center, b.ff[p.index], gross[p.index])
        for li in p.loop_indices:
            uv.data[li].uv = (max(.12, min(1.5, f)), 1 - KENNUNG - art)
    return ob
