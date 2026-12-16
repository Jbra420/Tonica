import 'dart:async';

import 'package:flutter_soloud/flutter_soloud.dart';
import 'package:tonica/core/audio/tone_synth.dart';

/// Plays notes with the low-latency SoLoud engine (ADR 0002).
///
/// Each note is rendered once in Dart (`core/audio/tone_synth.dart`),
/// loaded as a small WAV and kept, so later plays start at once. Call
/// [warmUp] when a screen opens with the notes it may need.
class Synth {
  final Map<(ToneTimbre, int), Future<AudioSource>> _sources = {};
  Future<void>? _init;

  static const _sampleRateHz = 44100;

  // 44.1 kHz (the default) matches the rendered tones.
  Future<void> _ensureInit() =>
      _init ??= SoLoud.instance.init(bufferSize: 512, channels: Channels.mono);

  Future<AudioSource> _sourceFor(
    ToneTimbre timbre,
    int midi,
  ) => _sources[(timbre, midi)] ??= () async {
    await _ensureInit();
    final wav = encodeWav16(renderTone(midi, timbre: timbre), _sampleRateHz);
    return await SoLoud.instance.loadMem('tone-${timbre.name}-$midi.wav', wav);
  }();

  /// Renders and loads [midis] ahead of time.
  Future<void> warmUp(Iterable<int> midis, ToneTimbre timbre) async {
    try {
      await Future.wait([for (final m in midis) _sourceFor(timbre, m)]);
    } on Object {
      // No audio output (e.g. tests, a muted browser): stay silent.
    }
  }

  /// Plays [midi] now if it is loaded, or as soon as it is.
  void play(int midi, {required ToneTimbre timbre, double volume = 0.9}) {
    unawaited(
      _sourceFor(timbre, midi)
          .then((source) => SoLoud.instance.play(source, volume: volume))
          .then<void>((_) {}, onError: (_) {}),
    );
  }

  /// Plays [midis] one after another, [gapMs] apart. Completes when the
  /// last one starts (games use it to know when the stimulus ended).
  Future<void> playSequence(
    List<int> midis, {
    required ToneTimbre timbre,
    int gapMs = 650,
  }) async {
    await warmUp(midis, timbre);
    for (var i = 0; i < midis.length; i++) {
      if (i > 0) await Future<void>.delayed(Duration(milliseconds: gapMs));
      play(midis[i], timbre: timbre);
    }
  }

  /// Plays [midis] together as a chord, low to high, each [strumMs] after
  /// the previous one like a soft strum. Completes when the last starts.
  Future<void> playChord(
    List<int> midis, {
    required ToneTimbre timbre,
    int strumMs = 30,
  }) => playSequence(midis, timbre: timbre, gapMs: strumMs);
}
