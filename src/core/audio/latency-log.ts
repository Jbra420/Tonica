export type LatencyStats = {
  count: number;
  averageMs: number;
  p95Ms: number;
  lastMs: number;
};

/** Keeps the last N latency samples (capture -> NoteEvent) for the dev overlay. */
export function createLatencyLog(capacity = 200) {
  const samplesMs: number[] = [];
  return {
    record(latencyMs: number): void {
      samplesMs.push(latencyMs);
      if (samplesMs.length > capacity) samplesMs.shift();
    },
    getStats(): LatencyStats | null {
      if (samplesMs.length === 0) return null;
      const sorted = [...samplesMs].sort((a, b) => a - b);
      const total = samplesMs.reduce((sum, value) => sum + value, 0);
      return {
        count: samplesMs.length,
        averageMs: total / samplesMs.length,
        p95Ms: sorted[Math.min(sorted.length - 1, Math.floor(sorted.length * 0.95))],
        lastMs: samplesMs[samplesMs.length - 1],
      };
    },
    clear(): void {
      samplesMs.length = 0;
    },
  };
}

export type LatencyLog = ReturnType<typeof createLatencyLog>;
