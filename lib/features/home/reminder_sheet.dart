import 'package:material_ui/material_ui.dart';
import 'package:tonica/core/progress/daily_reminder.dart';
import 'package:tonica/data/profile_repository.dart';
import 'package:tonica/l10n/app_localizations.dart';
import 'package:tonica/platform/daily_reminder.dart';
import 'package:tonica/ui/inject.dart';
import 'package:tonica/ui/theme/tonica_colors.dart';

/// Turns the daily reminder (RF-11) on or off and picks its time. The
/// choice is saved in the profile; the phone schedules the notification.
Future<void> showReminderSheet(BuildContext context) => showModalBottomSheet(
  context: context,
  backgroundColor: TonicaColors.surface,
  showDragHandle: true,
  builder: (context) => const _ReminderSheet(),
);

class _ReminderSheet extends StatefulWidget {
  const _ReminderSheet();

  @override
  State<_ReminderSheet> createState() => _ReminderSheetState();
}

class _ReminderSheetState extends State<_ReminderSheet> {
  late final ProfileRepository _profiles = Inject.of<ProfileRepository>(
    context,
  );
  late final DailyReminder _reminder = Inject.of<DailyReminder>(context);
  bool _isDenied = false;

  Future<void> _set(int? minutes) async {
    final profile = _profiles.current.value;
    if (profile == null) return;
    final l10n = AppLocalizations.of(context);
    if (minutes == null) {
      await _reminder.cancel();
    } else {
      if (!await _reminder.requestPermission()) {
        setState(() => _isDenied = true);
        return;
      }
      await _reminder.schedule(
        minutesOfDay: minutes,
        title: l10n.reminderNotificationTitle,
        body: l10n.reminderNotificationBody,
        channelName: l10n.reminderTitle,
      );
    }
    await _profiles.save(profile.withReminder(minutes));
    if (mounted) setState(() => _isDenied = false);
  }

  Future<void> _pickTime(int minutes) async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
    );
    if (time != null) await _set(time.hour * 60 + time.minute);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return ValueListenableBuilder(
      valueListenable: _profiles.current,
      builder: (context, profile, _) {
        final minutes = profile?.reminderMinutes;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.reminderTitle, style: text.titleLarge),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.reminderSwitch),
                  value: minutes != null,
                  onChanged: (isOn) =>
                      _set(isOn ? defaultReminderMinutes : null).ignore(),
                ),
                if (minutes != null)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.schedule_rounded),
                    title: Text(l10n.reminderTime),
                    trailing: Text(
                      TimeOfDay(
                        hour: minutes ~/ 60,
                        minute: minutes % 60,
                      ).format(context),
                      style: text.titleMedium?.copyWith(
                        color: TonicaColors.amber,
                      ),
                    ),
                    onTap: () => _pickTime(minutes).ignore(),
                  ),
                if (_isDenied)
                  Text(
                    l10n.reminderDenied,
                    style: text.bodyMedium?.copyWith(
                      color: TonicaColors.textMuted,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
