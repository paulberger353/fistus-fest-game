"""Erzeugt die Hände von Fistus für die Ich-Sicht, je Haltung ein Netz für rechts und links. Aufruf: blender -b --python-exit-code 1 -P haende.py -- ZIELDATEI

Rechte Hand: Handgelenk im Ursprung, Finger nach +Y, Handfläche nach -Z, Daumen nach -X. Links ist gespiegelt.
Im Spiel zeigen die Finger damit nach -Z, die Handfläche nach unten. Form und Haltungen stehen in fistus_hand.py.
Die Netze sind schon für den Shader der Flecken aufbereitet, das Spiel rechnet beim Laden nichts um.
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bau import *
import fistus_teile as ft
import fistus_hand as fh

ZIEL = sys.argv[sys.argv.index('--') + 1]


leeren()
for h in fh.HALTUNG:
    n = ft.Netz()
    fh.hand(n, h)
    print('HAND', h, n.dreiecke(), flush=True)
    art = dict(weite=.034, kraft=.85, streuung=.045, oben=.05, flecken=True)
    n.objekt(h + '_rechts', **art)
    for v in n.v:
        v.x = -v.x
    n.f = [list(reversed(f)) for f in n.f]
    n.objekt(h + '_links', **art)
exportieren(ZIEL)
print('HAENDE', len(fh.HALTUNG))
