import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoPageTransitionsBuilder;
import 'package:material_ui/material_ui.dart';
import 'package:tonica/ui/theme/tonica_colors.dart';

/// Builds the single app theme: dark stage, rounded Nunito type and
/// bouncy, pill-shaped buttons.
ThemeData buildTonicaTheme() {
  const scheme = ColorScheme.dark(
    primary: TonicaColors.amber,
    onPrimary: TonicaColors.night,
    secondary: TonicaColors.listening,
    onSecondary: TonicaColors.night,
    error: TonicaColors.wrong,
    surface: TonicaColors.surface,
    onSurface: TonicaColors.text,
    outline: TonicaColors.outline,
  );

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: 'Nunito',
    scaffoldBackgroundColor: TonicaColors.night,
  );

  final text = base.textTheme.apply(
    bodyColor: TonicaColors.text,
    displayColor: TonicaColors.text,
  );

  return base.copyWith(
    textTheme: text.copyWith(
      displaySmall: text.displaySmall?.copyWith(fontWeight: FontWeight.w900),
      headlineMedium: text.headlineMedium?.copyWith(
        fontWeight: FontWeight.w900,
      ),
      headlineSmall: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
      titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
      labelLarge: text.labelLarge?.copyWith(fontWeight: FontWeight.w800),
      bodyMedium: text.bodyMedium?.copyWith(color: TonicaColors.textMuted),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: TonicaColors.text,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontFamily: 'Nunito',
        fontSize: 20,
        fontWeight: FontWeight.w800,
        color: TonicaColors.text,
      ),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
  );
}
