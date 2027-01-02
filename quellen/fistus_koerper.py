"""Fistus vom Kragen bis zur Sohle: zerknittertes Hemd, Krawatte, Hose, Gürtel, Schuhe, Unterarme und Hals, dazu derselbe
Körper in Unterwäsche. Alles entsteht je Wahnsinnsstufe und für zwei Feinheiten: Spiel (1) und Film (2).

Hemd, Hose und Krawatte behalten genau ihre Farben, daran erkennt sie das Spiel."""
from fistus_teile import *

HEMD, HOSE_, TUCH, HAAR_ = '#ddd6cb', '#2e2c36', '#c2141c', '#4a2f20'
HAUT_ = '#dba583'
LEDER_, SCHUH, SOHLE, SOCKE = '#4a2f1e', '#2a2630', '#6a5a4c', '#6b3038'
FLECKFARBEN = ('#8f7a35', '#6e4a2c', '#8c2a2a', '#a39a4a')
# Je Stufe wie in skripte/fistus/aussehen.gd: Flecken, Schräge der Krawatte in Grad, gelockert in Metern
FLECKEN, SCHIEF, LOCKER = (3, 12, 28, 45), (0.0, 5.0, 13.0, 24.0), (0.0, .02, .05, .10)

# Halbe Breite, Tiefe nach vorn, Tiefe nach hinten je Höhe
RUMPF = ((.80, (.150, .108, .112)), (.95, (.154, .112, .112)), (1.06, (.152, .114, .106)), (1.18, (.160, .114, .108)), (1.33, (.184, .122, .116)), (1.43, (.186, .108, .110)), (1.472, (.166, .090, .096)), (1.51, (.092, .070, .074)))
BECKEN = ((.70, (.176, .104, .112)), (.80, (.176, .110, .118)), (.87, (.172, .114, .120)), (.93, (.163, .117, .119)), (.99, (.159, .117, .117)))
# Das heraushängende Hemd fällt über Gürtel und Hüfte
SCHOSS = ((.70, (.216, .158, .170)), (.80, (.208, .152, .164)), (.88, (.198, .148, .156)), (.94, (.190, .146, .150)), (.975, (.186, .144, .146)), (1.02, (.164, .124, .118)))
E = .82


def mass(tab, z):
    return tuple(float(q) for q in weich(np.array([z], np.float32), tab)) if isinstance(z, float) else weich(z, tab)


def auf(z, w, ab=0.0, tab=RUMPF):
    """Punkt auf dem Rumpf. w in Grad: 0 vorn, 90 seine linke Seite, 180 hinten"""
    b, vo, hi = (float(q[0]) for q in weich(np.array([z], np.float32), tab))
    s, c = math.sin(math.radians(w)), math.cos(math.radians(w))
    e = lambda x: math.copysign(abs(x) ** E, x)
    return Vector((e(s) * (b + ab), .004 - e(c) * ((vo if c > 0 else hi) + ab), z))


def feld_rumpf(x, y, z, tab):
    """Abstand zum Rumpf ohne Falten und der Winkel w in Grad"""
    b, vo, hi = weich(z, tab)
    yy = y - .004
    v = np.where(yy < 0, vo, hi)
    ax, ay = np.abs(x) / b, np.abs(yy) / v
    q = np.maximum((ax ** (2 / E) + ay ** (2 / E)) ** (E / 2), 1e-3)
    rr = np.sqrt(x * x + yy * yy)
    d = rr * (1 - 1 / np.maximum(q, .05))
    w = np.degrees(np.arctan2(np.sign(x) * ax ** (1 / E), -np.sign(yy) * ay ** (1 / E)))
    return d, w


def haengt(stufe, w):
    """So weit hängt das Hemd unter die Gürtelmitte, in Metern. Unter 0 steckt es in der Hose."""
    s = np.abs(w)
    if stufe == 1:
        return np.full_like(w, -.2)
    zipfel = .034 * gl(s, 30, 22) + .038 * gl(s, 180, 46) - .046 * gl(s, 92, 30) - .085 * np.maximum(0, 1 - s / 8)
    if stufe == 2:
        return .150 * gl(w, -34, 24) - .055
    if stufe == 3:
        return .20 * rampe(16, -26, w) * rampe(-196, -150, w) + .10 * rampe(150, 182, w) - .05 + zipfel
    return .175 + zipfel + .030 * np.sin(np.radians(w + 60))


# ---------- Gewichte ----------
STUFEN_Z = (('Hips', .97), ('Spine', 1.10), ('Chest', 1.25), ('UpperChest', 1.38))


def sr(a, b, x):
    t = max(0.0, min(1.0, (x - a) / (b - a)))
    return t * t * (3 - 2 * t)


def g_rumpf(z):
    if z <= STUFEN_Z[0][1]:
        return {'Hips': 1.0}
    for (a, za), (b, zb) in zip(STUFEN_Z, STUFEN_Z[1:]):
        if z <= zb:
            t = (z - za) / (zb - za)
            return {a: 1 - t, b: t}
    return {'UpperChest': 1.0}


def g_hose(p):
    """Becken, Ansatz und Bein gehen ohne Stufe ineinander über, der Schritt hängt an beiden Beinen und am Becken"""
    x, y, z = p
    if z > .985:
        return g_rumpf(z)
    bein = 1 - sr(.735, .955, z + .02 * abs(y) / .11)
    breit = .010 + .045 * sr(.78, .92, z)
    li = sr(-breit, breit, x)
    knie = 1 - sr(.425, .575, z)
    g = {'Hips': 1 - bein}
    for s, a in (('Left', li), ('Right', 1 - li)):
        if a > 0:
            g[s + 'UpperLeg'] = bein * a * (1 - knie)
            g[s + 'LowerLeg'] = bein * a * knie
    return {k: w for k, w in g.items() if w > .002}


def g_hemd(p):
    x, y, z = p
    if z < .985 and abs(x) < .25:
        return g_hose(p) if z < .955 else g_rumpf(z)
    ax, s = abs(x), 'Left' if x > 0 else 'Right'
    hoch = sr(1.29, 1.42, z)
    zur = sr(.05, .15, ax) * sr(1.32, 1.43, z) * .75
    arm = sr(.135, .245, ax) * hoch if ax < .245 else 1.0
    ell = sr(.405, .515, ax)
    g = {k: w * (1 - zur) * (1 - arm) for k, w in g_rumpf(z).items()}
    g[s + 'Shoulder'] = zur * (1 - arm)
    g[s + 'UpperArm'] = arm * (1 - ell)
    g[s + 'LowerArm'] = arm * ell
    return {k: w for k, w in g.items() if w > .002}


def g_hals(p):
    z = p[2]
    if z < 1.50:
        return {'UpperChest': 1.0} if z < 1.47 else {'UpperChest': 1 - (z - 1.47) / .03 * .5, 'Neck': (z - 1.47) / .03 * .5}
    if z < 1.535:
        t = (z - 1.50) / .035
        return {'UpperChest': .5 * (1 - t), 'Neck': .5 + .5 * t}
    t = min(1, (z - 1.535) / .055)
    return {'Neck': 1 - t, 'Head': t}


# ---------- Hemd ----------
OFFEN = ((1.30, 0.0), (1.325, .010), (1.35, .030), (1.42, .046), (1.47, .064), (1.52, .080))
R = .052
# Ärmel: Abstand vom Schultergelenk, Halbmesser oben-unten und vorn-hinten
AERMEL = ((-.12, (.052, .070)), (-.06, (.058, .070)), (.0, (.066, .078)), (.05, (.064, .073)), (.12, (.064, .069)), (.20, (.067, .071)), (.26, (.064, .068)), (.34, (.064, .068)))
STREIFEN = ((78, 22, .019), (98, 50, .017), (104, 150, .016), (84, 168, .015))


def hemd_feld(stufe):
    kn1, kn2 = grate(11 + stufe, .115, 8, (1.0, 1.0, 1.35)), grate(31 + stufe, .062, 9)
    welle = wellen(5 + stufe, .16)
    kn3 = grate(71, .10, 8, (1.6, 1, 1))

    def falten(x, y, z, w):
        s = np.abs(w)
        a = .021 * gl(z, .988, .040) * (1 - rampe(-.03, .02, haengt(stufe, w)) * .8)
        t = np.clip((1.40 - z) / .42, 0, 1)
        for w0, w1, st in STREIFEN:
            m = w0 + (w1 - w0) * t
            huelle = np.sin(math.pi * np.minimum(1, t * 1.15 + .12))
            a = a + st * huelle * (gl(s, m, 6.5) - .35 * gl(s, m + 12, 7))
        a = a + .0072 * zick(z * 10.5 + w * .012 + .25 * welle(x, y, z)) * np.maximum(0, 1 - np.abs(z - 1.10) / .15)
        a = a + .0055 * zick(w / 19.0 + .4 * np.sin(w / 33)) * gl(z, .985, .035)
        # Rücken: Sattelnaht und die Falte in der Mitte, dazu die Mulde am Rückgrat
        hinten = rampe(105, 135, s)
        a = a - .0065 * gl(s, 180, 15) * gl(z, 1.18, .16) + .0035 * hinten * rampe(1.392, 1.397, z)
        a = a + .0045 * rampe(174.6, 176, s) * rampe(1.10, 1.34, z) * (1 - rampe(1.391, 1.394, z))
        m = rampe(.965, 1.03, z) * (1 - rampe(1.43, 1.48, z))
        return a + m * (.0075 * kn1(x, y, z) + .0038 * kn2(x, y, z) - .003 + .004 * welle(x, y, z))

    def f(x, y, z):
        d, w = feld_rumpf(x, y, z, RUMPF)
        off = np.interp(z, [q[0] for q in OFFEN], [q[1] for q in OFFEN])
        spalt = rampe(off + .0035, off - .0005, np.abs(x)) * (y < 0) * (z > 1.302)
        innen = gl(z, 1.36, .05) * .003 * (np.abs(x) < .03)
        d = d - falten(x, y, z, w) * (1 - spalt) + spalt * (.0095 - innen)
        d = smax(d, .932 - z, .002)
        # Ärmel
        ax = np.abs(x) - .19
        rz, ry = weich(ax, AERMEL)
        th = np.arctan2(y, z - 1.45)
        sch = ax + .005 * np.sin(th * 1 + np.sign(x)) + .003 * welle(x * 2, y * 2, z * 2)
        rolle = .0085 * rampe(.212, .217, sch) - .0045 * gl(sch, .2585, .0035) + .0040 * rampe(.259, .264, sch) + .0035 * np.sin(np.clip((sch - .215) / .046, 0, 2) * math.pi) * (sch > .215)
        auf_ = 1 - rampe(.200, .214, sch)
        knick = (.0085 * zick(ax * 21 + .17 * np.cos(th) + .5 * welle(x, y, z)) * gl(ax, .165, .062)
                 + .0060 * zick(ax * 15 + .30 * np.cos(th - .6)) * gl(ax, .035, .040)
                 + .0065 * kn3(x, y, z) + .003 * kn2(x, y, z) - .002) * auf_
        q = np.sqrt(((z - 1.45) / rz) ** 2 + (y / ry) ** 2)
        rr = np.sqrt((z - 1.45) ** 2 + y * y)
        arm = rr * (1 - 1 / np.maximum(q, .05)) - knick - rolle
        arm = smax(arm, sch - .309, .004)
        arm = smax(arm, -(np.maximum(rr - .0555, .288 - ax)), .003)
        arm = np.maximum(arm, -.13 - ax)
        d = smin(d, arm, .036)
        if stufe > 1:
            sd, sw = feld_rumpf(x, y, z, SCHOSS)
            h = haengt(stufe, sw)
            unten = .955 - z
            # Lose Falten, die unten aufgehen, und ein eingerollter Saum
            sd = sd - (.0095 * zick(sw / 27 + .35 * welle(x, y, z)) * rampe(.0, .16, unten) + .005 * kn1(x, y, z) + .004 * welle(x, y, z) + .0022 * gl(unten - h, -.008, .006))
            heraus = rampe(-.028, .010, h)
            sd = sd + .034 * (1 - heraus)
            schale = smax(sd, -(sd + .0048), .001)
            schale = np.maximum(schale, unten - h)
            schale = np.maximum(schale, z - 1.005)
            d = smin(d, schale, .010)
        return d
    return f


