import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';

import '../data/database/app_database.dart';
import '../data/database/converters.dart';
import '../data/repositories/container_repository.dart';
import '../data/repositories/task_repository.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatters.dart';
import 'app_icons.dart';
import 'importance_badge.dart';

/// Abre la hoja modal para crear o editar una tarea.
Future<bool?> showTaskFormSheet(
  BuildContext context, {
  required AppDatabase database,
  Task? initialTask,
  DateTime? initialDate,
  int? initialContainerId,
  NotificationService? notifications,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.lg)),
    ),
    builder: (context) => TaskFormSheet(
      database: database,
      initialTask: initialTask,
      initialDate: initialDate,
      initialContainerId: initialContainerId,
      notifications: notifications,
    ),
  );
}

class TaskFormSheet extends StatefulWidget {
  const TaskFormSheet({
    super.key,
    required this.database,
    this.initialTask,
    this.initialDate,
    this.initialContainerId,
    this.notifications,
  });

  final AppDatabase database;
  final Task? initialTask;
  final DateTime? initialDate;
  final int? initialContainerId;
  final NotificationService? notifications;

  @override
  State<TaskFormSheet> createState() => _TaskFormSheetState();
}

class _TaskFormSheetState extends State<TaskFormSheet> {
  late final TaskRepository _taskRepo;
  late final ContainerRepository _containerRepo;
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  late int _importance;
  DateTime? _scheduledDate;
  DateTime? _dueAt;
  late String _iconKey;
  int? _containerId;
  List<ContainerItem> _containers = const [];
  String? _titleError;
  bool _saving = false;

  bool get _isEditing => widget.initialTask != null;

  @override
  void initState() {
    super.initState();
    _taskRepo = TaskRepository(
      widget.database,
      notifications: widget.notifications,
    );
    _containerRepo = ContainerRepository(widget.database);

    final task = widget.initialTask;
    _titleController = TextEditingController(text: task?.title ?? '');
    _descriptionController = TextEditingController(text: task?.description ?? '');
    _importance = task?.importance ?? 5;
    _scheduledDate = task != null
        ? task.scheduledDate
        : (widget.initialDate != null ? normalizeDate(widget.initialDate!) : null);
    _dueAt = task?.dueAt;
    _iconKey = task?.iconKey ?? AppIcons.task;
    _containerId = task != null ? task.containerId : widget.initialContainerId;

    _loadContainers();
  }

  Future<void> _loadContainers() async {
    final items = await _containerRepo.getAll();
    if (!mounted) return;
    setState(() => _containers = items);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  String _tierCaption(int importance) => switch (ImportanceBadge.tierOf(importance)) {
    ImportanceTier.key => 'Clave · Aviso prioritario',
    ImportanceTier.important => 'Importante',
    ImportanceTier.low => 'Leve',
  };

  Future<void> _pickScheduledDate() async {
    final base = _scheduledDate ?? normalizeDate(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: base,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() => _scheduledDate = normalizeDate(picked));
    }
  }

  Future<void> _pickDueDate() async {
    final base = _dueAt ?? _scheduledDate ?? DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: base,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (pickedDate == null || !mounted) return;

    final existing = _dueAt;
    // Al elegir día por primera vez, ofrece enseguida el selector de hora (23:59 por defecto si se cancela).
    final defaultTime = existing != null
        ? TimeOfDay.fromDateTime(existing)
        : const TimeOfDay(hour: 23, minute: 59);

    setState(() {
      _dueAt = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        defaultTime.hour,
        defaultTime.minute,
      );
    });

