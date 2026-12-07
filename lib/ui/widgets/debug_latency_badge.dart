import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tonica/l10n/app_localizations.dart';
import 'package:tonica/ui/theme/tonica_colors.dart';

/// Capture → bus latency, shown only in debug builds.
class DebugLatencyBadge extends StatelessWidget {
  const DebugLatencyBadge({
    required this.lastMs,
    required this.p95Ms,
    super.key,
  });

  final int? lastMs;
  final int? p95Ms;

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) return const SizedBox.shrink();
    return DecoratedBox(
      decoration: BoxDecoration(
        color: TonicaColors.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(
          AppLocalizations.of(
            context,
          ).debugLatency(lastMs?.toString() ?? '–', p95Ms?.toString() ?? '–'),
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ),
    );
  }
}
