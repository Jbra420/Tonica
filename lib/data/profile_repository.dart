import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:tonica/core/models/profile.dart';
import 'package:tonica/data/database.dart';

/// Reads and saves the one profile. [current] lets the router and the
/// screens react when onboarding creates it.
class ProfileRepository {
  ProfileRepository(this._db);

  final TonicaDatabase _db;
  final ValueNotifier<Profile?> current = ValueNotifier(null);

  static const _rowId = 1;

  Future<Profile?> load() async {
    final row = await (_db.select(
      _db.profileTable,
    )..where((t) => t.id.equals(_rowId))).getSingleOrNull();
    return current.value = row == null
        ? null
        : Profile(
            instrument: row.instrument,
            level: row.level,
            createdAtMs: row.createdAtMs,
            noiseFloorDb: row.noiseFloorDb,
            reminderMinutes: row.reminderMinutes,
          );
  }

  Future<void> save(Profile profile) async {
    await _db
        .into(_db.profileTable)
        .insertOnConflictUpdate(
          ProfileTableCompanion.insert(
            id: const Value(_rowId),
            instrument: profile.instrument,
            level: profile.level,
            createdAtMs: profile.createdAtMs,
            noiseFloorDb: Value(profile.noiseFloorDb),
            reminderMinutes: Value(profile.reminderMinutes),
          ),
        );
    current.value = profile;
  }

  /// Keeps a new mic calibration (RF-02), if there is a profile.
  Future<void> saveNoiseFloor(double noiseFloorDb) async {
    final profile = current.value;
    if (profile == null) return;
    await save(profile.copyWith(noiseFloorDb: noiseFloorDb));
  }
}
