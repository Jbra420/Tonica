import type { NoteEvent } from '../schemas';
import { countNoteListeners, publishNoteEvent, subscribeToNoteEvents } from './note-bus';

const EVENT: NoteEvent = {
  midi: 60,
  offsetCents: 0,
  confidence: 1,
  source: 'touch',
  timestampMs: 1,
};

describe('note bus', () => {
  it('delivers events to every subscriber until they unsubscribe', () => {
    const first = jest.fn();
    const second = jest.fn();
    const unsubscribeFirst = subscribeToNoteEvents(first);
    const unsubscribeSecond = subscribeToNoteEvents(second);

    publishNoteEvent(EVENT);
    unsubscribeFirst();
    publishNoteEvent({ ...EVENT, midi: 62 });
    unsubscribeSecond();

    expect(first).toHaveBeenCalledTimes(1);
    expect(second).toHaveBeenCalledTimes(2);
    expect(second).toHaveBeenLastCalledWith({ ...EVENT, midi: 62 });
    expect(countNoteListeners()).toBe(0);
  });

  it('keeps delivering when a listener throws', () => {
    const errorSpy = jest.spyOn(console, 'error').mockImplementation(() => {});
    const healthy = jest.fn();
    const unsubscribeBroken = subscribeToNoteEvents(() => {
      throw new Error('boom');
    });
    const unsubscribeHealthy = subscribeToNoteEvents(healthy);

    publishNoteEvent(EVENT);

    expect(healthy).toHaveBeenCalledWith(EVENT);
    expect(errorSpy).toHaveBeenCalled();
    unsubscribeBroken();
    unsubscribeHealthy();
    errorSpy.mockRestore();
  });
});
