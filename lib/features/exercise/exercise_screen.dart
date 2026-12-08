import 'package:material_ui/material_ui.dart';
import 'package:tonica/core/models/exercise_definition.dart';
import 'package:tonica/core/models/instrument.dart';
import 'package:tonica/data/attempt_repository.dart';
import 'package:tonica/data/exercise_catalog.dart';
import 'package:tonica/features/exercise/exercise_session.dart';
import 'package:tonica/l10n/app_localizations.dart';
import 'package:tonica/ui/inject.dart';
import 'package:tonica/ui/widgets/tonica_scaffold.dart';

/// Loads an exercise by id from the catalog and plays it. "Otra vez"
/// starts a fresh session with new questions.
class ExerciseScreen extends StatefulWidget {
  const ExerciseScreen({
    required this.exerciseId,
    required this.instrument,
    required this.level,
    required this.onExit,
    super.key,
  });

  final String exerciseId;
  final Instrument instrument;
  final SkillLevel level;
  final VoidCallback onExit;

  @override
  State<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends State<ExerciseScreen> {
  late final Future<ExerciseDefinition?> _definition =
      Inject.of<ExerciseCatalog>(context).byId(widget.exerciseId);
  late final AttemptRepository _attempts = Inject.of<AttemptRepository>(
    context,
  );

  /// Changing the key throws the old session away and builds a new one.
  int _round = 0;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _definition,
      builder: (context, snapshot) {
        final definition = snapshot.data;
        if (definition != null &&
            definition.instruments.contains(widget.instrument)) {
          return ExerciseSession(
            key: ValueKey(_round),
            definition: definition,
            instrument: widget.instrument,
            level: widget.level,
            onRepeat: () => setState(() => _round++),
            onExit: widget.onExit,
            // Saved as soon as it happens (RF-08): leaving mid-session
            // keeps the answers given so far.
            onAttempt: (attempt) => _attempts.add(attempt).ignore(),
          );
        }
        final isLoading = snapshot.connectionState != ConnectionState.done;
        return TonicaScaffold(
          body: Center(
            child: isLoading
                ? const CircularProgressIndicator()
                : Text(AppLocalizations.of(context).exerciseNotFound),
          ),
        );
      },
    );
  }
}
