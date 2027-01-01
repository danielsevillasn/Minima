import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../database/converters.dart';

class HabitRepository {
  HabitRepository(this._db);

  final AppDatabase _db;

  Future<int> create(HabitsCompanion entry) {
    if (entry.targetCount.present && entry.targetCount.value < 1) {
      throw RangeError.value(entry.targetCount.value, 'targetCount', 'Must be >= 1');
    }
    return _db.into(_db.habits).insert(entry);
  }

  Future<Habit?> getById(int id) =>
      (_db.select(_db.habits)..where((h) => h.id.equals(id))).getSingleOrNull();

  Future<List<Habit>> getAll({bool activeOnly = true}) =>
      _queryAll(activeOnly: activeOnly).get();

  Stream<List<Habit>> watchAll({bool activeOnly = true}) =>
      _queryAll(activeOnly: activeOnly).watch();

  Future<List<Habit>> getScheduledForDate(DateTime date) async {
    final active = await getAll(activeOnly: true);
    return active
        .where((h) => isHabitScheduledOn(h.frequencyMask, date))
        .toList();
  }

  Future<bool> update(HabitsCompanion entry) {
    assert(entry.id.present, 'Habit id is required for update');
    if (entry.targetCount.present && entry.targetCount.value < 1) {
      throw RangeError.value(entry.targetCount.value, 'targetCount', 'Must be >= 1');
    }
    return (_db.update(_db.habits)..where((h) => h.id.equals(entry.id.value)))
        .write(entry)
        .then((rows) => rows > 0);
  }

  Future<int> delete(int id) =>
      (_db.delete(_db.habits)..where((h) => h.id.equals(id))).go();

  Future<void> upsertLog({
    required int habitId,
    required DateTime date,
    required int completedCount,
  }) {
    if (completedCount < 0) {
      throw RangeError.value(completedCount, 'completedCount', 'Must be >= 0');
    }
    return _db.into(_db.habitLogs).insert(
      HabitLogsCompanion.insert(
        habitId: habitId,
        logDate: normalizeDate(date),
        completedCount: Value(completedCount),
      ),
      onConflict: DoUpdate(
        (_) => HabitLogsCompanion(completedCount: Value(completedCount)),
        target: [_db.habitLogs.habitId, _db.habitLogs.logDate],
      ),
    );
  }

  Future<int> incrementLog({
    required int habitId,
    required DateTime date,
    int delta = 1,
  }) {
    final day = formatDateOnly(date);
    return _db.transaction(() async {
      final existing =
          await (_db.select(_db.habitLogs)
                ..where(
                  (l) => l.habitId.equals(habitId) & l.logDate.equals(day),
                ))
              .getSingleOrNull();
      final next = (existing?.completedCount ?? 0) + delta;
      final clamped = next < 0 ? 0 : next;
      await upsertLog(habitId: habitId, date: date, completedCount: clamped);
      return clamped;
    });
  }

  Future<void> setElapsedSeconds({
    required int habitId,
    required DateTime date,
    required int elapsedSeconds,
  }) {
    if (elapsedSeconds < 0) {
      throw RangeError.value(elapsedSeconds, 'elapsedSeconds', 'Must be >= 0');
    }
    return _db.into(_db.habitLogs).insert(
      HabitLogsCompanion.insert(
        habitId: habitId,
        logDate: normalizeDate(date),
        elapsedSeconds: Value(elapsedSeconds),
      ),
      onConflict: DoUpdate(
        (_) => HabitLogsCompanion(elapsedSeconds: Value(elapsedSeconds)),
        target: [_db.habitLogs.habitId, _db.habitLogs.logDate],
      ),
    );
  }

  Future<int> addElapsedSeconds({
    required int habitId,
    required DateTime date,
    required int deltaSeconds,
  }) {
    final day = formatDateOnly(date);
    return _db.transaction(() async {
      final existing =
          await (_db.select(_db.habitLogs)
                ..where(
                  (l) => l.habitId.equals(habitId) & l.logDate.equals(day),
                ))
              .getSingleOrNull();
      final next = (existing?.elapsedSeconds ?? 0) + deltaSeconds;
      final clamped = next < 0 ? 0 : next;
      await setElapsedSeconds(
        habitId: habitId,
        date: date,
        elapsedSeconds: clamped,
      );
      return clamped;
    });
  }

  Future<List<HabitLog>> getLogsForDate(DateTime date) =>
      _queryLogsForDate(date).get();

  Stream<List<HabitLog>> watchLogsForDate(DateTime date) =>
      _queryLogsForDate(date).watch();

  Future<List<HabitLog>> getLogsInRange(
    DateTime start,
    DateTime end, {
    int? habitId,
  }) => _queryLogsInRange(start, end, habitId: habitId).get();

  Stream<List<HabitLog>> watchLogsInRange(
    DateTime start,
    DateTime end, {
    int? habitId,
  }) => _queryLogsInRange(start, end, habitId: habitId).watch();

  SimpleSelectStatement<$HabitLogsTable, HabitLog> _queryLogsInRange(
    DateTime start,
    DateTime end, {
    int? habitId,
  }) {
    final from = formatDateOnly(start);
    final to = formatDateOnly(end);
    final query = _db.select(_db.habitLogs)
      ..where(
        (l) =>
            l.logDate.isBiggerOrEqualValue(from) &
            l.logDate.isSmallerOrEqualValue(to),
      );
    if (habitId != null) {
      query.where((l) => l.habitId.equals(habitId));
    }
    query.orderBy([(l) => OrderingTerm.asc(l.logDate)]);
    return query;
  }

  SimpleSelectStatement<$HabitsTable, Habit> _queryAll({
    required bool activeOnly,
  }) {
    final query = _db.select(_db.habits);
    if (activeOnly) {
      query.where((h) => h.active.equals(true));
    }
    query.orderBy([(h) => OrderingTerm.asc(h.id)]);
    return query;
  }

  SimpleSelectStatement<$HabitLogsTable, HabitLog> _queryLogsForDate(
    DateTime date,
  ) {
    final day = formatDateOnly(date);
    return _db.select(_db.habitLogs)..where((l) => l.logDate.equals(day));
  }
}
