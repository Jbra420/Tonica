import 'package:flutter/widgets.dart';

/// What the stage should celebrate or regret right now.
enum FeedbackKind { correct, wrong }

/// Lets a game trigger the stage's feedback effects (flash, confetti,
/// shake, "+XP") without owning any animation itself.
class GameFeedbackController extends ChangeNotifier {
  FeedbackKind? _kind;
  int _xp = 0;
  List<Color> _colors = const [];

  FeedbackKind? get kind => _kind;
  int get xp => _xp;
  List<Color> get colors => _colors;

  void correct({required int xp, required List<Color> colors}) {
    _kind = FeedbackKind.correct;
    _xp = xp;
    _colors = colors;
    notifyListeners();
  }

  void wrong() {
    _kind = FeedbackKind.wrong;
    _xp = 0;
    notifyListeners();
  }
}
