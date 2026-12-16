import 'package:flutter/widgets.dart';
import 'package:tonica/app/app.dart';
import 'package:tonica/core/audio/note_bus.dart';
import 'package:tonica/data/attempt_repository.dart';
import 'package:tonica/data/database.dart';
import 'package:tonica/data/exercise_catalog.dart';
import 'package:tonica/data/lesson_catalog.dart';
import 'package:tonica/data/profile_repository.dart';
import 'package:tonica/l10n/app_localizations.dart';
import 'package:tonica/platform/daily_reminder.dart';
import 'package:tonica/platform/mic_input.dart';
import 'package:tonica/platform/midi_input.dart';
import 'package:tonica/platform/synth.dart';
import 'package:tonica/ui/inject.dart';

/// Composition root: creates the shared services once and hands them to
/// the widget tree with `Inject`. The only file that sees every layer.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = TonicaDatabase.onDevice();
  final profiles = ProfileRepository(db);
  final profile = await profiles.load();

  final bus = NoteBus();
  final mic = MicInput(
    bus,
    // A new calibration (tuner, games) is kept for the next launch.
    onCalibrated: (noiseFloorDb) =>
        profiles.saveNoiseFloor(noiseFloorDb).ignore(),
  );
  if (profile?.noiseFloorDb case final noiseFloorDb?) {
    mic.restoreNoiseFloor(noiseFloorDb);
  }

  // Scheduled again on every launch so the time follows the phone's
  // current time zone (RF-11).
  final reminder = DailyReminder();
  if (profile?.reminderMinutes case final minutes?) {
    // No BuildContext yet: look the texts up directly.
    final l10n = lookupAppLocalizations(const Locale('es'));
    reminder
        .schedule(
          minutesOfDay: minutes,
          title: l10n.reminderNotificationTitle,
          body: l10n.reminderNotificationBody,
          channelName: l10n.reminderTitle,
        )
        .ignore();
  }

  runApp(
    Inject<NoteBus>(
      value: bus,
      child: Inject<MicInput>(
        value: mic,
        child: Inject<MidiInput>(
          value: MidiInput(bus),
          child: Inject<Synth>(
            value: Synth(),
            child: Inject<ExerciseCatalog>(
              value: ExerciseCatalog(),
              child: Inject<LessonCatalog>(
                value: LessonCatalog(),
                child: Inject<ProfileRepository>(
                  value: profiles,
                  child: Inject<AttemptRepository>(
                    value: AttemptRepository(db),
                    child: Inject<DailyReminder>(
                      value: reminder,
                      child: TonicaApp(profile: profiles.current),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
