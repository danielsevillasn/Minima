import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import 'converters.dart';
import 'tables.dart';

part 'app_database.g.dart';

/// Base de datos SQLite local de Mínima (Android y Windows).
@DriftDatabase(
  tables: [Containers, Tasks, Habits, HabitLogs, AppSettings],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await into(appSettings).insert(
        const AppSettingsCompanion(id: Value(1)),
        mode: InsertMode.insertOrIgnore,
      );
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(habits, habits.trackingMode);
        await m.addColumn(habitLogs, habitLogs.elapsedSeconds);
        await m.addColumn(appSettings, appSettings.activeTimerHabitId);
        await m.addColumn(appSettings, appSettings.activeTimerStartedAt);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'minima_db',
      native: DriftNativeOptions(
        databaseDirectory: getApplicationSupportDirectory,
      ),
    );
  }
}
