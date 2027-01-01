import 'dart:convert';

import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:minima_app/data/database/app_database.dart';
import 'package:minima_app/data/database/converters.dart';
import 'package:minima_app/data/repositories/container_repository.dart';
import 'package:minima_app/data/repositories/habit_repository.dart';
import 'package:minima_app/data/repositories/settings_repository.dart';
import 'package:minima_app/data/repositories/task_repository.dart';
import 'package:minima_app/main.dart';
import 'package:minima_app/services/backup_service.dart';
import 'package:minima_app/services/markdown_export_service.dart';
import 'package:minima_app/services/notification_service.dart';

class _ScheduledExactCall {
  const _ScheduledExactCall({
    required this.id,
    required this.scheduledAt,
    required this.title,
    required this.body,
  });

  final int id;
  final DateTime scheduledAt;
  final String title;
  final String body;
}

class _MorningCall {
  const _MorningCall({required this.id, required this.hour, required this.minute});

  final int id;
  final int hour;
  final int minute;
}

class _FakeNotificationScheduler implements NotificationScheduler {
  final Map<int, _ScheduledExactCall> exactById = {};
  _MorningCall? morning;
  final List<int> cancelledIds = [];
  int cancelAllCount = 0;

  @override
  Future<void> initialize() async {}

  @override
  Future<void> scheduleDailyMorning({
    required int id,
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) async {
    morning = _MorningCall(id: id, hour: hour, minute: minute);
  }

  @override
  Future<void> scheduleExact({
    required int id,
    required DateTime scheduledAt,
    required String title,
    required String body,
  }) async {
    exactById[id] = _ScheduledExactCall(
      id: id,
      scheduledAt: scheduledAt,
      title: title,
      body: body,
    );
  }

  @override
  Future<void> cancel(int id) async {
    cancelledIds.add(id);
    exactById.remove(id);
    if (morning?.id == id) morning = null;
  }

  @override
  Future<void> cancelAll() async {
    cancelAllCount++;
    exactById.clear();
    morning = null;
  }

  @override
  Future<NotificationPermissionStatus> getPermissionStatus() async =>
      const NotificationPermissionStatus(
        supported: true,
        notificationsGranted: true,
        exactAlarmsGranted: true,
      );

  @override
  Future<NotificationPermissionStatus> requestPermissions() =>
      getPermissionStatus();
}

void main() {
  final now = DateTime(2027, 1, 1, 10, 0);

  group('NotificationService', () {
    test('schedules exact alert at dueAt - 2h for level 10 and ignores level 9 or <2h', () async {
      final scheduler = _FakeNotificationScheduler();
      final service = NotificationService(
        scheduler: scheduler,
        nowProvider: () => now,
      );
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final taskRepo = TaskRepository(db, notifications: service);

      // Nivel 10 con límite a las 15:00 -> programa exactamente a las 13:00.
      final keyId = await taskRepo.create(
        TasksCompanion.insert(
          title: 'Entregar memoria',
          importance: const Value(10),
          dueAt: Value(DateTime(2027, 1, 1, 15, 0)),
        ),
      );
      final notifId = NotificationService.taskNotificationId(keyId);
      expect(scheduler.exactById[notifId]?.scheduledAt, DateTime(2027, 1, 1, 13, 0));

      // Nivel 9 no programa alerta.
      final imp9Id = await taskRepo.create(
        TasksCompanion.insert(
          title: 'Revisar apuntes',
          importance: const Value(9),
          dueAt: Value(DateTime(2027, 1, 1, 15, 0)),
        ),
      );
      expect(
        scheduler.exactById.containsKey(
          NotificationService.taskNotificationId(imp9Id),
        ),
        isFalse,
      );

      // Nivel 10 con dueAt en 1h30 (< 2h) no programa en el pasado.
      final tooSoonId = await taskRepo.create(
        TasksCompanion.insert(
          title: 'Muy próxima',
          importance: const Value(10),
          dueAt: Value(DateTime(2027, 1, 1, 11, 30)),
        ),
      );
      expect(
        scheduler.exactById.containsKey(
          NotificationService.taskNotificationId(tooSoonId),
        ),
        isFalse,
      );

      // Completar cancela; descompletar vuelve a programar; borrar cancela.
      await taskRepo.setCompleted(keyId, completed: true, now: now);
      expect(scheduler.exactById.containsKey(notifId), isFalse);

      await taskRepo.setCompleted(keyId, completed: false);
      expect(scheduler.exactById[notifId]?.scheduledAt, DateTime(2027, 1, 1, 13, 0));

      await taskRepo.delete(keyId);
      expect(scheduler.exactById.containsKey(notifId), isFalse);
    });

    test('toggles daily morning reminder on and off', () async {
      final scheduler = _FakeNotificationScheduler();
      final service = NotificationService(
        scheduler: scheduler,
        nowProvider: () => now,
      );

      await service.syncMorningReminder(
        const AppSetting(
          id: 1,
          morningReminderEnabled: true,
          morningReminderHour: 7,
          morningReminderMinute: 45,
          streakThreshold: 0.8,
        ),
      );
      expect(scheduler.morning?.hour, 7);
      expect(scheduler.morning?.minute, 45);

      await service.syncMorningReminder(
        const AppSetting(
          id: 1,
          morningReminderEnabled: false,
          morningReminderHour: 7,
          morningReminderMinute: 45,
          streakThreshold: 0.8,
        ),
      );
      expect(scheduler.morning, isNull);
    });
  });

  group('BackupService (.json schema_version 2)', () {
    test('round-trips all 5 tables including timer fields and resyncs notifications', () async {
      final scheduler = _FakeNotificationScheduler();
      final notifService = NotificationService(
        scheduler: scheduler,
        nowProvider: () => now,
      );
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final containerRepo = ContainerRepository(db);
      final taskRepo = TaskRepository(db);
      final habitRepo = HabitRepository(db);
      final settingsRepo = SettingsRepository(db);
      final backupService = BackupService(db, notifications: notifService);

      final studyId = await containerRepo.create(
        ContainersCompanion.insert(
          name: 'Bases de Datos',
          type: ContainerType.study,
          phaseOrTerm: const Value('2026-2'),
          targetDate: Value(DateTime(2027, 1, 20)),
          notesMd: const Value('# SQL\n- Índices B+'),
        ),
      );
      await taskRepo.create(
        TasksCompanion.insert(
          title: 'Práctica final',
          description: const Value('Scripts SQL y memoria'),
          importance: const Value(10),
          kanbanStatus: const Value(KanbanStatus.inProgress),
          scheduledDate: Value(DateTime(2027, 1, 1)),
          dueAt: Value(DateTime(2027, 1, 1, 18, 0)),
          containerId: Value(studyId),
        ),
      );
      final timerHabitId = await habitRepo.create(
        HabitsCompanion.insert(
          title: 'Estudio profundo',
          trackingMode: const Value(HabitTrackingMode.timer),
          targetCount: const Value(25),
        ),
      );
      await habitRepo.addElapsedSeconds(
        habitId: timerHabitId,
        date: DateTime(2027, 1, 1),
        deltaSeconds: 1860,
      );
      await settingsRepo.update(
        const AppSettingsCompanion(
          morningReminderEnabled: Value(true),
          morningReminderHour: Value(7),
          morningReminderMinute: Value(30),
        ),
      );

      final exported = await backupService.exportToJsonString(now: now);
      final decoded = jsonDecode(exported) as Map<String, dynamic>;
      expect(decoded['schema_version'], 2);

      // Limpiar toda la BD antes de importar.
      await db.delete(db.habitLogs).go();
      await db.delete(db.tasks).go();
      await db.delete(db.habits).go();
      await db.delete(db.containers).go();
      await db.delete(db.appSettings).go();
      expect(await taskRepo.getAll(), isEmpty);

      await backupService.importFromJsonString(exported);

      final restoredContainers = await containerRepo.getAll(includeArchived: true);
      expect(restoredContainers, hasLength(1));
      expect(restoredContainers.single.notesMd, '# SQL\n- Índices B+');

      final restoredTasks = await taskRepo.getAll();
      expect(restoredTasks, hasLength(1));
      expect(restoredTasks.single.kanbanStatus, KanbanStatus.inProgress);
      expect(restoredTasks.single.importance, 10);

      final restoredHabits = await habitRepo.getAll(activeOnly: false);
      expect(restoredHabits.single.trackingMode, HabitTrackingMode.timer);
      final restoredLogs = await habitRepo.getLogsForDate(DateTime(2027, 1, 1));
      expect(restoredLogs.single.elapsedSeconds, 1860);

      final restoredSettings = await settingsRepo.get();
      expect(restoredSettings.morningReminderEnabled, isTrue);
      expect(restoredSettings.morningReminderHour, 7);
      expect(restoredSettings.morningReminderMinute, 30);

      // Verifica que resyncAll reprogramó recordatorio matutino y tarea clave.
      expect(scheduler.cancelAllCount, 1);
      expect(scheduler.morning?.hour, 7);
      expect(scheduler.exactById, hasLength(1));
    });

    test('rejects malformed JSON or incompatible schema_version without touching DB', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final taskRepo = TaskRepository(db);
      final backupService = BackupService(db);

      await taskRepo.create(TasksCompanion.insert(title: 'Dato intacto'));

      await expectLater(
        () => backupService.importFromJsonString('{not-valid-json'),
        throwsA(isA<BackupFormatException>()),
      );
      await expectLater(
        () => backupService.importFromJsonString('{"schema_version": 99, "tables": {}}'),
        throwsA(isA<BackupFormatException>()),
      );

      final stillThere = await taskRepo.getAll();
      expect(stillThere.map((t) => t.title), ['Dato intacto']);
    });
  });

