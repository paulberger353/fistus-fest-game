"""Feinschliff für eckige Figuren: Verborgenes entfernen, Schatten je Fläche einbacken.

Die Helligkeit steht in der Texturkoordinate (Wert, 3), die Vertexfarbe bleibt genau, wie sie ist:
Das Spiel erkennt daran Hemd, Hose und Haut. Die Shader farbe, flecken und menge rechnen sie ein.
"""
import math, random
import bpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree

KENNUNG = 3.0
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
        for q in [p.center] + [p.center.lerp(me.vertices[k].co, .88) for k in p.vertices]:
            treffer = 0
            for r in RICHTUNGEN[::2]:
                d = u * r.x + v * r.y + n * r.z
                _, m, _, weg = baum.ray_cast(q + n * .0012, d, .5)
                treffer += weg is not None and m.dot(d) > 0
            if treffer < 12:
                innen = False
                break
        if not innen:
            bleibt.append(p.index)
    bpy.data.objects.remove(ob)
    bpy.data.meshes.remove(me)
    vorher = dreiecke(b)
    b.f, b.ff, b.fm, b.ft = ([a[i] for i in bleibt] for a in (b.f, b.ff, b.fm, b.ft))
    print('VERBORGEN', name, vorher - dreiecke(b))


def objekt(b, name, weite=.11, kraft=.62, streuung=.055, saat=1, oben=.07, frei=None, putzen=False):
    """Wie b.objekt, dazu je Fläche: Töne nach Richtung, Streuung, Schatten in Achseln, Falten und Fugen."""
    if putzen:
        ohne_verborgene(b, name)
    ob = b.objekt(name)
    me = ob.data
    baum = BVHTree.FromPolygons([v.co for v in me.vertices], [list(p.vertices) for p in me.polygons])
    zufall = random.Random(saat)
    uv = me.uv_layers.new(name='UV')
    for p, t in zip(me.polygons, b.ft):
        n = p.normal
        u = n.orthogonal().normalized()
        v = n.cross(u)
        start = p.center + n * .0012
        dunkel = 0.0
        for r in RICHTUNGEN if not (frei and frei(p.center, b.ff[p.index])) else ():
            weg = baum.ray_cast(start, u * r.x + v * r.y + n * r.z, weite)[3]
            if weg is not None:
                dunkel += 1 - weg / weite * .75
        f = t * (1 - kraft * min(1.0, dunkel / len(RICHTUNGEN) * 1.25)) * (1 + oben * max(-1.0, min(1.0, n.z * .9 - n.y * .35)))
        f *= 1 + zufall.uniform(-streuung, streuung)
        for li in p.loop_indices:
            uv.data[li].uv = (max(.12, min(1.5, f)), 1 - KENNUNG)
    return ob
