import 'package:flutter_test/flutter_test.dart';
import 'package:tonica/app/app.dart';
import 'package:tonica/core/audio/note_bus.dart';
import 'package:tonica/ui/inject.dart';
import 'package:tonica/ui/mascot/mascot.dart';

void main() {
  testWidgets('the app starts on the home screen with Tono', (tester) async {
    await tester.pumpWidget(
      Inject<NoteBus>(value: NoteBus(), child: const TonicaApp()),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('¡Hola! Soy Tono'), findsOneWidget);
    expect(find.byType(Mascot), findsOneWidget);
  });
}
