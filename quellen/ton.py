"""Erzeugt Geräusche als WAV. Aufruf: python3 ton.py ZIELORDNER"""
import math, random, struct, sys, wave
RATE = 44100

def schreiben(pfad, daten):
    spitze = max(abs(x) for x in daten) or 1
    with wave.open(pfad, 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(RATE)
        w.writeframes(b''.join(struct.pack('<h', int(x / spitze * 30000)) for x in daten))

def schlag(dauer=.32):
    """Dumpfer Tiefton mit Tonabfall plus kurzes Klatschen aus gefiltertem Rauschen."""
    random.seed(4)
    aus, phase, tief, tief2 = [], 0.0, 0.0, 0.0
    for i in range(int(RATE * dauer)):
        t = i / RATE
        f = 48 + 150 * math.exp(-t * 38)
        phase += 2 * math.pi * f / RATE
        r = random.uniform(-1, 1)
        tief += (r - tief) * .22
        tief2 += (r - tief2) * .03
        klatsch = (tief - tief2) * math.exp(-t * 55) * 2.4
        aus.append(math.tanh(1.8 * (math.sin(phase) * math.exp(-t * 13) + klatsch)) * min(1, i / 40))
    return aus

if __name__ == '__main__':
    schreiben(sys.argv[1] + '/schlag.wav', schlag())
