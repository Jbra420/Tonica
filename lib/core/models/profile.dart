import 'package:tonica/core/models/instrument.dart';
import 'package:tonica/core/models/json_reader.dart';

/// The single local user, created at the end of onboarding (RF-01).
class Profile {
  const Profile({
    required this.instrument,
    required this.level,
    required this.createdAtMs,
    this.noiseFloorDb,
  });

  factory Profile.fromJson(Object? json) {
    final r = JsonReader(json, 'profile');
    return Profile(
      instrument: r.enumValue('instrument', Instrument.values),
      level: r.enumValue('level', SkillLevel.values),
      createdAtMs: r.integer('createdAtMs'),
      noiseFloorDb: r.optionalNumber('noiseFloorDb'),
    );
  }

  final Instrument instrument;
  final SkillLevel level;
  final int createdAtMs;

  /// Background noise measured when the mic permission was granted
  /// (RF-02), in dBFS (≤ 0). Null until calibrated.
  final double? noiseFloorDb;

  Profile copyWith({
    Instrument? instrument,
    SkillLevel? level,
    double? noiseFloorDb,
  }) => Profile(
    instrument: instrument ?? this.instrument,
    level: level ?? this.level,
    createdAtMs: createdAtMs,
    noiseFloorDb: noiseFloorDb ?? this.noiseFloorDb,
  );

  Map<String, Object?> toJson() => {
    'instrument': instrument.name,
    'level': level.name,
    'createdAtMs': createdAtMs,
    if (noiseFloorDb != null) 'noiseFloorDb': noiseFloorDb,
  };
}
