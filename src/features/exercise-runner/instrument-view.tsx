import { findFretPositions } from '@/core/music';
import type { Instrument } from '@/core/schemas';
import { Fretboard } from '@/instruments/fretboard';
import { PianoKeyboard } from '@/instruments/piano-keyboard';

const GUITAR_FRET_COUNT = 5;

type InstrumentViewProps = {
  /** Chosen from the profile, never from the exercise. */
  instrument: Instrument;
  /** Notes to show as the answer (feedback). */
  markedMidis: readonly number[];
  lowMidi: number;
  highMidi: number;
  onKeyPress?: (midi: number) => void;
};

export function InstrumentView({
  instrument,
  markedMidis,
  lowMidi,
  highMidi,
  onKeyPress,
}: InstrumentViewProps) {
  if (instrument === 'guitar') {
    const markers = markedMidis.flatMap((midi) => findFretPositions(midi, GUITAR_FRET_COUNT));
    return <Fretboard fretCount={GUITAR_FRET_COUNT} markers={markers} />;
  }
  return (
    <PianoKeyboard
      lowMidi={lowMidi}
      highMidi={highMidi}
      markedMidis={markedMidis}
      onKeyPress={onKeyPress}
    />
  );
}
