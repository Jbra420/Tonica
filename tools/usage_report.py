"""Retention report from the files testers send with "Compartir mis datos".

Each file is the JSON that `UsageSummary.toJson()` writes in the app
(format "tonica-usage-1"); the Dart model defines the format, this tool only
reads it. Put the files in a folder and run:

    python tools/usage_report.py path/to/folder

It prints day-2 and day-7 retention (Phase 1 goal: 50 % and 30 %), how
often the mic needed "La toqué bien", and accuracy per exercise.
"""

from __future__ import annotations

import json
import sys
from dataclasses import dataclass
from pathlib import Path

FORMAT = "tonica-usage-1"


@dataclass
class Report:
    testers: int
    day2_eligible: int
    day2_returned: int
    day7_eligible: int
    day7_returned: int
    answers_by_exercise: dict[str, int]
    correct_by_exercise: dict[str, int]
    mic_answers: int
    trusted_answers: int

    @staticmethod
    def rate(part: int, whole: int) -> float | None:
        return part / whole if whole else None


def load_summaries(folder: Path) -> list[dict]:
    summaries = []
    for path in sorted(folder.glob("*.json")):
        data = json.loads(path.read_text(encoding="utf-8"))
        if data.get("format") != FORMAT:
            raise ValueError(f"{path.name}: not a {FORMAT} file")
        summaries.append(data)
    return summaries


def build_report(summaries: list[dict]) -> Report:
    report = Report(len(summaries), 0, 0, 0, 0, {}, {}, 0, 0)
    for s in summaries:
        days = set(s["activeDays"])
        # Day 2 retention: came back on the day after the first (day 1).
        # Only testers who have had that day count.
        if s["daysSinceFirstPlay"] >= 1:
            report.day2_eligible += 1
            report.day2_returned += 1 in days
        # Day 7 retention: played on day 7 or later.
        if s["daysSinceFirstPlay"] >= 7:
            report.day7_eligible += 1
            report.day7_returned += any(d >= 7 for d in days)
        for e in s["exercises"]:
            exercise_id = e["exerciseId"]
            report.answers_by_exercise[exercise_id] = (
                report.answers_by_exercise.get(exercise_id, 0) + e["answers"]
            )
            report.correct_by_exercise[exercise_id] = (
                report.correct_by_exercise.get(exercise_id, 0) + e["correct"]
            )
            report.mic_answers += e["micAnswers"]
            report.trusted_answers += e["trusted"]
    return report


def _percent(value: float | None) -> str:
    return "n/a" if value is None else f"{value:.0%}"


def format_report(r: Report) -> str:
    lines = [
        f"Testers: {r.testers}",
        f"Day-2 retention: {_percent(r.rate(r.day2_returned, r.day2_eligible))}"
        f" ({r.day2_returned}/{r.day2_eligible}, goal 50%)",
        f"Day-7 retention: {_percent(r.rate(r.day7_returned, r.day7_eligible))}"
        f" ({r.day7_returned}/{r.day7_eligible}, goal 30%)",
        f"Mic answers marked 'La toqué bien': "
        f"{_percent(r.rate(r.trusted_answers, r.mic_answers))}"
        f" ({r.trusted_answers}/{r.mic_answers})",
    ]
    for exercise_id in sorted(r.answers_by_exercise):
        answers = r.answers_by_exercise[exercise_id]
        correct = r.correct_by_exercise[exercise_id]
        lines.append(f"  {exercise_id}: {_percent(r.rate(correct, answers))} right ({answers} answers)")
    return "\n".join(lines)


def main(argv: list[str]) -> int:
    if len(argv) != 2:
        print(__doc__)
        return 2
    print(format_report(build_report(load_summaries(Path(argv[1])))))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
