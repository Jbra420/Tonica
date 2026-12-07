"""Benchmark of the note detector on fixtures/audio/*.wav.

Each `name.wav` needs a `name.json` with `expectedMidi` and optional
`expectedOffsetCents` (default 0). For every file the script runs the same
pipeline as the app (see pitch_tracker.py) and reports:

- hit rate: % of published notes with the expected midi number;
- cents error: median deviation between measured and expected cents.

A file passes with hit rate >= 95% and |median cents error| <= 5 (CLAUDE.md goals).

Run: python tools/evaluate_detection.py [--fixtures DIR] [--json]
"""

from __future__ import annotations

import argparse
import json
import sys
from dataclasses import asdict, dataclass
from pathlib import Path

import librosa
import numpy as np

from pitch_tracker import track_notes

DEFAULT_FIXTURES_DIR = Path(__file__).resolve().parent.parent / "fixtures" / "audio"
MIN_HIT_RATE = 0.95
MAX_CENTS_ERROR = 5.0


@dataclass(frozen=True)
class FileResult:
    name: str
    expected_midi: int
    detection_count: int
    hit_rate: float
    median_cents_error: float | None
    max_abs_cents_error: float | None
    is_passing: bool


def evaluate_file(wav_path: Path) -> FileResult:
    expected = json.loads(wav_path.with_suffix(".json").read_text())
    expected_midi = int(expected["expectedMidi"])
    expected_cents = float(expected.get("expectedOffsetCents", 0))
    samples, sample_rate = librosa.load(wav_path, sr=None, mono=True)
    detections = track_notes(samples.astype(np.float64), float(sample_rate))

    hits = [d for d in detections if d.midi == expected_midi]
    hit_rate = len(hits) / len(detections) if detections else 0.0
    cents_errors = [d.offset_cents - expected_cents for d in hits]
    median_error = float(np.median(cents_errors)) if cents_errors else None
    max_error = float(np.max(np.abs(cents_errors))) if cents_errors else None
    is_passing = (
        hit_rate >= MIN_HIT_RATE
        and median_error is not None
        and abs(median_error) <= MAX_CENTS_ERROR
    )
    return FileResult(
        name=wav_path.stem,
        expected_midi=expected_midi,
        detection_count=len(detections),
        hit_rate=hit_rate,
        median_cents_error=median_error,
        max_abs_cents_error=max_error,
        is_passing=is_passing,
    )


def evaluate_directory(fixtures_dir: Path) -> list[FileResult]:
    return [evaluate_file(path) for path in sorted(fixtures_dir.glob("*.wav"))]


def format_report(results: list[FileResult]) -> str:
    lines = [f"{'file':40} {'notes':>6} {'hit %':>7} {'median ¢':>9} {'max |¢|':>8}  result"]
    for r in results:
        median = f"{r.median_cents_error:+.2f}" if r.median_cents_error is not None else "-"
        maximum = f"{r.max_abs_cents_error:.2f}" if r.max_abs_cents_error is not None else "-"
        verdict = "PASS" if r.is_passing else "FAIL"
        lines.append(
            f"{r.name:40} {r.detection_count:6d} {r.hit_rate * 100:6.1f}% {median:>9} {maximum:>8}  {verdict}"
        )
    passing = sum(r.is_passing for r in results)
    total_hit_rate = np.mean([r.hit_rate for r in results]) * 100 if results else 0.0
    lines.append(f"\n{passing}/{len(results)} files pass; average hit rate {total_hit_rate:.1f}%")
    return "\n".join(lines)


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--fixtures", type=Path, default=DEFAULT_FIXTURES_DIR)
    parser.add_argument("--json", action="store_true", help="print results as JSON")
    args = parser.parse_args(argv)

    results = evaluate_directory(args.fixtures)
    if not results:
        print(f"No .wav files in {args.fixtures}", file=sys.stderr)
        return 1
    if args.json:
        print(json.dumps([asdict(r) for r in results], indent=2))
    else:
        print(format_report(results))
    return 0 if all(r.is_passing for r in results) else 1


if __name__ == "__main__":
    sys.exit(main())
