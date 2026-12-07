export type CaptureChunk = {
  /** Mono samples in [-1, 1]. */
  samples: Float32Array;
  sampleRate: number;
  /** When the chunk reached JavaScript (performance.now()). */
  receivedAtMs: number;
  /** Hardware/driver input latency reported by the platform. */
  inputLatencyMs: number;
};

export type ChunkListener = (chunk: CaptureChunk) => void;

/** Samples per callback: 1024 at 48 kHz = 21 ms. */
export const CAPTURE_BUFFER_LENGTH = 1024;
