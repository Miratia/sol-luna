"""Rend le motion design de la slide 2 en vidéo : assets/motion_demo.mp4 (1920 x 1080, 30 i/s).

Même déroulé que la version HTML (motion.json), mêmes fichiers (assets/motion/).
Un plan dont le fichier manque est sauté. Le zoom reste net (pixels agrandis sans lissage).

Lancer depuis le dossier presentation/ :
    python render_motion.py

Besoins : Python 3 avec Pillow, et ffmpeg (dans le PATH, ou fourni par le module imageio-ffmpeg).
"""
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ICI = os.path.dirname(os.path.abspath(__file__))
DOSSIER = os.path.join(ICI, "assets", "motion")
SORTIE = os.path.join(ICI, "assets", "motion_demo.mp4")
W, H, FPS = 1920, 1080, 30

ENCRE = (244, 239, 230)
OR = (244, 181, 69)
ARGENT = (223, 231, 243)
COULEURS = {"blanc": (255, 255, 255), "vert": (51, 214, 143), "violet": (165, 92, 255)}

# (zoom de départ, zoom d'arrivée, décalage x départ, décalage x arrivée, décalage y départ, décalage y arrivée), décalages en part de l'image
MOUVEMENTS = {
    "zoom": (1.0, 1.12, 0, 0, 0, 0),
    "zoom-rapide": (1.04, 1.25, 0, 0, 0, 0),
    "zoom-suite": (1.12, 1.22, 0, 0, 0, 0),
    "pano": (1.15, 1.15, 0.05, -0.05, 0, 0),
    "pano-inverse": (1.15, 1.15, -0.05, 0.05, 0, 0),
    "parallaxe": (1.1, 1.14, -0.03, 0.03, 0.02, -0.01),
    "fixe": (1.0, 1.0, 0, 0, 0, 0),
}


def trouver_ffmpeg():
    exe = shutil.which("ffmpeg")
    if exe:
        return exe
    try:
        import imageio_ffmpeg
        return imageio_ffmpeg.get_ffmpeg_exe()
    except Exception:
        sys.exit("ffmpeg introuvable : installer ffmpeg ou faire « pip install imageio-ffmpeg ».")


def police(noms, taille):
    """Cherche une police installée (Windows : dossier système puis dossier de l'utilisateur)."""
    dossiers = [r"C:\Windows\Fonts", os.path.expandvars(r"%LOCALAPPDATA%\Microsoft\Windows\Fonts")]
    for nom in noms:
        for d in dossiers:
            chemin = os.path.join(d, nom)
            if os.path.exists(chemin):
                return ImageFont.truetype(chemin, taille)
    return ImageFont.load_default(taille)


TITRE = ["Cinzel-Black.otf", "Cinzel-Bold.otf", "georgiab.ttf"]
PIXEL = ["PressStart2P-Regular.ttf", "VT323-Regular.ttf", "consolab.ttf"]


def texte_html(t):
    """Le déroulé utilise <br> pour couper les lignes, comme dans la page."""
    return [l.strip() for l in re.split(r"<br\s*/?>", t or "")]


def ecrire_centre(draw, lignes, fnt, y_centre, couleur, interligne=1.0, majuscules=True):
    lignes = [l.upper() if majuscules else l for l in lignes]
    hauteurs = [fnt.getbbox(l)[3] - fnt.getbbox(l)[1] for l in lignes]
    pas = int(max(hauteurs) * (1 + 0.15 * interligne))
    y = y_centre - pas * len(lignes) // 2
    for l in lignes:
        larg = draw.textlength(l, font=fnt)
        draw.text(((W - larg) / 2, y), l, font=fnt, fill=couleur)
        y += pas


def premier_existant(liste):
    for f in ([liste] if isinstance(liste, str) else liste or []):
        chemin = os.path.join(DOSSIER, f)
        if os.path.exists(chemin):
            return chemin
    return None


def est_video(chemin):
    return chemin.lower().endswith((".mp4", ".webm", ".mov"))


