"""Erzeugt alle Musikstücke aus Noten (Pflichtenheft, Kapitel 20). Braucht NumPy und ffmpeg.
Aufruf: python3 quellen/musik.py musik [stück ...]      ohne Namen entstehen alle
        python3 quellen/musik.py --pruefen              prüft nur die Noten"""
import os, re, subprocess, sys, tempfile, wave
import numpy as np

SR = 44100
HALBTON = {'C': 0, 'D': 2, 'E': 4, 'F': 5, 'G': 7, 'A': 9, 'B': 11}
AKKORD = {'': (0, 4, 7), 'm': (0, 3, 7), '6': (0, 4, 7, 9), 'm6': (0, 3, 7, 9), '7': (0, 4, 7, 10), 'm7': (0, 3, 7, 10)}

# ---------------------------------------------------------------- Noten
QUIETSCHER = 'A4 r A4 r r A4 r r | A4 r A4 r r A4 r r | A4 r A4 r r A4 r r | A4 r A4 r C5 r E5 r |'
JAZZ_A = 'F6 | D7 | Gm7 | C7 | Am7 | D7 | Gm7 C7 | F6 |'
JAZZ_B = 'Bb6 | Bbm6 | Am7 | D7 | G7 | G7 | Gm7 | C7 |'
JAZZ_MOTIV = 'A4- r C5 D5- A4- | F#4- r A4 D5-- | Bb4- r D5 F5- D5- | E5- C5 Bb4 G4-- |'
INGO_AKKORDE = 'Bb | F | Gm | Eb | Bb | F | Eb | F |'
INGO_MOTIV = 'F5 r D5 F5 Bb5-- | F5 r C5 G5 A5-- | D5 r G5 Eb5 Bb5-- | Eb5- C5- G5-- |'
INGO_ANTWORT = 'F5 r D5 F5 Bb5-- | F5 r C5 G5 A5-- | G5 r Eb5 F5 Bb5-- | F5- Bb5- A5-- |'
SUCHE_AKKORDE = 'Eb | Ab/Eb | Eb | Ab/Eb |'
REFRAIN_AKKORDE = 'Eb | Bb/D | Cm | Ab6 Bb |'
REFRAIN = 'G4. Bb4 Eb5-- | D5. C5 F5-- | C5- Eb5- G5-- | F5. Eb5 D5-- |'  # ein Punkt sind drei Achtel
CANCAN_THEMA = ('G4-- | A4 C5 B4 A4 | D5- D5- | D5 E5 B4 C5 | A4- A4- | A4 C5 B4 A4 | G4 G5 F#5 E5 | D5 C5 B4 A4 |'
                'G4-- | A4 C5 B4 A4 | D5- D5- | D5 E5 B4 C5 | A4- A4- | A4 C5 B4 A4 | G4 D5 A4 B4 | G4-- |')
CANCAN_MITTE = ('F#6- D6- | B5- A5- | A5 E5 F#5 G5 | F#5 E5 D5- | F#6- D6- | B5- A5- | G#5 A5 B5 C#6 | E6 D6 D6- |'
                'F#6- D6- | B5- A5- | A5 E5 F#5 G5 | F#5 E5 D5- | F#6- D6- | B5- A5- | G#5 A5 B5 C#6 | D6 A5 D6- |')
CANCAN_THEMA_AKKORDE = 'G | D7 | G | G | D7 | D7 | G | D7 | G | D7 | G | G | D7 | D7 | G D7 | G |'
CANCAN_MITTE_AKKORDE = 'D | G D | A7 | D | D | G D | A7 | D | D | G D | A7 | D | D | G D | A7 | D |'


def ton(name):
    """C4 -> 60"""
    m = re.fullmatch(r'([A-G])([#b]?)(\d)', name)
    return 12 * (int(m[3]) + 1) + HALBTON[m[1]] + {'#': 1, 'b': -1, '': 0}[m[2]]


def takte(text):
    return [t.split() for t in text.split('|') if t.strip()]


def noten(text, laenge=8):
    """Noten -> [(Achtel ab Anfang, Dauer in Achteln, Tonhöhe)]"""
    aus = []
    for nr, t in enumerate(takte(text)):
        p = nr * laenge
        for z in t:
            name = z.rstrip('-.')
            d = 3 if z.endswith('.') else {0: 1, 1: 2, 2: 4}[z.count('-')]
            if name != 'r':
                aus.append((p, d, ton(name)))
            p += d
    return aus


def akkorde(text, laenge=8):
    """Akkorde -> [(Achtel ab Anfang, Dauer, Grundton 0-11, Töne 0-11, Bass 0-11)]"""
    aus = []
    for nr, t in enumerate(takte(text)):
        for i, z in enumerate(t):
            oben, _, bass = z.partition('/')
            m = re.fullmatch(r'([A-G][#b]?)(.*)', oben)
            g = (ton(m[1] + '4')) % 12
            aus.append((nr * laenge + i * laenge // len(t), laenge // len(t), g,
                        [(g + x) % 12 for x in AKKORD[m[2]]], ton(bass + '4') % 12 if bass else g))
    return aus


