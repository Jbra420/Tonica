import 'package:go_router/go_router.dart';
import 'package:tonica/core/models/instrument.dart';
import 'package:tonica/features/exercise/exercise_screen.dart';
import 'package:tonica/features/home/home_screen.dart';
import 'package:tonica/features/piano/piano_screen.dart';
import 'package:tonica/features/tuner/tuner_screen.dart';

/// Paths, in one place so screens never hard-code them.
abstract final class Routes {
  static const home = '/';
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
/// decides which path shows which screen.
GoRouter buildRouter() {
  return GoRouter(
    routes: [
      GoRoute(
        path: Routes.home,
        builder: (context, state) => HomeScreen(
          onOpenTuner: () => context.push(Routes.tuner),
          onOpenPiano: () => context.push(Routes.piano),
          onOpenExercise: (id, instrument) =>
              context.push(Routes.exercise(id, instrument: instrument)),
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
