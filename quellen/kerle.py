"""Die Breiten: Albrecht (chef), Jannik (kante), Security und Roadies. Alle auf einem Muskelkörper mit eigenem Profil."""
from figuren import *
from teile import *
import fein


# ---------- Schrift aus Strichen, je Buchstabe in einem Feld von 1 x 1 ----------
STRICHE = {
    'S': [[(1, .9), (.2, 1), (0, .75), (.2, .55), (.8, .45), (1, .25), (.8, 0), (0, .1)]], 'E': [[(1, 1), (0, 1), (0, 0), (1, 0)], [(0, .5), (.8, .5)]],
    'C': [[(1, .85), (.7, 1), (.2, 1), (0, .7), (0, .3), (.2, 0), (.7, 0), (1, .15)]], 'U': [[(0, 1), (0, .2), (.25, 0), (.75, 0), (1, .2), (1, 1)]],
    'R': [[(0, 0), (0, 1), (.8, 1), (1, .75), (.8, .5), (0, .5)], [(.45, .5), (1, 0)]], 'I': [[(.5, 0), (.5, 1)]], 'T': [[(0, 1), (1, 1)], [(.5, 1), (.5, 0)]],
    'Y': [[(0, 1), (.5, .5), (1, 1)], [(.5, .5), (.5, 0)]], 'W': [[(0, 1), (.25, 0), (.5, .6), (.75, 0), (1, 1)]], 'O': [[(.2, 0), (0, .3), (0, .7), (.2, 1), (.8, 1), (1, .7), (1, .3), (.8, 0), (.2, 0)]],
    'A': [[(0, 0), (.5, 1), (1, 0)], [(.2, .38), (.8, .38)]], 'M': [[(0, 0), (0, 1), (.5, .4), (1, 1), (1, 0)]], 'N': [[(0, 0), (0, 1), (1, 0), (1, 1)]], 'K': [[(0, 0), (0, 1)], [(1, 1), (0, .45), (1, 0)]],
    'L': [[(0, 1), (0, 0), (1, 0)]], 'H': [[(0, 0), (0, 1)], [(1, 0), (1, 1)], [(0, .5), (1, .5)]],
}


class Kerl(Gastbau):
    """Rumpf aus einem eigenen Profil, darauf ein Relief aus Muskeln oder Falten."""

    def __init__(self, p):
        super().__init__(dict(dict(wer='m', bau='normal', nr=2, haar='#2d2018'), **p))
        self.sx = p['sx']
        self.profil = p['profil']
        self.relief = p.get('relief')
        self.boss = p['name'] in ('chef', 'kante')   # Bosse dürfen 5.000 Dreiecke haben, die übrigen 3.500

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

    def linie(self, z, w0, w1, breit, col, ab=.002, n=4):
        """Waagerechter Balken als Aufdruck"""
        pts = [(z, w0 + (w1 - w0) * i / n) for i in range(n + 1)]
        for a, c in zip(pts, pts[1:]):
            strich(self, [self.auf(*a, ab), self.auf(*c, ab)], breit, self.lage(z, (a[1] + c[1]) / 2) @ Z, col, rumpfgewicht(z), 1, False)

    def schrift(self, text, z, w, hoch, breit, dick, col, ab=.002, hinten=False, luecke=.30, t=1.0):
        """Text auf den Rumpf. breit: Winkel je Buchstabe."""
        ganz = breit * len(text) + breit * luecke * (len(text) - 1)
        for i, z_ in enumerate(text):
            # Von vorn gelesen läuft der Winkel von rechts nach links (+90 ist seine linke Seite)
            w0 = w - ganz / 2 + i * breit * (1 + luecke)
            for zug in STRICHE.get(z_, []):
                pts = [(z - hoch / 2 + y * hoch, w0 + x * breit) for x, y in zug]
                fein_ = [pts[0]]
                for a, c in zip(pts, pts[1:]):
                    if abs(a[1] - c[1]) > 9:
                        fein_.append(((a[0] + c[0]) / 2, (a[1] + c[1]) / 2))
                    fein_.append(c)
                m = self.lage(z, w0 + breit / 2) @ Z
                strich(self, [self.auf(a, b_, ab) for a, b_ in fein_], dick, m, col, rumpfgewicht(z), t, False)


