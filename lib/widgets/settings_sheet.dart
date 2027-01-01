import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';

import '../data/database/app_database.dart';
import '../data/repositories/settings_repository.dart';
import '../services/backup_service.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';
import 'app_icons.dart';

/// Hoja modal de Ajustes: recordatorio matutino, permisos Android y backup JSON.
Future<void> showSettingsSheet(
  BuildContext context, {
  required AppDatabase database,
  required NotificationService notifications,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.lg)),
    ),
    builder: (context) => SettingsSheet(
      database: database,
      notifications: notifications,
    ),
  );
}

class SettingsSheet extends StatefulWidget {
  const SettingsSheet({
    super.key,
    required this.database,
    required this.notifications,
  });

  final AppDatabase database;
  final NotificationService notifications;

  @override
  State<SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<SettingsSheet> {
  late final SettingsRepository _settingsRepo;
  late final BackupService _backupService;

  AppSetting? _settings;
  NotificationPermissionStatus _permissionStatus =
      const NotificationPermissionStatus.unsupported();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _settingsRepo = SettingsRepository(widget.database);
    _backupService = BackupService(
      widget.database,
      notifications: widget.notifications,
    );
    _load();
  }

  Future<void> _load() async {
    final settings = await _settingsRepo.get();
    final perms = await widget.notifications.getPermissionStatus();
    if (!mounted) return;
    setState(() {
      _settings = settings;
      _permissionStatus = perms;
    });
  }

  Future<void> _toggleMorningReminder(bool enabled) async {
    await _settingsRepo.update(
      AppSettingsCompanion(morningReminderEnabled: Value(enabled)),
    );
    final updated = await _settingsRepo.get();
    await widget.notifications.syncMorningReminder(updated);
    if (!mounted) return;
    setState(() => _settings = updated);
  }

  Future<void> _pickMorningTime() async {
    final current = _settings;
    if (current == null) return;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: current.morningReminderHour,
        minute: current.morningReminderMinute,
      ),
    );
    if (picked == null || !mounted) return;

    await _settingsRepo.update(
      AppSettingsCompanion(
        morningReminderHour: Value(picked.hour),
        morningReminderMinute: Value(picked.minute),
      ),
    );
    final updated = await _settingsRepo.get();
    await widget.notifications.syncMorningReminder(updated);
    if (!mounted) return;
    setState(() => _settings = updated);
  }

  Future<void> _requestPermissions() async {
    final updated = await widget.notifications.requestPermissions();
    if (!mounted) return;
    setState(() => _permissionStatus = updated);
  }

  Future<void> _exportBackup() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await _backupService.exportAndShare();
    } catch (e) {
      if (mounted) _showMessage('Error al exportar: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _importBackup() async {
    if (_busy) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Importar copia de seguridad'),
        content: const Text(
          'Esto reemplazará todas las tareas, hábitos, estudios y proyectos actuales por los del archivo seleccionado.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: AppColors.background,
            ),
            child: const Text('Continuar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    try {
      final imported = await _backupService.pickAndImport();
      if (!mounted) return;
      if (imported) {
        await _load();
        _showMessage('Copia de seguridad restaurada');
      }
    } on BackupFormatException catch (e) {
      if (mounted) _showMessage(e.message);
    } catch (e) {
      if (mounted) _showMessage('Error al importar: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 3)),
    );
  }

  String _formatHm(int hour, int minute) =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final settings = _settings;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const AppIcon(
                    AppIcons.settings,
                    size: 20,
                    color: AppColors.accent,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Ajustes',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: 'Cerrar',
                    icon: const Icon(Icons.close, color: AppColors.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text('RECORDATORIO MATUTINO', style: textTheme.labelSmall),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: AppRadii.mdAll,
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Aviso diario al despertar',
                                style: textTheme.bodyMedium,
                              ),
                              Text(
                                '0 MB en segundo plano (AlarmManager)',
                                style: textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          key: const ValueKey('settings_morning_switch'),
                          value: settings?.morningReminderEnabled ?? false,
                          activeThumbColor: AppColors.accent,
                          activeTrackColor: AppColors.secondary,
                          onChanged: settings == null
                              ? null
                              : _toggleMorningReminder,
                        ),
                      ],
                    ),
                    const Divider(height: 16),
                    InkWell(
                      key: const ValueKey('settings_morning_time'),
                      borderRadius: AppRadii.smAll,
                      onTap: settings == null ? null : _pickMorningTime,
                      child: SizedBox(
                        height: 44,
                        child: Row(
                          children: [
                            const AppIcon(
                              AppIcons.clock,
                              size: 16,
                              color: AppColors.accent,
                            ),
                            const SizedBox(width: 8),
                            Text('Hora del aviso', style: textTheme.bodyMedium),
                            const Spacer(),
                            Text(
                              settings != null
                                  ? _formatHm(
                                      settings.morningReminderHour,
                                      settings.morningReminderMinute,
                                    )
                                  : '--:--',
                              style: textTheme.titleMedium?.copyWith(
                                color: AppColors.accent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (_permissionStatus.supported) ...[
                const SizedBox(height: 14),
                Text('PERMISOS ANDROID', style: textTheme.labelSmall),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: AppRadii.mdAll,
                    border: Border.all(
                      color: _permissionStatus.allGranted
                          ? AppColors.secondary
                          : AppColors.borderSubtle,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _permissionStatus.allGranted
                              ? 'Notificaciones y alarmas exactas activas'
                              : 'Faltan permisos para avisos exactos en tareas clave',
                          style: textTheme.bodySmall?.copyWith(
                            color: _permissionStatus.allGranted
                                ? AppColors.accent
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
                      if (!_permissionStatus.allGranted) ...[
                        const SizedBox(width: 8),
                        OutlinedButton(
                          key: const ValueKey('settings_request_permissions'),
                          onPressed: _requestPermissions,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.accent,
                            side: const BorderSide(color: AppColors.secondary),
                            minimumSize: const Size(48, 40),
                          ),
                          child: const Text('Permitir'),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Text('COPIA DE SEGURIDAD (.JSON)', style: textTheme.labelSmall),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      key: const ValueKey('settings_export_backup'),
                      onPressed: _busy ? null : _exportBackup,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: AppColors.background,
                        minimumSize: const Size.fromHeight(48),
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppRadii.mdAll,
                        ),
                      ),
                      child: const Text(
                        'Exportar .json',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      key: const ValueKey('settings_import_backup'),
                      onPressed: _busy ? null : _importBackup,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        side: const BorderSide(color: AppColors.borderStrong),
                        minimumSize: const Size.fromHeight(48),
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppRadii.mdAll,
                        ),
                      ),
                      child: const Text(
                        'Importar .json',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
