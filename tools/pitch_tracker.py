"""Mirror of src/core/audio/pitch-tracker.ts: sliding window + filters around MPM."""

from __future__ import annotations

from dataclasses import dataclass

import numpy as np

from mpm import find_pitch

MIN_LEVEL_DB = -120.0


@dataclass(frozen=True)
class TrackerSettings:
    """Same defaults as DEFAULT_PITCH_TRACKER_OPTIONS in the app."""

    window_size: int = 2048
    hop_size: int = 1024  # bufferLength the mic adapter asks for
    clarity_threshold: float = 0.9
    min_confidence: float = 0.85
    noise_floor_db: float = -60.0
    noise_margin_db: float = 10.0
    stable_window_count: int = 2
    min_frequency_hz: float = 60.0
    max_frequency_hz: float = 1600.0


@dataclass(frozen=True)
class NoteDetection:
    time_s: float
    midi: int
    offset_cents: float
    frequency_hz: float
    confidence: float


def measure_rms_db(samples: np.ndarray) -> float:
    rms = float(np.sqrt(np.mean(np.square(samples)))) if len(samples) else 0.0
    return max(MIN_LEVEL_DB, 20 * np.log10(rms)) if rms > 0 else MIN_LEVEL_DB


def find_nearest_note(frequency_hz: float) -> tuple[int, float]:
    fractional_midi = 69 + 12 * np.log2(frequency_hz / 440.0)
    midi = int(round(fractional_midi))
    return midi, float((fractional_midi - midi) * 100)


def track_notes(
    samples: np.ndarray, sample_rate: float, settings: TrackerSettings = TrackerSettings()
) -> list[NoteDetection]:
    """Feeds the signal hop by hop, like the app does, and returns the published notes."""
    detections: list[NoteDetection] = []
    candidate_midi: int | None = None
    candidate_count = 0
    window_end = settings.window_size
    while window_end <= len(samples):
        window = samples[window_end - settings.window_size : window_end]
        time_s = window_end / sample_rate
        window_end += settings.hop_size
        if measure_rms_db(window) < settings.noise_floor_db + settings.noise_margin_db:
            candidate_midi, candidate_count = None, 0
            continue
        frequency_hz, confidence = find_pitch(window, sample_rate, settings.clarity_threshold)
        is_in_range = settings.min_frequency_hz <= frequency_hz <= settings.max_frequency_hz
        if not is_in_range or confidence < settings.min_confidence:
            candidate_midi, candidate_count = None, 0
            continue
        midi, offset_cents = find_nearest_note(frequency_hz)
        if midi == candidate_midi:
            candidate_count += 1
        else:
            candidate_midi, candidate_count = midi, 1
        if candidate_count >= settings.stable_window_count:
            detections.append(
                NoteDetection(time_s, midi, offset_cents, frequency_hz, confidence)
            )
    return detections
