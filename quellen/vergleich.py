"""Vergleicht einen Screenshot mit einer Vorlage, siehe Pflichtenheft, Kapitel 21.
Aufruf: python3 vergleich.py SCREENSHOT VORLAGE ZIEL.png [titel|ich]
Mit Zielart endet der Aufruf mit Code 1, wenn ein Messwert außerhalb des Zielbereichs liegt."""
import sys
import numpy as np
from PIL import Image

ZIELE = {
    'titel': dict(dunkel=(8, 17), mitte=(27, 38), hell=(60, 76), buntheit=(24, 36), lila=(0, 35), warm=(38, 100)),
    'ich': dict(dunkel=(6, 17), mitte=(20, 36), hell=(50, 76), buntheit=(22, 38), lila=(0, 50), warm=(20, 100)),
}


def lab(bild):
    """sRGB-Bild in CIELAB umrechnen (Weiß D65)."""
    c = np.asarray(bild).astype(float) / 255
    c = np.where(c <= .04045, c / 12.92, ((c + .055) / 1.055) ** 2.4)
    m = np.array([[.4124, .3576, .1805], [.2126, .7152, .0722], [.0193, .1192, .9505]])
    x = c @ m.T / np.array([.9505, 1, 1.089])
    f = np.where(x > .008856, np.cbrt(x), 7.787 * x + 16 / 116)
    return np.stack([116 * f[..., 1] - 16, 500 * (f[..., 0] - f[..., 1]), 200 * (f[..., 1] - f[..., 2])], -1)


def messen(bild):
    l, a, b = np.moveaxis(lab(bild.resize((768, 432), Image.LANCZOS)), -1, 0)
    bunt, ton = np.hypot(a, b), np.degrees(np.arctan2(b, a)) % 360
    anteil = lambda von, bis: ((bunt > 12) & (ton >= von) & (ton < bis)).mean() * 100
    return dict(dunkel=np.percentile(l, 10), mitte=np.percentile(l, 50), hell=np.percentile(l, 90),
                buntheit=bunt.mean(), lila=anteil(285, 330), warm=anteil(10, 100))


if __name__ == '__main__':
    foto, vorlage = (Image.open(p).convert('RGB') for p in sys.argv[1:3])
    ziele = ZIELE[sys.argv[4]] if len(sys.argv) > 4 else {}
    a, b, fehler = messen(foto), messen(vorlage), 0
    for name in a:
        von, bis = ziele.get(name, (0, 100))
        gut = von <= a[name] <= bis
        fehler += not gut
        print('%-9s Screenshot %3.0f  Vorlage %3.0f%s' % (name, a[name], b[name], '  Ziel %d bis %d %s' % (von, bis, 'ok' if gut else 'DANEBEN') if ziele else ''))
    paar = Image.new('RGB', (1920, 540))
    paar.paste(vorlage.resize((960, 540), Image.LANCZOS), (0, 0))
    paar.paste(foto.resize((960, 540), Image.LANCZOS), (960, 0))
    paar.save(sys.argv[3])
    sys.exit(1 if fehler else 0)
