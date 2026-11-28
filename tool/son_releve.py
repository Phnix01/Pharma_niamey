#!/usr/bin/env python3
"""Signature sonore « La relève » de Pharma Niamey (MOTION.md, section 5.4).

Bibliothèque standard uniquement. Usage : python3 son_releve.py sortie.wav
Deux notes de bois frappé (marimba accordé), quarte montante sol5 -> do6,
rythme court-long. Durée totale 0,95 s, mono, 44,1 kHz, 16 bits, crête -1 dBFS.
"""
import math
import struct
import sys
import wave

SR = 44100
DUREE = 0.950            # s, silences compris (E-07 : 1,0 s au plus)
CRETE_DBFS = -1.0

# (fréquence Hz, début s, gain, [(rapport, amplitude, tau s), ...])
# Partiels d'une lame de marimba accordée : 1, 4 (deux octaves), 10 (choc de la mailloche).
NOTES = [
    (783.99, 0.010, 0.80, [(1.0, 1.00, 0.160), (4.0, 0.22, 0.035), (10.0, 0.06, 0.012)]),   # sol5
    (1046.50, 0.180, 1.00, [(1.0, 1.00, 0.300), (4.0, 0.18, 0.045), (10.0, 0.05, 0.012)]),  # do6
]
ATTAQUE = 0.005          # s, montée en sinus carré (pas de clic, attaque nette)
FONDU_DEBUT, FONDU_FIN = 0.860, 0.930   # s, fondu final en cosinus, silence ensuite


def enveloppe_attaque(t):
    if t < 0:
        return 0.0
    if t >= ATTAQUE:
        return 1.0
    return math.sin(0.5 * math.pi * t / ATTAQUE) ** 2


def fondu_final(t):
    if t <= FONDU_DEBUT:
        return 1.0
    if t >= FONDU_FIN:
        return 0.0
    x = (t - FONDU_DEBUT) / (FONDU_FIN - FONDU_DEBUT)
    return 0.5 * (1 + math.cos(math.pi * x))


def synthese():
    n = int(round(DUREE * SR))
    s = [0.0] * n
    for f0, debut, gain, partiels in NOTES:
        i0 = int(round(debut * SR))
        for i in range(i0, n):
            t = (i - i0) / SR
            a = enveloppe_attaque(t)
            v = 0.0
            for rapport, amp, tau in partiels:
                v += amp * math.exp(-t / tau) * math.sin(2 * math.pi * f0 * rapport * t)
            s[i] += gain * a * v
    s = [x * fondu_final(i / SR) for i, x in enumerate(s)]
    crete = max(abs(x) for x in s)
    cible = 10 ** (CRETE_DBFS / 20)
    return [x * cible / crete for x in s]


def main():
    sortie = sys.argv[1] if len(sys.argv) > 1 else "releve_garde.wav"
    s = synthese()
    with wave.open(sortie, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(b"".join(struct.pack("<h", int(round(x * 32767))) for x in s))
    crete = max(abs(x) for x in s)
    rms = math.sqrt(sum(x * x for x in s) / len(s))
    print(f"{sortie} : {len(s) / SR:.3f} s, crête {20 * math.log10(crete):.2f} dBFS, "
          f"RMS {20 * math.log10(rms):.1f} dBFS")


if __name__ == "__main__":
    main()
