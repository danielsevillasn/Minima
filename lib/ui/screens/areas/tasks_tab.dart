import 'package:material_ui/material_ui.dart';

import '../../../data/database/app_database.dart';
import '../../../data/database/converters.dart';
import '../../../data/repositories/container_repository.dart';
import '../../../data/repositories/task_repository.dart';
import '../../../services/notification_service.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/date_formatters.dart';
import '../../../widgets/app_icons.dart';
import '../../../widgets/importance_badge.dart';
import '../../../widgets/task_form_sheet.dart';

enum _TaskStatusFilter { pending, completed, all }

enum _ImportanceFilter { all, key, important, low }

/// Módulo `Áreas -> Tareas`: vista global filtrable con propiedades y descripción completa.
class TasksTab extends StatefulWidget {
  const TasksTab({
    super.key,
    required this.database,
    required this.notifications,
    required this.nowProvider,
  });

  final AppDatabase database;
  final NotificationService notifications;
  final DateTime Function() nowProvider;

  @override
  State<TasksTab> createState() => _TasksTabState();
}

class _TasksTabState extends State<TasksTab> {
  static const int _unassignedFilter = -1;

  late final TaskRepository _taskRepo;
  late final ContainerRepository _containerRepo;
  late final Stream<List<Task>> _tasksStream;
  late final Stream<List<ContainerItem>> _containersStream;

  _TaskStatusFilter _statusFilter = _TaskStatusFilter.pending;
  _ImportanceFilter _importanceFilter = _ImportanceFilter.all;
  int? _containerFilter; // null = todas, -1 = sin área, >0 = id contenedor

  @override
  void initState() {
    super.initState();
    _taskRepo = TaskRepository(
      widget.database,
      notifications: widget.notifications,
    );
    _containerRepo = ContainerRepository(widget.database);
    _tasksStream = _taskRepo.watchAll();
    _containersStream = _containerRepo.watchAll(includeArchived: true);
  }

  bool _matches(Task task) {
    final done =
        task.kanbanStatus == KanbanStatus.done || task.completedAt != null;
    final statusOk = switch (_statusFilter) {
      _TaskStatusFilter.pending => !done,
      _TaskStatusFilter.completed => done,
      _TaskStatusFilter.all => true,
    };
    if (!statusOk) return false;

    final tier = ImportanceBadge.tierOf(task.importance);
    final importanceOk = switch (_importanceFilter) {
      _ImportanceFilter.all => true,
      _ImportanceFilter.key => tier == ImportanceTier.key,
      _ImportanceFilter.important => tier == ImportanceTier.important,
      _ImportanceFilter.low => tier == ImportanceTier.low,
    };
    if (!importanceOk) return false;

    if (_containerFilter == _unassignedFilter) {
      return task.containerId == null;
    }
    if (_containerFilter != null) {
      return task.containerId == _containerFilter;
    }
    return true;
  }

