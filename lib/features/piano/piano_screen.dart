import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:tonica/core/audio/note_bus.dart';
import 'package:tonica/core/audio/tone_synth.dart';
import 'package:tonica/core/models/note_event.dart';
import 'package:tonica/core/music/pitch.dart';
import 'package:tonica/features/piano/midi_sheet.dart';
import 'package:tonica/instruments/piano_keyboard/piano_keyboard_view.dart';
import 'package:tonica/instruments/touch_input.dart';
import 'package:tonica/l10n/app_localizations.dart';
import 'package:tonica/platform/midi_input.dart';
import 'package:tonica/platform/synth.dart';
import 'package:tonica/ui/inject.dart';
import 'package:tonica/ui/mascot/mascot.dart';
import 'package:tonica/ui/theme/tonica_colors.dart';
import 'package:tonica/ui/widgets/rising_notes.dart';
import 'package:tonica/ui/widgets/tonica_scaffold.dart';

/// Free play on the on-screen keyboard or a MIDI keyboard (RF-04, RF-05).
/// Every note, from any input, arrives through the bus and is shown the
/// same way: that is the proof that both inputs are equivalent.
class PianoScreen extends StatefulWidget {
  const PianoScreen({super.key});

  @override
  State<PianoScreen> createState() => _PianoScreenState();
}

class _PianoScreenState extends State<PianoScreen> {
  late final NoteBus _bus = Inject.of<NoteBus>(context);
  late final MidiInput _midi = Inject.of<MidiInput>(context);
  late final Synth _synth = Inject.of<Synth>(context);
  late final TouchInput _touch = TouchInput(_bus);
  final GlobalKey<PianoKeyboardViewState> _keyboard = GlobalKey();
  final RisingNotesController _bubbles = RisingNotesController();
  StreamSubscription<NoteEvent>? _subscription;
  NoteEvent? _lastNote;
  Timer? _moodTimer;
  MascotMood _mood = MascotMood.idle;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_subscription != null) return;
    _subscription = _bus.events.listen(_onNote);
    unawaited(_midi.start());
    unawaited(
      _synth.warmUp([for (var m = 48; m <= 84; m++) m], ToneTimbre.piano),
    );
  }

  void _onNote(NoteEvent note) {
    if (note.source != NoteSource.touch) {
      _keyboard.currentState?.flash(note.midi);
    }
    _bubbles.emit(pitchClassName(note.midi), noteColor(note.midi));
    _moodTimer?.cancel();
    _moodTimer = Timer(
      const Duration(milliseconds: 700),
      () => setState(() => _mood = MascotMood.idle),
    );
    setState(() {
      _lastNote = note;
      _mood = MascotMood.happy;
    });
  }

  void _onKey(int midi) {
    _synth.play(midi, timbre: ToneTimbre.piano);
    _touch.press(midi);
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    _moodTimer?.cancel();
    _bubbles.dispose();
    super.dispose();
  }

  String _sourceName(AppLocalizations l10n, NoteSource source) =>
      switch (source) {
        NoteSource.mic => l10n.noteSourceMic,
        NoteSource.midi => l10n.noteSourceMidi,
        NoteSource.touch => l10n.noteSourceTouch,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final last = _lastNote;
    return TonicaScaffold(
      title: l10n.pianoTitle,
      actions: [
        ValueListenableBuilder<String?>(
          valueListenable: _midi.connectedName,
          builder: (context, name, _) => Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ActionChip(
              avatar: Icon(
                Icons.piano,
                size: 18,
                color: name == null
                    ? TonicaColors.textMuted
                    : TonicaColors.correct,
              ),
              label: Text(
                name == null
                    ? l10n.midiConnectButton
                    : l10n.midiConnected(name),
                overflow: TextOverflow.ellipsis,
              ),
              onPressed: () => MidiSheet.show(context, _midi),
            ),
          ),
        ),
      ],
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 600;
          return Column(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(child: RisingNotes(controller: _bubbles)),
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Mascot(mood: _mood, size: 140),
                          const SizedBox(height: 12),
                          Text(
                            last == null
                                ? l10n.pianoPrompt
                                : l10n.pianoLastNote(
                                    noteName(last.midi),
                                    _sourceName(l10n, last.source),
                                  ),
                            textAlign: TextAlign.center,
                            style: text.titleMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: isWide ? 220 : 190,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
                  child: PianoKeyboardView(
                    key: _keyboard,
                    lowMidi: isWide ? 48 : 60,
                    highMidi: isWide ? 84 : 76,
                    onNoteDown: _onKey,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
