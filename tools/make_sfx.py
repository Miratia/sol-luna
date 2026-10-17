# Fabrique de petits bruitages PROVISOIRES (des notes calculées), en attendant de vrais sons.
# Utilisation (depuis le dossier du projet) : python tools/make_sfx.py
# Résultat dans assets/audio/sfx/ (fichiers WAV, mono, 44 100 Hz) :
#   crown_true.wav     perle verte : trois notes claires qui montent (la personne croit ce qu'elle dit)
#   crown_lie.wav      perle violette : deux notes graves et voisines qui « frottent », qui tremblent
#   crown_neutral.wav  perle blanche : un petit son doux (rien à révéler)
#   arrow_shoot.wav    tir à l'arc : un souffle court (bruit qui s'éteint vite)
#   arrow_hit.wav      flèche qui se plante : un « toc » sourd
import math
import random
import struct
import wave
from pathlib import Path

OUT = Path("assets/audio/sfx")
RATE = 44100


def note(freq, start, length, volume=0.5, tremolo=0.0):
    # Une note : une onde (avec une harmonique douce) qui s'éteint petit à petit.
    def sample(t):
        t -= start
        if t < 0 or t > length:
            return 0.0
        attack = min(1.0, t / 0.01)
        decay = math.exp(-4.0 * t / length)
        wobble = 1.0 - tremolo * (0.5 + 0.5 * math.sin(2 * math.pi * 9 * t))
        wave_value = math.sin(2 * math.pi * freq * t) + 0.3 * math.sin(4 * math.pi * freq * t)
        return volume * attack * decay * wobble * wave_value
    return sample


def noise(start, length, volume=0.4, smooth=0.0):
    # Un souffle : du bruit qui s'éteint vite ("smooth" près de 1 = plus sourd, plus grave).
    rng = random.Random(3)
    state = {"last": 0.0}

    def sample(t):
        t -= start
        if t < 0 or t > length:
            return 0.0
        state["last"] = state["last"] * smooth + rng.uniform(-1, 1) * (1 - smooth)
        return volume * math.exp(-6.0 * t / length) * state["last"]
    return sample


def save(name, notes, seconds):
    OUT.mkdir(parents=True, exist_ok=True)
    frames = bytearray()
    for i in range(int(RATE * seconds)):
        t = i / RATE
        value = sum(n(t) for n in notes)
        # Petit fondu à la fin, pour ne pas couper net.
        value *= min(1.0, (seconds - t) / 0.05)
        frames += struct.pack("<h", int(max(-1.0, min(1.0, value)) * 32000 * 0.6))
    with wave.open(str(OUT / name), "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes(bytes(frames))
    print(f"Créé : {OUT / name}")


def main():
    # Do, mi, sol (aigus) l'un après l'autre.
    save("crown_true.wav", [note(1046.5, 0.0, 0.9, 0.35), note(1318.5, 0.09, 0.9, 0.3),
                            note(1568.0, 0.18, 1.0, 0.3)], 1.3)
    # La et si bémol graves ensemble (un demi-ton d'écart), qui tremblent.
    save("crown_lie.wav", [note(220.0, 0.0, 1.1, 0.5, tremolo=0.6), note(233.1, 0.0, 1.1, 0.45, tremolo=0.6),
                           note(110.0, 0.0, 1.1, 0.3)], 1.3)
    save("crown_neutral.wav", [note(784.0, 0.0, 0.35, 0.3)], 0.45)
    save("arrow_shoot.wav", [noise(0.0, 0.25, 0.5, 0.55)], 0.3)
    save("arrow_hit.wav", [note(140.0, 0.0, 0.18, 0.6), noise(0.0, 0.08, 0.5, 0.8)], 0.25)


if __name__ == "__main__":
    main()
