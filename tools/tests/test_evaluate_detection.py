import json

from evaluate_detection import evaluate, evaluate_directory, format_report


def reading(midi: int, cents: float) -> dict:
    return {"timeMs": 0, "midi": midi, "offsetCents": cents, "confidence": 0.95}


def test_passes_when_hits_and_cents_are_good():
    result = evaluate(
        "a4",
        {"expectedMidi": 69, "expectedOffsetCents": 0},
        {"readings": [reading(69, 1.0)] * 19 + [reading(57, 0.0)]},
    )
    assert result.hit_rate == 0.95
    assert result.median_cents_error == 1.0
    assert result.is_passing


def test_fails_on_wrong_cents_or_no_readings():
    off = evaluate("x", {"expectedMidi": 40, "expectedOffsetCents": -20}, {"readings": [reading(40, -10.0)]})
    assert off.median_cents_error == 10.0
    assert not off.is_passing
    empty = evaluate("x", {"expectedMidi": 40}, {"readings": []})
    assert empty.hit_rate == 0.0
    assert not empty.is_passing


def test_evaluate_directory_and_report(tmp_path):
    (tmp_path / "tone.wav").write_bytes(b"")
    (tmp_path / "tone.json").write_text(json.dumps({"expectedMidi": 60}))
    (tmp_path / "tone.detected.json").write_text(json.dumps({"readings": [reading(60, 0.5)]}))
    results = evaluate_directory(tmp_path)
    assert [r.name for r in results] == ["tone"]
    assert "1/1 files pass" in format_report(results)
