import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minima_app/data/database/app_database.dart';
import 'package:minima_app/data/database/converters.dart';
import 'package:minima_app/data/repositories/habit_repository.dart';
import 'package:minima_app/data/repositories/settings_repository.dart';
import 'package:minima_app/data/repositories/task_repository.dart';
import 'package:minima_app/domain/services/streak_service.dart';

Habit _habit(
  int id, {
  int frequencyMask = 127,
  int targetCount = 1,
  bool active = true,
}) => Habit(
  id: id,
  title: 'H$id',
  iconKey: 'check',
  frequencyMask: frequencyMask,
  targetCount: targetCount,
  active: active,
  createdAt: DateTime(2026, 12, 1),
);

HabitLog _log(int id, int habitId, DateTime day, int count) => HabitLog(
  id: id,
  habitId: habitId,
  logDate: normalizeDate(day),
  completedCount: count,
);

Task _task(
  int id, {
  required int importance,
  required DateTime scheduledDate,
  KanbanStatus status = KanbanStatus.todo,
}) => Task(
  id: id,
  title: 'T$id',
  importance: importance,
  kanbanStatus: status,
  scheduledDate: normalizeDate(scheduledDate),
  iconKey: 'task',
  completedAt: status == KanbanStatus.done ? scheduledDate : null,
  createdAt: DateTime(2026, 12, 1),
);

