import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_midi_command/flutter_midi_command.dart';
import 'package:flutter_midi_command/flutter_midi_command_messages.dart';
import 'package:flutter_midi_command_ble/flutter_midi_command_ble.dart';
import 'package:tonica/core/audio/note_bus.dart';
import 'package:tonica/core/audio/note_sources.dart';

/// A MIDI keyboard the user can pick.
class MidiKeyboard {
  const MidiKeyboard({
    required this.id,
    required this.name,
    required this.isBluetooth,
    required this.isConnected,
  });

  final String id;
  final String name;
  final bool isBluetooth;
  final bool isConnected;
}

/// MIDI keyboards over USB and Bluetooth as a note source (RF-04).
///
/// Lists devices, connects, turns note-on into `NoteEvent`s on the bus
/// and reconnects by itself when the last keyboard comes back. One
/// instance lives for the whole app (the plugin asks for that).
class MidiInput {
  MidiInput(this._bus);

  final NoteBus _bus;
  final MidiCommand _midi = MidiCommand();
  StreamSubscription<MidiDataReceivedEvent>? _dataSubscription;
  StreamSubscription<MidiSetupChange>? _setupSubscription;
  bool _isStarted = false;
  bool _isBluetoothReady = false;

  /// Remembered to reconnect when the keyboard is unplugged and back.
  String? _lastDeviceId;

  final ValueNotifier<List<MidiKeyboard>> keyboards = ValueNotifier(const []);

  /// Name of the connected keyboard, or null.
  final ValueNotifier<String?> connectedName = ValueNotifier(null);

  /// Starts listening for USB keyboards. Cheap; call when a piano screen
  /// opens. Bluetooth needs [scanBluetooth] (it asks for a permission).
  Future<void> start() async {
    if (_isStarted) return;
    _isStarted = true;
    // The plugin starts some work without awaiting it; when MIDI is
    // refused (a browser without permission) those errors would surface
    // as uncaught. The guarded zone catches them: no MIDI, no crash.
    final ready = Completer<void>();
    runZonedGuarded(
      () async {
        // The BLE transport must be set before reading the merged streams.
        // Browsers expose Bluetooth keyboards through Web MIDI instead.
        if (!kIsWeb) _midi.configureBleTransport(UniversalBleMidiTransport());
        _setupSubscription = _midi.onMidiSetupChanged?.listen(
          (_) => unawaited(_refresh()),
        );
        _dataSubscription = _midi.onMidiDataReceived?.listen(_onData);
        await _refresh();
        if (!ready.isCompleted) ready.complete();
      },
      (error, stack) {
        debugPrint('MIDI unavailable: $error');
        if (!ready.isCompleted) ready.complete();
      },
    )?.ignore();
    await ready.future;
  }

  /// Looks for Bluetooth MIDI keyboards for a while. False when
  /// Bluetooth is off or the permission was refused.
  Future<bool> scanBluetooth() async {
    await start();
    try {
      if (!_isBluetoothReady) {
        await _midi.startBluetooth();
        await _midi.waitUntilBluetoothIsInitialized();
        _isBluetoothReady = true;
      }
      if (_midi.bluetoothState != BluetoothState.poweredOn) return false;
      await _midi.startScanningForBluetoothDevices();
      return true;
    } on Object {
      return false;
    }
  }

  Future<bool> connect(String deviceId) async {
    final device = await _find(deviceId);
    if (device == null) return false;
    try {
      if (!device.connected) await _midi.connectToDevice(device);
      _lastDeviceId = device.id;
      connectedName.value = device.name;
      await _refresh();
      return true;
    } on Object {
      return false;
    }
  }

  Future<void> disconnect() async {
    final device = _lastDeviceId == null ? null : await _find(_lastDeviceId!);
    _lastDeviceId = null;
    connectedName.value = null;
    if (device != null) _midi.disconnectDevice(device);
    await _refresh();
  }

  Future<MidiDevice?> _find(String id) async {
    final devices = await _midi.devices ?? const <MidiDevice>[];
    for (final d in devices) {
      if (d.id == id) return d;
    }
    return null;
  }

  Future<void> _refresh() async {
    final devices = await _midi.devices ?? const <MidiDevice>[];
    keyboards.value = [
      for (final d in devices)
        MidiKeyboard(
          id: d.id,
          name: d.name,
          isBluetooth: d.type == MidiDeviceType.ble,
          isConnected: d.connected,
        ),
    ];
    // Reconnect: the remembered keyboard is listed again but not connected.
    final last = _lastDeviceId;
    if (last == null) return;
    final match = devices.where((d) => d.id == last).firstOrNull;
    if (match == null) {
      connectedName.value = null;
    } else if (!match.connected) {
      connectedName.value = null;
      try {
        await _midi.connectToDevice(match);
        connectedName.value = match.name;
      } on Object {
        // Try again on the next setup change.
      }
    } else {
      connectedName.value = match.name;
    }
  }

  void _onData(MidiDataReceivedEvent event) {
    final message = event.message;
    if (message is! NoteOnMessage) return;
    final note = noteEventFromMidi(
      note: message.note,
      velocity: message.velocity,
      timestampMs: DateTime.now().millisecondsSinceEpoch,
    );
    if (note != null) _bus.publish(note);
  }

  Future<void> dispose() async {
    await _dataSubscription?.cancel();
    await _setupSubscription?.cancel();
    keyboards.dispose();
    connectedName.dispose();
  }
}
