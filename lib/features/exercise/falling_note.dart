import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:tonica/ui/theme/tonica_colors.dart';

/// The note to catch, falling toward a glowing floor. [fall] runs from 0
/// (top) to 1 (landed); the screen owns it so it can stop it on an
/// answer and treat its end as a time-out.
///
/// Near the floor the bubble wobbles and the floor turns red, so the
/// player feels the time running out without reading a number.
class FallingNote extends StatelessWidget {
  const FallingNote({
    required this.fall,
    required this.label,
    required this.color,
    required this.isVisible,
    super.key,
  });

  final Animation<double> fall;
  final String label;
  final Color color;

  /// False after an answer: the bubble pops away.
  final bool isVisible;

  static const _bubbleSize = 84.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => AnimatedBuilder(
        animation: fall,
        builder: (context, _) {
          final t = fall.value;
          final urgency = ((t - 0.7) / 0.3).clamp(0.0, 1.0);
          final travel = constraints.maxHeight - _bubbleSize - 12;
          final wobble = math.sin(t * 90) * 6 * urgency;
          return Stack(
            alignment: Alignment.topCenter,
            children: [
              Positioned(
                left: 24,
                right: 24,
                bottom: 4,
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                    color: Color.lerp(
                      TonicaColors.outline,
                      TonicaColors.wrong,
                      urgency,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Color.lerp(
                          TonicaColors.amber,
                          TonicaColors.wrong,
                          urgency,
                        )!.withValues(alpha: 0.5),
                        blurRadius: 12 + 12 * urgency,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: Curves.easeIn.transform(t) * travel,
                child: Transform.translate(
                  offset: Offset(wobble, 0),
                  child: AnimatedScale(
                    scale: isVisible ? 1 : 0,
                    duration: const Duration(milliseconds: 260),
                    curve: isVisible ? Curves.easeOutBack : Curves.easeInBack,
                    child: _Bubble(label: label, color: color),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: FallingNote._bubbleSize,
      height: FallingNote._bubbleSize,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: const Alignment(-0.3, -0.4),
          colors: [Color.lerp(color, Colors.white, 0.35)!, color],
        ),
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: 0.55), blurRadius: 24),
        ],
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.headlineSmall
            ?.copyWith(color: TonicaColors.night, fontWeight: FontWeight.w900),
      ),
    );
  }
}