    if (existing == null) {
      await _pickDueTime();
    }
  }

  Future<void> _pickDueTime() async {
    final base = _dueAt ?? _scheduledDate ?? DateTime.now();
    final initialTime = _dueAt != null
        ? TimeOfDay.fromDateTime(_dueAt!)
        : const TimeOfDay(hour: 23, minute: 59);
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );
    if (pickedTime == null || !mounted) return;
    setState(() {
      _dueAt = DateTime(
        base.year,
        base.month,
        base.day,
        pickedTime.hour,
        pickedTime.minute,
      );
    });
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _titleError = 'Escribe un título');
      return;
    }
    if (_saving) return;
    setState(() => _saving = true);

    final descriptionText = _descriptionController.text.trim();
    final descriptionValue = descriptionText.isEmpty ? null : descriptionText;

    if (_isEditing) {
      await _taskRepo.update(
        TasksCompanion(
          id: Value(widget.initialTask!.id),
          title: Value(title),
          description: Value(descriptionValue),
          importance: Value(_importance),
          scheduledDate: Value(_scheduledDate),
          dueAt: Value(_dueAt),
          containerId: Value(_containerId),
          iconKey: Value(_iconKey),
        ),
      );
    } else {
      await _taskRepo.create(
        TasksCompanion.insert(
          title: title,
          description: Value(descriptionValue),
          importance: Value(_importance),
          scheduledDate: Value(_scheduledDate),
          dueAt: Value(_dueAt),
          containerId: Value(_containerId),
          iconKey: Value(_iconKey),
        ),
      );
    }

    if (mounted) Navigator.of(context).pop(true);
  }

  Future<void> _delete() async {
    final task = widget.initialTask;
    if (task == null) return;
    await _taskRepo.delete(task.id);
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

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
                Text(
                  _isEditing ? 'Editar tarea' : 'Nueva tarea',
                  style: textTheme.titleLarge,
                ),
                const Spacer(),
                if (_isEditing)
                  IconButton(
                    onPressed: _delete,
                    tooltip: 'Eliminar tarea',
                    icon: const Icon(
                      Icons.delete_outline,
                      color: AppColors.textMuted,
                    ),
                  ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  tooltip: 'Cerrar',
                  icon: const Icon(Icons.close, color: AppColors.textMuted),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              key: const ValueKey('task_title_field'),
              controller: _titleController,
              autofocus: !_isEditing,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: 'Título',
                hintText: 'Ej. Entregar práctica 3',
                errorText: _titleError,
                fillColor: AppColors.background,
              ),
              onChanged: (_) {
                if (_titleError != null) setState(() => _titleError = null);
              },
            ),
            const SizedBox(height: 10),
            TextField(
              key: const ValueKey('task_description_field'),
              controller: _descriptionController,
              minLines: 2,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Descripción (opcional)',
                hintText: 'Notas o detalles adicionales…',
                fillColor: AppColors.background,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Text('IMPORTANCIA', style: textTheme.labelSmall),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _tierCaption(_importance),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: _importance == 10
                          ? AppColors.accent
                          : AppColors.textMuted,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ImportanceBadge(importance: _importance),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (var level = 1; level <= 10; level++)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: level < 10 ? 4 : 0),
                      child: _ImportanceStepButton(
                        level: level,
                        selected: _importance == level,
                        onTap: () => setState(() => _importance = level),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Text('FECHA PLANIFICADA', style: textTheme.labelSmall),
            const SizedBox(height: 8),
            _DateOptionChip(
              key: const ValueKey('scheduled_date_chip'),
              iconKey: AppIcons.calendar,
              label: _scheduledDate != null
                  ? formatShortDateEs(_scheduledDate!)
                  : 'Sin fecha planificada',
              active: _scheduledDate != null,
              onTap: _pickScheduledDate,
              onClear: _scheduledDate != null
                  ? () => setState(() => _scheduledDate = null)
                  : null,
            ),
            const SizedBox(height: 12),
            Text('FECHA Y HORA LÍMITE (OPCIONAL)', style: textTheme.labelSmall),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _DateOptionChip(
                    key: const ValueKey('due_date_chip'),
                    iconKey: AppIcons.calendar,
                    label: _dueAt != null
                        ? formatShortDateEs(_dueAt!)
                        : 'Fecha límite',
                    active: _dueAt != null,
                    onTap: _pickDueDate,
                    onClear: _dueAt != null
                        ? () => setState(() => _dueAt = null)
                        : null,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _DateOptionChip(
                    key: const ValueKey('due_time_chip'),
                    iconKey: AppIcons.clock,
                    label: _dueAt != null ? formatTime24(_dueAt!) : 'Hora (23:59)',
                    active: _dueAt != null,
                    onTap: _pickDueTime,
                  ),
                ),
              ],
            ),
            if (_containers.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text('ÁREA (OPCIONAL)', style: textTheme.labelSmall),
              const SizedBox(height: 8),
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _AreaPill(
                      label: 'Sin área',
                      selected: _containerId == null,
                      onTap: () => setState(() => _containerId = null),
                    ),
                    for (final item in _containers) ...[
                      const SizedBox(width: 8),
                      _AreaPill(
                        label: item.name,
                        iconKey: item.iconKey,
                        selected: _containerId == item.id,
                        onTap: () => setState(() => _containerId = item.id),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            Text('ICONO', style: textTheme.labelSmall),
            const SizedBox(height: 8),
            SizedBox(
              height: 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: AppIcons.allKeys.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final key = AppIcons.allKeys[index];
                  final selected = key == _iconKey;
                  return InkWell(
                    borderRadius: AppRadii.smAll,
                    onTap: () => setState(() => _iconKey = key),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.secondary
                            : AppColors.background,
                        borderRadius: AppRadii.smAll,
                        border: Border.all(
                          color: selected
                              ? AppColors.accent
                              : AppColors.borderSubtle,
                        ),
                      ),
                      child: Center(
                        child: AppIcon(
                          key,
                          size: 20,
                          color: selected
                              ? AppColors.accent
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 18),
            FilledButton(
              key: const ValueKey('save_task_button'),
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: AppColors.background,
                minimumSize: const Size.fromHeight(48),
                shape: const RoundedRectangleBorder(
                  borderRadius: AppRadii.mdAll,
                ),
              ),
              child: Text(
                _isEditing ? 'Guardar cambios' : 'Crear tarea',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}

class _ImportanceStepButton extends StatelessWidget {
  const _ImportanceStepButton({
    required this.level,
    required this.selected,
    required this.onTap,
  });

  final int level;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tier = ImportanceBadge.tierOf(level);
    final bg = switch ((selected, tier)) {
      (true, ImportanceTier.key) => AppColors.accent,
      (true, ImportanceTier.important) => AppColors.secondary,
      (true, ImportanceTier.low) => AppColors.surface,
      _ => AppColors.background,
    };
    final fg = switch ((selected, tier)) {
      (true, ImportanceTier.key) => AppColors.background,
      (true, _) => AppColors.textPrimary,
      _ => AppColors.textMuted,
    };
    final border = selected
        ? (tier == ImportanceTier.key ? AppColors.accent : AppColors.textPrimary)
        : AppColors.borderSubtle;

    return Semantics(
      button: true,
      selected: selected,
      label: 'Importancia $level',
      child: InkWell(
        key: ValueKey('importance_option_$level'),
        borderRadius: AppRadii.smAll,
        onTap: onTap,
        child: Container(
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: AppRadii.smAll,
            border: Border.all(color: border),
          ),
          child: Text(
            '$level',
            style: TextStyle(
              color: fg,
              fontSize: 12,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _DateOptionChip extends StatelessWidget {
  const _DateOptionChip({
    super.key,
    required this.iconKey,
    required this.label,
    required this.active,
    required this.onTap,
    this.onClear,
  });

  final String iconKey;
  final String label;
  final bool active;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.mdAll,
        side: BorderSide(
          color: active ? AppColors.secondary : AppColors.borderSubtle,
        ),
      ),
      child: InkWell(
        borderRadius: AppRadii.mdAll,
        onTap: onTap,
        child: SizedBox(
          height: 48,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: [
                AppIcon(
                  iconKey,
                  size: 16,
                  color: active ? AppColors.accent : AppColors.textMuted,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: active ? AppColors.textPrimary : AppColors.textMuted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (onClear != null)
                  GestureDetector(
                    onTap: onClear,
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(
                        Icons.close,
                        size: 15,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AreaPill extends StatelessWidget {
  const _AreaPill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.iconKey,
  });

  final String label;
  final String? iconKey;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.secondary : AppColors.background,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.pillAll,
        side: BorderSide(
          color: selected ? AppColors.accent : AppColors.borderSubtle,
        ),
      ),
      child: InkWell(
        borderRadius: AppRadii.pillAll,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (iconKey != null) ...[
                AppIcon(
                  iconKey!,
                  size: 15,
                  color: selected ? AppColors.accent : AppColors.textPrimary,
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
