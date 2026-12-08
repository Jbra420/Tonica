import 'package:flutter_test/flutter_test.dart';
import 'package:tonica/core/progress/daily_reminder.dart';

void main() {
  test('rings today if the time is still ahead', () {
    expect(
      nextReminderAt(DateTime(2026, 12, 8, 9), defaultReminderMinutes),
      DateTime(2026, 12, 8, 19),
    );
  });

  test('rings tomorrow once the time has passed', () {
    expect(
      nextReminderAt(DateTime(2026, 12, 8, 19), defaultReminderMinutes),
      DateTime(2026, 12, 9, 19),
    );
    expect(
      nextReminderAt(DateTime(2026, 12, 31, 22, 30), 7 * 60 + 15),
      DateTime(2027, 1, 1, 7, 15),
    );
  });
}
