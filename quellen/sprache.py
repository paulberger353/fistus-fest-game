"""Erzeugt Gebrabbel und Ausrufe aus Sprachsynthese (Pflichtenheft, Kapitel 20, „Stimmen").
Die Sätze der Figuren aus texte/deutsch.txt werden zu Kauderwelsch verdreht, so bleiben Satzmelodie und Länge echt.
Braucht NumPy, ffmpeg mit rubberband und piper-tts samt den Stimmen aus docs/ASSETS.md.
Aufruf: python3 quellen/sprache.py STIMMENORDNER ton/stimme [wer ...]"""
import os, re, subprocess, sys, wave, zlib
import numpy as np
import musik as m
import ton
from musik import SR, band
from ton import mische

HIER = os.path.dirname(os.path.abspath(__file__))
MANN, FRAU = 'de_DE-thorsten_emotional-medium', 'de_DE-kerstin-medium'
GEFUEHL = dict(froh=0, wuetend=1, angeekelt=2, betrunken=3, ruhig=4, schlaefrig=5, ueberrascht=6)

# Name: Stimme, Gefühle fürs Gebrabbel, Grundton in Hz, Größe des Kopfes (kleiner = heller), Tempo, Filter, Abschnitte in deutsch.txt
STIMMEN = {
    'fistus': (MANN, ['betrunken', 'betrunken', 'wuetend'], 108, 1.06, .95, 'volume=9dB,asoftclip=type=tanh', ['beleidigung', 'provokation']),
    'winge': (MANN, ['betrunken', 'froh'], 98, 1.12, 1.0, '', ['winge']),
    'spitzer': (MANN, ['wuetend'], 128, 1.0, 1.02, 'volume=6dB,asoftclip=type=tanh', ['ralle']),
    'mann_tief': (MANN, ['ruhig', 'wuetend'], 95, 1.12, 1.0, '', ['gast', 'security']),
    'mann_hell': (MANN, ['froh', 'ueberrascht', 'ruhig'], 145, .92, 1.06, '', ['gast', 'hawaii']),
    'frau': (FRAU, [None], 205, 1.0, 1.04, '', ['gast']),
    'kante': (MANN, ['ruhig'], 74, 1.24, .8, '', ['kante', 'tuersteher']),
    'strich': (MANN, ['wuetend'], 175, .86, 1.2, 'highpass=f=250', ['strich', 'tuersteher']),
    'broesel': (MANN, ['froh', 'betrunken'], 80, 1.2, .9, '', ['broesel']),
    'ingo': (MANN, ['ruhig', 'froh'], 120, 1.0, .95, '', ['ingo']),
    'holger': (MANN, ['ueberrascht', 'wuetend'], 160, .95, 1.25, '', ['holger']),
    'runa': (FRAU, [None], 190, .97, .98, 'volume=6dB,asoftclip=type=tanh', ['runa']),
    'vivi': (FRAU, [None], 245, .9, 1.2, '', ['vivi']),
    'malte': (MANN, ['ruhig', 'schlaefrig'], 135, .97, .9, '', ['malte']),
    'paar': (MANN, ['schlaefrig'], 115, 1.05, .95, 'lowpass=f=700,lowpass=f=700', ['paar', 'gast']),
    'riesenkopf': (MANN, ['ruhig'], 60, 1.3, .8, 'volume=8dB,asoftclip=type=tanh,apad=pad_dur=1.4,aecho=.8:.7:90|170|310|520:.5|.4|.3|.2', ['ingo']),
    'kabine': (MANN, ['wuetend', 'angeekelt'], 112, 1.05, 1.0, 'apad=pad_dur=0.2,lowpass=f=900,lowpass=f=900,aecho=.8:.6:35|60:.4|.25', ['dixi', 'gast']),
}

