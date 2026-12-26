"""Die Breiten: Albrecht und Jannik (kante), dazu das Gerüst für Security (security.py) und Roadies (roadies.py). Alle auf einem Muskelkörper mit eigenem Profil."""
from figuren import *
from gesicht import *


class Kerl(Gastbau):
    """Rumpf aus einem eigenen Profil, darauf ein Relief aus Muskeln oder Falten."""

    def __init__(self, p):
        super().__init__(dict(dict(wer='m', bau='normal', nr=2, haar='#2d2018'), **p))
        self.sx = p['sx']
        self.profil = p['profil']
        self.relief = p.get('relief')
        self.boss = p['name'] in ('albrecht', 'albrecht_riss', 'kante')   # Bosse dürfen 5.000 Dreiecke haben, die übrigen 3.500

    def mass(self, z):
        return weich(z, self.profil)

    def auf(self, z, w, ab=0.0):
        w = (w + 180) % 360 - 180
        return super().auf(z, w, ab + (self.relief(z, w) if self.relief else 0))

    def tuch(self, zs, farbe_, ab=0.0, n=22, ton_=None, nur=None, teilen=True, unten=True):
        """Gitter über den Rumpf. farbe_(z, w) -> Farbe, None lässt die Fläche weg."""
        wi = [(i + .5) * 360 / n - 180 for i in range(n)]
        a = ab if callable(ab) else (lambda z, w: ab)
        idx = [[self._punkt(self.auf(z, w, a(z, w)), rumpfgewicht(z)) for w in wi] for z in zs]
        for i in range(len(zs) - 1):
            for j in range(n):
                k = (j + 1) % n
                z, w = (zs[i] + zs[i + 1]) / 2, (wi[j] + 180 / n + 180) % 360 - 180
                c = farbe_(z, w)
                if c is None:
                    continue
                q = [idx[i][j], idx[i][k], idx[i + 1][k], idx[i + 1][j]]
                t = ton_(z, w) if ton_ else 1.0
                self.t = t
                if teilen and (z > 1.0):
                    if (i + j) % 2:
                        self._flaeche([q[0], q[1], q[2]], c, 'Farbe')
                        self.t = t * .955
                        self._flaeche([q[0], q[2], q[3]], c, 'Farbe')
                    else:
                        self._flaeche([q[0], q[1], q[3]], c, 'Farbe')
                        self.t = t * 1.035
                        self._flaeche([q[1], q[2], q[3]], c, 'Farbe')
                else:
                    self._flaeche(q, c, 'Farbe')
        self.t = .5
        if unten and farbe_(zs[0], 0) is not None:
            self._flaeche(list(reversed(idx[0])), farbe_(zs[0], 0), 'Farbe')
        self.t = 1.0
        return idx


# ---------- Arme und Hände ----------
def muskelarm(b, s, v, r, haut, u_, dick=1.0):
    """Nackter Arm mit Schulterkugel, Bizeps vorn, Trizeps hinten, Adern. Liefert den Ort auf der Haut."""
    sx = .19 * b.sx
    sch, o, u = s + 'Shoulder', s + 'UpperArm', s + 'LowerArm'
    h = {o: .5, u: .5}
    #        d, Dicke, Bizeps (vorn, -y), Trizeps (hinten), z
    stufen = ((-.120, .86, .10, .10, -.030, {sch: .9, 'UpperChest': .1}), (-.075, 1.20, .12, .10, -.012, sch), (-.030, 1.46, .10, .10, .002, {sch: .6, o: .4}), (.015, 1.50, .06, .10, .004, {sch: .2, o: .8}), (.055, 1.30, .06, .16, 0, o),
              (.090, 1.20, .26, .30, 0, o), (.130, 1.20, .36, .26, 0, o), (.170, 1.14, .30, .14, 0, o), (.215, 1.00, .10, .04, 0, {o: .8, u: .2}), (.262, .92, .04, .08, 0, h), (.305, 1.08, .16, .10, 0, u), (.350, 1.16, .20, .12, 0, u),
              (.400, 1.04, .12, .08, 0, u), (.455, .84, .02, .02, 0, u), (.505, .72, 0, 0, 0, u), (.535, .72, 0, 0, 0, u))
    n = 12
    def hf(i, a):
        d, f, bi, tr, z, g = stufen[i]
        y, zz = math.sin(a), math.cos(a)
        k = f * r * dick + r * (bi * max(0, -y) ** 2.2 + tr * max(0, y) ** 2.2) * (1 + .25 * zz)
        return Vector((v * (sx + d), y * k, 1.45 + z + zz * k * .97))
    idx = [[b._punkt(hf(i, math.tau * (j + .5) / n), stufen[i][5]) for j in range(n)] for i in range(len(stufen))]
    for i in range(len(stufen) - 1):
        for j in range(n):
            k = (j + 1) % n
            a = math.tau * (j + 1) / n
            b.t = 1.0 + .06 * math.cos(a) + (.05 if i in (6, 11) else -.10 if i in (4, 8) else 0) + (.03 if (i + j) % 2 else -.03)
            q = [idx[i][j], idx[i][k], idx[i + 1][k], idx[i + 1][j]]
            if 2 <= i <= 11:
                t0 = b.t
                b._flaeche([q[0], q[1], q[2]] if (i + j) % 2 else [q[0], q[1], q[3]], haut, 'Farbe')
                b.t = t0 * .95
                b._flaeche([q[0], q[2], q[3]] if (i + j) % 2 else [q[1], q[2], q[3]], haut, 'Farbe')
            else:
                b._flaeche(q, haut, 'Farbe')
    b.t = 1.0
    b._flaeche(list(idx[0]), haut, 'Farbe')
    b._flaeche(list(idx[-1]), haut, 'Farbe')
    def haut_(d, w, ab=.0015):
        """Punkt auf der Haut: d ab Schulter, w in Grad (0 oben, -90 vorn)"""
        a = math.radians(w)
        i = next((i for i in range(len(stufen) - 1) if stufen[i + 1][0] >= d), len(stufen) - 2)
        t = (d - stufen[i][0]) / (stufen[i + 1][0] - stufen[i][0])
        p = hf(i, a).lerp(hf(i + 1, a), t)
        m = Vector((p.x, 0, 1.45))
        return p + (p - m).normalized() * ab
    # Furchen zwischen Schulter, Bizeps und Trizeps, dazu Adern
    gw = lambda p: o if abs(p.x) < sx + .23 else h if abs(p.x) < sx + .29 else u
    for zug, br, t in (([(.045, -80), (.070, -30), (.060, 20), (.030, 70)], .011, .70), ([(.075, -28), (.130, -22), (.190, -34)], .009, .74), ([(.220, -110), (.232, -70), (.225, -40)], .010, .70), ([(.310, -30), (.370, -26), (.430, -36)], .008, .78)):
        p = [haut_(*q) for q in zug]
        strich(b, p, br, p[1] - Vector((p[1].x, 0, 1.45)), haut, gw(p[1]), t)
    for zug in ([(.080, -66), (.120, -58), (.150, -70), (.195, -60), (.240, -74)], [(.300, -66), (.340, -54), (.390, -64), (.440, -46), (.500, -50)], [(.340, -54), (.380, -30), (.430, -20), (.480, 4)]):
        p = [haut_(q[0], q[1], .003) for q in zug]
        for a, c in zip(p, p[1:]):
            strich(b, [a, c], .0065, a - Vector((a.x, 0, 1.45)), mischen(haut, '#7a5a78', .30), gw(a), 1.10, False)
    return haut_


