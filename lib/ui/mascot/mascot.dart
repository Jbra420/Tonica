import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:tonica/ui/mascot/mascot_painter.dart';
import 'package:tonica/ui/mascot/mascot_pose.dart';

export 'package:tonica/ui/mascot/mascot_pose.dart' show MascotMood;

/// Tono, the guide: an eighth note with a face that reacts to the music.
///
/// Screens only choose a [mood]; the widget blends from the previous pose
/// to the new one and keeps breathing, blinking and waving on its own.
class Mascot extends StatefulWidget {
  const Mascot({required this.mood, this.size = 160, super.key});

  final MascotMood mood;
  final double size;

  @override
  State<Mascot> createState() => _MascotState();
}

// `TickerProviderStateMixin` lets this State own tickers (frame callbacks)
// that pause automatically when the widget is not visible.
class _MascotState extends State<Mascot> with TickerProviderStateMixin {
  // Seconds since the mascot appeared: drives breathing, blinking, waving.
  final ValueNotifier<double> _timeSeconds = ValueNotifier(0);
  late final Ticker _ticker = createTicker((elapsed) {
    _timeSeconds.value = elapsed.inMicroseconds / 1e6;
  });

  late final AnimationController _blend = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
  );
  late MascotPose _fromPose = MascotPose.forMood(widget.mood);
  late MascotPose _toPose = _fromPose;

  MascotPose get _pose => MascotPose.lerp(
    _fromPose,
    _toPose,
    Curves.easeOutBack.transform(_blend.value).clamp(0, 1.2),
  );

  @override
  void initState() {
    super.initState();
    _blend.value = 1;
    _ticker.start().ignore();
  }

  @override
  void didUpdateWidget(Mascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mood != widget.mood) {
      _fromPose = _pose;
      _toPose = MascotPose.forMood(widget.mood);
      _blend.forward(from: 0).ignore();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _blend.dispose();
    _timeSeconds.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.square(widget.size),
          painter: MascotPainter(
            repaint: Listenable.merge([_timeSeconds, _blend]),
            readPose: () => _pose,
            readTimeSeconds: () => _timeSeconds.value,
          ),
        ),
      ),
    );
  }
}