# Ausruf: Gefühl, gesprochene Laute, Tonhöhe und Tempo gegenüber der Stimme, Mindestlänge in Sekunden
AUSRUFE = {
    'schmerz': ('wuetend', ['Au!', 'Aua!', 'Uff!', 'Ah!'], 1.25, 1.1, .3),
    'krampf': ('angeekelt', ['Uuäh.', 'Ooah.'], 1.0, .9, .8),
    'schrei': ('ueberrascht', ['Aaaah!', 'Uaaah!'], 1.5, .9, .85),
    'ausholen': ('wuetend', ['Hah!', 'Joh!'], 1.1, 1.1, .3),
    'schlag': ('wuetend', ['Ha!', 'Hu!', 'Da!', 'Hoh!', 'Ja!', 'Wah!'], 1.15, 1.2, .2),
    'meckern': ('wuetend', ['Ey ey ey!', 'Nä nä nä!'], 1.1, 1.1, .6),
    'stoehnen': ('schlaefrig', ['Uuuh.', 'Oooh.'], .92, .7, 1.),
    'heulen': ('betrunken', ['Uhu, huu, huuu!', 'Bäh, hää, häää!'], 1.45, .9, 1.7),
    'ekel': ('angeekelt', ['Iiiih!'], 1.3, .95, .7),
    'jubeln': ('froh', ['Juhuuu!', 'Jaaa, juhuuu!'], 1.45, .95, 1.),
    'lachen': ('froh', ['Ha ha ha ha ha ha ha!', 'Hä hä hä hä hä hä!'], 1.15, 1., 1.),
    'jammern': ('betrunken', ['Oh, ooh, uuuh.', 'Uuh, mmh, uuh.', 'Hach, ooh.'], 1.15, .85, 1.4),
    'seufzen': ('schlaefrig', ['Haaach.', 'Aaah.'], .95, .75, .9),
    'bruellen': ('wuetend', ['Uaaaaah!', 'Raaaaah!', 'Aaaargh!'], 1.35, .85, 1.3),
    'erschrecken': ('ueberrascht', ['Huch!'], 1.4, 1.1, .3),
}
# Wie viele Fassungen von welchem Ausruf, passend zu stimme.py
WER = {
    'fistus': 'schlag 6 schmerz 4 krampf 2 lachen 2 bruellen 3 jammern 3 seufzen 2',
    'mann_tief': 'schmerz 3 lachen 2 schrei 2 meckern 2 ausholen 2 stoehnen 2 heulen 2 ekel 1 jubeln 1',
    'mann_hell': 'schmerz 3 lachen 2 schrei 2 meckern 2 ausholen 2 stoehnen 2 heulen 2 ekel 1 jubeln 1',
    'frau': 'schmerz 3 lachen 2 schrei 2 meckern 2 ausholen 2 stoehnen 2 heulen 2 ekel 1 jubeln 1',
    'spitzer': 'schmerz 3 lachen 1 schrei 2 meckern 2 ausholen 2 stoehnen 2',
    'kante': 'schmerz 2 lachen 1 stoehnen 2',
    'strich': 'schmerz 2 ausholen 2 lachen 1 schrei 2 stoehnen 2',
    'broesel': 'schmerz 2 ausholen 2 lachen 2 heulen 2 stoehnen 2',
    'ingo': 'schmerz 2 ausholen 2 lachen 2 stoehnen 2',
    'holger': 'schmerz 2 lachen 1 schrei 1 stoehnen 1',
    'runa': 'schmerz 2 ausholen 2 lachen 1 stoehnen 1',
    'vivi': 'schmerz 2 lachen 1',
    'malte': 'schmerz 2 ausholen 2 erschrecken 1 lachen 1 schrei 1 stoehnen 1',
    'riesenkopf': 'lachen 2',
    'kabine': 'schrei 2',
}
# Gebrabbel je Stimme: erst kurz, dann mittel, dann lang (Wörter von, bis)
LAENGEN = [(1, 2), (1, 2), (3, 4), (3, 5), (4, 6), (6, 8), (7, 9), (8, 11)]
SELBST = {'a': 'oäa', 'e': 'öäe', 'i': 'üei', 'o': 'uao', 'u': 'oüu', 'ä': 'eö', 'ö': 'üo', 'ü': 'iö'}
DOPPEL = {'ei': ['au', 'oi'], 'ie': ['üh', 'ee'], 'au': ['ei', 'uh'], 'eu': ['au', 'ie'], 'sch': ['sch'], 'ch': ['ch'], 'ck': ['ck']}
MIT = {'b': 'bdw', 'd': 'dbg', 'g': 'gkd', 'k': 'kgp', 'p': 'pkt', 't': 'tpk', 'm': 'mn', 'n': 'nm', 'l': 'lr', 'r': 'rl', 'f': 'fw', 'w': 'wfb'}