def stoffarm(b, s, v, r, col, ende, haut=None, weit=1.0, buendchen=None, naht=None):
    """Ärmel bis ende mit Stauchfalten, darunter der nackte Unterarm."""
    sx = .19 * b.sx
    sch, o, u, hd = s + 'Shoulder', s + 'UpperArm', s + 'LowerArm', s + 'Hand'
    x = lambda d, dz=0: (v * (sx + d), 0, 1.45 + dz)
    def g(d):
        return sch if d < -.06 else {sch: .5, o: .5} if d < 0 else o if d < .22 else {o: .5, u: .5} if d < .31 else u if d < .50 else {u: .5, hd: .5}
    ds = [-.115, -.075, -.035, .010, .055] if b.boss else [-.115, -.055, .005, .055]
    d = .095
    while d < ende - .03:
        ds.append(d)
        d += .036 if b.boss else .052
    ds.append(ende)
    ab = len(b.v)
    k = 9 if b.boss else 7
    form = lambda d: weich(d, ((-.115, .82), (-.075, 1.14), (-.035, 1.42), (.010, 1.46), (.06, 1.34), (.13, 1.30), (.27, 1.14), (.36, 1.18), (.50, .98)))
    rohr(b, [(x(d, -.030 if d < -.1 else -.012 if d < -.05 else 0), r * form(d) * weit * (1 + (.06 if i % 2 else -.06) * (d > .05)), r * form(d) * weit * (1.05 + (.06 if i % 2 else -.06) * (d > .05)), g(d), 1.05 if i % 2 else .90) for i, d in enumerate(ds)], col, Z, Y, k, (1.0, 1.05, .96, 1.0, .92, .97))
    knittern(b, ab, .007, 27, lambda p: Vector((p.x, 0, 1.45)))
    f = r * form(ende) * weit
    rohr(b, [(x(ende - .022), f * 1.10, f * 1.14, g(ende - .02)), (x(ende + .006), f * 1.08, f * 1.12, g(ende)), (x(ende + .008), f * .9, f * .94, g(ende), .5)], buendchen or ton(col, .75), Z, Y, k, (1.0, .88), False)
    if haut and ende < .48:
        rohr(b, [(x(ende - .05), r * .98, r * 1.0, g(ende - .05)), (x(max(.262, ende)), r * .92, r * .94, g(.262)), (x(.305), r * 1.06, r * 1.10, u), (x(.350), r * 1.14, r * 1.18, u, .97), (x(.535), r * .70, r * .76, u)],
             haut, Z, Y, 7, (1.0, 1.06, .96, .9, .94, 1.02, .97, 1.06), False)
        for zug in ([(.300, -.55), (.350, -.80), (.410, -.60), (.480, -.75)],):
            strich(b, [Vector((v * (sx + d), math.sin(a) * r * 1.21 * (1.28 - d * .8), 1.45 + math.cos(a) * r * 1.17 * (1.28 - d * .8))) for d, a in zug], .006, (0, -.6, 1), mischen(haut, '#7a5a78', .3), u, 1.05)


