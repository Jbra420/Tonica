import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:tonica/core/models/instrument.dart';
import 'package:tonica/core/models/profile.dart';
import 'package:tonica/features/exercise/daily_session_screen.dart';
import 'package:tonica/features/exercise/exercise_screen.dart';
import 'package:tonica/features/home/home_screen.dart';
import 'package:tonica/features/lessons/lesson_screen.dart';
import 'package:tonica/features/onboarding/onboarding_screen.dart';
import 'package:tonica/features/piano/piano_screen.dart';
import 'package:tonica/features/tuner/tuner_screen.dart';

/// Paths, in one place so screens never hard-code them.
abstract final class Routes {
  static const home = '/';
  static const onboarding = '/onboarding';
  static const tuner = '/tuner';
  static const piano = '/piano';

  /// `/session?instrument=guitar&level=beginner` (RF-09).
  static String session({
    required Instrument instrument,
    required SkillLevel level,
  }) => Uri(
    path: '/session',
    queryParameters: {'instrument': instrument.name, 'level': level.name},
  ).toString();

  /// `/exercise/ear.note-catch?instrument=piano&level=beginner`
  static String exercise(
    String id, {
    required Instrument instrument,
    SkillLevel level = SkillLevel.beginner,
  }) => Uri(
    path: '/exercise/$id',
    queryParameters: {'instrument': instrument.name, 'level': level.name},
  ).toString();

  /// `/lesson/lesson.octave?instrument=guitar` (RF-14).
  static String lesson(String id, {required Instrument instrument}) => Uri(
    path: '/lesson/$id',
    queryParameters: {'instrument': instrument.name},
  ).toString();
}

/// All routes of the app. Screens come from `features/`; this file only
/// decides which path shows which screen. Without a [profile] every path
/// leads to onboarding (RF-01); `refreshListenable` re-checks that as
/// soon as onboarding saves one.
GoRouter buildRouter(ValueListenable<Profile?> profile) {
  return GoRouter(
    refreshListenable: profile,
    redirect: (context, state) =>
        profile.value == null && state.matchedLocation != Routes.onboarding
        ? Routes.onboarding
        : null,
    routes: [
      GoRoute(
        path: Routes.home,
        builder: (context, state) => HomeScreen(
          onOpenTuner: () => context.push(Routes.tuner),
          onOpenPiano: () => context.push(Routes.piano),
          onStartSession: (profile) => context.push(
            Routes.session(
              instrument: profile.instrument,
              level: profile.level,
            ),
          ),
          onOpenExercise: (id, profile) => context.push(
            Routes.exercise(
              id,
              instrument: profile.instrument,
              level: profile.level,
            ),
          ),
          onOpenLesson: (id, profile) =>
              context.push(Routes.lesson(id, instrument: profile.instrument)),
          onEditProfile: () => context.push(Routes.onboarding),
        ),
      ),
      GoRoute(
        path: Routes.onboarding,
        builder: (context, state) => OnboardingScreen(
          onDone: () => context.canPop() ? context.pop() : context.go('/'),
        ),
      ),
      GoRoute(
        path: Routes.tuner,
        builder: (context, state) => const TunerScreen(),
      ),
      GoRoute(
        path: Routes.piano,
        builder: (context, state) => const PianoScreen(),
      ),
      GoRoute(
        path: '/session',
        builder: (context, state) {
          final query = state.uri.queryParameters;
          return DailySessionScreen(
            instrument: _instrument(query),
            level: _level(query),
            // Tuning comes from the tuner feature; composed here.
            tuneStep: (onDone) => TunerScreen(onDone: onDone),
            onExit: context.pop,
          );
        },
      ),
      GoRoute(
        path: '/exercise/:id',
        builder: (context, state) {
          final query = state.uri.queryParameters;
          return ExerciseScreen(
            exerciseId: state.pathParameters['id']!,
            instrument: _instrument(query),
            level: _level(query),
            onExit: context.pop,
          );
        },
      ),
      GoRoute(
        path: '/lesson/:id',
        builder: (context, state) => LessonScreen(
          lessonId: state.pathParameters['id']!,
          instrument: _instrument(state.uri.queryParameters),
          onExit: context.pop,
        ),
      ),
    ],
  );
}

// `asNameMap()` turns an enum into {'guitar': Instrument.guitar…}.
Instrument _instrument(Map<String, String> query) =>
    Instrument.values.asNameMap()[query['instrument']] ?? Instrument.piano;

SkillLevel _level(Map<String, String> query) =>
    SkillLevel.values.asNameMap()[query['level']] ?? SkillLevel.beginner;
