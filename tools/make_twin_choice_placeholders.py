# Images PROVISOIRES de l'écran de choix du jumeau (scenes/ui/twin_choice.tscn), en attendant de vrais assets.
# Utilisation (depuis le dossier du projet) :
#   python tools/make_twin_choice_placeholders.py
# Résultat dans assets/placeholders/ :
#   twin_sun.png    grand soleil derrière Sol (96 x 96)
#   twin_moon.png   croissant de lune derrière Luna (80 x 80)
#   twin_halo.png   halo de lumière au sol, sous le jumeau choisi (56 x 14), blanc : teinté dans Godot
import math
from pathlib import Path

from PIL import Image, ImageDraw

OUT = Path("assets/placeholders")


def sun():
    size, c = 96, 48
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # Rayons : 12 triangles fins autour du disque, un sur deux plus long.
    for i in range(12):
        a = i * math.pi / 6
        length = 46 if i % 2 == 0 else 38
        tip = (c + math.cos(a) * length, c + math.sin(a) * length)
        side_a = (c + math.cos(a + 0.16) * 26, c + math.sin(a + 0.16) * 26)
        side_b = (c + math.cos(a - 0.16) * 26, c + math.sin(a - 0.16) * 26)
        d.polygon([tip, side_a, side_b], fill=(255, 214, 120, 255))
    d.ellipse((c - 28, c - 28, c + 28, c + 28), fill=(255, 200, 92, 255))
    d.ellipse((c - 24, c - 24, c + 24, c + 24), fill=(255, 226, 140, 255))
    d.ellipse((c - 18, c - 20, c + 14, c + 10), fill=(255, 240, 190, 255))
    return img


def moon():
    size = 80
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.ellipse((6, 6, 74, 74), fill=(226, 232, 255, 255))
    # Quelques cratères, puis on « croque » le disque pour faire le croissant.
    for x, y, r in ((24, 30, 5), (18, 50, 4), (32, 60, 3)):
        d.ellipse((x - r, y - r, x + r, y + r), fill=(196, 204, 238, 255))
    d.ellipse((26, 0, 92, 66), fill=(0, 0, 0, 0))
    return img


def halo():
    w, h = 56, 14
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = img.load()
    for y in range(h):
        for x in range(w):
            dx, dy = (x - w / 2 + 0.5) / (w / 2), (y - h / 2 + 0.5) / (h / 2)
            dist = dx * dx + dy * dy
            if dist < 1:
                # Par paliers (pixel art) : plus opaque au centre.
                alpha = 200 if dist < 0.25 else (130 if dist < 0.6 else 60)
                px[x, y] = (255, 255, 255, alpha)
    return img


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    for name, maker in (("twin_sun", sun), ("twin_moon", moon), ("twin_halo", halo)):
        maker().save(OUT / f"{name}.png")
    print("Créé : twin_sun, twin_moon, twin_halo (assets/placeholders/)")


if __name__ == "__main__":
    main()