def beine(b, col, m=1.0, weit=1.0, stiefel='#3a332e', sohle='#1c1a1c', art='stiefel', akzent=None, taschen=False, knie=None, gr=1.12, senkel='#8a8070'):
    for s, v in (('Left', 1), ('Right', -1)):
        o, u = s + 'UpperLeg', s + 'LowerLeg'
        def x(z, y=0.0):
            t = (.93 - z) / .84
            return (v * (.098 + .016 * t), y, z)
        ab = len(b.v)
        w = weit
        unten = .115 if art == 'stiefel' else .055
        ringe = [(x(unten, .012), .066 * m * w, .074 * m * w, u, .7), (x(unten + .022, .012), .069 * m * w, .078 * m * w, u, 1.05), (x(unten + .060, .012), .061 * m * w, .069 * m * w, u, .84), (x(.215, .013), .067 * m, .077 * m, u, 1.03), (x(.320, .014), .072 * m, .084 * m, u), (x(.410, .008), .067 * m, .076 * m, {o: .1, u: .9}, .84),
                 (x(.455, .002), .074 * m, .084 * m, {o: .25, u: .75}, 1.05), (x(.505), .070 * m, .080 * m, {o: .5, u: .5}, .86), (x(.560), .080 * m, .090 * m, {o: .8, u: .2}, 1.05), (x(.680), .092 * m, .102 * m, o), (x(.790), .098 * m, .112 * m, {o: .85, 'Hips': .15}, 1.02), (x(.870), .094 * m, .112 * m, {o: .6, 'Hips': .4}, .92), (x(.915), .084 * m, .104 * m, {o: .4, 'Hips': .6})]
        rohr(b, ringe if b.boss else [q for i, q in enumerate(ringe) if i not in (3, 9, 10)], col, X, Y, 8 if b.boss else 7, (1.05, .98, .94, .91, .95, 1.06, 1.09, .98), False)
        knittern(b, ab, .0070, 22, lambda p: Vector((x(p.z)[0], 0, p.z)))
        for z, d in ((.535, .02), (.478, -.02)):
            strich(b, [Vector((x(z)[0] - .05 * m, .070 * m, z)), Vector((x(z)[0], .090 * m, z - .010)), Vector((x(z)[0] + .05 * m, .070 * m, z + d))], .012, (0, 1, 0), col, {o: .5, u: .5}, .6)
        for a, c in (((.850, .070), (.780, .020)), ((.815, .074), (.730, .030))):
            strich(b, [Vector((x(a[0])[0] - v * .060 * m, -.100 * m, a[0])), Vector((x(c[0])[0] + v * c[1], -.116 * m, c[0]))], .013, (0, -1, 0), col, o, .62)
        if knie:
            b.kasten((x(.470)[0], -.082 * m, .470), (.090 * m, .016, .110), knie, {o: .35, u: .65}, spitz=(.85, .85))
            strich(b, [(x(.47)[0] - .036, -.093 * m, .470), (x(.47)[0] + .036, -.093 * m, .470)], .012, (0, -1, 0), knie, {o: .35, u: .65}, .6, False)
        if taschen:
            b.kasten((v * (.098 + .012 + .090 * m), .004, .600), (.024, .110, .130), col, o, spitz=(1, .92))
            strich(b, [(v * (.098 + .025 + .090 * m), -.050, .640), (v * (.098 + .025 + .090 * m), .058, .640)], .010, (v, 0, 0), col, o, .5, False)
        schuh(b, v, s + 'Foot', stiefel, sohle, art, gr, 1.05, akzent, senkel, .118)
        if art != 'stiefel':
            rohr(b, [(x(.030, .012), .044, .050, s + 'Foot'), (x(.120, .012), .046, .052, u)], '#8f8a80', X, Y, 8, None, False)


def bund(b, hose, guertel, schnalle='#c9a13b', z0=.945, ab=.004, breit=.044, n=18, gross=1.0):
    """Hüfte der Hose, Gürtel mit Schnalle, Schlaufen, Taschen, Hosenstall."""
    n = n if b.boss else 12
    b.tuch((.825, .86, .895, .93, z0 + .008) if b.boss else (.825, .87, z0 + .008), lambda z, w: farbe(hose), lambda z, w: ab + (-.030 if z < .83 else 0) + (.005 if round(w / 10) % 2 else 0), n, lambda z, w: 1.06 if round(w / 20) % 2 else .90, teilen=False)
    wi = [(i + .5) * 360 / n - 180 for i in range(n)]
    g = [[b._punkt(b.auf(z0, w, a) + Z * dz, 'Hips') for w in wi] for dz, a in ((-.004, ab + .010), (.001, ab + .017), (breit - .003, ab + .017), (breit, ab + .010))]
    for i in range(3):
        for j in range(n):
            b.t = (.8, 1.05 if j % 2 else .92, 1.35)[i]
            b._flaeche([g[i][j], g[i][(j + 1) % n], g[i + 1][(j + 1) % n], g[i + 1][j]], guertel, 'Farbe')
    b.t = 1.0
    m = b.auf(z0, 0, ab + .024) + Z * breit / 2
    k = gross
    for dx, dz, bx, bz in ((0, .020, .066, .009), (0, -.020, .066, .009), (-.029, 0, .009, .040), (.029, 0, .009, .040), (.004, 0, .040, .006))[:5 if b.boss else 4]:
        b.kasten(m + Vector((dx * k, 0, dz * k)), (bx * k, .012, bz * k), schnalle, 'Hips')
    for w in (-48, 48, 180):
        b.kasten(b.auf(z0, w, ab + .020) + Z * breit / 2, (.016, breit * 1.3, .008), hose, 'Hips', rot=b.lage(z0, w))
    strich(b, [b.auf(.930, 3, ab + .007), b.auf(.880, 3, ab + .008), b.auf(.835, 0, ab + .007)], .008, (0, -1, 0), hose, 'Hips', .5)
    for v in (1, -1):
        strich(b, [b.auf(.932, v * 36, ab + .008), b.auf(.892, v * 50, ab + .010), b.auf(.862, v * 64, ab + .010)], .011, (v * .6, -1, 0), hose, 'Hips', .42)
        b.t = .80
        b.platte(.866, v * 148, (.095, .080, .008), farbe(hose), 0, ab + .008)
        b.t = 1.0


def nacken(b, haut, d=1.0, wuelste=0):
    rohr(b, [((0, .016, 1.420), .088 * d, .080 * d, 'UpperChest', .92), ((0, .014, 1.480), .080 * d, .076 * d, {'UpperChest': .6, 'Neck': .4}), ((0, .010, 1.535), .074 * d, .072 * d, 'Neck'), ((0, .008, 1.590), .072 * d, .070 * d, {'Neck': .3, 'Head': .7}), ((0, .006, 1.640), .070 * d, .068 * d, 'Head')],
         haut, X, Y, 9 if b.boss else 8, (.95, 1.05, .9, .98, 1.0, .96, .92, 1.04), False)
    for v in (1, -1):
        strich(b, [(v * .070 * d, -.026 * d, 1.590), (v * .044 * d, -.058 * d, 1.530), (v * .018 * d, -.068 * d, 1.466)], .011, (v * .4, -1, 0), haut, 'Neck', .70)
    for i in range(wuelste if b.boss else 0):
        z = 1.570 + i * .030
        b.t = 1.02 - .05 * i
        b.loft([((-.062, .066 + .004 * i, z), .010, .012, 'Head', .4), ((-.030, .090 + .006 * i, z), .013, .016, 'Head', .4), ((.030, .090 + .006 * i, z), .013, .016, 'Head', .4), ((.062, .066 + .004 * i, z), .010, .012, 'Head', .4)], haut, Z, Y)
    b.t = 1.0


