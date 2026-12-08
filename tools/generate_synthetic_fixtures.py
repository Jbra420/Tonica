"""Writes the synthetic benchmark files to fixtures/audio/ (16-bit mono WAV + JSON).

Run: python tools/generate_synthetic_fixtures.py
Then: flutter test test/content  (content check) and flutter test test/core/audio
"""

from __future__ import annotations

import json
import wave
from pathlib import Path

import numpy as np

SAMPLE_RATE = 48_000
FIXTURES_DIR = Path(__file__).resolve().parent.parent / "fixtures" / "audio"


def midi_to_frequency_hz(midi: float) -> float:
    return 440.0 * 2 ** ((midi - 69) / 12)


def make_tone(
    frequency_hz: float,
    duration_s: float,
    harmonic_count: int,
    decay_per_s: float,
    inharmonicity: float = 0.0,
) -> np.ndarray:
    time = np.arange(int(duration_s * SAMPLE_RATE)) / SAMPLE_RATE
    signal = np.zeros_like(time)
    for harmonic in range(1, harmonic_count + 1):
        stretch = np.sqrt(1 + inharmonicity * harmonic**2)
        signal += np.sin(2 * np.pi * frequency_hz * harmonic * stretch * time) / harmonic
    attack = np.minimum(1.0, time / 0.01)
    envelope = attack * np.exp(-decay_per_s * time)
    return signal / np.max(np.abs(signal)) * envelope


def write_fixture(name: str, signal: np.ndarray, expected: dict) -> None:
    FIXTURES_DIR.mkdir(parents=True, exist_ok=True)
    pcm = np.clip(signal, -1, 1)
    with wave.open(str(FIXTURES_DIR / f"{name}.wav"), "wb") as file:
        file.setnchannels(1)
        file.setsampwidth(2)
        file.setframerate(SAMPLE_RATE)
        file.writeframes((pcm * 32767).astype("<i2").tobytes())
    (FIXTURES_DIR / f"{name}.json").write_text(json.dumps(expected, indent=2) + "\n")


def main() -> None:
    rng = np.random.default_rng(seed=20261207)

    write_fixture(
        "synthetic-sine-a4",
        0.5 * make_tone(440.0, 1.5, harmonic_count=1, decay_per_s=0.0),
        {
            "description": "Pure sine at A4 (440 Hz).",
            "expectedMidi": 69,
            "expectedOffsetCents": 0,
            "isSynthetic": True,
        },
    )

    write_fixture(
        "synthetic-guitar-low-e-flat",
        0.6 * make_tone(midi_to_frequency_hz(40 - 0.2), 2.0, harmonic_count=10, decay_per_s=1.2),
        {
            "description": "Guitar-like low E (string 6) tuned 20 cents flat.",
            "expectedMidi": 40,
            "expectedOffsetCents": -20,
            "isSynthetic": True,
        },
    )

    piano = 0.5 * make_tone(
        midi_to_frequency_hz(60 + 0.12), 1.5, harmonic_count=8, decay_per_s=1.5, inharmonicity=0.0001
    )
    noise = rng.normal(0, 0.01, len(piano))  # about -40 dBFS of background noise
    write_fixture(
        "synthetic-piano-c4-noisy",
        piano + noise,
        {
            "description": "Piano-like C4, 12 cents sharp, slight inharmonicity and background noise.",
            "expectedMidi": 60,
            "expectedOffsetCents": 12,
            "isSynthetic": True,
        },
    )
    print(f"Wrote 3 fixtures to {FIXTURES_DIR}")


if __name__ == "__main__":
    main()
