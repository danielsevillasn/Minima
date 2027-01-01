import 'package:drift/drift.dart';

import '../database/app_database.dart';

class SettingsRepository {
  SettingsRepository(this._db);

  final AppDatabase _db;

  Future<AppSetting> get() async {
    final existing = await (_db.select(_db.appSettings)
          ..where((s) => s.id.equals(1)))
        .getSingleOrNull();
    if (existing != null) return existing;

    await _db.into(_db.appSettings).insert(
      const AppSettingsCompanion(id: Value(1)),
      mode: InsertMode.insertOrIgnore,
    );
    return (_db.select(_db.appSettings)..where((s) => s.id.equals(1)))
        .getSingle();
  }

  Stream<AppSetting> watch() =>
      (_db.select(_db.appSettings)..where((s) => s.id.equals(1))).watchSingle();

  Future<void> update(AppSettingsCompanion values) async {
    await get();
    await (_db.update(_db.appSettings)..where((s) => s.id.equals(1)))
        .write(values.copyWith(id: const Value.absent()));
  }

  Future<void> startHabitTimer(int habitId, DateTime startedAt) => update(
    AppSettingsCompanion(
      activeTimerHabitId: Value(habitId),
      activeTimerStartedAt: Value(startedAt),
    ),
  );

  Future<void> clearHabitTimer() => update(
    const AppSettingsCompanion(
      activeTimerHabitId: Value(null),
      activeTimerStartedAt: Value(null),
    ),
  );
}
