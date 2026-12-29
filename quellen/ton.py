"""Erzeugt die eigenen Geräusche als WAV (Pflichtenheft, Kapitel 20). Braucht NumPy.
Aufruf: python3 quellen/ton.py ton [name ...]      ohne Namen entstehen alle"""
import os, sys, wave, zlib
import numpy as np
import musik as m
from musik import SR, band, huelle, rauschen, schwingung, zeit


# ---------------------------------------------------------------- Bausteine
def zufall(a, b):
    return m.rng.uniform(a, b)


def leer(d):
    return np.zeros(int(round(d * SR)))


def mische(d, *teile, kreis=False):
    """(Zeit, Klang, Lautstärke) übereinanderlegen"""
    x = leer(d)
    for t, y, g in teile:
        a = int(t * SR)
        if kreis:
            np.add.at(x, (a + np.arange(len(y))) % len(x), y * g)
        elif a < len(x):
            n = min(len(y), len(x) - a)
            x[a:a + n] += y[:n] * g
    return x


def ab(x, tempo):
    """Klingt aus, je größer das Tempo, desto schneller"""
    return x * np.exp(-np.arange(len(x)) / SR * tempo)


def kreis(d, tief=None, hoch=None):
    """Rauschen für Schleifen, Anfang und Ende passen aneinander"""
    return band(m.rng.uniform(-1, 1, int(round(d * SR))), tief, hoch)


def fahrt(d, von, bis, breite=.5, stufen=7):
    """Rauschen, dessen Tonlage von `von` nach `bis` Hz wandert"""
    t = np.linspace(0, 1, int(round(d * SR)))
    x = leer(d)
    for i, f in enumerate(np.geomspace(von, bis, stufen)):
        x += rauschen(d, f * (1 - breite / 2), f * (1 + breite))[:len(t)] * np.clip(1 - abs(t * (stufen - 1) - i), 0, 1)
    return x


def gleiten(d, von, bis, form='sinus'):
    return schwingung(np.geomspace(von, bis, int(round(d * SR))), int(round(d * SR)), form)


def klang(d, toene, tempo, streu=.0):
    """Angeschlagenes Metall, Glas oder Holz: mehrere Töne, hohe klingen kürzer"""
    t = zeit(d)
    return sum(np.sin(2 * np.pi * f * (1 + zufall(-streu, streu)) * t + zufall(0, 6)) * np.exp(-t * tempo * (f / toene[0]) ** .5) / (i + 1) ** .4
               for i, f in enumerate(toene)) * huelle(len(t), .0006, min(.02, d / 4))


def tropfen(f=600, d=.05):
    """Blase im Wasser: kurzer Ton, der nach oben rutscht"""
    return ab(gleiten(d, f, f * 1.9), 55) * huelle(int(round(d * SR)), .002, .01)


def rumms(d=.4, f=60):
    n = int(round(d * SR))
    t = np.arange(n) / SR
    return np.sin(2 * np.pi * np.cumsum(f * (1 + 2 * np.exp(-t * 40))) / SR) * np.exp(-t * 9) * huelle(n, .001, .03)


def gluck(d, je_sekunde, tief=250, hoch=900, kreisrund=False):
    teile = [(zufall(0, d), tropfen(zufall(tief, hoch), zufall(.03, .09)), zufall(.3, 1)) for _ in range(int(d * je_sekunde))]
    return mische(d, *teile, kreis=kreisrund)


def motor_innen(d=4.0):
    """Schleife: Motor und Reifen im Wagen. Alle Töne passen genau in die Länge."""
    n = int(round(d * SR))
    t = np.arange(n) / SR
    brumm = sum(np.sin(2 * np.pi * f * t + p + .5 * np.sin(2 * np.pi * .5 * t)) * g for f, g, p in ((36, .55, 0), (72, 1, 1), (108, .5, 2), (144, .30, .5), (216, .12, 1.7)))
    return brumm * (1 + .12 * np.sin(2 * np.pi * .75 * t)) * .5 + kreis(d, 30, 260) * 1.6 + kreis(d, 260, 900) * .35


def motor_start(d=2.2):
    n = int(round(d * SR))
    t = np.arange(n) / SR
    leier = np.sin(2 * np.pi * 9 * t) ** 2 * (rauschen(d, 80, 700)[:n] * .5 + np.sin(2 * np.pi * 95 * t) * .5) * (t < .75)
    f = 34 + 30 * np.clip((t - .75) / .3, 0, 1) - 24 * np.clip((t - 1.15) / .7, 0, 1)
    ph = 2 * np.pi * np.cumsum(f) / SR
    lauf = (np.sin(ph) + .8 * np.sin(2 * ph) + .4 * np.sin(3 * ph) + rauschen(d, 40, 300)[:n] * .6) * np.clip((t - .72) / .12, 0, 1)
    return (leier * .7 + lauf * .6) * huelle(n, .01, .5)


def knistern(d, je_sekunde, tief=1500, hoch=9000, kreisrund=False):
    teile = [(zufall(0, d), ab(rauschen(.012, tief, hoch), 400), zufall(.1, 1) ** 2) for _ in range(int(d * je_sekunde))]
    return mische(d, *teile, kreis=kreisrund)


def splitter(d, zahl, toene=(400, 2500), tempo=30, von=0.):
    """Viele kleine Teile fallen, erst dicht, dann einzeln"""
    return mische(d, *[(von + (d - von) * zufall(0, 1) ** 1.8 * .9, klang(.12, [zufall(*toene) * k for k in (1, 1.51, 2.7)], tempo), zufall(.15, .8)) for _ in range(zahl)])


def rund(x):
    """Weiche Kanten"""
    return x * huelle(len(x), .001, .008)


def saettigen(x, g):
    x = x / (np.abs(x).max() or 1)
    return np.tanh(x * g)


def welle(d, hz, tief=.5):
    """Lautstärke, die gleichmäßig auf und ab geht"""
    return 1 - tief / 2 + tief / 2 * np.sin(2 * np.pi * hz * zeit(d))


