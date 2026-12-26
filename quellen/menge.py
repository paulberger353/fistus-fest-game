"""Dichte Menge: zwölf jubelnde Leute, jeder sieht aus wie der Gast, gegen den er getauscht wird, wenn Fistus nah ist.
Höchstens 1.800 Dreiecke, ein Netz ohne Knochen. Weiße Flächen färbt der Shader menge mit der Hemdfarbe ein."""
from figuren import *
from gesicht import *
import fein

WEISS = '#ffffff'


class Fan(Gastbau):
    def tuch(self, zs, far, ab=0.0, n=12, oben=False):
        """Gitter über den Rumpf. far(z, w, reihe, ecke) -> (Farbe, Ton) oder None"""
        wi = [(i + .5) * 360 / n - 180 for i in range(n)]
        idx = [[self._punkt(self.auf(z, w, ab), rumpfgewicht(z)) for w in wi] for z in zs]
        for i in range(len(zs) - 1):
            for j in range(n):
                k = (j + 1) % n
                w = (j + 1) * 360 / n - 180
                e = far((zs[i] + zs[i + 1]) / 2, (w + 180) % 360 - 180, i, j)
                if e is None:
                    continue
                q = [idx[i][j], idx[i][k], idx[i + 1][k], idx[i + 1][j]]
                for m, d in enumerate(((q[0], q[1], q[2]), (q[0], q[2], q[3])) if (i + j) % 2 else ((q[0], q[1], q[3]), (q[1], q[2], q[3]))):
                    self.t = e[1] * (1.04 if m else .96)
                    self._flaeche(list(d), e[0], 'Farbe')
        self.t = 1.0


