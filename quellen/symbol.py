"""Programmsymbol: Fistus' Kopf in Stufe 4, freigestellt aus dem Kontaktbogen.
godot --path . -- --bogen=fistus --foto=build/fistus.png
python3 quellen/symbol.py build/fistus_stufe_4.png bilder"""
import os, sys
from PIL import Image, ImageChops, ImageDraw, ImageEnhance, ImageFilter

GROESSEN = (16, 32, 48, 64, 128, 256)


def kopf(bild):
    """Quadrat um den Kopf. Unten läuft der Kragen in einem Bogen aus statt gerade abgeschnitten."""
    b = bild.getbbox()
    seite = round((bild.height - b[1]) * .86)
    mitte = b[0] + round((b[2] - b[0]) * .43)
    q = bild.crop((mitte - seite // 2, b[1] - 8, mitte - seite // 2 + seite, b[1] - 8 + seite)).convert('RGBA')
    gross = Image.new('L', (seite * 2, seite * 2), 0)
    ImageDraw.Draw(gross).ellipse((-seite * .30, -seite * 1.6, seite * 2.30, seite * 1.98), fill=255)
    q.putalpha(ImageChops.multiply(q.getchannel('A'), gross.resize((seite, seite), Image.LANCZOS)))
    return q


def rand(bild, n):
    """Dunkler Rand, damit der Kopf auf hellem und dunklem Grund steht. Klein braucht er mehr davon."""
    breit = max(1, round(bild.width / n * (.9 if n <= 48 else 1.4 + n / 128)))
    platz = bild.width + breit * 2
    q = Image.new('RGBA', (platz, platz))
    q.paste(bild, (breit, breit))
    a = q.getchannel('A')
    klein = a.resize((platz // 4, platz // 4), Image.BOX).filter(ImageFilter.MaxFilter(max(3, breit // 4 * 2 + 1))).resize(a.size, Image.LANCZOS)
    dunkel = Image.new('RGBA', q.size, (26, 16, 34, 0))
    dunkel.putalpha(ImageChops.lighter(klein, a))
    return Image.alpha_composite(dunkel, q)


def symbol(bild, n):
    b = rand(bild, n).resize((n, n), Image.LANCZOS)
    if n <= 48:
        farbe = ImageEnhance.Contrast(b.convert('RGB')).enhance(1.12).filter(ImageFilter.UnsharpMask(.6, 90, 0))
        b = Image.merge('RGBA', (*farbe.split(), b.getchannel('A')))
    return b


quelle, ziel = sys.argv[1:3]
k = kopf(Image.open(quelle).convert('RGBA'))
bilder = [symbol(k, n) for n in GROESSEN]
bilder[-1].save(os.path.join(ziel, 'icon.png'), optimize=True)
bilder[-1].save(os.path.join(ziel, 'icon.ico'), sizes=[(n, n) for n in GROESSEN], append_images=bilder[:-1])
print('SYMBOL', *GROESSEN)
