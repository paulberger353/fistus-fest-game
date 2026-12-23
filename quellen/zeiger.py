"""Zeichnet den Mauszeiger für die Menüs, eine schräge Bierflasche. Aufruf: python3 zeiger.py ZIELORDNER

Die Öffnung oben links ist die Spitze des Zeigers (4, 4). Über Knöpfen schäumt es."""
import sys, math, os
from PIL import Image, ImageDraw

GROSS, FEIN = 64, 8


def zeichne(schaum):
    n = GROSS * FEIN
    b = Image.new('RGBA', (n, n), (0, 0, 0, 0))
    d = ImageDraw.Draw(b)
    w = math.radians(45)
    # Achse von der Öffnung nach unten rechts, s quer dazu. Alles in Bildpunkten des fertigen Zeigers
    def p(l, s):
        return ((4.5 + l * math.cos(w) - s * math.sin(w)) * FEIN, (4.5 + l * math.sin(w) + s * math.cos(w)) * FEIN)
    def form(profil, farbe, dick=0.0):
        d.polygon([p(l, s + dick) for l, s in profil] + [p(l, -s - dick) for l, s in reversed(profil)], fill=farbe)
    flasche = [(0, 4.2), (4, 4.2), (4.6, 3.4), (22, 3.6), (32, 9.6), (66, 9.6), (68, 8.4)]
    rand = [(-1.8, 4.2)] + flasche + [(69.8, 8.0)]
    form(rand, '#140a14', 2.0)
    form(flasche, '#2f8f3c')
    form([(30, 8.0), (33, 9.0), (66, 9.0), (67.4, 8.0)], '#1f6b2c')
    form([(0, 4.2), (4, 4.2)], '#e8c14a')
    form([(38, 9.6), (58, 9.6)], '#efe2c0')
    d.polygon([p(44, 6), p(48, -6), p(52, -6), p(48, 6)], fill='#c2141c')
    d.polygon([p(8, -2.2), p(24, -2.2), p(34, -7.4), p(36, -7.4), p(36, -5.2), p(25, -.6), p(8, -.6)], fill='#8fe09a')
    d.polygon([p(60, -7.4), p(65, -7.4), p(65, -5.0), p(60, -5.0)], fill='#8fe09a')
    if schaum:
        for l, s, r in ((1, 0, 5.4), (5, 5.4, 3.6), (4, -5.6, 3.4), (10, 5.6, 2.6)):
            x, y = p(l, s)
            r *= FEIN
            d.ellipse((x - r - 1.4 * FEIN, y - r - 1.4 * FEIN, x + r + 1.4 * FEIN, y + r + 1.4 * FEIN), fill='#140a14')
        for l, s, r in ((1, 0, 5.4), (5, 5.4, 3.6), (4, -5.6, 3.4), (10, 5.6, 2.6)):
            x, y = p(l, s)
            r *= FEIN
            d.ellipse((x - r, y - r, x + r, y + r), fill='#fffaf0')
    return b.resize((GROSS, GROSS), Image.LANCZOS)


for name, schaum in (('zeiger', False), ('zeiger_schaum', True)):
    zeichne(schaum).save(os.path.join(sys.argv[1], name + '.png'))
