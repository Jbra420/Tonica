import 'package:tonica/core/models/exercise_definition.dart';
import 'package:tonica/core/models/instrument.dart';
import 'package:tonica/core/models/json_reader.dart';

/// A one-minute lesson (RF-14), read from `content/lessons/`: a few short
/// cards, some with a sound example, and one question at the end. Every
/// text is an ARB key, so the words live in `app_es.arb`.
class Lesson {
  const Lesson({
    required this.id,
    required this.titleKey,
    required this.instruments,
    required this.cards,
    required this.question,
    this.version = 1,
  });

  factory Lesson.fromJson(Object? json) {
    final r = JsonReader(json, 'lesson');
    final id = r.string('id');
    if (!id.startsWith('lesson.') ||
        !ExerciseDefinition.idPattern.hasMatch(id)) {
      throw FormatException('lesson.id: expected lesson.kebab-name: $id');
    }
    final version = r.integer('version');
    if (version != 1) throw FormatException('lesson.version: $version');
    final instruments = r.list(
      'instruments',
      (item, path) => enumByName(Instrument.values, item, path),
    );
    if (instruments.isEmpty) throw const FormatException('no instruments');
    final cards = r.list(
      'cards',
      (item, path) => LessonCard.fromJson(JsonReader(item, path)),
    );
    if (cards.isEmpty || cards.length > 5) {
      throw FormatException('lesson.cards: expected 1–5, got ${cards.length}');
    }
    return Lesson(
      id: id,
      version: version,
      titleKey: r.string('titleKey'),
      instruments: instruments,
      cards: cards,
      question: LessonQuestion.fromJson(r.object('question')),
    );
  }

  /// `lesson.kebab-name`, e.g. `lesson.minor-sad`. Its answer is saved as
  /// an attempt with this id.
  final String id;
  final int version;
  final String titleKey;
  final List<Instrument> instruments;
  final List<LessonCard> cards;
  final LessonQuestion question;

  /// Every ARB key the lesson names (checked by the content test).
  List<String> get textKeys => [
    titleKey,
    for (final card in cards) card.textKey,
    question.promptKey,
    ...question.optionKeys,
  ];

  Map<String, Object?> toJson() => {
    'id': id,
    'version': version,
    'titleKey': titleKey,
    'instruments': [for (final i in instruments) i.name],
    'cards': [for (final card in cards) card.toJson()],
    'question': question.toJson(),
  };
}

/// One screen of a lesson: a text and, optionally, notes to hear.
class LessonCard {
  const LessonCard({
    required this.textKey,
    this.exampleMidis = const [],
    this.isExampleChord = false,
  });

  factory LessonCard.fromJson(JsonReader r) => LessonCard(
    textKey: r.string('textKey'),
    exampleMidis: r.has('exampleMidis')
        ? r.list('exampleMidis', (item, path) {
            if (item is int && item >= 0 && item <= 127) return item;
            throw FormatException('$path: expected a MIDI note 0–127');
          })
        : const [],
    isExampleChord: r.has('isExampleChord') && r.boolean('isExampleChord'),
  );

  final String textKey;

  /// Played in order, or together when [isExampleChord].
  final List<int> exampleMidis;
  final bool isExampleChord;

  bool get hasExample => exampleMidis.isNotEmpty;

  Map<String, Object?> toJson() => {
    'textKey': textKey,
    if (hasExample) 'exampleMidis': exampleMidis,
    if (isExampleChord) 'isExampleChord': true,
  };
}

/// The closing question. Options are ARB keys; the screen shuffles them.
class LessonQuestion {
  const LessonQuestion({
    required this.promptKey,
    required this.optionKeys,
    required this.correctOptionKey,
  });

  factory LessonQuestion.fromJson(JsonReader r) {
    final options = r.list('optionKeys', (item, path) {
      if (item is String && item.isNotEmpty) return item;
      throw FormatException('$path: expected an ARB key');
    });
    final correct = r.string('correctOptionKey');
    if (options.length < 2 || !options.contains(correct)) {
      throw FormatException(
        '${r.path}: needs 2+ options including correctOptionKey',
      );
    }
    return LessonQuestion(
      promptKey: r.string('promptKey'),
      optionKeys: options,
      correctOptionKey: correct,
    );
  }

  final String promptKey;
  final List<String> optionKeys;
  final String correctOptionKey;

  Map<String, Object?> toJson() => {
    'promptKey': promptKey,
    'optionKeys': optionKeys,
    'correctOptionKey': correctOptionKey,
  };
}
