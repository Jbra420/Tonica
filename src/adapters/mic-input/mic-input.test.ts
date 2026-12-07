import { subscribeToNoteEvents } from '@/core/audio';

import type { ChunkListener } from './mic-capture.types';
import {
  calibrateNoiseFloor,
  getMicLatencyStats,
  getNoiseFloorDb,
  startMicInput,
  stopMicInput,
} from './mic-input';

let emitChunk: ChunkListener | null = null;
const mockStartCapture = jest.fn(async (listener: ChunkListener) => {
  emitChunk = listener;
});
const mockStopCapture = jest.fn(async () => {
  emitChunk = null;
});

jest.mock('./mic-capture', () => ({
  requestMicPermission: jest.fn(async () => true),
  startCapture: (listener: ChunkListener) => mockStartCapture(listener),
  stopCapture: () => mockStopCapture(),
}));

const SAMPLE_RATE = 48_000;

function sineChunk(frequencyHz: number, chunkIndex: number, amplitude = 0.5): Float32Array {
  const samples = new Float32Array(1024);
  for (let index = 0; index < samples.length; index += 1) {
    const time = (chunkIndex * 1024 + index) / SAMPLE_RATE;
    samples[index] = amplitude * Math.sin(2 * Math.PI * frequencyHz * time);
  }
  return samples;
}

function emit(samples: Float32Array): void {
  emitChunk?.({ samples, sampleRate: SAMPLE_RATE, receivedAtMs: 0, inputLatencyMs: 5 });
}

afterEach(async () => {
  // Release any user left by a test.
  for (let index = 0; index < 5; index += 1) await stopMicInput();
  jest.clearAllMocks();
});

describe('mic input adapter', () => {
  it('publishes mic NoteEvents on the bus and logs latency', async () => {
    const received: number[] = [];
    const unsubscribe = subscribeToNoteEvents((event) => received.push(event.midi));
    await startMicInput();
    for (let chunk = 0; chunk < 6; chunk += 1) emit(sineChunk(196, chunk));
    unsubscribe();

    expect(received.length).toBeGreaterThan(0);
    expect(new Set(received)).toEqual(new Set([55]));
    const stats = getMicLatencyStats();
    expect(stats?.count).toBeGreaterThan(0);
    // 5 ms input latency + 21.3 ms buffer + processing.
    expect(stats?.averageMs).toBeGreaterThan(26);
  });

  it('shares one capture between several users', async () => {
    await startMicInput();
    await startMicInput();
    await stopMicInput();
    expect(mockStopCapture).not.toHaveBeenCalled();
    await stopMicInput();
    expect(mockStartCapture).toHaveBeenCalledTimes(1);
    expect(mockStopCapture).toHaveBeenCalledTimes(1);
  });

  it('calibrates the noise floor from quiet input and clamps it', async () => {
    jest.useFakeTimers();
    const pending = calibrateNoiseFloor(1000);
    await Promise.resolve();
    await Promise.resolve();
    for (let chunk = 0; chunk < 10; chunk += 1) emit(sineChunk(1000, chunk, 0.003)); // ~ -53 dBFS
    jest.advanceTimersByTime(1000);
    jest.useRealTimers();
    const floorDb = await pending;

    expect(floorDb).toBeCloseTo(-53.5, 0);
    expect(getNoiseFloorDb()).toBe(floorDb);
    expect(mockStopCapture).toHaveBeenCalledTimes(1);

    // The calibrated floor now hides that quiet tone.
    const received: number[] = [];
    const unsubscribe = subscribeToNoteEvents((event) => received.push(event.midi));
    await startMicInput();
    for (let chunk = 0; chunk < 6; chunk += 1) emit(sineChunk(440, chunk, 0.004));
    unsubscribe();
    expect(received).toEqual([]);
  });
});
