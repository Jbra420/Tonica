import fs from 'node:fs';

/** Minimal reader for the 16-bit PCM mono WAV fixtures (test helper only). */
export function readWavFixture(filePath: string): { samples: Float32Array; sampleRate: number } {
  const bytes = fs.readFileSync(filePath);
  const view = new DataView(bytes.buffer, bytes.byteOffset, bytes.byteLength);
  let offset = 12;
  let sampleRate = 0;
  while (offset < view.byteLength) {
    const chunkId = bytes.toString('ascii', offset, offset + 4);
    const chunkSize = view.getUint32(offset + 4, true);
    if (chunkId === 'fmt ') sampleRate = view.getUint32(offset + 12, true);
    if (chunkId === 'data') {
      const samples = new Float32Array(chunkSize / 2);
      for (let index = 0; index < samples.length; index += 1) {
        samples[index] = view.getInt16(offset + 8 + index * 2, true) / 32768;
      }
      return { samples, sampleRate };
    }
    offset += 8 + chunkSize;
  }
  throw new Error(`No data chunk in ${filePath}`);
}
