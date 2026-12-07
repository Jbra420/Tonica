import {
  createLatencyLog,
  createPitchTracker,
  estimateNoiseFloorDb,
  measureRmsDb,
  publishNoteEvent,
  type LatencyStats,
  type PitchReading,
  type PitchTracker,
} from '@/core/audio';

import { requestMicPermission, startCapture, stopCapture } from './mic-capture';
import type { CaptureChunk } from './mic-capture.types';

/** Used until the user calibrates; a quiet room is around -60 dBFS. */
export const DEFAULT_NOISE_FLOOR_DB = -60;
export const CALIBRATION_DURATION_MS = 1500;
/** Calibration results are clamped so a broken reading cannot disable or flood detection. */
const NOISE_FLOOR_LIMITS_DB = { min: -80, max: -40 } as const;

type ChunkHandler = (chunk: CaptureChunk) => void;

const latencyLog = createLatencyLog();
const chunkHandlers = new Set<ChunkHandler>();
let noiseFloorDb = DEFAULT_NOISE_FLOOR_DB;
let hasNoiseFloor = false;
let tracker: PitchTracker | null = null;
let trackerSampleRate = 0;
let userCount = 0;

function handleChunk(chunk: CaptureChunk): void {
  if (!tracker || trackerSampleRate !== chunk.sampleRate) {
    tracker = createPitchTracker({ sampleRate: chunk.sampleRate, noiseFloorDb });
    trackerSampleRate = chunk.sampleRate;
  }
  const event = tracker.pushSamples(chunk.samples, chunk.receivedAtMs);
  if (event) {
    publishNoteEvent(event);
    // Oldest sample of the chunk was captured one buffer before it reached JS.
    const bufferDurationMs = (chunk.samples.length / chunk.sampleRate) * 1000;
    const processingMs = performance.now() - chunk.receivedAtMs;
    latencyLog.record(chunk.inputLatencyMs + bufferDurationMs + processingMs);
  }
  chunkHandlers.forEach((handler) => handler(chunk));
}

export { requestMicPermission };

export function getNoiseFloorDb(): number {
  return noiseFloorDb;
}

/** Sets the calibrated noise floor (also restored from the profile at startup). */
export function setNoiseFloorDb(valueDb: number): void {
  noiseFloorDb = valueDb;
  hasNoiseFloor = true;
  tracker = null;
}

/** True once a noise floor was measured or restored from the profile. */
export function isMicCalibrated(): boolean {
  return hasNoiseFloor;
}

/**
 * Starts listening and publishing mic NoteEvents on the bus. Calls are counted,
 * so two screens can share the mic; each must call stopMicInput().
 */
export async function startMicInput(): Promise<void> {
  userCount += 1;
  if (userCount > 1) return;
  try {
    await startCapture(handleChunk);
  } catch (error) {
    userCount = 0;
    throw error;
  }
}

export async function stopMicInput(): Promise<void> {
  if (userCount === 0) return;
  userCount -= 1;
  if (userCount > 0) return;
  await stopCapture();
  tracker = null;
}

/**
 * Measures background noise for `durationMs` and stores it as the new noise
 * floor (RF-02). The user should stay quiet meanwhile.
 */
export async function calibrateNoiseFloor(
  durationMs: number = CALIBRATION_DURATION_MS,
): Promise<number> {
  const levelsDb: number[] = [];
  const collect: ChunkHandler = (chunk) => levelsDb.push(measureRmsDb(chunk.samples));
  chunkHandlers.add(collect);
  await startMicInput();
  try {
    await new Promise((resolve) => setTimeout(resolve, durationMs));
  } finally {
    chunkHandlers.delete(collect);
    await stopMicInput();
  }
  if (levelsDb.length === 0) return noiseFloorDb;
  const measuredDb = Math.min(
    NOISE_FLOOR_LIMITS_DB.max,
    Math.max(NOISE_FLOOR_LIMITS_DB.min, estimateNoiseFloorDb(levelsDb)),
  );
  setNoiseFloorDb(measuredDb);
  return measuredDb;
}

export function getMicLatencyStats(): LatencyStats | null {
  return latencyLog.getStats();
}

export function getLastMicReading(): PitchReading | null {
  return tracker?.getLastReading() ?? null;
}
