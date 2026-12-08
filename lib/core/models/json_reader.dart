/// Reads one JSON object with clear errors. Every `fromJson` in
/// `core/models` uses it, so a bad content file says exactly which field
/// is wrong (`exercise.noteRanges.piano.lowMidi: expected int`).
class JsonReader {
  JsonReader(Object? json, [this.path = r'$'])
    : _map = json is Map<String, Object?>
          ? json
          : throw FormatException('$path: expected an object, got $json');

  final Map<String, Object?> _map;
  final String path;

  bool has(String key) => _map[key] != null;

  T _read<T>(String key) {
    final value = _map[key];
    if (value is T) return value;
    throw FormatException('$path.$key: expected $T, got $value');
  }

  String string(String key) => _read<String>(key);
  int integer(String key) => _read<int>(key);
  bool boolean(String key) => _read<bool>(key);
  double number(String key) => _read<num>(key).toDouble();

  String? optionalString(String key) => has(key) ? string(key) : null;
  int? optionalInteger(String key) => has(key) ? integer(key) : null;
  double? optionalNumber(String key) => has(key) ? number(key) : null;

  /// A MIDI note number (0–127).
  int midi(String key) {
    final value = integer(key);
    if (value < 0 || value > 127) {
      throw FormatException('$path.$key: MIDI note out of 0–127: $value');
    }
    return value;
  }

  JsonReader object(String key) => JsonReader(_map[key], '$path.$key');

  List<T> list<T>(String key, T Function(Object? item, String path) read) {
    final value = _read<List<Object?>>(key);
    return [
      for (var i = 0; i < value.length; i++) read(value[i], '$path.$key[$i]'),
    ];
  }

  /// A value that must be the `name` of one of [values] (a Dart enum).
  E enumValue<E extends Enum>(String key, List<E> values) =>
      enumByName(values, string(key), '$path.$key');

  /// The keys of a nested object, e.g. `noteRanges: {guitar: …, piano: …}`.
  Iterable<String> keysOf(String key) => object(key)._map.keys;
}

E enumByName<E extends Enum>(List<E> values, Object? name, String path) {
  for (final value in values) {
    if (value.name == name) return value;
  }
  final names = values.map((v) => v.name).join(', ');
  throw FormatException('$path: expected one of $names, got $name');
}
