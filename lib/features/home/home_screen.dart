import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:tonica/core/models/attempt.dart';
import 'package:tonica/core/models/exercise_definition.dart';
import 'package:tonica/core/models/instrument.dart';
import 'package:tonica/core/models/lesson.dart';
import 'package:tonica/core/models/profile.dart';
import 'package:tonica/core/progress/lessons.dart';
import 'package:tonica/core/progress/progress_summary.dart';
import 'package:tonica/data/attempt_repository.dart';
import 'package:tonica/data/exercise_catalog.dart';
import 'package:tonica/data/lesson_catalog.dart';
import 'package:tonica/data/profile_repository.dart';
import 'package:tonica/features/home/reminder_sheet.dart';
import 'package:tonica/features/home/share_data_sheet.dart';
import 'package:tonica/l10n/app_localizations.dart';
import 'package:tonica/platform/daily_reminder.dart';
import 'package:tonica/ui/inject.dart';
import 'package:tonica/ui/l10n_lookup.dart';
import 'package:tonica/ui/mascot/mascot.dart';
import 'package:tonica/ui/theme/tonica_colors.dart';
import 'package:tonica/ui/widgets/bouncy_button.dart';
import 'package:tonica/ui/widgets/tonica_scaffold.dart';

/// Home: level, XP, daily goal and streak (all computed from the saved
/// attempts), Tono's mood for the day, the games for the player's
/// instrument and the tools.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    required this.onOpenTuner,
    required this.onOpenPiano,
    required this.onStartSession,
    required this.onOpenExercise,
    required this.onOpenLesson,
    required this.onEditProfile,
    super.key,
  });

  final VoidCallback onOpenTuner;
  final VoidCallback onOpenPiano;

  /// The 5-minute daily session (RF-09).
  final ValueChanged<Profile> onStartSession;
  final void Function(String exerciseId, Profile profile) onOpenExercise;
  final void Function(String lessonId, Profile profile) onOpenLesson;
  final VoidCallback onEditProfile;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final ProfileRepository _profiles = Inject.of<ProfileRepository>(
    context,
  );
  late final Stream<List<Attempt>> _attempts = Inject.of<AttemptRepository>(
    context,
  ).watchAll();
  late final Future<List<ExerciseDefinition>> _exercises =
      Inject.of<ExerciseCatalog>(context).all();
  late final Future<List<Lesson>> _lessons = Inject.of<LessonCatalog>(context)
      .all();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ValueListenableBuilder(
      valueListenable: _profiles.current,
      builder: (context, profile, _) {
        if (profile == null) return const TonicaScaffold(body: SizedBox());
        return TonicaScaffold(
          body: StreamBuilder(
            stream: _attempts,
            builder: (context, snapshot) {
              final summary = summarizeProgress(
                snapshot.data ?? const [],
                DateTime.now(),
              );
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                children: [
                  _ProgressHeader(
                    summary: summary,
                    onEditProfile: widget.onEditProfile,
                  ),
                  const SizedBox(height: 8),
                  _TodayCard(summary: summary),
                  const SizedBox(height: 16),
                  _SessionCard(
                    subtitle: profile.instrument == Instrument.guitar
                        ? l10n.homeSessionSubtitle
                        : l10n.homeSessionSubtitlePiano,
                    onTap: () => widget.onStartSession(profile),
                  ),
                  if (Inject.of<DailyReminder>(context).isSupported)
                    _ReminderButton(minutes: profile.reminderMinutes),
                  const SizedBox(height: 24),
                  Text(l10n.homeGamesTitle, style: _titleStyle(context)),
                  const SizedBox(height: 12),
                  FutureBuilder(
                    future: _exercises,
                    builder: (context, snapshot) => Column(
                      children: [
                        // Data-driven: a new JSON in content/exercises/
                        // shows up here without touching this screen.
                        for (final exercise
                            in snapshot.data ?? const <ExerciseDefinition>[])
                          if (exercise.instruments.contains(profile.instrument))
                            _GameCard(
                              title: textForKey(
                                l10n,
                                exercise.titleKeyFor(profile.instrument),
                              ),
                              subtitle: textForKey(
                                l10n,
                                exercise.instructionsKey,
                              ),
                              icon: switch (exercise.params) {
                                ChooseAnswerParams(
                                  questionType: ChooseAnswerQuestionType
                                      .chordQuality,
                                ) =>
                                  Icons.theater_comedy_rounded,
                                ChooseAnswerParams() => Icons.swap_vert_rounded,
                                PlayNoteParams(isHold: true) =>
                                  Icons.graphic_eq_rounded,
                                PlayNoteParams(stimulus: Stimulus.staff) =>
                                  Icons.queue_music_rounded,
                                _ => Icons.music_note_rounded,
                              },
                              color: switch (exercise.params) {
                                ChooseAnswerParams() => TonicaColors.listening,
                                PlayNoteParams(isHold: true) =>
                                  TonicaColors.correct,
                                PlayNoteParams(stimulus: Stimulus.staff) =>
                                  TonicaColors.amber,
                                _ => TonicaColors.blush,
                              },
                              onTap: () =>
                                  widget.onOpenExercise(exercise.id, profile),
                            ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(l10n.homeLessonsTitle, style: _titleStyle(context)),
                  const SizedBox(height: 12),
                  FutureBuilder(
                    future: _lessons,
                    builder: (context, lessons) {
                      final done = completedLessonIds(
                        snapshot.data ?? const [],
                      );
                      return Column(
                        children: [
                          for (final lesson in lessons.data ?? const <Lesson>[])
                            if (lesson.instruments.contains(profile.instrument))
                              _GameCard(
                                title: textForKey(l10n, lesson.titleKey),
                                subtitle: l10n.homeLessonLength,
                                icon: Icons.lightbulb_rounded,
                                color: TonicaColors.amber,
                                isDone: done.contains(lesson.id),
                                onTap: () =>
                                    widget.onOpenLesson(lesson.id, profile),
                              ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  Text(l10n.homeToolsTitle, style: _titleStyle(context)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: [
                      if (profile.instrument == Instrument.guitar)
                        BouncyButton(
                          label: l10n.homeTunerButton,
                          icon: Icons.graphic_eq,
                          color: TonicaColors.surfaceHigh,
                          foregroundColor: TonicaColors.text,
                          onPressed: widget.onOpenTuner,
                        ),
                      BouncyButton(
                        label: l10n.homePianoButton,
                        icon: Icons.piano,
                        color: TonicaColors.surfaceHigh,
                        foregroundColor: TonicaColors.text,
                        onPressed: widget.onOpenPiano,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: TextButton(
                      onPressed: () => showShareDataSheet(
                        context,
                        profile: profile,
                        attempts: snapshot.data ?? const [],
                      ).ignore(),
                      child: Text(l10n.shareDataTitle),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  TextStyle? _titleStyle(BuildContext context) =>
      Theme.of(context).textTheme.titleLarge;
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({required this.summary, required this.onEditProfile});

  final ProgressSummary summary;
  final VoidCallback onEditProfile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: TonicaColors.amber,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            l10n.homeLevel(summary.level),
            style: text.titleSmall?.copyWith(color: TonicaColors.night),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: summary.levelProgress),
                  duration: const Duration(milliseconds: 800),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) => LinearProgressIndicator(
                    value: value,
                    minHeight: 10,
                    color: TonicaColors.amber,
                    backgroundColor: TonicaColors.surfaceHigh,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.homeXpProgress(summary.totalXp, summary.nextLevelXp),
                style: text.bodySmall?.copyWith(color: TonicaColors.textMuted),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        // Tapping the streak shows how many rest days are left (RF-10).
        Tooltip(
          message: l10n.homeRestDaysLeft(summary.restDaysLeftThisWeek),
          triggerMode: TooltipTriggerMode.tap,
          child: Row(
            children: [
              Icon(
                Icons.local_fire_department,
                color: summary.dayStreak > 0
                    ? TonicaColors.amberDeep
                    : TonicaColors.textMuted,
              ),
              Text(
                l10n.homeDayStreak(summary.dayStreak),
                style: text.titleSmall,
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: l10n.homeEditProfile,
          icon: const Icon(Icons.tune_rounded),
          onPressed: onEditProfile,
        ),
      ],
    );
  }
}

/// Tono and the ring of today's goal.
class _TodayCard extends StatefulWidget {
  const _TodayCard({required this.summary});

  final ProgressSummary summary;

  @override
  State<_TodayCard> createState() => _TodayCardState();
}

class _TodayCardState extends State<_TodayCard> {
  /// Tapping Tono makes it jump for a moment.
  bool _isPoked = false;
  Timer? _pokeTimer;

  void _poke() {
    _pokeTimer?.cancel();
    setState(() => _isPoked = true);
    _pokeTimer = Timer(
      const Duration(milliseconds: 900),
      () => setState(() => _isPoked = false),
    );
  }

  @override
  void dispose() {
    _pokeTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final summary = widget.summary;
    final isGoalDone = summary.dailyGoalProgress >= 1;
    final (mood, greeting) = switch (summary.todayXp) {
      0 => (MascotMood.idle, l10n.homeGreetingFresh),
      _ when isGoalDone => (MascotMood.celebrate, l10n.homeGreetingGoalDone),
      _ => (MascotMood.happy, l10n.homeGreetingKeepGoing),
    };
    return Column(
      children: [
        GestureDetector(
          onTap: _poke,
          child: SizedBox(
            width: 220,
            height: 220,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: summary.dailyGoalProgress),
                    duration: const Duration(milliseconds: 1000),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) => CircularProgressIndicator(
                      value: value,
                      strokeWidth: 10,
                      strokeCap: StrokeCap.round,
                      color: isGoalDone
                          ? TonicaColors.correct
                          : TonicaColors.amber,
                      backgroundColor: TonicaColors.surfaceHigh,
                    ),
                  ),
                ),
                Mascot(mood: _isPoked ? MascotMood.celebrate : mood, size: 170),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: Text(
            greeting,
            key: ValueKey(greeting),
            style: text.titleLarge,
          ),
        ),
        Text(
          l10n.homeDailyGoal(summary.todayXp, dailyGoalXp),
          style: text.bodyMedium?.copyWith(color: TonicaColors.textMuted),
        ),
      ],
    );
  }
}

class _GameCard extends StatelessWidget {
  const _GameCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
    this.isDone = false,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  /// A finished lesson shows a check instead of the play button.
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: TonicaColors.surface,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(icon, color: TonicaColors.night, size: 32),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: text.titleMedium),
                      Text(
                        subtitle,
                        style: text.bodyMedium?.copyWith(
                          color: TonicaColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isDone)
                  Icon(
                    Icons.check_circle_rounded,
                    color: TonicaColors.correct,
                    size: 36,
                    semanticLabel: AppLocalizations.of(context).lessonDoneLabel,
                  )
                else
                  const Icon(
                    Icons.play_circle_fill_rounded,
                    color: TonicaColors.amber,
                    size: 36,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The main call to action: today's session, with a gentle pulse.
class _SessionCard extends StatefulWidget {
  const _SessionCard({required this.subtitle, required this.onTap});

  final String subtitle;
  final VoidCallback onTap;

  @override
  State<_SessionCard> createState() => _SessionCardState();
}

class _SessionCardState extends State<_SessionCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return ScaleTransition(
      scale: Tween<double>(
        begin: 1,
        end: 1.03,
      ).animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut)),
      child: Material(
        color: TonicaColors.amber,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: widget.onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Row(
              children: [
                const Icon(
                  Icons.wb_sunny_rounded,
                  color: TonicaColors.night,
                  size: 36,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.homeSessionTitle,
                        style: text.titleLarge?.copyWith(
                          color: TonicaColors.night,
                        ),
                      ),
                      Text(
                        widget.subtitle,
                        style: text.bodyMedium?.copyWith(
                          color: TonicaColors.night,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.play_circle_fill_rounded,
                  color: TonicaColors.night,
                  size: 40,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "Activar recordatorio diario" / "Recordatorio a las 19:00" (RF-11).
class _ReminderButton extends StatelessWidget {
  const _ReminderButton({required this.minutes});

  final int? minutes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final label = switch (minutes) {
      null => l10n.homeReminderOff,
      final m => l10n.homeReminderAt(
        TimeOfDay(hour: m ~/ 60, minute: m % 60).format(context),
      ),
    };
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => showReminderSheet(context).ignore(),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              minutes == null
                  ? Icons.notifications_none_rounded
                  : Icons.notifications_active_rounded,
              color: TonicaColors.amber,
            ),
            const SizedBox(width: 8),
            // Wraps instead of overflowing on narrow phones.
            Flexible(
              child: Text(
                label,
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(color: TonicaColors.amber),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
