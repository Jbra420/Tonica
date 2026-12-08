"""Turns a real recording of ONE note into a benchmark fixture.

The detection test (test/core/audio/detection_fixtures_test.dart) needs a
mono 16-bit WAV with a single note and a JSON with the expected note. This
script does that from whatever the phone or computer recorded:

    python tools/import_recording.py grabacion.wav --note E2 --instrument guitar
    python tools/import_recording.py nota.m4a --note Do4 --instrument piano --label ruido

- Any WAV (16/24/32-bit, mono or stereo) works. Other formats (.m4a, .mp3…)
  need ffmpeg installed (`brew install ffmpeg`).
- Note names: E2, C#4, Bb3 or Spanish Mi2, Do#4, Sib3 (octave 4 = middle C).
- The silence before and after the note is cut, and at most 3 s are kept.
- Writes fixtures/audio/real-<instrument>-<note>[-<label>].wav and .json.

Then run: flutter test test/core/audio && python tools/evaluate_detection.py
"""

from __future__ import annotations

import argparse
import json
import re
import shutil
import subprocess
import sys
import tempfile
import wave
from pathlib import Path

import numpy as np

FIXTURES_DIR = Path(__file__).resolve().parent.parent / "fixtures" / "audio"
MAX_SECONDS = 3.0
SILENCE_DB = -40.0
MARGIN_SECONDS = 0.05

_PITCH_CLASSES = {
    "c": 0, "do": 0, "d": 2, "re": 2, "e": 4, "mi": 4, "f": 5, "fa": 5,
    "g": 7, "sol": 7, "a": 9, "la": 9, "b": 11, "si": 11,
}  # fmt: skip


def note_to_midi(name: str) -> int:
    """'E2' -> 40, 'C#4' -> 61, 'Sib3' -> 58, 'Do4' -> 60."""
    match = re.fullmatch(r"([A-Za-z]+?)([#b]?)(-?\d)", name.strip())
    if not match or match.group(1).lower() not in _PITCH_CLASSES:
        raise ValueError(f"not a note name: {name!r} (try E2, C#4, Sib3, Do4)")
    letter, accidental, octave = match.groups()
    shift = {"#": 1, "b": -1, "": 0}[accidental]
    midi = (int(octave) + 1) * 12 + _PITCH_CLASSES[letter.lower()] + shift
    if not 0 <= midi <= 127:
        raise ValueError(f"note out of MIDI range: {name!r}")
    return midi


def read_wav(path: Path) -> tuple[np.ndarray, int]:
    """Samples as float in [-1, 1], mono, and the sample rate."""
    with wave.open(str(path), "rb") as w:
        channels, width, rate = w.getnchannels(), w.getsampwidth(), w.getframerate()
        raw = w.readframes(w.getnframes())
    if width == 2:
        data = np.frombuffer(raw, dtype="<i2").astype(np.float64) / 32768
    elif width == 3:
        bytes_ = np.frombuffer(raw, dtype=np.uint8).reshape(-1, 3)
        ints = bytes_[:, 0].astype(np.int32) | (bytes_[:, 1].astype(np.int32) << 8) | (bytes_[:, 2].astype(np.int32) << 16)
        ints = np.where(ints >= 1 << 23, ints - (1 << 24), ints)
        data = ints.astype(np.float64) / (1 << 23)
    elif width == 4:
        data = np.frombuffer(raw, dtype="<i4").astype(np.float64) / 2**31
    else:
        raise ValueError(f"{path.name}: unsupported sample width {width * 8} bits")
    return data.reshape(-1, channels).mean(axis=1), rate


def to_wav_with_ffmpeg(source: Path, folder: Path) -> Path:
    if shutil.which("ffmpeg") is None:
        raise RuntimeError(f"{source.name} is not a WAV: install ffmpeg (brew install ffmpeg) or export it as WAV")
    target = folder / "converted.wav"
    subprocess.run(
        ["ffmpeg", "-loglevel", "error", "-y", "-i", str(source), "-ac", "1", "-sample_fmt", "s16", str(target)],
        check=True,
    )
    return target


def trim(samples: np.ndarray, rate: int) -> np.ndarray:
    """Cuts the silence around the note and keeps at most MAX_SECONDS."""
    peak = float(np.max(np.abs(samples))) if samples.size else 0.0
    if peak == 0:
        raise ValueError("the recording is silent")
    loud = np.flatnonzero(np.abs(samples) >= peak * 10 ** (SILENCE_DB / 20))
    margin = int(MARGIN_SECONDS * rate)
    start = max(0, loud[0] - margin)
    end = min(len(samples), loud[-1] + margin, start + int(MAX_SECONDS * rate))
    return samples[start:end]


def write_fixture(samples: np.ndarray, rate: int, stem: str, expected: dict, folder: Path) -> Path:
    folder.mkdir(parents=True, exist_ok=True)
    pcm = np.clip(np.round(samples * 32767), -32768, 32767).astype("<i2")
    wav_path = folder / f"{stem}.wav"
    with wave.open(str(wav_path), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(rate)
        w.writeframes(pcm.tobytes())
    (folder / f"{stem}.json").write_text(json.dumps(expected, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    return wav_path


def import_recording(
    source: Path,
    note: str,
    instrument: str,
    label: str | None = None,
    cents: float = 0.0,
    folder: Path = FIXTURES_DIR,
) -> Path:
    midi = note_to_midi(note)
    with tempfile.TemporaryDirectory() as tmp:
        wav = source if source.suffix.lower() == ".wav" else to_wav_with_ffmpeg(source, Path(tmp))
        samples, rate = read_wav(wav)
    stem = "-".join(["real", instrument, note.lower().replace("#", "s"), *([label] if label else [])])
    expected = {
        "description": f"Real {instrument} recording of {note}" + (f" ({label})" if label else ""),
        "expectedMidi": midi,
        **({"expectedOffsetCents": cents} if cents else {}),
        "isSynthetic": False,
    }
    return write_fixture(trim(samples, rate), rate, stem, expected, folder)


def main(argv: list[str]) -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("source", type=Path)
    parser.add_argument("--note", required=True, help="E2, C#4, Sib3, Do4…")
    parser.add_argument("--instrument", required=True, choices=["guitar", "piano", "voice"])
    parser.add_argument("--label", help="extra tag for the file name, e.g. ruido")
    parser.add_argument("--cents", type=float, default=0.0, help="if the note is knowingly out of tune")
    args = parser.parse_args(argv[1:])
    path = import_recording(args.source, args.note, args.instrument, args.label, args.cents)
    print(f"Wrote {path} and {path.with_suffix('.json').name}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
