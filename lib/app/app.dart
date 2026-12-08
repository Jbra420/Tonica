import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tonica/app/router.dart';
import 'package:tonica/core/models/profile.dart';
import 'package:tonica/l10n/app_localizations.dart';
import 'package:tonica/ui/theme/tonica_theme.dart';

class TonicaApp extends StatefulWidget {
  const TonicaApp({required this.profile, super.key});

  /// The saved profile; null until onboarding creates it.
  final ValueListenable<Profile?> profile;

  @override
  State<TonicaApp> createState() => _TonicaAppState();
}

class _TonicaAppState extends State<TonicaApp> {
  // Built once: rebuilding the router would reset navigation.
  late final GoRouter _router = buildRouter(widget.profile);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: buildTonicaTheme(),
      routerConfig: _router,
      locale: const Locale('es'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
    );
  }
}
