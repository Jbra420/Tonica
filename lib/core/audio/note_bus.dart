import 'dart:async';

import 'package:tonica/core/models/note_event.dart';

/// The one place where notes travel. Inputs (mic, MIDI, touch) call
/// [publish]; games and views listen to [events] and never know which
/// input produced a note.
///
/// A broadcast `Stream` allows many listeners at once; a listener only
/// sees notes published after it subscribed.
class NoteBus {
  final StreamController<NoteEvent> _controller =
      StreamController<NoteEvent>.broadcast(sync: true);

  /// `sync: true` delivers each note in the same call to [publish], with
  /// no extra frame of delay (the < 100 ms goal).
  Stream<NoteEvent> get events => _controller.stream;

  void publish(NoteEvent event) {
    if (!_controller.isClosed) _controller.add(event);
  }

  Future<void> dispose() => _controller.close();
}
