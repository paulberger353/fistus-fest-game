"""Erzeugt die Stimmen: Gebrabbel, Grunzen und Schreie ohne verständliches Wort (Pflichtenheft, Kapitel 20). Braucht NumPy.
Aufruf: python3 quellen/stimme.py ton/stimme [wer ...]      ohne Namen entstehen alle"""
import os, sys, zlib
import numpy as np
import musik as m
import ton
from musik import SR, band, huelle, rauschen, zeit
from ton import ab, fahrt, gluck, knistern, mische, rund, saettigen

RESONANZ = {'a': (730, 1090, 2440), 'e': (530, 1840, 2480), 'i': (270, 2290, 3010), 'o': (570, 840, 2410), 'u': (300, 870, 2240),
            'ö': (400, 1640, 2300)}
BREITE = np.array([90., 130., 190.])
STAERKE = np.array([1., .55, .3])

# Name: Grundton, Silben je Sekunde, Resonanz, Selbstlaute, Besonderes
STIMMEN = {
    'fistus': (105, 4.0, 1.00, 'aoöeu', dict(heiser=.35, pfeift=True)),
    'mann_tief': (95, 4.5, .95, 'oouua', {}),
    'mann_hell': (145, 5.5, 1.05, 'aaeei', dict(ende=1.12)),
    'frau': (205, 5.5, 1.17, 'aeiou', dict(heiser=.12)),
    'kante': (70, 2.5, .88, 'oua', dict(schwankt=0, ende=1., pause=3)),
    'strich': (175, 7.5, 1.10, 'eiaei', dict(nase=True, hart=True)),
    'broesel': (80, 3.5, .90, 'aoue', {}),
    'ingo': (120, 4.5, 1.00, 'aoie', dict(gezogen=True)),
    'holger': (160, 7.0, 1.08, 'eaie', dict(lauter=True, heiser=.2)),
    'runa': (190, 4.0, 1.15, 'aeoa', dict(heiser=.3, betont=True)),
    'vivi': (245, 7.0, 1.20, 'iaei', dict(ende=1.33)),
    'malte': (135, 3.5, 1.03, 'aeou', dict(heiser=.22, singsang=True)),
    'paar': (165, 4.0, 1.10, 'uom', dict(dumpf=700, zweite=110 / 165)),
    'riesenkopf': (60, 3.0, .80, 'aoie', dict(gezogen=True, verzerrt=3, hall=4)),
    'kabine': (110, 5.0, .95, 'aeou', dict(dumpf=900, hohl=True)),
}


def zufall(a, b):
    return m.rng.uniform(a, b)