# ---------- Albrecht ----------
def gauss(x, m, s):
    return math.exp(-((x - m) / s) ** 2)


def muskeln(z, w):
    """Brustmuskeln, Rinne, Bauchwölbung, breiter Rücken"""
    s = abs(w)
    h = 0
    h += .030 * gauss(z, 1.375, .060) * gauss(s, 30, 22) - .016 * gauss(z, 1.300, .016) * gauss(s, 28, 26)
    h -= .014 * gauss(s, 0, 7) * gauss(z, 1.36, .09)
    h += .010 * gauss(z, 1.05, .07) * gauss(s, 0, 40)
    for zz in (1.00, 1.09, 1.18):
        h -= .007 * gauss(z, zz, .012) * gauss(s, 14, 16)
    h += .016 * gauss(z, 1.34, .10) * gauss(s, 140, 24) - .018 * gauss(s, 180, 9) * gauss(z, 1.28, .16)
    return h


def zerrissen(b, haut, tank):
    """Fetzen vor dem Bauch, darüber das Tattoo „Mutti" mit Herz und zwei Schwalben, dazu Tränenbäche."""
    blau, rot_ = '#2f4a72', '#a8323a'
    # Abgerissene Lappen klappen nach vorn über den Bund
    for w, br, lang in ((-62, 13, .13), (-38, 15, .19), (-12, 12, .11), (14, 16, .21), (40, 13, .15), (64, 12, .18)):
        oben = [b.auf(1.075, w + v * br, .020) for v in (-1, 1)]
        mitte = [b.auf(1.075 - lang * .5, w + v * br * .8, .052) for v in (-1, 1)]
        spitze = b.auf(1.075 - lang, w + br * .3, .040)
        n = b.lage(1.07, w) @ Z
        for f, t in (((oben[0], oben[1], mitte[1], mitte[0]), 1.1), ((mitte[0], mitte[1], spitze), .82)):
            b.t = t
            b.plaettchen(f, n, tank, rumpfgewicht(1.05))
    # Der Träger hängt lose über die Brust
    b.t = 1.0
    b.band([(1.478, 148, .016), (1.500, 96, .020), (1.470, 62, .020), (1.40, 58, .024), (1.33, 62, .030)], .040, .007, ton(tank, 1.25))
    # MUTTI quer über die Brust, darunter ein Herz
    b.schrift('MUTTI', 1.392, 0, .078, 15.5, .0150, blau, .006, luecke=.42)
    for col, k, ab in ((blau, 1.0, .004), (rot_, .70, .0062)):
        herz = [(1.262 + dz * k, dw * k) for dz, dw in ((.024, 0), (.040, 7), (.036, 13), (.014, 15), (-.014, 8), (-.036, 0), (-.014, -8), (.014, -15), (.036, -13), (.040, -7))]
        m = b.auf(1.264, 0, ab + .001)
        q = [b.auf(z, w, ab) for z, w in herz]
        for i in range(len(q)):
            b.plaettchen([m, q[i], q[(i + 1) % len(q)]], (0, -1, 0), col, rumpfgewicht(1.26))
    for v in (1, -1):
        for zug in ([(1.300, v * 27), (1.318, v * 34), (1.300, v * 42), (1.322, v * 50)], [(1.300, v * 42), (1.284, v * 47)], [(1.300, v * 27), (1.288, v * 23)]):
            strich(b, [b.auf(z, w, .004) for z, w in zug], .009, b.lage(1.30, v * 38) @ Z, blau, rumpfgewicht(1.30), 1.0, False)
    # Tränen: aus den Augen über die Backen bis zum Kinn
    wasser = '#84defd'
    for v in (1, -1):
        b.t = 1.25
        strich(b, [(v * .046, -.128, 1.742), (v * .052, -.131, 1.700), (v * .055, -.124, 1.660), (v * .050, -.117, 1.615), (v * .044, -.108, 1.585)], .022, (0, -1, 0), wasser, 'Head', 1.25, False)
        strich(b, [(v * .066, -.122, 1.738), (v * .074, -.118, 1.700), (v * .078, -.110, 1.665)], .012, (v * .3, -1, 0), wasser, 'Head', 1.1, False)
        b.t = 1.0
        b.kugel((v * .044, -.112, 1.574), .014, wasser, 'Head', 6, 4)


