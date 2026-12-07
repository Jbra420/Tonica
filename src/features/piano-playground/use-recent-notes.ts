import { useEffect, useState } from 'react';

import { subscribeToNoteEvents } from '@/core/audio';
import type { NoteEvent } from '@/core/schemas';

const HIGHLIGHT_MS = 300;
const HISTORY_LENGTH = 6;

/** Notes from any source: the last few for the log, and the ones to light up now. */
export function useRecentNotes(): { history: NoteEvent[]; litMidis: number[] } {
  const [history, setHistory] = useState<NoteEvent[]>([]);
  const [litMidis, setLitMidis] = useState<number[]>([]);

  useEffect(() => {
    const timers = new Set<ReturnType<typeof setTimeout>>();
    const unsubscribe = subscribeToNoteEvents((event) => {
      setHistory((previous) => [event, ...previous].slice(0, HISTORY_LENGTH));
      setLitMidis((previous) => [...previous, event.midi]);
      const timer = setTimeout(() => {
        timers.delete(timer);
        setLitMidis((previous) => {
          const index = previous.indexOf(event.midi);
          return index === -1 ? previous : previous.filter((_, i) => i !== index);
        });
      }, HIGHLIGHT_MS);
      timers.add(timer);
    });
    return () => {
      unsubscribe();
      timers.forEach(clearTimeout);
    };
  }, []);

  return { history, litMidis };
}