  Future<void> _toggleCompleted(Task task) {
    final done =
        task.kanbanStatus == KanbanStatus.done || task.completedAt != null;
    return _taskRepo.setCompleted(
      task.id,
      completed: !done,
      now: widget.nowProvider(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return StreamBuilder<List<ContainerItem>>(
      stream: _containersStream,
      builder: (context, containersSnap) {
        final containers = containersSnap.data ?? const <ContainerItem>[];
        final containerById = {for (final c in containers) c.id: c};

        return StreamBuilder<List<Task>>(
          stream: _tasksStream,
          builder: (context, tasksSnap) {
            final filtered = (tasksSnap.data ?? const <Task>[])
                .where(_matches)
                .toList();

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Tareas (${filtered.length})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleLarge,
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      key: const ValueKey('areas_add_task_button'),
                      onPressed: () => showTaskFormSheet(
                        context,
                        database: widget.database,
                        initialDate: normalizeDate(widget.nowProvider()),
                        notifications: widget.notifications,
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: AppColors.background,
                        minimumSize: const Size(48, 40),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppRadii.mdAll,
                        ),
                      ),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text(
                        'Nueva',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterPill(
                        key: const ValueKey('tasks_filter_status_pending'),
                        label: 'Pendientes',
                        selected: _statusFilter == _TaskStatusFilter.pending,
                        onTap: () => setState(
                          () => _statusFilter = _TaskStatusFilter.pending,
                        ),
                      ),
                      const SizedBox(width: 6),
                      _FilterPill(
                        key: const ValueKey('tasks_filter_status_completed'),
                        label: 'Completadas',
                        selected: _statusFilter == _TaskStatusFilter.completed,
                        onTap: () => setState(
                          () => _statusFilter = _TaskStatusFilter.completed,
                        ),
                      ),
                      const SizedBox(width: 6),
                      _FilterPill(
                        key: const ValueKey('tasks_filter_status_all'),
                        label: 'Todas',
                        selected: _statusFilter == _TaskStatusFilter.all,
                        onTap: () => setState(
                          () => _statusFilter = _TaskStatusFilter.all,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterPill(
                        key: const ValueKey('tasks_filter_imp_all'),
                        label: 'Nivel: Todos',
                        selected: _importanceFilter == _ImportanceFilter.all,
                        onTap: () => setState(
                          () => _importanceFilter = _ImportanceFilter.all,
                        ),
                      ),
                      const SizedBox(width: 6),
                      _FilterPill(
                        key: const ValueKey('tasks_filter_imp_key'),
                        label: 'Clave 10',
                        selected: _importanceFilter == _ImportanceFilter.key,
                        onTap: () => setState(
                          () => _importanceFilter = _ImportanceFilter.key,
                        ),
                      ),
                      const SizedBox(width: 6),
                      _FilterPill(
                        key: const ValueKey('tasks_filter_imp_important'),
                        label: 'Importante 6–9',
                        selected:
                            _importanceFilter == _ImportanceFilter.important,
                        onTap: () => setState(
                          () => _importanceFilter = _ImportanceFilter.important,
                        ),
                      ),
                      const SizedBox(width: 6),
                      _FilterPill(
                        key: const ValueKey('tasks_filter_imp_low'),
                        label: 'Leve 1–5',
                        selected: _importanceFilter == _ImportanceFilter.low,
                        onTap: () => setState(
                          () => _importanceFilter = _ImportanceFilter.low,
                        ),
                      ),
                    ],
                  ),
                ),
                if (containers.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _FilterPill(
                          key: const ValueKey('tasks_filter_area_all'),
                          label: 'Todas las áreas',
                          selected: _containerFilter == null,
                          onTap: () => setState(() => _containerFilter = null),
                        ),
                        const SizedBox(width: 6),
                        _FilterPill(
                          key: const ValueKey('tasks_filter_area_none'),
                          label: 'Sin área',
                          selected: _containerFilter == _unassignedFilter,
                          onTap: () => setState(
                            () => _containerFilter = _unassignedFilter,
                          ),
                        ),
                        for (final c in containers) ...[
                          const SizedBox(width: 6),
                          _FilterPill(
                            key: ValueKey('tasks_filter_area_${c.id}'),
                            label: c.name,
                            selected: _containerFilter == c.id,
                            onTap: () =>
                                setState(() => _containerFilter = c.id),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                if (filtered.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: AppRadii.mdAll,
                      border: Border.all(color: AppColors.borderSubtle),
                    ),
                    child: Row(
                      children: [
                        const AppIcon(
                          AppIcons.task,
                          size: 20,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Ninguna tarea coincide con los filtros actuales.',
                            style: textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  for (var i = 0; i < filtered.length; i++) ...[
                    if (i > 0) const SizedBox(height: 10),
                    _GlobalTaskCard(
                      task: filtered[i],
                      container: containerById[filtered[i].containerId],
                      onToggleCompleted: () => _toggleCompleted(filtered[i]),
                      onTap: () => showTaskFormSheet(
                        context,
                        database: widget.database,
                        initialTask: filtered[i],
                        notifications: widget.notifications,
                      ),
                    ),
                  ],
              ],
            );
          },
        );
      },
    );
  }
}

class _GlobalTaskCard extends StatelessWidget {
  const _GlobalTaskCard({
    required this.task,
    required this.container,
    required this.onToggleCompleted,
    required this.onTap,
  });

  final Task task;
  final ContainerItem? container;
  final VoidCallback onToggleCompleted;
  final VoidCallback onTap;

  String _kanbanLabel(KanbanStatus status) => switch (status) {
    KanbanStatus.todo => 'Por hacer',
    KanbanStatus.inProgress => 'En proceso',
    KanbanStatus.done => 'Finalizado',
  };

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final done =
        task.kanbanStatus == KanbanStatus.done || task.completedAt != null;
    final keyAccent = ImportanceBadge.cardLeftAccent(task.importance);
    final hasDescription =
        task.description != null && task.description!.trim().isNotEmpty;

    return ClipRRect(
      borderRadius: AppRadii.mdAll,
      child: Stack(
        children: [
          Material(
            color: AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: AppRadii.mdAll,
              side: BorderSide(
                color: done ? AppColors.secondary : AppColors.borderSubtle,
              ),
            ),
            child: InkWell(
              borderRadius: AppRadii.mdAll,
              onTap: onTap,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  keyAccent != null ? 10 : 6,
                  10,
                  12,
                  12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        InkResponse(
                          onTap: onToggleCompleted,
                          radius: 22,
                          child: SizedBox(
                            width: 44,
                            height: 44,
                            child: Center(
                              child: Container(
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: done
                                      ? AppColors.accent
                                      : AppColors.background,
                                  border: Border.all(
                                    color: done
                                        ? AppColors.accent
                                        : AppColors.borderStrong,
                                    width: 1.6,
                                  ),
                                ),
                                child: done
                                    ? const Icon(
                                        Icons.check,
                                        size: 14,
                                        color: AppColors.background,
                                      )
                                    : null,
                              ),
                            ),
                          ),
                        ),
                        AppIcon(
                          task.iconKey,
                          size: 18,
                          color: done ? AppColors.accent : AppColors.textPrimary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            task.title,
                            style: textTheme.titleMedium?.copyWith(
                              color: done
                                  ? AppColors.textMuted
                                  : AppColors.textPrimary,
                              decoration: done
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ImportanceBadge(importance: task.importance),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 10, top: 6),
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          if (container != null)
                            _MetaTag(
                              iconKey: container!.iconKey,
                              label: container!.name,
                              accent: true,
                            ),
                          if (container != null)
                            _MetaTag(
                              label: _kanbanLabel(task.kanbanStatus),
                              accent: task.kanbanStatus == KanbanStatus.done,
                            ),
                          if (task.scheduledDate != null)
                            _MetaTag(
                              iconKey: AppIcons.calendar,
                              label:
                                  'Plan: ${formatShortDateEs(task.scheduledDate!)}',
                            ),
                          if (task.dueAt != null)
                            _MetaTag(
                              iconKey: AppIcons.clock,
                              label:
                                  'Lím: ${formatShortDateEs(task.dueAt!)} · ${formatTime24(task.dueAt!)}',
                            ),
                        ],
                      ),
                    ),
                    if (hasDescription)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(left: 10, top: 10),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: AppRadii.smAll,
                          border: Border.all(color: AppColors.borderSubtle),
                        ),
                        child: Text(
                          task.description!.trim(),
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.textPrimary,
                            height: 1.4,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (keyAccent != null)
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: 3.5,
              child: ColoredBox(color: keyAccent),
            ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.secondary : AppColors.surface,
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
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? AppColors.textPrimary : AppColors.textMuted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _MetaTag extends StatelessWidget {
  const _MetaTag({
    required this.label,
    this.iconKey,
    this.accent = false,
  });

  final String label;
  final String? iconKey;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: accent ? AppColors.secondary : AppColors.background,
        borderRadius: AppRadii.smAll,
        border: Border.all(
          color: accent ? AppColors.accent : AppColors.borderSubtle,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (iconKey != null) ...[
            AppIcon(
              iconKey!,
              size: 13,
              color: accent ? AppColors.accent : AppColors.textMuted,
            ),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              color: accent ? AppColors.textPrimary : AppColors.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