def hemd_farbe(stufe):
    def f(m, n):
        off = np.interp(m.z, [q[0] for q in OFFEN], [q[1] for q in OFFEN])
        if m.y < 0 and m.z > 1.315 and abs(m.x) < off + .0012 and m.z < 1.53:
            tief = auf(m.z, math.degrees(math.asin(max(-1, min(1, m.x / .19)))), -.004).y
            if m.y > tief:
                return HAUT_, HAUT, T_HEMD
        return HEMD, STOFF, T_HEMD
    return f


def an_rumpf(g, z, w, weit=.09):
    """Trifft das fertige Hemd oder die Hose von außen: (Ort, Normale)"""
    p = auf(z, w, weit)
    r = Vector((p.x, p.y - .004, 0))
    tr = g.strahl(p, -r, weit * 2.4)
    return tr or (auf(z, w), r.normalized())


def linie(g, punkte, n=1):
    return [an_rumpf(g, z, w) for z, w in punkte]


def aufnaeher(g, p, n, hoch, breite, hoehe, form, dick, col, nx=4, ny=4, offen=.0, rahmen=1.0, dreh_=0.0):
    """Aufgesetzte Tasche: Netz, das sich der Fläche anschmiegt, mit Kante. form(s, t) -> (s, t) verzerrt das Rechteck, offen: so weit steht die Oberkante ab"""
    b = g.b
    n = Vector(n).normalized()
    v = (Vector(hoch) - n * Vector(hoch).dot(n)).normalized()
    v = Matrix.Rotation(math.radians(dreh_), 3, n) @ v
    u = v.cross(n).normalized()
    reihen = []
    for j in range(ny + 1):
        r = []
        for i in range(nx + 1):
            s, t = form(i / nx * 2 - 1, j / ny)
            q = Vector(p) + u * s * breite / 2 + v * (t - .5) * hoehe
            tr = g.strahl(q + n * .05, -n, .10)
            r.append((tr or (q, n)) + (offen * t ** 3 * (1 - .5 * s * s),))
        reihen.append(r)
    aussen = [[q + m * (dick + o) for q, m, o in r] for r in reihen]
    ab, abf = len(b.v), len(b.f)
    idx = b.gitter(aussen, g.gew, col, lambda i, j: rahmen * (1.02 if (i + j) % 2 else .98), umkehren=True)
    b.zeige_nach(abf, n)
    b.flach.update(range(ab, len(b.v)))
    rand = [(0, i) for i in range(nx + 1)] + [(j, nx) for j in range(1, ny + 1)] + [(ny, i) for i in range(nx - 1, -1, -1)] + [(j, 0) for j in range(ny - 1, 0, -1)]
    for (a, c), (d, e) in zip(rand, rand[1:] + rand[:1]):
        fuss = [b._punkt(reihen[j][i][0] - reihen[j][i][1] * .001, b.gew[idx[j][i]]) for j, i in ((a, c), (d, e))]
        b.t = .82
        f = [idx[a][c], idx[d][e], fuss[1], fuss[0]]
        q = [b.v[k] for k in f]
        weg = sum(q, Vector()) / 4 - sum((z[0] for r in reihen for z in r), Vector()) / ((nx + 1) * (ny + 1))
        if (q[1] - q[0]).cross(q[2] - q[0]).dot(weg) < 0:
            f.reverse()
        b._flaeche(f, col)
    b.t = 1.0
    return reihen


def hemd(b, stufe, fein_):
    h = .0030 if stufe == 1 else .0024
    netz = groesstes(*vernetze(hemd_feld(stufe), (-.512, -.21, .70 if stufe > 1 else .925), (.512, .215, 1.545), h))
    dicht = lambda x, y, z: .18 + .5 * gl(np.abs(x), .19, .06) + .6 * gl(np.abs(x), .46, .05) + .3 * gl(z, .975, .04) * (np.abs(x) < .25)
    ziel = (2500, 8000)[fein_ - 1] + (0, 150, 550, 800)[stufe - 1] * (1, 2.4)[fein_ - 1]
    b.als(STOFF, T_HEMD)
    # Erst gleichmäßig, dann nach Gewicht. Reicht es nicht für glatte Stellen, zählt das Gewicht weniger
    vor = grob(*netz, ziel * 5)
    for stark in (1.0, .7, .45, .25, .1):
        p, f = grob(*vor, ziel, dicht, stark)
        if laengste_kante(p, f) < .15:
            break
    print('HEMD', stufe, len(f), stark, round(laengste_kante(p, f), 3), flush=True)
    abf = b.form((p, f), hemd_farbe(stufe), g_hemd)
    g = Grund(b, abf)
    S = (.024, .010)[fein_ - 1]
    vorn = lambda z, w: an_rumpf(g, z, w)
    # Knopfleiste: umgeschlagener Streifen, zwei Nähte, Knöpfe in gequälten Knopflöchern, einer fehlt
    zs = [.948 + (1.318 - .948) * i / 12 for i in range(13)]
    mitte = lambda z: -1.6 + 1.1 * math.sin(z * 21)
    b.als(STOFF, T_HEMD)
    streifen(g, [vorn(z, mitte(z)) for z in zs], .038, .0036, HEMD, .86, S)
    for d in (-5.0, 5.0):
        g.naht([vorn(z, mitte(z) + d) for z in zs], .0016, .0042, HEMD, .72, S, stich=(.006, .004) if fein_ > 1 else None)
    for i, z in enumerate((1.292, 1.222, 1.152, 1.082, 1.012, .962)):
        p, n = vorn(z, mitte(z))
        p = p + n * .0036
        q = vorn(z + .001, mitte(z) + 5.5)[0] + n * .0042
        b.als(STOFF, T_HEMD)
        strich_(b, [p - (q - p) * .55, q], .0034, n, '#8d8478', g.gew(p), .62)
        if i == 2:
            # Ab ist er, nur der Faden hängt noch
            strich_(b, [p, p + Vector((.004, -.003, -.010)), p + Vector((.001, -.004, -.022))], .0013, n, '#8d8478', g.gew(p), .9)
            continue
        b.als(LACK, T_HEMD)
        g.scheibe(p, n, .0076, .0034, '#8d8478', 7 if fein_ == 1 else 12, 4 if fein_ > 1 else 0)
    b.als(STOFF, T_HEMD)
    # Brusttasche mit umgenähter Oberkante, ein Kuli steckt darin
    p, n = vorn(1.306, 34)
    form = lambda s, t: (s, t if t > .02 else -.0 - .16 * (1 - abs(s)))
    aufnaeher(g, p, n, Z, .074, .082, form, .0032, HEMD, (4, 6)[fein_ - 1], (4, 6)[fein_ - 1], offen=.006)
    q, m = vorn(1.337, 34)
    rechts = Z.cross(m).normalized()
    q = q + m * .0078
    streifen(g, [(q - rechts * .036, m), (q, m), (q + rechts * .036, m)], .014, .0016, HEMD, 1.05, .02, fest=True)
    b.als(LACK)
    k = q + rechts * .012 - m * .003
    gq = g.gew(k)
    runde(b, [(k - Z * .02, rechts, m, .0042, .0042, gq), (k + Z * .026, rechts, m, .0044, .0044, gq), (k + Z * .030, rechts, m, .0030, .0030, gq)], '#2f5f9a', 6)
    b.kasten(k + m * .0062 + Z * .010, (.0032, .0024, .030), '#c9ced6', gq)
    b.als(STOFF, T_HEMD)
    # Nähte: Ärmelansatz, Schulter, Sattel hinten, Seiten
    for v in (1, -1):
        ring = []
        for i in range((14, 22)[fein_ - 1] + 1):
            a = math.tau * i / (14, 22)[fein_ - 1]
            o = Vector((v * (.176 + .010 * math.cos(a)), math.sin(a) * .20, 1.45 + math.cos(a) * .20))
            z_ = Vector((v * .172, 0, 1.45))
            tr = g.strahl(o, z_ - o, .3)
            if tr and tr[0].z > 1.392:
                ring.append(tr)
        ring.sort(key=lambda q: math.atan2(q[0].y, q[0].z - 1.36))
        g.naht(ring, .0050, .0016, HEMD, .80, S)
        g.naht([vorn(z, v * 92) for z in (1.36, 1.28, 1.2, 1.1, 1.0)], .0036, .0010, HEMD, .74, S * 1.5)
        # Naht am Ärmel entlang
        for grad in (200,):
            pts = []
            for d in (.03, .08, .13, .19):
                a = math.radians(grad)
                o = Vector((v * (.19 + d), math.sin(a) * .15, 1.45 + math.cos(a) * .15))
                tr = g.strahl(o, Vector((v * (.19 + d), 0, 1.45)) - o, .3)
                if tr:
                    pts.append(tr)
            g.naht(pts, .0034, .0010, HEMD, .74, S * 1.5)
    g.naht([vorn(1.3935 + .004 * math.cos(math.radians(w)), w) for w in range(112, 249, 8)], .0042, .0012, HEMD, .78, S)
    # Haare und Schlüsselbeine im Ausschnitt
    zf = random.Random(8)
    b.als(HAAR)
    for i in range((14, 40)[fein_ - 1]):
        z = zf.uniform(1.345, 1.43)
        x = zf.uniform(-1, 1) * (np.interp(z, (1.32, 1.35, 1.42), (.0, .022, .034)))
        tr = g.strahl((x, -.3, z), (0, 1, 0), .5)
        if tr:
            q, n = tr
            s = Vector((zf.uniform(-.007, .007), -.0035, -zf.uniform(.009, .015)))
            strich_(b, [q + n * .0006, q + n * .003 + s * .6, q + n * .002 + s], .0021, n, HAAR_, g.gew(q), zf.uniform(.85, 1.15))
    b.als(STANDARD)
    beflecke(g, FLECKEN[stufe - 1], 77, lambda p: abs(p.x) < .26 and (p.z < 1.31 or p.y > 0 or abs(p.x) > .07))
    return g


