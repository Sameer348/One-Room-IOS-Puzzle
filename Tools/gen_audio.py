#!/usr/bin/env python3
"""Synthesises every sound in One Room from scratch (no samples, no third-party audio).

Usage: python3 Tools/gen_audio.py OneRoom/Resources/Audio
Writes short 16-bit mono WAV effects plus a loopable ambience (converted to AAC .m4a
with macOS `afconvert` when available).
"""
import math
import os
import random
import struct
import subprocess
import sys
import wave

SR = 22050
OUT = sys.argv[1] if len(sys.argv) > 1 else "OneRoom/Resources/Audio"
os.makedirs(OUT, exist_ok=True)
rng = random.Random(7)


def silence(sec):
    return [0.0] * int(SR * sec)


def env_exp(n, decay):
    return [math.exp(-i / (SR * decay)) for i in range(n)]


def sine(freq, sec, amp=1.0, decay=None, phase=0.0):
    n = int(SR * sec)
    out = []
    for i in range(n):
        t = i / SR
        a = amp * (math.exp(-t / decay) if decay else 1.0)
        out.append(a * math.sin(2 * math.pi * freq * t + phase))
    return out


def noise(sec, amp=1.0):
    return [amp * (rng.random() * 2 - 1) for _ in range(int(SR * sec))]


def lowpass(x, cutoff):
    rc = 1.0 / (2 * math.pi * cutoff)
    a = (1 / SR) / (rc + 1 / SR)
    y, prev = [], 0.0
    for v in x:
        prev = prev + a * (v - prev)
        y.append(prev)
    return y


def highpass(x, cutoff):
    lp = lowpass(x, cutoff)
    return [a - b for a, b in zip(x, lp)]


def bandpass(x, lo, hi):
    return lowpass(highpass(x, lo), hi)


def mix(*tracks, at=None):
    at = at or [0.0] * len(tracks)
    n = max(int(SR * o) + len(t) for t, o in zip(tracks, at))
    out = [0.0] * n
    for t, o in zip(tracks, at):
        s = int(SR * o)
        for i, v in enumerate(t):
            out[s + i] += v
    return out


def gain(x, g):
    return [v * g for v in x]


def shape(x, attack=0.005, release=0.05):
    n = len(x)
    a, r = int(SR * attack), int(SR * release)
    out = list(x)
    for i in range(min(a, n)):
        out[i] *= i / max(1, a)
    for i in range(min(r, n)):
        out[n - 1 - i] *= i / max(1, r)
    return out


def normalize(x, peak=0.85):
    m = max(1e-9, max(abs(v) for v in x))
    return [v * peak / m for v in x]


def write(name, x, peak=0.85):
    x = normalize(x, peak)
    path = os.path.join(OUT, name + ".wav")
    with wave.open(path, "w") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(b"".join(struct.pack("<h", int(max(-1, min(1, v)) * 32767)) for v in x))
    return path


def click_tone(freq=2200, sec=0.04, nz=0.4):
    t = sine(freq, sec, 0.6, decay=0.008)
    n = [v * e for v, e in zip(highpass(noise(sec, nz), 1500), env_exp(int(SR * sec), 0.004))]
    return mix(t, n)


def bell(freq, sec, amp=1.0):
    partials = [(1, 1.0), (2.0, 0.5), (2.76, 0.35), (5.4, 0.18), (8.9, 0.08)]
    out = None
    for ratio, a in partials:
        tone = sine(freq * ratio, sec, amp * a, decay=sec / (1.5 + ratio * 0.6))
        out = tone if out is None else [p + q for p, q in zip(out, tone)]
    return shape(out, 0.004, 0.1)


def wood_knock(freq=180, sec=0.18):
    body = mix(sine(freq, sec, 1.0, decay=0.035), sine(freq * 2.3, sec, 0.4, decay=0.02))
    hit = [v * e for v, e in zip(lowpass(noise(sec, 0.8), 2500), env_exp(int(SR * sec), 0.006))]
    return shape(mix(body, hit), 0.001, 0.03)


def metal_clunk(sec=0.35):
    low = sine(85, sec, 1.0, decay=0.06)
    mid = mix(sine(640, sec, 0.35, decay=0.04), sine(1130, sec, 0.25, decay=0.03))
    hit = [v * e for v, e in zip(noise(sec, 0.7), env_exp(int(SR * sec), 0.008))]
    return shape(mix(low, mid, lowpass(hit, 3000)), 0.001, 0.05)


def slide(sec, lo=300, hi=1600, amp=0.6):
    n = int(SR * sec)
    nz = bandpass(noise(sec, 1.0), lo, hi)
    out = []
    for i in range(n):
        t = i / n
        e = math.sin(math.pi * min(1, t * 1.1)) ** 0.7
        jitter = 0.75 + 0.25 * math.sin(i / SR * 2 * math.pi * 23)
        out.append(nz[i] * e * jitter * amp)
    return out


