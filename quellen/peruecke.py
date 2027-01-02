"""Perücke Nr. 7: Udos Vokuhila mit Zettel vom Regal, für den Weg als Udo durch den Backstage.
Maße wie an der stehenden Figur, weit genug für Fistus' eigene Haare darunter.
Aufruf: blender -b --python-exit-code 1 -P peruecke.py -- ZIELORDNER"""
import sys, os, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bau import *
from teile import *

ZIEL = sys.argv[sys.argv.index('--') + 1]
HAAR, HELL = '#c9a45a', '#e2c47e'


def peruecke():
    b = Bau()
    # Haube: vorn kurz über der Stirn, hinten tief im Nacken
    weichform(b, [((0, .020, 1.812), .150, .158, None), ((0, .022, 1.870), .160, .166, None), ((0, .024, 1.935), .146, .152, None),
                  ((0, .022, 1.985), .100, .108, None), ((0, .020, 2.008), .030, .034, None)], HAAR, n=17, stufen=2, rille=.006, nr=1, unten=False)
    # Lange Matte bis auf die Schultern
    weichform(b, [((0, .150, 1.395), .074, .012, None), ((0, .158, 1.460), .118, .026, None), ((0, .146, 1.580), .136, .040, None),
                  ((0, .122, 1.720), .142, .052, None), ((0, .096, 1.850), .138, .062, None)], HAAR, n=11, stufen=2, rille=.006, nr=2)
    for i in range(6):
        bueschel(b, ((i - 2.5) * .038, .158, 1.450), ((i - 2.5) * .12, .30 if i % 2 else .10, -1), .100, .050, .020, HELL if i % 2 else HAAR, None, (0, .18, .05), 2, X, .3, i)
    # Vorn die Bürste, zur Seite geföhnt
    for i in range(7):
        bueschel(b, ((i - 3) * .038, -.118 + abs(i - 3) * .008, 1.850), ((i - 3) * .14 + .25, -.55, .75), .085, .050, .024, HELL if i % 2 else HAAR, None, (.10, .10, -.25), 2, X, .3, 10 + i)
    for i in range(5):
        bueschel(b, ((i - 2) * .050, -.040, 1.955 - abs(i - 2) * .012), ((i - 2) * .25, .20, 1), .060, .050, .024, HAAR if i % 2 else HELL, None, (0, .35, 0), 2, X, .3, 20 + i)
    # Koteletten, auf jeder Seite eine zu breit
    for v in (1, -1):
        bueschel(b, (v * .143, -.040, 1.830), (v * .10, -.08, -1), .135, .050, .018, HAAR, None, (-v * .05, 0, 0), 2, Y, .2, 30 + v)
    # Zettel vom Regal an einem Faden, darauf die Nummer
    m = Vector((.168, .030, 1.760))
    glieder(b, [(.160, .030, 1.835), (.166, .030, 1.805), (.168, .030, 1.784)], [.0016] * 3, Y, '#c4262c', None, 4)
    b.kasten(m, (.044, .003, .052), '#f2efe2', rot=rot('z', 90))
    for v in (1, -1):
        o = m + X * .0022 * v
        strich(b, [o + Vector((0, -v * .012, .015)), o + Vector((0, v * .012, .015)), o + Vector((0, -v * .003, -.018))], .007, X * v, '#1a1a22', None, spitz=False)
    b.objekt('peruecke')


if __name__ == '__main__':
    leeren()
    peruecke()
    exportieren(os.path.join(ZIEL, 'peruecke.glb'))
    print('PERUECKE', sum(len(p.vertices) - 2 for p in bpy.data.objects['peruecke'].data.polygons), 'Dreiecke')
