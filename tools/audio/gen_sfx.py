#!/usr/bin/env python3
"""
Procedural 16-bit retro SFX & short looping BGM generator (pure Python stdlib).
Outputs crisp WAV files to game/assets/audio/{sfx,bgm}/.
"""

import math
import random
import struct
import wave
from pathlib import Path

SR = 22050


def write_wav(path: Path, samples: list[float]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(SR)
        buf = bytearray()
        for s in samples:
            val = max(-1.0, min(1.0, s))
            buf.extend(struct.pack("<h", int(val * 32767)))
        wf.writeframes(bytes(buf))


def sq(phase: float, duty: float = 0.5) -> float:
    return 1.0 if (phase % 1.0) < duty else -1.0


def tri(phase: float) -> float:
    p = phase % 1.0
    return 4.0 * abs(p - 0.5) - 1.0


def gen_hit() -> list[float]:
    n = int(SR * 0.14)
    rng = random.Random(7)
    out = []
    for i in range(n):
        t = i / SR
        env = (1.0 - i / n) ** 1.8
        freq = 160.0 * (1.0 - 0.7 * (i / n))
        s = 0.65 * sq(t * freq) + 0.35 * rng.uniform(-1.0, 1.0)
        out.append(s * env * 0.55)
    return out


def gen_weak() -> list[float]:
    # Bright Persona-style 3-note rising arpeggio chime
    notes = [587.33, 880.0, 1174.66]
    seg = int(SR * 0.07)
    out = []
    for f in notes:
        for i in range(seg):
            t = i / SR
            env = (1.0 - i / seg) ** 0.7
            out.append(sq(t * f, 0.25) * env * 0.45)
    return out


def gen_keroyokan() -> list[float]:
    # Dramatic multi-hit rumble + victory burst
    n = int(SR * 0.42)
    rng = random.Random(42)
    out = []
    for i in range(n):
        t = i / SR
        pulse = 1.0 if int(t * 18) % 2 == 0 else 0.4
        env = (1.0 - i / n) ** 0.8
        freq = 220.0 + 380.0 * (i / n)
        s = (0.5 * sq(t * freq, 0.25) + 0.5 * rng.uniform(-1.0, 1.0)) * pulse
        out.append(s * env * 0.55)
    return out


def gen_bell_sayur() -> list[float]:
    # Iconic "TING-TONG!" morning vegetable vendor bell
    out = []
    for freq, dur in ((1046.5, 0.16), (783.99, 0.24)):
        n = int(SR * dur)
        for i in range(n):
            t = i / SR
            env = math.exp(-t * 9.0)
            s = math.sin(2.0 * math.pi * freq * t) + 0.35 * math.sin(2.0 * math.pi * freq * 2.02 * t)
            out.append(s * env * 0.45)
    return out


def gen_blip() -> list[float]:
    n = int(SR * 0.035)
    return [sq((i / SR) * 520.0, 0.25) * (1.0 - i / n) * 0.28 for i in range(n)]


def gen_ui() -> list[float]:
    n = int(SR * 0.05)
    return [tri((i / SR) * (660.0 + 220.0 * (i / n))) * (1.0 - i / n) * 0.35 for i in range(n)]


def gen_bgm_loop(melody: list[float], bass: list[float], step_sec: float, vol: float = 0.22) -> list[float]:
    step_n = int(SR * step_sec)
    out = []
    for idx, m_freq in enumerate(melody):
        b_freq = bass[idx % len(bass)]
        for i in range(step_n):
            t = i / SR
            env = 0.85 if i < step_n * 0.82 else 0.25
            s = 0.0
            if m_freq > 0:
                s += 0.55 * sq(t * m_freq, 0.25) * env
            if b_freq > 0:
                s += 0.45 * tri(t * b_freq)
            out.append(s * vol)
    return out


def main() -> None:
    root = Path(__file__).resolve().parents[2] / "game" / "assets" / "audio"
    sfx = root / "sfx"
    bgm = root / "bgm"

    write_wav(sfx / "sfx_hit.wav", gen_hit())
    write_wav(sfx / "sfx_weak.wav", gen_weak())
    write_wav(sfx / "sfx_keroyokan.wav", gen_keroyokan())
    write_wav(sfx / "sfx_bell_sayur.wav", gen_bell_sayur())
    write_wav(sfx / "sfx_blip.wav", gen_blip())
    write_wav(sfx / "sfx_ui.wav", gen_ui())

    # Relaxed cozy Kontrakan chiptune loop (C major / pentatonic)
    kontrakan_mel = [523.25, 0, 659.25, 587.33, 523.25, 392.0, 440.0, 0,
                     587.33, 659.25, 783.99, 659.25, 587.33, 0, 523.25, 0]
    kontrakan_bass = [130.81, 130.81, 196.0, 196.0, 174.61, 174.61, 146.83, 196.0]
    write_wav(bgm / "bgm_kontrakan.wav", gen_bgm_loop(kontrakan_mel, kontrakan_bass, 0.22, 0.16))

    # Energetic JRPG Battle chiptune loop (A minor driving rhythm)
    battle_mel = [440.0, 523.25, 659.25, 587.33, 523.25, 440.0, 392.0, 440.0,
                  523.25, 659.25, 783.99, 659.25, 880.0, 783.99, 659.25, 587.33]
    battle_bass = [110.0, 110.0, 130.81, 146.83, 110.0, 110.0, 98.0, 130.81]
    write_wav(bgm / "bgm_battle.wav", gen_bgm_loop(battle_mel, battle_bass, 0.14, 0.18))
    print("Generated 6 SFX + 2 BGM WAV files.")


if __name__ == "__main__":
    main()