def pruefen():
    """Volle Takte, betonte Noten im Akkord, keine Ähnlichkeit mit dem Can-Can."""
    fehler = []
    stuecke = [('Zappeltechno', QUIETSCHER, 'Am | Am | Am | Am |', 8), ('Jazz', JAZZ_MOTIV, 'F6 | D7 | Gm7 | C7 |', 8),
               ('Ingo, Motiv', INGO_MOTIV, 'Bb | F | Gm | Eb |', 8), ('Ingo, Antwort', INGO_ANTWORT, 'Bb | F | Eb | F |', 8),
               ('Refrain', REFRAIN, REFRAIN_AKKORDE, 8),
               ('Can-Can, Thema', CANCAN_THEMA, CANCAN_THEMA_AKKORDE, 4), ('Can-Can, Mitte', CANCAN_MITTE, CANCAN_MITTE_AKKORDE, 4)]

    def folgen(text):
        h = [n[2] for n in noten(text)]
        s = [b - a for a, b in zip(h, h[1:])]
        return {tuple(s[i:i + 4]) for i in range(len(s) - 3)}
    verboten = folgen(CANCAN_THEMA) | folgen(CANCAN_MITTE)
    for name, text, akk, laenge in stuecke:
        for nr, t in enumerate(takte(text), 1):
            summe = sum(3 if z.endswith('.') else {0: 1, 1: 2, 2: 4}[z.count('-')] for z in t)
            if summe != laenge:
                fehler.append(f'{name}, Takt {nr}: {summe} statt {laenge} Achtel')
        if len(takte(text)) != len(takte(akk)):
            fehler.append(f'{name}: {len(takte(text))} Takte, aber {len(takte(akk))} mit Akkorden')
        ak = akkorde(akk, laenge)
        for p, _, h in noten(text, laenge):
            if p % 4 == 0 and laenge == 8:  # der Can-Can hat Durchgänge auf der Eins, seine Noten sind vorgegeben
                gilt = next(a for a in reversed(ak) if a[0] <= p)
                if h % 12 not in gilt[3]:
                    fehler.append(f'{name}, Takt {p // laenge + 1}: betonte Note {h} passt nicht zum Akkord')
        if not name.startswith('Can-Can') and folgen(text) & verboten:
            fehler.append(f'{name}: fünf Noten wie im Can-Can')
    return fehler


# ---------------------------------------------------------------- Klangerzeugung
rng = np.random.default_rng(4)


def hz(h, cent=0):
    return 440 * 2 ** ((h - 69 + cent / 100) / 12)


def zeit(d):
    return np.arange(int(round(d * SR))) / SR


def huelle(n, an, ab):
    """Einschwingen und Ausklingen in Sekunden, dazwischen 1"""
    e = np.ones(n)
    a, b = min(n, max(1, int(an * SR))), min(n, max(1, int(ab * SR)))
    e[:a] *= np.linspace(0, 1, a)
    e[n - b:] *= np.linspace(1, 0, b)
    return e


def schwingung(f, n, form='sinus', phase=0.0):
    """f ist eine Zahl oder ein Feld in Hz. Säge und Rechteck ohne hörbare Spiegelfrequenzen (PolyBLEP)."""
    dt = np.broadcast_to(np.asarray(f, float) / SR, (n,))
    p = (phase + np.cumsum(dt)) % 1
    if form == 'sinus':
        return np.sin(2 * np.pi * p)
    if form == 'dreieck':
        return 4 * np.abs(p - .5) - 1

    def blep(q):
        r = np.zeros(n)
        a, b = q < dt, q > 1 - dt
        x = q[a] / dt[a]
        r[a] = 2 * x - x * x - 1
        x = (q[b] - 1) / dt[b]
        r[b] = x * x + 2 * x + 1
        return r
    if form == 'saege':
        return 2 * p - 1 - blep(p)
    return np.where(p < .5, 1., -1.) + blep(p) - blep((p + .5) % 1)


def band(x, tief=None, hoch=None, steil=4):
    """Filter über die ganze Länge. Rechnet im Kreis, Schleifen bleiben also nahtlos."""
    s = np.fft.rfft(x, axis=-1)
    f = np.fft.rfftfreq(x.shape[-1], 1 / SR)
    f[0] = 1e-3
    g = np.ones_like(f)
    if tief:
        g /= np.sqrt(1 + (tief / f) ** (2 * steil))
    if hoch:
        g /= np.sqrt(1 + (f / hoch) ** (2 * steil))
    return np.fft.irfft(s * g, x.shape[-1], axis=-1)