def albrecht(b, p):
    haut, tank, hose_, riss = p['haut'], p['hemd'], p['hose'], p.get('riss')
    bund(b, hose_, '#3a2a22', '#d0a648', .950, .004, .050, 20, 1.25)
    beine(b, hose_, 1.22, 1.0, '#4a4038', '#26222a', 'stiefel', gr=1.24, taschen=False)
    # Oberkörper: Tanktop mit weiten Armlöchern, sonst Haut
    def stoff_(z, w):
        s = abs(w)
        if z < 1.24:
            return True
        vorn = z < 1.395 - .10 * max(0, 1 - s / 34) ** .7 + .0 and s < 74 - (z - 1.24) * 190
        hinten = s > 112 + (z - 1.24) * 90 and z < 1.40
        traeger = 25 < s < 50 or 138 < s < 160
        if riss:
            # Vorn hängen nur noch Fetzen am Bund, hinten hält der Stoff, ein Träger baumelt noch
            fetzen = z < 1.075 + .055 * dreieckig(w * .037 + .3) + .035 * dreieckig(w * .011)
            return s > 78 + 14 * dreieckig(z * 9) and (hinten or z < 1.24) or s <= 100 and fetzen or z < 1.48 and 138 < s < 160
        return vorn or hinten or z < 1.48 and traeger
    zs = (.965, 1.00, 1.04, 1.085, 1.13, 1.175, 1.22, 1.265, 1.30, 1.335, 1.37, 1.405, 1.44, 1.475, 1.51)
    b.tuch(zs, lambda z, w: farbe(haut) if z > 1.22 and not (stoff_(z, w) and stoff_(z, w + 14) and stoff_(z, w - 14) and stoff_(z + .04, w)) else None, 0, 24, lambda z, w: .78 if abs(w) < 6 and z > 1.30 else .84 if 1.28 < z < 1.31 and abs(w) < 60 else 1.0)
    falten_ = lambda z, w: .011 + .007 * dreieckig(z * 11 + abs(w) * .022) * (1 if z < 1.25 else .4)
    b.tuch(zs, lambda z, w: farbe(tank) if stoff_(z, w) else None, falten_, 24, lambda z, w: (1.16 if dreieckig(z * 11 + abs(w) * .022) > 0 else .86) * (.72 if 1.24 < z < 1.30 and abs(w) < 55 else 1), unten=False)
    if riss:
        zerrissen(b, haut, tank)
    else:
        # Säume an Hals und Armloch, Schweiß auf der Brust, ein Loch am Bauch
        for v in (1, -1):
            b.band([(1.295, v * 3, .016), (1.33, v * 14, .017), (1.38, v * 21, .017), (1.44, v * 24, .016), (1.478, v * 30, .014)], .012, .005, ton(tank, 1.7))
            b.band([(1.250, v * 78, .016), (1.30, v * 63, .017), (1.36, v * 54, .017), (1.42, v * 51, .016), (1.478, v * 52, .014)], .012, .005, ton(tank, 1.7))
        b.band([(1.292, w, .017) for w in (-4, 4)], .012, .005, ton(tank, 1.7))
        for z, w, r in ((1.18, 0, .040), (1.13, -9, .026), (1.215, 9, .024)):
            b.plaettchen([b.auf(z + r * math.sin(a) * .9, w + r * math.cos(a) * 230, .021) for a in (.2, 1.2, 2.2, 3.3, 4.2, 5.2)], (0, -1, 0), ton(tank, .62), rumpfgewicht(z))
        b.plaettchen([b.auf(1.075 + dz, 26 + dw, .021) for dz, dw in ((-.016, -3), (-.010, 4), (.014, 5), (.020, -1), (.004, -6))], (.4, -1, 0), haut, rumpfgewicht(1.075))
    # Brusthaar, Narbe
    random.seed(3)
    for i in range(12):
        z, w = random.uniform(1.31, 1.42), random.uniform(-15, 15)
        q = b.auf(z, w, .001)
        if not stoff_(z, w):
            strich(b, [q, q + Vector((random.uniform(-.01, .01), -.006, -.020))], .005, (0, -1, 0), '#3a2a22', rumpfgewicht(z))
    # Kapuzenmuskel vom Hals zur Schulter
    for v in (1, -1):
        b.loft([((v * .040, .034, 1.590), .040, .046, {'Neck': .7, 'Head': .3}, .5), ((v * .085, .030, 1.535), .044, .062, {'UpperChest': .6, 'Neck': .4}, .5), ((v * .160, .022, 1.500), .044, .078, 'UpperChest', .5), ((v * .240, .012, 1.480), .040, .074, {'UpperChest': .5, ('Left' if v > 0 else 'Right') + 'Shoulder': .5}, .5)],
               haut, Vector((v * .55, 0, .83)).normalized(), Y)
        strich(b, [(v * .020, -.106, 1.488), (v * .110, -.112, 1.492), (v * .200, -.090, 1.500)], .014, (0, -1, .5), haut, 'UpperChest', .74)
    for s, v in (('Left', 1), ('Right', -1)):
        ort = muskelarm(b, s, v, .088, haut, p)
        pranke(b, v, v * (.19 * b.sx + .52), s + 'Hand', haut, 'faust', 1.42, ringe_=(1, 2) if v > 0 else None)
        blau = '#2f4a72'
        o = s + 'UpperArm'
        def zug(pts, br, t=1.0, col=blau):
            p_ = [ort(d, w, .0035) for d, w in pts]
            for a, c in zip(p_, p_[1:]):
                m = (a + c) / 2
                strich(b, [a, c], br, m - Vector((m.x, 0, 1.45)), col, o, t, False)
        if v > 0:
            # Herz mit Dolch und Spruchband auf dem linken Oberarm
            for col, k in ((blau, 1.0), ('#a8323a', .72)):
                pts = [(.112 + dz * k, -28 + dw * k) for dz, dw in ((.052, 0), (.014, 25), (-.014, 26), (-.026, 13), (-.012, 0), (-.026, -13), (-.014, -26), (.014, -25))]
                m = ort(.112, -28, .0045 if k == 1 else .006)
                q = [ort(d, w, .0040 if k == 1 else .0058) for d, w in pts]
                for i in range(8):
                    b.plaettchen([m, q[i], q[(i + 1) % 8]], m - Vector((m.x, 0, 1.45)), col, o)
            zug([(.060, -28), (.185, -28)], .012)
            zug([(.078, -48), (.078, -8)], .012)
            b.t = 1.0
            q = [ort(d, w, .0085) for d, w in ((.104, -66), (.104, -28), (.104, 10), (.124, 12), (.124, -28), (.124, -68))]
            for f in ((q[0], q[1], q[4], q[5]), (q[1], q[2], q[3], q[4])):
                b.plaettchen(f, (f[0] + f[2]) / 2 - Vector((f[0].x, 0, 1.45)), '#d8cfae', o)
            for w in (-54, -44, -34, -22, -12, -2):
                p_ = [ort(d, w + 2 * (d > .115), .0100) for d in (.108, .120)]
                strich(b, p_, .006, p_[0] - Vector((p_[0].x, 0, 1.45)), blau, o, 1, False)
        else:
            # Stacheldraht um den rechten Oberarm, Flammen darunter
            for i in range(14):
                w = i * 360 / 14
                zug([(.150 + .008 * (i % 2), w), (.150 + .008 * ((i + 1) % 2), w + 360 / 14)], .0075)
                if i % 2:
                    zug([(.138, w + 6), (.170, w - 6)], .006)
            for i in range(7):
                w = -112 + i * 26
                q = [ort(d, w + dw, .004) for d, dw in ((.128, -11), (.080 + .016 * (i % 2), 3), (.128, 11))]
                b.plaettchen(q, q[0] - Vector((q[0].x, 0, 1.45)), blau, o)
        # Lederarmband mit Nieten
        u = s + 'LowerArm'
        x = v * (.19 * b.sx + .490)
        if v < 0:
            rohr(b, [((x - .024, 0, 1.45), .072, .076, u), ((x + .024, 0, 1.45), .068, .072, u)], '#3a2c28', Z, Y, 10)
            for i in range(8):
                a = math.tau * i / 8
                b.zacke((x, math.sin(a) * .072, 1.45 + math.cos(a) * .068), (0, math.sin(a), math.cos(a)), .010, .016, '#b8bcc6', u, 4)
    # Kopf
    ab = len(b.v)
    nacken(b, haut, 1.36, 3)
    schatten = mischen(haut, '#5a4a48', .30)
    f0, f1 = schaedel(b, haut, 1.0, 1.10, schatten, 1.66, kiefer_tief=.010)
    nase(b, haut, 1.18, mischen(haut, '#b0503e', .25), .007)
    blick(b, haut, .0215, '#ece2d4', '#4a3020', (0, 1), 14, -20, 0, '#3a2a22', 24, -.004, .026, mischen(haut, '#6a3a40', .35))
    b.t = 1.06
    b.kasten((0, -.112, 1.790), (.170, .028, .022), haut, 'Head', rot=rot('x', 16), spitz=(.9, .7))
    b.t = 1.0
    mund(b, haut, 'grimmig', .050, 1.638, '#e2d4a8', -.119)
    for v in (1, -1):
        strich(b, [(v * .008, -.123, 1.806), (v * .012, -.127, 1.776)], .007, (0, -1, 0), haut, 'Head', .55)
        ohr(b, v, (v * .103, .016, 1.722), .070, haut, 'Head', .22, 1.0)
    for z, w in ((1.822, .060), (1.838, .050), (1.852, .036)):
        strich(b, [(-w, -.100 - (1.86 - z) * .25 + w * .22, z), (-w * .3, -.111 - (1.86 - z) * .1, z + .004), (w * .3, -.111 - (1.86 - z) * .1, z + .004), (w, -.100 - (1.86 - z) * .25 + w * .22, z)], .0075, (0, -1, .3), haut, 'Head', .70)
    b.ring((.121, .012, 1.690), rot('y', 90, 'z', 20), .013, .0035, '#d0a648', 'Head', 6)
    # Narbe über Braue und Glatze, Glanz auf der Glatze
    strich(b, [(-.068, -.106, 1.772), (-.074, -.100, 1.810), (-.066, -.088, 1.846)], .008, (-.3, -1, .2), mischen(haut, '#f0c8b8', .5), 'Head', 1.1)
    for q in ((-.075, -.105, 1.792), (-.076, -.100, 1.824)):
        strich(b, [Vector(q) + Vector((-.010, 0, 0)), Vector(q) + Vector((.012, -.003, .004))], .004, (-.3, -1, .2), '#8a4a40', 'Head')
    stoppeln(b, f0, f1, 70, '#4a3630', 4, 1.668, (.060, 1.612, 1.650), 1.2)
    kopfmass(b, ab, 1.02)


