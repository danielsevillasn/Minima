import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minima_app/data/database/app_database.dart';
import 'package:minima_app/data/database/converters.dart';
import 'package:minima_app/data/repositories/container_repository.dart';
import 'package:minima_app/data/repositories/habit_repository.dart';
import 'package:minima_app/data/repositories/settings_repository.dart';
import 'package:minima_app/data/repositories/task_repository.dart';

void main() {
  late AppDatabase db;
  late ContainerRepository containerRepo;
  late TaskRepository taskRepo;
  late HabitRepository habitRepo;
  late SettingsRepository settingsRepo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    containerRepo = ContainerRepository(db);
    taskRepo = TaskRepository(db);
    habitRepo = HabitRepository(db);
    settingsRepo = SettingsRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('ContainerRepository CRUD', () {
    test('creates, filters by type/archive, updates and sets tasks containerId null on delete', () async {
      final studyId = await containerRepo.create(
        ContainersCompanion.insert(
          name: 'Bases de Datos',
          type: ContainerType.study,
          iconKey: const Value('book'),
          phaseOrTerm: const Value('2026-2'),
          targetDate: Value(DateTime(2027, 1, 20, 15, 30)),
          notesMd: const Value('# SQL\n- Normalización'),
        ),
      );
      final projectId = await containerRepo.create(
        ContainersCompanion.insert(
          name: 'Mínima',
          type: ContainerType.project,
          phaseOrTerm: const Value('Fase 1'),
        ),
      );

      final study = await containerRepo.getById(studyId);
      expect(study, isNotNull);
      expect(study!.type, ContainerType.study);
      expect(study.targetDate, DateTime(2027, 1, 20));
      expect(study.notesMd, '# SQL\n- Normalización');

      expect(await containerRepo.getAll(type: ContainerType.study), hasLength(1));
      expect(await containerRepo.getAll(type: ContainerType.project), hasLength(1));

      await containerRepo.setArchived(projectId, archived: true);
      expect(await containerRepo.getAll(), hasLength(1));
      expect(await containerRepo.getAll(includeArchived: true), hasLength(2));

      await containerRepo.update(
        ContainersCompanion(
          id: Value(studyId),
          name: const Value('Bases de Datos II'),
        ),
      );
      expect((await containerRepo.getById(studyId))!.name, 'Bases de Datos II');

      final taskId = await taskRepo.create(
        TasksCompanion.insert(
          title: 'Entregar práctica 3',
          containerId: Value(studyId),
        ),
      );

      await containerRepo.delete(studyId);
      expect(await containerRepo.getById(studyId), isNull);
      final orphanTask = await taskRepo.getById(taskId);
      expect(orphanTask, isNotNull);
      expect(orphanTask!.containerId, isNull);
    });
  });

  group('TaskRepository CRUD & orden 10 -> 1', () {
    test('orders tasks strictly descending by importance (10 -> 1) with deterministic tie-breakers', () async {
      final day = DateTime(2027, 1, 1);

      await taskRepo.create(
        TasksCompanion.insert(
          title: 'Leve',
          importance: const Value(3),
          scheduledDate: Value(day),
        ),
      );
      await taskRepo.create(
        TasksCompanion.insert(
          title: 'Clave tarde',
          importance: const Value(10),
          scheduledDate: Value(day),
          dueAt: Value(DateTime(2027, 1, 1, 18, 0)),
        ),
      );
      await taskRepo.create(
        TasksCompanion.insert(
          title: 'Importante',
          importance: const Value(7),
          scheduledDate: Value(day),
        ),
      );
      await taskRepo.create(
        TasksCompanion.insert(
          title: 'Clave temprano',
          importance: const Value(10),
          scheduledDate: Value(day),
          dueAt: Value(DateTime(2027, 1, 1, 11, 0)),
        ),
      );
      await taskRepo.create(
        TasksCompanion.insert(
          title: 'Clave sin hora',
          importance: const Value(10),
          scheduledDate: Value(day),
        ),
      );
      await taskRepo.create(
        TasksCompanion.insert(
          title: 'Mínima prioridad',
          importance: const Value(1),
          scheduledDate: Value(day),
        ),
      );

      final ordered = await taskRepo.getForDate(day);
      expect(
        ordered.map((t) => (t.title, t.importance)).toList(),
        [
          ('Clave temprano', 10),
          ('Clave tarde', 10),
          ('Clave sin hora', 10),
          ('Importante', 7),
          ('Leve', 3),
          ('Mínima prioridad', 1),
        ],
      );
    });

    test('updates kanban status syncing completedAt and filters globally', () async {
      final containerId = await containerRepo.create(
        ContainersCompanion.insert(name: 'Redes', type: ContainerType.study),
      );
      final t1 = await taskRepo.create(
        TasksCompanion.insert(
          title: 'Tema 4',
          description: const Value('Resumen de enrutamiento'),
          importance: const Value(8),
          containerId: Value(containerId),
          scheduledDate: Value(DateTime(2027, 1, 2)),
        ),
      );
      final t2 = await taskRepo.create(
        TasksCompanion.insert(
          title: 'Examen parcial',
          importance: const Value(10),
          containerId: Value(containerId),
          scheduledDate: Value(DateTime(2027, 1, 3)),
        ),
      );

      final completedTime = DateTime(2027, 1, 2, 19, 0);
      await taskRepo.updateKanbanStatus(
        t1,
        KanbanStatus.done,
        now: completedTime,
      );
      var loaded = await taskRepo.getById(t1);
      expect(loaded!.kanbanStatus, KanbanStatus.done);
      expect(loaded.completedAt, completedTime);

      await taskRepo.updateKanbanStatus(t1, KanbanStatus.inProgress);
      loaded = await taskRepo.getById(t1);
      expect(loaded!.kanbanStatus, KanbanStatus.inProgress);
      expect(loaded.completedAt, isNull);

      expect(
        await taskRepo.getAll(containerId: containerId, importance: 10),
        hasLength(1),
      );
      expect(
        await taskRepo.getAll(status: KanbanStatus.inProgress),
        hasLength(1),
      );
      expect(
        await taskRepo.getInDateRange(DateTime(2027, 1, 2), DateTime(2027, 1, 3)),
        hasLength(2),
      );

      await taskRepo.delete(t2);
      expect(await taskRepo.getById(t2), isNull);
    });

    test('rejects importance outside 1..10', () async {
      expect(
        () => taskRepo.create(
          TasksCompanion.insert(title: 'Inválida 0', importance: const Value(0)),
        ),
        throwsRangeError,
      );
      expect(
        () => taskRepo.create(
          TasksCompanion.insert(title: 'Inválida 11', importance: const Value(11)),
        ),
        throwsRangeError,
      );
    });
  });

  group('HabitRepository & HabitLogs CRUD', () {
    test('schedules by weekday mask, upserts/increments logs and cascades delete', () async {
      // Lunes a viernes: bits 0..4 => 31
      final weekdayHabitId = await habitRepo.create(
        HabitsCompanion.insert(
          title: 'Código 1h',
          frequencyMask: const Value(31),
          targetCount: const Value(2),
        ),
      );
      final dailyHabitId = await habitRepo.create(
        HabitsCompanion.insert(title: 'Agua 2L'),
      );

      // 2027-01-01 es viernes; 2027-01-02 es sábado.
      final friday = DateTime(2027, 1, 1);
      final saturday = DateTime(2027, 1, 2);

      expect(await habitRepo.getScheduledForDate(friday), hasLength(2));
      expect(
        (await habitRepo.getScheduledForDate(saturday)).map((h) => h.id),
        [dailyHabitId],
      );

      await habitRepo.upsertLog(
        habitId: weekdayHabitId,
        date: friday,
        completedCount: 1,
      );
      await habitRepo.upsertLog(
        habitId: weekdayHabitId,
        date: friday,
        completedCount: 2,
      );
      final logs = await habitRepo.getLogsForDate(friday);
      expect(logs, hasLength(1));
      expect(logs.single.completedCount, 2);

      expect(
        await habitRepo.incrementLog(habitId: weekdayHabitId, date: friday),
        3,
      );
      expect(
        await habitRepo.incrementLog(
          habitId: weekdayHabitId,
          date: friday,
          delta: -10,
        ),
        0,
      );

      // Al borrar el hábito, SQLite debe borrar sus habit_logs por ON DELETE CASCADE.
      await habitRepo.delete(weekdayHabitId);
      expect(await habitRepo.getLogsForDate(friday), isEmpty);
    });
  });

  group('SettingsRepository CRUD', () {
    test('seeds default settings and persists updates', () async {
      final initial = await settingsRepo.get();
      expect(initial.id, 1);
      expect(initial.morningReminderEnabled, isFalse);
      expect(initial.morningReminderHour, 8);
      expect(initial.morningReminderMinute, 0);
      expect(initial.streakThreshold, closeTo(0.8, 1e-9));

      await settingsRepo.update(
        const AppSettingsCompanion(
          morningReminderEnabled: Value(true),
          morningReminderHour: Value(7),
          morningReminderMinute: Value(30),
          streakThreshold: Value(0.85),
        ),
      );

      final updated = await settingsRepo.get();
      expect(updated.morningReminderEnabled, isTrue);
      expect(updated.morningReminderHour, 7);
      expect(updated.morningReminderMinute, 30);
      expect(updated.streakThreshold, closeTo(0.85, 1e-9));
    });
  });
}