def saetze(abschnitte):
    """Alle Sätze der Abschnitte aus deutsch.txt, auch der Unterabschnitte"""
    aus, an = [], False
    for z in open(os.path.join(HIER, '../texte/deutsch.txt'), encoding='utf-8'):
        z = z.strip()
        if z.startswith('['):
            an = z.strip('[]').split('.')[0] in abschnitte
        elif an and z and z[0] != ';':
            z = re.sub(r'^[A-Za-z0-9_.]+=', '', z)
            z = re.sub(r'\*[^*]*\*|\{[^}]*\}|„|“|"|\.\.\.|…|\|', ' ', z)
            aus.append(re.sub(r'\s+', ' ', z).strip())
    return [s for s in aus if s and not re.search(r'(?i)dö|(ha|hi|ho|hä)-?\1|[^\w\s.,!?\'-]|\d', s)]


def kauder(satz, bleibt=()):
    """Verdreht Selbstlaute und einen Teil der Mitlaute. Betonung, Silbenzahl und Satzzeichen bleiben."""
    def wort(w):
        if w.strip('.,!?').lower() in bleibt:
            return w
        aus, i, k = '', 0, w.lower()
        while i < len(k):
            lang = next((d for d in ('sch', 'ei', 'ie', 'au', 'eu', 'ch', 'ck') if k.startswith(d, i)), None)
            if lang:
                aus += m.rng.choice(DOPPEL[lang]); i += len(lang); continue
            c = k[i]
            if c in SELBST:
                c = m.rng.choice(list(SELBST[c][:2]))
            elif c in MIT and m.rng.random() < .6 and k[i + 1:i + 2] in SELBST and k[i - 1:i] in ('', *SELBST):
                c = m.rng.choice(list(MIT[c]))
            aus += c; i += 1
        return aus
    return ' '.join(wort(w) for w in satz.split())