  group('MarkdownExportService', () {
    test('formats Kanban sections in exact order with 10 -> 1 priority, metadata and descriptions', () {
      const exporter = MarkdownExportService();
      final container = ContainerItem(
        id: 1,
        name: 'Bases de Datos',
        type: ContainerType.study,
        iconKey: 'graduation',
        phaseOrTerm: '2026-2',
        targetDate: DateTime(2027, 1, 20),
        notesMd: '- Repasar 3FN y BCNF',
        archived: false,
        createdAt: now,
      );

      final tasks = [
        Task(
          id: 1,
          title: 'Modelo ER',
          importance: 5,
          kanbanStatus: KanbanStatus.done,
          containerId: 1,
          iconKey: 'task',
          completedAt: now,
          createdAt: now,
        ),
        Task(
          id: 2,
          title: 'Práctica SQL',
          description: 'Subir scripts\nIncluir pruebas',
          importance: 10,
          kanbanStatus: KanbanStatus.inProgress,
          dueAt: DateTime(2027, 1, 15, 18, 30),
          containerId: 1,
          iconKey: 'code',
          createdAt: now,
        ),
        Task(
          id: 3,
          title: 'Repasar índices',
          importance: 8,
          kanbanStatus: KanbanStatus.todo,
          containerId: 1,
          iconKey: 'book',
          createdAt: now,
        ),
        Task(
          id: 4,
          title: 'Lectura extra',
          importance: 3,
          kanbanStatus: KanbanStatus.todo,
          containerId: 1,
          iconKey: 'book',
          createdAt: now,
        ),
      ];

      expect(exporter.fileNameFor(container), 'bases-de-datos.md');
      final md = exporter.generateMarkdown(container: container, tasks: tasks);

      expect(md, contains('# Bases de Datos'));
      expect(md, contains('- **Tipo:** Estudio'));
      expect(md, contains('- **Progreso:** 25 % (1/4 finalizadas)'));
      expect(md, contains('- **Curso / Cuatrimestre:** 2026-2'));
      expect(md, contains('- **Próximo examen:** 2027-01-20'));
      expect(md, contains('## Notas\n\n- Repasar 3FN y BCNF'));

      final idxInProgress = md.indexOf('## En proceso');
      final idxTodo = md.indexOf('## Por hacer');
      final idxDone = md.indexOf('## Finalizado');
      expect(idxInProgress, greaterThan(0));
      expect(idxTodo, greaterThan(idxInProgress));
      expect(idxDone, greaterThan(idxTodo));

      expect(
        md,
        contains(
          '- [ ] **Práctica SQL** [Imp: 10 | CLAVE] · Lím: 2027-01-15 18:30\n  Subir scripts\n  Incluir pruebas',
        ),
      );
      expect(md.indexOf('Repasar índices'), lessThan(md.indexOf('Lectura extra')));
      expect(md, contains('- [x] **Modelo ER** [Imp: 5 | LEVE]'));
    });
  });

  group('UI Fase 4 · SettingsSheet y exportar .md', () {
    testWidgets('opens SettingsSheet from Hoy header and toggles morning reminder', (
      tester,
    ) async {
      final scheduler = _FakeNotificationScheduler();
      final notifService = NotificationService(
        scheduler: scheduler,
        nowProvider: () => now,
      );
      final db = AppDatabase(
        DatabaseConnection(
          NativeDatabase.memory(),
          closeStreamsSynchronously: true,
        ),
      );
      addTearDown(db.close);

      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MinimaApp(
          database: db,
          notifications: notifService,
          nowProvider: () => now,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('today_settings_button')));
      await tester.pumpAndSettle();

      expect(find.text('Ajustes'), findsOneWidget);
      expect(find.byKey(const ValueKey('settings_export_backup')), findsOneWidget);
      expect(find.byKey(const ValueKey('settings_import_backup')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('settings_morning_switch')));
      await tester.pumpAndSettle();

      expect(scheduler.morning?.hour, 8);
      expect(scheduler.morning?.minute, 0);
    });
  });
}
