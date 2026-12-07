import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tonica/ui/mascot/mascot.dart';
import 'package:tonica/ui/mascot/mascot_pose.dart';

void main() {
  group('MascotPose', () {
    test('lerp at the ends returns each pose', () {
      final idle = MascotPose.forMood(MascotMood.idle);
      final happy = MascotPose.forMood(MascotMood.happy);
      expect(MascotPose.lerp(idle, happy, 0).smile, idle.smile);
      expect(MascotPose.lerp(idle, happy, 1).smile, happy.smile);
    });

    test('sad frowns and happy smiles', () {
      expect(MascotPose.forMood(MascotMood.sad).smile, lessThan(0));
      expect(MascotPose.forMood(MascotMood.happy).smile, greaterThan(0));
    });

    test('eyes are open between blinks and close during one', () {
      expect(blinkFactorAt(1), 1);
      expect(blinkFactorAt(3.7 + 0.07), lessThan(0.1));
    });
  });

  testWidgets('Mascot switches moods without errors', (tester) async {
    Widget build(MascotMood mood) => Center(child: Mascot(mood: mood));
    for (final mood in MascotMood.values) {
      await tester.pumpWidget(build(mood));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 400));
    }
    expect(find.byType(Mascot), findsOneWidget);
  });
}
