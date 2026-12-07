# Tónica

App gratuita para aprender música con guitarra y piano. Flutter (Android, iOS y web), sin internet y sin servidor.

Lee `CLAUDE.md` (reglas del proyecto) y `docs/` (ADR y guía visual).

```bash
flutter pub get
flutter run                     # Android / iOS conectado o simulador
flutter run -d chrome           # web
flutter build web --no-web-resources-cdn   # web sin internet
dart format . && flutter analyze && flutter test
```

La versión anterior en React Native se borró al cerrar la Fase 0 en Flutter; sigue en el historial de git (commits anteriores a este cambio).