def beflecke(g, zahl, saat, wo=None, gross=(.010, .026)):
    """Flecken, gleichmäßig über die Fläche verteilt. Die ersten bleiben von Stufe zu Stufe an ihrem Platz."""
    b = g.b
    z = random.Random(saat)
    lang = [(b.v[f[1]] - b.v[f[0]]).cross(b.v[f[2]] - b.v[f[0]]).length for f in g.f]
    b.als(STOFF, T_NICHTS)
    n = 0
    zu = 0
    while n < zahl and zu < 4000:
        zu += 1
        f = z.choices(g.f, lang)[0]
        p = sum((b.v[i] for i in f), Vector()) / 3
        nr = z.random()
        if wo and not wo(p):
            continue
        m = (b.v[f[1]] - b.v[f[0]]).cross(b.v[f[2]] - b.v[f[0]]).normalized()
        r = z.uniform(*gross)
        c = FLECKFARBEN[int(nr * 4)]
        g.fleck(p, m, r, c, 6 if r < .02 else 8, n * 7 + 3, 1.0, .0012)
        if r > .017:
            # Spritzer daneben
            for i in range(2):
                u = Vector((z.uniform(-1, 1), z.uniform(-1, 1), z.uniform(-1.4, .4))) * r * 1.5
                tr = g.nah(p + u - m * u.dot(m))
                if tr[0]:
                    g.fleck(tr[0], tr[1], r * .22, c, 5, n * 5 + i)
        n += 1
    b.als(STANDARD)


def strich_(b, punkte, breite, nach, col, g=None, t=1.0):
    """Flacher Strich, zu den Enden schmaler, ohne Schatten zu werfen: Haare, Fäden, Adern"""
    p = [Vector(q) for q in punkte]
    n = Vector(nach).normalized()
    ab = len(b.v)
    kanten = []
    for i, q in enumerate(p):
        d = (p[min(len(p) - 1, i + 1)] - p[max(0, i - 1)]).normalized()
        s = d.cross(n).normalized() * breite / 2 * (.3 if i in (0, len(p) - 1) and len(p) > 2 or i == len(p) - 1 else 1)
        kanten.append((q + s, q - s))
    b.t = t
    for i in range(len(p) - 1):
        gw = g(p[i]) if callable(g) else g
        b.plaettchen([kanten[i][0], kanten[i][1], kanten[i + 1][1], kanten[i + 1][0]], n, col, gw)
    b.flach.update(range(ab, len(b.v)))
    b.t = 1.0


def streifen(g, w, breit, hoch, col, t=1.0, schritt=.012, fest=False, flanke=.0012):
    """Breites Band, das auf der Fläche liegt: vier Punkte quer, senkrechte Kanten. fest: genau durch die Punkte"""
    b = g.b
    w = w if fest else g.weg(w, schritt * 1.6)
    reihen = []
    ab = len(b.v)
    for i, (p, n) in enumerate(w):
        d = (w[min(len(w) - 1, i + 1)][0] - w[max(0, i - 1)][0]).normalized()
        q = d.cross(n).normalized() * breit / 2
        ger = []
        for s in (-1, -.35, .35, 1):
            o = p + q * s
            tr = None if fest else g.strahl(o + n * .03, -n, .06)
            ger.append(tr[0] if tr else o)
        gw = g.gew(p)
        k = q.normalized() * flanke
        reihen.append([b._punkt(ger[0] - k - n * .0012, gw)] + [b._punkt(o + n * hoch, gw) for o in ger] + [b._punkt(ger[3] + k - n * .0012, gw)])
    abf = len(b.f)
    for i, (r, s) in enumerate(zip(reihen, reihen[1:])):
        for j in range(5):
            b.t = t * (.74, 1.0, 1.05, 1.0, .78)[j] * (1.02 if i % 2 else .98)
            f = [r[j], s[j], s[j + 1], r[j + 1]]
            b._flaeche(f, col)
    m_ = sum((n for _, n in w), Vector())
    b.zeige_nach(abf, lambda q: g.nah(q)[1])
    for r, um in ((reihen[0], False), (reihen[-1], True)):
        b.t = t * .8
        b._flaeche(list(reversed(r)) if um else list(r), col)
    b.t = 1.0
    b.flach.update(range(ab, len(b.v)))


def doppelt(b, reihen, dick, gew, col, toene=None, innen=.72):
    """Tuch mit Dicke: vorn das Netz, hinten dasselbe nach innen versetzt, dazu die Kanten"""
    z, s = len(reihen), len(reihen[0])
    P = [[Vector(q) for q in r] for r in reihen]
    def norm(i, j):
        a, c = P[min(z - 1, i + 1)][j] - P[max(0, i - 1)][j], P[i][min(s - 1, j + 1)] - P[i][max(0, j - 1)]
        return c.cross(a).normalized()
    N = [[norm(i, j) for j in range(s)] for i in range(z)]
    a = b.gitter(P, gew, col, toene)
    H = [[P[i][j] - N[i][j] * dick for j in range(s)] for i in range(z)]
    c = b.gitter(H, gew, col, lambda i, j: innen, umkehren=True)
    rand = [(0, j) for j in range(s)] + [(i, s - 1) for i in range(1, z)] + [(z - 1, j) for j in range(s - 2, -1, -1)] + [(i, 0) for i in range(z - 2, 0, -1)]
    for (i, j), (k, l) in zip(rand, rand[1:] + rand[:1]):
        b.t = .95
        b._flaeche([a[k][l], a[i][j], c[i][j], c[k][l]], col)
    b.t = 1.0


def kragen(b, stufe, fein_):
    """Steg um den Hals, darüber gefaltet der Kragen mit zwei langen Ecken, die rechte steht hoch"""
    n = (18, 34)[fein_ - 1]
    b.als(STOFF, T_HEMD)
    kante = ((26, (.044, -.146, 1.398)), (40, (.088, -.122, 1.436)), (66, (.118, -.052, 1.474)), (100, (.112, .034, 1.492)), (140, (.078, .092, 1.496)), (180, (.0, .114, 1.494)))
    ks = [np.array([q[0] for q in kante], np.float32)] + [np.array([q[1][i] for q in kante], np.float32) for i in range(3)]
    kipp = {1: .010, 2: .018, 3: .030, 4: .046}[stufe]
    def aussen(w):
        s = abs(w)
        x, y, z = (float(np.interp(s, ks[0], k)) for k in ks[1:])
        if w < 0:
            t = sr(74, 26, s)
            z, y, x = z + kipp * t, y - kipp * .55 * t, x + kipp * .25 * t
        return Vector((math.copysign(x, w), y, z))
    reihen = []
    ws = [26 + (334 - 26) * i / n for i in range(n + 1)]
    fold = lambda w: 1.550 - .024 * sr(80, 26, abs(w)) + .003 * math.sin(w * .11)
    wackel = random.Random(3)
    for k in range(3):       # Steg von unten nach oben, innen
        r = []
        for w in ws:
            w_ = w if w <= 180 else w - 360
            t = k / 2
            rr = .083 - .011 * t
            z = 1.480 + (fold(w_) - 1.480) * t - .010 * sr(80, 26, abs(w_)) * (1 - t)
            r.append(Vector((math.sin(math.radians(w)) * rr, .008 - math.cos(math.radians(w)) * rr * .97, z)))
        reihen.append(r)
    ns = (4, 7)[fein_ - 1]
    for k in range(ns + 1):  # über die Kante nach außen
        t = k / ns
        r = []
        for w in ws:
            w_ = w if w <= 180 else w - 360
            a = Vector((math.sin(math.radians(w)) * .0775, .008 - math.cos(math.radians(w)) * .0755, fold(w_) + .003 - .004 * (t > 0)))
            e = aussen(w_)
            q = a.lerp(e, t)
            au = Vector((q.x, q.y - .008, 0)).normalized()
            q += au * (.010 * math.sin(math.pi * t) + .0018 * math.sin(w * .23 + t * 3)) + Z * .004 * math.sin(math.pi * t)
            r.append(q)
        reihen.append(r)
    # reihen laufen vom Hals nach außen, die Vorderseite ist oben und außen
    def gw(p):
        return {'UpperChest': 1.0} if p.z < 1.50 else {'UpperChest': .82, 'Neck': .18}
    doppelt(b, list(reversed(reihen)), .0034, gw, HEMD, lambda i, j: 1.0 if i < ns else (.90 if i == ns else .78), .68)
    # Kante abgesteppt, der oberste Knopf ist offen
    rand = [aussen(w if w <= 180 else w - 360) for w in ws]
    innen_ = [reihen[-2][i] for i in range(n + 1)]
    pts = [a.lerp(c, (.14, .10)[fein_ - 1]) for a, c in zip(rand, innen_)]
    for i in range(len(pts) - 1):
        m = Vector((pts[i].x * .7, pts[i].y - .02, .10)).normalized()
        d = pts[i + 1] - pts[i]
        for s in ((0, 1),) if fein_ == 1 else ((.05, .42), (.55, .92)):
            strich_(b, [pts[i] + d * s[0] + m * .0016, pts[i] + d * s[1] + m * .0016], .0016, m, HEMD, gw(pts[i]), .70)
    b.als(STANDARD)


