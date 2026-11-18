"""Compose la musique du motion design (presentation/assets/motion/musique.mp3), calée sur motion.json.

Musique originale, synthétisée ici avec numpy (rien n'est téléchargé) : bande-annonce épique en ré mineur,
120 BPM (un temps = 0,5 s, comme les coupes).
  - un nappage grave (drone) et des accords de cuivres « braam » sur les cartons texte ;
  - des tambours façon taiko qui s'intensifient, un ostinato de cordes en croches ;
  - une cloche claire sur le flash vert de la couronne, un coup dissonant sur le flash violet ;
  - une montée (bruit + glissando) dans le noir avant l'accélération, un gros impact sur le titre, puis la résonance.

Lancer depuis la racine du projet (après avoir changé motion.json, relancer pour recaler la musique) :
    python presentation/capture/composer_musique.py
puis, pour la copie vidéo : python presentation/render_motion.py
"""
import json
import os
import shutil
import subprocess
import tempfile
import wave

import numpy as np

ICI = os.path.dirname(os.path.abspath(__file__))
PRESENTATION = os.path.dirname(ICI)
SORTIE = os.path.join(PRESENTATION, "assets", "motion", "musique.mp3")
SR = 44100
BPM = 120
TEMPS = 60 / BPM
rng = np.random.default_rng(7)          # graine fixe : la même musique à chaque fois


def note(nom):
    """'D2' -> fréquence en Hz."""
    noms = {"C": 0, "C#": 1, "Db": 1, "D": 2, "D#": 3, "Eb": 3, "E": 4, "F": 5, "F#": 6, "Gb": 6,
            "G": 7, "G#": 8, "Ab": 8, "A": 9, "A#": 10, "Bb": 10, "B": 11}
    n, octave = nom[:-1], int(nom[-1])
    midi = 12 * (octave + 1) + noms[n]
    return 440.0 * 2 ** ((midi - 69) / 12)


# Grille d'accords (ré mineur épique : i – VI – III – VII), un accord par mesure de 4 temps (2 s).
ACCORDS = [
    ["D2", "A2", "D3", "F3", "A3"],
    ["Bb1", "F2", "Bb2", "D3", "F3"],
    ["F2", "C3", "F3", "A3", "C4"],
    ["C2", "G2", "C3", "E3", "G3"],
]
OSTINATO = [["D4", "A4", "F4", "A4"], ["D4", "Bb4", "F4", "Bb4"], ["C4", "A4", "F4", "A4"], ["C4", "G4", "E4", "G4"]]


def accord_a(t):
    return int(t // (4 * TEMPS)) % 4


class Piste:
    def __init__(self, duree):
        self.n = int((duree + 4) * SR)          # 4 s de marge pour la résonance
        self.sec = np.zeros(self.n)              # son sec
        self.rev = np.zeros(self.n)              # envoi vers la réverbération

    def ajouter(self, t, son, gain=1.0, reverb=0.35):
        i = int(t * SR)
        if i >= self.n:
            return
        son = son[: self.n - i]
        self.sec[i:i + len(son)] += son * gain
        self.rev[i:i + len(son)] += son * gain * reverb


def enveloppe(n, attaque, chute, maintien=None):
    t = np.arange(n) / SR
    env = np.minimum(1.0, t / max(attaque, 1e-4))
    if maintien is None:
        return env * np.exp(-np.maximum(0, t - attaque) / chute)
    fin = np.clip((n / SR - t) / max(chute, 1e-4), 0, 1)
    return env * fin


def dent_de_scie(f, n, brillance=12, desaccord=(0.0,)):
    """Onde riche (cuivres, cordes) en synthèse additive, sans repliement."""
    t = np.arange(n) / SR
    s = np.zeros(n)
    for d in desaccord:
        ff = f * (1 + d)
        for h in range(1, 40):
            if h * ff > SR / 2.2:
                break
            s += np.sin(2 * np.pi * h * ff * t + rng.uniform(0, 6.28)) * (1 / h) * np.exp(-h / brillance)
    return s / len(desaccord)


def braam(accord, duree=1.6):
    """Accord de cuivres graves, qui s'ouvre (« braam » de bande-annonce)."""
    n = int(duree * SR)
    s = np.zeros(n)
    for nom in accord:
        s += dent_de_scie(note(nom), n, brillance=6, desaccord=(-0.004, 0.0, 0.005))
    # la brillance s'ouvre puis se referme : mélange d'une version sombre et d'une version claire
    sombre = np.zeros(n)
    for nom in accord:
        sombre += np.sin(2 * np.pi * note(nom) * np.arange(n) / SR)
    ouverture = np.clip(np.arange(n) / (0.25 * SR), 0, 1) * np.exp(-np.arange(n) / (0.9 * SR))
    son = sombre * (1 - ouverture) * 0.6 + s * ouverture
    return son * enveloppe(n, 0.04, 0.7) / len(accord)


def taiko(grave=True, force=1.0):
    duree = 0.9 if grave else 0.35
    n = int(duree * SR)
    t = np.arange(n) / SR
    f0, f1 = (110, 45) if grave else (240, 140)
    f = f1 + (f0 - f1) * np.exp(-t / 0.05)
    corps = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t / (0.32 if grave else 0.09))
    peau = passe_bas(rng.standard_normal(n), 3000) * np.exp(-t / 0.012) * 0.4
    return (corps + peau) * force


