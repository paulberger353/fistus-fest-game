"""Erzeugt das Gebrabbel aus Sprachsynthese (Pflichtenheft, Kapitel 20, „Stimmen").
Die Sätze der Figuren aus texte/deutsch.txt werden zu Kauderwelsch verdreht, so bleiben Satzmelodie und Länge echt.
Braucht NumPy, ffmpeg mit rubberband und das Programm samt Stimmen aus docs/ASSETS.md.
Aufruf: python3 quellen/sprache.py STIMMENORDNER ton/stimme [wer ...]"""
import importlib, os, re, subprocess, sys, wave, zlib
import numpy as np
import musik as m
from musik import SR, band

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
        # Name des Programms aus docs/ASSETS.md
        self.programm = importlib.import_module(os.environ['SPRACHPROGRAMM'])
        self.stimmen = {n: self.programm.__dict__[os.environ['SPRACHKLASSE']].load(os.path.join(ordner, n + '.onnx')) for n in (MANN, FRAU)}

    def sprich(self, wer, text, gefuehl, hoehe=1., tempo=1., lebhaft=.7, mindest=0.):
        quelle, _, ziel, kopf, eigen, filter_, _ = STIMMEN[wer]
        nr = GEFUEHL[gefuehl] if quelle == MANN else None
        for _ in range(4):  # kurze Ausrufe misslingen manchmal
            x = np.concatenate([a.audio_float_array for a in self.stimmen[quelle].synthesize(text, self.programm.SynthesisConfig(speaker_id=nr, noise_scale=lebhaft, noise_w_scale=.8))]).astype(float)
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


def mische(d, *teile):
    """(Zeit, Klang, Lautstärke) übereinanderlegen"""
    x = np.zeros(int(round(d * SR)))
    for t, y, g in teile:
        a = int(t * SR)
        n = min(len(y), len(x) - a)
        x[a:a + n] += y[:n] * g
    return x


def schreiben(pfad, x):
    """WAV, Mono, 16 Bit, Spitze −1 dB"""
    x = x - x.mean()
    x = x / (np.abs(x).max() or 1) * 10 ** (-1 / 20)
    with wave.open(pfad, 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x * 32767).round().astype('<i2').tobytes())


if __name__ == '__main__':
    stimmen, ordner = sys.argv[1:3]
    dateien, s = [], None
    for wer in sys.argv[3:] or list(STIMMEN):
        s = s or Sprecher(stimmen)
        alle = saetze(STIMMEN[wer][6]) or saetze(['gast'])
        for nr in range(2 if wer == 'paar' else len(LAENGEN)):
            m.rng = np.random.default_rng(zlib.crc32(f'{wer}brabbeln{nr}'.encode()))
            x, text = brabbeln(s, wer, nr + (3 if wer == 'paar' else 0), alle)
            datei = f'{ordner}/{wer}_brabbeln_{nr + 1}.wav'
            schreiben(datei, x)
            dateien.append(datei)
            print('%-28s %5.2f s %4.0f Hz  %s' % (os.path.basename(datei), len(x) / SR, grundton(x, SR), text), flush=True)
    if ordner.rstrip('/').endswith('ton/stimme'):
        m.eintragen(dateien, 'sprache.py')
    print(len(dateien), 'Stimmdateien')