def krawatte(b, g, stufe, fein_):
    """Knoten, lange Zunge mit Mittelgrat und Futter, dahinter das kurze Ende. Liegt auf dem Hemd, je Stufe schiefer und lockerer."""
    b.als(LACK, T_KRAWATTE)
    schief, locker = math.radians(SCHIEF[stufe - 1]), LOCKER[stufe - 1]
    def lage(x, z):
        """Wie _lockere() im Spiel: um den Knoten gedreht und nach unten gerutscht"""
        dx, dz = x, z - 1.44
        return x * math.cos(schief) - dz * math.sin(schief), 1.44 + dx * math.sin(schief) + dz * math.cos(schief) - locker
    def vorn(x, z):
        """Vorderste Stelle ringsum, damit sie über Knöpfen und Falten liegt"""
        y = 0
        for dx, dz in ((0, 0), (.018, 0), (-.018, 0), (0, .018), (0, -.018)):
            tr = g.strahl((x + dx, -.32, z + dz), (0, 1, 0), .5)
            if tr:
                y = min(y, tr[0].y)
        return y
    def gw(p):
        g_ = g_rumpf(p.z)
        return g_
    achs = Vector((math.cos(schief), 0, math.sin(schief)))
    hoch = Vector((-math.sin(schief), 0, math.cos(schief)))
    def zunge(reihen, dick, y0, wellig, saat):
        """reihen: (x, z, halbe Breite) von oben nach unten vor dem Drehen"""
        ys = []
        for x, z, br in reihen:
            X_, Z_ = lage(x, z)
            ys.append(vorn(X_, Z_) - y0)
        # Stoff hängt zwischen den höchsten Stellen durch
        for _ in range(3):
            ys = [min(ys[i], (ys[max(0, i - 1)] + ys[min(len(ys) - 1, i + 1)]) / 2) for i in range(len(ys))]
        zf = random.Random(saat)
        idx = []
        sp = (5, 9)[fein_ - 1]
        for (x, z, br), y, i in zip(reihen, ys, range(99)):
            X_, Z_ = lage(x, z)
            m = Vector((X_, y, Z_))
            r = []
            for k in range(sp):
                s = k / (sp - 1) * 2 - 1
                w_ = wellig * math.sin(i * 1.3 + s * 2.2 + saat)
                r.append(b._punkt(m + achs * br * s + Y * (abs(s) ** 1.6 * dick * .8 - dick * (1 - abs(s) ** 1.3) + w_), gw(m)))
            hinten = [b._punkt(m + achs * br * s + Y * (dick * .9 + .003), gw(m)) for s in (.92, -.92)]
            idx.append(r + hinten)
        n = len(idx[0])
        abf = len(b.f)
        for i in range(len(idx) - 1):
            for j in range(n):
                k = (j + 1) % n
                b.t = (1.05 - .20 * abs(j / (sp - 1) * 2 - 1)) * zf.uniform(.95, 1.05) if j < sp - 1 else .62
                q = [idx[i][j], idx[i + 1][j], idx[i + 1][k], idx[i][k]]
                for d in ((q[0], q[1], q[2]), (q[0], q[2], q[3])) if (i + j) % 2 else ((q[0], q[1], q[3]), (q[1], q[2], q[3])):
                    b._flaeche(list(d), TUCH)
        b.t = .8
        b._flaeche(list(reversed(idx[0])), TUCH)
        b._flaeche(list(idx[-1]), TUCH)
        b.t = 1.0
        b.richte(abf)
        return idx, ys
    k = (1, 2)[fein_ - 1]
    n = 13 * k
    grund_ = ((1.402, .004, .013), (1.36, .007, .021), (1.30, .010, .027), (1.20, .018, .036), (1.11, .026, .042), (1.03, .030, .0455), (1.022, .0305, .046), (.985, .033, .0015))
    zt = [1.404 + (1.026 - 1.404) * i / (n - 1) for i in range(n)] + ([1.014, 1.0] if fein_ > 1 else [1.004]) + [.984]
    lin = lambda z, s: float(np.interp(-z, [-q[0] for q in grund_], [q[s] for q in grund_]))
    # Hinten schaut das kurze Ende hervor
    zk = [1.404 + (1.10 - 1.404) * i / (7 * k - 1) for i in range(7 * k)] + [1.070]
    zunge([(lin(z, 1) - .010 * sr(1.40, 1.10, z), z, .013 + .009 * sr(1.38, 1.12, z) if z > 1.071 else .001) for z in zk], .003, .005, .0008, 4)
    idx, ys = zunge([(lin(z, 1), z, lin(z, 2)) for z in zt], .0085, .011, .0014, 1)
    # Querfalten und die Naht über der Spitze
    for z0, d in ((1.335, .010), (1.215, -.012), (1.098, .014), (1.052, -.006)):
        x, br = lin(z0, 1), lin(z0, 2)
        pts = []
        for s in (-.9, -.4, .1, .55):
            X_, Z_ = lage(x + br * s, z0 + d * s)
            tr = [q for q in (Grund(b, 0).strahl((X_, -.34, Z_), (0, 1, 0), .5),) if q]
            if tr:
                pts.append(tr[0][0] + Y * -.0008)
        if len(pts) > 2:
            strich_(b, pts, .0045, -Y, TUCH, gw(pts[0]), .66)
    # Knoten: unten eng, oben breit, mit Delle und schräger Falte
    X_, Z_ = lage(0, 1.44)
    yk = min(vorn(X_, Z_ - .02), -.118) - .010
    ring = []
    for dz, br, di in ((-.044, .0135, .0105), (-.034, .0185, .0150), (-.014, .0245, .0185), (.006, .0290, .0185), (.018, .0285, .0150), (.024, .0215, .0080)):
        m = Vector((X_, yk + .012, Z_)) + hoch * dz
        ring.append((m, achs, Y, br, di, 'UpperChest'))
    if fein_ > 1:
        ring = [r for a, c in zip(ring, ring[1:]) for r in (a, (a[0].lerp(c[0], .5), achs, Y, (a[3] + c[3]) / 2 * 1.02, (a[4] + c[4]) / 2 * 1.04, 'UpperChest'))] + [ring[-1]]
    runde(b, ring, TUCH, (9, 16)[fein_ - 1], toene=lambda i, j: (1.04, .92, 1.0)[(i * 2 + j) % 3], schief=.25)
    f = [Vector((X_, yk - .0072, Z_)) + achs * x + hoch * z for x, z in ((-.018, .012), (-.004, .002), (.013, -.018))]
    f = [Vector((q.x, yk + .012 - .0190 * math.sqrt(max(0, 1 - ((q.x - X_) / .029) ** 2)), q.z)) for q in f]
    strich_(b, f, .0040, -Y, TUCH, 'UpperChest', .60)
    # Schlaufe unter dem Kragen um den Hals
    for v in (1, -1):
        q = Vector((X_, yk + .010, Z_)) + achs * v * .018 + hoch * .016
        pts = [q, Vector((v * .046, -.098, 1.478 - locker * .5)), Vector((v * .066, -.064, 1.512 - locker * .2)), Vector((v * .073, -.020, 1.528))]
        r = []
        for i, p in enumerate(pts):
            d = (pts[min(3, i + 1)] - pts[max(0, i - 1)]).normalized()
            au = Vector((p.x, p.y - .01, 0)).normalized()
            u = d.cross(au).normalized()
            r.append((p, u, u.cross(d), .0125, .0032, 'UpperChest'))
        runde(b, r, TUCH, 6, toene=lambda i, j: .9 + .06 * (j % 3))
    b.als(STANDARD)


# ---------- Arme und Hals ----------
def g_arm(p):
    s = 'Left' if p[0] > 0 else 'Right'
    e = sr(.405, .515, abs(p[0]))
    return {s + 'UpperArm': 1 - e, s + 'LowerArm': e} if e < 1 else {s + 'LowerArm': 1.0}


def arm_feld(v, ganz=False):
    P = lambda d, dy=0, dz=0: (v * (.19 + d), dy, 1.45 + dz)
    welle = wellen(9, .05)
    ober = zug([(P(-.05, 0, -.012), .050), (P(.03, 0, .004), .058), (P(.10, 0, .002), .052), (P(.16, -.006, 0), .053), (P(.23), .044), (P(.28), .046)], .03)
    unter = zug([(P(.24), .046), (P(.275, 0, 0), .0475), (P(.33, 0, .004), .0535), (P(.39, 0, .003), .0505), (P(.45), .0425), (P(.505), .0365), (P(.56), .0350)], .03)
    ellen = kugel(P(.268, .040, 0), .018)
    knoechel = kugel(P(.512, .016, .026), .0125)
    muskel = kapsel(P(.30, -.030, .012), P(.40, -.020, .012), .030, .016)
    def f(x, y, z):
        yy = y / 1.07
        d = smin(unter(x, yy, z), smin(ellen(x, y, z), muskel(x, y, z), .02), .03)
        d = smin(d, knoechel(x, y, z), .016)
        ax = np.abs(x) - .19
        # Sehnen am Handgelenk innen, Adern oben
        d = d - .0022 * rampe(.44, .50, ax) * (gl(y, .008, .0045) + gl(y, -.008, .0045)) * (z < 1.45)
        d = d + rille(ax, y, ((.30, .020), (.35, .016), (.40, .002), (.45, .008), (.52, .004)), .0038, -.0026, .3) * (z > 1.45)
        d = d + rille(ax, y, ((.35, -.014), (.40, -.020), (.455, -.010), (.50, -.014)), .0034, -.0022, .3) * (z > 1.45)
        if ganz:
            d = smin(d, ober(x, yy, z), .03)
            d = np.maximum(d, -.04 - ax)
        else:
            d = np.maximum(d, .235 - ax)
        return np.maximum(d - .0012 * welle(x, y, z), ax - .552)
    return f