class Mund:
    """Setzt einen Laut aus Stücken zusammen. Grundton und Selbstlaut laufen dazwischen weich ineinander."""
    def __init__(self, wer):
        self.wer = wer
        self.f0, self.tempo, self.r, self.laute, self.art = STIMMEN[wer]
        self.stuecke = []  # Dauer, f0 von, f0 bis, Selbstlaut von, bis, Lautstärke von, bis, Luft 0-1

    def ton(self, d, von, bis, a, b=None, g0=1., g1=None, luft=0.):
        self.stuecke.append((d, self.f0 * von, self.f0 * bis, a, b or a, g0, g0 if g1 is None else g1, luft))
        return self

    def stille(self, d):
        return self.ton(d, 1, 1, 'a', g0=0)

    def klang(self, rauh=None, zittern=.012):
        rauh = self.art.get('heiser', .06) if rauh is None else rauh
        n = sum(int(d * SR) for d, *_ in self.stuecke)
        f0, g, luft = np.zeros(n), np.zeros(n), np.zeros(n)
        F = np.zeros((3, n))
        p = 0
        for d, f1, f2, a, b, g0, g1, l in self.stuecke:
            k = int(d * SR)
            x = np.linspace(0, 1, k)
            f0[p:p + k] = f1 * (f2 / f1) ** x
            g[p:p + k] = g0 + (g1 - g0) * x
            luft[p:p + k] = l
            for i in range(3):
                F[i, p:p + k] = (RESONANZ[a][i] * (1 - x) + RESONANZ[b][i] * x) * self.r
            p += k
        weich = np.ones(int(.022 * SR)) / int(.022 * SR)
        g = np.convolve(np.pad(g, len(weich), 'constant'), weich, 'same')[len(weich):-len(weich)]
        F = np.stack([np.convolve(np.pad(y, len(weich) * 2, 'edge'), np.ones(2 * len(weich)) / (2 * len(weich)), 'same')[2 * len(weich):-2 * len(weich)] for y in F])
        lauf = m.rng.normal(size=n // 220 + 3)
        f0 = f0 * (1 + zittern * np.interp(np.arange(n), np.arange(len(lauf)) * 220, lauf) + rauh * .03 * np.interp(np.arange(n), np.arange(len(lauf)) * 220, np.roll(lauf, 7)))
        phase = 2 * np.pi * np.cumsum(f0) / SR
        x = np.zeros(n)
        for k in range(1, int(min(70, 5200 / f0.mean())) + 1):
            f = k * f0
            w = sum(s / (1 + ((f - F[i]) / b) ** 2) for i, (s, b) in enumerate(zip(STAERKE, BREITE * (1.5 if self.art.get('nase') else 1))))
            if self.art.get('nase'):
                w = w + .5 / (1 + ((f - 1050) / 160) ** 2)
            x += (w + .012) * np.sin(k * phase) * (f < 6000)
        # Luft: Rauschen durch dieselben Resonanzen, gemittelt über den Laut
        r = m.rng.normal(size=n)
        s = np.fft.rfft(r)
        fr = np.fft.rfftfreq(n, 1 / SR)
        s *= sum(st / (1 + ((fr - F[i].mean()) / (b * 2.2)) ** 2) for i, (st, b) in enumerate(zip(STAERKE, BREITE))) + .02
        r = np.fft.irfft(s, n)
        r *= x.std() / (r.std() or 1) if x.std() else 1
        puls = .5 + .5 * np.sin(phase)
        y = x * (1 - luft) + r * (luft + rauh * .5 * (1 - luft) * puls)
        return y * g * huelle(n, .008, .02)

    def silben(self, zahl, hoehe=1., tempo=1.):
        """Brabbeln: zufälliger Mitlaut und Selbstlaut je Silbe"""
        teile, art = [], self.art
        d = 1 / (self.tempo * tempo)
        laute = [c for c in self.laute if c in RESONANZ]
        for i in range(zahl):
            rest = zahl - 1 - i
            mit = m.rng.choice(list('bdgmnwls'))
            va, vb = m.rng.choice(laute), m.rng.choice(laute)
            schwankt = art.get('schwankt', .12)
            f = hoehe * (1 + zufall(-schwankt, schwankt))
            if art.get('singsang'):
                f = hoehe * (1.12 if i % 2 else .94)
            if art.get('betont'):
                f = hoehe * (1.1 if i % 2 == 0 else .95)
            f *= 1.05 - .1 * i / max(1, zahl - 1) if art.get('ende') is None else 1
            ende = f * (art.get('ende') or .93) if rest == 0 else f * zufall(.97, 1.03)
            laut = 1. if not art.get('betont') or i % 2 == 0 else .55
            if art.get('lauter'):
                laut = .5 + .5 * i / max(1, zahl - 1)
            lang = d * (3 if art.get('gezogen') and rest == 0 else 1)
            if art.get('gezogen') and rest == 0:
                ende = f * .8
            p = Mund(self.wer)
            if mit in 'bdg':
                p.stille(.04 if d > .16 else .025)
            elif mit in 'mnlw':
                p.ton(.06 if d > .16 else .035, f, f, 'u', va, .35, .5)
            v = max(.05, lang - (.04 if d > .16 else .025) - (.08 if mit == 's' and d > .16 else 0))
            p.ton(v * .75, f, (f + ende) / 2, va, vb if art.get('heiser', 0) > .3 else va, laut, laut)
            p.ton(v * .25, (f + ende) / 2, ende, vb if art.get('heiser', 0) > .3 else va, None, laut, laut * (.15 if art.get('hart') else .4))
            x = p.klang()
            if mit in 'bdg':
                a = int((.03 if d > .16 else .018) * SR)
                k = ab(rauschen(.02, 400, 4500), 220) * np.abs(x).max() * .5
                x[a:a + len(k)] += k
            if mit == 's':
                z = rauschen(.08 if d > .16 else .05, 4000) * .25 * np.abs(x).max()
                if art.get('pfeift'):
                    z = z + m.schwingung(3400, len(z)) * .12 * np.abs(x).max()
                x = np.concatenate([z * huelle(len(z), .015, .015), x])
            teile.append(x)
            if art.get('pause') and (i + 1) % art['pause'] == 0 and rest:
                teile.append(np.zeros(int(.3 * SR)))
        return np.concatenate(teile)


def nachbearbeiten(wer, x):
    art = STIMMEN[wer][4] if wer in STIMMEN else {}
    if art.get('verzerrt'):
        x = saettigen(x, art['verzerrt'])
    if art.get('dumpf'):
        x = band(np.pad(x, (0, 2000)), None, art['dumpf'], 2)
    if art.get('hohl'):
        x = m.hall(np.atleast_2d(np.pad(x, (0, int(.25 * SR)))), .22, .5, 150, 900)[0]
    if art.get('hall'):
        x = m.hall(np.atleast_2d(np.pad(x, (0, int(1.5 * SR)))), art['hall'], .45, 80, 3000)[0] * huelle(len(x) + int(1.5 * SR), .001, .6)
    return x


def folge(p, zahl, je_sekunde, laut, von, bis, luft=.3, anteil=.55, g0=1., g1=.6):
    """Wiederholte Stöße, für Lachen, Kichern und Schluchzen"""
    for i in range(zahl):
        a = von + (bis - von) * i / max(1, zahl - 1)
        g = g0 + (g1 - g0) * i / max(1, zahl - 1)
        d = 1 / je_sekunde
        p.ton(d * (1 - anteil), a, a, laut, None, g * .12, g * .12, 1.)
        p.ton(d * anteil, a * 1.06, a * .96, laut, None, g, g * .7, luft * .3)
    return p


def atem(d, von, bis, form):
    return fahrt(d, von, bis, 1) * np.interp(np.linspace(0, 1, int(round(d * SR))), *form)


def laut(wer, was, nr):
    """Ein Laut. Jede Fassung fällt durch den Zufall etwas anders aus."""
    p = Mund(wer)
    z = zufall
    if was == 'brabbeln':
        zahl = 3 + (nr * 2 + 1) % 4
        if wer == 'paar':
            a = p.silben(zahl)
            m_ = Mund(wer)
            m_.f0 *= p.art['zweite']
            b = m_.silben(zahl)
            return mische(max(len(a), len(b)) / SR, (0, a, 1), (0, b, .9))
        return p.silben(zahl)
    if was == 'megafon':
        return saettigen(band(p.silben(4, 1.25, 1.15), 500, 3000), 4)
    if was == 'grunzen':
        return p.ton(z(.2, .45), .78, .62, 'u', 'o', 1, .5).klang(.6)
    if was == 'schlag':
        return p.ton(z(.05, .08), 1.25, 1.5, 'a', None, .5, 1).ton(z(.18, .32), 1.5, 1.05, 'a', 'ö', 1, .3).klang(.5)
    if was in ('schmerz', 'krampf'):
        if was == 'krampf':
            return p.ton(.8, 1.15, .95, 'e', 'u', 1, .5).klang(.9, .06)
        return p.ton(.05, 1.3, 1.7, 'a', None, .6, 1).ton(z(.25, .5), 1.7, 1.15, m.rng.choice(['a', 'o', 'e']), 'a', 1, .25).klang()
    if was == 'ausholen':
        if wer == 'kante':
            return p.ton(1.2, .85, 1.1, 'u', 'o', .15, 1).klang(.4)
        return p.ton(z(.3, .45), .9, 1.35, 'o', 'a', .3, 1).klang(.4)
    if was == 'schrei':
        return p.ton(.1, 1.6, 2.4, 'a', None, .6, 1).ton(z(.7, 1.3), 2.4, 1.9, 'a', 'e', 1, .7).klang(.35, .03)
    if was == 'stoehnen':
        return p.ton(z(.4, .7), .95, .85, 'u', 'o', .4, .8, .15).ton(z(.6, 1.2), .85, .72, 'o', 'u', .8, .1, .3).klang()
    if was == 'heulen':
        for i in range(3):
            p.ton(.12, 1.5, 1.95, 'u', None, .3, 1).ton(.42, 1.95, 1.45, 'u', 'a', 1, .4).ton(.12, 1.4, 1.5, 'u', None, .1, .1, 1)
        return p.klang(.25, .035)
    if was == 'schluchzen':
        return folge(p, 5, 3.4, 'u', 2., 1.6, .8).klang(.3, .03)
    if was == 'lachen':
        if wer == 'fistus':
            return folge(p, 6, 4.6, 'a', 1.35, 1.05).klang(.5)
        v = 'o' if wer in ('kante', 'broesel', 'mann_tief', 'riesenkopf') else 'a'
        return folge(p, int(z(5, 8)), {'kante': 2.6, 'broesel': 3.4, 'riesenkopf': 2.4}.get(wer, 4.8), v, 1.3, 1.).klang()
    if was == 'kichern':
        return folge(p, int(z(8, 12)), 6.5, 'i', 1.9, 1.6, .7, .45, .8, .5).klang(.4)
    if was == 'meckern':
        for i in range(3):
            p.ton(.05, 1.1, 1.25, 'e', None, .2, 1).ton(z(.14, .28), 1.25 - i * .07, 1.05 - i * .07, 'e', 'a', 1, .3).stille(.04)
        return p.klang()
    if was == 'ekel':
        return p.ton(.12, 1.2, 1.7, 'i', None, .4, 1).ton(.7, 1.7, 1.2, 'i', 'e', 1, .3).klang(.4)
    if was == 'jubeln':
        return p.ton(.3, 1.2, 1.5, 'u', None, .6, .9).ton(.15, 1.5, 2.2, 'u', 'u', .9, 1).ton(.75, 2.2, 1.9, 'u', 'a', 1, .5).klang(.2, .02)
    if was == 'erschrecken':
        return np.concatenate([atem(.18, 900, 2600, ([0, .7, 1], [0, 1, .4])) * .5, p.ton(.3, 1.9, 2.2, 'o', None, .8, .3).klang() * 1.])
    if was == 'schnarchen':
        t = zeit(1.4)
        rein = band(m.rng.normal(size=len(t)), 90, 900) * (.5 + .5 * np.sign(np.sin(2 * np.pi * 27 * t))) * np.interp(t, [0, .3, 1.2, 1.4], [0, .7, 1, 0])
        raus = atem(1.3, 1500, 700, ([0, .2, 1], [0, .5, 0])) + m.schwingung(980, int(1.3 * SR)) * np.interp(zeit(1.3), [0, .2, 1.3], [0, .06, 0])
        return mische(3, (0, rein / np.abs(rein).max(), 1), (1.6, raus, .5))
    if was == 'jammern':
        return p.ton(.5, 1.3, 1.6, 'u', 'i', .4, .9).ton(1., 1.6, 1.05, 'i', 'u', .9, .1).klang(.5, .03)
    if was == 'seufzen':
        return p.ton(.25, 1.25, 1.2, 'a', None, .2, .9, .4).ton(1.25, 1.2, .8, 'a', 'u', .9, .05, .55).klang(.4)
    if was == 'bruellen':
        return saettigen(p.ton(.12, 1.5, 2.1, 'a', None, .5, 1).ton(1.38, 2.1, 1.8, 'a', 'ö', 1, .8).klang(1., .05), 3)
    if was == 'schnaufen':
        return np.concatenate([atem(.42, 700, 1500, ([0, .6, 1], [0, 1, 0])) if i % 2 == 0 else atem(.58, 1300, 500, ([0, .25, 1], [0, 1, 0])) for i in range(4)])
    if was == 'luftholen':
        return atem(1.2 if wer != 'runa' else .8, 500, 2300, ([0, .85, 1], [.05, 1, 0]))
    if was == 'husten':
        d = 1.
        return mische(d, *[(t, ab(band(m.rng.normal(size=int(.24 * SR)), 250, 3500), 16) + Mund(wer).ton(.24, 1.3, .8, 'a', None, 1, .1).klang(1.) * .8, g) for t, g in ((0, 1), (.27, .8), (.52 + .1 * nr, .9))])
    if was == 'hicksen':
        return p.ton(.03, 1.6, 2., 'i', None, .3, 1).ton(.09, 2., 3., 'i', 'u', 1, .6).stille(.18).klang(.2)
    if was in ('ruelpsen', 'ruelpsbombe'):
        d = 2.5 if was == 'ruelpsbombe' else (.45, .7, 1.2, .55, .95)[nr % 5]
        x = Mund(wer).ton(d * .15, .5, .68, 'o', None, .4, 1).ton(d * .55, .68, .75, 'o', 'a', 1, .95).ton(d * .3, .75, .5, 'a', 'ö', .95, .1).klang(1., .1)
        tor = .55 + .45 * np.sign(np.sin(2 * np.pi * np.cumsum(np.interp(np.arange(len(x)), [0, len(x)], [34, 21]) * (1 + .3 * np.interp(np.arange(len(x)), np.arange(0, len(x) + 900, 900), m.rng.normal(size=len(np.arange(0, len(x) + 900, 900)))))) / SR))
        return saettigen(x * np.convolve(tor, np.ones(120) / 120, 'same'), 2.5 if was == 'ruelpsen' else 4)
    if was == 'wuergen':
        x = p.ton(.35, .8, 1.1, 'u', 'ö', .2, 1).stille(.12).ton(.5, 1.0, .7, 'ö', 'u', 1, .2).stille(.2).klang(1., .08)
        return x + gluck(len(x) / SR + .01, 14, 150, 400)[:len(x)] * .25
    if was == 'kotzen':
        stimme = Mund(wer).ton(.3, .8, 1.1, 'u', 'ö', .3, 1).ton(1.4, 1.15, .85, 'ö', 'o', 1, .7).ton(.4, .85, .7, 'o', None, .7, .1).stille(.9).klang(1., .09)
        n = len(stimme)
        schwall = rauschen(3, 300, 2600)[:n] * np.interp(np.arange(n) / SR, [0, .3, .45, 1.7, 2.3, 3], [0, 0, 1, .8, .1, 0]) * .8
        return stimme + schwall + gluck(3, 45, 200, 900)[:n] * .6 * np.interp(np.arange(n) / SR, [0, .4, 2.6, 3], [0, 1, .6, 0])
    if was == 'groelen':
        f, v, d = [(213, 'ö', .91), (240, 'ö', .91), (213, 'ö', .23), (240, 'ö', .23), (213, 'a', .9), (240, 'a', .9), (213, 'e', .45), (240, 'e', .45)][nr]
        p.f0 = f
        k = .035
        return np.concatenate([ab(rauschen(k, 300, 3000), 90) * .25, p.ton(d - k, 1, 1, v, 'i' if v == 'e' else v, 1, .75).klang(.45, .006)])
    if was == 'schmatzen':
        return mische(1, *[(t + z(0, .05), rund(ab(rauschen(.05, 700, 5200), 70)) + ab(ton.gleiten(.05, 700, 1500), 60) * .5, z(.5, 1)) for t in (.05, .3, .52, .8)])
    if was == 'spucken':
        return mische(.4, (0, ab(rauschen(.12, 900, 7000), 28), 1), (.05, gluck(.3, 45, 400, 1100), .5))
    raise KeyError(was)


def zischen(d, je_sekunde, tief=1800, hoch=7500, spitz=1.):
    """Geflüster: Rauschen, das wie Silben an- und abschwillt und die Farbe wechselt"""
    n = int(d * SR)
    x = np.zeros(n)
    t = 0.
    while t < d - .12:
        k = zufall(.6, 1.3) / je_sekunde
        f = zufall(tief, hoch * .7)
        y = band(m.rng.normal(size=int(k * SR) + 1000), f, f * zufall(1.4, 2.2))[500:-500]
        y = y[:max(0, n - int(t * SR))]
        x[int(t * SR):int(t * SR) + len(y)] += y * np.sin(np.linspace(0, np.pi, len(y))) ** spitz * zufall(.4, 1)
        t += k * zufall(.85, 1.25)
    return x * huelle(n, .03, .1)


def chor(d, machen, zahl=12, versatz=.06):
    teile = []
    for i in range(zahl):
        x = machen(['mann_tief', 'mann_hell', 'frau'][i % 3], i)
        teile.append((zufall(0, versatz), x / (np.abs(x).max() or 1), zufall(.5, 1)))
    return mische(d, *teile)


def menge(was, nr):
    def einer(wer, was_):
        q = laut(wer, was_, nr)
        return q
    if was in ('jubel', 'jubel_muede', 'zugabe'):
        if was == 'jubel':
            return chor(3, lambda w, i: np.concatenate([np.zeros(int(zufall(0, .5) * SR)), einer(w, 'jubeln'), np.zeros(int(zufall(0, .2) * SR)), einer(w, 'jubeln')]), 18) + knistern(3, 260, 900, 4500) * .8 * np.interp(zeit(3), [0, .3, 2, 3], [0, 1, .8, 0])
        if was == 'zugabe':  # drei Silben im Takt, zweimal, ohne Wort
            return chor(2, lambda w, i: np.concatenate([Mund(w).ton(.16, 1.2, 1.2, 'u').stille(.05).ton(.2, 1.35, 1.35, 'a').stille(.05).ton(.3, 1.2, 1.1, 'e').stille(.24).klang()] * 2), 14)
        d = (3, 2, 1.5)[nr]
        return chor(d, lambda w, i: Mund(w).ton(.25, 1.1, 1.25, 'u', None, .3, .8, .2).ton(d - .6, 1.25, .85, 'u', 'o', .8, .1, .35).klang(), 12 - 3 * nr)
    if was == 'raunen':
        d = 2 + nr * .5
        return chor(d, lambda w, i: np.concatenate([np.zeros(int(zufall(0, .4) * SR)), Mund(w).silben(4 + nr * 2, .95 + .12 * nr, 1.1)]), 8 + nr * 5) * (.4 + .3 * nr)
    if was == 'lachen':
        return chor(4, lambda w, i: np.concatenate([np.zeros(int(zufall(0, .6) * SR)), einer(w, 'lachen'), np.zeros(int(zufall(0, .15) * SR)), einer(w, 'lachen')]), 24)
    if was == 'buhen':
        return chor(2.5, lambda w, i: Mund(w).ton(.2, 1.1, 1.15, 'u', None, .3, 1).ton(zufall(1.4, 2.1), 1.15, .8, 'u', None, 1, .2).klang(), 18, .2)
    if was == 'stoehnen':
        return chor(2, lambda w, i: einer(w, 'stoehnen'), 12, .2)
    if was == 'groelen':
        if nr == 3:
            return chor(1, lambda w, i: laut('fistus', 'ruelpsen', i)[:int(.95 * SR)], 6)
        def ruf(w, i):
            q = Mund(w)
            q.f0 = m.rng.choice([213, 240]) * (2 if w == 'frau' else 1) * 2 ** (zufall(-70, 70) / 1200) / (2 if w == 'mann_tief' else 1)
            if nr == 0:
                return q.ton(.9, 1, 1, 'ö', None, 1, .7).klang(.3)
            if nr == 1:
                return q.ton(.22, 1, 1, 'ö').stille(.05).ton(.3, 1.12, 1.1, 'ö', None, 1, .6).klang(.3)
            if nr == 2:
                return q.ton(.9, 1.1, 1, 'a', None, 1, .6).klang(.3)
            return q.ton(.22, 1.1, 1.2, 'e', 'i').stille(.2).ton(.3, 1.1, 1.2, 'e', 'i', 1, .6).klang(.3)
        return chor(1, ruf, 14)
    if was in ('pruegelei', 'gemurmel'):  # Schleifen von 10 s, der Rest läuft vorn weiter
        teile = []
        for i in range(60 if was == 'pruegelei' else 90):
            w = ['mann_tief', 'mann_hell', 'frau'][i % 3]
            if was == 'gemurmel':
                x = Mund(w).silben(int(zufall(4, 9)))
            else:
                x = laut(w, m.rng.choice(['schmerz', 'schrei', 'meckern', 'ausholen', 'stoehnen']), i)
            teile.append((zufall(0, 10), x / np.abs(x).max(), zufall(.25, 1) * (1 if was == 'gemurmel' else .8)))
        if was == 'pruegelei':
            teile += [(zufall(0, 10), ton.schlag(), zufall(.4, 1)) for _ in range(30)]
        x = mische(10, *teile, kreis=True)
        return band(x, 120, 2200 if was == 'gemurmel' else 6000, 2)
    raise KeyError(was)


DATEIEN = {
    'fistus': 'brabbeln 6 grunzen 4 schlag 6 schmerz 4 ruelpsen 5 ruelpsbombe 1 hicksen 3 wuergen 3 kotzen 3 husten 3 kichern 3 lachen 2 groelen 8 '
              'bruellen 3 schnaufen 2 luftholen 1 jammern 3 krampf 2 schnarchen 1 seufzen 2',
    'mann_tief': 'brabbeln 4 schmerz 3 lachen 2 schrei 2 meckern 2 ausholen 2 stoehnen 2 heulen 2 ekel 1 jubeln 1 schnarchen 1',
    'mann_hell': 'brabbeln 4 schmerz 3 lachen 2 schrei 2 meckern 2 ausholen 2 stoehnen 2 heulen 2 ekel 1 jubeln 1 schnarchen 1',
    'frau': 'brabbeln 4 schmerz 3 lachen 2 schrei 2 meckern 2 ausholen 2 stoehnen 2 heulen 2 ekel 1 jubeln 1',
    'kante': 'brabbeln 3 schmerz 2 ausholen 2 lachen 1 stoehnen 2',
    'strich': 'brabbeln 3 schmerz 2 ausholen 2 lachen 1 schrei 2 stoehnen 2',
    'broesel': 'brabbeln 3 schmerz 2 ausholen 2 lachen 2 heulen 2 schluchzen 1 stoehnen 2',
    'ingo': 'brabbeln 3 schmerz 2 ausholen 2 lachen 2 luftholen 1 stoehnen 2',
    'holger': 'brabbeln 3 schmerz 2 lachen 1 schrei 1 stoehnen 1',
    'runa': 'brabbeln 3 schmerz 2 ausholen 2 lachen 1 luftholen 1 megafon 2 stoehnen 1',
    'vivi': 'brabbeln 3 schmerz 2 lachen 1',
    'malte': 'brabbeln 3 schmerz 2 ausholen 2 erschrecken 1 lachen 1 schrei 1 stoehnen 1',
    'paar': 'brabbeln 2 schmatzen 4',
    'riesenkopf': 'brabbeln 3 lachen 2 spucken 1',
    'kabine': 'brabbeln 4 schrei 2',
    'menge': 'jubel 2 jubel_muede 3 raunen 3 lachen 1 buhen 1 stoehnen 1 groelen 5 zugabe 1 pruegelei 1 gemurmel 1',
    'krawatte': 'zischeln 4 fauchen 2',
    'fluestern': 'zischen 4',
}


def machen(wer, was, nr):
    if wer == 'menge':
        return menge(was, nr)
    if wer == 'krawatte':
        return zischen(zufall(.8, 1.5), 7, 3500, 11000) if was == 'zischeln' else ab(rauschen(.9, 2500, 11000), 2.2) * huelle(int(.9 * SR), .01, .2) + zischen(.9, 9, 2500, 9000) * .5
    if wer == 'fluestern':
        return zischen(3, 5.5, 900, 6500, .7)
    return nachbearbeiten(wer, laut(wer, was, nr))


if __name__ == '__main__':
    ordner = sys.argv[1]
    os.makedirs(ordner, exist_ok=True)
    dateien = []
    for wer in sys.argv[2:] or DATEIEN:
        liste = DATEIEN[wer].split()
        for was, zahl in zip(liste[::2], liste[1::2]):
            for nr in range(int(zahl)):
                m.rng = np.random.default_rng(zlib.crc32(f'{wer}{was}{nr}'.encode()))  # bei jedem Lauf gleich
                datei = f'{ordner}/{wer}_{was}_{nr + 1}.wav'
                ton.schreiben(datei, machen(wer, was, nr))
                dateien.append(datei)
    m.eintragen(dateien, 'stimme.py')
    print(len(dateien), 'Stimmdateien')
