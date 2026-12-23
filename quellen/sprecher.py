"""Spricht die Sätze der Figuren ein (Pflichtenheft, Kapitel 20). Braucht PyTorch, qwen-tts, soundfile, NumPy und ffmpeg.
Modell: Qwen3-TTS 0.6B Base, Apache-2.0. Es spricht jeden Satz mit der Stimme einer Vorlage nach.
Aufruf: python3 quellen/sprecher.py MODELLORDNER VORLAGEN SAETZE.json ton/sprache [Stimme ...]
VORLAGEN enthält je Stimme <Stimme>.ogg und <Stimme>.txt, SAETZE.json schreibt quellen/saetze.gd.
Schon vorhandene Dateien bleiben. Alle Vorlagen sind frei erfundene Stimmen, keine gehört einer echten Person."""
import json, os, re, subprocess, sys, time, zlib
import numpy as np

# Was die Aussprache sonst verdirbt
AUSSPRACHE = [('AUSSER', 'außer'), ('WEISS', 'weiß'), ('NPC', 'En Pe Ce'), ('GG', 'Dschi Dschi'), ('CO2', 'Ce O zwei'), ('DJ', 'Di Dschäi'), ("'nen ", 'nen '), ("'ne ", 'ne '), ("'n ", 'n '), ("in' ", 'in '), ('Sheesh', 'Schiesch'), ('lost', 'lohst'), ('cringe', 'krindsch'), ('easy', 'iesi')]
# Diese Stimmen werden beim Schreien zu hoch, in Halbtönen nach unten
TIEFER = {'holger': 4, 'kai': 2}
SILBEN = re.compile(r'\*[^*]+\*')


def sprechtext(t):
    """Sternchen weg, GROSS geschriebene Wörter normal, Pausen aus Punkten"""
    t = SILBEN.sub(' ', t)
    for a, b in AUSSPRACHE:
        t = re.sub(r'(?<!\w)' + re.escape(a) + (r'(?!\w)' if a[-1] != ' ' else ''), b, t)
    worte = t.split()
    for i, w in enumerate(worte):
        kern = re.sub(r'\W', '', w)
        if len(kern) > 1 and kern == kern.upper() and not kern.isdigit():
            k = w.lower()
            worte[i] = k[:1].upper() + k[1:] if i == 0 or worte[i - 1][-1] in '.!?' else k
    t = ' '.join(worte)
    t = re.sub(r'\s*\.\.\.\s*', '... ', t).strip()
    t = re.sub(r'^\.+\s*', '', t)
    t = re.sub(r'([.!?])\.\.\. ', r'\1 ', t).replace('... ?', '...?')
    return t if t[-1:] in '.!?' else t + '.'