def arme(b, fein_, ganz=False):
    for s, v in (('Left', 1), ('Right', -1)):
        xs = sorted((v * (.10 if ganz else .42), v * .748))
        netz = vernetze(arm_feld(v, ganz), (xs[0], -.08, 1.375), (xs[1], .085, 1.53), .0026)
        p, f = grob(*groesstes(*netz), ((400 if not ganz else 640), (1200 if not ganz else 1900))[fein_ - 1], lambda x, y, z: .15 + .5 * gl(np.abs(x), .46, .05))
        b.als(HAUT)
        fleckig = wellen(12, .07)
        def farbe_(m, n):
            q = fleckig(m.x, m.y, m.z)
            c = HAUT_ if q < .35 else wmix(HAUT_, '#c98468', min(.5, (q - .35) * 1.2))
            if math.hypot(m.y - .045, m.x - v * .458) < .026:
                c = wmix(HAUT_, '#c4705a', .42)
            return c, HAUT, T_NICHTS, (.92 if n.z < -.3 else 1.0)
        abf = b.form((p, f), farbe_, g_arm if not ganz else g_koerperarm)
        g = Grund(b, abf)
        zf = random.Random(21)
        b.als(HAAR)
        for i in range((20, 70)[fein_ - 1]):
            d, w = zf.uniform(.31, .51), zf.uniform(-1.3, 1.3)
            o = Vector((v * (.19 + d), math.sin(w) * .1, 1.45 + math.cos(w) * .1))
            tr = g.strahl(o, Vector((v * (.19 + d), 0, 1.45)) - o, .2)
            if tr:
                q, n = tr
                r = Vector((v * .010, math.sin(w) * .006 + zf.uniform(-.004, .004), -.004))
                strich_(b, [q + n * .0004, q + n * .003 + r * .6, q + n * .002 + r * 1.3], .0019, n, '#6b4a35', g.gew(q), zf.uniform(.85, 1.2))
        b.als(HAUT)
        for d, w, rr in ((.36, .5, .013), (.43, -.7, .010), (.49, .3, .008), (.40, 2.4, .012), (.33, -1.5, .007)):
            o = Vector((v * (.19 + d), math.sin(w) * .1, 1.45 + math.cos(w) * .1))
            tr = g.strahl(o, Vector((v * (.19 + d), 0, 1.45)) - o, .2)
            if tr:
                g.fleck(tr[0], tr[1], rr, '#a87858', 6, int(d * 99), .97, .0009, 1.3)
        # Ein alter Kratzer
        pts = []
        for d, w in ((.375, -.35), (.392, -.22), (.412, -.12)):
            o = Vector((v * (.19 + d), math.sin(w) * .1, 1.45 + math.cos(w) * .1))
            pts.append(g.strahl(o, Vector((v * (.19 + d), 0, 1.45)) - o, .2))
        if all(pts):
            g.naht(pts, .0034, .0006, '#b5554a', 1.0, .01, spitz=True)
    b.als(STANDARD)


def hals(b, fein_, bis=1.40):
    """Hals mit Adamsapfel und Sehnen, reicht vom Hemd bis in den Kopf"""
    haupt = zug([((0, .012, 1.38), .066), ((0, .010, 1.47), .0605), ((0, .008, 1.53), .0575), ((0, .004, 1.64), .056)], .03)
    apfel = kugel((0, -.050, 1.522), (.0135, .0165, .018))
    sehnen = [kapsel((v * .050, -.022, 1.590), (v * .012, -.057, 1.458), .0085, .0070) for v in (1, -1)]
    nacken = kapsel((0, .045, 1.44), (0, .046, 1.60), .036, .030)
    def f(x, y, z):
        d = smin(haupt(x, y, z), nacken(x, y, z), .03)
        for s in sehnen:
            d = smin(d, s(x, y, z), .010)
        d = smin(d, apfel(x, y, z), .008)
        for i, z0 in enumerate((1.500, 1.548)):
            d = d + .0016 * gl(z, z0 + .25 * y, .0030) * (y < .02)
        return np.maximum(d, np.maximum(bis - z, z - 1.60))
    p, t = grob(*vernetze(f, (-.09, -.09, bis - .01), (.09, .10, 1.61), .0025), (300, 900)[fein_ - 1])
    b.als(HAUT)
    b.form((p, t), lambda m, n: (HAUT_ if m.z < 1.545 or m.y > .03 else wmix(HAUT_, '#7a5a48', .12), HAUT, T_NICHTS), g_hals)
    b.als(STANDARD)


# ---------- Hose ----------
def bein_achse(v, z):
    t = (.93 - z) / .84
    return v * (.090 + .022 * t), .012 * rampe(.62, .40, z)


# Höhe, Halbmesser quer und längs
BEIN = ((.03, (.063, .074)), (.12, (.061, .070)), (.20, (.059, .068)), (.33, (.063, .074)), (.42, (.064, .072)), (.50, (.069, .079)), (.60, (.077, .087)), (.70, (.0815, .096)), (.80, (.085, .104)), (.90, (.080, .100)))


def hose_feld():
    kn, kn2, welle = grate(2, .130, 8, (1, 1, 1.4)), grate(6, .055, 8), wellen(3, .14)
    steg = kapsel((0, -.052, .772), (0, .060, .768), .034, .036)
    def f(x, y, z):
        d, w = feld_rumpf(x, y, z, BECKEN)
        s = np.abs(w)
        # Unter dem Gürtel gerafft, Sitzfalten hinten, Gesäß als flache Wölbung
        d = d - (.0045 * zick(w / 21 + .2) * gl(z, .925, .030) + .004 * gl(s, 150, 24) * gl(z, .865, .05))
        d = smax(d, .800 - z, .012)
        beine = None
        for v in (1, -1):
            cx, cy = bein_achse(v, z)
            rx, ry = weich(z, BEIN)
            px, py = (x - cx) * v, y - cy
            th = np.arctan2(px, -py)            # 0 vorn, + außen
            rr = np.sqrt(px * px + py * py)
            q = ((np.abs(px) / rx) ** 2.25 + (np.abs(py) / ry) ** 2.25) ** (1 / 2.25)
            a = np.abs(th)
            fal = (.0052 * gl(a, 0, .16) + .0042 * gl(a, math.pi, .18)) * rampe(.13, .26, z) * (1 - rampe(.70, .80, z)) * (.55 + .45 * np.sin(z * 31 + v))
            # Kniekehle und Knie, Stau über dem Schuh
            fal = fal + .0092 * zick(z * 20 + .35 * np.cos(th) + .2 * v + .4 * welle(x, y, z)) * gl(z, .490, .062) * (.45 - .45 * np.cos(th - math.pi) * -1 + .10)
            fal = fal + .0090 * zick(z * 21.5 + .42 * np.sin(th + .7 * v) + .3 * welle(x, y, z)) * gl(z, .112, .050)
            # Züge von innen am Schritt nach außen zur Hüfte
            fal = fal + .0060 * zick((z + px * .55) * 17 + .3 * v) * gl(z, .762, .050) * (py < 0) * (.4 + .6 * gl(px, -.03, .06))
            fal = fal + .0055 * zick((z - px * .5) * 15) * gl(z, .740, .055) * (py > 0)
            fal = fal + .0040 * kn(x, y, z) + .0012 * kn2(x, y, z) - .001 + .003 * welle(x, y, z)
            e = rr * (1 - 1 / np.maximum(q, .05)) - fal - .0014 * gl(z, .055, .010)
            e = smax(e, .040 + .010 * np.cos(th) * -.6 - z, .003)
            e = smax(e, z - .925, .01)
            # Unten offen, der Saum hat Dicke
            e = smax(e, -np.maximum(rr - .0515, z - .074), .002)
            beine = e if beine is None else smin(beine, e, .010)
        d = smin(d, beine, .042)
        # Der Schritt ist ein breiter Steg, keine Spalte
        d = smin(d, steg(x, y, z), .050)
        # Leisten: weiche Mulden statt einer Kante
        for v in (1, -1):
            d = d + rille(x * v, z, ((.030, .806), (.075, .848), (.128, .892)), .011, .0050, .3) * (y < -.02)
        d = d + rille(x, z, ((0, .795), (0, .87), (0, .93)), .0060, .0030, .2) * (y > .05)
        # Bund mit Kante
        d = d - .0030 * rampe(.9335, .9365, z)
        return np.maximum(d, z - .988)
    return f


def hose(b, stufe, fein_):
    netz = groesstes(*vernetze(hose_feld(), (-.215, -.16, .03), (.215, .17, .996), .0030))
    dicht = lambda x, y, z: .12 + .5 * gl(z, .50, .06) + .45 * gl(z, .83, .08) + .35 * gl(z, .10, .05)
    p, f = grob(*netz, (2100, 6600)[fein_ - 1], dicht)
    b.als(STOFF, T_HOSE)
    abf = b.form((p, f), lambda m, n: (HOSE_, STOFF, T_HOSE), g_hose)
    g = Grund(b, abf)
    S = (.032, .012)[fein_ - 1]
    vorn = lambda x, z, dy=1: g.strahl((x, -.3 * dy, z), (0, dy, 0), .6)
    w_ = lambda z, w: an_rumpf(g, z, w)
    nichtnull = lambda l: [q for q in l if q]
    # Hosenstall: Untertritt mit gebogener Naht, Mittelnaht
    g.naht(nichtnull([vorn(.004, z) for z in (.932, .90, .87, .84, .815)]), .0050, .0024, HOSE_, .70, S)
    g.naht(nichtnull([vorn(x, z) for x, z in ((.036, .932), (.036, .90), (.034, .872), (.026, .850), (.012, .836), (.004, .832))]), .0022, .0012, HOSE_, 1.35, S, stich=(.007, .004) if fein_ > 1 else None)
    g.naht(nichtnull([vorn(0, z, -1) for z in (.932, .90, .87, .84, .815)]), .0048, .0020, HOSE_, .68, S)
    for v in (1, -1):
        # Eingrifftaschen: Schlitz, umgeschlagene Kante, darunter helles Futter
        ta = [w_(z, v * w) for z, w in ((.930, 38), (.905, 48), (.878, 60), (.856, 74))]
        g.naht(ta, .0085, .0004, '#16141a', 1.0, S, hebt=.0008)
        ta2 = [w_(z, v * w) for z, w in ((.930, 34.5), (.904, 44.5), (.876, 56.5), (.853, 71))]
        g.naht(ta2, .0060, .0042, HOSE_, 1.22, S)
        g.naht([w_(z, v * w) for z, w in ((.929, 31), (.900, 41), (.871, 53), (.849, 68))], .0018, .0012, HOSE_, 1.4, S, stich=(.007, .004) if fein_ > 1 else None)
        if v < 0:
            q, n = ta[2]
            b.als(STOFF)
            g.fleck(q + n * .001, n, .011, '#b8b0a0', 7, 5, .9, .0030, .55)
            b.als(STOFF, T_HOSE)
        # Gesäßtaschen als Leiste mit Knopf
        hi = [w_(.892 + .002 * i, v * (128 + i * 9)) for i in range(5)]
        streifen(g, hi, .0145, .0026, HOSE_, 1.12, S)
        g.naht([(q - Z * .0005, n) for q, n in hi], .0022, .0030, '#141218', 1.0, S)
        q, n = w_(.874, v * 146)
        b.als(LACK, T_NICHTS)
        g.scheibe(q, n, .0060, .0030, '#1c1a20', (7, 12)[fein_ - 1], 4 if fein_ > 1 else 0, '#0c0b0e')
        b.als(STOFF, T_HOSE)
        # Seitennaht und Innennaht
        aussen, innen = [], []
        for z in (.90, .84, .78, .70, .62, .54, .46, .38, .30, .22, .14, .075):
            cx, cy = bein_achse(v, np.float32(z))
            aussen.append(g.strahl((float(cx) + v * .2, float(cy) + .010, z), (-v, 0, 0), .3))
            if z < .76:
                innen.append(g.strahl((float(cx) - v * .068 if z < .70 else 0.0, float(cy), z), (v, 0, 0), .06))
        g.naht(nichtnull(aussen), .0040, .0005, HOSE_, .74, S * 1.4)
        if len(nichtnull(innen)) > 3:
            g.naht(nichtnull(innen), .0034, .0005, HOSE_, .74, S * 1.6)
        # Abgesteppter Saum
        saum = []
        cx, cy = (float(q) for q in bein_achse(v, np.float32(.066)))
        for i in range(17):
            a = math.tau * i / 16
            o = Vector((cx + math.cos(a) * .15, cy + math.sin(a) * .15, .068))
            saum.append(g.strahl(o, Vector((cx, cy, .068)) - o, .2))
        g.naht(nichtnull(saum), .0026, .0012, HOSE_, .70, S)
        # Knie: hell gescheuert vom Knien, Staub
        q = vorn(float(bein_achse(v, np.float32(.47))[0]), .472)
        if q:
            b.als(STOFF)
            for dx, dz, rr, c in ((0, 0, .033, '#4d4745'), (.012, .020, .017, '#5b534e'), (-.018, -.022, .013, '#57504c')) if v > 0 else ((.004, .004, .024, '#45403f'), (-.010, -.018, .013, '#504a47')):
                g.fleck(q[0] + Vector((dx, 0, dz)), q[1], rr, c, 9, int(abs(dx) * 900) + 2, 1.0, .0011 + rr * .008)
            b.als(STOFF, T_HOSE)
    b.als(STANDARD)
    return g


