"""Körper unter der Kleidung für alle, die sich ausziehen lassen: je Körperbau Rumpf mit Beinen, Arme und Füße als eigene Netze.
Der Körper ist geschlossen und neutral geformt. Die Unterwäsche legt skripte/figuren/entkleidung.gd als enge zweite Schicht darüber.
Aufruf: blender -b --python-exit-code 1 -P quellen/waesche.py -- modelle
Je Körperbau entsteht modelle/waesche_NAME.glb."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kerle import *
from security import PROFIL_FRAU, PROFIL_LANG
from roadies import fass

WEISS = (1.0, 1.0, 1.0, 1.0)
# Halbe Breite, Tiefe vorn und hinten des nackten Beins je Höhe
BEIN = ((.055, (.036, .038, .042)), (.10, (.035, .037, .041)), (.17, (.041, .040, .054)), (.27, (.050, .046, .068)), (.35, (.0535, .050, .072)), (.42, (.050, .052, .062)), (.468, (.0505, .060, .052)), (.505, (.0525, .066, .052)), (.545, (.054, .062, .056)), (.62, (.063, .069, .066)), (.72, (.075, .082, .082)), (.80, (.083, .096, .098)), (.84, (.087, .104, .108)))
# Höhen der Ringe am Rumpf, dicht genug für glatte Säume
RUMPFRINGE = (.955, .985, 1.015, 1.045, 1.08, 1.115, 1.15, 1.185, 1.22, 1.25, 1.28, 1.31, 1.34, 1.37, 1.40, 1.425, 1.45, 1.47, 1.488, 1.505)

g_ = lambda wer, bau, **k: (Gastbau, dict(k, wer=wer, bau=bau, nr=2, name='x', haut='#ffffff', haar='#2d2018'))
k_ = lambda sx, profil, **k: (Kerl, dict(k, sx=sx, profil=profil, nr=2, name='x', haut='#ffffff'))
ARTEN = {
    'm_duenn': g_('m', 'dünn'), 'm_buckel': g_('m', 'dünn', mager=.74, schultern=1.03, buckel=.052), 'm_normal': g_('m', 'normal'), 'm_bauch': g_('m', 'normal', bauch=.5), 'm_dick': g_('m', 'dick'),
    'f_duenn': g_('f', 'dünn'), 'f_normal': g_('f', 'normal'), 'f_dick': g_('f', 'dick'),
    'k_breit': k_(1.38, PROFIL_BREIT, arm=.066, bein=1.10, hals=.070), 'k_fass': k_(1.32, fass(), arm=.064, bein=1.10, hals=.072),
    'k_berg': k_(1.52, PROFIL_BERG, arm=.076, bein=1.20, hals=.084), 'k_lang': k_(1.14, PROFIL_LANG, arm=.056, bein=1.0, hals=.062),
    'k_frau': k_(1.20, PROFIL_FRAU, wer='f', arm=.053, bein=.98, hals=.057),
}


def bauen(klasse, p):
    """Der Baukasten ohne Stofffalten"""
    b = klasse(p)
    b.falte = lambda z, w: 0.0
    b.klasse = fein.HAUT
    return b


def rumpf(b, p):
    dick = b.voll > .6
    m = p.get('bein', {'dünn': .92, 'normal': 1.0, 'dick': 1.14}[b.p['bau']] * (1.02 if b.frau else 1.0))
    bund_ = .915 if dick else .955
    ab, n = len(b.v), 28
    hose(b, WEISS, bund_, m, {1: .070, -1: .070}, ab=-.004, saum=False, falten_=0, form=BEIN, glatt=True)
    # Der Deckel am Bund fällt weg, der Oberkörper schließt an derselben Reihe an
    ring = list(range(ab, ab + n))
    i = next(i for i, f in enumerate(b.f) if f == ring)
    for a in (b.f, b.ff, b.fm, b.ft):
        a.pop(i)
    wi = [j * 360 / n if j <= n / 2 else j * 360 / n - 360 for j in range(n)]
    h = p.get('hals', .053 if b.frau else .060) * (1.06 if dick else .94 if b.p['bau'] == 'dünn' else 1.0)
    reihen, zs = [ring], [bund_]
    for z in [q for q in RUMPFRINGE if q > bund_ + .01]:
        reihen.append([b._punkt(b.auf(z, w, -.004), rumpfgewicht(z)) for w in wi])
        zs.append(z)
    for z, k, g in ((1.522, 1.16, {'UpperChest': .6, 'Neck': .4}), (1.540, 1.03, {'UpperChest': .2, 'Neck': .8}), (1.565, 1.0, 'Neck'), (1.592, 1.0, {'Neck': .4, 'Head': .6}), (1.625, .97, 'Head')):
        reihen.append([b._punkt((math.sin(math.radians(w)) * h * k, .008 - math.cos(math.radians(w)) * h * k * .96, z), g) for w in wi])
        zs.append(z)
    for r in range(len(reihen) - 1):
        for j in range(n):
            k = (j + 1) % n
            viereck(b, [reihen[r][j], reihen[r][k], reihen[r + 1][k], reihen[r + 1][j]], WEISS, 1.0, .015)
    b._flaeche(list(reihen[-1]), WEISS, 'Farbe')
    # Nabel
    if not b.frau or True:
        b.punkt(1.035 if not dick else 1.06, 0, .0075, (.42, .42, .42, 1.0), 6, -.0025)


def arme_(b, p):
    r = p.get('arm', .052 * b.glied)
    for s, v in (('Left', 1), ('Right', -1)):
        nacktarm(b, s, v, r, WEISS, bis=.535)


def fuesse(b, p):
    """Barfuß: Ferse, Spann, Ballen und fünf Zehen"""
    k = 1.10 if isinstance(b, Kerl) and not b.frau else .92 if b.frau else 1.0
    for s, v in (('Left', 1), ('Right', -1)):
        reihen, n = [], 12
        for y, br, h, x in ((.080, .016, .036, 0), (.070, .029, .060, 0), (.046, .036, .086, 0), (.016, .038, .100, 0), (-.014, .039, .090, .001), (-.048, .041, .068, .003), (-.084, .045, .049, .005), (-.114, .046, .036, .006), (-.134, .040, .027, .006)):
            r = []
            for j in range(n):
                w = math.tau * (j + .5) / n
                si, c = math.sin(w), math.cos(w)
                z = .006 + (h - .006) * (.5 + .5 * math.copysign(abs(c) ** .75, c))
                q = Vector((v * (.112 + x) + si * br * k * (1.0 if c < .2 else 1 - .12 * c), .012 + (y - .012) * k, z))
                g = max(0, min(.6, (z - .062) / .05)) if y > -.03 else 0
                r.append(b._punkt(q, {s + 'Foot': 1 - g, s + 'LowerLeg': g} if g > .01 else s + 'Foot'))
            reihen.append(r)
        for r in range(len(reihen) - 1):
            for j in range(n):
                i = (j + 1) % n
                viereck(b, [reihen[r][j], reihen[r][i], reihen[r + 1][i], reihen[r + 1][j]], WEISS, 1.0, .015)
        b._flaeche(list(reihen[0]), WEISS, 'Farbe')
        b._flaeche(list(reihen[-1]), WEISS, 'Farbe')
        for i, (a, y, r) in enumerate(((-.026, -.148, .0165), (-.006, -.150, .0120), (.011, -.145, .0112), (.026, -.137, .0105), (.039, -.126, .0100))):
            b.kugel((v * (.117 + a * k), .012 + (y - .012) * k, .006 + r), r, WEISS, s + 'Foot', 7, 4, skal=(1, 1.45, .95))


if __name__ == '__main__':
    for name, (klasse, p) in ARTEN.items():
        leeren()
        sk = skelett(name, klasse(p).sx)
        for teil, tat in (('rumpf', rumpf), ('arme', arme_), ('fuesse', fuesse)):
            b = bauen(klasse, p)
            tat(b, p)
            if p.get('buckel'):  # Rücken rund, Kopf und Schultern nach vorn, wie in gast()
                for q in b.v:
                    q.y -= p['buckel'] * weich(q.z, ((1.12, 0), (1.45, .55), (1.62, 1.0)))
                    q.z -= p['buckel'] * .4 * weich(q.z, ((1.30, 0), (1.60, 1.0)))
            b.stoffe = [(WEISS, fein.HAUT)]
            ob = fein.objekt(b, teil, weite=.08, kraft=.45, streuung=.025, saat=3)
            ob.parent = sk
            ob.modifiers.new('Skelett', 'ARMATURE').object = sk
            print('KÖRPER', name, teil, fein.dreiecke(b))
        exportieren(os.path.join(ZIEL, 'waesche_%s.glb' % name))
