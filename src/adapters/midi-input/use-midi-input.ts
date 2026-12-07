import { useEffect, useState } from 'react';

import {
  getMidiStatus,
  startMidiInput,
  subscribeToMidiStatus,
  type MidiStatus,
} from './midi-input';

/** Keeps MIDI listening on for the app's lifetime and returns its status. */
export function useMidiInput(): MidiStatus {
  const [status, setStatus] = useState<MidiStatus>(getMidiStatus);
  useEffect(() => {
    const unsubscribe = subscribeToMidiStatus(setStatus);
    void startMidiInput();
    return unsubscribe;
  }, []);
  return status;
}