def guertel(b, fein_):
    """Ledergürtel mit Fase, Schnalle mit Dorn, Löchern, Schlaufen und losem Ende"""
    n = (24, 44)[fein_ - 1]
    ws = [(i + .5) * 360 / n - 180 for i in range(n)]
    b.als(LEDER)
    prof = ((-.0215, .0120), (-.0205, .0195), (-.0160, .0222), (.0160, .0222), (.0205, .0195), (.0215, .0120))
    durch = lambda w: .0022 * math.sin(math.radians(w * 3)) - .003 * math.exp(-(w / 50) ** 2)
    reihen = [[auf(.955, w, a) + Z * (.006 + dz + durch(w)) for w in ws] for dz, a in prof]
    def ton(i, j):
        return (.6, .82, 1.0 if j % 2 else .92, 1.28, .8)[i]
    b.gitter(reihen, 'Hips', LEDER_, ton, zu=True)
    O = lambda w, a, dz=0: auf(.955, w, a) + Z * (.006 + dz + durch(w))
    def nor(w):
        q = O(w + 3, 0) - O(w - 3, 0)
        return q.cross(Z).normalized()
    # Naht an beiden Kanten
    stueck = (12, 4)[fein_ - 1]
    w = 9
    while w < 351:
        for dz in (-.0145, .0145):
            strich_(b, [O(w, .0226, dz), O(w + stueck * .55, .0226, dz)], .0013, nor(w), '#8a6440', 'Hips', 1.0)
        w += stueck
    # Loses Ende, das über die Schlaufe ragt
    ende = [auf(.955, w, .0262 + .0035 * math.sin((w - 6) / 36 * math.pi)) + Z * (.0055 - .010 * ((w - 6) / 38) ** 2) for w in (6, 13, 20, 27, 34, 40)]
    r = []
    for i, p in enumerate(ende):
        h = .0165 if i < 4 else (.0150 if i == 4 else .0070)
        r.append([p + Z * h, p + Z * h * .4, p - Z * h * .4, p - Z * h])
    r = [list(q) for q in zip(*r)]
    doppelt(b, r, -.0032, 'Hips', LEDER_, lambda i, j: (1.2, 1.0, .85)[i])
    b.als(STANDARD)
    for w in (18, 25, 32):
        g_ = auf(.955, w, .0318 + .0030 * math.sin((w - 6) / 36 * math.pi)) + Z * (.0055 - .010 * ((w - 6) / 38) ** 2)
        b.plaettchen([g_ + (O(w + 3, 0) - O(w - 3, 0)).normalized() * math.cos(a) * .0026 + Z * math.sin(a) * .0026 for a in [i * math.tau / 6 for i in range(6)]], nor(w), '#120b07', 'Hips')
    # Schnalle: gebrochener Rahmen, Dorn, Steg
    b.als(METALL)
    m = O(0, .0290)
    a, c = .0300, .0240
    rahmen = []
    ecken = [(-a, -c * .7), (-a * .8, -c), (a * .8, -c), (a, -c * .7), (a, c * .7), (a * .8, c), (-a * .8, c), (-a, c * .7)]
    ab, abv = len(b.f), len(b.v)
    k = len(ecken)
    for x, z in ecken:
        l = math.hypot(x, z)
        i_ = Vector((x - math.copysign(.0085, x) * (abs(x) > a * .5), 0, z - math.copysign(.0085, z) * (abs(z) > c * .5)))
        biege = lambda q: q + Y * (q.x ** 2 * 3.2)
        o = Vector((x, 0, z))
        rahmen.append([b._punkt(m + biege(q), 'Hips') for q in (o + Y * .004, o - Y * .0018, o.lerp(i_, .3) - Y * .0052, o.lerp(i_, .7) - Y * .0052, i_ - Y * .0018, i_ + Y * .004)])
    for i in range(k):
        r1, r2 = rahmen[i], rahmen[(i + 1) % k]
        for j in range(6):
            l = (j + 1) % 6
            b.t = (.75, 1.05, 1.20, .95, .70, .6)[j] * (1.06 if i % 2 else .96)
            b._flaeche([r1[j], r1[l], r2[l], r2[j]], '#d0a648' if j != 2 else '#e0bc60')
    b.richte(ab)
    b.t = 1.0
    q = m + Y * -.0046
    runde(b, [(q + X * -.024, Y, Z, .0028, .0030, 'Hips'), (q + X * -.006 - Y * .0018, Y, Z, .0026, .0028, 'Hips'), (q + X * .020, Y, Z, .0022, .0024, 'Hips'), (q + X * .0275, Y, Z, .0010, .0012, 'Hips')], '#f0cc70', 6)
    b.kasten(m + X * -.024 + Y * .001, (.0060, .0060, .044), '#b08a38', 'Hips')
    # Schlaufen der Hose, je mit umgenähten Enden
    b.als(STOFF, T_HOSE)
    for w in (-52, 52, -98, 98, -140, 140, 180):
        p, nn = O(w, .0236), nor(w)
        q = (O(w + 3, 0) - O(w - 3, 0)).normalized() * .0068
        reihe = [(p - nn * .012 - Z * .034, 0), (p - nn * .002 - Z * .030, 0), (p + nn * .0016 - Z * .020, 0), (p + nn * .0022, 0), (p + nn * .0016 + Z * .020, 0), (p - nn * .002 + Z * .0262, 0), (p - nn * .012 + Z * .029, 0)]
        ro = [[c_ - q, c_ - q * .3, c_ + q * .3, c_ + q] for c_, _ in reihe]
        doppelt(b, ro, .0022, 'Hips', HOSE_, lambda i, j: 1.0 + .22 * (j == 1) - .1 * (i in (0, 5)))
    b.als(STANDARD)