def schlag():
    """Dumpfer Tiefton mit Tonabfall plus kurzes Klatschen"""
    n = int(.32 * SR)
    t = np.arange(n) / SR
    tief = np.sin(2 * np.pi * np.cumsum(48 + 150 * np.exp(-t * 38)) / SR) * np.exp(-t * 13)
    return rund(np.tanh(1.8 * (tief + ab(rauschen(.32, 200, 1900), 55) * 1.6)))


def strahl(tief, hoch, tropf, laut=.5):
    """Pinkelstrahl, Schleife von 2 s"""
    return kreis(2, tief, hoch) * welle(2, 3.5, .3) * laut + gluck(2, tropf, 500, 1500, True) * .5


def umgebung(d, *teile):
    return sum(teile)


def schmatzen(i):
    """Küsse: Lippen lösen sich mit einem feuchten Plopp, dazwischen Atem"""
    teile = []
    t = .05
    for k in range(5):
        l = zufall(.10, .22)
        teile += [(t, ab(rauschen(l, 700 + 120 * i, 3600), 16) * welle(l, 34, 1), .30), (t + l * .8, ab(gleiten(.05, 380 + 60 * i, 1150), 60), 1), (t + l * .8, ab(rauschen(.03, 1800, 7000), 120), .45)]
        t += l + zufall(.16, .42)
    teile.append((.3, rauschen(1.5, 300, 1400) * huelle(int(1.5 * SR), .4, .7), .07))
    return rund(mische(2.4, *teile))


def zupfen(f):
    """Gezupfte Basssaite: Finger, Grundton, Obertöne, etwas Holz"""
    t = zeit(1.6)
    x = sum(np.sin(2 * np.pi * f * n * t * (1 + .0004 * n * n)) * np.exp(-t * (1.5 + .9 * n)) / n ** .8 for n in range(1, 11))
    return mische(1.7, (0, x * huelle(len(t), .004, .2), 1), (0, ab(rauschen(.04, 400, 3000), 110), .8), (0, klang(.3, [98, 187, 260], 16), .5))


def fanfare():
    """Drei blecherne Trompeten, die letzte trifft den Ton nicht ganz"""
    def blech(f, d, schief=0.0):
        t = zeit(d)
        w = 2 * np.pi * np.cumsum(f * (1 + schief * np.clip(t / d, 0, 1) + .006 * np.sin(2 * np.pi * 5.5 * t))) / SR
        return sum(np.sin(w * n) / n ** (1.1 + .5 * np.exp(-t * 9)) for n in range(1, 13)) * huelle(len(t), .03, .08)
    x = [(k * .15, blech(f, .13), .8) for k, f in enumerate((392, 392, 392))]
    x += [(.47, blech(f, 1.3, s), .55) for f, s in ((523, 0), (659, 0), (784, -.045))]
    return saettigen(mische(1.95, *x), 1.3)


# ---------------------------------------------------------------- Name -> (Fassungen, Klang)
def klospuelung():
    t = zeit(4)
    x = fahrt(4, 1500, 500, 1.2) * np.interp(t, [0, .3, 2, 3.2, 4], [0, 1, .9, .3, 0]) + gluck(4, 30, 150, 500) * np.interp(t, [0, 2, 3, 4], [0, .5, 1, 0])
    return x + mische(4, (0, klang(.3, [320, 710, 1300], 25), .4))


def turm_kracht():
    pfeif = schwingung(1850 + 60 * np.sin(2 * np.pi * 7 * zeit(1.6)), int(1.6 * SR)) * np.linspace(0, 1, int(1.6 * SR)) ** 2 * huelle(int(1.6 * SR), .1, .05)
    return saettigen(mische(3, (0, fahrt(.7, 200, 90, 1), 1), (.7, rumms(1.2, 42), 1.6), (.72, ab(rauschen(1.2, 80, 5000), 5), 1.2),
                            (.75, splitter(2, 40, (180, 1500), 14), .5), (1.1, pfeif, .3), (1., rumms(.7, 60), .8), (1.35, rumms(.7, 50), .7)), 2)


def buffet_kippt():
    return mische(1.5, (0, rumms(.4, 70), .9), (.05, splitter(1.3, 34, (900, 4200), 26), .6), (.3, ab(fahrt(.4, 900, 200, 1), 8), .8), (.55, ab(fahrt(.5, 700, 150, 1), 7), .7), (.4, gluck(1, 25, 150, 500), .5))


def dixi_kippt():
    return mische(1.5, (0, klang(.4, [95, 160, 270], 9), .5), (.45, rumms(.6, 65), 1.2), (.45, klang(.5, [140, 233, 390, 610], 12), .6), (.6, fahrt(.8, 500, 200, 1) * huelle(int(.8 * SR), .1, .4), .5), (.6, gluck(.9, 45, 120, 420), .7))


def anschwellen():
    n = int(4 * SR)
    f = np.geomspace(1, 8, n)
    x = sum(schwingung(g * f * (1 + .003 * i), n, 'saege', zufall(0, 1)) for i, g in enumerate((55, 82, 110, 139, 165, 220)))
    return saettigen(band(x, 60, 9000), 1.8) * np.linspace(.05, 1, n) ** 1.5


def rasensprenger():
    """Stotterndes Sprühen, jede Sekunde einmal herum"""
    t = zeit(5)
    stoss = (np.sin(2 * np.pi * 11 * t) > -.2) * 1.
    stoss = np.convolve(stoss, np.ones(200) / 200, 'same')
    return rund((rauschen(5, 900, 5500) * stoss + gluck(5, 30, 700, 1800) * .4) * (.55 + .45 * np.sin(2 * np.pi * t)) * np.interp(t, [0, .1, 4.3, 5], [0, 1, .8, 0]))


def luftballon():
    t = zeit(4)
    f = 700 * (1 + .25 * np.sin(2 * np.pi * 5.3 * t) + .15 * np.sin(2 * np.pi * 11.7 * t)) * np.interp(t, [0, 3, 4], [1, 1.2, .45])
    return rund((rauschen(4, 1400, 5500) * .7 + schwingung(f, len(t), 'rechteck') * .25 * (.6 + .4 * np.sin(2 * np.pi * 23 * t))) * np.interp(t, [0, .05, 3.3, 4], [0, 1, .7, 0]))