# ---------- Arme und Hände ----------
def pranke(b, v, x0, g, haut, form='faust', gr=1.0, handschuh=None, z0=1.45, ringe_=None, schmutz=False):
    """Klobige Hand ab Handgelenk x0 nach außen: Finger als Kästen, Knöchel, Nägel."""
    P = lambda x, y, z: Vector((x0 + v * x * gr, y * gr, z0 + z * gr))
    hs = handschuh or haut
    ringe = [(P(-.012, 0, 0), .030 * gr, .036 * gr, g), (P(.030, 0, 0), .036 * gr, .052 * gr, g), (P(.072, 0, .002), .036 * gr, .062 * gr, g), (P(.104, 0, .004), .030 * gr, .063 * gr, g)]
    rohr(b, ringe if b.boss else ringe[::2] + ringe[3:], hs, Z, Y, 8, (1.08, .98, .88, .80, .76, .84, .96, 1.06))
    def glied(a, c, br, dick, col, t=1.0, spitz=.92):
        d = (c - a).normalized()
        q = Y * 1.0
        q = (q - d * q.dot(d)).normalized()
        u = d.cross(q)
        b.t = t
        b.loft([(a - d * .004 * gr, br, dick, g), (c, br * spitz, dick * spitz, g)], col, q, u, 0)
        b.t = 1.0
        return d, q, u
    if form == 'faust':
        for i in range(4):
            y = -.0475 + i * .0318
            l = (.056, .060, .056, .046)[i]
            glied(P(.088, y, .012), P(.088 + l, y, .006), .0162 * gr, .0205 * gr, hs if i % 5 == 9 else haut, 1.0)
            glied(P(.086 + l, y, .014), P(.080 + l, y, -.044), .0160 * gr, .0185 * gr, haut, 1.06, .94)
            if b.boss:
                glied(P(.078 + l, y, -.044), P(.052, y, -.050), .0154 * gr, .0165 * gr, haut, .80, .9)
            # Knöchel, gerötet
            s = b._punkt(P(.098, y, .046), g)
            rand = [b._punkt(P(.098 + a, y + c, .028), g) for a, c in ((-.020, 0), (0, -.0155), (.020, 0), (0, .0155))]
            for j in range(4):
                b.t = (1.0, 1.1, 1.06, .92)[j]
                b._flaeche([rand[j], rand[(j + 1) % 4], s], mischen(haut, '#b0503e', .22) if not handschuh else ton(hs, 1.5), 'Farbe')
            b.t = 1.0
        glied(P(.030, -.058, -.020), P(.086, -.078, -.030), .020 * gr, .021 * gr, haut, .96)
        d, q, u = glied(P(.082, -.080, -.030), P(.124, -.052, -.040), .018 * gr, .018 * gr, haut, 1.04)
        b.plaettchen([P(.100, -.0865, -.022), P(.120, -.074, -.026), P(.120, -.074, -.044), P(.100, -.0865, -.042)], (0, -1, 0), mischen(haut, '#ffffff', .35), g)
        if ringe_:
            for i in ringe_:
                b.kasten(P(.118, -.0475 + i * .0318, .010), (.016 * gr, .036 * gr, .046 * gr), '#d0a648', g)
                b.kasten(P(.118, -.0475 + i * .0318, .036), (.018 * gr, .022 * gr, .010 * gr), '#f0cc70', g, spitz=(.6, .6))
    else:
        for i in range(4):
            y = -.044 + i * .0295
            s = (i - 1.5) * .17
            l1, l2 = (.046, .050, .047, .038)[i], (.042, .047, .043, .034)[i]
            a, c = P(.098, y, .004), P(.098 + l1 * math.cos(s), y + l1 * math.sin(s), .000)
            e = P(.098 + (l1 + l2) * math.cos(s), y + (l1 + l2) * math.sin(s), -.014)
            glied(a, c, .0150 * gr, .0150 * gr, haut, 1.0)
            d, q, u = glied(c, e, .0140 * gr, .0135 * gr, haut, 1.05, .78)
            u = u if u.z > 0 else -u
            m = e - d * .010 * gr + u * .0125 * gr
            b.plaettchen([m - d * .010 * gr - q * .0085 * gr, m - d * .010 * gr + q * .0085 * gr, m + d * .008 * gr + q * .007 * gr, m + d * .008 * gr - q * .007 * gr], u, mischen(haut, '#ffffff', .32), g)
            b.t = .7
            m = c + u * .0155 * gr
            b.plaettchen([m - d * .003 * gr - q * .010 * gr, m - d * .003 * gr + q * .010 * gr, m + d * .002 * gr + q * .010 * gr, m + d * .002 * gr - q * .010 * gr], u, haut, g)
            b.t = 1.0
        glied(P(.028, -.048, -.008), P(.066, -.084, -.014), .0175 * gr, .0175 * gr, haut, .96)
        glied(P(.062, -.081, -.014), P(.098, -.104, -.020), .0160 * gr, .0155 * gr, haut, 1.04, .8)
    if handschuh:
        rohr(b, [(P(-.030, 0, 0), .036 * gr, .042 * gr, g), (P(.004, 0, 0), .037 * gr, .044 * gr, g)], ton(hs, 1.35), Z, Y, 7, None, False)
        b.kasten(P(.060, 0, .040), (.050 * gr, .080 * gr, .010 * gr), ton(hs, 1.45), g, spitz=(.8, .85))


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
        rohr(b, ringe if b.boss else [q for i, q in enumerate(ringe) if i not in (3, 9, 10)], col, X, Y, 8 if b.boss else 7, (1.06, .97, .88, .84, .90, 1.10, 1.15, .96), False)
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


# ---------- Köpfe ----------
def schaedel(b, haut, breit=1.0, kiefer=1.0, bart=None, bis=1.655, stirn=1.0, kiefer_tief=0.0, t0=1.0):
    """Kantiger Schädel wie bei Fistus. bart: Farbe des Schattens auf Kiefer und Oberlippe."""
    g = 'Head'
    zs = ((1.550, .070, .090, .034), (1.568, .084, .104, .054), (1.604, .098, .109, .080), (1.642, .102, .110, .096), (1.680, .102, .108, .106), (1.718, .105, .105, .111), (1.752, .108, .099, .114), (1.784, .110, .116, .116), (1.822, .108, .108, .114), (1.858, .097, .098, .106), (1.886, .070, .072, .080))
    if not b.boss:
        zs = [q for i, q in enumerate(zs) if i not in (1, 7, 9)]
    reihen = []
    for z, br, vo, hi in zs:
        k = breit * (1 + (kiefer - 1) * max(0, min(1, (1.70 - z) / .08)))
        vo += kiefer_tief * max(0, min(1, (1.65 - z) / .06))
        halb = [(0, -vo), (.42 * br * k, -vo + .002), (.76 * br * k, -vo + .016), (.96 * br * k, -vo + .058), (br * k, .002), (.94 * br * breit, hi * .62), (.58 * br * breit, hi * .95)]
        reihen.append([b._punkt(Vector((x, y + (.004 if z > 1.7 else 0), z)), g) for x, y in halb + [(0, hi)] + [(-x, y) for x, y in reversed(halb[1:])]])
    n = len(reihen[0])
    f0 = len(b.f)
    for a in range(len(reihen) - 1):
        z = (zs[a][0] + zs[a + 1][0]) / 2
        for j in range(n):
            k = (j + 1) % n
            seite = min(j, n - 1 - j)
            col = bart if bart and z < bis and seite <= 4 else haut
            b.t = t0 * (1.05, 1.02, .97, .91, .93, .96, 1.0)[seite] * (.80 if 1.73 < z < 1.77 and seite <= 2 else 1) * (1.08 if 1.70 < z < 1.735 and seite == 2 else 1)
            q = [reihen[a][j], reihen[a][k], reihen[a + 1][k], reihen[a + 1][j]]
            if seite in (1, 2, 3):
                t = b.t
                r = (q[:3], [q[0], q[2], q[3]]) if (a + j) % 2 else ([q[0], q[1], q[3]], q[1:])
                b._flaeche(r[0], col, 'Farbe')
                b.t = t * 1.05
                b._flaeche(r[1], col, 'Farbe')
            else:
                b._flaeche(q, col, 'Farbe')
    b.t = .7
    b._flaeche(list(reversed(reihen[0])), bart or haut, 'Farbe')
    b.t = 1.0
    b._flaeche(list(reihen[-1]), haut, 'Farbe')
    return f0, len(b.f)