def dreieckig(x):
    x = x % 1.0
    return 4 * abs(x - .5) - 1


# ---------- Hemdträger: Jannik, Security, Roadies ----------
def hemdfalten(z, w):
    s = abs(w)
    h = .010 * gauss(z, 1.37, .06) * gauss(s, 30, 24)
    for w0, w1, k in ((82, 26, .013), (100, 60, .012), (108, 150, .012)):
        t = max(0, min(1, (1.40 - z) / .40))
        h += k * gauss(s, w0 + (w1 - w0) * t, 9) * math.sin(math.pi * min(1, t * 1.1 + .12))
    return h + .006 * dreieckig(z * 9 + w * .011) * gauss(z, 1.08, .10)


def shirt(b, col, saum, ab=.0, zs=None, farbe_=None, kragen=True, kante=.75):
    zs = zs or [saum, saum + .035, *[z for z in (1.05, 1.11, 1.17, 1.235, 1.30, 1.36, 1.43, 1.51) if z > saum + .06]]
    b.tuch(zs, farbe_ or (lambda z, w: col), ab, 20 if b.boss else 16, lambda z, w: (.80 if z < saum + .03 else 1.0) * (1 + 5 * (b.relief(z, w + 6) - b.relief(z, w - 6)) * (1 if w > 0 else -1)))
    if kragen:
        b.t = kante
        rohr(b, [((0, .006, 1.484), .112, .098, 'UpperChest'), ((0, .008, 1.516), .104, .092, 'UpperChest'), ((0, .010, 1.522), .092, .082, 'UpperChest', .6)], col, X, Y, 9, None, False)
        b.t = 1.0


