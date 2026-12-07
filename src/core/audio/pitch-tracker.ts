import { PitchDetector } from 'pitchy';

import { findNearestNote } from '../music';
import type { NoteEvent } from '../schemas';
import { measureRmsDb } from './audio-level';

export type PitchTrackerOptions = {
  sampleRate: number;
  /** Samples analysed per detection. 2048 at 48 kHz = 43 ms, enough for low E (82 Hz). */
  windowSize?: number;
  /** pitchy clarity threshold (MPM `k`). */
  clarityThreshold?: number;
  /** Detections with a lower clarity are dropped. */
  minConfidence?: number;
  /** Background level measured during calibration. */
  noiseFloorDb?: number;
  /** How far above the noise floor a sound must be to count. */
  noiseMarginDb?: number;
  /** Consecutive windows that must agree on the same note before publishing. */
  stableWindowCount?: number;
  minFrequencyHz?: number;
  maxFrequencyHz?: number;
};

export const DEFAULT_PITCH_TRACKER_OPTIONS = {
  windowSize: 2048,
  clarityThreshold: 0.9,
  minConfidence: 0.85,
  noiseFloorDb: -60,
  noiseMarginDb: 10,
  stableWindowCount: 2,
  minFrequencyHz: 60,
  maxFrequencyHz: 1600,
} as const;

export type PitchReading = {
  frequencyHz: number;
  confidence: number;
  levelDb: number;
};

export type PitchTracker = {
  /** Adds new samples (any length). Returns a mic NoteEvent when a stable note is heard. */
  pushSamples: (samples: ArrayLike<number>, timestampMs: number) => NoteEvent | null;
  /** The last raw reading, also when it was filtered out. Useful for debugging. */
  getLastReading: () => PitchReading | null;
  reset: () => void;
};

/**
 * Turns a stream of mic samples into NoteEvents: keeps a sliding window, runs
 * pitchy (McLeod pitch method) on it and filters by level, clarity, range and
 * stability. Pure TypeScript so it can be tested and mirrored in tools/.
 */
export function createPitchTracker(options: PitchTrackerOptions): PitchTracker {
  const settings = { ...DEFAULT_PITCH_TRACKER_OPTIONS, ...options };
  const detector = PitchDetector.forFloat32Array(settings.windowSize);
  detector.clarityThreshold = settings.clarityThreshold;
  const window = new Float32Array(settings.windowSize);
  let filledCount = 0;
  let lastReading: PitchReading | null = null;
  let candidateMidi: number | null = null;
  let candidateCount = 0;

  function appendToWindow(samples: ArrayLike<number>): void {
    const incoming = Math.min(samples.length, settings.windowSize);
    const offset = samples.length - incoming;
    window.copyWithin(0, incoming);
    for (let index = 0; index < incoming; index += 1) {
      window[settings.windowSize - incoming + index] = samples[offset + index];
    }
    filledCount = Math.min(settings.windowSize, filledCount + incoming);
  }

  function rejectReading(): null {
    candidateMidi = null;
    candidateCount = 0;
    return null;
  }

  return {
    pushSamples(samples, timestampMs) {
      appendToWindow(samples);
      if (filledCount < settings.windowSize) return null;

      const levelDb = measureRmsDb(window);
      if (levelDb < settings.noiseFloorDb + settings.noiseMarginDb) {
        lastReading = { frequencyHz: 0, confidence: 0, levelDb };
        return rejectReading();
      }
      const [frequencyHz, confidence] = detector.findPitch(window, settings.sampleRate);
      lastReading = { frequencyHz, confidence, levelDb };
      const isInRange =
        frequencyHz >= settings.minFrequencyHz && frequencyHz <= settings.maxFrequencyHz;
      if (!isInRange || confidence < settings.minConfidence) return rejectReading();

      const { midi, offsetCents } = findNearestNote(frequencyHz);
      if (midi === candidateMidi) {
        candidateCount += 1;
      } else {
        candidateMidi = midi;
        candidateCount = 1;
      }
      if (candidateCount < settings.stableWindowCount) return null;
      return { midi, offsetCents, confidence, source: 'mic', timestampMs };
    },
    getLastReading: () => lastReading,
    reset() {
      window.fill(0);
      filledCount = 0;
      lastReading = null;
      rejectReading();
    },
  };
}