def grundton(x, rate):
    """Mittlerer Grundton der stimmhaften Stellen, per Autokorrelation"""
    n, werte = int(.04 * rate), []
    for a in range(0, len(x) - 2 * n, n // 2):
        y = x[a:a + 2 * n] - x[a:a + 2 * n].mean()
        if np.sqrt((y ** 2).mean()) < .15 * np.sqrt((x ** 2).mean()):
            continue
        r = np.fft.irfft(np.abs(np.fft.rfft(y, 4 * n)) ** 2)[:2 * n]
        von, bis = int(rate / 420), int(rate / 55)
        i = von + int(np.argmax(r[von:bis]))
        if r[i] > .45 * r[0]:
            werte.append(rate / i)
    return float(np.median(werte)) if werte else 0.


def ffmpeg(x, filter_, rate=SR):
    """Schickt Mono-Ton durch eine Filterkette, zurück kommen 44.100 Hz"""
    p = subprocess.run(['ffmpeg', '-loglevel', 'error', '-f', 'f32le', '-ar', str(rate), '-ac', '1', '-i', '-', '-af', filter_ + ',aresample=%d' % SR,
                        '-f', 'f32le', '-ac', '1', '-'], input=x.astype('<f4').tobytes(), capture_output=True, check=True)
    return np.frombuffer(p.stdout, '<f4').astype(float)


def schneide(x, rand=.012):
    """Stille vorn und hinten weg, damit der Laut sofort kommt, weiche Ränder gegen Knacken"""
    laut = np.flatnonzero(np.convolve(np.abs(x), np.ones(200) / 200, 'same') > .03 * np.abs(x).max())
    x = x[max(0, laut[0] - 300):laut[-1] + 1500].copy()
    k = int(rand * SR)
    x[:k // 4] *= np.linspace(0, 1, k // 4)
    x[-k:] *= np.linspace(1, 0, k)
    return x


class Sprecher:
    def __init__(self, ordner):
        from piper import PiperVoice
        self.stimmen = {n: PiperVoice.load(os.path.join(ordner, n + '.onnx')) for n in (MANN, FRAU)}

    def sprich(self, wer, text, gefuehl, hoehe=1., tempo=1., lebhaft=.7, mindest=0.):
        from piper import SynthesisConfig
        quelle, _, ziel, kopf, eigen, filter_, _ = STIMMEN[wer]
        nr = GEFUEHL[gefuehl] if quelle == MANN else None
        for _ in range(4):  # kurze Ausrufe misslingen manchmal
            x = np.concatenate([a.audio_float_array for a in self.stimmen[quelle].synthesize(text, SynthesisConfig(speaker_id=nr, noise_scale=lebhaft, noise_w_scale=.8))]).astype(float)
            if len(x) > 2000 and np.abs(x).max() > .05 and grundton(x, 22050):
                break
        x = x / np.abs(x).max()
        laut = np.flatnonzero(np.abs(x) > .05)
        x = np.pad(x[laut[0]:laut[-1]], (400, 1500))
        # Zu kurze Ausrufe werden gedehnt, höchstens auf das 2,2-Fache
        tempo = max(tempo * eigen / 2.2, min(tempo * eigen, len(x) / 22050 / mindest)) if mindest else tempo * eigen
        f0 = grundton(x, 22050) or 120.
        # Größe des Kopfes über die Abspielrate, danach die Tonhöhe allein. Mehr als eine Septime verschiebt sie nie, sonst klingt es blechern.
        hoch = min(1.5, max(.55, ziel * hoehe / (f0 / kopf)))
        kette = f'asetrate={22050 / kopf:.0f},aresample={SR},rubberband=pitch={hoch:.4f}:tempo={tempo * kopf:.4f}:formant=preserved:pitchq=quality'
        kette += ',highpass=f=60,acompressor=threshold=-22dB:ratio=3:attack=4:release=90:makeup=2' + (',' + filter_ if filter_ else '')
        return schneide(ffmpeg(x * .7, kette, 22050))


def brabbeln(s, wer, nr, alle):
    gefuehl = STIMMEN[wer][1][nr % len(STIMMEN[wer][1])]
    von, bis = LAENGEN[nr % len(LAENGEN)]
    passend = [z for z in alle if von <= len(z.split()) <= bis] or [' '.join(z.split()[:bis]) + '.' for z in alle if len(z.split()) >= von]
    satz = passend[int(m.rng.integers(len(passend)))]
    text = kauder(satz, ('alleweil',) if wer == 'winge' else ())
    if wer == 'winge' and 'alleweil' not in text.lower():
        text = 'Alleweil! ' + text
    if wer == 'winge':  # sein „Alleweil!" bleibt verständlich und steht für sich
        teile = [t.strip() for t in re.split(r'(?i)(alleweil!)', text) if re.search(r'\w', t)]
        x = np.concatenate([np.pad(s.sprich(wer, 'Alleweil!', 'betrunken', 1.08, .9, .5) if t.lower() == 'alleweil!' else s.sprich(wer, t, gefuehl), (0, int(.1 * SR))) for t in teile])
        return x, text
    x = s.sprich(wer, text, gefuehl)
    if wer == 'paar':  # zwei mit geschlossenem Mund zugleich
        y = s.sprich(wer, kauder(satz), 'betrunken', 1.4)
        x = mische(max(len(x), len(y)) / SR + .01, (0, x, 1), (.05, y[:len(x) - int(.05 * SR)], .8))
    return x, text


def ausruf(s, wer, was, nr):
    gefuehl, laute, hoehe, tempo, mindest = AUSRUFE[was]
    text = laute[nr % len(laute)]
    if was == 'lachen' and wer in ('kante', 'broesel', 'mann_tief', 'riesenkopf'):
        text = 'Ho ho ho ho ho ho!'
    return s.sprich(wer, text, gefuehl, hoehe, tempo, .85, mindest), text


def lies(pfad):
    with wave.open(pfad) as w:
        return np.frombuffer(w.readframes(w.getnframes()), '<i2').astype(float) / 32768


def menge(ordner, was, nr):
    """Die Menge aus vielen einzelnen Leuten, jeder etwas höher oder tiefer und woanders im Raum"""
    leute = ('mann_tief', 'mann_hell', 'frau')

    def einer(was_, faktor=1.):
        d = [f for f in sorted(os.listdir(ordner)) if re.match(r'(%s)_%s_\d+\.wav$' % ('|'.join(leute), was_), f)]
        x = lies(os.path.join(ordner, d[int(m.rng.integers(len(d)))]))
        f = faktor * 2 ** m.rng.uniform(-.17, .17)
        x = np.interp(np.arange(0, len(x) - 1, f), np.arange(len(x)), x)
        return band(np.pad(x, (0, 500)), None, m.rng.uniform(1800, 6000), 1)

    def viele(d, was_, zahl, bis, faktor=1., kreis=False):
        teile = [(m.rng.uniform(0, bis), einer(was_[i % len(was_)], faktor), m.rng.uniform(.25, 1)) for i in range(zahl)]
        return mische(d, *teile, kreis=kreis)
    if was == 'gemurmel':
        return band(viele(10, ['brabbeln'], 70, 10, kreis=True), 120, 2600, 2)
    if was == 'pruegelei':
        return viele(10, ['schmerz', 'schrei', 'meckern', 'ausholen', 'stoehnen'], 60, 10, kreis=True) + mische(10, *[(m.rng.uniform(0, 10), ton.schlag(), m.rng.uniform(.4, 1)) for _ in range(30)], kreis=True)
    d, was_, zahl, bis, faktor = {
        'jubel': (3, ['jubeln', 'jubeln', 'schrei'], 26, 1.7, 1.), 'raunen': (2 + nr * .5, ['brabbeln', 'ekel', 'meckern'], 8 + nr * 6, .8 + nr * .4, 1 + .06 * nr),
        'lachen': (4, ['lachen'], 24, 2.6, 1.), 'stoehnen': (2, ['stoehnen'], 12, .5, 1.)}[was]
    x = viele(d, was_, zahl, bis, faktor)
    return x * np.interp(np.linspace(0, 1, len(x)), [0, .02, .85, 1], [0, 1, 1, 0])


MENGE = 'jubel 2 raunen 3 lachen 1 stoehnen 1 pruegelei 1 gemurmel 1'


def paare(liste):
    liste = liste.split()
    return [(a, int(b)) for a, b in zip(liste[::2], liste[1::2])]


if __name__ == '__main__':
    stimmen, ordner = sys.argv[1:3]
    wer_alle, dateien, s = sys.argv[3:] or list(STIMMEN) + ['menge'], [], None
    for wer in wer_alle:
        if wer == 'menge':
            continue
        s = s or Sprecher(stimmen)
        alle = saetze(STIMMEN[wer][6]) or saetze(['gast'])
        for was, zahl in [('brabbeln', 2 if wer == 'paar' else len(LAENGEN))] + paare(WER.get(wer, '')):
            for nr in range(zahl):
                m.rng = np.random.default_rng(zlib.crc32(f'{wer}{was}{nr}'.encode()))
                x, text = brabbeln(s, wer, nr + (3 if wer == 'paar' else 0), alle) if was == 'brabbeln' else ausruf(s, wer, was, nr)
                datei = f'{ordner}/{wer}_{was}_{nr + 1}.wav'
                ton.schreiben(datei, x)
                dateien.append(datei)
                print('%-28s %5.2f s %4.0f Hz  %s' % (os.path.basename(datei), len(x) / SR, grundton(x, SR), text), flush=True)
    if 'menge' in wer_alle:
        for was, zahl in paare(MENGE):
            for nr in range(zahl):
                m.rng = np.random.default_rng(zlib.crc32(f'menge{was}{nr}'.encode()))
                datei = f'{ordner}/menge_{was}_{nr + 1}.wav'
                ton.schreiben(datei, menge(ordner, was, nr))
                dateien.append(datei)
    if ordner.rstrip('/').endswith('ton/stimme'):
        m.eintragen(dateien, 'sprache.py')
    print(len(dateien), 'Stimmdateien')