def nase(b, haut, gross=1.0, farbe_=None, knick=0.0, lang=1.0):
    g = 'Head'
    f = farbe_ or mischen(haut, '#c8604a', .18)
    N = ((1.782, .011, .114, 0), (1.752, .013, .121, .5), (1.722, .017, .134, 1.0), (1.692, .023, .146, .4), (1.676, .025, .145, 0), (1.666, .016, .130, 0))
    idx = []
    for z, br, y, k in N:
        br *= gross
        y = -.108 - (y - .108) * gross * lang
        kx = knick * k
        idx.append([b._punkt(q, g) for q in ((br * 1.5 + kx, -.096, z), (br + kx, y + .010, z), (br * .45 + kx, y, z), (-br * .45 + kx, y, z), (-br + kx, y + .010, z), (-br * 1.5 + kx, -.096, z))])
    for a in range(5):
        for j in range(5):
            b.t = (.80, .95, 1.12, .95, .80)[j] * (.7 if a == 4 else 1)
            b._flaeche([idx[a][j], idx[a][j + 1], idx[a + 1][j + 1], idx[a + 1][j]], haut if a < 2 else f, 'Farbe')
    b.t = .6
    b._flaeche(list(reversed(idx[-1])), f, 'Farbe')
    b.t = 1.0
    for v in (1, -1):
        b.loft([((v * .021 * gross, -.106, 1.692), .010 * gross, .010, g, 0), ((v * .023 * gross, -.110, 1.679), .014 * gross, .015, g, 0), ((v * .021 * gross, -.108, 1.668), .011 * gross, .012, g, 0)], f)
        b.plaettchen([(v * (.017 * gross + dx), -.1255 * (1 + (gross - 1) * .3) + abs(dx) * .5, 1.671 + dz) for dx, dz in ((-.006, -.003), (.006, -.003), (.004, .003), (-.004, .003))], (0, -1, -.2), '#4a2420', g)


def blick(b, haut, r=.024, weiss='#eee6da', iris='#4a3a2a', schau=(0, 0), lid=26, unterlid=-26, neig=0, braue='#2d2018', braue_w=20, braue_z=0.0, braue_dick=.022, sack=None, wimpern=False, x=.049):
    """Beide Augen mit Lidern, Tränensack und Brauen. braue_w: Grad, innen tief."""
    g = 'Head'
    for v in (1, -1):
        m = Vector((v * x, -.098 - r * .10, 1.752))
        auge(b, m, r, weiss, iris, (schau[0], schau[1]), g, .56, .34, 8 if b.boss else 7, 5 if b.boss else 4, True, 6)
        schale(b, m, r, ((lid, 1.12), ((lid + 95) / 2, 1.13), (104, 1.10)), (mischen(haut, '#6a3a40', .28), haut), g, -.03, 1.03, 5 if b.boss else 4, toene=(.92, .85))
        schale(b, m, r, ((unterlid, 1.10), ((unterlid - 80) / 2, 1.24), (-84, 1.20)), (sack or mischen(haut, '#6a3a40', .22), haut), g, -.03, 1.03, 5 if b.boss else 4, toene=(1.0, .82))
        if wimpern:
            schale(b, m, r, ((lid - 5, 1.20), (lid + 4, 1.13)), ('#1c1418',), g, .0, 1.0, 5)
        for dx, w, br, t in ((-.016, braue_w + 4, .038, 1.12), (.016, braue_w - 10, .040, 1.0)):
            x_ = v * (x + dx)
            z = 1.752 + r * 1.35 + .012 + braue_z + dx * math.tan(math.radians(braue_w))
            b.t = t
            b.kasten((x_, -.120 + abs(x_) * .16, z), (br, .024, braue_dick), braue, g, rot=rot('y', -v * w, 'z', v * (8 if dx > 0 else 2)), spitz=(.88, .74))
        b.t = 1.0


