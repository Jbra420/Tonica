# Tónica

App gratuita para aprender música con guitarra y piano. Flutter (Android, iOS y web), sin internet y sin servidor.

Lee `CLAUDE.md` (reglas del proyecto) y `docs/` (ADR y guía visual).

```bash
flutter pub get
flutter run                     # Android / iOS conectado o simulador
flutter run -d chrome           # web
flutter build web --no-web-resources-cdn   # web sin internet
dart format . && flutter analyze && flutter test
dart run build_runner build     # tras cambiar tablas de drift
python -m pytest tools/         # herramientas de audio
```

## CI por etapas

Ramas: `feature-<actividad>` → `feature` → `develop` → `main`. Cada PR corre lo de la etapa anterior y suma más:

| Check | PR a `feature` | PR a `develop` | PR a `main` |
|---|:-:|:-:|:-:|
| App (formato, código generado, analyze, pruebas) | ✓ | ✓ | ✓ |
| Python tools (pytest + benchmark de detección) | ✓ | ✓ | ✓ |
| Build web (offline) | | ✓ | ✓ |
| Build Android (APK) | | ✓ | ✓ |
| Build iOS (sin firma) | | | ✓ |

El APK y la web quedan como artefactos de la ejecución en GitHub Actions: sirven para instalar la app en un teléfono de prueba.

La versión anterior en React Native se borró al cerrar la Fase 0 en Flutter; sigue en el historial de git (commits anteriores a este cambio).
