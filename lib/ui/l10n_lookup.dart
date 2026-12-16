import 'package:tonica/l10n/app_localizations.dart';

/// Texts named by content files (exercises, options, lessons) by their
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
  'exerciseHoldDuelTitle' => l10n.exerciseHoldDuelTitle,
  'exerciseHoldDuelInstructions' => l10n.exerciseHoldDuelInstructions,
  'exerciseStaffSprintTitle' => l10n.exerciseStaffSprintTitle,
  'exerciseStaffSprintInstructions' => l10n.exerciseStaffSprintInstructions,
  'lessonMinorSadTitle' => l10n.lessonMinorSadTitle,
  'lessonMinorSadCard1' => l10n.lessonMinorSadCard1,
  'lessonMinorSadCard2' => l10n.lessonMinorSadCard2,
  'lessonMinorSadCard3' => l10n.lessonMinorSadCard3,
  'lessonMinorSadQuestion' => l10n.lessonMinorSadQuestion,
  'lessonMinorSadOption1' => l10n.lessonMinorSadOption1,
  'lessonMinorSadOption2' => l10n.lessonMinorSadOption2,
  'lessonMinorSadOption3' => l10n.lessonMinorSadOption3,
  'lessonOctaveTitle' => l10n.lessonOctaveTitle,
  'lessonOctaveCard1' => l10n.lessonOctaveCard1,
  'lessonOctaveCard2' => l10n.lessonOctaveCard2,
  'lessonOctaveCard3' => l10n.lessonOctaveCard3,
  'lessonOctaveQuestion' => l10n.lessonOctaveQuestion,
  'lessonOctaveOption1' => l10n.lessonOctaveOption1,
  'lessonOctaveOption2' => l10n.lessonOctaveOption2,
  'lessonOctaveOption3' => l10n.lessonOctaveOption3,
  'lessonCapoTitle' => l10n.lessonCapoTitle,
  'lessonCapoCard1' => l10n.lessonCapoCard1,
  'lessonCapoCard2' => l10n.lessonCapoCard2,
  'lessonCapoCard3' => l10n.lessonCapoCard3,
  'lessonCapoQuestion' => l10n.lessonCapoQuestion,
  'lessonCapoOption1' => l10n.lessonCapoOption1,
  'lessonCapoOption2' => l10n.lessonCapoOption2,
  'lessonCapoOption3' => l10n.lessonCapoOption3,
  _ => key,
};

/// ARB key of a chooseAnswer option id: `up` → `exerciseOptionUp`.
String optionKey(String option) =>
    'exerciseOption${option[0].toUpperCase()}${option.substring(1)}';
