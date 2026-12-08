import 'dart:io';
import 'dart:typed_data';

import 'package:tonica/core/audio/audio_level.dart';

/// A mono 16-bit PCM WAV file read for tests.
typedef Wav = ({Float64List samples, double sampleRateHz});

Wav readWav(String path) {
  final bytes = File(path).readAsBytesSync();
  final data = ByteData.sublistView(bytes);
  var offset = 12; // "RIFF" size "WAVE"
  int? sampleRate;
  while (offset + 8 <= bytes.length) {
    final id = String.fromCharCodes(bytes.sublist(offset, offset + 4));
    final size = data.getUint32(offset + 4, Endian.little);
    final body = offset + 8;
    if (id == 'fmt ') {
      final channels = data.getUint16(body + 2, Endian.little);
      final bits = data.getUint16(body + 14, Endian.little);
      if (channels != 1 || bits != 16) {
        throw FormatException('$path: need mono 16-bit, got $channels/$bits');
      }
      sampleRate = data.getUint32(body + 4, Endian.little);
    } else if (id == 'data') {
      return (
        samples: pcm16ToSamples(bytes.sublist(body, body + size)),
        sampleRateHz: sampleRate!.toDouble(),
      );
    }
    offset = body + size + (size.isOdd ? 1 : 0);
  }
  throw FormatException('$path: no data chunk');
}