def umgebung_vorplatz():
    wind = kreis(20, 80, 500) * welle(20, .1, .6) * 1.2
    verkehr = kreis(20, 40, 160) * welle(20, .15, .7) * 2.2
    autos = mische(20, *[(t, fahrt(4, 260, 160, .8) * huelle(4 * SR, 1.8, 1.8), .5) for t in (3, 11, 17.5)], kreis=True)
    return wind + verkehr + autos


def umgebung_club():
    glaeser = mische(20, *[(zufall(0, 20), klang(.4, [zufall(1900, 3300) * k for k in (1, 1.6, 2.7)], 16), zufall(.05, .25)) for _ in range(38)], kreis=True)
    fuesse = mische(20, *[(zufall(0, 20), ab(rauschen(.12, 60, 350), 30), zufall(.1, .5)) for _ in range(150)], kreis=True)
    return kreis(20, 60, 240) * .5 + glaeser * .5 + fuesse * 1.5


def umgebung_klo():
    brumm = sum(schwingung(f, 20 * SR) * g for f, g in ((50, .3), (100, .2), (150, .08)))
    tropf = mische(20, *[(t, m.hall(np.atleast_2d(np.pad(tropfen(f, .07), (0, SR))), 1, .5)[0], .7) for t, f in ((1.2, 900), (3.7, 950), (6.1, 880), (9.3, 940), (12.2, 900), (14.9, 970), (17.6, 890))], kreis=True)
    return kreis(20, 100, 700) * .5 + brumm * .5 + tropf


def umgebung_backstage():
    return kreis(20, 80, 420) * .7 + sum(schwingung(f, 20 * SR) * g for f, g in ((50, .5), (100, .35), (200, .1), (300, .06))) * .7


def griff(nr):
    h = (75, 72, 70, 67)[nr]  # Es5, C5, B4, G4
    t = zeit(1)
    return np.sin(2 * np.pi * m.hz(h) * t + 1.4 * np.exp(-t * 6) * np.sin(2 * np.pi * m.hz(h) * 14 * t)) * np.exp(-t * 3.2) * huelle(SR, .002, .1)


def kombi(_):
    return rund(ab(splitter(.25, 12, (240, 1400), 40) + rauschen(.25, 150, 900) * .5 * np.sign(np.sin(2 * np.pi * 63 * zeit(.25))), 14))


