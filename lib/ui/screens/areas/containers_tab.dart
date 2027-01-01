import 'package:material_ui/material_ui.dart';

import '../../../data/database/app_database.dart';
import '../../../data/database/converters.dart';
import '../../../data/repositories/container_repository.dart';
import '../../../data/repositories/task_repository.dart';
import '../../../domain/services/progress_service.dart';
import '../../../services/notification_service.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/date_formatters.dart';
import '../../../widgets/app_icons.dart';
import '../../../widgets/container_form_sheet.dart';
import 'container_detail_screen.dart';

/// Listado de contenedores (`Estudios` o `Proyectos`) con progreso Kanban en vivo y gestión de archivados.
class ContainersTab extends StatefulWidget {
  const ContainersTab({
    super.key,
    required this.database,
    required this.notifications,
    required this.type,
    required this.nowProvider,
  });

  final AppDatabase database;
  final NotificationService notifications;
  final ContainerType type;
  final DateTime Function() nowProvider;

  @override
  State<ContainersTab> createState() => _ContainersTabState();
}

class _ContainersTabState extends State<ContainersTab> {
  static const _progressService = ProgressService();

  late final ContainerRepository _containerRepo;
  late final TaskRepository _taskRepo;
  late Stream<List<ContainerItem>> _containersStream;
  late Stream<List<Task>> _tasksStream;

  bool _showArchived = false;

  bool get _isStudy => widget.type == ContainerType.study;

  @override
  void initState() {
    super.initState();
    _containerRepo = ContainerRepository(widget.database);
    _taskRepo = TaskRepository(widget.database);
    _containersStream = _containerRepo.watchAll(
      type: widget.type,
      includeArchived: true,
    );
    _tasksStream = _taskRepo.watchAll();
  }

  @override
  void didUpdateWidget(covariant ContainersTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.type != widget.type) {
      _showArchived = false;
      _containersStream = _containerRepo.watchAll(
        type: widget.type,
        includeArchived: true,
      );
    }
  }

  Future<void> _openCreate() => showContainerFormSheet(
    context,
    database: widget.database,
    initialType: widget.type,
  );

  void _openDetail(ContainerItem item) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ContainerDetailScreen(
          database: widget.database,
          notifications: widget.notifications,
          containerId: item.id,
          nowProvider: widget.nowProvider,
        ),
      ),
    );
  }

  Future<void> _unarchive(ContainerItem item) =>
      _containerRepo.setArchived(item.id, archived: false);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final title = _isStudy ? 'Estudios' : 'Proyectos';

    return StreamBuilder<List<ContainerItem>>(
      stream: _containersStream,
      builder: (context, containersSnap) {
        final allItems = containersSnap.data ?? const <ContainerItem>[];
        final activeItems = allItems.where((c) => !c.archived).toList();
        final archivedItems = allItems.where((c) => c.archived).toList();
        final showingArchived = _showArchived && archivedItems.isNotEmpty;
        final visibleItems = showingArchived ? archivedItems : activeItems;

        return StreamBuilder<List<Task>>(
          stream: _tasksStream,
          builder: (context, tasksSnap) {
            final allTasks = tasksSnap.data ?? const <Task>[];

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '$title (${activeItems.length})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleLarge,
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      key: ValueKey('add_container_${widget.type.name}'),
                      onPressed: _openCreate,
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
                        'Nuevo',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                if (archivedItems.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _ArchiveFilterPill(
                        key: const ValueKey('containers_filter_active'),
                        label: 'Activos (${activeItems.length})',
                        selected: !showingArchived,
                        onTap: () => setState(() => _showArchived = false),
                      ),
                      const SizedBox(width: 8),
                      _ArchiveFilterPill(
                        key: const ValueKey('containers_filter_archived'),
                        label: 'Archivados (${archivedItems.length})',
                        selected: showingArchived,
                        onTap: () => setState(() => _showArchived = true),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                if (visibleItems.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: AppRadii.mdAll,
                      border: Border.all(color: AppColors.borderSubtle),
                    ),
                    child: Row(
                      children: [
                        AppIcon(
                          _isStudy ? AppIcons.graduation : AppIcons.rocket,
                          size: 20,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _isStudy
                                ? 'Sin asignaturas aún. Crea un estudio para gestionar su Kanban y apuntes.'
                                : 'Sin proyectos aún. Crea uno para seguir fases, notas y avance.',
                            style: textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  for (var i = 0; i < visibleItems.length; i++) ...[
                    if (i > 0) const SizedBox(height: 10),
                    _ContainerCard(
                      item: visibleItems[i],
                      progress: _progressService.calculateForContainer(
                        visibleItems[i].id,
                        allTasks,
                      ),
                      onTap: () => _openDetail(visibleItems[i]),
                      onUnarchive: visibleItems[i].archived
                          ? () => _unarchive(visibleItems[i])
                          : null,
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

class _ArchiveFilterPill extends StatelessWidget {
  const _ArchiveFilterPill({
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
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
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

class _ContainerCard extends StatelessWidget {
  const _ContainerCard({
    required this.item,
    required this.progress,
    required this.onTap,
    this.onUnarchive,
  });

  final ContainerItem item;
  final KanbanProgress progress;
  final VoidCallback onTap;
  final VoidCallback? onUnarchive;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isStudy = item.type == ContainerType.study;
    final metaParts = <String>[
      if (item.phaseOrTerm != null && item.phaseOrTerm!.isNotEmpty)
        item.phaseOrTerm!,
      if (item.targetDate != null)
        '${isStudy ? 'Examen' : 'Objetivo'}: ${formatShortDateEs(item.targetDate!)}',
    ];

    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.mdAll,
        side: const BorderSide(color: AppColors.borderSubtle),
      ),
      child: InkWell(
        key: ValueKey('container_card_${item.id}'),
        borderRadius: AppRadii.mdAll,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: AppRadii.smAll,
                      border: Border.all(color: AppColors.borderSubtle),
                    ),
                    child: Center(
                      child: AppIcon(
                        item.iconKey,
                        size: 20,
                        color: progress.percentage == 100 &&
                                progress.totalCount > 0
                            ? AppColors.accent
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium,
                        ),
                        if (metaParts.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            metaParts.join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${progress.percentage} %',
                    style: textTheme.titleMedium?.copyWith(
                      color: progress.doneCount > 0
                          ? AppColors.accent
                          : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: AppRadii.pillAll,
                child: LinearProgressIndicator(
                  value: progress.ratio,
                  minHeight: 6,
                  backgroundColor: AppColors.background,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.accent,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      progress.totalCount == 0
                          ? 'Sin tareas vinculadas'
                          : '${progress.doneCount} de ${progress.totalCount} finalizadas · ${progress.inProgressCount} en proceso',
                      style: textTheme.bodySmall,
                    ),
                  ),
                  if (onUnarchive != null) ...[
                    const SizedBox(width: 8),
                    OutlinedButton(
                      key: ValueKey('unarchive_container_${item.id}'),
                      onPressed: onUnarchive,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.accent,
                        side: const BorderSide(color: AppColors.secondary),
                        minimumSize: const Size(48, 34),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppRadii.smAll,
                        ),
                      ),
                      child: const Text(
                        'Desarchivar',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
