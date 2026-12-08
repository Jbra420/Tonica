import 'package:tonica/core/models/instrument.dart';
import 'package:tonica/core/models/json_reader.dart';

/// The single local user, created at the end of onboarding (RF-01).
class Profile {
  const Profile({
    required this.instrument,
    required this.level,
    required this.createdAtMs,
    this.noiseFloorDb,
    this.reminderMinutes,
  });

  factory Profile.fromJson(Object? json) {
    final r = JsonReader(json, 'profile');
    return Profile(
      instrument: r.enumValue('instrument', Instrument.values),
      level: r.enumValue('level', SkillLevel.values),
      createdAtMs: r.integer('createdAtMs'),
      noiseFloorDb: r.optionalNumber('noiseFloorDb'),
      reminderMinutes: r.optionalInteger('reminderMinutes'),
    );
  }

  final Instrument instrument;
  final SkillLevel level;
  final int createdAtMs;

  /// Background noise measured when the mic permission was granted
  /// (RF-02), in dBFS (≤ 0). Null until calibrated.
  final double? noiseFloorDb;

  /// Daily reminder (RF-11) as minutes after local midnight (19:00 is
  /// 1140). Null when the reminder is off.
  final int? reminderMinutes;

  Profile copyWith({
    Instrument? instrument,
    SkillLevel? level,
    double? noiseFloorDb,
  }) => Profile(
    instrument: instrument ?? this.instrument,
    level: level ?? this.level,
    createdAtMs: createdAtMs,
    noiseFloorDb: noiseFloorDb ?? this.noiseFloorDb,
    reminderMinutes: reminderMinutes,
  );

  /// A copy with the reminder at [minutes], or off when null (`copyWith`
  /// can't tell "set to null" from "leave as is").
  Profile withReminder(int? minutes) => Profile(
    instrument: instrument,
    level: level,
    createdAtMs: createdAtMs,
    noiseFloorDb: noiseFloorDb,
    reminderMinutes: minutes,
  );

  Map<String, Object?> toJson() => {
    'instrument': instrument.name,
    'level': level.name,
    'createdAtMs': createdAtMs,
    if (noiseFloorDb != null) 'noiseFloorDb': noiseFloorDb,
    if (reminderMinutes != null) 'reminderMinutes': reminderMinutes,
  };
}