def rauschen(d, tief=None, hoch=None):
    n = int(round(d * SR))
    return band(rng.uniform(-1, 1, n + 2048), tief, hoch)[1024:1024 + n]


def hall(x, d=3., anteil=.3, tief=200, hoch=6000):
    """Nachhall aus ausklingendem Rauschen, im Kreis gerechnet"""
    n = x.shape[-1]
    m = min(n, int(d * SR))
    ir = np.zeros((2, n))
    ir[:, :m] = rng.normal(size=(2, m)) * np.exp(-6.9 * np.arange(m) / m)
    ir = band(ir, tief, hoch, 2)
    ir /= np.sqrt((ir ** 2).sum(axis=1, keepdims=True))
    return x + anteil * np.fft.irfft(np.fft.rfft(x) * np.fft.rfft(ir), n)


RESONANZ = {'a': (730, 1090, 2440), 'e': (530, 1840, 2480), 'o': (570, 840, 2410), 'ö': (400, 1600, 2300)}


def stimme(f0, d, laut='a', an=.15, ab=.2, zittern=.01):
    """Gesungener Selbstlaut: Obertöne, gewichtet mit den Resonanzen des Mundraums"""
    n = int(round(d * SR))
    f = f0 * (1 + zittern * np.sin(2 * np.pi * (5 + rng.uniform(-.5, .5)) * zeit(d) + rng.uniform(0, 6)))
    p = 2 * np.pi * np.cumsum(f) / SR
    aus = np.zeros(n)
    for k in range(1, int(min(40, 4500 / f0)) + 1):
        g = sum(a / (1 + ((k * f0 - r) / b) ** 2) for r, a, b in zip(RESONANZ[laut], (1, .6, .25), (110, 140, 220)))
        aus += (g + .02) * np.sin(k * p + rng.uniform(0, 6))
    return aus * huelle(n, an, ab)


class Spur:
    """Stereospur. In einer Schleife läuft Ausklingendes am Anfang weiter."""
    def __init__(self, dauer, schleife=True):
        self.n, self.schleife = int(round(dauer * SR)), schleife
        self.d = np.zeros((2, self.n))

    def dazu(self, t, x, laut=1., links=1., rechts=1.):
        x = np.atleast_2d(x) * laut
        a = int(round(t * SR))
        if self.schleife:
            stelle = (a + np.arange(x.shape[1])) % self.n
            for k, g in ((0, links), (1, rechts)):
                np.add.at(self.d[k], stelle, x[min(k, x.shape[0] - 1)] * g)
        elif a < self.n:
            m = min(self.n - a, x.shape[1])
            for k, g in ((0, links), (1, rechts)):
                self.d[k, a:a + m] += x[min(k, x.shape[0] - 1), :m] * g


# ---------------------------------------------------------------- Schlagzeug und Klänge
def bassdrum(d=.25):
    t = zeit(d + .05)
    f = np.where(t < .06, 160 * (48 / 160) ** (t / .06), 48)
    x = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t / (d / 3.5))
    klick = rauschen(.005, 1500) * .5
    x[:len(klick)] += klick
    return x * huelle(len(x), .0005, .02)


def hihat(d=.05):
    x = rauschen(d, 7000)
    return x * np.exp(-zeit(d) / (d / 4))


def klatschen():
    x = np.zeros(int(.15 * SR))
    for i in range(3):
        a = int(i * .012 * SR)
        r = rauschen((len(x) - a) / SR, 1000, 3000)[:len(x) - a]
        x[a:a + len(r)] += r * np.exp(-np.arange(len(r)) / SR / (.006 if i < 2 else .035))
    return x * huelle(len(x), .0005, .01) * 2


def snare(d=.12):
    t = zeit(d)
    return (rauschen(d, 1000) * 1.2 + .6 * np.sin(2 * np.pi * 190 * t)) * np.exp(-t / (d / 4)) * huelle(len(t), .0005, .01)


def becken(d=2.):
    return rauschen(d, 4000) * np.exp(-zeit(d) / (d / 4)) * huelle(int(round(d * SR)), .002, .05)


def pauke(h):
    t = zeit(1.2)
    return (np.sin(2 * np.pi * hz(h) * t * (1 + .02 * np.exp(-t * 20))) + .4 * np.sin(2 * np.pi * hz(h) * 1.5 * t)) * np.exp(-t * 4) * huelle(len(t), .002, .1)


def wirbel(d, von=.2, bis=1.):
    """Trommelwirbel, schwillt an"""
    x = np.zeros(int(round(d * SR)))
    s = snare(.09)
    for i in range(int(d * 28)):
        a = int((i / 28 + rng.uniform(-.003, .003)) * SR)
        m = min(len(s), len(x) - max(a, 0))
        if a >= 0 and m > 0:
            x[a:a + m] += s[:m] * (von + (bis - von) * i / (d * 28)) * rng.uniform(.8, 1)
    return x