def mund(b, haut, art='grimmig', w=.044, z=1.634, zahn='#e6dcc0', y=-.1105):
    """grimmig: zusammengebissen, Winkel unten. reden: halb offen. kippe: schief."""
    g = 'Head'
    lf = mischen(haut, '#8a3a34', .40)
    ts = [-1, -.6, -.2, .2, .6, 1]
    fx = lambda t: Vector((t * w, y + .010 * abs(t) ** 2.5, 0))
    hoch = {'grimmig': .010, 'reden': .022, 'strich': .003}[art]
    c = {'grimmig': -.012, 'reden': .003, 'strich': -.006}[art]
    ob = [fx(t) + Z * (z + c * t * t) for t in ts]
    un = [fx(t) + Z * (z + c * t * t - hoch * (1 - t * t * .7)) for t in ts]
    for k in range(5):
        b.plaettchen([ob[k], ob[k + 1], un[k + 1], un[k]], (0, -1, 0), '#3a0d12', g)
    if art != 'strich':
        for j in range(6):
            t = (j - 2.5) / 3.1
            p = fx(t)
            b.t = .94 + .05 * (j % 2)
            zz, h = z + c * t * t - hoch * (.45 if art == 'grimmig' else .2), hoch * (.48 if art == 'grimmig' else .25)
            b.plaettchen([(p.x + dx * w * .14 + dz * (j * 37 % 7 - 3) * .0003, p.y - .004, zz + dz * h) for dx, dz in ((-1, -1), (1, -1), (1, 1), (-1, 1))], (0, -1, 0), zahn, g)
        b.t = 1.0
    for unten in (False, True):
        r_ = un if unten else ob
        s = -1 if unten else 1
        mi = [p + Vector((0, -.0075, s * .0030)) for p in r_]
        au = [p + Vector((0, .001, s * (.0100 if unten else .0075))) for p in r_]
        for k in range(5):
            b.t = 1.06 if unten else .85
            b.plaettchen([r_[k], r_[k + 1], mi[k + 1], mi[k]], (0, -1, -s * .6), lf, g)
            b.t = .84 if unten else 1.0
            b.plaettchen([mi[k], mi[k + 1], au[k + 1], au[k]], (0, -1, s * .6), lf, g)
    b.t = 1.0
    for v in (1, -1):
        strich(b, [(v * .028, -.112, 1.680), (v * (w + .012), -.106, 1.658), (v * (w + .014), -.102, 1.628), (v * (w + .008), -.102, 1.612)], .008, (v * .3, -1, 0), haut, g, .68)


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


def stoppeln(b, f0, f1, zahl, col, saat=1, oben=1.668, mund_=(.052, 1.606, 1.650), gross=1.0):
    zufall = random.Random(saat)
    ziele = []
    for f in b.f[f0:f1]:
        p = [b.v[k] for k in f]
        if sum(q.z for q in p) / len(p) < oben and sum(q.y for q in p) / len(p) < .02:
            for t in ((0, 1, 2), (0, 2, 3))[:len(p) - 2]:
                q = [p[k] for k in t]
                ziele.append((q, (q[1] - q[0]).cross(q[2] - q[0])))
    gew = [n.length for _, n in ziele]
    n_ = 0
    while n_ < zahl:
        q, n = zufall.choices(ziele, gew)[0]
        u, w = math.sqrt(zufall.random()), zufall.random()
        m = q[0] * (1 - u) + q[1] * u * (1 - w) + q[2] * u * w
        if m.z > oben or abs(m.x) < mund_[0] and mund_[1] < m.z < mund_[2]:
            continue
        n = n.normalized()
        n = n if n.dot(m - Vector((0, 0, 1.65))) > 0 else -n
        a = n.cross(Vector((zufall.uniform(-.3, .3), 0, 1))).normalized()
        c = a.cross(n)
        c = -c if c.z > 0 else c
        r = zufall.uniform(.0026, .0038) * gross
        m += n * .001
        b.plaettchen([m - a * r * .8, m + a * r * .8, m + c * r * 2], n, col, 'Head')
        n_ += 1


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


def albrecht(b, p):
    haut, tank, hose_ = p['haut'], p['hemd'], p['hose']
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
        return vorn or hinten or z < 1.48 and traeger
    zs = (.965, 1.00, 1.04, 1.085, 1.13, 1.175, 1.22, 1.265, 1.30, 1.335, 1.37, 1.405, 1.44, 1.475, 1.51)
    b.tuch(zs, lambda z, w: farbe(haut) if z > 1.22 and not (stoff_(z, w) and stoff_(z, w + 14) and stoff_(z, w - 14) and stoff_(z + .04, w)) else None, 0, 24, lambda z, w: .78 if abs(w) < 6 and z > 1.30 else .84 if 1.28 < z < 1.31 and abs(w) < 60 else 1.0)
    falten_ = lambda z, w: .011 + .007 * dreieckig(z * 11 + abs(w) * .022) * (1 if z < 1.25 else .4)
    b.tuch(zs, lambda z, w: farbe(tank) if stoff_(z, w) else None, falten_, 24, lambda z, w: (1.16 if dreieckig(z * 11 + abs(w) * .022) > 0 else .86) * (.72 if 1.24 < z < 1.30 and abs(w) < 55 else 1), unten=False)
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


def kopfmass(b, ab, k):
    fuss = Vector((0, 0, 1.560))
    for i in range(ab, len(b.v)):
        t = b.gew[i].get('Head', 0)
        b.v[i] = b.v[i] + (b.v[i] - fuss) * (k - 1) * t


def dreieckig(x):
    x = x % 1.0
    return 4 * abs(x - .5) - 1


# ---------- Hemdträger: Security, Jannik, Roadies ----------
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