def creak(sec=2.6):
    n = int(SR * sec)
    out, ph = [], 0.0
    for i in range(n):
        t = i / SR
        f = 120 + 60 * math.sin(t * 1.7) + 25 * math.sin(t * 7.3) + 10 * rng.random()
        ph += 2 * math.pi * f / SR
        saw = (ph / math.pi) % 2 - 1
        stick = 0.55 + 0.45 * max(0, math.sin(t * 2 * math.pi * 11 + math.sin(t * 3)))
        e = math.sin(math.pi * min(1, t / sec)) ** 0.6
        out.append(saw * stick * e * 0.5)
    out = bandpass(out, 200, 1800)
    air = [v * math.sin(math.pi * i / n) for i, v in enumerate(lowpass(noise(sec, 0.5), 600))]
    return mix(out, air)


# --- Effects -----------------------------------------------------------------
write("click", shape(click_tone(1900, 0.05), 0.001, 0.01), 0.6)
write("interact", wood_knock(210, 0.2), 0.7)
write("paper", shape([v * math.sin(math.pi * i / int(SR * 0.35)) ** 2 for i, v in enumerate(bandpass(noise(0.35, 1), 1200, 6000))], 0.01, 0.05), 0.55)
write("locked", mix(metal_clunk(0.2), wood_knock(150, 0.2), click_tone(1400, 0.05), at=[0, 0.07, 0.14]), 0.75)
write("drawer_open", mix(click_tone(2600, 0.05), click_tone(2000, 0.05), slide(0.7, 200, 1200), wood_knock(140, 0.25), at=[0, 0.08, 0.18, 0.85]), 0.8)
write("key_pickup", mix(bell(1568, 0.6, 0.6), bell(2093, 0.7, 0.5), [v for v in highpass(noise(0.12, 0.3), 4000)], bell(2637, 0.9, 0.4), at=[0, 0.07, 0, 0.16]), 0.75)
write("box_unlock", mix(click_tone(2400, 0.06), click_tone(1700, 0.06), metal_clunk(0.25), creak(0.6), at=[0, 0.12, 0.2, 0.35]), 0.8)
write("keypad", shape(mix(sine(1320, 0.09, 0.8), sine(2640, 0.09, 0.15)), 0.003, 0.03), 0.5)
write("keypad_error", mix(shape(sine(220, 0.14, 0.9), 0.003, 0.03), shape(sine(185, 0.2, 0.9), 0.003, 0.05), at=[0, 0.17]), 0.6)
write("success", mix(bell(784, 0.5, 0.6), bell(1175, 0.8, 0.6), at=[0, 0.12]), 0.7)
write("door_unlock", mix(click_tone(2000, 0.05), metal_clunk(0.4), click_tone(1500, 0.06), at=[0, 0.05, 0.35]), 0.85)
write("door_open", mix(creak(2.6), slide(2.4, 80, 500, 0.4), at=[0, 0.1]), 0.75)

# Completion: warm rising arpeggio over a soft pad.
notes = [523.25, 659.25, 783.99, 1046.5, 1318.5]
arp = mix(*[bell(f, 2.2, 0.6) for f in notes], at=[i * 0.14 for i in range(len(notes))])
pad = mix(*[shape(sine(f, 3.0, 0.25, decay=1.6), 0.3, 1.0) for f in (261.63, 329.63, 392.0)])
write("complete", mix(arp, pad), 0.8)

# --- Ambience (loopable) --------------------------------------------------------
# All tones complete whole cycles over the loop length so the loop is seamless.
LOOP = 24.0
n = int(SR * LOOP)
amb = [0.0] * n
chord = [(55.0, 0.30), (82.5, 0.18), (110.0, 0.16), (130.8125, 0.08), (164.8125, 0.06), (220.0, 0.04)]
for f, a in chord:
    f = round(f * LOOP) / LOOP  # snap to an integer number of cycles
    lfo_f = (1 + int(a * 10) % 3) / LOOP
    for i in range(n):
        t = i / SR
        amb[i] += a * (0.65 + 0.35 * math.sin(2 * math.pi * lfo_f * t)) * math.sin(2 * math.pi * f * t)
# Soft room air: filtered noise, crossfaded over the loop seam.
air = lowpass(lowpass(noise(LOOP + 2, 1.0), 400), 300)
fade = int(SR * 2)
air_loop = air[:n]
for i in range(fade):
    w = i / fade
    air_loop[i] = air_loop[i] * w + air[n + i] * (1 - w)
amb = [a + 0.5 * b for a, b in zip(amb, air_loop)]
# A faint, slow clock tick every 2 seconds (fits the loop exactly).
tick = gain(wood_knock(900, 0.05), 0.05)
for k in range(int(LOOP / 2)):
    s = int(SR * (k * 2 + 0.5))
    for i, v in enumerate(tick):
        if s + i < n:
            amb[s + i] += v
path = write("ambience", amb, 0.55)
m4a = os.path.join(OUT, "ambience.m4a")
try:
    subprocess.run(["afconvert", "-f", "m4af", "-d", "aac", path, m4a], check=True)
    os.remove(path)
    print("wrote", m4a)
except Exception as e:  # pragma: no cover
    print("afconvert unavailable, keeping WAV:", e)
print("done")