def impact():
    """Gros coup final : taiko + sous-grave + bruit."""
    n = int(3.0 * SR)
    t = np.arange(n) / SR
    sub = np.sin(2 * np.pi * np.cumsum(35 + 60 * np.exp(-t / 0.08)) / SR) * np.exp(-t / 1.1)
    bruit = passe_bas(rng.standard_normal(n), 1800) * np.exp(-t / 0.35)
    return sub * 1.2 + bruit * 0.6


def passe_bas(x, fc):
    X = np.fft.rfft(x)
    f = np.fft.rfftfreq(len(x), 1 / SR)
    X *= 1 / np.sqrt(1 + (f / fc) ** 4)
    return np.fft.irfft(X, len(x))


def passe_haut(x, fc):
    X = np.fft.rfft(x)
    f = np.fft.rfftfreq(len(x), 1 / SR)
    X *= 1 / np.sqrt(1 + (fc / np.maximum(f, 1)) ** 4)
    return np.fft.irfft(X, len(x))


def montee(duree):
    """Montée de tension : bruit qui s'éclaircit + glissando vers le haut."""
    n = int(duree * SR)
    t = np.arange(n) / SR
    progres = t / duree
    bruit = passe_haut(rng.standard_normal(n), 800) * progres ** 2
    gliss = np.sin(2 * np.pi * np.cumsum(110 * 2 ** (progres * 3)) / SR) * progres ** 1.5
    return bruit * 0.35 + gliss * 0.25


def cloche(frequences, duree=2.2):
    n = int(duree * SR)
    t = np.arange(n) / SR
    s = np.zeros(n)
    for f in frequences:
        for r, a in ((1, 1), (2.76, 0.4), (5.4, 0.2)):
            s += a * np.sin(2 * np.pi * f * r * t) * np.exp(-t * (1.2 + r))
    return s / len(frequences)


def corde(f, duree):
    n = int(duree * SR)
    return dent_de_scie(f, n, brillance=8, desaccord=(-0.003, 0.003)) * enveloppe(n, 0.01, 0.12)


def nappe(accord, duree):
    """Nappe de « chœur » douce (sinus empilés, légèrement désaccordés)."""
    n = int(duree * SR)
    t = np.arange(n) / SR
    s = np.zeros(n)
    for nom in accord[1:]:
        f = note(nom) * 2
        for d in (-0.003, 0.003):
            s += np.sin(2 * np.pi * f * (1 + d) * t + 3 * np.sin(2 * np.pi * 5 * t) * 0.002)
    return s / (2 * len(accord)) * enveloppe(n, 0.6, 0.6, maintien=True)


def reverb(x, duree=2.6):
    n = int(duree * SR)
    t = np.arange(n) / SR
    ir = rng.standard_normal(n) * np.exp(-t / (duree / 6.9))
    ir = passe_bas(ir, 6000)
    taille = len(x) + n
    y = np.fft.irfft(np.fft.rfft(x, taille) * np.fft.rfft(ir, taille), taille)[: len(x)]
    return y / (np.max(np.abs(y)) + 1e-9) * np.max(np.abs(x)) * 0.3


