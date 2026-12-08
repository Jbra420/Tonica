import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:tonica/core/models/instrument.dart';
import 'package:tonica/core/models/profile.dart';
import 'package:tonica/features/exercise/exercise_screen.dart';
import 'package:tonica/features/home/home_screen.dart';
import 'package:tonica/features/onboarding/onboarding_screen.dart';
import 'package:tonica/features/piano/piano_screen.dart';
import 'package:tonica/features/tuner/tuner_screen.dart';

/// Paths, in one place so screens never hard-code them.
abstract final class Routes {
  static const home = '/';
  static const onboarding = '/onboarding';
  static const tuner = '/tuner';
  static const piano = '/piano';

  /// `/exercise/ear.note-catch?instrument=piano&level=beginner`
  static String exercise(
    String id, {
    required Instrument instrument,
    SkillLevel level = SkillLevel.beginner,
  }) => Uri(
    path: '/exercise/$id',
    queryParameters: {'instrument': instrument.name, 'level': level.name},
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
          onOpenExercise: (id, profile) => context.push(
            Routes.exercise(
              id,
              instrument: profile.instrument,
              level: profile.level,
            ),
          ),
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
        path: '/exercise/:id',
        builder: (context, state) {
          final query = state.uri.queryParameters;
          return ExerciseScreen(
            exerciseId: state.pathParameters['id']!,
            // `asNameMap()` turns an enum into {'guitar': Instrument.guitar…}.
            instrument:
                Instrument.values.asNameMap()[query['instrument']] ??
                Instrument.piano,
            level:
                SkillLevel.values.asNameMap()[query['level']] ??
                SkillLevel.beginner,
            onExit: context.pop,
          );
        },
      ),
    ],
  );
}
