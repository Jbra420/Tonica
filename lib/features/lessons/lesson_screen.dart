import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:tonica/core/audio/tone_synth.dart';
import 'package:tonica/core/models/instrument.dart';
import 'package:tonica/core/models/lesson.dart';
import 'package:tonica/core/progress/lessons.dart';
import 'package:tonica/data/attempt_repository.dart';
import 'package:tonica/data/lesson_catalog.dart';
import 'package:tonica/l10n/app_localizations.dart';
import 'package:tonica/platform/synth.dart';
import 'package:tonica/ui/inject.dart';
import 'package:tonica/ui/l10n_lookup.dart';
import 'package:tonica/ui/mascot/mascot.dart';
import 'package:tonica/ui/theme/tonica_colors.dart';
import 'package:tonica/ui/widgets/bouncy_button.dart';
import 'package:tonica/ui/widgets/tonica_scaffold.dart';

/// A one-minute lesson (RF-14): Tono explains with a few cards, plays the
/// examples, and closes with one question whose answer is saved.
class LessonScreen extends StatefulWidget {
  const LessonScreen({
    required this.lessonId,
    required this.instrument,
    required this.onExit,
    super.key,
  });

  final String lessonId;
  final Instrument instrument;
  final VoidCallback onExit;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  late final Future<Lesson?> _lesson = Inject.of<LessonCatalog>(context)
      .byId(widget.lessonId);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _lesson,
      builder: (context, snapshot) {
        final lesson = snapshot.data;
        if (lesson != null) {
          return _LessonView(
            lesson: lesson,
            instrument: widget.instrument,
            onExit: widget.onExit,
          );
        }
        final isLoading = snapshot.connectionState != ConnectionState.done;
        return TonicaScaffold(
          body: Center(
            child: isLoading
                ? const CircularProgressIndicator()
                : Text(AppLocalizations.of(context).exerciseNotFound),
          ),
        );
      },
    );
  }
}

class _LessonView extends StatefulWidget {
  const _LessonView({
    required this.lesson,
    required this.instrument,
    required this.onExit,
  });

  final Lesson lesson;
  final Instrument instrument;
  final VoidCallback onExit;

  @override
  State<_LessonView> createState() => _LessonViewState();
}

class _LessonViewState extends State<_LessonView> {
  late final Synth _synth = Inject.of<Synth>(context);
  late final AttemptRepository _attempts = Inject.of<AttemptRepository>(
    context,
  );

  /// The options in a new order each time, so the answer isn't always
  /// in the same place.
  late final List<String> _options = [...widget.lesson.question.optionKeys]
    ..shuffle();
  final Stopwatch _questionTime = Stopwatch();
  int _step = 0;
  String? _chosen;
  bool _isPlaying = false;
  bool _hasStarted = false;

  List<LessonCard> get _cards => widget.lesson.cards;
  bool get _isQuestion => _step == _cards.length;

  ToneTimbre get _timbre => widget.instrument == Instrument.guitar
      ? ToneTimbre.guitar
      : ToneTimbre.piano;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // `Inject.of` can't run in initState; this runs right after it.
    if (_hasStarted) return;
    _hasStarted = true;
    _playExample();
  }

  void _playExample() {
    if (_isQuestion) return;
    final card = _cards[_step];
    if (!card.hasExample) return;
    setState(() => _isPlaying = true);
    final playing = card.isExampleChord
        ? _synth.playChord(card.exampleMidis, timbre: _timbre)
        : _synth.playSequence(card.exampleMidis, timbre: _timbre);
    unawaited(
      playing.whenComplete(() {
        // Tono keeps listening while the last note rings.
        Timer(const Duration(milliseconds: 600), () {
          if (mounted) setState(() => _isPlaying = false);
        });
      }),
    );
  }

  void _next() {
    setState(() => _step++);
    if (_isQuestion) {
      _questionTime.start();
    } else {
      _playExample();
    }
  }

  void _choose(String optionKey) {
    if (_chosen != null) return;
    _questionTime.stop();
    setState(() => _chosen = optionKey);
    _attempts
        .add(
          lessonAttempt(
            widget.lesson,
            instrument: widget.instrument,
            chosenOptionKey: optionKey,
            responseTimeMs: _questionTime.elapsedMilliseconds,
            nowMs: DateTime.now().millisecondsSinceEpoch,
          ),
        )
        .ignore();
  }

  MascotMood get _mood {
    if (_chosen case final chosen?) {
      return chosen == widget.lesson.question.correctOptionKey
          ? MascotMood.celebrate
          : MascotMood.sad;
    }
    if (_isQuestion) return MascotMood.thinking;
    return _isPlaying ? MascotMood.listening : MascotMood.happy;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // The title goes in the body: lesson titles are questions too long
    // for the app bar.
    return TonicaScaffold(
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            children: [
              Text(
                textForKey(l10n, widget.lesson.titleKey),
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              _StepDots(count: _cards.length + 1, current: _step),
              const SizedBox(height: 12),
              Mascot(mood: _mood, size: 120),
              const SizedBox(height: 12),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween(
                        begin: const Offset(0.25, 0),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: KeyedSubtree(
                    key: ValueKey(_step),
                    child: _isQuestion
                        ? _question(l10n)
                        : _card(l10n, _cards[_step]),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (!_isQuestion)
                BouncyButton(
                  label: l10n.lessonNext,
                  icon: Icons.arrow_forward_rounded,
                  onPressed: _next,
                )
              else if (_chosen != null)
                BouncyButton(
                  label: l10n.lessonDone,
                  icon: Icons.check_rounded,
                  onPressed: widget.onExit,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _card(AppLocalizations l10n, LessonCard card) {
    final text = Theme.of(context).textTheme;
    return SingleChildScrollView(
      child: Column(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: TonicaColors.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: TonicaColors.outline),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                textForKey(l10n, card.textKey),
                style: text.titleMedium?.copyWith(height: 1.4),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          if (card.hasExample) ...[
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: _isPlaying ? null : _playExample,
              icon: const Icon(Icons.volume_up_rounded),
              label: Text(l10n.lessonListen),
            ),
          ],
        ],
      ),
    );
  }

  Widget _question(AppLocalizations l10n) {
    final text = Theme.of(context).textTheme;
    final question = widget.lesson.question;
    final chosen = _chosen;
    return SingleChildScrollView(
      child: Column(
        children: [
          Text(
            l10n.lessonQuestionTitle,
            style: text.labelLarge?.copyWith(color: TonicaColors.amber),
          ),
          const SizedBox(height: 8),
          Text(
            textForKey(l10n, question.promptKey),
            style: text.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          for (final option in _options) ...[
            BouncyButton(
              label: textForKey(l10n, option),
              disabledColor: switch (chosen) {
                null => null,
                _ when option == question.correctOptionKey =>
                  TonicaColors.correct,
                _ when option == chosen => TonicaColors.wrong,
                _ => null,
              },
              onPressed: chosen == null ? () => _choose(option) : null,
            ),
            const SizedBox(height: 12),
          ],
          if (chosen != null)
            Text(
              chosen == question.correctOptionKey
                  ? l10n.lessonCorrect
                  : l10n.lessonWrong,
              style: text.titleMedium,
              textAlign: TextAlign.center,
            ),
        ],
      ),
    );
  }
}

class _StepDots extends StatelessWidget {
  const _StepDots({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: i == current ? 28 : 10,
            height: 10,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5),
              color: i <= current
                  ? TonicaColors.amber
                  : TonicaColors.surfaceHigh,
            ),
          ),
      ],
    );
  }
}
