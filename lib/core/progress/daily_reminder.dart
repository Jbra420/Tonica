/// Default time offered for the daily reminder (RF-11): 19:00.
const int defaultReminderMinutes = 19 * 60;

/// The next local time the daily reminder should ring: today at
/// [minutesOfDay] if that is still ahead of [now], otherwise tomorrow.
/// Built from year/month/day so a daylight-saving change never moves it.
DateTime nextReminderAt(DateTime now, int minutesOfDay) {
  assert(minutesOfDay >= 0 && minutesOfDay < 24 * 60, 'minutes of a day');
  final hour = minutesOfDay ~/ 60;
  final minute = minutesOfDay % 60;
  final today = DateTime(now.year, now.month, now.day, hour, minute);
  return today.isAfter(now)
      ? today
      : DateTime(now.year, now.month, now.day + 1, hour, minute);
}