# ---------- Schuhe ----------
def schuh(b, v, fein_, socke_hoch=False):
    s = ('Left' if v > 0 else 'Right') + 'Foot'
    cx = v * .115
    aus_ = lambda x, y: ((x - cx) * v, y)   # + ist außen
    hw = ((-.176, 0.0), (-.170, .022), (-.155, .036), (-.118, .0485), (-.085, .0495), (-.03, .0425), (.02, .040), (.055, .0415), (.080, .034), (.092, .018), (.095, 0.0))
    spitz = lambda y: np.maximum(0, -y - .125) * .24
    def umriss(x, y, mehr=0.0):
        a, y_ = aus_(x, y)
        h = np.interp(y_, [q[0] for q in hw], [q[1] for q in hw])
        a = a - .006 * rampe(-.02, -.12, y_) * -1 - .006
        return np.abs(a) - h - mehr
    def sohle_(x, y, z):
        zz = z - spitz(y)
        d = umriss(x, y, .0035 * (zz > .0165) + .0015)
        boden = .010 * rampe(.034, .026, y) * rampe(-.030, .004, y)
        d = np.maximum(d, np.maximum(boden - zz, zz - .0235))
        if fein_ > 1:
            d = np.maximum(d, -np.maximum(np.maximum(np.abs(((y + 1) % .014) - .007) - .002, zz - .0032), -.2 + 0 * x))
        return d
    kappe = kugel((cx, -.116, .034), (.047, .056, .034))
    rist = zug([((cx, -.090, .034), .040), ((cx, -.045, .046), .0405), ((cx, .000, .062), .0400), ((cx, .034, .072), .0385)], .02)
    ferse = kapsel((cx, .046, .036), (cx, .044, .078), .0385, .0355)
    schaft = kapsel((cx, .026, .060), (cx, .030, .100), .0385, .0385)
    welle = wellen(14, .06)
    def ober(x, y, z):
        zz = z - spitz(y) * .9
        d = smin(smin(kappe(x, y, zz), rist(x, y, zz), .022), smin(ferse(x, y, zz), schaft(x, y, zz), .02), .02)
        d = smax(d, umriss(x, y, -.0008), .010)
        # Gehfalten über den Zehen, Kappennaht, Öffnung
        d = d + .0030 * (gl(y, -.072 + .012 * np.abs(x - cx) / .04, .0045) + .8 * gl(y, -.056, .0042) + .6 * gl(y, -.088, .004)) * (zz > .04)
        d = d - .0018 * rampe(-.108, -.111, y) - .0008 * welle(x, y, z)
        # Knöchelrand: hinten höher
        d = smax(d, z - (.100 + .010 * rampe(.02, .07, y) - .012 * gl(y, -.004, .02)), .004)
        d = smax(d, -np.maximum(np.sqrt((x - cx) ** 2 + ((y - .030) / 1.08) ** 2) - .0345, .082 - z), .003)
        return np.maximum(d, .0205 - zz)
    kasten_ = (min(cx - .075, cx + .075), -.19, -.004), (max(cx - .075, cx + .075), .11, .125)
    def oberfarbe(m, n):
        r = math.hypot(m.x - cx, (m.y - .030) / 1.08)
        if m.z > .078 and r < .0360 and n.z > -.5 and (m.z < .0835 or n.x * (m.x - cx) + n.y * (m.y - .03) < 0):
            return '#1a1210', LEDER, T_NICHTS
        c = SCHUH
        if m.y < -.109 and n.z > .1:
            c = wmix(SCHUH, '#4a4450', .30)
        if m.z < .036 and (m.x * 37 + m.y * 91) % 1 > .55:
            c = wmix(SCHUH, '#5a4c40', .45)   # Dreck am Rand
        return c, LEDER, T_NICHTS
    b.als(LEDER)
    abf = b.form(grob(*vernetze(ober, *kasten_, .0024), (340, 1000)[fein_ - 1]), oberfarbe, s)
    g = Grund(b, abf)
    b.als(GUMMI)
    b.form(grob(*vernetze(sohle_, *kasten_, .0022), (170, 700)[fein_ - 1]), lambda m, n: ((SOHLE if m.z - max(0, -m.y - .125) * .24 > .016 else wmix(SOHLE, '#2a2320', .45)), GUMMI, T_NICHTS), s)
    # Zunge, Schnürung mit Ösen, Schleife. Der rechte ist offen
    b.als(LEDER)
    oben = lambda dx, y: g.strahl((cx + dx, y, .2), (0, 0, -1), .25) or (Vector((cx + dx, y, .09)), Z)
    zw = [oben(0, y) for y in (-.050, -.034, -.018)]
    zw += [(Vector((cx, -.012, .108)), Vector((0, -.8, .6))), (Vector((cx, -.009, .124)), Vector((0, -.9, .4)))]
    streifen(g, zw, .034, .0030, SCHUH, 1.12, .02, fest=True)
    for q in (1, -1):
        rand = [oben(q * d, y) for d, y in ((.0085, -.060), (.0125, -.045), (.0165, -.028), (.0215, -.010))]
        g.naht(rand, .0060, .0030, SCHUH, 1.25, .012)
        g.naht([oben(q * .001 + q * d, y) for d, y in ((.030, -.068), (.034, -.050), (.036, -.025))], .0020, .0008, '#565060', 1.0, .012, stich=(.004, .003) if fein_ > 1 else None)
    g.naht([oben(d, -.1095 + .004 * (abs(d) / .03) ** 2) for d in (-.036, -.022, -.008, .008, .022, .036)], .0026, .0010, '#565060', 1.0, .01, stich=(.004, .003) if fein_ > 1 else None)
    b.als(STOFF)
    sen = '#d9d2c4'
    for i in range(4):
        y = -.050 + i * .0115
        w = .0105 + i * .0025
        for q in (1, -1):
            a, c = oben(-q * w, y), oben(q * w, y + .008)
            hoch = .0042 + .0016 * (q > 0)
            m = (a[0] + c[0]) / 2 + Z * (hoch + .0022)
            _senkel(b, [a[0] + a[1] * .0025, m, c[0] + c[1] * .0025], .0019, sen, s, fein_)
    k = oben(0, -.012)[0] + Z * .008
    k.z = max(k.z, .104)
    if v > 0:
        for q in (1, -1):
            _senkel(b, [k, k + Vector((q * .012, -.010, .004)), k + Vector((q * .024, -.010, -.006)), k + Vector((q * .018, -.002, -.008)), k], .0018, sen, s, fein_)
            _senkel(b, [k, k + Vector((q * .008, -.016, -.004)), k + Vector((q * .014, -.026, -.018))], .0017, sen, s, fein_)
    else:
        for q in (1, -1):
            pts = [k + Vector((q * .008, 0, -.002))]
            pts += [oben(q * .030, -.030)[0] + Z * .003, Vector((cx + q * .054, -.046, .045)), Vector((cx + q * .064, -.052, .006)), Vector((cx + q * .078, -.074, .0035)), Vector((cx + q * .074, -.100, .0035))]
            _senkel(b, pts, .0018, sen, s, fein_)
    # Socke
    b.als(STOFF)
    n = (9, 18)[fein_ - 1]
    u = ('Left' if v > 0 else 'Right') + 'LowerLeg'
    ring = [((cx, .028, .070), X, Y, .0335, .0355, s), ((cx, .024, .098), X, Y, .0385, .0410, {s: .7, u: .3}), ((cx - v * .002, .018, .125), X, Y, .0395, .0425, {s: .2, u: .8}), ((cx - v * .003, .014, .160), X, Y, .0405, .0440, u)]
    if socke_hoch:
        ring += [((v * .111, .012, .20), X, Y, .0425, .0470, u), ((v * .1105, .012, .25), X, Y, .0480, .0540, u), ((v * .110, .011, .285), X, Y, .0520, .0580, u), ((v * .110, .011, .300), X, Y, .0505, .0565, u), ((v * .110, .011, .304), X, Y, .044, .050, u)]
    runde(b, ring, SOCKE, n, toene=lambda i, j: (1.06 if j % 2 else .90) * (1.0 if i % 2 else .94))
    b.als(STANDARD)


def _senkel(b, pts, r, col, g, fein_):
    pts = [Vector(p) for p in pts]
    if fein_ > 1:
        pts = [q for a, c in zip(pts, pts[1:]) for q in (a, a.lerp(c, .5))] + [pts[-1]]
    ringe = []
    for i, p in enumerate(pts):
        d = (pts[min(len(pts) - 1, i + 1)] - pts[max(0, i - 1)])
        d = d.normalized() if d.length > 1e-6 else X
        u = d.orthogonal().normalized()
        if ringe:   # nicht verdrehen
            u = (ringe[-1][1] - d * d.dot(ringe[-1][1]))
            u = u.normalized() if u.length > .1 else d.orthogonal().normalized()
        ringe.append((p, u, d.cross(u), r, r, g))
    runde(b, ringe, col, 3 if fein_ == 1 else 5)


# ---------- In Unterwäsche ----------
HEMDCHEN, BOXER = '#e6e1d4', ('#b8323a', '#e8e0d0', '#7c2630', '#2f4a78')


def g_koerperarm(p):
    x, y, z = p
    if abs(x) > .245:
        return g_arm(p)
    return g_hemd(p)


KOERPER = ((.80, (.140, .098, .104)), (.95, (.142, .108, .102)), (1.03, (.144, .124, .100)), (1.10, (.146, .120, .098)), (1.18, (.151, .110, .100)), (1.33, (.174, .114, .108)), (1.43, (.176, .100, .102)), (1.472, (.158, .082, .088)), (1.51, (.086, .062, .066)))


def unterhemd_feld(stufe):
    kn, welle = grate(51, .10, 8), wellen(52, .15)
    def f(x, y, z):
        d, w = feld_rumpf(x, y, z, KOERPER)
        s = np.abs(w)
        # Haut unter dem Stoff, die Schultern laufen in die Arme
        ax = np.abs(x) - .19
        q = np.sqrt((z - 1.448) ** 2 + (y / 1.12) ** 2)
        haut = smin(d, np.maximum(q - np.interp(ax, (-.12, -.03, .05, .12), (.046, .058, .058, .050)), np.maximum(ax - .02, -.13 - ax)), .040)
        haut = haut + .0045 * gl(s, 180, 13) * (z < 1.40) - .004 * gl(np.abs(x), .075, .045) * gl(z, 1.335, .05) * (y < 0)
        for v in (1, -1):
            haut = haut + rille(x * v, z, ((.012, 1.462), (.07, 1.474), (.13, 1.480)), .008, -.0050, .2) * (y < 0)
        # Träger und Ausschnitt: Stoff liegt 5 mm auf
        tr = np.abs(np.abs(x) - np.interp(z, (1.34, 1.42, 1.50), (.108, .104, .088))) - np.interp(z, (1.30, 1.38, 1.44, 1.50), (.10, .040, .021, .019))
        aus = np.maximum(z - 1.31, -1) * 0
        kragen_v = np.interp(z, (1.33, 1.36, 1.40, 1.46), (-.02, .045, .070, .086)) - np.abs(x)
        kragen_h = np.interp(z, (1.40, 1.43, 1.48), (-.02, .055, .080)) - np.abs(x)
        achsel = np.abs(x) - np.interp(z, (1.26, 1.30, 1.36, 1.42, 1.50), (.30, .165, .134, .124, .108))
        zone = np.maximum(np.where(y < 0, kragen_v, kragen_h), achsel)
        falten = .0042 * kn(x, y, z) + .003 * welle(x, y, z) + .0050 * zick(z * 11 + w * .010) * gl(z, 1.03, .07) + .0035 * zick(w / 16) * gl(z, .93, .03)
        stoff_ = haut - .0052 - np.maximum(0, falten) - .0016 * gl(zone, -.005, .0035) - .004 * gl(z, .905, .012)
        stoff_ = smax(stoff_, zone, .0015)
        stoff_ = smax(stoff_, (.900 + .012 * np.cos(np.radians(w * 2)) + .006 * welle(x, y, z)) - z, .002)
        return np.maximum(smin(haut, stoff_, .001), .86 - z)
    return f


def boxer_reihen(stufe, n):
    """Zeilen und Spalten der Boxershorts, damit die Karos gerade sitzen"""
    kn = wellen(44, .11)
    ws = [i * 360 / n - 180 for i in range(n)]
    return ws, kn


