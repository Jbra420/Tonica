import 'package:material_ui/material_ui.dart';
import 'package:tonica/core/models/instrument.dart';
import 'package:tonica/l10n/app_localizations.dart';
import 'package:tonica/ui/mascot/mascot.dart';
import 'package:tonica/ui/theme/tonica_colors.dart';
import 'package:tonica/ui/widgets/bouncy_button.dart';
import 'package:tonica/ui/widgets/tonica_scaffold.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    required this.onOpenTuner,
    required this.onOpenPiano,
    required this.onOpenExercise,
    super.key,
  });

  final VoidCallback onOpenTuner;
  final VoidCallback onOpenPiano;
  final void Function(String exerciseId, Instrument instrument) onOpenExercise;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  MascotMood _mood = MascotMood.idle;

  void _nextMood() {
    const moods = MascotMood.values;
    setState(() => _mood = moods[(_mood.index + 1) % moods.length]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return TonicaScaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: _nextMood,
                child: Mascot(mood: _mood, size: 220),
              ),
              const SizedBox(height: 16),
              Text(l10n.homeGreeting, style: text.headlineMedium),
              const SizedBox(height: 8),
              Text(l10n.homeSubtitle, style: text.bodyMedium),
              const SizedBox(height: 32),
              BouncyButton(
                label: l10n.homeTunerButton,
                icon: Icons.graphic_eq,
                onPressed: widget.onOpenTuner,
              ),
              const SizedBox(height: 16),
              BouncyButton(
                label: l10n.homePianoButton,
                icon: Icons.piano,
                color: TonicaColors.surfaceHigh,
                foregroundColor: TonicaColors.text,
                onPressed: widget.onOpenPiano,
              ),
              const SizedBox(height: 28),
              // Temporary game list; the profile picks the instrument in
              // Hito 6.
              Text(l10n.homeGamesTitle, style: text.titleLarge),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: [
                  for (final (id, instrument, title) in [
                    (
                      'ear.note-catch',
                      Instrument.guitar,
                      l10n.exerciseNoteCatchTitle,
                    ),
                    (
                      'ear.note-catch',
                      Instrument.piano,
                      l10n.exerciseFindKeyTitle,
                    ),
                    (
                      'ear.pitch-direction',
                      Instrument.piano,
                      l10n.exercisePitchDirectionTitle,
                    ),
                  ])
                    BouncyButton(
                      label: title,
                      color: TonicaColors.blush,
                      onPressed: () => widget.onOpenExercise(id, instrument),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