def main():
    with open(os.path.join(PRESENTATION, "motion.json"), encoding="utf-8") as f:
        cfg = json.load(f)
    # Même règle que le lecteur : un plan dont le fichier manque est sauté.
    dossier = os.path.join(PRESENTATION, "assets", "motion")
    plans, t = [], 0.0
    for p in cfg["plans"]:
        if p["type"] == "image" and not any(os.path.exists(os.path.join(dossier, m)) for m in p.get("media", [])):
            continue
        plans.append(dict(p, t0=t))
        t += p["duree"]
    total = t
    t_titre = next(p["t0"] for p in plans if p["type"] == "titre")
    # La montée rapide commence au premier plan « plan_0x » ; le noir juste avant porte la montée de tension.
    t_rapide = next((p["t0"] for p in plans if "plan_0" in str(p.get("media", ""))), t_titre)
    print(f"{len(plans)} plans, {total:.1f} s ; accélération à {t_rapide:.1f} s, titre à {t_titre:.1f} s")

    piste = Piste(total)

    # 1. Nappe grave continue (drone sur ré) et chœur, jusqu'au titre.
    n = int(t_titre * SR)
    tt = np.arange(n) / SR
    drone = (np.sin(2 * np.pi * note("D1") * tt) + 0.5 * np.sin(2 * np.pi * note("A1") * tt)) * np.clip(tt / 2.5, 0, 1)
    piste.ajouter(0, drone, 0.22, reverb=0.1)
    for mesure in range(int(t_titre // (4 * TEMPS)) + 1):
        tm = mesure * 4 * TEMPS
        if tm >= 2.0:
            piste.ajouter(tm, nappe(ACCORDS[mesure % 4], 4 * TEMPS + 0.6), 0.10, reverb=0.8)

    # 2. Ostinato de cordes en croches, de plus en plus présent ; doublé en doubles croches pendant l'accélération.
    temps = 0.0
    while temps < t_titre - 0.01:
        k = int(round(temps / (TEMPS / 2)))
        if temps >= 2.0:
            motif = OSTINATO[accord_a(temps)]
            intensite = 0.35 + 0.65 * min(1.0, temps / t_rapide)
            piste.ajouter(temps, corde(note(motif[k % 4]), 0.22), 0.11 * intensite, reverb=0.3)
            if temps >= t_rapide:
                piste.ajouter(temps + TEMPS / 4, corde(note(motif[(k + 2) % 4]) * 2, 0.12), 0.06, reverb=0.3)
        temps += TEMPS / 2

    # 3. Tambours : un coup grave par mesure au début, puis à chaque temps, puis en croches pendant l'accélération.
    temps = 2.0
    while temps < t_titre - 0.01:
        beat = int(round(temps / TEMPS))
        if temps >= t_rapide:
            piste.ajouter(temps, taiko(True, 0.9), 0.5)
            piste.ajouter(temps + TEMPS / 2, taiko(False, 0.7), 0.35)
        elif temps >= t_rapide / 2:
            piste.ajouter(temps, taiko(beat % 2 == 0, 0.8), 0.45)
        elif beat % 4 == 0:
            piste.ajouter(temps, taiko(True, 0.7), 0.45)
        temps += TEMPS

    # 4. Événements calés sur les plans.
    for p in plans:
        if p["type"] == "carton":
            piste.ajouter(p["t0"], braam(ACCORDS[accord_a(p["t0"])], 1.4 if p["duree"] >= 1 else 0.8), 0.55, reverb=0.5)
            piste.ajouter(p["t0"], taiko(True, 1.0), 0.6)
        if p.get("flash") == "vert":
            piste.ajouter(p["t0"], cloche([note("D5"), note("F#5"), note("A5")]), 0.35, reverb=0.7)
        if p.get("flash") == "violet":
            piste.ajouter(p["t0"], cloche([note("D5"), note("Eb5"), note("Ab5")]), 0.35, reverb=0.7)
            piste.ajouter(p["t0"], braam(["D2", "Ab2", "D3", "Eb3"], 1.4), 0.5, reverb=0.5)
        if p["type"] == "noir" and p["t0"] + p["duree"] <= t_rapide + 0.01 and p["t0"] + p["duree"] >= t_rapide - 0.01:
            piste.ajouter(p["t0"] - 0.5, montee(p["duree"] + 0.5), 0.6, reverb=0.3)

    # 5. Juste avant le titre : silence et montée ; puis l'impact, l'accord final et sa résonance.
    piste.ajouter(t_titre - 1.0, montee(1.0), 0.7, reverb=0.3)
    piste.ajouter(t_titre, impact(), 0.9, reverb=0.6)
    piste.ajouter(t_titre, braam(["D2", "A2", "D3", "F#3", "A3", "D4"], 3.5), 0.7, reverb=0.8)
    piste.ajouter(t_titre, nappe(["D2", "D3", "F#3", "A3", "D4"], 3.5), 0.18, reverb=0.9)

    mix = piste.sec + reverb(piste.rev)
    fin = int((total + 0.5) * SR)
    mix = mix[:fin]
    fondu = int(1.2 * SR)
    mix[-fondu:] *= np.linspace(1, 0, fondu) ** 2
    mix = np.tanh(mix / (np.max(np.abs(mix)) + 1e-9) * 1.6) * 0.89      # compression douce
    stereo = np.stack([mix, np.roll(mix, int(0.012 * SR)) * 0.96], axis=1)   # léger élargissement

    tmp = os.path.join(tempfile.gettempdir(), "musique_motion.wav")
    with wave.open(tmp, "wb") as w:
        w.setnchannels(2)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((stereo * 32767).astype("<i2").tobytes())
    ff = shutil.which("ffmpeg")
    if not ff:
        import imageio_ffmpeg
        ff = imageio_ffmpeg.get_ffmpeg_exe()
    subprocess.run([ff, "-v", "error", "-y", "-i", tmp, "-c:a", "libmp3lame", "-b:a", "192k", SORTIE], check=True)
    os.remove(tmp)
    print("Musique écrite :", os.path.relpath(SORTIE, PRESENTATION), f"({total + 0.5:.1f} s)")


if __name__ == "__main__":
    main()