def fan(b, p):
    """Kurzfassung des Gastes p"""
    haut, hose, frau = p['haut'], p['hose'], b.frau
    art = p['oberteil']
    muster = {'laengs': lambda z, w, i, j: 1.0 if j % 2 else 1.45, 'quer': lambda z, w, i, j: .85 if i % 2 else 1.5, 'breit': lambda z, w, i, j: 1.5 if 1.18 < z < 1.33 else .9}.get(p.get('muster'), lambda z, w, i, j: 1.0)
    rock = p.get('unterteil', '').startswith('rock')
    # Rumpf
    if art in ('traeger', 'tank', 'bauchfrei'):
        z1 = 1.375 if art != 'tank' else 1.40
        z0 = 1.16 if art == 'bauchfrei' else .93
        b.tuch((z1 - .05, 1.43, 1.475, 1.51), lambda z, w, i, j: (haut, 1.0))
        if art == 'bauchfrei':
            b.tuch((.90, 1.02, 1.17), lambda z, w, i, j: (haut, 1.0))
        b.tuch([z for z in (z0, 1.02, 1.11, 1.20, 1.29, z1) if z >= z0], lambda z, w, i, j: (WEISS, muster(z, w, i, j)), .012)
        for v in (1, -1):
            for w in (40, 140):
                b.t = 1.1
                strich(b, [b.auf(z1 - .01, v * w, .014), b.auf(1.44, v * w, .012), b.auf(1.482, v * (w + (14 if w < 90 else -14)), .014)], .034 if art != 'tank' else .056, (0, -1 if w < 90 else 1, .3), WEISS, 'UpperChest', 1.1, False)
    else:
        saum = .94 if rock else .865
        b.tuch((saum, .95, 1.03, 1.11, 1.19, 1.27, 1.35, 1.43, 1.475, 1.51), lambda z, w, i, j: (WEISS, muster(z, w, i, j) * (.7 if i == 0 else 1)), .008 if rock else .022)
        rohr(b, [((0, .004, 1.488), .092, .086, 'UpperChest'), ((0, .006, 1.524), .078, .074, 'UpperChest')], WEISS, X, Y, 8, (.62,), False)
    if p.get('spruch'):
        b.schrift(p['spruch'][0], 1.235, 0, .056, 11, .014, '#d8d0c4', .028)
    if p.get('aufdruck') == 'geist':
        for dz, br in ((.040, .066), (.010, .100), (-.024, .100)):
            b.t = 1.0
            b.plaettchen([b.auf(1.27 + dz + a, w * br * 290, .046) for a, w in ((-.017, -1), (-.017, 1), (.017, 1), (.017, -1))], (0, -1, 0), '#d8d0c4', rumpfgewicht(1.27))
        for w in (-6, 6):
            b.plaettchen([b.auf(1.285 + a, w + c, .052) for a, c in ((-.012, -2.4), (-.012, 2.4), (.012, 2.4), (.012, -2.4))], (0, -1, 0), '#26262f', rumpfgewicht(1.27))
    # Arme: Ärmel oder Haut, Unterarm, Faust oder Becher
    r = .052 * b.glied * p.get('muskel', 1.0)
    for s, v in (('Left', 1), ('Right', -1)):
        sch, o, u, h = s + 'Shoulder', s + 'UpperArm', s + 'LowerArm', s + 'Hand'
        x = lambda d, z=0: (v * (.19 * b.sx + d), 0, 1.45 + z)
        kein = p['aermel'] == 'kein'
        ab = len(b.v)
        rohr(b, [(x(-.085, -.022), r * .8, r * 1.0, sch), (x(-.035, -.008), r * 1.12, r * 1.32, {sch: .6, o: .4}), (x(.030), r * 1.22, r * 1.38, {sch: .15, o: .85}, .94), (x(.095), r * 1.26, r * 1.30, o), (x(.170), r * (1.10 if kein else 1.34), r * (1.12 if kein else 1.38), o)],
             haut if kein else WEISS, Z, Y, 8, (1.0, 1.06, .97, .9) if not p.get('muster') == 'quer' else (1.5, 1.4, .9, .85), False)
        if not kein:
            knittern(b, ab + 8, .007, 27, lambda q: Vector((q.x, 0, 1.45)))
        rohr(b, [(x(.110), r * 1.0, r * 1.05, o), (x(.265), r * .86, r * .90, {o: .5, u: .5}, .95), (x(.350), r * 1.0, r * 1.04, u, 1.04), (x(.530), r * .66, r * .72, u)], haut, Z, Y, 7, (1.0, 1.06, .95, .9), False)
        gr = .82 if frau else .98
        P = lambda a, y, z: Vector((v * (.19 * b.sx + .52 + a * gr), y * gr, 1.45 + z * gr))
        becher = p['becher'] == v
        rohr(b, [(P(-.01, 0, 0), .030 * gr, .036 * gr, h), (P(.045, 0, 0), .036 * gr, .054 * gr, h), (P(.098, 0, .002), .032 * gr, .058 * gr, h)], haut, Z, Y, 6)
        for i in range(4):
            y = -.044 + i * .0295
            b.t = .95 + .07 * (i % 2)
            if becher:
                b.kasten(P(.040 + i * .024, -.074, .006), (.021 * gr, .070 * gr, .030 * gr), haut, h)
            else:
                b.kasten(P(.112, y, -.012), (.046 * gr, .0265 * gr, .066 * gr), haut, h, spitz=(.8, .95))
        b.t = 1.0
        if p.get('zeigt') == v:
            b.kasten(P(.158, -.030, .010), (.085 * gr, .024 * gr, .026 * gr), haut, h, spitz=(.7, .8))
        b.kasten(P(.066, -.066, -.030), (.070 * gr, .026 * gr, .028 * gr), haut, h, rot=rot('z', v * 16), spitz=(.9, .8))
        if becher:
            A = lambda a, k: (P(a, -.090, -.022), k, k, h)
            rohr(b, [A(-.010, .029), A(.075, .036), A(.118, .040), A(.120, .034, )], p['becherfarbe'], Y, Z, 8, (1.0, .88, 1.12, .95))
            rohr(b, [A(.070, .0372), A(.084, .0384)], '#e8e2d6', Y, Z, 8, None, False)
            rohr(b, [A(.112, .036), A(.130, .030), A(.138, .012)], '#efe6cc', Y, Z, 7)
        elif p.get('armband'):
            rohr(b, [(x(.485), r * .80, r * .86, u), (x(.510), r * .78, r * .84, u)], p['armband'], Z, Y, 7, None, False)
    # Hüfte und Beine
    b.tuch((.82, .87, .955), lambda z, w, i, j: (hose, 1.0), .003, 10)
    if art in ('traeger', 'tank', 'bauchfrei') or rock:
        b.tuch((.918, .958), lambda z, w, i, j: ('#3a2a22' if not rock else ton(hose, .7), 1.0), .016, 10)
    if art in ('traeger', 'tank', 'bauchfrei'):
        b.platte(.938, 0, (.040, .034, .010), farbe('#b8b0a0'), 0, .018)
    m = .95 if frau else 1.0
    kurz = p.get('unterteil') == 'kurz'
    if rock:
        reihen = []
        n = 12
        for z, k in ((.50, 1.62), (.72, 1.32), (.95, 1.0)):
            bb, vo, hi = b.mass(.93)
            reihen.append([b._punkt(Vector((math.sin(math.tau * (i + .5) / n) * (bb + .012) * k * (1 + (.05 if i % 2 else -.05) * (k > 1)), -math.cos(math.tau * (i + .5) / n) * (vo + .012) * k * (1 + (.05 if i % 2 else -.05) * (k > 1)), z)), 'Hips') for i in range(n)])
        for a in range(2):
            for i in range(n):
                b.t = 1.12 if i % 2 else .88
                b._flaeche([reihen[a][i], reihen[a][(i + 1) % n], reihen[a + 1][(i + 1) % n], reihen[a + 1][i]], hose, 'Farbe')
        b.t = 1.0
    for s, v in (('Left', 1), ('Right', -1)):
        o, u, fu = s + 'UpperLeg', s + 'LowerLeg', s + 'Foot'
        x = lambda z, y=.006: (v * (.088 + (.024) * (.93 - z) / .84), y, z)
        ab = len(b.v)
        if rock or kurz:
            rohr(b, [(x(.09), .038, .042, u), (x(.33), .053 * m, .060 * m, u), (x(.47), .050 * m, .056 * m, {o: .3, u: .7}, .95), (x(.70), .072 * m, .080 * m, o)], haut, X, Y, 7, (1.0, .95, .9, 1.05), False)
            rohr(b, [(x(.07), .044, .050, u, .9), (x(.17), .048, .054, u)], '#d8d0c0', X, Y, 7, None, False)
        if not rock:
            rohr(b, ([(x(.665), .094 * m, .102 * m, o, 1.0, ton(hose, 1.4)), (x(.69), .092 * m, .100 * m, o)] if kurz else [(x(.06), .060 * m, .068 * m, u, .75), (x(.10), .058 * m, .066 * m, u, 1.04), (x(.17), .055 * m, .062 * m, u, .94), (x(.33), .062 * m, .072 * m, u), (x(.47), .066 * m, .075 * m, {o: .3, u: .7}, 1.05), (x(.54), .066 * m, .074 * m, {o: .8, u: .2}, .92)])
                 + [(x(.74), .088 * m, .098 * m, o), (x(.92), .080 * m, .102 * m, {o: .4, 'Hips': .6})], hose, X, Y, 7, (1.06, .97, .92, .95, 1.05, 1.0, .98), False)
            knittern(b, ab, .006, 24, lambda q: Vector((x(q.z)[0], 0, q.z)))
        gs = .94 if frau else 1.0
        fx = v * .115
        sch = '#cfc8bc'
        b.loft([((fx, -.045, 0), .050 * gs, .130 * gs, fu, .3, '#eceae4'), ((fx, -.045, .026), .050 * gs, .130 * gs, fu, .3), ((fx, -.030, .062), .045 * gs, .106 * gs, fu, .3), ((fx, .014, .108), .041 * gs, .054 * gs, fu, .3)], sch)
        b.plaettchen([(fx + a * .036 * gs, y, z) for a, y, z in ((-1, -.150 * gs, .048), (1, -.150 * gs, .048), (1, -.110 * gs, .060), (-1, -.110 * gs, .060))], (0, -.3, 1), p['schuhakzent'], fu)
    # Kopf: Mund auf, Augen groß
    f0, f1 = schaedel(b, haut, .97 if frau else 1.0, .90 if frau else 1.0)
    rohr(b, [((0, .012, 1.44), .058, .060, 'UpperChest'), ((0, .008, 1.60), .052, .055, 'Head')], haut, X, Y, 7, (.95, 1.0, .9), False)
    n = p.get('nase', 1.0)
    b.loft([((0, -.110, 1.765), .012, .010, 'Head', 0), ((0, -.106 - .030 * n, 1.688), .020 * n, .024 * n, 'Head', 0), ((0, -.110, 1.670), .017 * n, .012, 'Head', 0)], mischen(haut, '#c8604a', .15))
    for v in (1, -1):
        b.kugel((v * .048, -.101, 1.752), .026, '#efe8dc', 'Head', 7, 4)
        b.plaettchen([(v * .048 + math.cos(a) * .0135, -.1295, 1.753 + math.sin(a) * .0135) for a in (.4, 1.45, 2.5, 3.5, 4.6, 5.6)], (0, -1, 0), '#1c1418', 'Head')
        schale(b, Vector((v * .048, -.101, 1.752)), .026, ((38, 1.14), (100, 1.10)), (mischen(haut, '#6a3a40', .28),), 'Head', -.03, 1.03, 4)
        b.kasten((v * .050, -.118, 1.802), (.062, .020, .014 if frau else .020), p.get('braue', p['haar']), 'Head', rot=rot('y', v * 10), spitz=(.9, .8))
        b.kasten((v * .110, .014, 1.722), (.022, .044, .068), haut, 'Head', rot=rot('z', v * 26), spitz=(.9, .85))
        if p.get('ohrringe'):
            b.ring((v * .124, .008, 1.655), rot('y', 90, 'z', v * 20), .028, .005, p['ohrringe'], 'Head', 6)
    mund(b, haut, 'reden', .036, 1.640, offen=.036, bogen=.006, lippe=mischen(haut, '#a02a3c', .6) if frau else None)
    fanhaar(b, p)
    if p.get('brille') == 'rund':
        for v in (1, -1):
            b.ring((v * .049, -.138, 1.750), rot('x', 90), .034, .005, '#26262f', 'Head', 8)
    if p.get('bart') == 'voll':
        dunkel = mischen(p['haar'], '#000000', .25)
        b.loft([((0, -.034, 1.545), .054, .056, 'Head', .35), ((0, -.020, 1.606), .103, .100, 'Head', .35), ((0, .004, 1.690), .1085, .086, 'Head', .35)], dunkel, oben=False)
        for v in (1, -1):
            b.loft([((v * .004, -.122, 1.662), .010, .014, 'Head', .3), ((v * .050, -.114, 1.652), .010, .012, 'Head', .3)], p['haar'], Z, Y)
    if p.get('bart') == 'kinn':
        b.kasten((0, -.096, 1.578), (.056, .050, .046), p['haar'], 'Head', spitz=(1.15, .9))
    b.scheitel = 1.892


