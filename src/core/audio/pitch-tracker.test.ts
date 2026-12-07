/**
 * @jest-environment node
 */
import fs from 'node:fs';
import path from 'node:path';

import { estimateNoiseFloorDb, measureRmsDb, MIN_LEVEL_DB } from './audio-level';
import { createLatencyLog } from './latency-log';
import { createPitchTracker } from './pitch-tracker';
import { readWavFixture } from './test-wav';

const SAMPLE_RATE = 48_000;
const CHUNK_SIZE = 1024;
const FIXTURES_DIR = path.resolve(__dirname, '../../../fixtures/audio');

function makeSine(frequencyHz: number, durationS: number, amplitude = 0.5): Float32Array {
  const samples = new Float32Array(Math.round(durationS * SAMPLE_RATE));
  for (let index = 0; index < samples.length; index += 1) {
    samples[index] = amplitude * Math.sin((2 * Math.PI * frequencyHz * index) / SAMPLE_RATE);
  }
  return samples;
}

function runInChunks(samples: Float32Array, sampleRate: number, noiseFloorDb?: number) {
  const tracker = createPitchTracker({ sampleRate, noiseFloorDb });
  const events = [];
  for (let start = 0; start + CHUNK_SIZE <= samples.length; start += CHUNK_SIZE) {
    const event = tracker.pushSamples(samples.subarray(start, start + CHUNK_SIZE), start);
    if (event) events.push(event);
  }
  return events;
}

describe('createPitchTracker', () => {
  it('publishes A4 with ~0 cents after the window fills and is stable', () => {
    const events = runInChunks(makeSine(440, 0.5), SAMPLE_RATE);
    expect(events.length).toBeGreaterThan(10);
    for (const event of events) {
      expect(event.midi).toBe(69);
      expect(Math.abs(event.offsetCents)).toBeLessThan(1);
      expect(event.source).toBe('mic');
    }
    // Window of 2048 needs 2 chunks, stability needs one more.
    expect(events[0].timestampMs).toBe(2 * CHUNK_SIZE);
  });

  it('ignores sounds below the noise floor plus margin', () => {
    expect(runInChunks(makeSine(440, 0.5, 0.01), SAMPLE_RATE, -40)).toEqual([]);
    expect(runInChunks(makeSine(440, 0.5, 0.01), SAMPLE_RATE, -60).length).toBeGreaterThan(0);
  });

  it('ignores frequencies outside the instrument range', () => {
    expect(runInChunks(makeSine(40, 0.5), SAMPLE_RATE)).toEqual([]);
  });

  it('keeps the last reading and can be reset', () => {
    const tracker = createPitchTracker({ sampleRate: SAMPLE_RATE });
    const samples = makeSine(220, 0.1);
    tracker.pushSamples(samples.subarray(0, 4096), 0);
    expect(tracker.getLastReading()?.frequencyHz).toBeCloseTo(220, 0);
    tracker.reset();
    expect(tracker.getLastReading()).toBeNull();
    expect(tracker.pushSamples(samples.subarray(0, 1024), 0)).toBeNull();
  });
});

describe('detection benchmark (same fixtures as tools/evaluate_detection.py)', () => {
  const wavFiles = fs.readdirSync(FIXTURES_DIR).filter((file) => file.endsWith('.wav'));

  it.each(wavFiles)('%s: >= 95%% hits and median error <= 5 cents', (file) => {
    const expected = JSON.parse(
      fs.readFileSync(path.join(FIXTURES_DIR, file.replace(/\.wav$/, '.json')), 'utf8'),
    ) as { expectedMidi: number; expectedOffsetCents?: number };
    const { samples, sampleRate } = readWavFixture(path.join(FIXTURES_DIR, file));
    const events = runInChunks(samples, sampleRate);
    const hits = events.filter((event) => event.midi === expected.expectedMidi);
    const errors = hits
      .map((event) => event.offsetCents - (expected.expectedOffsetCents ?? 0))
      .sort((a, b) => a - b);
    const medianError = errors[Math.floor(errors.length / 2)];

    expect(events.length).toBeGreaterThan(0);
    expect(hits.length / events.length).toBeGreaterThanOrEqual(0.95);
    expect(Math.abs(medianError)).toBeLessThanOrEqual(5);
  });
});

describe('audio level and calibration helpers', () => {
  it('measures RMS in dBFS', () => {
    expect(measureRmsDb(new Float32Array(10))).toBe(MIN_LEVEL_DB);
    expect(measureRmsDb([])).toBe(MIN_LEVEL_DB);
    // A full-scale sine has an RMS of 1/sqrt(2) = -3 dBFS.
    expect(measureRmsDb(makeSine(440, 0.1, 1))).toBeCloseTo(-3.01, 1);
  });

  it('estimates the noise floor from the 90th percentile', () => {
    const levels = [-70, -68, -69, -71, -72, -70, -69, -68, -70, -30];
    expect(estimateNoiseFloorDb(levels)).toBe(-30);
    expect(estimateNoiseFloorDb(levels.slice(0, 9))).toBe(-68);
    expect(estimateNoiseFloorDb([])).toBe(MIN_LEVEL_DB);
  });
});

describe('createLatencyLog', () => {
  it('reports average, p95 and last values over a bounded window', () => {
    const log = createLatencyLog(3);
    expect(log.getStats()).toBeNull();
    [100, 10, 20, 30].forEach((value) => log.record(value));
    expect(log.getStats()).toEqual({ count: 3, averageMs: 20, p95Ms: 30, lastMs: 30 });
    log.clear();
    expect(log.getStats()).toBeNull();
  });
});
