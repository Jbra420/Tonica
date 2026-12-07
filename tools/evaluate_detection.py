"""Benchmark of the note detector on fixtures/audio/.

The detector lives in Dart (lib/core/audio). Running `flutter test`
writes `name.detected.json` next to each `name.wav` with every pitch
reading the app would see. This script compares them with `name.json`
(`expectedMidi`, optional `expectedOffsetCents`) and reports:

- hit rate: % of readings with the expected MIDI note;
- cents error: median deviation from the expected cents.

A file passes with hit rate >= 95 % and |median cents error| <= 5
(CLAUDE.md goals). Exit code 1 if any file fails.

Run: flutter test test/core/audio && python tools/evaluate_detection.py
"""

from __future__ import annotations

import argparse
import json
import statistics
import sys
from dataclasses import asdict, dataclass
from pathlib import Path

DEFAULT_FIXTURES_DIR = Path(__file__).resolve().parent.parent / "fixtures" / "audio"
MIN_HIT_RATE = 0.95
MAX_CENTS_ERROR = 5.0


@dataclass(frozen=True)
class FileResult:
    name: str
    expected_midi: int
    reading_count: int
    hit_rate: float
    median_cents_error: float | None
    max_abs_cents_error: float | None
    is_passing: bool


def evaluate(name: str, expected: dict, detected: dict) -> FileResult:
    expected_midi = int(expected["expectedMidi"])
    expected_cents = float(expected.get("expectedOffsetCents", 0))
    readings = detected["readings"]
    hits = [r for r in readings if r["midi"] == expected_midi]
    hit_rate = len(hits) / len(readings) if readings else 0.0
    errors = [r["offsetCents"] - expected_cents for r in hits]
    median_error = statistics.median(errors) if errors else None
    max_error = max(abs(e) for e in errors) if errors else None
    return FileResult(
        name=name,
        expected_midi=expected_midi,
        reading_count=len(readings),
        hit_rate=hit_rate,
        median_cents_error=median_error,
        max_abs_cents_error=max_error,
        is_passing=hit_rate >= MIN_HIT_RATE
        and median_error is not None
        and abs(median_error) <= MAX_CENTS_ERROR,
    )


def evaluate_directory(fixtures_dir: Path) -> list[FileResult]:
    results = []
    for wav in sorted(fixtures_dir.glob("*.wav")):
        detected_path = wav.with_suffix(".detected.json")
        if not detected_path.exists():
            raise FileNotFoundError(f"{detected_path.name} missing: run flutter test first")
        results.append(
            evaluate(
                wav.stem,
                json.loads(wav.with_suffix(".json").read_text()),
                json.loads(detected_path.read_text()),
            )
        )
    return results


def format_report(results: list[FileResult]) -> str:
    lines = [f"{'file':36} {'reads':>6} {'hit %':>7} {'median ¢':>9} {'max |¢|':>8}  result"]
    for r in results:
        median = f"{r.median_cents_error:+.2f}" if r.median_cents_error is not None else "-"
        maximum = f"{r.max_abs_cents_error:.2f}" if r.max_abs_cents_error is not None else "-"
        verdict = "PASS" if r.is_passing else "FAIL"
        lines.append(
            f"{r.name:36} {r.reading_count:6d} {r.hit_rate * 100:6.1f}% {median:>9} {maximum:>8}  {verdict}"
        )
    passing = sum(r.is_passing for r in results)
    average = statistics.mean(r.hit_rate for r in results) * 100 if results else 0.0
    lines.append(f"\n{passing}/{len(results)} files pass; average hit rate {average:.1f}%")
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
    print(json.dumps([asdict(r) for r in results], indent=2) if args.json else format_report(results))
    return 0 if all(r.is_passing for r in results) else 1


if __name__ == "__main__":
    sys.exit(main())