def ohrhoerer(b, seite=1):
    g = 'Head'
    v = seite
    b.kasten((v * .121, .000, 1.722), (.016, .018, .022), '#1c1c22', g)
    b.kasten((v * .130, -.004, 1.722), (.006, .010, .010), '#8a929c', g)
    p = [(.124, .012, 1.712), (.118, .036, 1.676), (.106, .046, 1.640), (.094, .052, 1.604), (.092, .060, 1.566), (.092, .066, 1.530)]
    for i, (a, c) in enumerate(zip(p, p[1:])):
        gw = g if i < 3 else {'Neck': .6, 'UpperChest': .4} if i == 3 else 'UpperChest'
        a, c = Vector((v * a[0], a[1], a[2])), Vector((v * c[0], c[1], c[2]))
        d = (c - a).normalized()
        q = d.orthogonal().normalized()
        b.loft([(a, .006, .006, gw), (c - d * .004, .006, .006, gw)], '#d8d4cc' if i % 2 else '#a8a49c', q, d.cross(q), 0, unten=False, oben=False)


def funkgeraet(b, w=-62, z=.955, g='Hips'):
    m = b.auf(z, w, .042)
    R = b.lage(z, w)
    b.kasten(m, (.052, .100, .030), '#30323c', g, rot=R)
    b.kasten(m + R @ Vector((0, .020, .017)), (.036, .030, .004), '#58c0a0', g, rot=R)
    b.kasten(m + R @ Vector((0, -.022, .017)), (.036, .030, .004), '#1c1c22', g, rot=R)
    b.kasten(m + R @ Vector((-.016, .085, 0)), (.010, .075, .010), '#1c1c22', g, rot=R)
    b.kasten(m + R @ Vector((.014, .056, 0)), (.014, .012, .014), '#c8402e', g, rot=R)


def jannik(b, p):
    """Türsteher: offene Bomberjacke über hellem Shirt, Goldkette, kleiner Kopf."""
    haut, jacke, hose_ = p['haut'], farbe(p['hemd']), p['hose']
    bund(b, hose_, '#4a3a34', '#d0a648', .945, .004, .044, 18)
    beine(b, hose_, 1.16, 1.0, '#e0dcd2', '#c8402e', 'turn', akzent='#c8402e', gr=1.18, senkel='#f2efe8')
    shirt(b, farbe('#8a8c98'), .965, .002, farbe_=lambda z, w: farbe('#8a8c98') if abs(w) < 50 else None)
    # Jacke: Schale mit Öffnung vorn, Bündchen unten, Kragen, Reißverschluss
    offen = lambda z: 11 + 20 * max(0, (z - 1.05) / .45)
    zs = (.905, .945, .960, 1.02, 1.08, 1.14, 1.20, 1.26, 1.32, 1.38, 1.44, 1.50)
    dick = lambda z, w: (.016 if z < .95 else weich(z, ((.95, .026), (1.02, .064), (1.25, .048), (1.42, .026), (1.5, .018)))) + (.008 * dreieckig(z * 10 + abs(w) * .02) if z > .97 else 0)
    n = 22
    b.tuch(zs, lambda z, w: None if abs(w) < offen(z) else ton(jacke, 1.5 if round(w / 8.2) % 2 else 1.1) if z < .955 else jacke, dick, n, lambda z, w: 1.10 if dreieckig(z * 10 + abs(w) * .02) > 0 else .86, unten=False)
    for v in (1, -1):
        pts = [(z, v * (offen(z) + 3), dick(z, 14) + .002) for z in (.910, .955, 1.01, 1.08, 1.16, 1.24, 1.32, 1.40, 1.46)]
        b.band(pts, .038, .006, ton(jacke, 1.45))
        b.band([(z, w - v * 3.5, a + .004) for z, w, a in pts], .009, .006, farbe('#c9ced6'))
        for z in (1.03, 1.13, 1.23, 1.33):
            strich(b, [b.auf(z, v * (offen(z) + 9), dick(z, 20) + .004), b.auf(z - .02, v * 52, dick(z, 50) + .004), b.auf(z - .006, v * 78, dick(z, 78) + .004)], .010, (v * .5, -1, 0), jacke, rumpfgewicht(z), .55)
        strich(b, [b.auf(1.10, v * 44, dick(1.1, 44) + .007), b.auf(1.03, v * 56, dick(1.03, 56) + .007)], .012, (v * .6, -1, 0), '#c9ced6', rumpfgewicht(1.06), 1, False)
        # Kragen aus geripptem Strick
        for i in range(6):
            w = v * (40 + i * 26)
            q = Vector((math.sin(math.radians(w)) * .124, .012 - math.cos(math.radians(w)) * .110, 1.512))
            b.t = 1.0 if i % 2 else .8
            b.kasten(q, (.058, .026, .058), ton(jacke, 1.35), 'UpperChest', rot=rot('x', -8, 'z', w), spitz=(.88, .8))
        b.t = 1.0
    # Goldkette und Aufnäher
    for i in range(-6, 7):
        w = i * 7.5
        z = 1.335 + .13 * (abs(i) / 6) ** 1.3
        b.kasten(b.auf(z, w, .012), (.024, .016, .012), '#f0c24a' if i % 2 else '#c9922e', rumpfgewicht(z), rot=b.lage(z, w) @ rot('z', -40 if i < 0 else 40 if i > 0 else 0))
    b.platte(1.325, 52, (.070, .046, .008), farbe('#d8b02e'), 0, dick(1.325, 52) + .006)
    b.schrift('CREW', 1.325, 52, .022, 4.0, .006, '#26262f', dick(1.325, 52) + .013)
    b.schrift('T', 1.32, 180, .15, 26, .030, '#d8b02e', dick(1.32, 180) + .010)
    b.ring(b.auf(1.32, 180, dick(1.32, 180) + .008), b.lage(1.32, 180), .105, .008, '#d8b02e', rumpfgewicht(1.32), 12)
    funkgeraet(b, -70, .925)
    for s, v in (('Left', 1), ('Right', -1)):
        stoffarm(b, s, v, .078, jacke, .505, None, 1.12, ton(jacke, 1.45))
        pranke(b, v, v * (.19 * b.sx + .52), s + 'Hand', haut, 'faust', 1.34, ringe_=(1, 3) if v < 0 else None)
        x = v * (.19 * b.sx + .14)
        if v > 0:
            # Tasche mit Reißverschluss am Ärmel
            b.kasten((x, -.088, 1.500), (.085, .020, .060), ton(jacke, 1.3), s + 'UpperArm', rot=rot('x', -34))
            b.kasten((x, -.100, 1.508), (.070, .010, .007), '#c9ced6', s + 'UpperArm', rot=rot('x', -34))
    ab = len(b.v)
    nacken(b, haut, 1.16, 2)
    f0, f1 = schaedel(b, haut, 1.0, 1.10, mischen(haut, '#4a3a38', .26), 1.66)
    nase(b, haut, 1.20, None, -.006)
    blick(b, haut, .0225, '#eee6da', '#3a4a5a', (0, 0), 12, -22, 0, p['haar'], 16, -.004, .024)
    mund(b, haut, 'reden', .048, 1.636)
    for v in (1, -1):
        ohr(b, v, (v * .103, .016, 1.725), .078, haut, 'Head', .34)
    ohrhoerer(b, -1)
    haar, hell, dunkel = p['haar'], mischen(p['haar'], '#ffffff', .16), mischen(p['haar'], '#000000', .35)
    # Seiten kurz, oben nach hinten gegelt, kurzer Zopf
    b.loft([((0, .050, 1.660), .088, .062, 'Head', .3), ((0, .036, 1.720), .108, .084, 'Head', .3), ((0, .030, 1.780), .1125, .092, 'Head', .3), ((0, .022, 1.836), .110, .104, 'Head', .3), ((0, .014, 1.876), .092, .092, 'Head', .3)], mischen(haut, haar, .75))
    for i in range(6):
        keil(b, ((i - 2.5) * .030, -.082 + abs(i - 2.5) * .008, 1.868 - abs(i - 2.5) * .004), ((i - 2.5) * .03, 1, .32), .150, .020, .024, (haar, hell, dunkel)[i % 3], 'Head', (0, 0, -.12))
        keil(b, ((i - 2.5) * .032, .020, 1.892 - abs(i - 2.5) * .006), ((i - 2.5) * -.05, 1, -.18), .110, .021, .022, (hell, dunkel, haar)[i % 3], 'Head', (0, 0, -.2))
    b.kasten((0, .124, 1.846), (.034, .026, .034), '#c8402e', 'Head')
    keil(b, (0, .132, 1.846), (0, 1, -.5), .100, .024, .026, haar, 'Head', (0, -.1, -.6))
    # Ziegenbart, Narbe
    keil(b, (0, -.104, 1.586), (0, -.25, -1), .052, .024, .022, haar, 'Head')
    for v in (1, -1):
        b.loft([((v * .004, -.121, 1.657), .010, .010, 'Head', .3), ((v * .036, -.117, 1.648), .010, .009, 'Head', .3), ((v * .054, -.106, 1.612), .008, .008, 'Head', .3)], haar, Z, Y)
    stoppeln(b, f0, f1, 40, haar, 5)
    kopfmass(b, ab, 1.0)


