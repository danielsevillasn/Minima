import 'package:material_ui/material_ui.dart';

import 'data/database/app_database.dart';
import 'theme/app_theme.dart';
import 'ui/app_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase();
  runApp(MinimaApp(database: database));
}

class MinimaApp extends StatelessWidget {
  const MinimaApp({
    super.key,
    required this.database,
    this.nowProvider = DateTime.now,
  });

  final AppDatabase database;
  final DateTime Function() nowProvider;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mínima',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: AppShell(database: database, nowProvider: nowProvider),
    );
  }
}
