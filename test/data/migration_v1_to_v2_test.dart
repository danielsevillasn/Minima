import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minima_app/data/database/app_database.dart';
import 'package:minima_app/data/database/converters.dart';
import 'package:minima_app/data/repositories/habit_repository.dart';
import 'package:minima_app/data/repositories/settings_repository.dart';

void main() {
  group('Migración SQLite v1 -> v2 y cronómetro persistente', () {
    test('migrates v1 schema to v2 preserving existing data and applying defaults', () async {
      final db = AppDatabase(
        NativeDatabase.memory(
          setup: (rawDb) {
            rawDb.execute('''
        CREATE TABLE containers (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          type TEXT NOT NULL,
          icon_key TEXT NOT NULL DEFAULT 'folder',
          phase_or_term TEXT NULL,
          target_date TEXT NULL,
          notes_md TEXT NOT NULL DEFAULT '',
          archived INTEGER NOT NULL DEFAULT 0,
          created_at INTEGER NOT NULL DEFAULT (strftime('%s', CURRENT_TIMESTAMP))
        );
        CREATE TABLE tasks (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          description TEXT NULL,
          importance INTEGER NOT NULL DEFAULT 5,
          kanban_status TEXT NOT NULL DEFAULT 'todo',
          scheduled_date TEXT NULL,
          due_at INTEGER NULL,
          container_id INTEGER NULL REFERENCES containers (id) ON DELETE SET NULL,
          icon_key TEXT NOT NULL DEFAULT 'task',
          completed_at INTEGER NULL,
          created_at INTEGER NOT NULL DEFAULT (strftime('%s', CURRENT_TIMESTAMP)),
          CHECK (importance BETWEEN 1 AND 10)
        );
        CREATE TABLE habits (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          icon_key TEXT NOT NULL DEFAULT 'check',
          frequency_mask INTEGER NOT NULL DEFAULT 127,
          target_count INTEGER NOT NULL DEFAULT 1,
          active INTEGER NOT NULL DEFAULT 1,
          created_at INTEGER NOT NULL DEFAULT (strftime('%s', CURRENT_TIMESTAMP)),
          CHECK (target_count >= 1)
        );
        CREATE TABLE habit_logs (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          habit_id INTEGER NOT NULL REFERENCES habits (id) ON DELETE CASCADE,
          log_date TEXT NOT NULL,
          completed_count INTEGER NOT NULL DEFAULT 0,
          UNIQUE (habit_id, log_date),
          CHECK (completed_count >= 0)
        );
        CREATE TABLE app_settings (
          id INTEGER NOT NULL DEFAULT 1 PRIMARY KEY,
          morning_reminder_enabled INTEGER NOT NULL DEFAULT 0,
          morning_reminder_hour INTEGER NOT NULL DEFAULT 8,
          morning_reminder_minute INTEGER NOT NULL DEFAULT 0,
          streak_threshold REAL NOT NULL DEFAULT 0.8,
          CHECK (id = 1)
        );
        INSERT INTO habits (id, title, target_count) VALUES (1, 'Agua 2L', 2);
        INSERT INTO habit_logs (habit_id, log_date, completed_count) VALUES (1, '2027-01-01', 2);
        INSERT INTO app_settings (id, morning_reminder_enabled, streak_threshold) VALUES (1, 1, 0.85);
        PRAGMA user_version = 1;
      ''');
          },
        ),
      );
      addTearDown(db.close);

      final habitRepo = HabitRepository(db);
      final settingsRepo = SettingsRepository(db);

      final habit = await habitRepo.getById(1);
      expect(habit, isNotNull);
      expect(habit!.title, 'Agua 2L');
      expect(habit.trackingMode, HabitTrackingMode.count);

      final logs = await habitRepo.getLogsForDate(DateTime(2027, 1, 1));
      expect(logs, hasLength(1));
      expect(logs.single.completedCount, 2);
      expect(logs.single.elapsedSeconds, 0);

      final settings = await settingsRepo.get();
      expect(settings.morningReminderEnabled, isTrue);
      expect(settings.streakThreshold, closeTo(0.85, 1e-9));
      expect(settings.activeTimerHabitId, isNull);
      expect(settings.activeTimerStartedAt, isNull);
    });

    test('accumulates elapsed seconds across sessions and persists active timer in settings', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final habitRepo = HabitRepository(db);
      final settingsRepo = SettingsRepository(db);
      final day = DateTime(2027, 1, 1);

      final habitId = await habitRepo.create(
        HabitsCompanion.insert(
          title: 'Estudio profundo',
          trackingMode: const Value(HabitTrackingMode.timer),
          targetCount: const Value(25),
        ),
      );

      final startedAt = DateTime(2027, 1, 1, 11, 0);
      await settingsRepo.startHabitTimer(habitId, startedAt);
      var settings = await settingsRepo.get();
      expect(settings.activeTimerHabitId, habitId);
      expect(settings.activeTimerStartedAt, startedAt);

      // Sesión 1: 15 minutos (900s) -> todavía no alcanza mínimo de 25m.
      expect(
        await habitRepo.addElapsedSeconds(
          habitId: habitId,
          date: day,
          deltaSeconds: 900,
        ),
        900,
      );
      expect(
        isHabitRequirementMet(
          mode: HabitTrackingMode.timer,
          targetCount: 25,
          completedCount: 0,
          elapsedSeconds: 900,
        ),
        isFalse,
      );

      // Sesión 2: +17 minutos (1020s) => 32m acumulados (supera 25m).
      expect(
        await habitRepo.addElapsedSeconds(
          habitId: habitId,
          date: day,
          deltaSeconds: 1020,
        ),
        1920,
      );
      await settingsRepo.clearHabitTimer();
      settings = await settingsRepo.get();
      expect(settings.activeTimerHabitId, isNull);
      expect(
        isHabitRequirementMet(
          mode: HabitTrackingMode.timer,
          targetCount: 25,
          completedCount: 0,
          elapsedSeconds: 1920,
        ),
        isTrue,
      );
    });
  });
}
