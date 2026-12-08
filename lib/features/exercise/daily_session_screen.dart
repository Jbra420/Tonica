import 'package:material_ui/material_ui.dart';
import 'package:tonica/core/models/attempt.dart';
import 'package:tonica/core/models/instrument.dart';
import 'package:tonica/core/progress/daily_session_plan.dart';
import 'package:tonica/core/progress/progress_summary.dart';
import 'package:tonica/data/attempt_repository.dart';
import 'package:tonica/data/exercise_catalog.dart';
import 'package:tonica/features/exercise/exercise_session.dart';
import 'package:tonica/l10n/app_localizations.dart';
import 'package:tonica/ui/inject.dart';
import 'package:tonica/ui/l10n_lookup.dart';
import 'package:tonica/ui/mascot/mascot.dart';
import 'package:tonica/ui/theme/tonica_colors.dart';
import 'package:tonica/ui/widgets/bouncy_button.dart';
import 'package:tonica/ui/widgets/tonica_scaffold.dart';

/// The 5-minute daily session (RF-09): Tono presents today's plan, then
/// the steps run one after another with a slide between them, and a
/// closing screen shows the session's score, XP and streak.
///
/// Tuning lives in another feature, so the app passes it in as
/// [tuneStep] (features don't import each other).
class DailySessionScreen extends StatefulWidget {
  const DailySessionScreen({
    required this.instrument,
    required this.level,
    required this.tuneStep,
    required this.onExit,
    super.key,
  });

  final Instrument instrument;
  final SkillLevel level;
  final Widget Function(VoidCallback onDone) tuneStep;
  final VoidCallback onExit;

  @override
  State<DailySessionScreen> createState() => _DailySessionScreenState();
}

class _DailySessionScreenState extends State<DailySessionScreen> {
  late final AttemptRepository _repository = Inject.of<AttemptRepository>(
    context,
  );
  late final ExerciseCatalog _catalog = Inject.of<ExerciseCatalog>(context);

  /// Everything saved before this session; the plan and the streak are
  /// computed from it.
  List<Attempt> _history = const [];
  final List<Attempt> _sessionAttempts = [];
  List<SessionStep>? _plan;

  /// -1 is the intro; `_plan.length` is the closing screen.
  int _stepIndex = -1;