LISTE = {
    # Kampf
    'schlag': (1, lambda i: schlag()),
    'wischen': (3, lambda i: fahrt(.25, 700 + 200 * i, 1900 + 300 * i, .8) * huelle(int(.25 * SR), .1, .12)),
    'klatschen_ohrfeige': (3, lambda i: rund(ab(rauschen(.2, 900, 6500), 45) + ab(rauschen(.2, 250, 900), 60) * .7)),
    'klatschen_lappen': (3, lambda i: rund(ab(rauschen(.35, 350, 3500), 30) + gluck(.35, 60, 500, 1400) * .5 + mische(.35, (.03, ab(rauschen(.1, 600, 5000), 50), .6)))),
    'klatschen_klaps': (2, lambda i: rund(ab(rauschen(.15, 300, 2200), 55))),
    'lauch': (3, lambda i: rund(ab(rauschen(.25, 250, 2600), 40) + klang(.25, [310 + 25 * i, 540, 890], 38) * .7)),
    'lauch_bricht': (1, lambda i: rund(knistern(.25, 160, 700, 6000) + mische(.25, (.02, ab(rauschen(.08, 500, 4000), 60), 1)))),
    'megafon_pfeifen': (1, lambda i: schwingung(1150 + 60 * np.sin(2 * np.pi * 2.3 * zeit(3)), 3 * SR, 'rechteck') * np.interp(zeit(3), [0, .3, 1, 3], [0, 1, .8, 0])),
    'kabeltrommel_flug': (1, lambda i: fahrt(.8, 400, 1100, .9) * welle(.8, 9, 1) * huelle(int(.8 * SR), .1, .2)),
    'kabeltrommel_rollt': (1, lambda i: kreis(2, 70, 420) * welle(2, 6, .8) + mische(2, *[(k / 3, klang(.2, [170, 290, 460], 26), .35) for k in range(6)], kreis=True)),
    'platte_flug': (2, lambda i: fahrt(.6, 900, 1500 + 300 * i, .7) * welle(.6, 28 + 5 * i, 1.2) * huelle(int(.6 * SR), .06, .2)),
    'platte_trifft': (3, lambda i: mische(.4, (0, ab(rauschen(.06, 900, 6000), 90), 1), (0, klang(.12, [640 + 60 * i, 1100, 2100], 40), .7), *[(.1 + .27 * (1 - .8 ** k), klang(.05, [520, 930], 70), .35 * .85 ** k) for k in range(9)])),
    'becher_klatscht': (2, lambda i: rund(mische(.3, (0, klang(.1, [420 + 50 * i, 780, 1500], 50), .6), (0, ab(rauschen(.3, 700, 6000), 26), .7), (.03, gluck(.27, 60, 700, 1700), .5)))),
    'blut_spritzt': (3, lambda i: rund(ab(rauschen(.2, 500, 4200), 32) + gluck(.2, 90, 500, 1500) * .6)),
    'zahn_faellt': (1, lambda i: mische(.5, *[(t, klang(.05, [1500, 2600, 3500], 60), g) for t, g in ((0, 1), (.13, .6), (.22, .4), (.28, .25), (.32, .15))])),
    'ausrutschen': (2, lambda i: mische(.5, (0, gleiten(.16, 900 + 150 * i, 1700) * welle(.16, 45, 1) * huelle(int(.16 * SR), .01, .04), .6), (.12, fahrt(.38, 1500, 500, 1) * huelle(int(.38 * SR), .02, .25), .8))),
    'wand_kracht': (2, lambda i: saettigen(mische(1, (0, rumms(.6, 55 + 8 * i), 1.4), (0, ab(rauschen(.5, 100, 4500), 11), 1), (.15, splitter(.85, 26, (250, 1800), 24), .5)), 1.6)),
    'glatze_blendet': (1, lambda i: sum(gleiten(.8, f, f * 1.35) for f in (900, 1350, 1825, 2550)) * np.interp(zeit(.8), [0, .72, .8], [.05, 1, 0]) * welle(.8, 17, .4)),
    'stoff_reisst': (2, lambda i: rund(knistern(.6, 420, 1200 + 300 * i, 9000) + fahrt(.6, 1500, 3200, 1) * .5) * np.interp(zeit(.6), [0, .05, .5, .6], [0, 1, .9, 0])),
    'rasensprenger': (1, lambda i: rasensprenger()),
    # Fahrt mit Maria: alles tief und weich
    'autotuer': (2, lambda i: mische(.8, (0, ab(rauschen(.05, 300, 1800), 90), .25), (.05, rumms(.45, 62 + 6 * i), 1), (.05, ab(rauschen(.25, 60, 420), 16), .8), (.09, klang(.2, (180, 410), 30), .15))),
    'pillen_klappern': (1, lambda i: mische(1.0, *[(.02 + .125 * k + zufall(-.02, .02), klang(.07, (zufall(700, 1100), zufall(1500, 2100)), 70), zufall(.4, 1)) for k in range(7)], *[(zufall(0, .85), ab(rauschen(.03, 400, 2400), 140), zufall(.2, .6)) for _ in range(26)])),
    'tuete_raschelt': (1, lambda i: mische(1.1, *[(zufall(0, .95), ab(rauschen(zufall(.02, .09), 500, 3600), zufall(40, 110)), zufall(.2, 1) ** 2) for _ in range(46)], (0, rauschen(1.0, 400, 2200) * huelle(int(round(1.0 * SR)), .2, .4), .10))),
    'motor_start': (1, lambda i: motor_start()),
    'motor_innen': (1, lambda i: motor_innen()),
    'radio_rauschen': (1, lambda i: mische(.9, (0, ab(rauschen(.02, 200, 1500), 200), .9), (.03, rauschen(.55, 300, 2600) * huelle(int(round(.55 * SR)), .02, .25) * .5, .8), (.1, gleiten(.35, 320, 520) * huelle(int(round(.35 * SR)), .05, .12), .16))),
    'regenschirm': (2, lambda i: mische(.3, (0, klang(.05, [1500, 2600], 80), .5), (.05, ab(rauschen(.25, 150, 1700 + 300 * i), 22), 1.2))),
    'luftballon': (1, lambda i: luftballon()),
    # Trinken und Drogen
    'gluckern': (3, lambda i: mische(.5, *[(.04 + k * .15 + zufall(-.01, .01), ab(gleiten(.1, 210 + 20 * i, 420), 22) * huelle(int(.1 * SR), .01, .03), 1) for k in range(3)], (0, rauschen(.5, 200, 900), .08))),
    'schluerfen': (1, lambda i: rund(rauschen(3, 500, 3200) * (.5 + .5 * np.sign(np.sin(2 * np.pi * np.cumsum(np.interp(zeit(3), [0, 2, 3], [24, 30, 14])) / SR))) * np.interp(zeit(3), [0, .2, 2.7, 3], [0, 1, 1, 0]) + gluck(3, 40, 250, 800))),
    'kronkorken': (1, lambda i: mische(.3, (0, ab(rauschen(.08, 1500, 9000), 60), 1), (.02, klang(.25, [2400, 3900, 6100], 30), .5), (.01, tropfen(700, .05), .5))),
    'flasche_ploppt': (1, lambda i: mische(.3, (.02, ab(gleiten(.09, 260, 620), 30), 1.2), (.02, ab(rauschen(.05, 500, 4000), 90), .4))),
    'dose_zischt': (1, lambda i: mische(.3, (0, klang(.06, [1500, 2500], 70), .8), (.03, ab(rauschen(.27, 1600, 7000), 13), .9))),
    'zapfhahn': (1, lambda i: kreis(2, 400, 3500) * .6 + gluck(2, 45, 350, 900, True) * .6),
    'schaum_laeuft': (1, lambda i: kreis(2, 1500, 6500) * .25 + knistern(2, 220, 1300, 6500, True) * .8),
    'feuerzeug': (1, lambda i: mische(.5, (0, ab(rauschen(.08, 2500, 11000), 45), 1), (.1, ab(rauschen(.08, 2500, 11000), 45), .8), (.17, rauschen(.33, 200, 1400) * huelle(int(.33 * SR), .03, .2), .6))),
    'joint_ziehen': (1, lambda i: rund(rauschen(1.2, 1200, 5000) * np.interp(zeit(1.2), [0, .5, 1, 1.2], [0, 1, .8, 0]) * .5 + knistern(1.2, 60, 2500, 9000) * .8)),
    'bong': (1, lambda i: rund(gluck(2, 34, 130, 330) * np.interp(zeit(2), [0, .2, 1.6, 2], [0, 1, 1, 0]) * 1.2 + rauschen(2, 400, 2500) * .15 * np.interp(zeit(2), [0, .2, 1.6, 2], [0, 1, 1, 0]))),
    'schniefen': (2, lambda i: fahrt(.6, 1300 + 200 * i, 3400, 1) * np.interp(zeit(.6), [0, .1, .45, .6], [0, .7, 1, 0])),
    'kauen': (2, lambda i: mische(1, *[(.05 + k * .24 + zufall(0, .03), rund(knistern(.13, 130, 600, 5000) + ab(rauschen(.13, 200, 1200), 25) * .5), zufall(.6, 1)) for k in range(4)])),
    'schnippen': (1, lambda i: mische(.2, (0, ab(rauschen(.03, 1500, 7000), 200), 1), (0, klang(.05, [1300, 2100], 90), .6), (.03, fahrt(.17, 1500, 800, .8) * huelle(int(.17 * SR), .02, .12), .2))),
    # Körper
    'schritt_kies': (4, lambda i: rund(knistern(.24, 420, 1400 + 150 * i, 7500) * huelle(int(round(.24 * SR)), .012, .12) + mische(.24, (0, ab(rauschen(.12, 200, 1100), 42), .7)))),
    'schritt_blech': (4, lambda i: rund(mische(.4, (0, klang(.38, [305 + 21 * i, 512, 841, 1390], 15, .02), .8), (0, ab(rauschen(.05, 500, 3200), 85), .6), (0, rumms(.14, 88), .6)))),
    'schritt_wiese': (4, lambda i: rund(ab(rauschen(.22, 250, 2100 + 200 * i), 24) * .8 + knistern(.22, 90, 900, 4200) * .5)),
    'schritt_nass': (4, lambda i: rund(mische(.3, (0, ab(rauschen(.15, 150, 1500), 38), 1), (.01, ab(rauschen(.25, 1200, 7000), 22), .5), (.03, gluck(.25, 40, 600, 1600), .5)))),
    'schritt_quatscht': (3, lambda i: rund(mische(.3, (0, ab(rauschen(.12, 100, 700), 40), .8), (.05, ab(gleiten(.14, 260 + 30 * i, 900), 14) * welle(.14, 60, 1), .5), (.05, ab(rauschen(.2, 500, 2500), 20), .5)))),
    'schritt_metall': (4, lambda i: rund(mische(.32, (0, ab(rauschen(.1, 120, 1400), 45), .9), (.004, klang(.3, [205 + 14 * i, 418, 733, 1210], 17, .02), .5), (.05, klang(.16, [940 + 60 * i, 1530], 34), .12)))),
    'schritt_fliesen': (4, lambda i: mische(.22, (0, ab(rauschen(.03, 1400, 7000), 150), .8), (0, klang(.09, [980 + 70 * i, 2150, 3300], 75), .35), (.006, rumms(.07, 120), .5), (.055 + .008 * i, ab(rauschen(.05, 900, 4200), 90), .35))),
    'schritt_gitter': (4, lambda i: mische(.42, (0, ab(rauschen(.03, 700, 5200), 130), .7), (0, rumms(.09, 95), .5), (.003, klang(.38, [310 + 26 * i, 742, 1187, 1905, 2740], 15, .02), .5), (.075, klang(.25, [655 + 40 * i, 1490, 2380], 24, .02), .22))),
    'schritt_holz': (4, lambda i: mische(.3, (0, ab(rauschen(.04, 200, 2200), 95), .7), (0, klang(.24, [92 + 8 * i, 171, 262, 398], 24, .03), 1.0), (.05, ab(rauschen(.08, 120, 900), 55), .35), *(((.09, gleiten(.13, 330, 260, 'saege') * huelle(int(.13 * SR), .03, .06), .07),) if i == 2 else ()))),
    'pinkeln_boden': (1, lambda i: strahl(1200, 6500, 22)),
    'pinkeln_metall': (1, lambda i: strahl(1500, 7000, 10, .4) + kreis(2, 780, 860) * 1.2 + kreis(2, 1720, 1840) * .8),
    'pinkeln_wasser': (1, lambda i: strahl(500, 3000, 90, .35)),
    'pinkeln_figur': (1, lambda i: strahl(350, 2200, 12)),
    'platschen': (2, lambda i: rund(mische(.5, (0, ab(rauschen(.5, 250, 3200), 15), 1), (0, rumms(.2, 90), .7), (.04, gluck(.45, 60, 300 + 60 * i, 1200), .6)))),
    'kopf_unter_wasser': (1, lambda i: rund(band(gluck(3, 60, 120, 420), None, 900) * 1.4 + rauschen(3, 60, 350) * .5) * np.interp(zeit(3), [0, .1, 2.8, 3], [0, 1, 1, 0])),
    'herzschlag': (1, lambda i: mische(.3, (0, rumms(.14, 52), 1), (.15, rumms(.14, 44), .8))),
    'knie_knackt': (1, lambda i: mische(.3, (0, ab(rauschen(.03, 700, 5000), 170), 1), (.045, ab(rauschen(.03, 600, 4000), 170), .7), (.11, ab(rauschen(.04, 500, 3500), 150), .9))),
    'pfeifen_unschuldig': (1, lambda i: mische(1.5, *[(t, (gleiten(d, a, b) + rauschen(d, 1500, 4000) * .06) * huelle(int(d * SR), .04, .06), 1) for t, d, a, b in ((0, .42, 1250, 1730), (.5, .42, 1690, 1190), (1, .48, 1310, 1610))])),
    'wut_kessel': (1, lambda i: sum(schwingung(f, SR) * g for f, g in ((2200, 1), (2212, .8), (4405, .3))) * .6 + kreis(1, 3000, 9000) * .5),
    # Einrichtung
    'pappe': (3, lambda i: rund(ab(rauschen(.3, 90, 900 + 150 * i), 20) + klang(.3, [115 + 12 * i, 210, 330], 24) * .7)),
    'holztor_wackelt': (1, lambda i: mische(.5, *[(t, klang(.2, [150, 263, 420, 700], 24, .05), g) for t, g in ((0, 1), (.14, .7), (.27, .8), (.38, .4))])),
    'lastenrad_kippt': (1, lambda i: mische(1, (0, klang(.5, [420, 660, 1130, 1750], 9), .5), (.18, klang(.3, [130, 220, 370], 18), 1), (.2, ab(rauschen(.3, 100, 2500), 16), .7), *[(.35 + k * .055, klang(.06, [1650, 2500], 55), .3 * .9 ** k) for k in range(11)])),
    'buffet_kippt': (1, lambda i: buffet_kippt()),
    'akkord': (1, lambda i: mische(3.2, *[(k * .035, klang(3.0, [f, f * 2.003, f * 3.01, f * 4.03], 2.1), g) for k, (f, g) in enumerate(((147, 1), (220, .8), (294, .7), (349, .75), (443, .5)))], (0, ab(rauschen(.05, 600, 4000), 90), .35)) * huelle(int(3.2 * SR), .001, .3)),
    'bus_hupt': (1, lambda i: saettigen(sum(schwingung(f, int(1.1 * SR), 'saege') for f in (233, 294)) * huelle(int(1.1 * SR), .03, .08), 1.4)),
    'dixi_kippt': (1, lambda i: dixi_kippt()),
    'box_knistert': (1, lambda i: knistern(2, 45, 700, 5000, True) + (schwingung(50, 2 * SR, 'saege') * (np.abs(kreis(2, None, 6)) > .02) * .15)),
    'turm_kracht': (1, lambda i: turm_kracht()),
    'feuer_zuendet': (1, lambda i: rund(fahrt(.6, 180, 700, 1.4) * np.interp(zeit(.6), [0, .15, .6], [0, 1, 0]) * 1.3 + knistern(.6, 60) * .4)),
    'feuer_lodert': (1, lambda i: kreis(3, 50, 420) * welle(3, 7 / 3, .4) * 1.4 + knistern(3, 26, 900, 8000, True) * .9),
    'feuer_geloescht': (1, lambda i: ab(rauschen(1, 1000, 6000), 4) * huelle(SR, .02, .2)),
    'feuerloescher': (1, lambda i: kreis(2, 700, 8000) + kreis(2, 120, 400) * .5),
    'nebelmaschine': (1, lambda i: rauschen(2, 800, 5000) * np.interp(zeit(2), [0, .15, 1.5, 2], [0, 1, .8, 0]) + rauschen(2, 100, 300) * .3 * np.interp(zeit(2), [0, .15, 1.5, 2], [0, 1, .8, 0])),
    'pyro_zischt': (1, lambda i: fahrt(1, 1100, 3600, 1) * np.linspace(.1, 1, SR) * huelle(SR, .02, .01) + knistern(1, 70) * .5),
    'pyro_fontaene': (1, lambda i: mische(3, (0, rumms(.5, 60), 1), (0, rauschen(3, 600, 6500) * np.interp(zeit(3), [0, .05, 2.2, 3], [0, 1, .7, 0]), .8), (0, knistern(3, 130, 1100, 6500) * np.interp(zeit(3), [0, 2.4, 3], [1, .8, 0]), .8))),
    'neon_brummt': (1, lambda i: sum(schwingung(100 * k, 2 * SR) / k ** .8 for k in range(1, 9)) * .3 + knistern(2, 5, 2000, 9000, True) * .3),
    'kombi_scheppern': (3, kombi),
    'becher_faellt': (2, lambda i: mische(.3, *[(t, klang(.07, [560 + 70 * i, 990, 1800], 48), g) for t, g in ((0, 1), (.1, .55), (.17, .35), (.22, .2))])),
    'streifenvorhang': (1, lambda i: mische(.6, *[(zufall(0, .5), ab(rauschen(.06, 300, 2600), 45), zufall(.3, 1)) for _ in range(16)])),
    # Wahnsinn
    'konfetti_platzt': (2, lambda i: mische(.5, (0, ab(gleiten(.08, 520 + 80 * i, 160), 30), 1.2), (0, ab(rauschen(.06, 500, 6000), 70), .8), (.05, knistern(.45, 150, 2500, 9000) * np.linspace(1, 0, int(.45 * SR)), .5))),
    'ohrensausen': (1, lambda i: (schwingung(1180, 4 * SR) + .4 * schwingung(1187, 4 * SR)) * np.interp(zeit(4), [0, .05, 1, 4], [0, 1, .7, 0])),
    # Szenen
    'klospuelung': (1, lambda i: klospuelung()),
    'griff_ton': (4, griff),
    'trommelwirbel_hall': (1, lambda i: mische(2.6, (0, m.hall(np.atleast_2d(np.pad(m.wirbel(2, .08, 1), (0, int(.6 * SR)))), .8, .35)[0], 1)) * huelle(int(2.6 * SR), .01, .15)),
    'glitzern': (1, lambda i: mische(1.2, *[(k * .075, klang(.45, [f, f * 2.76], 11), .8 - k * .05) for k, f in enumerate((1047, 1319, 1568, 1175, 1760, 1397, 2093, 1568, 2349))])),
    'gluehbirne_sirrt': (1, lambda i: sum(schwingung(f, 2 * SR) for f in (980, 1470, 1960)) * (np.convolve((kreis(2, None, 14) > -.01) * 1., np.ones(300) / 300, 'same')) * huelle(2 * SR, .02, .15) + knistern(2, 18) * .8),
    'mikro_knackt': (1, lambda i: mische(.4, (0, rumms(.12, 75), 1), (.02, ab(rauschen(.06, 200, 3000), 60), .7), (.12, schwingung(1450, int(.28 * SR)) * huelle(int(.28 * SR), .05, .12), .3))),
    'basstrommel': (1, lambda i: saettigen(mische(.6, (0, rumms(.6, 46), 1.6), (0, ab(rauschen(.1, 300, 3500), 60), .5)), 2.4) * huelle(int(.6 * SR), .0005, .1)),
    'anschwellen': (1, lambda i: anschwellen()),
    'neonbuchstabe_faellt': (3, lambda i: mische(.8, (0, knistern(.25, 90), .8), (.25, splitter(.55, 24, (1100, 3200), 28), .8), (.25, ab(rauschen(.2, 1000, 5500), 28), .8), (.25, klang(.3, [380 + 40 * i, 640], 20), .4))),
    'seil_reisst': (2, lambda i: saettigen(mische(1.3, (0, klang(.25, [310, 760, 1490], 26), .8), (.02, ab(rauschen(.12, 900, 7000), 40), 1.4), (.03, fahrt(.5, 1500 - 200 * i, 240, .8) * welle(.5, 31, .7), .5),
                              (.05, klang(1.2, [92 + 9 * i, 187, 431, 878], 5), .45), (.3, ab(rauschen(.4, 500, 2600), 9), .25)), 1.6)),
    'kabel_reisst': (1, lambda i: saettigen(mische(1.6, (0, ab(rauschen(.1, 400, 9000), 45), 1.6), (0, rumms(.25, 90), .8), (.02, sum(schwingung(100 * k, int(.55 * SR)) / k ** .5 for k in range(1, 14)) * huelle(int(.55 * SR), .01, .35), .28),
                              (.02, knistern(1.4, 130, 1800, 9000) * np.exp(-zeit(1.4) * 2.4), 1.3)), 1.8)),
    'schild_kracht': (1, lambda i: saettigen(mische(2.4, (0, rumms(.9, 48), 1.6), (0, klang(1.2, [118, 203, 341, 577, 963], 5), .9), (.02, ab(rauschen(.6, 200, 5000), 9), 1.0), (.05, splitter(1.8, 46, (900, 4600), 20), .8),
                              (.45, klang(.8, [151, 262, 447], 8), .5), (.7, klang(.7, [173, 311, 520], 10), .4), (.95, rumms(.4, 70), .5)), 1.9)),
    'quetschflasche': (2, lambda i: rund(rauschen(.5, 250, 1600 + 400 * i) * welle(.5, 38 + 9 * i, 1.4) * np.interp(zeit(.5), [0, .08, .35, .5], [0, 1, .6, 0]) + gluck(.5, 40, 200, 600) * .4)),
    'nadel_knistern': (1, lambda i: mische(3, (0, rumms(.15, 85), .6), (.02, ab(rauschen(.08, 300, 4000), 50), .7), (.1, knistern(2.9, 32, 1000, 8000), .8), (.1, rauschen(2.9, 400, 5000) * huelle(int(2.9 * SR), .1, .05), .07))),
    'kamera_ausloeser': (1, lambda i: mische(.2, (0, ab(rauschen(.04, 1200, 8000), 110), 1), (.09, ab(rauschen(.05, 900, 6000), 90), .8), (0, klang(.06, [1900, 3100], 80), .4))),
    'stempel': (1, lambda i: mische(.3, (0, rumms(.2, 95), 1), (0, ab(rauschen(.12, 200, 2200), 40), .8), (.02, klang(.2, [230, 410], 30), .4))),
    # Backstage
    'paar_schmatzen': (3, lambda i: schmatzen(i)),
    'kontrabass': (3, lambda i: zupfen((41.2, 55.0, 49.0)[i])),
    'rauchmelder': (1, lambda i: mische(1.5, *[(k * .5, schwingung(3150, int(.25 * SR)) * huelle(int(.25 * SR), .004, .01), 1) for k in range(3)])),
    'thron_fanfare': (1, lambda i: fanfare()),
    'automat_rumpelt': (2, lambda i: mische(.9, (0, rumms(.25, 70), 1), (0, klang(.5, [190, 412, 655, 1020], 13, .03), .7), *[(.22 + k * .13, klang(.12, [480 + 90 * k, 1210, 2050], 34), .6 - .12 * k) for k in range(4)])),
    'kopf_kracht': (1, lambda i: saettigen(mische(1.8, (0, knistern(.5, 60, 300, 2500), .4), (.35, rumms(.8, 48), 1.6), (.35, ab(rauschen(.7, 80, 3000), 8), 1), (.42, splitter(1.2, 22, (220, 1600), 20), .6)), 1.7)),
    'winde_rasselt': (1, lambda i: mische(1.1, *[(k * .028, klang(.06, [1400 + 300 * (k % 3), 2600, 3900], 60), .5 + .5 * (k % 2)) for k in range(32)])),
    # Menü und Umgebung
    'huetchen_ploppt': (2, lambda i: mische(.35, (0, gleiten(.12, 260 + 40 * i, 90) * huelle(int(.12 * SR), .002, .08), 1), (.02, klang(.2, [140, 300, 520], 26), .7), (0, ab(rauschen(.2, 300, 2500), 30), .35))),
    'zwerg_kracht': (2, lambda i: saettigen(mische(.5, (0, rumms(.2, 95), 1), (0, klang(.25, [620 + 60 * i, 1340, 2150], 30), .8), (.03, splitter(.4, 6, (700, 2600), 30), .4)), 1.4)),
    'zwerg_bricht': (1, lambda i: saettigen(mische(1.1, (0, rumms(.25, 80), 1), (0, klang(.2, [540, 1180, 1900], 34), .8), (.02, splitter(1.0, 34, (500, 2800), 24), .9)), 1.5)),
    'stuhl_scheppert': (2, lambda i: saettigen(mische(.8, (0, rumms(.2, 85), 1), (0, klang(.5, [330 + 30 * i, 790, 1480, 2260], 15), .7), (.09, klang(.3, [410, 960, 1730], 24), .45), (.17, klang(.25, [370, 880, 1610], 28), .3)), 1.3)),
    'stuhl_bricht': (1, lambda i: saettigen(mische(1.0, (0, rumms(.3, 70), 1), (0, knistern(.3, 90, 400, 3000), .8), (.05, klang(.5, [280, 640, 1210, 1980], 16), .5), (.22, klang(.4, [350, 820, 1500], 20), .4), (.4, klang(.3, [300, 720], 24), .3)), 1.5)),
    'loescher_dengelt': (2, lambda i: mische(1.2, (0, rumms(.2, 75), .9), (0, klang(1.1, [410 + 25 * i, 1130, 2080, 3010], 5.5), .9))),
    'loescher_zischt': (1, lambda i: mische(.9, (0, rauschen(.85, 900, 7000) * huelle(int(.85 * SR), .03, .35), 1), (0, rauschen(.85, 200, 900) * huelle(int(.85 * SR), .02, .3), .5))),
    'fisch_klatscht': (2, lambda i: rund(mische(.4, (0, ab(rauschen(.25, 500, 5000), 38), 1), (0, rumms(.12, 120 + 15 * i), .7), (.05, gluck(.3, 40, 300, 900), .45), (.11, ab(rauschen(.15, 400, 2500), 45), .4)))),
    'pfanne_gong': (2, lambda i: mische(1.9, (0, rumms(.12, 110), .6), (0, klang(1.9, [523 + 26 * i, 1258, 2210, 3370], 2.8), 1), (.004, klang(1.8, [529 + 26 * i, 1271, 2236], 3.0), .6))),
    'mopp_klatscht': (2, lambda i: rund(mische(.45, (0, ab(rauschen(.3, 300, 4000), 22), 1), (0, rumms(.12, 100), .5), (.04, gluck(.4, 55, 250, 1100), .6)))),
    'gitarre_schlag': (3, lambda i: saettigen(mische(1.6, (0, rumms(.2, 80), 1), *[(.006 * k, ab(schwingung(f * [1, 1.122, .944][i], int(1.55 * SR), 'saege'), 2.6) * .32, 1) for k, f in enumerate([110, 164.8, 220, 277.2, 329.6])]), 2.6)),
    'gitarre_bricht': (1, lambda i: saettigen(mische(2.4, (0, rumms(.35, 60), 1.3), (0, knistern(.4, 80, 400, 3500), .8), *[(.004 * k, ab(schwingung(np.geomspace(f, f * .72, int(2.3 * SR)), int(2.3 * SR), 'saege'), 1.7) * .3, 1) for k, f in enumerate([82.4, 123.5, 185, 246.9, 349.2])], (.1, splitter(.9, 14, (300, 1800), 22), .5)), 3.0)),
    'tauben_flattern': (2, lambda i: mische(1.5, *[(.045 * k + .01 * (k % 3), ab(rauschen(.09, 500, 3200), 40), .8 * (1 - k / 32)) for k in range(30)], *[(.1 + .23 * k, gleiten(.16, 420 + 30 * k, 330) * huelle(int(.16 * SR), .03, .08), .25) for k in range(3)])),
    'ratten_quieken': (2, lambda i: mische(1.0, *[(.11 * k + .03 * (k % 2), gleiten(.07, 2300 + 190 * ((k * 5 + i) % 7), 3100 + 120 * (k % 4)) * huelle(int(.07 * SR), .008, .04), .5) for k in range(8)], *[(.05 * k, ab(rauschen(.02, 1500, 6000), 90), .25) for k in range(18)])),
    'hydrant_zischt': (1, lambda i: mische(8.6, (0, klang(.5, [310, 880, 1700], 9), .8), (.03, rauschen(8.5, 350, 5500) * huelle(int(8.5 * SR), .12, 1.6), .8), (.03, rauschen(8.5, 90, 500) * huelle(int(8.5 * SR), .2, 1.6), .5))),
    'popcorn_knallt': (1, lambda i: mische(4.8, (0, rumms(.5, 62), 1.2), (0, knistern(.5, 90, 500, 4500), .7), *[(.12 + 4.3 * (k / 90) ** 1.5 + .01 * (k * 7 % 5), ab(rauschen(.04, 600 + 90 * (k % 9), 4200), 85), .65) for k in range(90)])),
    'wind_heult': (1, lambda i: mische(6.8, (0, ab(schwingung(np.geomspace(38, 92, int(1.2 * SR)), int(1.2 * SR), 'saege'), 1.0), .35), (0, rauschen(6.7, 180, 1500) * huelle(int(6.7 * SR), .9, 1.4) * (.72 + .28 * np.sin(np.arange(int(6.7 * SR)) / SR * 5.2)), 1), (.4, rauschen(6.0, 1500, 4200) * huelle(int(6.0 * SR), 1.2, 1.6), .3))),
    'schaum_blubbert': (1, lambda i: mische(4.9, (0, rumms(.3, 85), .9), (0, rauschen(4.5, 500, 3800) * huelle(int(4.5 * SR), .1, .9), .55), (0, gluck(4.5, 60, 180, 900), .8))),
    'kater_schnurrt': (1, lambda i: mische(3.2, (0, gleiten(.42, 520, 760) * huelle(int(.42 * SR), .07, .16) + .4 * gleiten(.42, 1040, 1520) * huelle(int(.42 * SR), .07, .16), .55), (.55, rauschen(2.6, 60, 520) * huelle(int(round(2.6 * SR)), .2, .6) * (.5 + .5 * np.sign(np.sin(np.arange(int(round(2.6 * SR))) / SR * 2 * np.pi * 25))), 1))),
    'titel_knallt': (1, lambda i: mische(1.1, (0, rumms(.7, 52), 1.2), (0, ab(rauschen(.12, 200, 2600), 30), .7), (.03, klang(.9, [98, 196, 294, 410], 4), .5))),
    'probeton': (1, lambda i: klang(.5, [2150, 3480, 5400], 9) + mische(.5, (.004, klang(.49, [1870, 3020, 4900], 10), .8))),
    'bierglas_fuellt': (1, lambda i: kreis(2, 500, 3000) * .5 + gluck(2, 60, 380, 850, True) * .7 + knistern(2, 90, 4000, 11000, True) * .25),
    'punkte': (1, lambda i: mische(.08, (0, ab(rauschen(.04, 1000, 7000), 130), 1), (0, klang(.08, [310, 720, 1900], 60), .7))),
    'fliege': (1, lambda i: band(schwingung(195 + 14 * np.sin(2 * np.pi * zeit(3) * 2 / 3) + 5 * np.sin(2 * np.pi * 5 * zeit(3)), 3 * SR, 'saege'), 180, 3500) * welle(3, 4 / 3, .6)),
    'umgebung_vorplatz': (1, lambda i: umgebung_vorplatz()), 'umgebung_club': (1, lambda i: umgebung_club()),
    'umgebung_klo': (1, lambda i: umgebung_klo()), 'umgebung_backstage': (1, lambda i: umgebung_backstage()),
}


