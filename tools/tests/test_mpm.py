import numpy as np
import pytest

from mpm import find_pitch
from pitch_tracker import TrackerSettings, find_nearest_note, track_notes

SAMPLE_RATE = 48_000


def sine(frequency_hz: float, duration_s: float = 0.5) -> np.ndarray:
    time = np.arange(int(duration_s * SAMPLE_RATE)) / SAMPLE_RATE
    return 0.5 * np.sin(2 * np.pi * frequency_hz * time)


@pytest.mark.parametrize("frequency_hz", [82.41, 110.0, 196.0, 440.0, 1046.5])
def test_find_pitch_is_within_one_cent_on_sines(frequency_hz):
    detected_hz, clarity = find_pitch(sine(frequency_hz)[:2048], SAMPLE_RATE)
    assert clarity > 0.95
    assert abs(1200 * np.log2(detected_hz / frequency_hz)) < 1


def test_find_pitch_returns_zero_on_silence():
    assert find_pitch(np.zeros(2048), SAMPLE_RATE) == (0.0, 0.0)


def test_find_nearest_note():
    assert find_nearest_note(440.0) == (69, pytest.approx(0.0))
    midi, cents = find_nearest_note(440.0 * 2 ** (10 / 1200))
    assert midi == 69 and cents == pytest.approx(10.0)


def test_tracker_ignores_quiet_signals_and_needs_stable_windows():
    assert track_notes(sine(440.0) * 0.001, SAMPLE_RATE) == []
    detections = track_notes(sine(440.0), SAMPLE_RATE, TrackerSettings(stable_window_count=3))
    assert detections and all(d.midi == 69 for d in detections)
    # The first two windows only build up stability.
    assert detections[0].time_s == pytest.approx((2048 + 2 * 1024) / SAMPLE_RATE)
