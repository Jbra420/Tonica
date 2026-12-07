/// Stars for a finished session: 3 from 90 %, 2 from 70 %, 1 from 40 %.
int starsFor({required int correct, required int total}) {
  if (total <= 0) return 0;
  final ratio = correct / total;
  if (ratio >= 0.9) return 3;
  if (ratio >= 0.7) return 2;
  if (ratio >= 0.4) return 1;
  return 0;
}

/// XP earned by one answer: 10 when right, plus 2 per note of the
/// current streak (capped at +10). Never stored: always recomputed.
int xpForAnswer({required bool isCorrect, required int streak}) {
  if (!isCorrect) return 0;
  return 10 + (2 * (streak - 1)).clamp(0, 10);
}
