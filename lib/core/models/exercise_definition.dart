import 'package:tonica/core/models/instrument.dart';
import 'package:tonica/core/models/json_reader.dart';

/// The four kinds of game. Add a new one only if no existing kind fits.
enum ExerciseKind { playNote, chooseAnswer, playSequence, playChord }

/// How a target note is presented.
enum Stimulus { sound, visual, soundAndVisual }

/// The kind of question a `chooseAnswer` exercise asks.
enum ChooseAnswerQuestionType { pitchDirection }

/// An inclusive range of MIDI notes.
class MidiRange {
  const MidiRange(this.lowMidi, this.highMidi)
    : assert(lowMidi <= highMidi, 'lowMidi must be <= highMidi');

  factory MidiRange.fromJson(JsonReader r) {
    final low = r.midi('lowMidi');
    final high = r.midi('highMidi');
    if (low > high) throw FormatException('${r.path}: lowMidi > highMidi');
    return MidiRange(low, high);
  }

  final int lowMidi;
  final int highMidi;

  bool contains(int midi) => midi >= lowMidi && midi <= highMidi;

  Map<String, Object?> toJson() => {'lowMidi': lowMidi, 'highMidi': highMidi};
}

/// One game, read from a JSON file in `content/exercises/`.
///
/// Fields shared by every kind live here; the rest are in [params], whose
/// subtype matches [kind].
class ExerciseDefinition {
  const ExerciseDefinition({
    required this.id,
    required this.titleKey,
    required this.instructionsKey,
    required this.instruments,
    required this.questionCount,
    required this.params,
    this.titleKeyByInstrument = const {},
    this.version = 1,
  });

  factory ExerciseDefinition.fromJson(Object? json) {
    final r = JsonReader(json, 'exercise');
    final id = r.string('id');
    if (!idPattern.hasMatch(id)) {
      throw FormatException('exercise.id: expected category.kebab-name: $id');
    }
    final version = r.integer('version');
    if (version != 1) throw FormatException('exercise.version: $version');
    final instruments = r.list(
      'instruments',
      (item, path) => enumByName(Instrument.values, item, path),
    );
    if (instruments.isEmpty) throw const FormatException('no instruments');
    final questionCount = r.integer('questionCount');
    if (questionCount < 1 || questionCount > 50) {
      throw FormatException('exercise.questionCount: $questionCount');
    }
    final titles = r.has('titleKeyByInstrument')
        ? r.object('titleKeyByInstrument')
        : null;
    return ExerciseDefinition(
      id: id,
      version: version,
      titleKey: r.string('titleKey'),
      titleKeyByInstrument: {
        if (titles != null)
          for (final name in r.keysOf('titleKeyByInstrument'))
            enumByName(Instrument.values, name, titles.path): titles.string(
              name,
            ),
      },
      instructionsKey: r.string('instructionsKey'),
      instruments: instruments,
      questionCount: questionCount,
      params: ExerciseParams._fromJson(r),
    ).._checkNoteRanges();
  }

  /// `category.kebab-name`, e.g. `ear.note-catch`.
  static final idPattern = RegExp(r'^[a-z]+\.[a-z0-9]+(-[a-z0-9]+)*$');

  final String id;
  final int version;

  /// ARB key of the title, e.g. `exerciseNoteCatchTitle`.
  final String titleKey;

  /// Per-instrument title ("Encuentra la tecla" for piano).
  final Map<Instrument, String> titleKeyByInstrument;
  final String instructionsKey;
  final List<Instrument> instruments;
  final int questionCount;
  final ExerciseParams params;

  ExerciseKind get kind => params.kind;

  String titleKeyFor(Instrument instrument) =>
      titleKeyByInstrument[instrument] ?? titleKey;

  // Returns nothing; called with `..` (cascade) right after construction.
  void _checkNoteRanges() {
    final ranges = switch (params) {
      PlayNoteParams(:final noteRanges) => noteRanges,
      PlaySequenceParams(:final noteRanges) => noteRanges,
      _ => null,
    };
    if (ranges == null) return;
    for (final instrument in instruments) {
      if (!ranges.containsKey(instrument)) {
        throw FormatException(
          'exercise $id: missing noteRanges.${instrument.name}',
        );
      }
    }
  }

  /// The same exercise with fewer (or more) questions; the daily session
  /// uses it to fit several games into 5 minutes (RF-09).
  ExerciseDefinition withQuestionCount(int count) => ExerciseDefinition(
    id: id,
    version: version,
    titleKey: titleKey,
    titleKeyByInstrument: titleKeyByInstrument,
    instructionsKey: instructionsKey,
    instruments: instruments,
    questionCount: count,
    params: params,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'version': version,
    'kind': kind.name,
    'titleKey': titleKey,
    if (titleKeyByInstrument.isNotEmpty)
      'titleKeyByInstrument': {
        for (final MapEntry(:key, :value) in titleKeyByInstrument.entries)
          key.name: value,
      },
    'instructionsKey': instructionsKey,
    'instruments': [for (final i in instruments) i.name],
    'questionCount': questionCount,
    ...params.toJson(),
  };
}

