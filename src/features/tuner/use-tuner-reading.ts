import { useEffect, useState } from 'react';

import { subscribeToNoteEvents } from '@/core/audio';
import type { NoteEvent } from '@/core/schemas';

/** A reading disappears after this long without new notes. */
const READING_TIMEOUT_MS = 1500;

/** Latest note heard by the mic, or null when nothing is playing. */
export function useTunerReading(): NoteEvent | null {
  const [reading, setReading] = useState<NoteEvent | null>(null);

  useEffect(() => {
    let timeout: ReturnType<typeof setTimeout> | undefined;
    const unsubscribe = subscribeToNoteEvents((event) => {
      if (event.source !== 'mic') return;
      setReading(event);
      clearTimeout(timeout);
      timeout = setTimeout(() => setReading(null), READING_TIMEOUT_MS);
    });
    return () => {
      unsubscribe();
      clearTimeout(timeout);
    };
  }, []);

  return reading;
}