void main() {
  const service = StreakService();

  group('StreakService.evaluateDay', () {
    final day = DateTime(2027, 1, 1);

    test('qualifies at exact 80% habits when there are no level 10 tasks', () {
      final habits = [for (var i = 1; i <= 5; i++) _habit(i)];
      final logs = [for (var i = 1; i <= 4; i++) _log(i, i, day, 1)];

      final result = service.evaluateDay(
        date: day,
        habits: habits,
        logs: logs,
        tasks: const [],
      );
      expect(result.scheduledHabits, 5);
      expect(result.completedHabits, 4);
      expect(result.habitRate, closeTo(0.8, 1e-9));
      expect(result.qualifies, isTrue);
    });

    test('fails below 80% habits (3/5 = 60%)', () {
      final habits = [for (var i = 1; i <= 5; i++) _habit(i)];
      final logs = [for (var i = 1; i <= 3; i++) _log(i, i, day, 1)];

      final result = service.evaluateDay(
        date: day,
        habits: habits,
        logs: logs,
        tasks: const [],
      );
      expect(result.qualifies, isFalse);
    });

    test('requires 100% of level 10 tasks and ignores incomplete lower-priority tasks', () {
      final habits = [_habit(1)];
      final logs = [_log(1, 1, day, 1)];

      final failing = service.evaluateDay(
        date: day,
        habits: habits,
        logs: logs,
        tasks: [
          _task(1, importance: 10, scheduledDate: day, status: KanbanStatus.done),
          _task(2, importance: 10, scheduledDate: day, status: KanbanStatus.inProgress),
        ],
      );
      expect(failing.qualifies, isFalse);

      final passing = service.evaluateDay(
        date: day,
        habits: habits,
        logs: logs,
        tasks: [
          _task(1, importance: 10, scheduledDate: day, status: KanbanStatus.done),
          _task(2, importance: 9, scheduledDate: day, status: KanbanStatus.todo),
        ],
      );
      expect(passing.qualifies, isTrue);
    });

    test('respects targetCount, active flag and weekday frequencyMask', () {
      // 2027-01-01 es viernes (bit 4 => 16). Bit 5 (sábado => 32) no aplica.
      final habits = [
        _habit(1, targetCount: 3),
        _habit(2, active: false),
        _habit(3, frequencyMask: 32),
      ];

      final incomplete = service.evaluateDay(
        date: day,
        habits: habits,
        logs: [_log(1, 1, day, 2)],
        tasks: const [],
      );
      expect(incomplete.scheduledHabits, 1);
      expect(incomplete.qualifies, isFalse);

      final complete = service.evaluateDay(
        date: day,
        habits: habits,
        logs: [_log(1, 1, day, 3)],
        tasks: const [],
      );
      expect(complete.qualifies, isTrue);
    });

    test('does not qualify an empty day with neither habits nor level 10 tasks', () {
      final result = service.evaluateDay(
        date: day,
        habits: const [],
        logs: const [],
        tasks: [_task(1, importance: 7, scheduledDate: day, status: KanbanStatus.done)],
      );
      expect(result.qualifies, isFalse);
    });
  });

  group('StreakService.calculateCurrentStreak', () {
    test('counts consecutive days including today and stops at first gap', () {
      final habits = [_habit(1)];
      final today = DateTime(2027, 1, 5);
      final logs = [
        _log(1, 1, DateTime(2027, 1, 1), 1), // antes del hueco
        // 2027-01-02 sin completar (hueco)
        _log(2, 1, DateTime(2027, 1, 3), 1),
        _log(3, 1, DateTime(2027, 1, 4), 1),
        _log(4, 1, DateTime(2027, 1, 5), 1),
      ];

      expect(
        service.calculateCurrentStreak(
          today: today,
          habits: habits,
          logs: logs,
          tasks: const [],
        ),
        3,
      );
    });

    test('preserves ongoing streak from yesterday when today is not yet completed', () {
      final habits = [_habit(1)];
      final today = DateTime(2027, 1, 5);
      final logs = [
        _log(1, 1, DateTime(2027, 1, 3), 1),
        _log(2, 1, DateTime(2027, 1, 4), 1),
      ];

      expect(
        service.calculateCurrentStreak(
          today: today,
          habits: habits,
          logs: logs,
          tasks: const [],
        ),
        2,
      );
    });

    test('returns 0 when both today and yesterday fail', () {
      final habits = [_habit(1)];
      final logs = [_log(1, 1, DateTime(2027, 1, 3), 1)];

      expect(
        service.calculateCurrentStreak(
          today: DateTime(2027, 1, 5),
          habits: habits,
          logs: logs,
          tasks: const [],
        ),
        0,
      );
    });
  });

  group('StreakService con SQLite en memoria', () {
    test('calculates streak from repositories and persisted threshold', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final habitRepo = HabitRepository(db);
      final taskRepo = TaskRepository(db);
      final settingsRepo = SettingsRepository(db);

      final h1 = await habitRepo.create(HabitsCompanion.insert(title: 'Agua'));
      final h2 = await habitRepo.create(HabitsCompanion.insert(title: 'Leer'));

      final d1 = DateTime(2027, 1, 1);
      final d2 = DateTime(2027, 1, 2);

      // Día 1: 2/2 hábitos + tarea nivel 10 completada => suma
      await habitRepo.upsertLog(habitId: h1, date: d1, completedCount: 1);
      await habitRepo.upsertLog(habitId: h2, date: d1, completedCount: 1);
      final keyTaskId = await taskRepo.create(
        TasksCompanion.insert(
          title: 'Entregar hito',
          importance: const Value(10),
          scheduledDate: Value(d1),
        ),
      );
      await taskRepo.setCompleted(keyTaskId, completed: true, now: d1);

      // Día 2: 2/2 hábitos, sin tareas nivel 10 => suma
      await habitRepo.upsertLog(habitId: h1, date: d2, completedCount: 1);
      await habitRepo.upsertLog(habitId: h2, date: d2, completedCount: 1);

      final settings = await settingsRepo.get();
      final streak = service.calculateCurrentStreak(
        today: d2,
        habits: await habitRepo.getAll(activeOnly: false),
        logs: await habitRepo.getLogsInRange(d1, d2),
        tasks: await taskRepo.getInDateRange(d1, d2),
        threshold: settings.streakThreshold,
      );
      expect(streak, 2);
    });
  });
}
