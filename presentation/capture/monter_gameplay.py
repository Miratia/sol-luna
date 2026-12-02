"""Monte la vidéo de gameplay de la présentation (environ 3 min 30, sans son) : presentation/assets/gameplay.mp4.

Les plans sont tournés dans le jeu par film_trailer.gd (plans « gp_… ») :
    python presentation/capture/monter_gameplay.py --tourner      (tourne les plans manquants, puis monte)
    python presentation/capture/monter_gameplay.py                (monte avec les plans déjà tournés)
    python presentation/capture/monter_gameplay.py --planches     (une planche d'images par plan, pour choisir les passages)

Montage :
  - SEQUENCES : chaque séquence = un intertitre discret (en bas à gauche) + un ou plusieurs passages
    (plan, début en secondes, fin en secondes) ;
  - les images où l'on voit une réplique « [PLACEHOLDER] » sont retirées (meta.tsv du tournage) ;
  - fondu court au noir entre les séquences, carton de titre au début et de fin avec le lien itch.io.
Les images brutes vont dans le dossier temporaire de Windows (sol_luna_rushes).
"""
import functools
import os
import shutil
import subprocess
import sys
import tempfile

from PIL import Image, ImageDraw, ImageFont

PROJET = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
SCRIPT = os.path.join(PROJET, "presentation", "capture", "film_trailer.gd")
SORTIE = os.path.join(PROJET, "presentation", "assets", "gameplay.mp4")
RUSHES = os.path.join(tempfile.gettempdir(), "sol_luna_rushes")
GODOT = os.environ.get("GODOT", r"C:\Users\Miratia\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe")
W, H, FPS = 1920, 1080, 30
FONDU = 8                                  # images de fondu au noir, à l'entrée et à la sortie de chaque séquence

ENCRE = (244, 239, 230)
OR = (244, 181, 69)
FOND = (7, 6, 10)

# (intertitre, sous-titre, [(plan, début s, fin s), ...])
SEQUENCES = [
    ("Cinématique d'ouverture", "La légende officielle de Deervalor", [("gp_intro", 1.0, 20.0)]),
    ("Choix du jumeau", "Jouer Sol ou Luna, puis l'acte I commence", [("gp_choix", 0.8, 20.0)]),
    ("Exploration", "Les tutoriels guident le joueur", [("gp_hall", 0.5, 8.5)]),
    ("Inventaire", "La carte du royaume de Deervalor", [("gp_inventaire", 1.0, 8.8)]),
    ("Quêtes", "Le journal des quêtes", [("gp_journal", 1.0, 10.5)]),
    ("Dialogues", "Aider les habitants", [("gp_boulangere", 1.0, 15.0)]),
    ("La Valor", "Payer pour ouvrir un passage", [("gp_archives", 1.5, 9.5)]),
    ("La couronne de Lily", "Violet : la personne ment", [("gp_patisserie", 2.0, 25.0)]),
    ("Le roi Auberon", "Un mauvais présage", [("gp_trone", 1.5, 16.0)]),
    ("Acte II : Windleaf", "Le voyage avec le Raid", [("gp_windleaf", 1.0, 23.5)]),
    ("La forêt", "L'attaque des ours", [("gp_foret", 1.5, 10.0)]),
    ("Mini-jeu : tir à l'arc", "Battre le champion de Windleaf", [("gp_tournoi", 2.0, 34.0)]),
    ("The Royal Leap", "Voyager d'un lieu à l'autre", [("gp_leap", 1.5, 7.8)]),
    ("La doyenne", "Vert : elle dit ce qu'elle croit vrai", [("gp_doyenne", 3.0, 19.0)]),
    ("La lanterne Lumen", "Traverser la brume", [("gp_lanterne", 3.5, 10.0)]),
]
TITRE = ("The Sun and The Moon's Quest", "Gameplay de la démo", 3.0)
FIN = ("Jouable dès maintenant", "miratia.itch.io/the-smq", 4.0)


@functools.lru_cache(maxsize=None)
def police(noms, taille):
    dossiers = [r"C:\Windows\Fonts", os.path.expandvars(r"%LOCALAPPDATA%\Microsoft\Windows\Fonts")]
    for nom in noms:
        for d in dossiers:
            if os.path.exists(os.path.join(d, nom)):
                return ImageFont.truetype(os.path.join(d, nom), taille)
    return ImageFont.load_default(taille)


TITRE_F = ("Cinzel-Black.otf", "Cinzel-Bold.otf", "georgiab.ttf")
PIXEL_F = ("PressStart2P-Regular.ttf", "VT323-Regular.ttf", "consolab.ttf")


def ffmpeg():
    exe = shutil.which("ffmpeg")
    if exe:
        return exe
    import imageio_ffmpeg
    return imageio_ffmpeg.get_ffmpeg_exe()


def plans_utilises():
    return sorted({p for _, _, passages in SEQUENCES for p, _, _ in passages})


def tourner(plan, forcer=False):
    dossier = os.path.join(RUSHES, plan)
    if os.path.isdir(dossier) and any(f.endswith(".jpg") for f in os.listdir(dossier)) and not forcer:
        return
    shutil.rmtree(dossier, ignore_errors=True)
    print("Tournage :", plan)
    subprocess.run([GODOT, "--path", PROJET, "--fixed-fps", str(FPS), "--script", SCRIPT,
                    "--", f"plan={plan}", f"images={dossier}", "jpg"],
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=1200)