/// The kind-specific part of an exercise.
///
/// `sealed` means every subtype is in this file, so a `switch` over
/// `ExerciseParams` must handle all four and the compiler checks it.
sealed class ExerciseParams {
  const ExerciseParams();

  factory ExerciseParams._fromJson(JsonReader r) {
    return switch (r.enumValue('kind', ExerciseKind.values)) {
      ExerciseKind.playNote => PlayNoteParams(
        stimulus: r.enumValue('stimulus', Stimulus.values),
        noteRanges: _readNoteRanges(r),
        isOctaveIgnored: r.boolean('isOctaveIgnored'),
        toleranceCents: _readTolerance(r),
      ),
      ExerciseKind.chooseAnswer => ChooseAnswerParams(
        questionType: r.enumValue(
          'questionType',
          ChooseAnswerQuestionType.values,
        ),
        range: MidiRange.fromJson(r.object('range')),
        minIntervalSemitones: r.integer('minIntervalSemitones'),
        maxIntervalSemitones: r.integer('maxIntervalSemitones'),
      ),
      ExerciseKind.playSequence => PlaySequenceParams(
        stimulus: r.enumValue('stimulus', Stimulus.values),
        noteRanges: _readNoteRanges(r),
        sequenceLength: r.integer('sequenceLength'),
      ),
      ExerciseKind.playChord => PlayChordParams(
        chords: r.list('chords', (item, path) {
          if (item is String && item.isNotEmpty) return item;
          throw FormatException('$path: expected a chord symbol');
        }),
      ),
    };
  }

  ExerciseKind get kind;
  Map<String, Object?> toJson();

  static Map<Instrument, MidiRange> _readNoteRanges(JsonReader r) {
    final ranges = r.object('noteRanges');
    return {
      for (final name in r.keysOf('noteRanges'))
        enumByName(Instrument.values, name, ranges.path): MidiRange.fromJson(
          ranges.object(name),
        ),
    };
  }

  static double _readTolerance(JsonReader r) {
    final cents = r.number('toleranceCents');
    if (cents < 0 || cents > 50) {
      throw FormatException('exercise.toleranceCents out of 0–50: $cents');
    }
    return cents;
  }

  static Map<String, Object?> _rangesToJson(Map<Instrument, MidiRange> r) => {
    for (final MapEntry(:key, :value) in r.entries) key.name: value.toJson(),
  };
}

/// Play the note you hear or see ("Atrapa la nota" / "Encuentra la tecla").
final class PlayNoteParams extends ExerciseParams {
  const PlayNoteParams({
    required this.stimulus,
    required this.noteRanges,
    required this.isOctaveIgnored,
    required this.toleranceCents,
  });

  final Stimulus stimulus;
  final Map<Instrument, MidiRange> noteRanges;

  /// Accept the right note in any octave (the mic often hears octaves).
  final bool isOctaveIgnored;

  /// Max deviation accepted from the mic. MIDI and touch are always 0.
  final double toleranceCents;

  @override
  ExerciseKind get kind => ExerciseKind.playNote;

  @override
  Map<String, Object?> toJson() => {
    'stimulus': stimulus.name,
    'noteRanges': ExerciseParams._rangesToJson(noteRanges),
    'isOctaveIgnored': isOctaveIgnored,
    'toleranceCents': toleranceCents,
  };
}

/// Pick one answer after a stimulus ("¿Sube o baja?").
final class ChooseAnswerParams extends ExerciseParams {
  const ChooseAnswerParams({
    required this.questionType,
    required this.range,
    required this.minIntervalSemitones,
    required this.maxIntervalSemitones,
  });

  final ChooseAnswerQuestionType questionType;
  final MidiRange range;
  final int minIntervalSemitones;
  final int maxIntervalSemitones;

  @override
  ExerciseKind get kind => ExerciseKind.chooseAnswer;

  @override
  Map<String, Object?> toJson() => {
    'questionType': questionType.name,
    'range': range.toJson(),
    'minIntervalSemitones': minIntervalSemitones,
    'maxIntervalSemitones': maxIntervalSemitones,
  };
}

/// Play notes in order. Defined now; evaluated in a later phase.
final class PlaySequenceParams extends ExerciseParams {
  const PlaySequenceParams({
    required this.stimulus,
    required this.noteRanges,
    required this.sequenceLength,
  });

  final Stimulus stimulus;
  final Map<Instrument, MidiRange> noteRanges;
  final int sequenceLength;

  @override
  ExerciseKind get kind => ExerciseKind.playSequence;

  @override
  Map<String, Object?> toJson() => {
    'stimulus': stimulus.name,
    'noteRanges': ExerciseParams._rangesToJson(noteRanges),
    'sequenceLength': sequenceLength,
  };
}

/// Play a chord. Defined now; evaluated in a later phase.
final class PlayChordParams extends ExerciseParams {
  const PlayChordParams({required this.chords});

  /// Chord symbols such as `C`, `Am`, `G7`.
  final List<String> chords;

  @override
  ExerciseKind get kind => ExerciseKind.playChord;

  @override
  Map<String, Object?> toJson() => {'chords': chords};
}