# Reine Töne wirken lauter als Geräusche, sie bekommen weniger Pegel
LEISE = {'rauchmelder': .4, 'paar_schmatzen': .7, 'ohrensausen': .35, 'gluehbirne_sirrt': .4, 'glatze_blendet': .5, 'megafon_pfeifen': .45, 'glitzern': .6}


def schreiben(pfad, x):
    """WAV, Mono, 16 Bit, Spitze −1 dB"""
    x = x - x.mean()
    x = x / (np.abs(x).max() or 1) * 10 ** (-1 / 20) * LEISE.get(os.path.basename(pfad)[:-4], 1)
    with wave.open(pfad, 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x * 32767).round().astype('<i2').tobytes())


if __name__ == '__main__':
    ordner = sys.argv[1]
    os.makedirs(ordner, exist_ok=True)
    dateien = []
    for name in sys.argv[2:] or LISTE:
        zahl, machen = LISTE[name]
        for i in range(zahl):
            m.rng = np.random.default_rng(zlib.crc32(f'{name}{i}'.encode()))  # bei jedem Lauf gleich
            datei = f'{ordner}/{name}_{i + 1}.wav' if zahl > 1 else f'{ordner}/{name}.wav'
            schreiben(datei, np.asarray(machen(i), float))
            dateien.append(datei)
    m.eintragen(dateien, 'ton.py')
    print(len(dateien), 'Geräusche')
