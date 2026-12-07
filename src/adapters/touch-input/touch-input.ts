import { createTouchNoteEvent, publishNoteEvent } from '@/core/audio';

import { playNote } from '../synth';

/**
 * A key of the on-screen keyboard was pressed (RF-05): sound it and publish the
 * same NoteEvent shape a MIDI keyboard would.
 */
export function pressScreenKey(midi: number, options: { hasSound?: boolean } = {}): void {
  const { hasSound = true } = options;
  publishNoteEvent(createTouchNoteEvent(midi, performance.now()));
  if (hasSound) playNote(midi, { durationMs: 500 });
}
