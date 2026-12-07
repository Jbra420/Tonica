import { AudioContext } from 'react-native-audio-api';

import { convertMidiToFrequencyHz } from '@/core/music';

let context: AudioContext | null = null;

function getContext(): AudioContext {
  context ??= new AudioContext();
  return context;
}

export type PlayNoteOptions = {
  durationMs?: number;
  /** 0..127, like MIDI. */
  velocity?: number;
  /** Delay from now. */
  delayMs?: number;
};

const ATTACK_S = 0.01;
const RELEASE_S = 0.25;

/**
 * Plays a simple piano-ish tone: a triangle wave plus a quieter octave sine with
 * a fast attack and exponential decay. No samples yet (Phase 0).
 */
export function playNote(midi: number, options: PlayNoteOptions = {}): void {
  const { durationMs = 700, velocity = 90, delayMs = 0 } = options;
  const audio = getContext();
  if (audio.state === 'suspended') void audio.resume();
  const startS = audio.currentTime + delayMs / 1000;
  const endS = startS + durationMs / 1000;
  const peakGain = 0.25 * (velocity / 127);
  const frequencyHz = convertMidiToFrequencyHz(midi);

  const envelope = audio.createGain();
  envelope.gain.setValueAtTime(0.0001, startS);
  envelope.gain.linearRampToValueAtTime(peakGain, startS + ATTACK_S);
  envelope.gain.exponentialRampToValueAtTime(peakGain * 0.3, endS);
  envelope.gain.exponentialRampToValueAtTime(0.0001, endS + RELEASE_S);
  envelope.connect(audio.destination);

  const partials: { type: 'triangle' | 'sine'; multiple: number; level: number }[] = [
    { type: 'triangle', multiple: 1, level: 1 },
    { type: 'sine', multiple: 2, level: 0.3 },
  ];
  for (const partial of partials) {
    const oscillator = audio.createOscillator();
    const level = audio.createGain();
    oscillator.type = partial.type;
    oscillator.frequency.value = frequencyHz * partial.multiple;
    level.gain.value = partial.level;
    oscillator.connect(level);
    level.connect(envelope);
    oscillator.start(startS);
    oscillator.stop(endS + RELEASE_S);
  }
}

/** Plays notes one after another (used for exercise stimuli). Returns the total length. */
export function playSequence(midis: readonly number[], noteDurationMs = 700, gapMs = 150): number {
  midis.forEach((midi, index) => {
    playNote(midi, { durationMs: noteDurationMs, delayMs: index * (noteDurationMs + gapMs) });
  });
  return midis.length * (noteDurationMs + gapMs);
}
