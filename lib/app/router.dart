import 'package:go_router/go_router.dart';
import 'package:tonica/features/home/home_screen.dart';
import 'package:tonica/features/tuner/tuner_screen.dart';

/// Paths, in one place so screens never hard-code them.
abstract final class Routes {
  static const home = '/';
  static const tuner = '/tuner';
}

/// All routes of the app. Screens come from `features/`; this file only
/// decides which path shows which screen.
GoRouter buildRouter() {
  return GoRouter(
    routes: [
      GoRoute(
        path: Routes.home,
        builder: (context, state) =>
            HomeScreen(onOpenTuner: () => context.push(Routes.tuner)),
      ),
      GoRoute(
        path: Routes.tuner,
        builder: (context, state) => const TunerScreen(),
      ),
    ],
  );
}
