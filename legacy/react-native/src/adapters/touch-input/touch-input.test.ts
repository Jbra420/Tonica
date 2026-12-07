import { subscribeToNoteEvents } from '@/core/audio';
import type { NoteEvent } from '@/core/schemas';

import { pressScreenKey } from './touch-input';

const mockPlayNote = jest.fn();
jest.mock('../synth', () => ({ playNote: (...args: unknown[]) => mockPlayNote(...args) }));

describe('pressScreenKey', () => {
  it('publishes a touch NoteEvent and plays the note', () => {
    const received: NoteEvent[] = [];
    const unsubscribe = subscribeToNoteEvents((event) => received.push(event));
    pressScreenKey(62);
    pressScreenKey(64, { hasSound: false });
    unsubscribe();

    expect(received.map((event) => [event.midi, event.source, event.offsetCents])).toEqual([
      [62, 'touch', 0],
      [64, 'touch', 0],
    ]);
    expect(mockPlayNote).toHaveBeenCalledTimes(1);
    expect(mockPlayNote).toHaveBeenCalledWith(62, { durationMs: 500 });
  });
});
