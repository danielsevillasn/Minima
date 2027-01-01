import 'package:material_ui/material_ui.dart';

import 'data/database/app_database.dart';
import 'data/repositories/settings_repository.dart';
import 'theme/app_theme.dart';
import 'widgets/app_icons.dart';
import 'widgets/importance_badge.dart';
import 'widgets/minima_logo.dart';
import 'widgets/streak_indicator.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase();
  runApp(MinimaApp(database: database));
}

class MinimaApp extends StatelessWidget {
  const MinimaApp({super.key, required this.database});

  final AppDatabase database;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mínima',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: _VisualSystemPreviewPage(database: database),
    );
  }
}

/// Pantalla base mínima de verificación para la Fase 2 (tema, badges, racha y 14 SVGs).
class _VisualSystemPreviewPage extends StatefulWidget {
  const _VisualSystemPreviewPage({required this.database});

  final AppDatabase database;

  @override
  State<_VisualSystemPreviewPage> createState() =>
      _VisualSystemPreviewPageState();
}

class _VisualSystemPreviewPageState extends State<_VisualSystemPreviewPage> {
  late final Future<AppSetting> _settingsFuture;
  final Set<String> _completedIcons = {AppIcons.check, AppIcons.streak};

  @override
  void initState() {
    super.initState();
    _settingsFuture = SettingsRepository(widget.database).get();
  }

  void _toggleIcon(String key) {
    setState(() {
      if (!_completedIcons.add(key)) {
        _completedIcons.remove(key);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                MinimaLogo(size: 36, showWordmark: true),
                StreakIndicator(days: 14, disciplinePercent: 93),
              ],
            ),
            const SizedBox(height: 12),
            FutureBuilder<AppSetting>(
              future: _settingsFuture,
              builder: (context, snapshot) {
                final statusText = snapshot.hasData
                    ? 'SQLite v${widget.database.schemaVersion} · umbral ${(snapshot.data!.streakThreshold * 100).round()} %'
                    : 'Inicializando SQLite local…';
                return Text(statusText, style: textTheme.bodySmall);
              },
            ),
            const SizedBox(height: 20),
            Text('ESCALA DE IMPORTANCIA', style: textTheme.labelSmall),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppRadii.mdAll,
                border: Border.all(color: AppColors.borderSubtle),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  ImportanceBadge(importance: 10),
                  ImportanceBadge(importance: 8),
                  ImportanceBadge(importance: 3),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'ICONOS SVG (${AppIcons.allKeys.length})',
              style: textTheme.labelSmall,
            ),
            const SizedBox(height: 10),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: AppIcons.allKeys.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 0.95,
              ),
              itemBuilder: (context, index) {
                final key = AppIcons.allKeys[index];
                final completed = _completedIcons.contains(key);
                return Material(
                  color: AppColors.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: AppRadii.mdAll,
                    side: BorderSide(
                      color: completed
                          ? AppColors.secondary
                          : AppColors.borderSubtle,
                    ),
                  ),
                  child: InkWell(
                    borderRadius: AppRadii.mdAll,
                    onTap: () => _toggleIcon(key),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AppIcon(
                            key,
                            size: 24,
                            color: completed
                                ? AppColors.accent
                                : AppColors.textPrimary,
                            semanticsLabel: key,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            key,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall?.copyWith(
                              fontSize: 11,
                              color: completed
                                  ? AppColors.accent
                                  : AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