  /// Bumped by "Otra sesión" so every step widget is rebuilt fresh.
  int _round = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // `Inject.of` can't run in initState; this runs right after it.
    if (_plan == null) _loadPlan().ignore();
  }

  Future<void> _loadPlan() async {
    // "Otra sesión" must see the answers just given.
    await Future.wait(_pendingSaves);
    _pendingSaves.clear();
    final exercises = await _catalog.all();
    final history = await _repository.watchAll().first;
    if (!mounted) return;
    setState(() {
      _history = history;
      _plan = planDailySession(
        instrument: widget.instrument,
        exercises: exercises,
        attempts: history,
      );
    });
  }

  void _next() => setState(() => _stepIndex++);

  final List<Future<void>> _pendingSaves = [];

  void _onAttempt(Attempt attempt) {
    if (attempt.isTrusted) {
      // "La toqué bien" replaces the answer it corrects.
      _sessionAttempts.removeWhere(
        (a) =>
            a.createdAtMs == attempt.createdAtMs &&
            a.exerciseId == attempt.exerciseId,
      );
    }
    _sessionAttempts.add(attempt);
    // Saved right away (RF-08): leaving mid-session keeps what was played.
    _pendingSaves.add(_repository.add(attempt));
  }

  /// "Otra sesión": a fresh plan from the updated history.
  void _again() {
    setState(() {
      _sessionAttempts.clear();
      _plan = null;
      _round++;
      _stepIndex = -1;
    });
    _loadPlan().ignore();
  }

  @override
  Widget build(BuildContext context) {
    final plan = _plan;
    if (plan == null) {
      return const TonicaScaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    final Widget child;
    if (_stepIndex < 0) {
      child = _Intro(
        plan: plan,
        instrument: widget.instrument,
        onStart: _next,
        onExit: widget.onExit,
      );
    } else if (_stepIndex >= plan.length) {
      child = _Closing(
        sessionAttempts: _sessionAttempts,
        allAttempts: [..._history, ..._sessionAttempts],
        onAgain: _again,
        onExit: widget.onExit,
      );
    } else {
      final step = plan[_stepIndex];
      child = switch (step.exercise) {
        null => widget.tuneStep(_next),
        final exercise => ExerciseSession(
          definition: exercise,
          instrument: widget.instrument,
          level: widget.level,
          onNext: _next,
          onExit: widget.onExit,
          onAttempt: _onAttempt,
        ),
      };
    }
    // Each step slides in from the right while the last one fades out.
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 450),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, animation) => SlideTransition(
        position: Tween(
          begin: const Offset(0.25, 0),
          end: Offset.zero,
        ).animate(animation),
        child: FadeTransition(opacity: animation, child: child),
      ),
      child: KeyedSubtree(key: ValueKey('$_round-$_stepIndex'), child: child),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro({
    required this.plan,
    required this.instrument,
    required this.onStart,
    required this.onExit,
  });

  final List<SessionStep> plan;
  final Instrument instrument;
  final VoidCallback onStart;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return TonicaScaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Mascot(mood: MascotMood.happy, size: 150),
              const SizedBox(height: 8),
              Text(l10n.sessionIntroTitle, style: text.headlineMedium),
              Text(
                l10n.sessionIntroBody,
                style: text.bodyLarge?.copyWith(color: TonicaColors.textMuted),
              ),
              const SizedBox(height: 20),
              for (final (i, step) in plan.indexed)
                _StepTile(
                  index: i,
                  step: step,
                  title: switch (step.exercise) {
                    null => l10n.sessionTuneHint,
                    final e => textForKey(l10n, e.titleKeyFor(instrument)),
                  },
                ),
              const SizedBox(height: 24),
              BouncyButton(
                label: l10n.sessionStart,
                icon: Icons.play_arrow_rounded,
                onPressed: onStart,
              ),
              const SizedBox(height: 14),
              BouncyButton(
                label: l10n.resultsExit,
                color: TonicaColors.surfaceHigh,
                foregroundColor: TonicaColors.text,
                onPressed: onExit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One row of the plan; rows pop in one after another.
class _StepTile extends StatelessWidget {
  const _StepTile({
    required this.index,
    required this.step,
    required this.title,
  });

  final int index;
  final SessionStep step;
  final String title;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final (label, icon, color) = switch (step.block) {
      SessionBlock.tune => (
        l10n.sessionBlockTune,
        Icons.graphic_eq,
        TonicaColors.amber,
      ),
      SessionBlock.ear => (
        l10n.sessionBlockEar,
        Icons.hearing_rounded,
        TonicaColors.listening,
      ),
      SessionBlock.technique => (
        l10n.sessionBlockTechnique,
        Icons.music_note_rounded,
        TonicaColors.blush,
      ),
    };
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 400 + 200 * index),
      curve: Curves.easeOutBack,
      builder: (context, t, child) => Opacity(
        opacity: t.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, 24 * (1 - t)),
          child: child,
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: TonicaColors.surface,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color,
              child: Icon(icon, color: TonicaColors.night),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: text.titleMedium),
                  Text(
                    title,
                    style: text.bodyMedium?.copyWith(
                      color: TonicaColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Text('${index + 1}', style: text.titleLarge),
          ],
        ),
      ),
    );
  }
}

class _Closing extends StatelessWidget {
  const _Closing({
    required this.sessionAttempts,
    required this.allAttempts,
    required this.onAgain,
    required this.onExit,
  });

  final List<Attempt> sessionAttempts;
  final List<Attempt> allAttempts;
  final VoidCallback onAgain;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final now = DateTime.now();
    // Same rules as the home screen: XP and streak are always computed.
    final session = summarizeProgress(sessionAttempts, now);
    final overall = summarizeProgress(allAttempts, now);
    final correct = sessionAttempts.where((a) => a.isCorrect).length;
    return TonicaScaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Mascot(mood: MascotMood.celebrate, size: 170),
              const SizedBox(height: 8),
              Text(l10n.sessionDoneTitle, style: text.headlineMedium),
              const SizedBox(height: 16),
              if (sessionAttempts.isNotEmpty)
                Text(
                  l10n.resultsScore(correct, sessionAttempts.length),
                  style: text.titleLarge,
                ),
              Text(
                l10n.resultsXp(session.totalXp),
                style: text.titleMedium?.copyWith(color: TonicaColors.amber),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.local_fire_department,
                    color: TonicaColors.amberDeep,
                  ),
                  Text(
                    l10n.sessionDoneStreak(overall.dayStreak),
                    style: text.titleMedium,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                l10n.sessionTomorrow,
                textAlign: TextAlign.center,
                style: text.bodyLarge?.copyWith(color: TonicaColors.textMuted),
              ),
              const SizedBox(height: 28),
              BouncyButton(
                label: l10n.sessionAgain,
                icon: Icons.replay,
                onPressed: onAgain,
              ),
              const SizedBox(height: 14),
              BouncyButton(
                label: l10n.resultsExit,
                color: TonicaColors.surfaceHigh,
                foregroundColor: TonicaColors.text,
                onPressed: onExit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
