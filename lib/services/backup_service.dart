import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/database/app_database.dart';
import '../data/database/converters.dart';
import 'notification_service.dart';

class BackupFormatException implements Exception {
  const BackupFormatException(this.message);

  final String message;

  @override
  String toString() => message;
}

class _ParsedBackup {
  const _ParsedBackup({
    required this.containers,
    required this.tasks,
    required this.habits,
    required this.habitLogs,
    required this.settings,
  });

  final List<ContainersCompanion> containers;
  final List<TasksCompanion> tasks;
  final List<HabitsCompanion> habits;
  final List<HabitLogsCompanion> habitLogs;
  final AppSettingsCompanion? settings;
}

/// Exportación e importación integral de SQLite en formato `.json` (`schema_version: 2`).
class BackupService {
  BackupService(this._db, {this.notifications});

  static const int currentSchemaVersion = 2;
  static const _kanbanConverter = KanbanStatusConverter();
  static const _dateOnlyConverter = DateOnlyConverter();

  final AppDatabase _db;
  final NotificationService? notifications;

  Future<String> exportToJsonString({DateTime? now}) async {
    final containers = await _db.select(_db.containers).get();
    final tasks = await _db.select(_db.tasks).get();
    final habits = await _db.select(_db.habits).get();
    final habitLogs = await _db.select(_db.habitLogs).get();
    final settingsList = await _db.select(_db.appSettings).get();

    final payload = {
      'schema_version': currentSchemaVersion,
      'exported_at': (now ?? DateTime.now()).toUtc().toIso8601String(),
      'tables': {
        'containers': [
          for (final c in containers)
            {
              'id': c.id,
              'name': c.name,
              'type': c.type.name,
              'icon_key': c.iconKey,
              'phase_or_term': c.phaseOrTerm,
              'target_date': c.targetDate != null
                  ? _dateOnlyConverter.toSql(c.targetDate!)
                  : null,
              'notes_md': c.notesMd,
              'archived': c.archived,
              'created_at': c.createdAt.toUtc().toIso8601String(),
            },
        ],
        'tasks': [
          for (final t in tasks)
            {
              'id': t.id,
              'title': t.title,
              'description': t.description,
              'importance': t.importance,
              'kanban_status': _kanbanConverter.toSql(t.kanbanStatus),
              'scheduled_date': t.scheduledDate != null
                  ? _dateOnlyConverter.toSql(t.scheduledDate!)
                  : null,
              'due_at': t.dueAt?.toUtc().toIso8601String(),
              'container_id': t.containerId,
              'icon_key': t.iconKey,
              'completed_at': t.completedAt?.toUtc().toIso8601String(),
              'created_at': t.createdAt.toUtc().toIso8601String(),
            },
        ],
        'habits': [
          for (final h in habits)
            {
              'id': h.id,
              'title': h.title,
              'icon_key': h.iconKey,
              'frequency_mask': h.frequencyMask,
              'target_count': h.targetCount,
              'tracking_mode': h.trackingMode.name,
              'active': h.active,
              'created_at': h.createdAt.toUtc().toIso8601String(),
            },
        ],
        'habit_logs': [
          for (final l in habitLogs)
            {
              'id': l.id,
              'habit_id': l.habitId,
              'log_date': _dateOnlyConverter.toSql(l.logDate),
              'completed_count': l.completedCount,
              'elapsed_seconds': l.elapsedSeconds,
            },
        ],
        'app_settings': settingsList.isEmpty
            ? null
            : {
                'id': settingsList.first.id,
                'morning_reminder_enabled':
                    settingsList.first.morningReminderEnabled,
                'morning_reminder_hour': settingsList.first.morningReminderHour,
                'morning_reminder_minute':
                    settingsList.first.morningReminderMinute,
                'streak_threshold': settingsList.first.streakThreshold,
                'active_timer_habit_id': settingsList.first.activeTimerHabitId,
                'active_timer_started_at': settingsList
                    .first
                    .activeTimerStartedAt
                    ?.toUtc()
                    .toIso8601String(),
              },
      },
    };

    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Valida el JSON en memoria y restaura todas las tablas en una única transacción SQLite.
  Future<void> importFromJsonString(String rawJson) async {
    final parsed = _parseAndValidate(rawJson);

    await _db.transaction(() async {
      await _db.delete(_db.habitLogs).go();
      await _db.delete(_db.tasks).go();
      await _db.delete(_db.habits).go();
      await _db.delete(_db.containers).go();
      await _db.delete(_db.appSettings).go();

      for (final c in parsed.containers) {
        await _db.into(_db.containers).insert(c);
      }
      for (final h in parsed.habits) {
        await _db.into(_db.habits).insert(h);
      }
      for (final t in parsed.tasks) {
        await _db.into(_db.tasks).insert(t);
      }
      for (final l in parsed.habitLogs) {
        await _db.into(_db.habitLogs).insert(l);
      }
      await _db.into(_db.appSettings).insert(
        parsed.settings ?? const AppSettingsCompanion(id: Value(1)),
      );
    });

    await notifications?.resyncAll(_db);
  }

  Future<File> writeBackupFile({DateTime? now}) async {
    final json = await exportToJsonString(now: now);
    final dir = await getTemporaryDirectory();
    final ts = now ?? DateTime.now();
    final stamp =
        '${ts.year}${ts.month.toString().padLeft(2, '0')}${ts.day.toString().padLeft(2, '0')}_'
        '${ts.hour.toString().padLeft(2, '0')}${ts.minute.toString().padLeft(2, '0')}';
    final file = File('${dir.path}${Platform.pathSeparator}minima_backup_$stamp.json');
    return file.writeAsString(json, encoding: utf8);
  }

  Future<void> exportAndShare({DateTime? now}) async {
    final file = await writeBackupFile(now: now);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/json')],
        subject: 'Copia de seguridad Mínima',
      ),
    );
  }

  /// Abre el selector nativo para elegir un `.json` y lo importa. Devuelve `false` si se canceló.
  Future<bool> pickAndImport() async {
    final picked = await FilePicker.pickFile(
      dialogTitle: 'Seleccionar backup de Mínima (.json)',
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (picked == null) return false;

    final bytes = await picked.readAsBytes();
    final content = utf8.decode(bytes);

    await importFromJsonString(content);
    return true;
  }

  _ParsedBackup _parseAndValidate(String rawJson) {
    final Object? decoded;
    try {
      decoded = jsonDecode(rawJson);
    } catch (_) {
      throw const BackupFormatException('El archivo no contiene JSON válido.');
    }

    if (decoded is! Map<String, dynamic>) {
      throw const BackupFormatException('Estructura de backup inválida.');
    }

    final version = decoded['schema_version'];
    if (version is! int || version != currentSchemaVersion) {
      throw BackupFormatException(
        'Versión de backup no compatible ($version). Se esperaba schema_version: $currentSchemaVersion.',
      );
    }

    final tables = decoded['tables'];
    if (tables is! Map<String, dynamic>) {
      throw const BackupFormatException('Falta el bloque "tables" en el backup.');
    }

    final rawContainers = _requireList(tables, 'containers');
    final rawTasks = _requireList(tables, 'tasks');
    final rawHabits = _requireList(tables, 'habits');
    final rawLogs = _requireList(tables, 'habit_logs');

    final containers = <ContainersCompanion>[
      for (final row in rawContainers) _parseContainer(_requireMap(row, 'containers')),
    ];
    final habits = <HabitsCompanion>[
      for (final row in rawHabits) _parseHabit(_requireMap(row, 'habits')),
    ];
    final tasks = <TasksCompanion>[
      for (final row in rawTasks) _parseTask(_requireMap(row, 'tasks')),
    ];
    final habitLogs = <HabitLogsCompanion>[
      for (final row in rawLogs) _parseHabitLog(_requireMap(row, 'habit_logs')),
    ];

    AppSettingsCompanion? settings;
    final rawSettings = tables['app_settings'];
    if (rawSettings != null) {
      settings = _parseSettings(_requireMap(rawSettings, 'app_settings'));
    }

    return _ParsedBackup(
      containers: containers,
      tasks: tasks,
      habits: habits,
      habitLogs: habitLogs,
      settings: settings,
    );
  }

  List<dynamic> _requireList(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value is! List) {
      throw BackupFormatException('La tabla "$key" falta o no es una lista.');
    }
    return value;
  }

  Map<String, dynamic> _requireMap(Object? value, String table) {
    if (value is! Map<String, dynamic>) {
      throw BackupFormatException('Registro inválido en la tabla "$table".');
    }
    return value;
  }

  int _requireInt(Map<String, dynamic> row, String key, String table) {
    final value = row[key];
    if (value is! int) {
      throw BackupFormatException('Campo "$key" inválido en "$table".');
    }
    return value;
  }

  String _requireString(Map<String, dynamic> row, String key, String table) {
    final value = row[key];
    if (value is! String || value.isEmpty) {
      throw BackupFormatException('Campo "$key" inválido en "$table".');
    }
    return value;
  }

  DateTime? _optionalDateTime(Map<String, dynamic> row, String key, String table) {
    final value = row[key];
    if (value == null) return null;
    if (value is! String) {
      throw BackupFormatException('Fecha "$key" inválida en "$table".');
    }
    try {
      return DateTime.parse(value).toLocal();
    } catch (_) {
      throw BackupFormatException('Formato de fecha "$key" inválido en "$table".');
    }
  }

  DateTime? _optionalDateOnly(Map<String, dynamic> row, String key, String table) {
    final value = row[key];
    if (value == null) return null;
    if (value is! String) {
      throw BackupFormatException('Fecha "$key" inválida en "$table".');
    }
    try {
      return _dateOnlyConverter.fromSql(value);
    } catch (_) {
      throw BackupFormatException('Fecha "$key" malformada en "$table".');
    }
  }

  ContainersCompanion _parseContainer(Map<String, dynamic> row) {
    final id = _requireInt(row, 'id', 'containers');
    final name = _requireString(row, 'name', 'containers');
    final typeRaw = _requireString(row, 'type', 'containers');
    final type = ContainerType.values.where((t) => t.name == typeRaw).firstOrNull;
    if (type == null) {
      throw BackupFormatException('Tipo de contenedor inválido: $typeRaw');
    }
    return ContainersCompanion(
      id: Value(id),
      name: Value(name),
      type: Value(type),
      iconKey: Value((row['icon_key'] as String?) ?? 'folder'),
      phaseOrTerm: Value(row['phase_or_term'] as String?),
      targetDate: Value(_optionalDateOnly(row, 'target_date', 'containers')),
      notesMd: Value((row['notes_md'] as String?) ?? ''),
      archived: Value((row['archived'] as bool?) ?? false),
      createdAt: Value(
        _optionalDateTime(row, 'created_at', 'containers') ?? DateTime.now(),
      ),
    );
  }

  TasksCompanion _parseTask(Map<String, dynamic> row) {
    final id = _requireInt(row, 'id', 'tasks');
    final title = _requireString(row, 'title', 'tasks');
    final importance = _requireInt(row, 'importance', 'tasks');
    if (importance < 1 || importance > 10) {
      throw BackupFormatException('Importancia fuera de rango (1..10): $importance');
    }
    final statusRaw = (row['kanban_status'] as String?) ?? 'todo';
    final KanbanStatus status;
    try {
      status = _kanbanConverter.fromSql(statusRaw);
    } catch (_) {
      throw BackupFormatException('Estado kanban inválido: $statusRaw');
    }
    return TasksCompanion(
      id: Value(id),
      title: Value(title),
      description: Value(row['description'] as String?),
      importance: Value(importance),
      kanbanStatus: Value(status),
      scheduledDate: Value(_optionalDateOnly(row, 'scheduled_date', 'tasks')),
      dueAt: Value(_optionalDateTime(row, 'due_at', 'tasks')),
      containerId: Value(row['container_id'] as int?),
      iconKey: Value((row['icon_key'] as String?) ?? 'task'),
      completedAt: Value(_optionalDateTime(row, 'completed_at', 'tasks')),
      createdAt: Value(
        _optionalDateTime(row, 'created_at', 'tasks') ?? DateTime.now(),
      ),
    );
  }

  HabitsCompanion _parseHabit(Map<String, dynamic> row) {
    final id = _requireInt(row, 'id', 'habits');
    final title = _requireString(row, 'title', 'habits');
    final targetCount = _requireInt(row, 'target_count', 'habits');
    if (targetCount < 1) {
      throw BackupFormatException('target_count inválido en habits: $targetCount');
    }
    final modeRaw = (row['tracking_mode'] as String?) ?? 'count';
    final mode = HabitTrackingMode.values
        .where((m) => m.name == modeRaw)
        .firstOrNull;
    if (mode == null) {
      throw BackupFormatException('tracking_mode inválido en habits: $modeRaw');
    }
    return HabitsCompanion(
      id: Value(id),
      title: Value(title),
      iconKey: Value((row['icon_key'] as String?) ?? 'check'),
      frequencyMask: Value((row['frequency_mask'] as int?) ?? 127),
      targetCount: Value(targetCount),
      trackingMode: Value(mode),
      active: Value((row['active'] as bool?) ?? true),
      createdAt: Value(
        _optionalDateTime(row, 'created_at', 'habits') ?? DateTime.now(),
      ),
    );
  }

  HabitLogsCompanion _parseHabitLog(Map<String, dynamic> row) {
    final id = _requireInt(row, 'id', 'habit_logs');
    final habitId = _requireInt(row, 'habit_id', 'habit_logs');
    final logDate = _optionalDateOnly(row, 'log_date', 'habit_logs');
    if (logDate == null) {
      throw const BackupFormatException('Falta log_date en habit_logs.');
    }
    final completedCount = (row['completed_count'] as int?) ?? 0;
    final elapsedSeconds = (row['elapsed_seconds'] as int?) ?? 0;
    if (completedCount < 0 || elapsedSeconds < 0) {
      throw const BackupFormatException('Valores negativos en habit_logs.');
    }
    return HabitLogsCompanion(
      id: Value(id),
      habitId: Value(habitId),
      logDate: Value(logDate),
      completedCount: Value(completedCount),
      elapsedSeconds: Value(elapsedSeconds),
    );
  }

  AppSettingsCompanion _parseSettings(Map<String, dynamic> row) {
    final hour = (row['morning_reminder_hour'] as int?) ?? 8;
    final minute = (row['morning_reminder_minute'] as int?) ?? 0;
    final thresholdNum = (row['streak_threshold'] as num?) ?? 0.8;
    final threshold = thresholdNum.toDouble();
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) {
      throw const BackupFormatException('Hora de recordatorio inválida en app_settings.');
    }
    if (threshold < 0.0 || threshold > 1.0) {
      throw const BackupFormatException('streak_threshold fuera de rango en app_settings.');
    }
    return AppSettingsCompanion(
      id: const Value(1),
      morningReminderEnabled: Value(
        (row['morning_reminder_enabled'] as bool?) ?? false,
      ),
      morningReminderHour: Value(hour),
      morningReminderMinute: Value(minute),
      streakThreshold: Value(threshold),
      activeTimerHabitId: Value(row['active_timer_habit_id'] as int?),
      activeTimerStartedAt: Value(
        _optionalDateTime(row, 'active_timer_started_at', 'app_settings'),
      ),
    );
  }
}