def fanhaar(b, p):
    g, c = 'Head', p['haar']
    hell, dunkel = mischen(c, '#ffffff', .18), mischen(c, '#000000', .30)
    far = (c, hell, dunkel)
    kurz = p['frisur'] in ('hochstehend', 'igel')
    if p['frisur'] in ('geschoren', 'duenn'):
        # Fast kahl: nur ein Schatten auf dem Schädel, dazu ein paar Strähnen
        b.loft([((0, .052, 1.660), .089, .060, g, .3), ((0, .036, 1.735), .110, .088, g, .3), ((0, .022, 1.832), .1125, .107, g, .3), ((0, .014, 1.886), .074, .078, g, .3)], mischen(p['haut'], c, .55))
        n = 5 if p['frisur'] == 'geschoren' else 3
        for i in range(n):
            q = ((.020 + i * .018, -.050 + i * .022, 1.890 - i * .006), (.7, -.2 + i * .15, -.35)) if n == 5 else ((-.040 + i * .036, -.050, 1.888), (.5, 1, .05))
            keil(b, q[0], q[1], .115, .024 if n == 5 else .010, .020 if n == 5 else .010, far[i % 3], g, (0, 0, -.3))
        return
    b.loft([((0, .056, 1.645), .092, .056, g, .3), ((0, .036, 1.730), .1155, .090, g, .3), ((0, .020, 1.832), .115, .110, g, .3), ((0, .014, 1.892), .076, .080, g, .3)], dunkel if kurz else c)
    if kurz:
        for i in range(5):
            for j in range(2):
                keil(b, ((i - 2) * .038, -.070 + j * .060, 1.868), ((i - 2) * .16, -.2 + j * .35, 1), .085 - abs(i - 2) * .008, .022, .026, far[(i + j) % 3], g)
    elif p['frisur'] == 'pony_kurz':
        for i in range(5):
            keil(b, ((i - 2) * .036, -.060, 1.890), ((i - 2) * .05, -1, -.55), .115, .022, .024, far[i % 2], g, (0, .1, -.4))
    elif p['frisur'] in ('seitenscheitel', 'mittelscheitel', 'zurueck'):
        for i in range(5):
            x = (i - 2) * .038
            ri = {'seitenscheitel': (1, -.35 + i * .12, .06), 'mittelscheitel': (.9 if x >= 0 else -.9, -.6, -.55), 'zurueck': (x, 1, .15)}[p['frisur']]
            q = (-.066, -.076 + i * .034, 1.886) if p['frisur'] == 'seitenscheitel' else (x * .5, -.066, 1.890) if p['frisur'] == 'mittelscheitel' else (x, -.090, 1.866)
            keil(b, q, ri, .150, .026, .022, far[i % 3], g, (0, 0, -.35))
        if p['frisur'] == 'zurueck':
            b.loft([((0, .118, 1.800), .034, .026, g, .3), ((0, .142, 1.730), .030, .024, g, .3), ((0, .134, 1.640), .010, .010, g, .3)], c)
    elif p['frisur'] == 'zopf_hoch':
        for i in range(4):
            keil(b, ((i - 1.5) * .040, -.070, 1.886), ((i - 1.5) * .3, -1, -.75), .080, .024, .020, far[i % 2], g)
        rohr(b, [((0, .100, 1.880), .026, .026, g), ((0, .165, 1.885), .046, .040, g), ((0, .200, 1.800), .050, .040, g, .9), ((0, .190, 1.680), .040, .032, g), ((0, .175, 1.560), .010, .008, g)], c, X, Vector((0, .75, .66)).normalized(), 7, (1.0, 1.12, .9))
        b.kasten((0, .108, 1.880), (.062, .022, .062), '#c9465a', g)
    else:
        # lange Haare: hinten eine Fläche aus Strähnen, vorn zwei breite
        for i in range(5):
            x = (i - 2) * .050
            b.t = .92 + .07 * (i % 3)
            b.loft([((x, .098 - abs(x) * .35, 1.830), .034, .022, g, 0), ((x * 1.06, .122 - abs(x) * .4, 1.600), .036, .026, g, 0), ((x * 1.1, .134 - abs(x) * .4, 1.380 + abs(i - 2) * .02), .014, .010, {'UpperChest': .8, g: .2}, 0)], far[i % 2])
        b.t = 1.0
        for v in (1, -1):
            b.loft([((v * .118, -.036, 1.390), .012, .012, 'UpperChest', 0), ((v * .128, -.030, 1.600), .018, .040, g, 0), ((v * .122, -.020, 1.790), .020, .060, g, 0), ((v * .060, -.040, 1.892), .036, .052, g, 0)], hell if v > 0 else c)
        if p['frisur'] == 'pony_lang':
            for i in range(5):
                keil(b, ((i - 2) * .038, -.080, 1.878), ((i - 2) * .06, -.45, -1), .105, .024, .020, far[i % 2], g)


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
        ('gast_03', dict(becher=1, becherfarbe='#3f7d5a')), ('gast_06', dict(becher=0, armband='#c9a45a')), ('gast_08', dict(becher=-1, becherfarbe='#d8b02e')),
        ('gast_16', dict(becher=0, armband='#c8402e')), ('gast_17', dict(becher=0, armband='#e8b83a')), ('gast_23', dict(becher=1, becherfarbe='#2f6fb0')))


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
            p = dict(next(q for q in GAESTE if 'gast_%02d' % q['nr'] == vorbild), schuhakzent=('#b8402e', '#2f6fb0', '#3f7d5a')[nr % 3], **dict(mehr, becher=0, zeigt=v if art == 'lacht' else 0))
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
            grob = ob.modifiers.new('grob', 'DECIMATE')
            grob.ratio = .55
            me = bpy.data.meshes.new_from_object(ob.evaluated_get(bpy.context.evaluated_depsgraph_get()))
            for e in me.vertices:
                e.co *= groessen[vorbild] / b.scheitel
            neu = bpy.data.objects.new(name, me)
            bpy.context.scene.collection.objects.link(neu)
            bpy.data.objects.remove(ob)
            bpy.data.objects.remove(sk)
            neu.name = name
            exportieren(os.path.join(ZIEL, name + '.glb'))
            print('MENGE', name, sum(len(f.vertices) - 2 for f in me.polygons))


