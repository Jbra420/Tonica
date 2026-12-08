import json

import pytest

from usage_report import build_report, format_report, load_summaries


def summary(active_days, days_since, exercises=()):
    return {
        "format": "tonica-usage-1",
        "instrument": "guitar",
        "level": "beginner",
        "activeDays": active_days,
        "daysSinceFirstPlay": days_since,
        "dayStreak": 1,
        "hasReminder": False,
        "exercises": list(exercises),
    }


def usage(exercise_id, answers, correct, trusted=0, mic=0):
    return {
        "exerciseId": exercise_id,
        "answers": answers,
        "correct": correct,
        "trusted": trusted,
        "micAnswers": mic,
        "medianResponseMs": 800,
    }


def test_retention_counts_only_testers_who_had_the_day():
    report = build_report(
        [
            summary([0, 1, 8], 9),  # back on day 1 and after day 7
            summary([0], 3),  # did not come back
            summary([0], 0),  # started today: not counted yet
        ]
    )
    assert (report.day2_returned, report.day2_eligible) == (1, 2)
    assert (report.day7_returned, report.day7_eligible) == (1, 1)


def test_mic_trust_rate_and_accuracy():
    report = build_report(
        [
            summary([0], 1, [usage("ear.note-catch", 10, 8, trusted=2, mic=10)]),
            summary([0], 1, [usage("ear.note-catch", 10, 6, mic=10)]),
        ]
    )
    text = format_report(report)
    assert "(2/20)" in text
    assert "ear.note-catch: 70% right (20 answers)" in text


def test_load_rejects_other_files(tmp_path):
    (tmp_path / "a.json").write_text(json.dumps(summary([0], 0)))
    assert len(load_summaries(tmp_path)) == 1
    (tmp_path / "b.json").write_text(json.dumps({"format": "other"}))
    with pytest.raises(ValueError):
        load_summaries(tmp_path)