def security(b, p):
    haut, col, hose_ = p['haut'], farbe(p['hemd']), p['hose']
    bund(b, hose_, '#4a4248', '#b8bcc6', .945, .004, .044, 18)
    beine(b, hose_, 1.10, 1.0, '#3c3840', '#26242c', 'stiefel', gr=1.12, taschen=True)
    shirt(b, col, .965, .004)
    weiss = '#f2efe8'
    b.schrift('SECURITY', 1.375, 180, .062, 9.6, .0135, weiss, .014)
    b.t = .9
    for z in (1.325, 1.425):
        b.linie(z, 126, 234, .009, weiss, .014, 6)
    b.t = 1.0
    b.schrift('SECURITY', 1.375, 27, .024, 3.4, .0065, weiss, .018, luecke=.35)
    b.linie(1.352, 9, 45, .006, '#d0402e', .018, 3)
    # Ausweis am Band
    for v in (1, -1):
        strich(b, [b.auf(1.490, v * 34, .014), b.auf(1.43, v * 24, .016), b.auf(1.36, v * 15, .018), b.auf(1.28, v * 8, .016), b.auf(1.20, v * 1.5, .016)], .012, (0, -1, 0), '#c8402e', lambda q: rumpfgewicht(q.z), 1, False)
    b.platte(1.160, 0, (.060, .080, .008), farbe('#e8e4d8'), 4, .014)
    b.platte(1.176, -2.5, (.024, .028, .010), farbe('#5a6a8a'), 4, .015)
    b.platte(1.135, 0, (.044, .008, .010), farbe('#c8402e'), 4, .015)
    funkgeraet(b, -66)
    # Taschenlampe und Handschellen
    m = b.auf(.935, 72, .034)
    rohr(b, [(m + Z * .045, .020, .020, 'Hips'), (m + Z * .022, .020, .020, 'Hips'), (m + Z * .012, .014, .014, 'Hips'), (m - Z * .070, .014, .014, 'Hips')], '#5a5a66', X, Y, 7)
    for k in (0, .036):
        b.ring(b.auf(.915, 118, .018) + Vector((k, 0, -k * .6)), b.lage(.92, 118), .024, .0045, '#b8bcc6', 'Hips', 8)
    for s, v in (('Left', 1), ('Right', -1)):
        stoffarm(b, s, v, .070, col, .175, haut, 1.0, ton(col, .7))
        pranke(b, v, v * (.19 * b.sx + .52), s + 'Hand', haut, 'faust', 1.22, '#34343e')
        # Armbinde
        x = v * (.19 * b.sx + .120)
        if v > 0:
            rohr(b, [((x - .034, 0, 1.45), .099, .104, s + 'UpperArm'), ((x + .034, 0, 1.45), .096, .101, s + 'UpperArm')], '#d8b02e', Z, Y, 11, (1.0, .92), False)
            for w in (-60, -30, 0):
                a = math.radians(w)
                b.plaettchen([Vector((x + dx, math.sin(a + da) * .107, 1.45 + math.cos(a + da) * .102)) for dx, da in ((-.018, -.14), (.018, -.14), (.018, .14), (-.018, .14))], (0, math.sin(a), math.cos(a)), '#26262f', s + 'UpperArm')
    ab = len(b.v)
    nacken(b, haut, 1.10, 2)
    schatten = mischen(haut, '#4a4048', .26)
    f0, f1 = schaedel(b, haut, 1.0, 1.06, schatten, 1.66)
    nase(b, haut, 1.08)
    blick(b, haut, .0235, '#eee6da', '#4a3a2a', (0, 0), 18, -24, 0, p['haar'], 14, -.002, .020)
    mund(b, haut, 'strich' if not p.get('bart') else 'grimmig', .046, 1.632)
    for v in (1, -1):
        ohr(b, v, (v * .103, .016, 1.725), .074, haut, 'Head', .26)
    ohrhoerer(b, 1)
    # Bügel mit Mikrofon
    b.loft([(Vector((.118, -.004, 1.708)), .004, .004, 'Head'), (Vector((.096, -.090, 1.655)), .004, .004, 'Head')], '#26262f', X, Z, 0)
    b.kasten((.090, -.106, 1.648), (.022, .024, .020), '#1c1c22', 'Head', spitz=(.7, .7))
    haar, hell, dunkel = p['haar'], mischen(p['haar'], '#ffffff', .14), mischen(p['haar'], '#000000', .35)
    if p.get('frisur') == 'buerste':
        # Bürstenschnitt: rasierte Seiten, oben ein flaches Brett aus Büscheln
        b.loft([((0, .050, 1.660), .088, .062, 'Head', .3), ((0, .036, 1.720), .108, .084, 'Head', .3), ((0, .030, 1.780), .1125, .092, 'Head', .3), ((0, .022, 1.832), .111, .104, 'Head', .3), ((0, .016, 1.868), .100, .096, 'Head', .3)], mischen(haut, haar, .72))
        for i in range(4):
            for j in range(4):
                x, y = (i - 1.5) * .046, -.062 + j * .050
                b.t = .9 + .06 * ((i * 3 + j) % 4)
                b.kasten((x, y, 1.892 - abs(i - 1.5) * .005 - (j == 3) * .010), (.046, .050, .044 + .006 * ((i + j) % 2)), (haar, hell, dunkel)[(i + 2 * j) % 3], 'Head', rot=rot('x', -6), spitz=(.72, .72))
        b.t = 1.0
    else:
        b.loft([((0, .050, 1.660), .088, .062, 'Head', .3), ((0, .036, 1.720), .109, .084, 'Head', .3), ((0, .030, 1.780), .1135, .092, 'Head', .3), ((0, .022, 1.836), .112, .106, 'Head', .3), ((0, .014, 1.880), .094, .092, 'Head', .3), ((0, .012, 1.897), .062, .062, 'Head', .3)], haar)
        for i in range(6):
            keil(b, ((i - 2.5) * .032, -.078 + abs(i - 2.5) * .006, 1.862), ((i - 2.5) * .1, .5, 1), .050, .020, .022, (haar, hell)[i % 2], 'Head', (0, .5, -.2))
    if p.get('bart'):
        vollbart(b, haar, .9)
    stoppeln(b, f0, f1, 40, haar, 3)
    kopfmass(b, ab, 1.03)


