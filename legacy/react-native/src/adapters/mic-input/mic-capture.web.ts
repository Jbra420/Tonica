// Web microphone capture. react-native-audio-api has no AudioRecorder on web,
// so this uses getUserMedia + a ScriptProcessorNode (simple; an AudioWorklet
// would have less jitter and is listed as tech debt).
import { CAPTURE_BUFFER_LENGTH, type ChunkListener } from './mic-capture.types';

type WebCapture = {
  context: AudioContext;
  stream: MediaStream;
  processor: ScriptProcessorNode;
};

let capture: WebCapture | null = null;

const AUDIO_CONSTRAINTS: MediaTrackConstraints = {
  echoCancellation: false,
  noiseSuppression: false,
  autoGainControl: false,
};

export async function requestMicPermission(): Promise<boolean> {
  try {
    const stream = await navigator.mediaDevices.getUserMedia({ audio: AUDIO_CONSTRAINTS });
    stream.getTracks().forEach((track) => track.stop());
    return true;
  } catch {
    return false;
  }
}

export async function startCapture(onChunk: ChunkListener): Promise<void> {
  if (capture) return;
  const stream = await navigator.mediaDevices.getUserMedia({ audio: AUDIO_CONSTRAINTS });
  const context = new AudioContext();
  await context.resume();
  const source = context.createMediaStreamSource(stream);
  const processor = context.createScriptProcessor(CAPTURE_BUFFER_LENGTH, 1, 1);
  processor.onaudioprocess = (event) => {
    onChunk({
      samples: new Float32Array(event.inputBuffer.getChannelData(0)),
      sampleRate: context.sampleRate,
      receivedAtMs: performance.now(),
      inputLatencyMs: (context.baseLatency ?? 0) * 1000,
    });
  };
  source.connect(processor);
  // Some browsers only run the processor when it reaches the destination; it outputs silence.
  processor.connect(context.destination);
  capture = { context, stream, processor };
}

export async function stopCapture(): Promise<void> {
  const current = capture;
  capture = null;
  if (!current) return;
  current.processor.disconnect();
  current.stream.getTracks().forEach((track) => track.stop());
  await current.context.close();
}
