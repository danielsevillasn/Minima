import 'package:drift/drift.dart';

import 'converters.dart';

/// Contenedores de Estudios y Proyectos (tabla `containers`).
@DataClassName('ContainerItem')
class Containers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1)();
  TextColumn get type => textEnum<ContainerType>()();
  TextColumn get iconKey => text().withDefault(const Constant('folder'))();
  TextColumn get phaseOrTerm => text().nullable()();
  TextColumn get targetDate => text().map(const DateOnlyConverter()).nullable()();
  TextColumn get notesMd => text().withDefault(const Constant(''))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Tareas diarias, planificadas o vinculadas a un contenedor (tabla `tasks`).
class Tasks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1)();
  TextColumn get description => text().nullable()();
  IntColumn get importance => integer().withDefault(const Constant(5))();
  TextColumn get kanbanStatus =>
      text().map(const KanbanStatusConverter()).withDefault(const Constant('todo'))();
  TextColumn get scheduledDate => text().map(const DateOnlyConverter()).nullable()();
  DateTimeColumn get dueAt => dateTime().nullable()();
  IntColumn get containerId => integer().nullable().references(
    Containers,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get iconKey => text().withDefault(const Constant('task'))();
  DateTimeColumn get completedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<String> get customConstraints => [
    'CHECK (importance BETWEEN 1 AND 10)',
  ];
}

/// Hábitos diarios o recurrentes por máscara semanal (tabla `habits`).
class Habits extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1)();
  TextColumn get iconKey => text().withDefault(const Constant('check'))();
  // Bit 0 = lunes .. bit 6 = domingo; 127 equivale a todos los días.
  IntColumn get frequencyMask => integer().withDefault(const Constant(127))();
  // En modo `count`: repeticiones diarias. En modo `timer`: minutos mínimos.
  IntColumn get targetCount => integer().withDefault(const Constant(1))();
  TextColumn get trackingMode =>
      textEnum<HabitTrackingMode>().withDefault(const Constant('count'))();
  BoolColumn get active => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<String> get customConstraints => [
    'CHECK (target_count >= 1)',
  ];
}

/// Registro diario de cumplimiento por hábito (tabla `habit_logs`).
class HabitLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get habitId => integer().references(
    Habits,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get logDate => text().map(const DateOnlyConverter())();
  IntColumn get completedCount => integer().withDefault(const Constant(0))();
  IntColumn get elapsedSeconds => integer().withDefault(const Constant(0))();

  @override
  List<Set<Column>> get uniqueKeys => [
    {habitId, logDate},
  ];

  @override
  List<String> get customConstraints => [
    'CHECK (completed_count >= 0)',
    'CHECK (elapsed_seconds >= 0)',
  ];
}

/// Configuración local única de la aplicación (tabla `app_settings`).
@DataClassName('AppSetting')
class AppSettings extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  BoolColumn get morningReminderEnabled =>
      boolean().withDefault(const Constant(false))();
  IntColumn get morningReminderHour => integer().withDefault(const Constant(8))();
  IntColumn get morningReminderMinute => integer().withDefault(const Constant(0))();
  RealColumn get streakThreshold => real().withDefault(const Constant(0.8))();
  IntColumn get activeTimerHabitId => integer().nullable()();
  DateTimeColumn get activeTimerStartedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (id = 1)',
    'CHECK (morning_reminder_hour BETWEEN 0 AND 23)',
    'CHECK (morning_reminder_minute BETWEEN 0 AND 59)',
    'CHECK (streak_threshold >= 0.0 AND streak_threshold <= 1.0)',
  ];
}
