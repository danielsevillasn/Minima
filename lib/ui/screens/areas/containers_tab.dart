import 'package:material_ui/material_ui.dart';

import '../../../data/database/app_database.dart';
import '../../../data/database/converters.dart';
import '../../../data/repositories/container_repository.dart';
import '../../../data/repositories/task_repository.dart';
import '../../../domain/services/progress_service.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/date_formatters.dart';
import '../../../widgets/app_icons.dart';
import '../../../widgets/container_form_sheet.dart';
import 'container_detail_screen.dart';

/// Listado de contenedores (`Estudios` o `Proyectos`) con progreso Kanban en vivo.
class ContainersTab extends StatefulWidget {
  const ContainersTab({
    super.key,
    required this.database,
    required this.type,
    required this.nowProvider,
  });

  final AppDatabase database;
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

  bool get _isStudy => widget.type == ContainerType.study;

  @override
  void initState() {
    super.initState();
    _containerRepo = ContainerRepository(widget.database);
    _taskRepo = TaskRepository(widget.database);
    _containersStream = _containerRepo.watchAll(type: widget.type);
    _tasksStream = _taskRepo.watchAll();
  }

  @override
  void didUpdateWidget(covariant ContainersTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.type != widget.type) {
      _containersStream = _containerRepo.watchAll(type: widget.type);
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
          containerId: item.id,
          nowProvider: widget.nowProvider,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final title = _isStudy ? 'Estudios' : 'Proyectos';

    return StreamBuilder<List<ContainerItem>>(
      stream: _containersStream,
      builder: (context, containersSnap) {
        final items = containersSnap.data ?? const <ContainerItem>[];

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
                        '$title (${items.length})',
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
                const SizedBox(height: 12),
                if (items.isEmpty)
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
                  for (var i = 0; i < items.length; i++) ...[
                    if (i > 0) const SizedBox(height: 10),
                    _ContainerCard(
                      item: items[i],
                      progress: _progressService.calculateForContainer(
                        items[i].id,
                        allTasks,
                      ),
                      onTap: () => _openDetail(items[i]),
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

class _ContainerCard extends StatelessWidget {
  const _ContainerCard({
    required this.item,
    required this.progress,
    required this.onTap,
  });

  final ContainerItem item;
  final KanbanProgress progress;
  final VoidCallback onTap;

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
              Text(
                progress.totalCount == 0
                    ? 'Sin tareas vinculadas'
                    : '${progress.doneCount} de ${progress.totalCount} finalizadas · ${progress.inProgressCount} en proceso',
                style: textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
