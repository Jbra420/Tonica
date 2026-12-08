import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:tonica/core/models/attempt.dart';
import 'package:tonica/core/models/profile.dart';
import 'package:tonica/core/progress/usage.dart';
import 'package:tonica/l10n/app_localizations.dart';
import 'package:tonica/ui/theme/tonica_colors.dart';
import 'package:tonica/ui/widgets/bouncy_button.dart';

/// "Compartir mis datos" (Phase 1 retention, no analytics): explains what
/// the summary holds, shows it, and hands it to the phone's share menu.
/// Nothing leaves the device unless the player sends it.
Future<void> showShareDataSheet(
  BuildContext context, {
  required Profile profile,
  required List<Attempt> attempts,
}) {
  final summary = summarizeUsage(attempts, profile, DateTime.now());
  final json = const JsonEncoder.withIndent('  ').convert(summary.toJson());
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: TonicaColors.surface,
    showDragHandle: true,
    builder: (context) => _ShareDataSheet(json: json),
  );
}

class _ShareDataSheet extends StatelessWidget {
  const _ShareDataSheet({required this.json});

  final String json;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.8,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.shareDataTitle, style: text.titleLarge),
              const SizedBox(height: 8),
              Text(
                l10n.shareDataBody,
                style: text.bodyMedium?.copyWith(color: TonicaColors.textMuted),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: TonicaColors.night,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: SingleChildScrollView(
                    child: Text(
                      json,
                      style: text.bodySmall?.copyWith(fontFamily: 'monospace'),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Builder(
                  // The button's own box: the iPad share popover points
                  // at it.
                  builder: (buttonContext) => BouncyButton(
                    label: l10n.shareDataButton,
                    icon: Icons.ios_share_rounded,
                    onPressed: () {
                      final box =
                          buttonContext.findRenderObject() as RenderBox?;
                      SharePlus.instance
                          .share(
                            ShareParams(
                              text: json,
                              subject: l10n.shareDataSubject,
                              sharePositionOrigin: box == null
                                  ? null
                                  : box.localToGlobal(Offset.zero) & box.size,
                            ),
                          )
                          .ignore();
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