def images_du_plan(plan):
    """Liste des images gardées (chemin), sans celles qui montrent un [PLACEHOLDER]."""
    dossier = os.path.join(RUSHES, plan)
    cachees = set()
    meta = os.path.join(dossier, "meta.tsv")
    if os.path.exists(meta):
        for ligne in open(meta, encoding="utf-8", errors="replace"):
            num, _, texte = ligne.rstrip("\n").partition("\t")
            if "[PLACEHOLDER]" in texte:
                # marge : l'image enregistrée a une image de retard, et la boîte reste visible en se fermant
                cachees.update(range(int(num) - 3, int(num) + 26))
    fichiers = sorted(f for f in os.listdir(dossier) if f.endswith(".jpg"))
    return [(int(f[:-4]), os.path.join(dossier, f)) for f in fichiers], cachees


def intertitre(img, titre, sous_titre, t, duree=3.6):
    """Intertitre discret en bas à gauche, qui glisse et s'efface."""
    if t > duree:
        return img
    entree = min(1.0, t / 0.35)
    sortie = min(1.0, (duree - t) / 0.4)
    a = max(0.0, min(entree, sortie))
    calque = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(calque)
    f1, f2 = police(TITRE_F, 54), police(PIXEL_F, 30)
    x = 70 - int(30 * (1 - entree))
    y = H - 190
    l1 = d.textlength(titre.upper(), font=f1)
    l2 = d.textlength(sous_titre, font=f2)
    larg = int(max(l1, l2)) + 70
    d.rectangle((x - 30, y - 24, x - 30 + larg, y + 116), fill=(7, 6, 10, int(200 * a)))
    d.rectangle((x - 30, y - 24, x - 24, y + 116), fill=OR + (int(255 * a),))
    d.text((x, y), titre.upper(), font=f1, fill=ENCRE + (int(255 * a),))
    d.text((x, y + 72), sous_titre, font=f2, fill=OR + (int(255 * a),))
    return Image.alpha_composite(img.convert("RGBA"), calque).convert("RGB")


def carton(titre, sous_titre, t, duree):
    img = Image.new("RGB", (W, H), FOND)
    d = ImageDraw.Draw(img)
    a = max(0.0, min(1.0, t / 0.6, (duree - t) / 0.6))
    f1, f2 = police(TITRE_F, 110), police(PIXEL_F, 40)
    c1 = tuple(int(v * a) for v in ENCRE)
    c2 = tuple(int(v * a) for v in OR)
    l1 = d.textlength(titre.upper(), font=f1)
    d.text(((W - l1) / 2, H / 2 - 110), titre.upper(), font=f1, fill=c1)
    l2 = d.textlength(sous_titre, font=f2)
    d.text(((W - l2) / 2, H / 2 + 50), sous_titre, font=f2, fill=c2)
    return img


def planches():
    for plan in plans_utilises():
        dossier = os.path.join(RUSHES, plan)
        if not os.path.isdir(dossier):
            continue
        imgs, cachees = images_du_plan(plan)
        pas = 2 * FPS
        choix = imgs[::pas]
        cols = 6
        lignes = (len(choix) + cols - 1) // cols
        planche = Image.new("RGB", (cols * 320, lignes * 180), (0, 0, 0))
        d = ImageDraw.Draw(planche)
        for k, (num, chemin) in enumerate(choix):
            im = Image.open(chemin).convert("RGB").resize((320, 180))
            planche.paste(im, ((k % cols) * 320, (k // cols) * 180))
            d.rectangle(((k % cols) * 320, (k // cols) * 180, (k % cols) * 320 + 70, (k // cols) * 180 + 16), fill=(0, 0, 0))
            d.text(((k % cols) * 320 + 3, (k // cols) * 180 + 2), f"{num / FPS:5.1f}s" + (" P" if num in cachees else ""), fill=(255, 255, 0))
        planche.save(os.path.join(RUSHES, f"planche_{plan}.jpg"), quality=85)
        print("planche :", plan, f"{len(imgs) / FPS:.1f} s")


def main():
    if "--tourner" in sys.argv:
        for plan in plans_utilises():
            tourner(plan)
    if "--planches" in sys.argv:
        planches()
        return

    cmd = [ffmpeg(), "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-",
           "-c:v", "libx264", "-preset", "slow", "-crf", "24", "-tune", "animation", "-pix_fmt", "yuv420p",
           "-movflags", "+faststart", SORTIE]
    enc = subprocess.Popen(cmd, stdin=subprocess.PIPE)
    total = 0

    def ecrire(img):
        nonlocal total
        enc.stdin.write(img.tobytes())
        total += 1

    titre, sous, duree = TITRE
    for i in range(int(duree * FPS)):
        ecrire(carton(titre, sous, i / FPS, duree))

    for titre, sous, passages in SEQUENCES:
        cadres = []
        for plan, debut, fin in passages:
            if not os.path.isdir(os.path.join(RUSHES, plan)):
                print("  ! plan manquant :", plan)
                continue
            imgs, cachees = images_du_plan(plan)
            cadres += [chemin for num, chemin in imgs if debut * FPS <= num < fin * FPS and num not in cachees]
        if not cadres:
            continue
        n = len(cadres)
        for k, chemin in enumerate(cadres):
            img = Image.open(chemin).convert("RGB").resize((W, H), Image.NEAREST)
            img = intertitre(img, titre, sous, k / FPS)
            fondu = min(1.0, (k + 1) / FONDU, (n - k) / FONDU)
            if fondu < 1.0:
                img = Image.blend(Image.new("RGB", (W, H), (0, 0, 0)), img, fondu)
            ecrire(img)
        print(f"  {titre} : {n / FPS:.1f} s")

    titre, sous, duree = FIN
    for i in range(int(duree * FPS)):
        ecrire(carton(titre, sous, i / FPS, duree))

    enc.stdin.close()
    enc.wait()
    print(f"Vidéo écrite : {os.path.relpath(SORTIE, PROJET)} ({int(total / FPS // 60)} min {total / FPS % 60:04.1f} s)")


if __name__ == "__main__":
    main()
