import type { NoteEvent } from '../schemas';

export type NoteListener = (event: NoteEvent) => void;

const listeners = new Set<NoteListener>();

/** Sends a note to every subscriber. A failing listener does not stop the others. */
export function publishNoteEvent(event: NoteEvent): void {
  for (const listener of [...listeners]) {
    try {
      listener(event);
    } catch (error) {
      console.error('[note-bus] listener failed', error);
    }
  }
}

/** Listens to every note from any source. Returns the function that unsubscribes. */
export function subscribeToNoteEvents(listener: NoteListener): () => void {
  listeners.add(listener);
  return () => {
    listeners.delete(listener);
  };
}

export function countNoteListeners(): number {
  return listeners.size;
}