def unterwaesche(b, stufe, fein_):
    """Körper in weißem Unterhemd und karierten Boxershorts, dazu Socken und Schuhe. Alles sitzt locker und bedeckt."""
    b.als(HAUT)
    fuer = unterhemd_feld(stufe)
    netz = groesstes(*vernetze(fuer, (-.225, -.20, .85), (.225, .18, 1.53), .0030))
    p, f = grob(*netz, (2300, 6800)[fein_ - 1], lambda x, y, z: .15 + .4 * gl(np.abs(x), .18, .05))
    def zone(m):
        ax = abs(m.x)
        kv = np.interp(m.z, (1.33, 1.36, 1.40, 1.46), (-.02, .045, .070, .086)) if m.y < 0 else np.interp(m.z, (1.40, 1.43, 1.48), (-.02, .055, .080))
        return max(kv - ax, ax - np.interp(m.z, (1.26, 1.30, 1.36, 1.42, 1.50), (.30, .165, .134, .124, .108)))
    def farbe_(m, n):
        if zone(m) > -.0012 or m.z > 1.505:
            return HAUT_, HAUT, T_NICHTS
        if m.z < .892:
            return HAUT_, HAUT, T_NICHTS
        return HEMDCHEN, STOFF, T_HEMD, (.95 if int((math.atan2(m.x, -m.y) * 14) % 2) else 1.02)
    abf = b.form((p, f), farbe_, g_koerperarm)
    g = Grund(b, abf)
    S = (.012, .007)[fein_ - 1]
    # Brusthaar über dem Ausschnitt
    zf = random.Random(9)
    b.als(HAAR)
    for i in range((22, 60)[fein_ - 1]):
        x, z = zf.uniform(-.05, .05), zf.uniform(1.365, 1.445)
        tr = g.strahl((x, -.3, z), (0, 1, 0), .5)
        if tr and zone(tr[0]) > .004:
            q, n = tr
            r = Vector((zf.uniform(-.008, .008), -.003, -zf.uniform(.008, .015)))
            strich_(b, [q + n * .0005, q + n * .003 + r * .6, q + n * .002 + r], .0021, n, HAAR_, g.gew(q), zf.uniform(.85, 1.15))
    beflecke(g, (3, 7, 14, 22)[stufe - 1], 78, lambda q: zone(q) < -.012 and q.z > .92, (.009, .022))
    # Beine: Haut mit Knien und Waden, ein Rest steckt unter den Boxershorts
    def beine_f(x, y, z):
        d = None
        for v in (1, -1):
            P = lambda x_, y_, z_: (v * x_, y_, z_)
            e = zug([(P(.090, 0, .84), .070), (P(.094, 0, .74), .069), (P(.100, 0, .62), .060), (P(.105, 0, .53), .050), (P(.107, -.004, .49), .048), (P(.108, .004, .44), .043), (P(.109, .016, .36), .0475), (P(.110, .014, .28), .043), (P(.111, .012, .18), .034), (P(.113, .014, .10), .032)], .03)(x, y, z)
            knie = kugel(P(.107, -.040, .490), (.026, .018, .032))(x, y, z)
            wade = kugel(P(.112, .040, .355), (.034, .028, .075))(x, y, z)
            schien = kapsel(P(.106, -.030, .43), P(.110, -.020, .18), .014, .011)(x, y, z)
            e = smin(smin(smin(e, knie, .018), wade, .03), schien, .02)
            d = e if d is None else np.minimum(d, e)
        return np.maximum(d, np.maximum(.14 - z, z - .80))
    b.als(HAUT)
    fl = wellen(17, .09)
    p, f = grob(*vernetze(beine_f, (-.20, -.10, .13), (.20, .11, .81), .0032), (1500, 4200)[fein_ - 1], lambda x, y, z: .15 + .5 * gl(z, .49, .06))
    def beinfarbe(m, n):
        if .445 < m.z < .535 and m.y < -.018:
            return wmix(HAUT_, '#c4604c', .38), HAUT, T_NICHTS
        return (wmix(HAUT_, '#f0d8c0', .25) if fl(m.x, m.y, m.z) < .3 else HAUT_), HAUT, T_NICHTS
    abf = b.form((p, f), beinfarbe, g_hose)
    g2 = Grund(b, abf)
    b.als(HAAR)
    for i in range((110, 320)[fein_ - 1]):
        v = 1 if i % 2 else -1
        z, a = zf.uniform(.31, .66), zf.uniform(-2.4, 2.4)
        c = Vector((v * .108, .006, z))
        o = c + Vector((math.sin(a) * .15, -math.cos(a) * .15, 0))
        tr = g2.strahl(o, c - o, .2)
        if tr:
            q, n = tr
            r = Vector((zf.uniform(-.004, .004), 0, -zf.uniform(.010, .018)))
            strich_(b, [q + n * .0004, q + n * .0035 + r * .6, q + n * .0020 + r], .0019, n, '#6b4a35', g2.gew(q), zf.uniform(.85, 1.2))
    boxershorts(b, stufe, fein_)
    b.als(STANDARD)


def boxershorts(b, stufe, fein_):
    """Weit und lang, ein Netz aus geraden Bahnen: Karos aus vier Farben. Jedes Bein ist offen und hat innen Stoff."""
    k = (1, 2)[fein_ - 1]
    n = 24 * k
    ws = [-180 + 360 * i / n for i in range(n)]       # Spalte 0 hinten Mitte, n/2 vorn Mitte
    kn = wellen(44, .12)
    b.als(STOFF)
    def g_(p):
        return g_hose(p)
    def karo(z, w):
        a, c = int(math.floor(w / 15)) % 3 == 0, int(math.floor((z - .6) / .030)) % 3 == 0
        return BOXER[2] if a and c else BOXER[0] if a != c else BOXER[1]
    def auf_(z, w, ab):
        return auf(z, w, ab, KOERPER)
    zs = [.948, .940, .918, .906] + [.906 - (.906 - .808) * i / (4 * k) for i in range(1, 4 * k + 1)]
    ab_ = lambda z, w: .012 + .012 * sr(.93, .82, z) + .0045 * math.sin(math.radians(w * 9)) * sr(.94, .88, z) + .004 * float(kn(*auf_(z, w, 0)))
    reihen = [[auf_(z, w, ab_(z, w)) + (Z * 0) for w in ws] for z in zs]
    idx = []
    for r in reihen:
        idx.append([b._punkt(q, g_(q)) for q in r])
    def feld(i, j, q, z, w, innen=False, t=1.0):
        c = karo(z, w)
        for s, d in enumerate(((q[0], q[1], q[2]), (q[0], q[2], q[3])) if (i + j) % 2 else ((q[0], q[1], q[3]), (q[1], q[2], q[3]))):
            b.t = t * (1.02 if s else .98)
            b._flaeche(list(d), c)
    for i in range(len(zs) - 1):
        for j in range(n):
            q = [idx[i + 1][j], idx[i + 1][(j + 1) % n], idx[i][(j + 1) % n], idx[i][j]]
            z, w = (zs[i] + zs[i + 1]) / 2, ws[j] + 180 / n
            if i < 3:
                # Gummibund, gerafft
                b.t = (.9, 1.05, .82)[i] * (1.06 if j % 2 else .92)
                b._flaeche(q, '#e8e0d0' if i != 1 else '#cfc6b4')
            else:
                feld(i, j, q, z, w, t=1.05 if j % 2 else .96)
    b.t = 1.0
    # Oberkante nach innen zum Hemd
    innen = [b._punkt(auf_(.946, w, .001), 'Hips') for w in ws]
    for j in range(n):
        b.t = .7
        b._flaeche([idx[0][j], idx[0][(j + 1) % n], innen[(j + 1) % n], innen[j]], '#cfc6b4')
    b.t = 1.0
    # Steg im Schritt: gemeinsame Punkte beider Beine
    vorn_, hinten_ = idx[-1][n // 2], idx[-1][0]
    m = 3 * k + 1
    steg = [vorn_]
    a, c = b.v[vorn_], b.v[hinten_]
    for i in range(1, m):
        t = i / m
        q = a.lerp(c, t) - Z * .026 * math.sin(math.pi * t) ** .7
        steg.append(b._punkt(q, g_(q)))
    steg.append(hinten_)
    for v in (1, -1):
        # Ring aus halbem Becken und Steg, von vorn außen herum nach hinten und innen zurück
        if v > 0:
            halb = [idx[-1][(n // 2 + j) % n] for j in range(n // 2 + 1)]
        else:
            halb = [idx[-1][(n // 2 - j) % n] for j in range(n // 2 + 1)]
        ring = halb + steg[-2:0:-1]
        l = len(ring)
        cx = v * .100
        alt, zv = ring, .808
        win = []
        for i in range(l):
            win.append((i / (n // 2)) * 196 if i <= n // 2 else 196 + (i - n // 2) / (l - n // 2) * 164)
        stufen_ = 6 * k
        for h in range(1, stufen_ + 1):
            t = h / stufen_
            z = .800 - t * .185
            neu = []
            for i, w in enumerate(win):
                a_ = math.radians(w - 8)
                r_ = .098 + .010 * t + .0065 * math.sin(math.radians(w * 5) + v) * (t + .3) + .004 * float(kn(cx + math.sin(a_) * .1 * v, -math.cos(a_) * .1, z))
                ziel = Vector((cx + v * math.sin(a_) * r_ * .90, -math.cos(a_) * r_ * 1.10, z + .006 * math.sin(math.radians(w * 2 + 40 * v))))
                ziel.x = max(.006, ziel.x * v) * v
                s = b.v[ring[i]]
                e = sr(0, .55, t)
                q = Vector((s.x + (ziel.x - s.x) * e, s.y + (ziel.y - s.y) * e, s.z + (ziel.z - s.z) * t))
                neu.append(b._punkt(q, g_(q)))
            for i in range(l):
                j = (i + 1) % l
                q = [neu[i], neu[j], alt[j], alt[i]] if v > 0 else [neu[j], neu[i], alt[i], alt[j]]
                saum = h == stufen_
                feld(h, i, q, .800 - (t - .5 / stufen_) * .185, win[i] * v, t=(1.04 if i % 2 else .96) * (1.12 if saum else 1))
            alt = neu
        # Innenseite, damit man von unten Stoff sieht
        tief = [b._punkt(b.v[i] + (Vector((cx, 0, b.v[i].z)) - b.v[i]).normalized() * .006 + Z * .001, b.gew[i]) for i in alt]
        hoch_ = [b._punkt(b.v[i] + (Vector((cx, 0, b.v[i].z)) - b.v[i]) * .10 + Z * .11, g_(b.v[i] + Z * .11)) for i in alt]
        for i in range(l):
            j = (i + 1) % l
            for r1, r2, t in ((alt, tief, .8), (tief, hoch_, .46)):
                q = [r2[i], r2[j], r1[j], r1[i]] if v > 0 else [r2[j], r2[i], r1[i], r1[j]]
                b.t = t
                b._flaeche(q, BOXER[1] if t < .5 else BOXER[0])
        b.t = 1.0
    # Eingriff mit Knopf
    gr = Grund(b, len(b.f) - 1 - 0, None) if False else None
    b.als(STANDARD)
