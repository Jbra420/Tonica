import json
import wave
from pathlib import Path

import numpy as np

from evaluate_detection import DEFAULT_FIXTURES_DIR, evaluate_directory, main


def test_synthetic_fixtures_pass():
    results = {r.name: r for r in evaluate_directory(DEFAULT_FIXTURES_DIR)}
    synthetic = [name for name in results if name.startswith("synthetic-")]
    assert len(synthetic) == 3
    for name in synthetic:
        assert results[name].is_passing, results[name]


def test_wrong_expectation_fails(tmp_path: Path):
    time = np.arange(48_000) / 48_000
    pcm = (0.5 * np.sin(2 * np.pi * 440 * time) * 32767).astype("<i2")
    with wave.open(str(tmp_path / "a4.wav"), "wb") as file:
        file.setnchannels(1)
        file.setsampwidth(2)
        file.setframerate(48_000)
        file.writeframes(pcm.tobytes())
    (tmp_path / "a4.json").write_text(json.dumps({"expectedMidi": 70}))
    assert main(["--fixtures", str(tmp_path)]) == 1
