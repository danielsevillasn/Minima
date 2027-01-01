import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../data/database/app_database.dart';
import '../data/database/converters.dart';
import '../data/repositories/settings_repository.dart';
import '../data/repositories/task_repository.dart';

/// Estado actual de permisos de notificaciones y alarmas exactas en Android.
class NotificationPermissionStatus {
  const NotificationPermissionStatus({
    required this.supported,
    required this.notificationsGranted,
    required this.exactAlarmsGranted,
  });

  const NotificationPermissionStatus.unsupported()
    : supported = false,
      notificationsGranted = false,
      exactAlarmsGranted = false;

  final bool supported;
  final bool notificationsGranted;
  final bool exactAlarmsGranted;

  bool get allGranted => notificationsGranted && exactAlarmsGranted;
}

/// Interfaz desacoplada para programar/cancelar notificaciones locales sin acoplar tests al SO.
abstract class NotificationScheduler {
  Future<void> initialize();

  Future<void> scheduleDailyMorning({
    required int id,
    required int hour,
    required int minute,
    required String title,
    required String body,
  });

  Future<void> scheduleExact({
    required int id,
    required DateTime scheduledAt,
    required String title,
    required String body,
  });

  Future<void> cancel(int id);

  Future<void> cancelAll();

  Future<NotificationPermissionStatus> getPermissionStatus();

  Future<NotificationPermissionStatus> requestPermissions();
}

/// Implementación no-op segura para Windows, web y tests.
class NoopNotificationScheduler implements NotificationScheduler {
  const NoopNotificationScheduler();

  @override
  Future<void> initialize() async {}