def vollbart(b, col, lang=1.0, spitz=False):
    """Bart aus Keilen um Kinn und Kiefer, Schnurrbart in zwei Hälften"""
    g = 'Head'
    hell, dunkel = mischen(col, '#ffffff', .12), mischen(col, '#000000', .3)
    b.loft([((0, -.030, 1.560 - .02 * lang), .058, .062, g, .35), ((0, -.018, 1.612), .106, .102, g, .35), ((0, .006, 1.690), .1100, .088, g, .35)], dunkel, oben=False)
    for j, (z, n, r) in enumerate(((1.632, 6, .108), (1.580, 5, .098))):
        for i in range(n):
            w = math.radians((i - (n - 1) / 2) * (118 / (n - 1)) * 1.25)
            if j == 0 and abs(w) < .8:
                continue
            q = Vector((math.sin(w) * r, -.004 - math.cos(w) * r * .98, z))
            keil(b, q, (math.sin(w) * .55, -math.cos(w) * .55, -1), (.062 + .016 * j) * lang, .026, .020, (col, hell, dunkel)[(i + j) % 3], g, (0, .15, -.1))
    for v in (1, -1):
        b.loft([((v * .004, -.124, 1.658), .013, .015, g, .3), ((v * .034, -.121, 1.650), .015, .014, g, .3), ((v * .062, -.106, 1.630), .010, .010, g, .3)], hell, Z, Y)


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


def roadie(b, p):
    haut, col, hose_ = p['haut'], farbe(p['hemd']), p['hose']
    bund(b, hose_, '#6b4a2e', '#b8bcc6', .930, .004, .048, 18)
    beine(b, hose_, 1.10, 1.08, '#7a5a38', '#3a3230', 'stiefel', gr=1.12, taschen=True, knie=ton(hose_, 1.5))
    # Bauch schaut unter dem zu kurzen Shirt heraus
    b.tuch((.955, 1.0, 1.07), lambda z, w: farbe(haut) if abs(w) < 100 else None, -.006, 16, teilen=False)
    b.punkt(1.005, 0, .012, ton(haut, .4), 6, -.004)
    for i in range(2):
        q = b.auf(1.030 - i * .012, (i % 3 - 1) * 2, -.003)
        strich(b, [q, q + Vector((.004 * (i % 3 - 1), -.004, -.012))], .004, (0, -1, 0), '#4a3626', 'Spine')
    shirt(b, col, 1.010, .004)
    ab_ = .014
    hell = p['druck']
    # Bandlogo: Schädel mit Blitz oder flammender Lautsprecher, darüber Schrift, hinten die Tourliste
    b.schrift(p['band'], 1.380, 0, .044, 9.0, .011, hell, ab_)
    if p['motiv'] == 'schaedel':
        u = ((-.045, .030), (-.030, .058), (.0, .066), (.030, .058), (.045, .030), (.036, .0), (.022, -.012), (.022, -.036), (-.022, -.036), (-.022, -.012), (-.036, 0))
        m = b.auf(1.228, 0, ab_ + .001)
        P = lambda x, z: b.auf(1.228 + z, x * 290, ab_)
        for i in range(len(u)):
            b.plaettchen([m, P(*u[i]), P(*u[(i + 1) % len(u)])], (0, -1, 0), hell, rumpfgewicht(1.25))
        for x, z, r in ((-.018, .020, .012), (.018, .020, .012), (0, .000, .006)):
            b.plaettchen([b.auf(1.228 + z + math.sin(a) * r, (x + math.cos(a) * r) * 290, ab_ + .003) for a in (.3, 1.4, 2.6, 3.8, 5.0)], (0, -1, 0), '#26262f', rumpfgewicht(1.25))
        for x in (-.008, .008):
            strich(b, [P(x, -.016) + Vector((0, -.003, 0)), P(x, -.034) + Vector((0, -.003, 0))], .004, (0, -1, 0), '#26262f', rumpfgewicht(1.22), 1, False)
        for v in (1, -1):
            strich(b, [P(v * .072, .050), P(-v * .072, -.062)], .012, (0, -1, 0), hell, rumpfgewicht(1.24), .8, False)
    else:
        for r, c in ((.062, hell), (.046, '#26262f'), (.034, '#c8402e'), (.014, hell)):
            b.plaettchen([b.auf(1.235 + math.sin(a) * r, math.cos(a) * r * 290, ab_ + (.066 - r) * .06) for a in (math.tau * i / 9 for i in range(9))], (0, -1, 0), c, rumpfgewicht(1.255))
        for i in range(5):
            a = math.radians(30 + i * 30)
            b.plaettchen([b.auf(1.235 + math.sin(a + da) * r, math.cos(a + da) * r * 290, ab_) for r, da in ((.064, -.18), (.100 + .014 * (i % 2), 0), (.064, .18))], (0, -1, 0), '#e07a2a', rumpfgewicht(1.3))
    b.schrift('CREW', 1.385, 180, .056, 13, .015, hell, .020)
    for i in range(5):
        b.linie(1.325 - i * .026, 180 - 24 * (1 - .15 * (i % 3)), 180 + 24 * (1 - .15 * (i % 3)), .009, ton(hell, .8), ab_, 2)
    # Löcher und Farbspritzer
    for z, w, r, c in ((1.12, 34, .012, haut), (1.09, -40, .010, haut), (1.17, -30, .010, '#a8a49c')):
        b.plaettchen([b.auf(z + math.sin(a) * r, w + math.cos(a) * r * 260, ab_) for a in (0, 1.2, 2.4, 3.5, 4.9)], (math.sin(math.radians(w)), -math.cos(math.radians(w)), 0), c, rumpfgewicht(z))
    werkzeug(b)
    for s, v in (('Left', 1), ('Right', -1)):
        stoffarm(b, s, v, .066, col, .165, haut, 1.05, ton(col, .7))
        pranke(b, v, v * (.19 * b.sx + .52), s + 'Hand', haut, 'faust', 1.16)
        # Armband, Tattoo aus Noten
        x = v * (.19 * b.sx + .488)
        rohr(b, [((x - .018, 0, 1.45), .053, .057, s + 'LowerArm'), ((x + .018, 0, 1.45), .052, .056, s + 'LowerArm')], '#c8402e' if v > 0 else '#3a3230', Z, Y, 9, (1.0, .85), False)
        for i in range(1, 3):
            q = Vector((v * (.19 * b.sx + .315 + i * .040), -.044, 1.45 + .062 - i * .004))
            strich(b, [q, q + Vector((v * .004, -.010, -.018))], .012 if i % 2 else .006, (0, -.7, .7), '#34507a', s + 'LowerArm', 1, False)
    ab = len(b.v)
    nacken(b, haut, 1.04, 1)
    f0, f1 = schaedel(b, haut, 1.02, 1.08, mischen(haut, p['haar'], .22), 1.66)
    b.loft([((0, -.034, 1.530), .062, .056, {'Neck': .4, 'Head': .6}, .4), ((0, -.034, 1.580), .082, .068, 'Head', .4)], haut)
    nase(b, haut, 1.25, mischen(haut, '#c8503e', .42))
    blick(b, haut, .0245, '#eee0d4', '#4a3a2a', (0, -2), 10, -18, 0, mischen(p['haar'], '#000000', .25), 2, .000, .022, mischen(haut, '#7a4048', .40))
    mund(b, haut, 'reden', .046, 1.636, '#dcc890')
    for v in (1, -1):
        ohr(b, v, (v * .105, .016, 1.725), .076, haut, 'Head', .30)
    maehne(b, p)
    if p.get('bart') == 'voll':
        vollbart(b, p['haar'], 1.25)
    elif p.get('bart') == 'schnauzer':
        for v in (1, -1):
            b.loft([((v * .004, -.128, 1.657), .015, .017, 'Head', .3), ((v * .034, -.125, 1.650), .017, .015, 'Head', .3), ((v * .058, -.112, 1.622), .013, .012, 'Head', .3), ((v * .062, -.104, 1.585), .009, .010, 'Head', .3)], p['haar'], Z, Y)
        stoppeln(b, f0, f1, 24, p['haar'], 5)
    else:
        stoppeln(b, f0, f1, 60, p['haar'], 5)
    kopfmass(b, ab, 1.04)


