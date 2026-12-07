import 'package:flutter/widgets.dart';
import 'package:tonica/app/app.dart';
import 'package:tonica/core/audio/note_bus.dart';
import 'package:tonica/platform/mic_input.dart';
import 'package:tonica/ui/inject.dart';

/// Composition root: creates the shared services once and hands them to
/// the widget tree with `Inject`. The only file that sees every layer.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final bus = NoteBus();
  final mic = MicInput(bus);
  runApp(
    Inject<NoteBus>(
      value: bus,
      child: Inject<MicInput>(value: mic, child: const TonicaApp()),
    ),
  );
}
