import { NoteEventSchema } from '../schemas';
import { createMidiNoteEvent, createTouchNoteEvent, parseMidiNoteOn } from './note-sources';

describe('parseMidiNoteOn', () => {
  it('reads Note On on any channel', () => {
    expect(parseMidiNoteOn([0x90, 60, 100])).toEqual({ midi: 60, velocity: 100 });
    expect(parseMidiNoteOn(new Uint8Array([0x9f, 21, 1]))).toEqual({ midi: 21, velocity: 1 });
  });

  it('ignores Note Off, Note On with velocity 0, other messages and short data', () => {
    expect(parseMidiNoteOn([0x80, 60, 64])).toBeNull();
    expect(parseMidiNoteOn([0x90, 60, 0])).toBeNull();
    expect(parseMidiNoteOn([0xb0, 64, 127])).toBeNull();
    expect(parseMidiNoteOn([0xf8])).toBeNull();
  });
});

describe('note event factories', () => {
  it('MIDI and touch notes are valid NoteEvents that differ only in source and velocity', () => {
    const fromMidi = createMidiNoteEvent(60, 90, 5);
    const fromTouch = createTouchNoteEvent(60, 5);
    expect(NoteEventSchema.parse(fromMidi)).toEqual(fromMidi);
    expect(NoteEventSchema.parse(fromTouch)).toEqual(fromTouch);
    const { source: midiSource, velocity, ...midiRest } = fromMidi;
    const { source: touchSource, ...touchRest } = fromTouch;
    expect(midiRest).toEqual(touchRest);
    expect([midiSource, touchSource, velocity]).toEqual(['midi', 'touch', 90]);
  });
});