def werkzeug(b):
    """Werkzeuggürtel: Ledertaschen, Hammer, Schraubendreher, Klebeband und der Schlüsselbund"""
    g, leder = 'Hips', '#8a5a34'
    for w, br in ((58, .090), (-64, .100)):
        m = b.auf(.905, w, .034)
        R = b.lage(.905, w)
        b.kasten(m, (br, .120, .044), leder, g, rot=R, spitz=(.92, .92))
        strich(b, [m + R @ Vector((-br / 2, .020, .023)), m + R @ Vector((br / 2, .020, .023))], .008, R @ Z, leder, g, .55, False)
    m, R = b.auf(.950, 66, .040), b.lage(.92, 66)
    # Hammer steckt kopfüber mit dem Stiel nach unten
    b.kasten(m + R @ Vector((.010, -.075, .020)), (.018, .200, .018), '#c9a45a', g, rot=R)
    b.kasten(m + R @ Vector((.010, .036, .020)), (.090, .026, .028), '#8a929c', g, rot=R, spitz=(.9, .9))
    m, R = b.auf(.950, -58, .040), b.lage(.92, -58)
    for i, c in enumerate(('#d0402e', '#e0b030')):
        b.kasten(m + R @ Vector((-.022 + i * .036, .044, .004)), (.020, .062, .018), c, g, rot=R, spitz=(.8, .8))
    # Klebebandrolle hinten, Schlüsselring vorn
    m, R = b.auf(.910, 128, .030), b.lage(.910, 128)
    b.ring(m, R, .038, .016, '#4a4a55', g, 6)
    m, R = b.auf(.925, 28, .032), b.lage(.925, 28)
    b.ring(m, R, .022, .003, '#d8dce4', g, 6)
    for i in range(4):
        a = math.radians(-50 + i * 33)
        d = Vector((math.sin(a), -math.cos(a), .1 * (i % 2)))
        q = m + R @ (d * .024)
        D = R @ d
        c = ('#d0a648', '#b8bcc6', '#c9922e', '#d8dce4', '#b8bcc6')[i]
        s = D.cross(R @ Z).normalized()
        b.loft([(q, .008, .003, g), (q + D * .018, .010, .003, g), (q + D * .050, .0035, .003, g)], c, s, R @ Z, 0)