def schneide(x, sr):
    """Stille vorn und hinten weg, gleiche Lautheit, Spitze höchstens −1 dB, kurze Blenden"""
    n = int(sr * .02)
    pegel = np.sqrt(np.convolve(x ** 2, np.ones(n) / n, 'same'))
    laut = np.flatnonzero(pegel > pegel.max() * .03)
    x = x[max(0, laut[0] - n):min(len(x), laut[-1] + 5 * n)]
    pegel = np.sqrt(np.convolve(x ** 2, np.ones(n) / n, 'same'))
    x = x * .13 / np.sqrt((x[pegel > pegel.max() * .1] ** 2).mean())
    x = np.tanh(x * 1.1) / 1.1
    x[:n // 2] *= np.linspace(0, 1, n // 2)
    x[-n:] *= np.linspace(1, 0, n)
    return x * min(1, .89 / np.abs(x).max())


def passt(sekunden, t):
    return len(t) / 24 <= sekunden <= len(t) / 7.5 + 1.6


def einzeln(m, vorlauf):
    """Entschlüsselt jeden Satz für sich, von der Vorlage nur die letzten 2 s. Alle zusammen brauchen über 10 GB Speicher."""
    alt = type(m.model.speech_tokenizer).decode.__get__(m.model.speech_tokenizer)

    def neu(liste):
        aus = []
        for e in liste:
            weg = max(0, vorlauf - 25)
            w, sr = alt([{'audio_codes': e['audio_codes'][weg:]}])
            aus.append(np.concatenate([np.zeros(weg * len(w[0]) // (len(e['audio_codes']) - weg), np.float32), w[0]]))
        return aus, sr
    m.model.speech_tokenizer.decode = neu


def sprich(m, wer, stimme, saetze, runde=0):
    """Mehrere Sätze einer Stimme zugleich. Passt eine Länge nicht zum Text, kommt der Satz noch bis zu zweimal dran."""
    texte = [sprechtext(t) for _, t in saetze]
    torch.manual_seed(zlib.crc32(f'{wer}{texte}{runde}'.encode()))
    einzeln(m, len(stimme[0].ref_code))
    toene, sr = m.generate_voice_clone(text=texte, language=['German'] * len(texte), voice_clone_prompt=stimme * len(texte), max_new_tokens=int(max(map(len, texte)) * 1.5 + 20))
    nochmal = []
    for (datei, t), s, w in zip(saetze, texte, toene):
        x = schneide(w.astype(float), sr)
        if not passt(len(x) / sr, s) and runde < 2:
            nochmal.append((datei, t))
            continue
        sf.write(f'{datei}.wav', x, sr)
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', f'{datei}.wav', '-af', f'rubberband=pitch={2 ** (-TIEFER.get(wer, 0) / 12)}:formant=preserved:pitchq=quality' if wer in TIEFER else 'anull', '-f', 'ogg', '-c:a', 'libvorbis', '-q:a', '3', '-map_metadata', '-1', '-fflags', '+bitexact', '-flags', '+bitexact', f'{datei}.neu'], check=True)
        os.remove(f'{datei}.wav')
        os.replace(f'{datei}.neu', datei)
        print(wer, runde + 1, round(len(x) / sr, 1), 's Ton,', round(time.time() - start), 's |', s, flush=True)
    if nochmal:
        sprich(m, wer, stimme, nochmal, runde + 1)


if __name__ == '__main__':
    # Ein Kern je Arbeiter: Das Modell rechnet in vielen kleinen Schritten, mehr Kerne helfen einem allein nicht
    os.environ['OMP_NUM_THREADS'] = os.environ['MKL_NUM_THREADS'] = '1'
    import soundfile as sf, torch
    from qwen_tts import Qwen3TTSModel
    torch.set_num_threads(1)
    start = time.time()
    modell, vorlagen, liste, ziel = sys.argv[1:5]
    m = Qwen3TTSModel.from_pretrained(modell, device_map='cpu', dtype=torch.float32)
    # Nur der kleine Teil, der je Schritt 15-mal läuft, bekommt Gewichte mit 8 Bit: doppelt so schnell.
    # Im großen Teil verstümmelt das die Sätze.
    torch.backends.quantized.engine = 'x86'
    torch.ao.quantization.quantize_dynamic(m.model.talker.code_predictor.model, {torch.nn.Linear: torch.ao.quantization.per_channel_dynamic_qconfig}, inplace=True)
    saetze, stapel, stimmen = json.load(open(liste)), [], {}
    groesse = int(os.environ.get('STAPEL', 10))
    for wer in sys.argv[5:] or saetze:
        da = [(f'{ziel}/{d}', t) for d, t in saetze[wer] if not os.path.exists(f'{ziel}/{d}') and sprechtext(t) != '.']
        if da and os.path.exists(f'{vorlagen}/{wer}.ogg'):
            os.makedirs(f'{ziel}/{wer}', exist_ok=True)
            stimmen[wer] = m.create_voice_clone_prompt(ref_audio=f'{vorlagen}/{wer}.ogg', ref_text=open(f'{vorlagen}/{wer}.txt').read())
            da.sort(key=lambda x: len(x[1]))  # ähnlich lange Sätze zusammen, der längste bestimmt die Dauer
            stapel += [(wer, da[i:i + groesse]) for i in range(0, len(da), groesse)]
    print(sum(len(x) for _, x in stapel), 'Sätze offen, geladen nach', round(time.time() - start), 's', flush=True)
    kinder, zahl = [], int(os.environ.get('ARBEITER', 3))
    for nr in range(zahl):
        kind = os.fork()  # die Kopien teilen sich den Speicher des Modells
        if kind == 0:
            for wer, teil in stapel[nr::zahl]:
                sprich(m, wer, stimmen[wer], teil)
            os._exit(0)
        kinder.append(kind)
    sys.exit(max(os.waitstatus_to_exitcode(os.waitpid(k, 0)[1]) for k in kinder))
