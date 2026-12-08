import 'package:flutter_test/flutter_test.dart';
import 'package:tonica/core/audio/note_bus.dart';
import 'package:tonica/core/models/note_event.dart';

void main() {
  const event = NoteEvent(
    midi: 60,
    offsetCents: 0,
    confidence: 1,
    source: NoteSource.midi,
    timestampMs: 1,
  );

  test('delivers each note to every listener, synchronously', () async {
    final bus = NoteBus();
    final first = <NoteEvent>[];
    final second = <NoteEvent>[];
    bus.events.listen(first.add);
    bus.events.listen(second.add);

    bus.publish(event);

    expect(first, [event]);
    expect(second, [event]);
    await bus.dispose();
  });

  test('publishing after dispose is ignored', () async {
    final bus = NoteBus();
    await bus.dispose();
    expect(() => bus.publish(event), returnsNormally);
  });
}
