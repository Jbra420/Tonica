import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:record/record.dart';
import 'package:tonica/core/audio/audio_level.dart';
import 'package:tonica/core/audio/latency_log.dart';
import 'package:tonica/core/audio/note_bus.dart';
import 'package:tonica/core/audio/note_onset_detector.dart';
import 'package:tonica/core/audio/pitch_tracker.dart';

enum MicStatus { off, denied, listening, failed }

/// The microphone as a note source (RF-02, RF-03).
///
/// Captures 16-bit PCM with `record`, reads pitch with the pure-Dart
/// pipeline in `core/audio`, exposes every reading for the tuner and
/// publishes note onsets on the [NoteBus]. Audio never leaves the device.
///
/// Screens call [start] when they appear and [stop] when they go away;
/// the mic only turns off when every screen that started it has stopped.
class MicInput {
  MicInput(this._bus, {this.onCalibrated});

  final NoteBus _bus;

  /// Called with each new noise floor, so it can be saved in the profile.
  final void Function(double noiseFloorDb)? onCalibrated;

  /// Uses a noise floor measured before (e.g. in onboarding).
  void restoreNoiseFloor(double noiseFloorDb) {
    this.noiseFloorDb = noiseFloorDb;
    isCalibrated = true;
  }

  AudioRecorder? _recorder;
  StreamSubscription<Uint8List>? _subscription;
  PitchTracker? _tracker;
  final NoteOnsetDetector _onsets = NoteOnsetDetector();
  int _users = 0;
  List<double>? _calibrationLevels;

  // RecordConfig's default sample rate; the platform may change it.
  static const _sampleRateHz = 44100;

  final ValueNotifier<MicStatus> status = ValueNotifier(MicStatus.off);

  /// The latest window: level always, pitch when clear. Null when off.
  final ValueNotifier<PitchReading?> reading = ValueNotifier(null);

  /// Capture → bus, for the debug badge.
  final LatencyLog latencyLog = LatencyLog();

  /// Sounds quieter than this + the gate are ignored. Set by [calibrate]
  /// or restored from the saved profile.
  double noiseFloorDb = defaultNoiseFloorDb;

  /// True once [calibrate] ran (or a saved noise floor was restored).
  bool isCalibrated = false;

  /// Asks for the permission if needed. False when the user refuses.
  Future<bool> requestPermission() async {
    final isGranted = await (_recorder ??= AudioRecorder()).hasPermission();
    if (!isGranted) status.value = MicStatus.denied;
    return isGranted;
  }

  Future<void> start() async {
    _users++;
    if (_subscription != null) return;
    if (!await requestPermission()) return;
    final recorder = _recorder ??= AudioRecorder();
    try {
      _tracker = PitchTracker(
        sampleRateHz: _sampleRateHz.toDouble(),
        noiseFloorDb: noiseFloorDb,
      );
      // The platform may pick another sample rate (web often uses 48 kHz).
      await recorder.setOnConfigChanged((config) {
        _tracker = PitchTracker(
          sampleRateHz: config.sampleRate.toDouble(),
          noiseFloorDb: noiseFloorDb,
        );
      });
      final stream = await recorder.startStream(
        const RecordConfig(
          encoder: AudioEncoder.pcm16bits,
          numChannels: 1,
          // Raw signal: effects meant for voice distort a guitar's pitch.
          androidConfig: AndroidRecordConfig(
            audioSource: AndroidAudioSource.voiceRecognition,
          ),
        ),
      );
      _subscription = stream.listen(_onChunk, onError: (_) => _fail());
      status.value = MicStatus.listening;
    } on Object {
      _fail();
    }
  }

  Future<void> stop() async {
    if (_users > 0) _users--;
    if (_users > 0) return;
    await _subscription?.cancel();
    _subscription = null;
    await _recorder?.stop();
    reading.value = null;
    if (status.value == MicStatus.listening) status.value = MicStatus.off;
  }

  /// Measures the room for [duration] and keeps the result as the noise
  /// floor (RF-02). Ask the user to stay quiet meanwhile.
  Future<double> calibrate({
    Duration duration = const Duration(milliseconds: 1500),
  }) async {
    await start();
    _calibrationLevels = [];
    await Future<void>.delayed(duration);
    final levels = _calibrationLevels!;
    _calibrationLevels = null;
    await stop();
    noiseFloorDb = noiseFloorDbFrom(levels);
    isCalibrated = true;
    _tracker?.noiseFloorDb = noiseFloorDb;
    onCalibrated?.call(noiseFloorDb);
    return noiseFloorDb;
  }

  void _onChunk(Uint8List bytes) {
    final tracker = _tracker;
    if (tracker == null) return;
    final capturedAtMs = DateTime.now().millisecondsSinceEpoch;
    for (final r in tracker.addSamples(pcm16ToSamples(bytes), capturedAtMs)) {
      _calibrationLevels?.add(r.levelDb);
      reading.value = r;
      final event = _onsets.addReading(r);
      if (event != null) {
        _bus.publish(event);
        latencyLog.record(
          DateTime.now().millisecondsSinceEpoch - event.timestampMs,
        );
      }
    }
  }

  void _fail() {
    status.value = MicStatus.failed;
    _subscription = null;
  }

  Future<void> dispose() async {
    _users = 0;
    await stop();
    await _recorder?.dispose();
    status.dispose();
    reading.dispose();
  }
}
