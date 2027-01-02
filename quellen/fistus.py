"""Fistus: Körper im zerknitterten Hemd, die Köpfe je Stufe, in Unterwäsche und als Filmfigur (Pflichtenheft, Kapitel 21).

Hemd, Hose und Krawatte behalten genau ihre Farben, daran erkennt sie das Spiel. Falten und Schatten
stehen nur in der Helligkeit. Alles kommt aus denselben Formen:
  fistus_teile.py   Abstandsfelder, Facetten, Nähte, nasser Fleck
  fistus_koerper.py Hemd, Krawatte, Hose, Gürtel, Schuhe, Arme, Hals, Unterwäsche
  fistus_kopf.py    Kopf, Haar und Mimik
  fistus_hand.py    Hände

modelle/fistus.glb schreibt figuren.py --fistus, die Köpfe des Spiels rausch.py, die Hände haende.py.
Hier entstehen die fertig vorbereiteten Netze: blender -b --python-exit-code 1 -P fistus.py -- modelle [stufen] [waesche] [film] [koepfe]
  fistus_stufen.glb   koerper_1 bis _4 und krawatte_1 bis _4, gleich für den Flecken-Shader
  fistus_waesche.glb  waesche_1 (Stufe 1 und 2) und waesche_2 (3 und 4)
  film_fistus.glb     Filmfigur: Hose, Hemd und Krawatte je Stufe, Arme, Hände mit Fingerknochen, Unterwäsche
  film_kopf_1.glb bis _4.glb   ihre Köpfe mit der feinen Mimik, je Stufe eine Datei
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from figuren import *
from teile import *
import fein
import fistus_teile as ft, fistus_koerper as fk, fistus_kopf as fko, fistus_hand as fh

HEMD, HOSE_, TUCH, HAAR = '#ddd6cb', '#2e2c36', '#c2141c', '#4a2f20'
HAUT_ = '#dba583'
MASS = dict(wer='m', bau='normal', haut=HAUT_, haar=HAAR, nr=2, hemd=HEMD, hose=HOSE_, sx=1)
STUFEN = fko.STUFEN


def schrittfrei(m, c):
    """Zwischen den Beinen wird der eingebackene Schatten schwächer, sonst sitzt dort ein schwarzer Keil"""
    return .75 * max(0.0, 1 - abs(m.z - .76) / .13) * (abs(m.x) < .13)


FEIN = dict(weite=.12, kraft=.62, streuung=.045, frei=lambda m, c: abs(m.x) < .05 and .70 < m.z < .80)
BACKEN = dict(weite=.12, kraft=.70, streuung=.045)
KOPFBACKEN = dict(weite=.045, kraft=.70, streuung=.045)


# ---------- Für figuren.py und rausch.py: füllt deren Baukasten ----------
def uebertrage(b, netz):
    """Hängt ein fertiges Netz in einen gewöhnlichen Bau. Die Flächen stimmen schon und dürfen nicht neu gewendet werden."""
    ab = len(b.v)
    b.v += netz.v
    b.gew += netz.gew
    b.f += [[i + ab for i in f] for f in netz.f]
    b.ff += netz.ff
    b.fm += netz.fm
    b.ft += netz.ft
    b.flach = set(getattr(b, 'flach', ())) | {i + ab for i in netz.flach}
    for name, wege in netz.formen.items():
        b.formen.setdefault(name, {}).update({i + ab: w for i, w in wege.items()})
    klassen = {}
    for c, a in zip(netz.ff, netz.fa):
        klassen.setdefault(tuple(c), a)
    b.stoffe = list(getattr(b, 'stoffe', ())) + list(klassen.items())

    def objekt(name, fleck=None):
        me = bpy.data.meshes.new(name)
        me.from_pydata(b.v, [], b.f)
        namen = list(dict.fromkeys(b.fm))
        for n in namen:
            me.materials.append(material(n))
        ca = me.color_attributes.new('Farbe', 'FLOAT_COLOR', 'CORNER')
        for p, m, c in zip(me.polygons, b.fm, b.ff):
            p.material_index = namen.index(m)
            for li in p.loop_indices:
                ca.data[li].color = c
        ob = bpy.data.objects.new(name, me)
        bpy.context.scene.collection.objects.link(ob)
        if b.formen:
            ob.shape_key_add(name='Basis', from_mix=False)
            for n, wege in b.formen.items():
                k = ob.shape_key_add(name=n, from_mix=False)
                k.value = 0.0
                for i, weg in wege.items():
                    k.data[i].co = b.v[i] + weg
        for i, gw in enumerate(b.gew):
            for g, w in gw.items():
                (ob.vertex_groups.get(g) or ob.vertex_groups.new(name=g)).add([i], w, 'REPLACE')
        return ob
    b.objekt = objekt


_UNTEN = {}


def unterteil(fein_):
    """Hose, Gürtel und Schuhe, in jeder Stufe gleich"""
    if fein_ not in _UNTEN:
        n = _UNTEN[fein_] = ft.Netz()
        fk.hose(n, 1, fein_)
        fk.guertel(n, fein_)
        for v in (1, -1):
            fk.schuh(n, v, fein_)
    return _UNTEN[fein_]


def koerper_netz(stufe, fein_=1, krawatte=True):
    n = ft.Netz()
    g = fk.hemd(n, stufe, fein_)
    fk.kragen(n, stufe, fein_)
    if krawatte:
        fk.krawatte(n, g, stufe, fein_)
    fk.arme(n, fein_)
    fk.hals(n, fein_)
    n.nimm(unterteil(fein_))
    n.frei = schrittfrei
    return n


def koerper_fistus(b, p):
    b.p.update(MASS)
    n = koerper_netz(1)
    print('KOERPER', n.dreiecke())
    fko.kopf(n, 0, 1)
    print('GANZ', n.dreiecke())
    uebertrage(b, n)


def kopf_fistus(b, i, einfach=False):
    """Kopf für Stufe i + 1"""
    n = ft.Netz()
    fko.kopf(n, i, 1)
    uebertrage(b, n)
    return b


# ---------- Eigene Dateien ----------
FINGER = [s + f + g for s in ('Left', 'Right') for f in fh.FINGER for g in fh.GLIEDER[f == 'Thumb']]


def handplatz(v):
    """Von der rechten Hand um den Ursprung an ihren Platz bei ausgestreckten Armen, wie Figur.handlage() im Spiel"""
    return lambda p: Vector((v * (.71 + p.y * 1.2), p.x * 1.2, 1.45 + p.z * 1.2))


def filmskelett():
    """Skelett der Spielfigur, dazu Augen und je Fingerglied ein Knochen"""
    sk = skelett('fistus_skelett', 1)
    bpy.context.view_layer.objects.active = sk
    bpy.ops.object.mode_set(mode='EDIT')
    e = sk.data.edit_bones
    for s, v in (('Left', 1), ('Right', -1)):
        setz = handplatz(v)
        for fi in fh.stelle_finger(*fh.FILMHAND, False):
            eltern = s + 'Hand'
            for i in range(3):
                k = e.new(s + fh.FINGER[fi.nr] + fh.GLIEDER[fi.nr == 4][i])
                k.head, k.tail = setz(fi.p[i]), setz(fi.p[i + 1])
                k.parent = e[eltern]
                eltern = k.name
        k = e.new(s + 'Eye')
        # Gemeinsame Mitte aller Stufen, der Augapfel sitzt nur ein paar Millimeter davon entfernt
        k.head = (v * .0525, -.105, 1.752)
        k.tail = (v * .0525, -.135, 1.752)
        k.parent = e['Head']
    bpy.ops.object.mode_set(mode='OBJECT')
    return sk


def haenge_an(ob, sk):
    ob.parent = sk
    m = ob.modifiers.new('Skelett', 'ARMATURE')
    m.object = sk
    return ob


def filmhaende():
    """Beide Hände mit Gewichten je Fingerglied, schon an ihrem Platz"""
    n = ft.Netz()
    for s, v in (('Left', 1), ('Right', -1)):
        h = ft.Netz()
        fh.hand(h, fh.FILMHAND, 2, fh.fingergewichte(s))
        setz = handplatz(v)
        h.v = [setz(q) for q in h.v]
        if v > 0:
            # Links kommt zur Drehung eine Spiegelung dazu
            h.f = [list(reversed(f)) for f in h.f]
        n.nimm(h)
    return n


def stufen():
    leeren()
    sk = skelett('fistus_skelett', 1)
    for s in range(1, 5):
        k = koerper_netz(s, krawatte=False)
        t = ft.Netz()
        fk.krawatte(t, ft.Grund(k), s, 1)
        print('STUFE', s, k.dreiecke(), 'Krawatte', t.dreiecke(), flush=True)
        ob = haenge_an(k.objekt('koerper_%d' % s, saat=s, flecken=True, **BACKEN), sk)
        print('  mit nassem Fleck', len(ob.data.polygons))
        haenge_an(t.objekt('krawatte_%d' % s, saat=s, flecken=True, **BACKEN), sk)


def waesche_netz(nr, fein_, haende=True):
    n = ft.Netz()
    fk.unterwaesche(n, (2, 4)[nr - 1], fein_)
    fk.arme(n, fein_, True)
    fk.hals(n, fein_)
    for v in (1, -1):
        fk.schuh(n, v, fein_, True)
    return n


def waesche():
    leeren()
    sk = skelett('fistus_skelett', 1)
    for nr in (1, 2):
        n = waesche_netz(nr, 1)
        print('WAESCHE', nr, n.dreiecke(), flush=True)
        haenge_an(n.objekt('waesche_%d' % nr, saat=nr, flecken=True, **BACKEN), sk)


def film():
    leeren()
    sk = filmskelett()
    def fertig(n, name, **k):
        print('FILM', name, n.dreiecke(), flush=True)
        haenge_an(n.objekt(name, flecken=True, **dict(BACKEN, **k)), sk)
    for s in range(1, 5):
        n = ft.Netz()
        g = fk.hemd(n, s, 2)
        fk.kragen(n, s, 2)
        t = ft.Netz()
        fk.krawatte(t, g, s, 2)
        unten = unterteil(2)
        unten.frei = schrittfrei
        fertig(n, 'hemd_%d' % s, saat=s, schatten_von=[t])
        fertig(t, 'krawatte_%d' % s, saat=s, schatten_von=[n])
        if s == 1:
            fertig(unten, 'hose')
            n = ft.Netz()
            fk.arme(n, 2)
            fk.hals(n, 2)
            fertig(n, 'arme')
    fertig(filmhaende(), 'haende', weite=.040, kraft=.80, oben=.05)


def filmwaesche():
    leeren()
    sk = filmskelett()
    for nr in (1, 2):
        n = waesche_netz(nr, 2)
        print('FILM waesche', nr, n.dreiecke(), flush=True)
        haenge_an(n.objekt('waesche_%d' % nr, saat=nr, flecken=True, **BACKEN), sk)


def koepfe(ziel):
    for i in range(4):
        leeren()
        sk = filmskelett()
        n = ft.Netz()
        fko.kopf(n, i, 2, augknochen=True, haar=False)
        h = ft.Netz()
        fko.haare(h, i, 2, 'Head', random.Random(40 + i))
        print('FILMKOPF', i + 1, n.dreiecke(), 'Haar', h.dreiecke(), flush=True)
        haenge_an(n.objekt('kopf', saat=i, schatten_von=[h], **KOPFBACKEN), sk)
        haenge_an(h.objekt('haare', saat=i, schatten_von=[n], **KOPFBACKEN), sk)
        exportieren(os.path.join(ziel, 'film_kopf_%d.glb' % (i + 1)))


if __name__ == '__main__':
    was = [a for a in sys.argv[sys.argv.index('--') + 2:] if not a.startswith('--')] or ['stufen', 'waesche', 'film', 'filmwaesche', 'koepfe']
    for name, datei in (('stufen', 'fistus_stufen.glb'), ('waesche', 'fistus_waesche.glb'), ('film', 'film_fistus.glb'), ('filmwaesche', 'film_waesche.glb')):
        if name in was:
            globals()[name]()
            exportieren(os.path.join(ZIEL, datei))
    if 'koepfe' in was:
        koepfe(ZIEL)
