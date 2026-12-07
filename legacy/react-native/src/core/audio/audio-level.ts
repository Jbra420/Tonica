/** Silence floor used when a buffer is all zeros. */
export const MIN_LEVEL_DB = -120;

/** RMS level of a buffer in dBFS (0 = full scale, negative = quieter). */
export function measureRmsDb(samples: ArrayLike<number>): number {
  if (samples.length === 0) return MIN_LEVEL_DB;
  let squareSum = 0;
  for (let index = 0; index < samples.length; index += 1) {
    squareSum += samples[index] * samples[index];
  }
  const rms = Math.sqrt(squareSum / samples.length);
  return rms > 0 ? Math.max(MIN_LEVEL_DB, 20 * Math.log10(rms)) : MIN_LEVEL_DB;
}

/**
 * Background noise level from levels measured in silence (RF-02). Uses the 90th
 * percentile so a single click does not raise the floor too much.
 */
export function estimateNoiseFloorDb(levelsDb: readonly number[]): number {
  if (levelsDb.length === 0) return MIN_LEVEL_DB;
  const sorted = [...levelsDb].sort((a, b) => a - b);
  const index = Math.min(sorted.length - 1, Math.floor(sorted.length * 0.9));
  return sorted[index];
}