def extraire_images(ffmpeg, video, duree, largeur, hauteur, tmp):
    """Images d'un clip, recadrées pour remplir le cadre (agrandissement sans lissage)."""
    dossier = tempfile.mkdtemp(dir=tmp)
    filtre = (f"scale={largeur}:{hauteur}:force_original_aspect_ratio=increase:flags=neighbor,"
              f"crop={largeur}:{hauteur},fps={FPS}")
    subprocess.run([ffmpeg, "-v", "error", "-y", "-i", video, "-t", f"{duree:.3f}", "-vf", filtre,
                    os.path.join(dossier, "%05d.png")], check=True)
    fichiers = sorted(os.listdir(dossier))
    return [Image.open(os.path.join(dossier, f)).convert("RGB") for f in fichiers]


def cadrer(img, zoom, dx, dy, largeur=W, hauteur=H):
    """Recadre l'image pour remplir le cadre, avec zoom et décalage, agrandissement au plus proche voisin."""
    base = max(largeur / img.width, hauteur / img.height) * zoom
    vw, vh = largeur / base, hauteur / base
    cx = img.width / 2 + dx * img.width
    cy = img.height / 2 + dy * img.height
    x0 = min(max(cx - vw / 2, 0), img.width - vw)
    y0 = min(max(cy - vh / 2, 0), img.height - vh)
    return img.resize((largeur, hauteur), Image.NEAREST, box=(x0, y0, x0 + vw, y0 + vh))


def vignette():
    masque = Image.new("L", (W, H), 0)
    d = ImageDraw.Draw(masque)
    d.ellipse((-W * 0.25, -H * 0.35, W * 1.25, H * 1.35), fill=255)
    masque = masque.filter(ImageFilter.GaussianBlur(220))
    noir = Image.new("RGB", (W, H), (0, 0, 0))
    return noir, masque


def fond_titre():
    img = Image.new("RGB", (W, H), (7, 6, 10))
    halo = Image.new("RGB", (W, H), (0, 0, 0))
    d = ImageDraw.Draw(halo)
    d.ellipse((420 - 330, 324 - 330, 420 + 330, 324 + 330), fill=(110, 75, 25))
    d.ellipse((1536 - 330, 778 - 330, 1536 + 330, 778 + 330), fill=(60, 72, 95))
    halo = halo.filter(ImageFilter.GaussianBlur(160))
    img = Image.blend(img, halo, 0.9)
    d = ImageDraw.Draw(img)
    d.ellipse((250, 150, 510, 410), fill=OR)                       # soleil
    d.ellipse((1640 - 200, 1080 - 170 - 200, 1640, 1080 - 170), fill=ARGENT)   # lune
    return img


