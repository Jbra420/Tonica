import 'package:go_router/go_router.dart';
import 'package:tonica/features/home/home_screen.dart';

/// All routes of the app. Screens come from `features/`; this file only
/// decides which path shows which screen.
GoRouter buildRouter() {
  return GoRouter(
    routes: [
      GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
    ],
  );
}
