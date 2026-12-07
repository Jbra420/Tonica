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

El código React Native de la Fase 0 anterior vive en `legacy/react-native/` hasta cerrar la Fase 0 en Flutter.