def main():
    ffmpeg = trouver_ffmpeg()
    with open(os.path.join(ICI, "motion.json"), encoding="utf-8") as f:
        cfg = json.load(f)

    f_carton = police(TITRE, 150)
    f_label = police(PIXEL, 40)
    f_duo = police(TITRE, 120)
    f_titre = police(TITRE, 130)
    noir_v, masque_v = vignette()
    titre_fond = fond_titre()

    tmp = tempfile.mkdtemp(prefix="motion_")
    plans, sautes = [], []
    for p in cfg["plans"]:
        q = dict(p)
        if p["type"] == "image":
            q["src"] = premier_existant(p.get("media"))
            if not q["src"]:
                sautes.append(p.get("media"))
                continue
        if p["type"] == "duo":
            q["l"], q["r"] = premier_existant(p.get("gauche")), premier_existant(p.get("droite"))
            if not (q["l"] and q["r"]):
                sautes.append([p.get("gauche"), p.get("droite")])
                continue
        plans.append(q)

    # Préparation des médias
    for q in plans:
        n = max(1, round(q["duree"] * FPS))
        if q["type"] == "image":
            q["clip"] = extraire_images(ffmpeg, q["src"], q["duree"], W, H, tmp) if est_video(q["src"]) else None
            q["img"] = None if q["clip"] else Image.open(q["src"]).convert("RGB")
        if q["type"] == "duo":
            q["moities"] = [Image.open(c).convert("RGB") if not est_video(c)
                            else extraire_images(ffmpeg, c, q["duree"], W // 2 - 5, H, tmp)[0] for c in (q["l"], q["r"])]
        q["n"] = n

    total = sum(q["n"] for q in plans)
    print(f"{len(plans)} plans, {total / FPS:.1f} s" + (f", sautés : {sautes}" if sautes else ""))

    cmd = [ffmpeg, "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-"]
    musique = os.path.join(DOSSIER, cfg.get("musique") or "")
    avec_son = bool(cfg.get("musique")) and os.path.exists(musique)
    if avec_son:
        duree = total / FPS
        cmd += ["-i", musique, "-af", f"afade=t=out:st={max(0, duree - 1):.2f}:d=1", "-t", f"{duree:.3f}", "-c:a", "aac", "-b:a", "192k"]
    cmd += ["-c:v", "libx264", "-preset", "medium", "-crf", "18", "-pix_fmt", "yuv420p", "-movflags", "+faststart", SORTIE]
    enc = subprocess.Popen(cmd, stdin=subprocess.PIPE)

    for q in plans:
        for i in range(q["n"]):
            t = i / FPS
            a = i / max(1, q["n"] - 1)          # avancement du plan, de 0 à 1
            typ = q["type"]
            if typ == "noir":
                img = Image.new("RGB", (W, H), (0, 0, 0))
            elif typ == "carton":
                img = Image.new("RGB", (W, H), (0, 0, 0))
                d = ImageDraw.Draw(img)
                monte = min(1.0, t / 0.3)
                dy = int(28 * (1 - monte))
                couleur = tuple(int(c * monte) for c in ENCRE)
                lignes = texte_html(q.get("texte"))
                y = H // 2 + dy + (40 if q.get("label") else 0)
                ecrire_centre(d, lignes, f_carton, y, couleur)
                if q.get("label"):
                    ecrire_centre(d, [q["label"]], f_label, y - 90 * len(lignes) - 60, tuple(int(c * monte) for c in OR))
            elif typ == "image":
                source = q["clip"][min(i, len(q["clip"]) - 1)] if q["clip"] else q["img"]
                z0, z1, x0, x1, y0, y1 = MOUVEMENTS.get(q.get("mouvement"), MOUVEMENTS["zoom"])
                img = cadrer(source, z0 + (z1 - z0) * a, x0 + (x1 - x0) * a, y0 + (y1 - y0) * a)
            elif typ == "duo":
                img = Image.new("RGB", (W, H), (0, 0, 0))
                labels = q.get("labels") or ["", ""]
                for k, moitie in enumerate(q["moities"]):
                    sens = -1 if k == 0 else 1
                    part = cadrer(moitie, 1.15, sens * (-0.03 + 0.06 * a), 0, W // 2 - 5, H)
                    img.paste(part, (0 if k == 0 else W // 2 + 5, 0))
                d = ImageDraw.Draw(img)
                for k, lab in enumerate(labels):
                    if lab:
                        larg = d.textlength(lab.upper(), font=f_duo)
                        cx = W // 4 if k == 0 else 3 * W // 4
                        d.text((cx - larg / 2, H - 70 - 130), lab.upper(), font=f_duo, fill=OR if k == 0 else ARGENT)
            elif typ == "titre":
                img = titre_fond.copy()
                d = ImageDraw.Draw(img)
                monte = min(1.0, t / 1.1)
                couleur = tuple(int(c * monte) for c in ENCRE)
                ecrire_centre(d, texte_html(q.get("texte")), f_titre, H // 2, couleur, interligne=0.2)
            else:
                img = Image.new("RGB", (W, H), (0, 0, 0))

            if q.get("teinte"):
                couche = Image.new("RGB", (W, H), COULEURS.get(q["teinte"], (255, 255, 255)))
                gris = img.convert("L").convert("RGB")
                teinte = Image.blend(gris, couche, 0.55)
                img = Image.blend(img, teinte, 0.4)
            if q.get("flash") and t < 0.38:
                couche = Image.new("RGB", (W, H), COULEURS.get(q["flash"], (255, 255, 255)))
                img = Image.blend(img, couche, 0.95 * (1 - t / 0.38))
            if q.get("sortie") == "noir":
                reste = q["n"] / FPS - t
                if reste < 0.4:
                    img = Image.blend(img, Image.new("RGB", (W, H), (0, 0, 0)), 1 - reste / 0.4)
            if typ in ("image", "duo"):
                img = Image.blend(img, Image.composite(img, noir_v, masque_v), 0.6)   # vignette légère
            enc.stdin.write(img.tobytes())

    enc.stdin.close()
    enc.wait()
    shutil.rmtree(tmp, ignore_errors=True)
    if enc.returncode:
        sys.exit("ffmpeg a échoué.")
    print("Vidéo écrite :", os.path.relpath(SORTIE, ICI))


if __name__ == "__main__":
    main()
