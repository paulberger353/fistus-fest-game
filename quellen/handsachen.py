"""Was Fistus vor der Kamera in der Hand hält: Trinkbares, Essen, Rauchwaren, Schlagwaffen und Fundgerichte.
Aufruf: blender -b --python-exit-code 1 -P handsachen.py -- ZIELDATEI

Namen und Maße sind die von Kulisse.hole: schau_<sache> aus schauding.gd, waffe_<art> aus waffen.gd, gericht_<art> aus gerichte.gd,
dahinter __matt, __glas oder __hell. Ursprung unten, oben die Öffnung oder die Schlagseite. Flüssigkeit, Glut und Bisse macht das Spiel.
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import sachen, waffen, gerichte
from sachen import *

ZIEL = sys.argv[sys.argv.index('--') + 1]
AUFRECHT = Matrix((X, Z, -Y)).transposed()  # x rechts, y nach oben, z nach vorn


def schau(name, **wie):
    """Baut mit der folgenden Funktion ein Netz und legt es unter diesem Namen ab"""
    def nimm(f):
        b = Kram(len(name))
        f(b)
        b.getrennt(name, **wie)
        return f
    return nimm


leeren()

# ---------- Trinkbares ----------
for name in sachen.BIER:
    schau('schau_' + name)(lambda b: bierflasche(b, name, sachen.BIER[name][0]))
schau('schau_schnaps')(lambda b: schnaps(b, '#d8f0f4'))
schau('schau_gin')(lambda b: gin(b, '#36b8c4'))
schau('schau_einmachglas')(lambda b: einmachglas(b, '#cfe8d0'))
schau('schau_dose')(dose)
schau('schau_becher')(becher)
schau('schau_hugo')(hugo)
schau('schau_humpen')(humpen)
schau('schau_shake')(shake_glas)
schau('schau_shake_streifen')(shake_streifen)
schau('schau_shake_sahne')(sahne)
schau('schau_bong')(lambda b: bong(b, kopf_vorn=False))


@schau('schau_pingpong')
def _(b):
    m = sp(.004, 0, .002)
    b.aus(LACK).kugel(m, .0185, '#fff8ee', None, 14, 9)
    b.rohr([m + Vector((math.cos(TAU_ * i / 14) * .0185, math.sin(TAU_ * i / 14) * .0185, 0)) for i in range(14)], .0003, '#d8cfc0', 3, zu=True)
    b.aufdruck([(-.0050, .0010), (.0050, .0010), (.0032, -.0040), (-.0032, -.0040)], m + sp(0, 0, .0180), AUFRECHT, '#c4262c', .0008)


# ---------- Rauchwaren und Kleinkram ----------
schau('schau_joint', weite=.010)(joint)
schau('schau_zigarette', weite=.010)(zigarette)
schau('schau_joint_asche', weite=.008)(lambda b: asche(b, .0076))
schau('schau_zigarette_asche', weite=.008)(lambda b: asche(b, .0042))
schau('schau_pilz')(pilz)
schau('schau_pille', weite=.012)(kapsel)


@schau('schau_tuetchen')
def _(b):
    """Handspiegel mit Rahmen und Sprung, daneben die Karte und ein Tütchen mit Zip"""
    b.aus(GLAS).klotz(sp(0, .003, 0), (.150, .100, .006), '#4a5a78', .0015)
    for p in ([(-.060, -.040), (-.036, -.040), (-.060, -.006)], [(-.030, -.040), (-.020, -.040), (-.060, .016), (-.060, .002)], [(.020, .042), (.028, .042), (.060, -.004), (.060, .006)]):
        b.blatt([Vector((x, -y, .0063)) for x, y in p], Z, '#7a90b4')
    for a, c in (((.070, .046), (.044, .030)), ((.044, .030), (.030, .034)), ((.044, .030), (.040, .016)), ((.058, .038), (.062, .022))):
        a, c = Vector((a[0], -a[1], .0065)), Vector((c[0], -c[1], .0065))
        q = (c - a).cross(Z).normalized() * .0004
        b.blatt([a - q, a + q, c + q * .4, c - q * .4], Z, '#c8d8ee')
    # Rahmen aus rosa Kunststoff mit Perlen
    b.aus(LACK)
    for s in (1, -1):
        b.klotz(sp(0, .005, s * .051), (.158, .0072, .010), '#e84a9a', .002)
        b.klotz(sp(s * .076, .005, 0), (.0072, .0980, .010), '#e84a9a', .002)
        for i in range(8):
            b.kugel(sp(-.066 + i * .0189, .0098, s * .051), .0024, '#ff9aca', None, 6, 4)
        for i in range(5):
            b.kugel(sp(s * .076, .0098, -.034 + i * .017), .0024, '#ff9aca', None, 6, 4)
        for v in (1, -1):
            b.kugel(sp(s * .076, .0095, v * .051), .0048, '#ffd34d', None, 7, 5)
    # Karte mit Streifen und Chip
    R = dreh_um('Z', 24)
    m = sp(.046, .0070, -.030)
    b.scheibe(eckig(.0190, .0120, .0022), .0011, '#3aa06a', m, R, .0002, '#e8f0f6')
    b.aufdruck([(-.019, .0045), (.019, .0045), (.019, .0085), (-.019, .0085)], m + Z * .0011, R, '#1c1a24')
    b.aus(METALL).aufdruck(eckig(.0032, .0026, .0006), m + Z * .0011 + R @ Vector((-.011, -.001, 0)), R, '#e0b84a')
    for i in range(4):
        b.aus(STANDARD).aufdruck([(-.004 + i * .0052, -.0085), (-.0005 + i * .0052, -.0085), (-.0005 + i * .0052, -.0068), (-.004 + i * .0052, -.0068)], m + Z * .0011, R, '#e8f0f6')
    for i in range(6):
        b.aus(PUTZ).klumpen(m + R @ Vector((.0195, -.009 + i * .0036, .0006)), .0012, '#ffffff', 5, 3, .3)
    beutel(b, sp(-.044, .0066, -.026), dreh_um('Z', -18), .013)


@schau('schau_pulver_linie', weite=.008)
def _(b):
    b.aus(PUTZ)
    for i in range(38):
        h = b.z.uniform(.0028, .0052)
        b.dreh([(0, .0050 + .0006 * (i % 2)), (h * .55, .0034), (h, .0010)], '#ffffff' if i % 3 else '#eef0f6', 6, m=sp(-.056 + i * .00307, .006, .016 + math.sin(i * .9) * .0012), R=dreh_um('Z', i * 47))
    for i in range(26):
        b.klumpen(sp(b.z.uniform(-.060, .060), .0066, .016 + b.z.choice((-1, 1)) * b.z.uniform(.0052, .0095)), b.z.uniform(.0005, .0012), '#ffffff', 4, 3, .3)


@schau('schau_schein', weite=.010)
def _(b):
    """Gerollter Schein, am Ende sieht man die Windungen, außen Ornament und ein erfundener Kopf"""
    n, L = 22, .120
    b.aus(PUTZ)
    r, w = lambda i: .0070 - .0026 * i / (n - 1), lambda i: -.6 - i * TAU_ * 1.75 / (n - 1)
    for i in range(n - 1):
        a, c = (Vector((math.cos(w(j)), math.sin(w(j)), 0)) * r(j) for j in (i, i + 1))
        d = (a + c).normalized()
        p = [a * .90, c * .90, c * 1.04 + Z * L, a * 1.04 + Z * L]
        b.blatt(p, d, ('#7ab088', '#6aa07a', '#8ac098')[i % 3]).blatt([q - d * .0002 for q in p], -d, '#5a8a68')
    rr = lambda z: (.0063 + .0010 * z / L) * 1.03
    for z0, h, c in ((.010, .0016, '#24402c'), (.022, .016, '#c8d8a8'), (.044, .0010, '#24402c'), (.100, .0016, '#24402c')):
        b.dreh([(z0, rr(z0) + .0002), (z0 + h, rr(z0 + h) + .0002)], c, 12, oben=False, unten=False)
    for i in range(8):
        b.wickel(kreis(.0018, 6, 0, .0060), rr, 12, '#4a7a5a', 45 * i, .0007, .030)
        b.wickel([(-.0010, 0), (.0010, 0), (0, .0060)], rr, 12, '#24402c', 45 * i + 20, .0006, .106)
    for v in (-90, 90):
        b.wickel(kreis(.0060, 10, 0, .0110), rr, 12, '#dfe8c8', v, .0006, .068)
        b.wickel(kreis(.0036, 8, 0, .0058), rr, 12, '#4a7a5a', v, .0009, .070)
        b.wickel([(-.0034, .068), (.0034, .068), (.0014, .0595), (-.0014, .0595)], rr, 12, '#24402c', v, .0011)
        for x in (-.0014, .0014):
            b.wickel([(x + p, .0715 + q) for p, q in kreis(.0005, 4)], rr, 12, '#dfe8c8', v, .0013)


@schau('schau_feuerzeug', weite=.012)
def _(b):
    """Einwegfeuerzeug: Tank mit Füllstand, Reibrad mit Zähnen, Taste mit Rillen, Schutzblech mit Löchern, Aufkleber"""
    e = lambda x, y, z, f=.003: [Vector((a, c, z)) for a, c in eckig(x, y, f)]
    rosa = '#ff4fb4'
    b.aus(LACK).ringe([e(.0105, .0058, 0), e(.0118, .0070, .0012), e(.0125, .0075, .0030), e(.0125, .0075, .0240), e(.0122, .0072, .0246), e(.0125, .0075, .0252), e(.0125, .0075, .0500), e(.0118, .0070, .0535), e(.0108, .0062, .0550)],
                      [ton(rosa, -.3), rosa, rosa, ton(rosa, -.3), ton(rosa, -.3), ton(rosa, .22), ton(rosa, .22), rosa])
    b.aus(PUTZ)
    for v in (1, -1):
        R = Matrix((X * v, Z, Y * -v)).transposed()
        a = lambda pts, c, hub: b.aufdruck(pts, Vector((0, -v * .0075, .030)), R, c, hub)
        a(eckig(.0078, .0120, .0015), '#fff4e0', .0003)
        a([(-.0044, -.0060), (0, -.0086), (.0044, -.0060), (.0038, .0010), (0, .0086), (-.0030, .0014)], '#ff7a1a', .0006)
        a([(-.0022, -.0056), (0, -.0072), (.0022, -.0056), (.0006, .0024)], '#ffd83a', .0009)
        a([(-.0060, .0092), (.0060, .0092), (.0060, .0100), (-.0060, .0100)], '#c4262c', .0006)
    b.aus(METALL).ringe([[Vector((.0025 + a, c, z)) for a, c in eckig(x, y, .0022)] for x, y, z in ((.0078, .0064, .0545), (.0078, .0064, .0680), (.0070, .0056, .0690), (.0062, .0048, .0680), (.0062, .0048, .0590))], ['#c8ccd4', '#e2e6ec', '#9aa0aa', '#7a808a'], unten=False)
    for v in (1, -1):
        for i in range(3):
            b.aus(STANDARD).blatt([Vector((.0025 + (i - 1) * .0036 + x, -v * .0065, .0635 + y)) for x, y in kreis(.0011, 6)], (0, -v, 0), '#2a2a34')
    R = dreh_um('X', 90)
    b.aus(METALL).zahnrad([(-.0050, .0040, .0036), (-.0042, .0048, .0041), (.0042, .0048, .0041), (.0050, .0040, .0036)], 12, '#6a6e78', m=(-.0058, 0, .0625), R=R)
    b.dreh([(-.0058, .0016), (.0058, .0016)], '#c8ccd4', 7, m=(-.0058, 0, .0625), R=R)
    b.aus(LACK).klotz((-.0098, 0, .0570), (.0062, .0100, .0042), '#d8262c', .0010, dreh_um('Y', -14))
    for i in range(3):
        b.klotz((-.0112 + i * .0018, 0, .0594 + i * .0004), (.0007, .0088, .0008), '#ff6a6a', 0, dreh_um('Y', -14))
    b.aus(METALL).dreh([(.0550, .0016), (.0640, .0013)], '#d8a83a', 6, m=(.0035, 0, 0))


# ---------- Essen ----------
schau('schau_pizza')(pizza)
schau('schau_doener')(doener)
schau('schau_bratwurst')(bratwurst)
schau('schau_pommes_schale')(pommesschale)
for g in range(3):
    schau('schau_pommes_%d' % g)(lambda b: pommeslage(b, g))


@schau('schau_pommes_bissen')
def _(b):
    b.aus(LACK)
    for i in range(3):
        R = dreh_um('Z', i * 34) @ dreh_um('Y', 9 * (i - 1)) @ dreh_um('X', -7 * (i - 1))
        fritte(b, sp(.007 * (i - 1), .035, .003 * (i % 2)), R, .070, .0088, ton('#f6c83c', .1 * i))
    klecks(b, sp(0, .054, 0), .0125, .020, '#fdf4dc')
    b.klumpen(sp(.009, .050, .004), .0040, '#fdf4dc', 6, 4, .1, (1, 1, 1.5))
    for i in range(8):
        b.kasten(sp(math.cos(i * 2.4) * .009, .026 + i * .003, math.sin(i * 2.4) * .009), (.0013, .0013, .0013), '#ffffff', rot=dreh_um('X', i * 30))


for name, f in waffen.ARTEN.items():
    schau('waffe_' + name, weite=.08)(f)
for name, f in gerichte.ARTEN.items():
    schau('gericht_' + name)(f)

exportieren(ZIEL)
print('HANDSACHEN', len(bpy.data.objects))
