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
  HabitTrackingMode trackingMode = HabitTrackingMode.count,
  bool active = true,
}) => Habit(
  id: id,
  title: 'H$id',
  iconKey: 'check',
  frequencyMask: frequencyMask,
  targetCount: targetCount,
  trackingMode: trackingMode,
  active: active,
  createdAt: DateTime(2026, 12, 1),
);

HabitLog _log(
  int id,
  int habitId,
  DateTime day, {
  int count = 0,
  int elapsedSeconds = 0,
}) => HabitLog(
  id: id,
  habitId: habitId,
  logDate: normalizeDate(day),
  completedCount: count,
  elapsedSeconds: elapsedSeconds,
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
      final logs = [for (var i = 1; i <= 4; i++) _log(i, i, day, count: 1)];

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
      expect(result.status, DayStreakStatus.met);
    });

    test('fails below 80% habits (3/5 = 60%)', () {
      final habits = [for (var i = 1; i <= 5; i++) _habit(i)];
      final logs = [for (var i = 1; i <= 3; i++) _log(i, i, day, count: 1)];

      final result = service.evaluateDay(
        date: day,
        habits: habits,
        logs: logs,
        tasks: const [],
      );
      expect(result.qualifies, isFalse);
      expect(result.status, DayStreakStatus.missed);
    });

    test('evaluates timer habits using elapsedSeconds >= targetCount * 60', () {
      final habits = [
        _habit(1, targetCount: 25, trackingMode: HabitTrackingMode.timer),
      ];

      final short = service.evaluateDay(
        date: day,
        habits: habits,
        logs: [_log(1, 1, day, elapsedSeconds: 24 * 60 + 59)],
        tasks: const [],
      );
      expect(short.qualifies, isFalse);

      final met = service.evaluateDay(
        date: day,
        habits: habits,
        logs: [_log(1, 1, day, elapsedSeconds: 25 * 60)],
        tasks: const [],
      );
      expect(met.qualifies, isTrue);
    });

    test('requires 100% of level 10 tasks and ignores incomplete lower-priority tasks', () {
      final habits = [_habit(1)];
      final logs = [_log(1, 1, day, count: 1)];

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

    test('marks empty day as rest without qualifying', () {
      final result = service.evaluateDay(
        date: day,
        habits: const [],
        logs: const [],
        tasks: [_task(1, importance: 7, scheduledDate: day, status: KanbanStatus.done)],
      );
      expect(result.qualifies, isFalse);
      expect(result.status, DayStreakStatus.rest);
    });
  });

  group('StreakService nueva tolerancia (> 2 días fallados consecutivos)', () {
    test('preserves streak after 1 missed day and resumes counting', () {
      final habits = [_habit(1)];
      final summary = service.calculateSummary(
        today: DateTime(2027, 1, 5),
        habits: habits,
        logs: [
          _log(1, 1, DateTime(2027, 1, 1), count: 1),
          _log(2, 1, DateTime(2027, 1, 2), count: 1),
          // 2027-01-03 fallado (1 día)
          _log(3, 1, DateTime(2027, 1, 4), count: 1),
          _log(4, 1, DateTime(2027, 1, 5), count: 1),
        ],
        tasks: const [],
      );
      expect(summary.currentStreak, 4);
      expect(summary.bestStreak, 4);
      expect(summary.consecutiveMisses, 0);
      expect(summary.last30Days, hasLength(30));
    });

    test('preserves streak after 2 consecutive missed days and reports 2/2 grace used', () {
      final habits = [_habit(1)];
      final summary = service.calculateSummary(
        today: DateTime(2027, 1, 5),
        habits: habits,
        logs: [
          _log(1, 1, DateTime(2027, 1, 1), count: 1),
          _log(2, 1, DateTime(2027, 1, 2), count: 1),
          // 2027-01-03 y 2027-01-04 fallados (2 seguidos); 2027-01-05 pending
        ],
        tasks: const [],
      );
      expect(summary.currentStreak, 2);
      expect(summary.bestStreak, 2);
      expect(summary.consecutiveMisses, 2);
      expect(summary.todayResult.status, DayStreakStatus.pending);
    });

    test('resets streak to 0 after 3 consecutive missed days while keeping bestStreak', () {
      final habits = [_habit(1)];
      final summary = service.calculateSummary(
        today: DateTime(2027, 1, 6),
        habits: habits,
        logs: [
          _log(1, 1, DateTime(2027, 1, 1), count: 1),
          _log(2, 1, DateTime(2027, 1, 2), count: 1),
          // 3, 4, 5 fallados (3 seguidos) -> reinicio a 0
        ],
        tasks: const [],
      );
      expect(summary.currentStreak, 0);
      expect(summary.bestStreak, 2);
      expect(summary.consecutiveMisses, 0);
    });

    test('rest days do not increment consecutiveMisses', () {
      // Lunes a viernes (bits 0..4 => 31). Sábado 2 ene y domingo 3 ene son descanso.
      final habits = [_habit(1, frequencyMask: 31)];
      final summary = service.calculateSummary(
        today: DateTime(2027, 1, 6), // miércoles
        habits: habits,
        logs: [
          _log(1, 1, DateTime(2027, 1, 1), count: 1), // viernes cumplido
          // sáb 2 y dom 3 = rest; lun 4 y mar 5 = 2 missed; mié 6 = cumplido
          _log(2, 1, DateTime(2027, 1, 6), count: 1),
        ],
        tasks: const [],
      );
      expect(summary.currentStreak, 2);
      expect(summary.consecutiveMisses, 0);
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
      final h2 = await habitRepo.create(
        HabitsCompanion.insert(
          title: 'Leer',
          trackingMode: const Value(HabitTrackingMode.timer),
          targetCount: const Value(20),
        ),
      );

      final d1 = DateTime(2027, 1, 1);
      final d2 = DateTime(2027, 1, 2);

      await habitRepo.upsertLog(habitId: h1, date: d1, completedCount: 1);
      await habitRepo.addElapsedSeconds(
        habitId: h2,
        date: d1,
        deltaSeconds: 1200,
      );
      final keyTaskId = await taskRepo.create(
        TasksCompanion.insert(
          title: 'Entregar hito',
          importance: const Value(10),
          scheduledDate: Value(d1),
        ),
      );
      await taskRepo.setCompleted(keyTaskId, completed: true, now: d1);

      await habitRepo.upsertLog(habitId: h1, date: d2, completedCount: 1);
      await habitRepo.addElapsedSeconds(
        habitId: h2,
        date: d2,
        deltaSeconds: 1500,
      );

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
