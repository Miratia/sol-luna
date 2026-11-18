"""Tourne les plans du jeu dans Godot, puis en tire les clips du motion design (presentation/assets/motion/).

1. Pour chaque plan de film_trailer.gd, Godot lance le jeu à un moment de l'histoire, joue le plan
   (marcher, parler, présenter la couronne…) et enregistre chaque image en PNG (fenêtre 1600 x 900 = jeu ×5).
2. Les passages choisis ci-dessous (MONTAGE) deviennent des clips .mp4 1920 x 1080 (×6, pixels nets)
   ou des images .png, avec les noms attendus par motion.json.

Lancer depuis la racine du projet :
    python presentation/capture/monter.py            (ne retourne que les plans manquants)
    python presentation/capture/monter.py --retourner (retourne tous les plans)
Puis, pour la copie vidéo de secours :
    python presentation/render_motion.py

Les images brutes (environ 350 Mo) vont dans le dossier temporaire de Windows, pas dans le projet.
"""
import os
import shutil
import subprocess
import sys
import tempfile

from PIL import Image

PROJET = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
SCRIPT = os.path.join(PROJET, "presentation", "capture", "film_trailer.gd")
SORTIE = os.path.join(PROJET, "presentation", "assets", "motion")
RUSHES = os.path.join(tempfile.gettempdir(), "sol_luna_rushes")
GODOT = os.environ.get("GODOT", r"C:\Users\Miratia\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe")
FPS = 30

# Fichier produit : (plan tourné, première image, nombre d'images) ; une seule image = capture .png.
# Les numéros d'images sont à 30 i/s depuis le lancement du plan (le début est un fondu depuis le noir).
MONTAGE = {
    "deervalor.mp4":          ("intro", 45, 60),             # la ville peinte, « Once upon a time… »
    "fresque.mp4":            ("intro", 420, 60),            # Auberon et Lily, la légende officielle
    "chateau.mp4":            ("trone", 60, 30),
    "choix.mp4":              ("choix", 30, 75),             # l'écran du choix du jumeau : Sol, Luna, Sol
    "heros.mp4":              ("cour", 40, 45),              # les jumeaux descendent l'escalier
    "exploration.mp4":        ("windleaf", 160, 60),         # arrivée du Raid à Windleaf
    "couronne_verte.mp4":     ("couronne_verte", 168, 45),   # la doyenne dit vrai : perle verte
    "couronne_violette.mp4":  ("couronne_violette", 288, 45),  # le villageois ment : perle violette
    "plan_01.mp4":            ("foret", 40, 30),
    "plan_02.mp4":            ("windleaf", 205, 30),         # le camp du Raid, feu de camp
    "plan_03.mp4":            ("hameau", 34, 15),
    "plan_04.mp4":            ("doyenne", 50, 15),
    "plan_05.mp4":            ("hall", 60, 15),
    "plan_06.mp4":            ("couronne_violette", 120, 15),  # la foule de la cour, avant le vol
    "plan_07.mp4":            ("windleaf", 30, 15),          # carton « The Windleaf Tournament »
    "plan_08.mp4":            ("cour", 110, 15),
}
# Gros plans fixes (image du plan, rectangle dans l'image 1600 x 900, en multiples de 5 = pixels du jeu).
# Ex. : "luna.png": ("cour", 145, (615, 360, 775, 540)). Aucun pour l'instant.
GROS_PLANS = {}


def ffmpeg():
    exe = shutil.which("ffmpeg")
    if exe:
        return exe
    import imageio_ffmpeg
    return imageio_ffmpeg.get_ffmpeg_exe()


def tourner(plan, forcer):
    dossier = os.path.join(RUSHES, plan)
    if os.path.isdir(dossier) and os.listdir(dossier) and not forcer:
        return dossier
    shutil.rmtree(dossier, ignore_errors=True)
    print("Tournage :", plan)
    subprocess.run([GODOT, "--path", PROJET, "--fixed-fps", str(FPS), "--script", SCRIPT,
                    "--", f"plan={plan}", f"images={dossier}"],
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=600)
    if not os.path.isdir(dossier) or not os.listdir(dossier):
        sys.exit(f"Le plan {plan} n'a rien enregistré.")
    return dossier


def main():
    forcer = "--retourner" in sys.argv
    os.makedirs(SORTIE, exist_ok=True)
    ff = ffmpeg()
    plans = sorted({p for p, *_ in MONTAGE.values()} | {p for p, *_ in GROS_PLANS.values()})
    dossiers = {p: tourner(p, forcer) for p in plans}

    for nom, (plan, debut, nombre) in MONTAGE.items():
        images = sorted(os.listdir(dossiers[plan]))
        if debut + nombre > len(images):
            print(f"  ! {nom} : le plan {plan} n'a que {len(images)} images, passage raccourci")
            nombre = max(1, len(images) - debut)
        subprocess.run([ff, "-v", "error", "-y", "-framerate", str(FPS), "-start_number", str(debut),
                        "-i", os.path.join(dossiers[plan], "%05d.png"), "-frames:v", str(nombre),
                        "-vf", "scale=1920:1080:flags=neighbor", "-c:v", "libx264", "-crf", "16",
                        "-preset", "slow", "-pix_fmt", "yuv420p", "-movflags", "+faststart", "-an",
                        os.path.join(SORTIE, nom)], check=True)
        print(f"  {nom} ← {plan} ({nombre / FPS:.1f} s)")

    for nom, (plan, image, boite) in GROS_PLANS.items():
        img = Image.open(os.path.join(dossiers[plan], f"{image:05d}.png")).convert("RGB").crop(boite)
        img.resize((img.width * 6, img.height * 6), Image.NEAREST).save(os.path.join(SORTIE, nom))
        print(f"  {nom} ← {plan}, image {image}")
    print("Clips écrits dans", os.path.relpath(SORTIE, PROJET))


if __name__ == "__main__":
    main()
