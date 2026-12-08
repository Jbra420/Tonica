import 'package:material_ui/material_ui.dart';
import 'package:tonica/l10n/app_localizations.dart';
import 'package:tonica/platform/midi_input.dart';
import 'package:tonica/ui/theme/tonica_colors.dart';
import 'package:tonica/ui/widgets/bouncy_button.dart';

/// Bottom sheet to pick a MIDI keyboard (USB is listed by itself;
/// Bluetooth needs a scan).
class MidiSheet extends StatefulWidget {
  const MidiSheet({required this.midi, super.key});

  final MidiInput midi;

  static Future<void> show(BuildContext context, MidiInput midi) =>
      showModalBottomSheet<void>(
        context: context,
        backgroundColor: TonicaColors.surface,
        showDragHandle: true,
        builder: (_) => MidiSheet(midi: midi),
      );

  @override
  State<MidiSheet> createState() => _MidiSheetState();
}

class _MidiSheetState extends State<MidiSheet> {
  String? _message;
  String? _connectingId;

  Future<void> _scan() async {
    final l10n = AppLocalizations.of(context);
    final isScanning = await widget.midi.scanBluetooth();
    if (!mounted) return;
    setState(() => _message = isScanning ? null : l10n.midiBluetoothOff);
  }

  Future<void> _connect(MidiKeyboard keyboard) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _connectingId = keyboard.id);
    final isConnected = await widget.midi.connect(keyboard.id);
    if (!mounted) return;
    setState(() {
      _connectingId = null;
      _message = isConnected ? null : l10n.midiConnectFailed;
    });
    if (isConnected) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: ValueListenableBuilder<List<MidiKeyboard>>(
          valueListenable: widget.midi.keyboards,
          builder: (context, keyboards, _) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.midiSheetTitle, style: text.titleLarge),
              const SizedBox(height: 12),
              if (keyboards.isEmpty)
                Text(l10n.midiSheetEmpty, style: text.bodyMedium),
              for (final k in keyboards)
                ListTile(
                  leading: Icon(
                    k.isBluetooth ? Icons.bluetooth : Icons.usb,
                    color: k.isConnected
                        ? TonicaColors.correct
                        : TonicaColors.textMuted,
                  ),
                  title: Text(k.name),
                  trailing: _connectingId == k.id
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : k.isConnected
                      ? TextButton(
                          onPressed: widget.midi.disconnect,
                          child: Text(l10n.midiDisconnect),
                        )
                      : null,
                  onTap: k.isConnected ? null : () => _connect(k),
                ),
              if (_message != null) ...[
                const SizedBox(height: 8),
                Text(
                  _message!,
                  style: text.bodyMedium?.copyWith(color: TonicaColors.wrong),
                ),
              ],
              const SizedBox(height: 16),
              BouncyButton(
                label: l10n.midiScanBluetooth,
                icon: Icons.bluetooth_searching,
                color: TonicaColors.surfaceHigh,
                foregroundColor: TonicaColors.text,
                onPressed: _scan,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
