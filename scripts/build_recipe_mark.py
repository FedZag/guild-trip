"""Guild Trip Berufe: eigenes Symbol fuer Rezepte (Minimap, Haendlerfenster), keine fremden Bilder.
Erzeugt src/ONE_Crafting/Textures/RecipeMark.tga (32x32): runde Scheibe mit dunklem Rand und
aufgerollter Schriftrolle, hell – im Spiel eingefaerbt (gruen = jetzt lernbar, orange = begrenzter Vorrat).
Aufruf: python3 -I scripts/build_recipe_mark.py [vorschau.png]
"""
import sys
from pathlib import Path
from PIL import Image, ImageDraw

OUT = Path(__file__).resolve().parents[1] / 'src' / 'ONE_Crafting' / 'Textures'
K = 8


def mark():
    s = 32 * K
    im = Image.new('RGBA', (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.ellipse([1 * K, 1 * K, 31 * K, 31 * K], fill=(20, 16, 10, 255))          # dunkler Rand
    d.ellipse([3 * K, 3 * K, 29 * K, 29 * K], fill=(255, 255, 255, 255))        # Scheibe (wird eingefaerbt)
    # Schriftrolle: Blatt + zwei Rollen, dunkel auf hell
    ink = (40, 30, 18, 255)
    d.rectangle([10 * K, 9 * K, 22 * K, 23 * K], fill=(250, 240, 215, 255), outline=ink, width=K)
    d.rounded_rectangle([8 * K, 7 * K, 24 * K, 11 * K], radius=2 * K, fill=(225, 205, 160, 255), outline=ink, width=K)
    d.rounded_rectangle([8 * K, 21 * K, 24 * K, 25 * K], radius=2 * K, fill=(225, 205, 160, 255), outline=ink, width=K)
    for y in (14, 17):
        d.line([12 * K, y * K, 20 * K, y * K], fill=ink, width=K)
    return im.resize((32, 32), Image.LANCZOS)


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    im = mark()
    im.save(OUT / 'RecipeMark.tga', compression='tga_rle')
    print('geschrieben:', OUT / 'RecipeMark.tga')
    if len(sys.argv) > 1:
        im.resize((128, 128), Image.NEAREST).save(sys.argv[1])


if __name__ == '__main__':
    main()