def lage(toene, von):
    """Akkordtöne in die Oktave ab der Tonhöhe `von` legen"""
    return sorted(von + (x - von) % 12 for x in toene)


# ---------------------------------------------------------------- Stücke
def techno(bpm, schlaegerei=False):
    s16 = 60 / bpm / 4
    s = Spur(64 * 16 * s16)
    bass = Spur(64 * 16 * s16)
    bd, hh, kl, sn = bassdrum(), hihat(), klatschen(), snare()
    t = zeit(.09)
    b = schwingung(55, len(t), 'saege') * huelle(len(t), .003, .02)
    for takt in range(64):
        for i in range(16):
            p = (takt * 16 + i) * s16
            if i % 4 == 0:
                s.dazu(p, bd, .95)
            else:
                bass.dazu(p, b, .5)
            if takt >= 16 and i % 4 == 2:
                s.dazu(p, hh, .22)
            if takt >= 32 and i in (4, 12):
                s.dazu(p, kl, .5)
            if schlaegerei and i in (4, 12, 15):
                s.dazu(p, sn, .6 if i < 15 else .4)
    x = band(bass.d, 30, 300, 2)
    if schlaegerei:
        x = band(np.tanh(4 * x) * .45, None, 1800, 2)
    s.d += x
    # Quietscher: wie eine Sohle auf Fliesen, rutscht einen Halbton hoch
    n = int(.12 * SR)
    lauf = np.linspace(-1, 0, n)
    for takt in range(48, 64, 4):
        for p, _, h in noten(QUIETSCHER):
            f = hz(h) * 2 ** (lauf / 12)
            e = huelle(n, .008, .03)
            s.dazu((takt * 16 + p * 2) * s16, np.stack([schwingung(f * .985, n) * e, schwingung(f * 1.015, n) * e]), .2)
    return s.d