def maehne(b, p):
    g, c = 'Head', p['haar']
    hell, dunkel = mischen(c, '#ffffff', .16), mischen(c, '#000000', .32)
    far = (c, hell, dunkel, c)
    glatze_ = p['frisur'] == 'halbglatze'
    if glatze_:
        b.loft([((0, .056, 1.640), .094, .060, g, .3), ((0, .042, 1.700), .113, .084, g, .3), ((0, .038, 1.765), .1175, .092, g, .3), ((0, .040, 1.806), .112, .086, g, .3)], dunkel)
        for i in range(3):
            keil(b, (-.030 + i * .030, -.030, 1.884), (.25, 1, .15), .110, .010, .008, far[i], g, (0, 0, -.2))
    else:
        b.loft([((0, .056, 1.640), .094, .060, g, .3), ((0, .036, 1.740), .1175, .094, g, .3), ((0, .024, 1.832), .115, .110, g, .3), ((0, .016, 1.880), .096, .098, g, .3), ((0, .014, 1.902), .060, .064, g, .3)], dunkel)
        for v in (1, -1):
            for i in range(3):
                keil(b, (v * .006, -.078 + i * .064, 1.900 - .004 * i), (v, -.14 + i * .10, -.10), .115, .034, .016, far[(i + (v > 0)) % 4], g, (v * .1, 0, -.55))
    if p['frisur'] == 'zopf':
        b.kasten((0, .124, 1.780), (.042, .036, .040), '#c8402e', g)
        for i, (y, z, r) in enumerate(((.142, 1.752, .040), (.158, 1.690, .044), (.160, 1.620, .042), (.156, 1.550, .036), (.152, 1.485, .026))):
            b.t = 1.0 if i % 2 else .88
            b.loft([((0, y, z + .040), r * .8, r * .7, g if z > 1.6 else 'UpperChest', .4), ((0, y + .004, z), r, r * .85, g if z > 1.65 else {g: .4, 'UpperChest': .6} if z > 1.5 else 'UpperChest', .4), ((0, y, z - .034), r * .72, r * .6, g if z > 1.7 else 'UpperChest', .4)], far[i % 2])
        b.t = 1.0
        return
    # Lange Strähnen seitlich und hinten bis auf die Schultern
    for i in range(8):
        w = math.radians(62 + i * 33.7)
        r = .118
        q = Vector((math.sin(w) * r, .020 - math.cos(w) * r * .95, 1.770 if not glatze_ else 1.750))
        lang = .30 + .04 * ((i * 5) % 3)
        a = Vector((math.sin(w), -math.cos(w), 0))
        s = Vector((math.cos(w), math.sin(w), 0))
        u = Vector((0, 0, -1))
        W = {'UpperChest': .7, g: .3}
        b.t = .92 + .05 * (i % 3)
        b.loft([(q, .040, .014, g, 0), (q + u * lang * .33 + a * .012, .041, .017, g, 0), (q + u * lang * .68 + a * .020 + Y * .010, .038, .015, W, 0), (q + u * lang + a * .014 + Y * .016 + s * .010 * ((i % 3) - 1), .008, .005, 'UpperChest', 0)], far[i % 4], s, a, unten=False)
    b.t = 1.0


PROFIL_BERG = ((.80, (.185, .140, .150)), (.93, (.205, .175, .152)), (1.05, (.222, .205, .152)), (1.17, (.248, .205, .166)), (1.29, (.284, .205, .184)), (1.38, (.300, .196, .190)), (1.44, (.290, .160, .176)), (1.48, (.230, .118, .140)), (1.51, (.150, .096, .110)))
PROFIL_BREIT = ((.80, (.166, .124, .134)), (.93, (.176, .140, .134)), (1.05, (.180, .146, .130)), (1.18, (.204, .154, .138)), (1.31, (.244, .164, .150)), (1.40, (.252, .150, .152)), (1.45, (.228, .118, .132)), (1.485, (.165, .094, .108)), (1.51, (.112, .082, .090)))
PROFIL_FASS = ((.80, (.172, .128, .138)), (.90, (.180, .140, .142)), (.95, (.206, .200, .146)), (1.02, (.226, .246, .150)), (1.10, (.232, .258, .150)), (1.19, (.226, .230, .146)), (1.29, (.226, .186, .144)), (1.38, (.232, .150, .144)), (1.45, (.208, .112, .126)), (1.485, (.155, .092, .104)), (1.51, (.108, .080, .088)))

KERLE = (
    dict(name='chef', bauen=albrecht, sx=1.55, haut='#d9a07c', hemd='#4e3a52', hose='#54434e', profil=PROFIL_BERG, relief=muskeln, haar='#3a2a22'),
    dict(name='kante', bauen=jannik, sx=1.48, haut='#d99a78', hemd='#3a3c4c', hose='#4a4c5c', profil=PROFIL_BREIT, relief=hemdfalten, haar='#4a3426'),
    dict(name='security', bauen=security, sx=1.38, haut='#d99a78', hemd='#30303c', hose='#3e3e4a', profil=PROFIL_BREIT, relief=hemdfalten, haar='#4a3424', frisur='buerste'),
    dict(name='security_2', bauen=security, sx=1.42, haut='#8a5a3c', hemd='#30303c', hose='#3e3e4a', profil=PROFIL_BREIT, relief=hemdfalten, haar='#2a201c', frisur='kurz', bart=True),
    dict(name='roadie_1', bauen=roadie, sx=1.32, haut='#e8b898', hemd='#363644', hose='#6a5a42', profil=PROFIL_FASS, relief=hemdfalten, haar='#6b4a2e', frisur='lang', bart='voll', band='KROM', motiv='schaedel', druck='#e8e2d2'),
    dict(name='roadie_2', bauen=roadie, sx=1.32, haut='#8a5a3c', hemd='#5a2c34', hose='#4e5260', profil=PROFIL_FASS, relief=hemdfalten, haar='#3a2a1e', frisur='zopf', bart='schnauzer', band='WUMMS', motiv='box', druck='#e0b030'),
    dict(name='roadie_3', bauen=roadie, sx=1.32, haut='#b87a58', hemd='#2f4a44', hose='#6a5a42', profil=PROFIL_FASS, relief=hemdfalten, haar='#7a7a86', frisur='halbglatze', band='LAUT', motiv='schaedel', druck='#d8d0c0'),
)


def baue(namen=None):
    for p in KERLE:
        if namen and p['name'] not in namen:
            continue
        figur(p['name'], p, ('drohen',) if p['name'] == 'chef' else (), bauen=p['bauen'], klasse=Kerl, fein_=dict(weite=.12, kraft=.62, streuung=.045, putzen=True, frei=lambda m, c: .80 < m.z < .935 and abs(m.x) < .17))
        verdichte(os.path.join(ZIEL, p['name'] + '.glb')) if p['name'] != 'chef' else None
