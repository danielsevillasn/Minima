import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'data/database/app_database.dart';
import 'services/notification_service.dart';
import 'theme/app_theme.dart';
import 'ui/app_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase();
  final notifications = NotificationService();
  unawaited(_bootstrapNotifications(database, notifications));
  runApp(MinimaApp(database: database, notifications: notifications));
}

Future<void> _bootstrapNotifications(
  AppDatabase database,
  NotificationService notifications,
) async {
  try {
    await notifications.initialize();
    await notifications.resyncAll(database);
  } catch (_) {
    // Evita bloquear el arranque si la plataforma no soporta notificaciones nativas.
  }
}

class MinimaApp extends StatelessWidget {
  const MinimaApp({
    super.key,
    required this.database,
    this.notifications,
    this.nowProvider = DateTime.now,
  });

  final AppDatabase database;
  final NotificationService? notifications;
  final DateTime Function() nowProvider;

  @override
  Widget build(BuildContext context) {
    final effectiveNotifications =
        notifications ?? NotificationService.noop(nowProvider: nowProvider);
    return MaterialApp(
      title: 'Mínima',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: AppShell(
        database: database,
        notifications: effectiveNotifications,
        nowProvider: nowProvider,
      ),
    );
  }
}
