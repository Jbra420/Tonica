import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tonica/core/audio/note_bus.dart';
import 'package:tonica/core/models/note_event.dart';
import 'package:tonica/instruments/piano_keyboard/piano_keyboard_view.dart';
import 'package:tonica/instruments/touch_input.dart';

void main() {
  // C4..E5: 10 white keys, each 40 px wide in a 400 × 200 keyboard.
  Future<List<int>> pumpKeyboard(WidgetTester tester) async {
    final played = <int>[];
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 400,
            height: 200,
            child: PianoKeyboardView(
              lowMidi: 60,
              highMidi: 76,
              onNoteDown: played.add,
            ),
          ),
        ),
      ),
    );
    return played;
  }

  Offset keyboardPoint(WidgetTester tester, double x, double y) =>
      tester.getTopLeft(find.byType(PianoKeyboardView)) + Offset(x, y);

  testWidgets('white and black keys play their notes', (tester) async {
    final played = await pumpKeyboard(tester);
    await tester.tapAt(keyboardPoint(tester, 20, 180)); // C4, low part
    await tester.tapAt(keyboardPoint(tester, 60, 180)); // D4
    await tester.tapAt(keyboardPoint(tester, 40, 40)); // C♯4, between C and D
    await tester.tapAt(keyboardPoint(tester, 115, 40)); // E/F gap: no black key
    await tester.pump(const Duration(seconds: 1));
    expect(played, [60, 62, 61, 64]);
  });

  testWidgets('two fingers play two notes at once', (tester) async {
    final played = await pumpKeyboard(tester);
    final first = await tester.startGesture(keyboardPoint(tester, 20, 180));
    final second = await tester.startGesture(
      keyboardPoint(tester, 180, 180),
      pointer: 2,
    );
    await first.up();
    await second.up();
    await tester.pump(const Duration(seconds: 1));
    expect(played, [60, 67]);
  });

  testWidgets('sliding a finger plays each key it enters', (tester) async {
    final played = await pumpKeyboard(tester);
    final finger = await tester.startGesture(keyboardPoint(tester, 20, 180));
    await finger.moveTo(keyboardPoint(tester, 30, 180)); // still C
    await finger.moveTo(keyboardPoint(tester, 60, 180));
    await finger.moveTo(keyboardPoint(tester, 100, 180));
    await finger.up();
    await tester.pump(const Duration(seconds: 1));
    expect(played, [60, 62, 64]);
  });

  test('TouchInput publishes touch notes on the bus', () async {
    final bus = NoteBus();
    final notes = <NoteEvent>[];
    bus.events.listen(notes.add);
    TouchInput(bus).press(64);
    expect(notes.single.midi, 64);
    expect(notes.single.source, NoteSource.touch);
    await bus.dispose();
  });
}
