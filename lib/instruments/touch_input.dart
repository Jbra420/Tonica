import 'package:tonica/core/audio/note_bus.dart';
import 'package:tonica/core/audio/note_sources.dart';

/// On-screen instruments as a note source (RF-05): a tap becomes the same
/// `NoteEvent` a MIDI key would publish.
class TouchInput {
  const TouchInput(this._bus);

  final NoteBus _bus;

  void press(int midi) => _bus.publish(
    noteEventFromTouch(
      midi: midi,
      timestampMs: DateTime.now().millisecondsSinceEpoch,
    ),
  );
}