def baue():
    groessen = {'gast_01': 1.68, 'gast_05': 1.78, 'gast_09': 1.72, 'gast_15': 1.86, 'gast_19': 1.66, 'gast_22': 1.75, 'gast_03': 1.80, 'gast_06': 1.65, 'gast_08': 1.90, 'gast_16': 1.74, 'gast_17': 1.70, 'gast_23': 1.88}  # wie Gast.MODELLE
    for nr, (vorbild, mehr) in enumerate(FANS, 1):
        leeren()
        p = dict(next(q for q in GAESTE if 'gast_%02d' % q['nr'] == vorbild), schuhakzent=('#b8402e', '#2f6fb0', '#3f7d5a')[nr % 3], **mehr)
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
        exportieren(os.path.join(ZIEL, name + '.glb'))
        # Für die hinteren Reihen reicht ein Drittel der Dreiecke
        grob = neu.modifiers.new('grob', 'DECIMATE')
        grob.ratio = .32
        neu.data = bpy.data.meshes.new_from_object(neu.evaluated_get(bpy.context.evaluated_depsgraph_get()))
        neu.modifiers.clear()
        neu.name = name + '_fern'
        exportieren(os.path.join(ZIEL, name + '_fern.glb'))
        print('MENGE', name + '_fern', sum(len(f.vertices) - 2 for f in neu.data.polygons))
        print('MENGE', name, vorbild, 'Dreiecke', sum(len(f) - 2 for f in b.f))