  @override
  Future<void> scheduleDailyMorning({
    required int id,
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) async {}

  @override
  Future<void> scheduleExact({
    required int id,
    required DateTime scheduledAt,
    required String title,
    required String body,
  }) async {}

  @override
  Future<void> cancel(int id) async {}

  @override
  Future<void> cancelAll() async {}

  @override
  Future<NotificationPermissionStatus> getPermissionStatus() async =>
      const NotificationPermissionStatus.unsupported();

  @override
  Future<NotificationPermissionStatus> requestPermissions() async =>
      const NotificationPermissionStatus.unsupported();
}

/// Implementación nativa Android usando `AlarmManager` vía `flutter_local_notifications` (0 MB en segundo plano).
class LocalNotificationScheduler implements NotificationScheduler {
  LocalNotificationScheduler([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const _morningChannelId = 'minima_morning_reminder';
  static const _keyTaskChannelId = 'minima_key_task_alert';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  bool get _isAndroid => !kIsWeb && Platform.isAndroid;

  @override
  Future<void> initialize() async {
    if (_initialized || !_isAndroid) return;

    tz_data.initializeTimeZones();
    try {
      final tzInfo = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(tzInfo.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await _plugin.initialize(settings: settings);
    _initialized = true;
  }

  AndroidFlutterLocalNotificationsPlugin? get _androidPlugin =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  @override
  Future<void> scheduleDailyMorning({
    required int id,
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) async {
    if (!_isAndroid) return;
    await initialize();

    final now = tz.TZDateTime.now(tz.local);
    var next = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (!next.isAfter(now)) {
      next = next.add(const Duration(days: 1));
    }

    final exactAllowed =
        await _androidPlugin?.canScheduleExactNotifications() ?? false;

    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: next,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _morningChannelId,
          'Recordatorio matutino',
          channelDescription: 'Aviso diario para revisar hábitos y tareas en Mínima.',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
      ),
      androidScheduleMode: exactAllowed
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  @override
  Future<void> scheduleExact({
    required int id,
    required DateTime scheduledAt,
    required String title,
    required String body,
  }) async {
    if (!_isAndroid) return;
    await initialize();

    final zoned = tz.TZDateTime.from(scheduledAt, tz.local);
    final exactAllowed =
        await _androidPlugin?.canScheduleExactNotifications() ?? false;

    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: zoned,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _keyTaskChannelId,
          'Tareas clave (nivel 10)',
          channelDescription: 'Aviso 2 horas antes del límite de una tarea clave.',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: exactAllowed
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  @override
  Future<void> cancel(int id) async {
    if (!_isAndroid) return;
    await initialize();
    await _plugin.cancel(id: id);
  }

  @override
  Future<void> cancelAll() async {
    if (!_isAndroid) return;
    await initialize();
    await _plugin.cancelAll();
  }

  @override
  Future<NotificationPermissionStatus> getPermissionStatus() async {
    if (!_isAndroid) return const NotificationPermissionStatus.unsupported();
    await initialize();
    final notifications =
        await _androidPlugin?.areNotificationsEnabled() ?? false;
    final exact =
        await _androidPlugin?.canScheduleExactNotifications() ?? false;
    return NotificationPermissionStatus(
      supported: true,
      notificationsGranted: notifications,
      exactAlarmsGranted: exact,
    );
  }

  @override
  Future<NotificationPermissionStatus> requestPermissions() async {
    if (!_isAndroid) return const NotificationPermissionStatus.unsupported();
    await initialize();
    await _androidPlugin?.requestNotificationsPermission();
    await _androidPlugin?.requestExactAlarmsPermission();
    return getPermissionStatus();
  }
}

/// Orquesta recordatorio matutino y avisos 2 h antes para tareas Clave (nivel 10).
class NotificationService {
  NotificationService({
    NotificationScheduler? scheduler,
    DateTime Function()? nowProvider,
  }) : _scheduler = scheduler ?? LocalNotificationScheduler(),
       _nowProvider = nowProvider ?? DateTime.now;

  NotificationService.noop({DateTime Function()? nowProvider})
    : _scheduler = const NoopNotificationScheduler(),
      _nowProvider = nowProvider ?? DateTime.now;

  static const int morningReminderId = 1;
  static const int _taskIdOffset = 100000;

  final NotificationScheduler _scheduler;
  final DateTime Function() _nowProvider;

  static int taskNotificationId(int taskId) => _taskIdOffset + taskId;

  Future<void> initialize() => _scheduler.initialize();

  Future<NotificationPermissionStatus> getPermissionStatus() =>
      _scheduler.getPermissionStatus();

  Future<NotificationPermissionStatus> requestPermissions() =>
      _scheduler.requestPermissions();

  Future<void> syncMorningReminder(AppSetting settings) {
    if (!settings.morningReminderEnabled) {
      return _scheduler.cancel(morningReminderId);
    }
    return _scheduler.scheduleDailyMorning(
      id: morningReminderId,
      hour: settings.morningReminderHour,
      minute: settings.morningReminderMinute,
      title: 'Mínima · Tu día',
      body: 'Revisa tus hábitos y tareas clave de hoy.',
    );
  }

  /// Programa aviso exacto 2 h antes si `importance == 10`, pendiente y `dueAt - 2h > ahora`.
  /// En cualquier otro caso cancela el aviso asociado a `task.id`.
  Future<void> syncTaskAlert(Task task, {DateTime? now}) {
    final id = taskNotificationId(task.id);
    final isDone =
        task.kanbanStatus == KanbanStatus.done || task.completedAt != null;
    final dueAt = task.dueAt;

    if (task.importance != 10 || isDone || dueAt == null) {
      return _scheduler.cancel(id);
    }

    final triggerAt = dueAt.subtract(const Duration(hours: 2));
    final referenceNow = now ?? _nowProvider();
    if (!triggerAt.isAfter(referenceNow)) {
      return _scheduler.cancel(id);
    }

    return _scheduler.scheduleExact(
      id: id,
      scheduledAt: triggerAt,
      title: 'Tarea clave en 2 h',
      body: task.title,
    );
  }

  Future<void> cancelTaskAlert(int taskId) =>
      _scheduler.cancel(taskNotificationId(taskId));

  /// Reprograma el recordatorio matutino y todas las tareas nivel 10 pendientes.
  Future<void> resyncAll(AppDatabase db) async {
    await _scheduler.cancelAll();
    final settings = await SettingsRepository(db).get();
    await syncMorningReminder(settings);

    final keyTasks = await TaskRepository(db).getAll(importance: 10);
    final now = _nowProvider();
    for (final task in keyTasks) {
      await syncTaskAlert(task, now: now);
    }
  }
}
