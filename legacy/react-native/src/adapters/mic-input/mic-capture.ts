// Native (Android/iOS) microphone capture with react-native-audio-api.
import { AudioManager, AudioRecorder } from 'react-native-audio-api';

import { CAPTURE_BUFFER_LENGTH, type ChunkListener } from './mic-capture.types';

let recorder: AudioRecorder | null = null;

export async function requestMicPermission(): Promise<boolean> {
  const status = await AudioManager.requestRecordingPermissions();
  return status === 'Granted';
}

export async function startCapture(onChunk: ChunkListener): Promise<void> {
  if (recorder) return;
  AudioManager.setSystemOptions({
    ios: { category: 'playAndRecord', mode: 'measurement', options: ['defaultToSpeaker'] },
  });
  await AudioManager.setAudioSessionActivity(true);

  const sampleRate = AudioManager.getDevicePreferredSampleRate() || 48_000;
  const current = new AudioRecorder();
  const callbackResult = current.onAudioReady(
    { sampleRate, bufferLength: CAPTURE_BUFFER_LENGTH, channelCount: 1 },
    ({ buffer }) => {
      onChunk({
        samples: buffer.getChannelData(0),
        sampleRate: buffer.sampleRate,
        receivedAtMs: performance.now(),
        inputLatencyMs: current.inputLatency * 1000,
      });
    },
  );
  if (callbackResult.status !== 'success') {
    throw new Error(`Mic callback failed: ${callbackResult.message}`);
  }
  current.onError((error) => console.warn('[mic-input] recorder error', error));
  const startResult = await current.start();
  if (startResult.status !== 'success') {
    current.clearOnAudioReady();
    throw new Error(`Mic start failed: ${startResult.message}`);
  }
  recorder = current;
}

export async function stopCapture(): Promise<void> {
  const current = recorder;
  recorder = null;
  if (!current) return;
  current.clearOnAudioReady();
  await current.stop();
}
