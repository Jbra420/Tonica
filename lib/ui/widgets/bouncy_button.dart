import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tonica/ui/theme/tonica_colors.dart';

/// The app's main button: a fat pill that squishes when pressed and gives
/// a light vibration. Use [color] for secondary actions.
class BouncyButton extends StatefulWidget {
  const BouncyButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.color = TonicaColors.amber,
    this.foregroundColor = TonicaColors.night,
    this.disabledColor,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color color;
  final Color foregroundColor;

  /// Color while [onPressed] is null. Null greys the button out; a game
  /// sets it to keep showing a locked-in answer as right or wrong.
  final Color? disabledColor;

  @override
  State<BouncyButton> createState() => _BouncyButtonState();
}

class _BouncyButtonState extends State<BouncyButton> {
  bool _isPressed = false;

  void _setPressed(bool isPressed) {
    if (widget.onPressed == null) return;
    setState(() => _isPressed = isPressed);
  }

  @override
  Widget build(BuildContext context) {
    final isEnabled = widget.onPressed != null;
    final color = isEnabled
        ? widget.color
        : widget.disabledColor ?? TonicaColors.surfaceHigh;
    // Darker band under the pill: pressing "sinks" the button into it.
    final depth = _isPressed ? 1.0 : 5.0;
    return Semantics(
      button: true,
      enabled: isEnabled,
      label: widget.label,
      excludeSemantics: true,
      child: GestureDetector(
        onTapDown: (_) => _setPressed(true),
        onTapCancel: () => _setPressed(false),
        onTapUp: (_) => _setPressed(false),
        onTap: isEnabled
            ? () {
                HapticFeedback.lightImpact().ignore();
                widget.onPressed!();
              }
            : null,
        child: AnimatedScale(
          scale: _isPressed ? 0.96 : 1,
          duration: const Duration(milliseconds: 90),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 90),
            margin: EdgeInsets.only(top: 5 - depth),
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: Color.lerp(color, Colors.black, 0.35)!,
                  offset: Offset(0, depth),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.icon != null) ...[
                  Icon(widget.icon, color: widget.foregroundColor),
                  const SizedBox(width: 10),
                ],
                Flexible(
                  child: Text(
                    widget.label,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: isEnabled || widget.disabledColor != null
                          ? widget.foregroundColor
                          : TonicaColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
