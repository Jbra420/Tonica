import 'package:tonica/l10n/app_localizations.dart';

/// Texts named by content files (exercise titles, options) by their ARB
/// key. gen-l10n only makes getters, so content keys are mapped here, in
/// one place; test/content/content_test.dart checks every key exists.
String textForKey(AppLocalizations l10n, String key) => switch (key) {
  'exerciseNoteCatchTitle' => l10n.exerciseNoteCatchTitle,
  'exerciseFindKeyTitle' => l10n.exerciseFindKeyTitle,
  'exerciseNoteCatchInstructions' => l10n.exerciseNoteCatchInstructions,
  'exercisePitchDirectionTitle' => l10n.exercisePitchDirectionTitle,
  'exercisePitchDirectionInstructions' =>
    l10n.exercisePitchDirectionInstructions,
  'exerciseOptionUp' => l10n.exerciseOptionUp,
  'exerciseOptionDown' => l10n.exerciseOptionDown,
  'exerciseChordQualityTitle' => l10n.exerciseChordQualityTitle,
  'exerciseChordQualityInstructions' => l10n.exerciseChordQualityInstructions,
  'exerciseOptionMajor' => l10n.exerciseOptionMajor,
  'exerciseOptionMinor' => l10n.exerciseOptionMinor,
  _ => key,
};

/// ARB key of a chooseAnswer option id: `up` → `exerciseOptionUp`.
String optionKey(String option) =>
    'exerciseOption${option[0].toUpperCase()}${option.substring(1)}';