def jazz():
    a8 = 60 / 92 / 2
    s = Spur(32 * 8 * a8)
    besen = Spur(32 * 8 * a8)

    def swing(p):
        return (p // 2 * 2 + (4 / 3 if p % 2 else 0)) * a8

    def orgel(h, d, laut):
        n = int(round(d * SR))
        t = np.arange(n) / SR
        f = hz(h) * 2 ** (15 / 1200 * np.sin(2 * np.pi * 6 * t))
        return sum(g * schwingung(f * m, n) for m, g in ((1, 1), (2, .5), (3, .3))) * huelle(n, .002, .012) * laut
    form = [JAZZ_A, JAZZ_A, JAZZ_B, JAZZ_A]
    wisch = rauschen(.2, 2000, 8000) * huelle(int(.2 * SR), .08, .1)
    tupf = rauschen(.05, 2000, 8000) * np.exp(-zeit(.05) * 60)
    ride = rauschen(.3, 6000) * np.exp(-zeit(.3) * 14)
    for teil, akk in enumerate(form):
        start = teil * 64
        ak = akkorde(akk)
        for p, d, g, toene, _ in ak:
            griff = lage(toene, 53)
            if teil == 2:
                for h in griff:
                    s.dazu(swing(start + p), orgel(h, d * a8 * .98, .065))
            else:
                for q in range(p, p + d):
                    if q % 8 in (2, 6):
                        for h in griff:
                            s.dazu(swing(start + q), orgel(h, .16, .11))
            unten = 40 + (g - 40) % 12
            bassweg = [0, toene[1] - g, 7, toene[1] - g] if teil == 2 else [0, 7]
            schritt = 2 if teil == 2 else 4
            for i in range(d // schritt):
                h = unten + bassweg[i % len(bassweg)] % 12
                n = int(.55 * SR)
                s.dazu(swing(start + p + i * schritt), schwingung(hz(h), n, 'dreieck') * np.exp(-np.arange(n) / SR / .15) * huelle(n, .004, .03), .34)
        if teil != 2:
            for p, d, h in noten(JAZZ_MOTIV):
                s.dazu(swing(start + p), orgel(h + (12 if teil == 1 else 0), (swing(start + p + d) - swing(start + p)) * .92, .15))
        for q in range(0, 64, 2):
            besen.dazu(swing(start + q), wisch, .10)
            if q % 8 in (2, 6):
                besen.dazu(swing(start + q), tupf, .16)
            if teil == 2:
                besen.dazu(swing(start + q), ride, .07)
    mitte = (s.d + besen.d).mean(axis=0)
    x = np.stack([mitte * .92 + (s.d + besen.d)[0] * .08, mitte * .92 + band(besen.d, 3000)[1] * .1])
    return band(x, 120, 5000, 3)


def applaus():
    """Eine Sekunde Klatschen, siebenmal aneinandergehängt"""
    n = SR
    x = np.zeros((2, n))
    k = klatschen()
    for _ in range(260):
        a, g = int(rng.uniform(0, n)), rng.uniform(.1, .5)
        i = (a + np.arange(len(k))) % n
        r = rng.uniform(.2, .8)
        x[0, i] += k * g * r
        x[1, i] += k * g * (1 - r)
    return np.tile(x, 7) * .5


def blech(h, d, cent=0):
    n = int(round(d * SR))
    f = hz(h, cent) * (1 + .004 * np.sin(2 * np.pi * 5 * np.arange(n) / SR))
    return (schwingung(f * 1.002, n, 'saege') + schwingung(f * .998, n, 'saege', .3)) * huelle(n, .04, .06)


def lead(h, d, cent=0):
    n = int(round(d * SR))
    x = np.zeros((2, n))
    for i, c in enumerate(np.linspace(-12, 12, 7)):
        w = schwingung(hz(h, c + cent), n, 'saege', rng.uniform())
        x[0] += w * (1 - i / 9)
        x[1] += w * (1 - (6 - i) / 9)
    return x * huelle(n, .006, .05) / 4


def ingo(bpm=140, von=1, bis=48, cent=0, schleife=True):
    """Takte `von` bis `bis`. Der Trip nimmt sich Ausschnitte in anderem Tempo und verstimmt."""
    a8 = 60 / bpm / 2
    start = (von - 1) * 8
    s = Spur((bis - von + 1) * 8 * a8, schleife)
    trommeln = Spur((bis - von + 1) * 8 * a8, schleife)
    bd, hh, kl = bassdrum(), hihat(), klatschen()

    def melodie(runde):
        for p, d, h in noten(INGO_MOTIV + INGO_ANTWORT):
            yield runde * 64 + p, d, h
    for runde in range(6):
        a, e = runde * 64, runde * 64 + 64
        if e <= start or a >= bis * 8:
            continue
        for p, d, g, toene, _ in akkorde(INGO_AKKORDE):
            q = a + p
            if not start <= q < bis * 8:
                continue
            t = (q - start) * a8
            letzter = q // 8 == 47
            dauer = d * a8 * (.5 if letzter else 1)
            for i, h in enumerate(lage(toene, 70 if runde == 3 else 58)):  # Chor
                s.dazu(t, stimme(hz(h, cent), dauer + .15, 'a', .12, .25), .13 if runde == 3 else .06, 1 - i * .2, .6 + i * .2)
            if runde in (0, 4, 5):  # Pauken
                for q2 in ([0] if runde == 0 else [0, 4]):
                    if not (letzter and q2):
                        trommeln.dazu(t + q2 * a8, pauke(36 + (g - 36) % 12), .45)
            if runde in (1, 2, 4, 5):
                for i in range(4 if letzter else 8):
                    if i % 2 == 0:
                        trommeln.dazu(t + i * a8, bd, .85)
                        if runde != 1 and i in (2, 6):
                            trommeln.dazu(t + i * a8, kl, .45)
                    else:
                        n = int(a8 * .9 * SR)
                        f = hz(36 + (g - 36) % 12, cent)
                        s.dazu(t + i * a8, band(schwingung(f, n, 'saege'), None, 900, 2) * huelle(n, .004, .03), .3)
                        trommeln.dazu(t + i * a8, hh, .15)
            if runde == 5:
                trommeln.dazu(t, becken(1.6), .3)
            if letzter:  # Tusch auf Schlag 3
                for h in [g + 36] + lage(toene, 53) + lage(toene, 65):
                    s.dazu(t + 4 * a8, blech(h, 3 * a8, cent), .12)
                trommeln.dazu(t + 4 * a8, becken(2), .5)
                trommeln.dazu(t + 4 * a8, pauke(41), .6)
        for q, d, h in melodie(runde):
            if not start <= q < bis * 8 or runde in (1, 3) or q >= 47 * 8 + 4:
                continue
            t, dauer = (q - start) * a8, d * a8 * .95
            if runde in (0, 4, 5):
                s.dazu(t, blech(h if runde == 0 else h - 12, dauer, cent), .10)
            if runde in (2, 4, 5):
                s.dazu(t, lead(h, dauer, cent), .28)
        if runde == 0 and start <= 6 * 8 < bis * 8:
            trommeln.dazu((48 - start) * a8, wirbel(16 * a8, .1, .8), .35)
        if runde == 3 and start <= a:
            n = int(64 * a8 * SR)
            trommeln.dazu((a - start) * a8, band(rng.uniform(-1, 1, (2, n)), 1500, 9000) * np.linspace(0, 1, n) ** 2 * huelle(n, .01, .02), .16)
    x = hall(band(s.d, 40, 9000, 2), 3, .35)
    x = x + hall(trommeln.d, 1.2, .12)
    if von == 1 and bis == 48:
        k = Spur(48 * 8 * a8)
        k.dazu(46 * 8 * a8, applaus(), .5)
        x += k.d
    return x


def trip():
    def halb(x, bpm):
        return int(round(120 / bpm * SR))
    # 1-8: rückwärts und tiefer
    a = ingo(90, 1, 8, -50, False)[:, ::-1]
    # 9-16: halbe Takte gemischt, jeder vierte wiederholt den davor
    x = ingo(150, 17, 24, 0, False)
    m = halb(x, 150)
    folge = list(rng.permutation(16))
    for i in range(3, 16, 4):
        folge[i] = folge[i - 1]
    kante = huelle(m, .003, .003)
    b = np.concatenate([x[:, f * m:(f + 1) * m] * kante for f in folge], axis=1)
    # 17-24: rückwärts, höher, leiert
    x = ingo(110, 25, 32, 30, False)[:, ::-1]
    n = x.shape[1]
    t = np.arange(n) / SR
    ort = np.arange(n) + .03 * SR / (2 * np.pi * .4) * (1 - np.cos(2 * np.pi * .4 * t))
    c = np.stack([np.interp(ort, np.arange(n), k) for k in x])
    # 25-32: links tiefer als rechts, der letzte Takt bleibt hängen
    stand = rng.bit_generator.state
    links = ingo(130, 33, 40, -40, False)[0]
    rng.bit_generator.state = stand
    d = np.stack([links, ingo(130, 33, 40, 0, False)[1]])
    achtel = d.shape[1] // 64
    d[:, 56 * achtel:64 * achtel] = np.tile(d[:, 56 * achtel:57 * achtel] * huelle(achtel, .002, .004), 8)
    teile = [y * (.15 / np.sqrt((y ** 2).mean())) * huelle(y.shape[1], .004, .004) for y in (a, b, c, d)]
    return np.concatenate(teile, axis=1)


def flaeche(h, d, an, ab, breit=.004):
    n = int(round(d * SR))
    x = np.zeros((2, n))
    for i, v in enumerate((-1, 0, 1)):
        w = schwingung(hz(h) * (1 + v * breit), n, 'saege', rng.uniform())
        x[0] += w * (1 - i * .4)
        x[1] += w * (.2 + i * .4)
    return x * huelle(n, an, ab)


def suche():
    a8 = 60 / 72 / 2
    s = Spur(4 * 8 * a8)
    for p, d, _, toene, bass in akkorde(SUCHE_AKKORDE):
        for h in [51 + (bass - 3) % 12] + [x for x in lage(toene, 55)]:
            s.dazu(p * a8, flaeche(h, d * a8 + 2, 2, 2), .1)
    return hall(band(s.d, 60, 900, 3), 2.5, .3)


def refrain():
    a8 = 60 / 72 / 2
    dauer = 4 * 8 * a8
    s, r, k = (Spur(dauer, False) for _ in range(3))
    for p, d, _, toene, bass in akkorde(REFRAIN_AKKORDE):
        for h in [39 + (bass - 3) % 12] + lage(toene, 55) + lage(toene, 67):
            s.dazu(p * a8, flaeche(h, d * a8 + .3, .12, .3), .055)
        for i in range(0, d, 2):  # glockiges E-Piano
            for h in lage(toene, 63):
                n = int(1.4 * SR)
                t = np.arange(n) / SR
                x = np.sin(2 * np.pi * hz(h) * t + 1.6 * np.exp(-t * 5) * np.sin(2 * np.pi * hz(h) * 14 * t)) * np.exp(-t * 2.2) * huelle(n, .002, .2)
                s.dazu((p + i) * a8, x, .07 if i else .1, 1, .8)
    for p, d, h in noten(REFRAIN):
        n = int((d * a8 + .08) * SR)
        t = np.arange(n) / SR
        f = hz(h) * 2 ** (np.clip((t - .15) / .3, 0, 1) * 35 / 1200 * np.sin(2 * np.pi * 5.8 * t))
        x = (schwingung(f, n, 'rechteck') * .5 + schwingung(f * 1.004, n, 'saege') * .6) * huelle(n, .015, .08)
        s.dazu(p * a8, band(x, 200, 5200, 2), .26, .9, 1)
    for i in range(16):  # Bassdrum auf 1 und 3, Snare mit abgeschnittenem Hall auf 2 und 4
        if i % 2 == 0:
            r.dazu(i * 2 * a8, bassdrum(.35), .9)
        else:
            n = int(.32 * SR)
            r.dazu(i * 2 * a8, snare(.2), .55)
            k.dazu(i * 2 * a8 + .01, band(rng.normal(size=(2, n)), 300, 6000) * np.linspace(1, .7, n) * huelle(n, .002, .012), .13)
    for i, h in enumerate((50, 45, 41, 38)):  # tiefe Trommeln beim Einsatz
        t = zeit(.7)
        x = np.sin(2 * np.pi * hz(h) * (t + .012 * (1 - np.exp(-t * 30)))) * np.exp(-t * 6) * huelle(len(t), .002, .1)
        r.dazu(i * a8 / 2, x, .8, 1 - i * .2, .4 + i * .2)
    r.dazu(0, becken(2.5), .35)
    return hall(band(s.d, 40, 9000, 2), 2.2, .28) + r.d + k.d


def cancan_teile(s, r, t0, teil, takte_von=0, takte_bis=16, voll=False):
    """Ein Teil des Can-Can ab t0, 2/4-Takt mit 120 Schlägen"""
    a8 = .25
    mitte = teil == 'mitte'
    text, akk = (CANCAN_MITTE, CANCAN_MITTE_AKKORDE) if mitte else (CANCAN_THEMA, CANCAN_THEMA_AKKORDE)
    a, b = takte_von * 4, takte_bis * 4
    bd, hh, kl = bassdrum(), hihat(.04), klatschen()
    for p, d, h in noten(text, 4):
        if a <= p < b:
            n = int(d * a8 * .9 * SR)
            for ok, g in ([(-12, .22)] if mitte else [(12, .13), (0, .2)] if voll else [(0, .22), (12, .05)]):
                x = band(schwingung(hz(h + ok), n, 'rechteck') * huelle(n, .003, .03), 150, 8500, 2)
                s.dazu(t0 + (p - a) * a8, x, g, 1 if ok <= 0 else .7, .8 if ok <= 0 else 1)
    for p, d, g, toene, _ in akkorde(akk, 4):
        if not a <= p < b:
            continue
        t = t0 + (p - a) * a8
        if mitte or voll:
            for h in lage(toene, 55):
                s.dazu(t, flaeche(h, d * a8 + .1, .05, .1, .006), .075 if mitte else .04)
        for i in range(d):
            n = int(a8 * .8 * SR)
            h = 31 + (g - 31) % 12 + (12 if i % 2 else 0)
            s.dazu(t + i * a8, band(schwingung(hz(h), n, 'rechteck'), None, 700, 2) * huelle(n, .004, .04), .32)
            if i % 2 == 0:
                for h in lage(toene, 60):
                    n2 = int(.09 * SR)
                    s.dazu(t + (i + 1) * a8, band(schwingung(hz(h), n2, 'saege'), 300, 5000, 2) * huelle(n2, .003, .03), .05)
    for i in range(b - a):
        if i % 2 == 0:
            r.dazu(t0 + i * a8, bd, .85)
        else:
            r.dazu(t0 + i * a8, hh, .25)
        if i % 4 == 2:
            r.dazu(t0 + i * a8, kl, .5)
    if voll:  # die Menge grölt mit und ruft HEY
        for p, d, h in noten(text, 4):
            if a <= p < b and p % 2 == 0:
                for _ in range(7):
                    f = hz(h - 12 * rng.integers(1, 3) if h > 71 else h - 12) * 2 ** (rng.uniform(-60, 60) / 1200)
                    links = rng.uniform(.3, 1)
                    s.dazu(t0 + (p - a) * a8 + rng.uniform(0, .05), stimme(f, max(d, 1.6) * a8, 'ö', .03, .06, .015), .022, links, 1.3 - links)
        for i in range(a + 14, b, 16):
            for _ in range(10):
                links = rng.uniform(.3, 1)
                s.dazu(t0 + (i - a) * a8 + rng.uniform(0, .04), stimme(rng.uniform(150, 330), .35, 'e', .02, .12, .03), .035, links, 1.3 - links)


def cancan():
    s, r = Spur(60, False), Spur(60, False)
    # 0-4 s: Knistern und Trommelwirbel, erst schmal wie aus einem alten Plattenspieler, dann breit
    n = 4 * SR
    knistern = np.zeros(n)
    for _ in range(150):
        knistern[int(rng.uniform(0, n - 10))] = rng.uniform(-1, 1)
    vorn = np.stack([band(knistern, 800, 6000) * 3 + rauschen(4, 300, 3000) * .02] * 2) + wirbel(4, .05, 1.) * .5
    schmal = band(vorn, 500, 2500, 3)
    auf = np.linspace(0, 1, n) ** 2
    r.dazu(0, schmal * (1 - auf) + vorn * auf, 1)
    cancan_teile(s, r, 4, 'thema')
    cancan_teile(s, r, 20, 'mitte')
    cancan_teile(s, r, 36, 'thema', voll=True)
    cancan_teile(s, r, 52, 'thema', 12, 16, True)
    cancan_teile(s, r, 56, 'thema', 12, 16, True)
    for t in (4, 20, 36, 52, 59):
        r.dazu(t, becken(2.2 if t < 59 else 1), .4)
    return (hall(s.d, 1.2, .15) + r.d) * huelle(60 * SR, .001, .25)


def cancan_schleife():
    s, r = Spur(48), Spur(48)
    cancan_teile(s, r, 0, 'thema')
    cancan_teile(s, r, 16, 'mitte')
    cancan_teile(s, r, 32, 'thema', voll=True)
    for t in (0, 16, 32):
        r.dazu(t, becken(2.2), .4)
    return hall(s.d, 1.2, .15) + r.d


def rueckwaerts(x, bpm, von):
    """Zwei Takte ab Takt `von`, umgedreht"""
    t = 240 / bpm * SR
    y = x[:, int((von - 1) * t):int((von + 1) * t)][:, ::-1]
    return y * huelle(y.shape[1], .004, .004)


# Name -> (Funktion, Lautheit in LUFS)
STUECKE = {
    'techno': (lambda: techno(132), -16), 'techno_kampf': (lambda: techno(144), -16), 'techno_schlaegerei': (lambda: techno(150, True), -16),
    'jazz': (jazz, -16), 'ingo': (ingo, -16), 'trip': (trip, -16), 'suche': (suche, -26), 'refrain': (refrain, -14),
    'cancan': (cancan, -14), 'cancan_schleife': (cancan_schleife, -14),
    'techno_rueckwaerts': (lambda: rueckwaerts(techno(132), 132, 49), -16), 'jazz_rueckwaerts': (lambda: rueckwaerts(jazz(), 92, 1), -16),
    'ingo_rueckwaerts': (lambda: rueckwaerts(ingo(), 140, 33), -16),
}
DECKEL = 10 ** (-1.2 / 20)  # etwas unter -1 dB, OGG schwingt leicht über


def lautheit(pfad):
    t = subprocess.run(['ffmpeg', '-hide_banner', '-nostats', '-i', pfad, '-af', 'ebur128', '-f', 'null', '-'], capture_output=True, text=True).stderr
    return float(re.findall(r'I:\s+(-?[\d.]+) LUFS', t)[-1])


def wav(pfad, x):
    with wave.open(pfad, 'wb') as w:
        w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((np.clip(x, -1, 1).T * 32767).astype('<i2').tobytes())


def begrenzen(x):
    """Unter 70 % unverändert, darüber weich bis zum Deckel"""
    k = .7 * DECKEL
    u = np.abs(x)
    return np.where(u < k, x, np.sign(x) * (k + (DECKEL - k) * np.tanh((u - k) / (DECKEL - k))))


def schreiben(ordner, name, x, ziel):
    """Auf die Lautheit bringen und als OGG ablegen"""
    x = x / np.abs(x).max() * .5
    with tempfile.TemporaryDirectory() as tmp:
        p = tmp + '/x.wav'
        gain = 1.
        for _ in range(4):
            wav(p, begrenzen(x * gain))
            gain *= 10 ** ((ziel - lautheit(p)) / 20)
        wav(p, begrenzen(x * gain))
        subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', p, '-map_metadata', '-1', '-fflags', '+bitexact', '-flags:a', '+bitexact',
                        '-c:a', 'libvorbis', '-q:a', '5', f'{ordner}/{name}.ogg'], check=True)
        print(f'{name:20} {x.shape[1] / SR:6.1f} s  {lautheit(p):6.1f} LUFS')


def eintragen(dateien, skript):
    """Selbst gemachte Dateien in quellen/erzeugt.txt vermerken"""
    pfad = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'erzeugt.txt')
    zeilen = set(open(pfad, encoding='utf-8').read().split('\n')) if os.path.exists(pfad) else set()
    zeilen = {z for z in zeilen if z and z.split(' ')[0] not in dateien} | {f'{d} {skript}' for d in dateien}
    open(pfad, 'w', encoding='utf-8').write('\n'.join(sorted(zeilen)) + '\n')


if __name__ == '__main__':
    probleme = pruefen()
    print('\n'.join(probleme) or 'Noten in Ordnung')
    if probleme or sys.argv[1:] == ['--pruefen']:
        sys.exit(1 if probleme else 0)
    os.makedirs(sys.argv[1], exist_ok=True)
    auswahl = sys.argv[2:] or list(STUECKE)
    for name in auswahl:
        rng = np.random.default_rng(4)  # jedes Stück klingt bei jedem Lauf gleich
        machen, ziel = STUECKE[name]
        schreiben(sys.argv[1], name, machen(), ziel)
    eintragen([f'musik/{n}.ogg' for n in auswahl], 'musik.py')