PROFIL_BERG = ((.80, (.185, .140, .150)), (.93, (.205, .175, .152)), (1.05, (.222, .205, .152)), (1.17, (.248, .205, .166)), (1.29, (.284, .205, .184)), (1.38, (.300, .196, .190)), (1.44, (.290, .160, .176)), (1.48, (.230, .118, .140)), (1.51, (.150, .096, .110)))
PROFIL_FASS = ((.80, (.172, .128, .138)), (.90, (.180, .140, .142)), (.95, (.206, .200, .146)), (1.02, (.226, .246, .150)), (1.10, (.232, .258, .150)), (1.19, (.226, .230, .146)), (1.29, (.226, .186, .144)), (1.38, (.232, .150, .144)), (1.45, (.208, .112, .126)), (1.485, (.155, .092, .104)), (1.51, (.108, .080, .088)))
PROFIL_BREIT = ((.80, (.166, .124, .134)), (.93, (.176, .140, .134)), (1.05, (.180, .146, .130)), (1.18, (.204, .154, .138)), (1.31, (.244, .164, .150)), (1.40, (.252, .150, .152)), (1.45, (.228, .118, .132)), (1.485, (.165, .094, .108)), (1.51, (.112, .082, .090)))

KERLE = (
    dict(name='albrecht', bauen=albrecht, sx=1.55, haut='#d9a07c', hemd='#4e3a52', hose='#54434e', profil=PROFIL_BERG, relief=muskeln, haar='#3a2a22'),
    dict(name='albrecht_riss', bauen=albrecht, riss=True, sx=1.55, haut='#d9a07c', hemd='#4e3a52', hose='#54434e', profil=PROFIL_BERG, relief=muskeln, haar='#3a2a22'),
    dict(name='kante', bauen=jannik, sx=1.48, haut='#d99a78', hemd='#3a3c4c', hose='#4a4c5c', profil=PROFIL_BREIT, relief=hemdfalten, haar='#4a3426'),
)


def baue(namen=None):
    import security as wache
    from roadies import ROADIES
    import vip
    for p in KERLE + wache.LEUTE + ROADIES + vip.LEUTE:
        if namen and p['name'] not in namen:
            continue
        figur(p['name'], p, ('drohen',) if p['name'] == 'albrecht' else (), p['bauen'], klasse=Kerl, fein_=dict(weite=.12, kraft=.62, streuung=.045, putzen=True, frei=lambda m, c: .80 < m.z < .935 and abs(m.x) < .17))
        verdichte(os.path.join(ZIEL, p['name'] + '.glb')) if p['name'] != 'albrecht' else None
