import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:material_ui/material_ui.dart';

import '../../../data/database/app_database.dart';
import '../../../data/database/converters.dart';
import '../../../data/repositories/container_repository.dart';
import '../../../data/repositories/task_repository.dart';
import '../../../domain/services/progress_service.dart';
import '../../../services/markdown_export_service.dart';
import '../../../services/notification_service.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/date_formatters.dart';
import '../../../widgets/app_icons.dart';
import '../../../widgets/container_form_sheet.dart';
import '../../../widgets/importance_badge.dart';
import '../../../widgets/task_form_sheet.dart';

/// Detalle de un Estudio o Proyecto: cabecera con % en vivo, tablero Kanban y Notas Markdown.
class ContainerDetailScreen extends StatefulWidget {
  const ContainerDetailScreen({
    super.key,
    required this.database,
    required this.notifications,
    required this.containerId,
    required this.nowProvider,
  });

  final AppDatabase database;
  final NotificationService notifications;
  final int containerId;
  final DateTime Function() nowProvider;

  @override
  State<ContainerDetailScreen> createState() => _ContainerDetailScreenState();
}

class _ContainerDetailScreenState extends State<ContainerDetailScreen> {
  static const _progressService = ProgressService();
  static const _markdownService = MarkdownExportService();

  late final ContainerRepository _containerRepo;
  late final TaskRepository _taskRepo;
  late final Stream<ContainerItem?> _containerStream;
  late final Stream<List<Task>> _tasksStream;
  late final PageController _kanbanPageController;

  int _sectionIndex = 0; // 0 = Kanban, 1 = Notas
  int _mobileKanbanColumn = 0; // 0 = Por hacer, 1 = En proceso, 2 = Finalizado

  final TextEditingController _notesController = TextEditingController();
  String _lastSyncedNotes = '';
  bool _notesInitialized = false;
  bool _notesDirty = false;

  static const _columns = [
    (status: KanbanStatus.todo, label: 'Por hacer'),
    (status: KanbanStatus.inProgress, label: 'En proceso'),
    (status: KanbanStatus.done, label: 'Finalizado'),
  ];

  @override
  void initState() {
    super.initState();
    _containerRepo = ContainerRepository(widget.database);
    _taskRepo = TaskRepository(
      widget.database,
      notifications: widget.notifications,
    );
    _containerStream = (widget.database.select(
      widget.database.containers,
    )..where((c) => c.id.equals(widget.containerId))).watchSingleOrNull();
    _tasksStream = _taskRepo.watchByContainer(widget.containerId);
    _kanbanPageController = PageController();
  }

  @override
  void dispose() {
    _kanbanPageController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _moveTask(Task task, KanbanStatus target) async {
    if (task.kanbanStatus == target) return;
    await _taskRepo.updateKanbanStatus(
      task.id,
      target,
      now: widget.nowProvider(),
    );
  }

  Future<void> _saveNotes(ContainerItem item) async {
    await _containerRepo.update(
      ContainersCompanion(
        id: Value(item.id),
        notesMd: Value(_notesController.text),
      ),
    );
    _lastSyncedNotes = _notesController.text;
    if (!mounted) return;
    setState(() => _notesDirty = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Notas guardadas'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _openExportSheet(ContainerItem item, List<Task> tasks) {
    final md = _markdownService.generateMarkdown(
      container: item,
      tasks: tasks,
    );
    return showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.lg)),
      ),
      builder: (ctx) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Exportar para agente (.md)',
                style: Theme.of(ctx).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                key: const ValueKey('export_md_share_button'),
                onPressed: () async {
                  Navigator.of(ctx).pop();
                  await _markdownService.exportAndShare(
                    container: item,
                    tasks: tasks,
                  );
                },
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: AppColors.background,
                  minimumSize: const Size.fromHeight(48),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadii.mdAll,
                  ),
                ),
                icon: const Icon(Icons.ios_share, size: 18),
                label: Text(
                  'Compartir ${_markdownService.fileNameFor(item)}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                key: const ValueKey('export_md_copy_button'),
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: md));
                  if (ctx.mounted) Navigator.of(ctx).pop();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Markdown copiado al portapapeles'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  }
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  side: const BorderSide(color: AppColors.borderStrong),
                  minimumSize: const Size.fromHeight(48),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadii.mdAll,
                  ),
                ),
                icon: const Icon(Icons.copy_outlined, size: 18),
                label: const Text(
                  'Copiar Markdown',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _selectMobileColumn(int index) {
    setState(() => _mobileKanbanColumn = index);
    if (_kanbanPageController.hasClients) {
      _kanbanPageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<ContainerItem?>(
      stream: _containerStream,
      builder: (context, containerSnap) {
        final item = containerSnap.data;
        if (containerSnap.connectionState != ConnectionState.waiting &&
            item == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detalle')),
            body: const Center(child: Text('Contenedor no encontrado')),
          );
        }
        if (item == null) {
          return const Scaffold(body: Center(child: SizedBox.shrink()));
        }

        if (!_notesInitialized || (!_notesDirty && _lastSyncedNotes != item.notesMd)) {
          _notesInitialized = true;
          _lastSyncedNotes = item.notesMd;
          _notesController.text = item.notesMd;
        }

        return StreamBuilder<List<Task>>(
          stream: _tasksStream,
          builder: (context, tasksSnap) {
            final tasks = tasksSnap.data ?? const <Task>[];
            final progress = _progressService.calculate(tasks);
            final isStudy = item.type == ContainerType.study;

            return Scaffold(
              appBar: AppBar(
                title: Row(
                  children: [
                    AppIcon(item.iconKey, size: 20, color: AppColors.accent),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                actions: [
                  IconButton(
                    key: const ValueKey('detail_export_md_button'),
                    onPressed: () => _openExportSheet(item, tasks),
                    tooltip: 'Exportar Markdown',
                    icon: const AppIcon(
                      AppIcons.notes,
                      size: 20,
                      color: AppColors.accent,
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('detail_edit_container_button'),
                    onPressed: () => showContainerFormSheet(
                      context,
                      database: widget.database,
                      initialType: item.type,
                      initialContainer: item,
                    ),
                    tooltip: 'Editar contenedor',
                    icon: const Icon(Icons.edit_outlined),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: FilledButton.icon(
                      key: const ValueKey('detail_add_task_button'),
                      onPressed: () => showTaskFormSheet(
                        context,
                        database: widget.database,
                        initialDate: normalizeDate(widget.nowProvider()),
                        initialContainerId: item.id,
                        notifications: widget.notifications,
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: AppColors.background,
                        minimumSize: const Size(48, 36),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppRadii.mdAll,
                        ),
                      ),
                      icon: const Icon(Icons.add, size: 17),
                      label: const Text(
                        'Tarea',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              body: SafeArea(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                      child: _DetailHeaderCard(
                        item: item,
                        progress: progress,
                        isStudy: isStudy,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: AppRadii.mdAll,
                          border: Border.all(color: AppColors.borderSubtle),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _SectionTabButton(
                                key: const ValueKey('detail_tab_kanban'),
                                label: 'Kanban (${tasks.length})',
                                selected: _sectionIndex == 0,
                                onTap: () => setState(() => _sectionIndex = 0),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: _SectionTabButton(
                                key: const ValueKey('detail_tab_notes'),
                                label: 'Notas',
                                selected: _sectionIndex == 1,
                                onTap: () => setState(() => _sectionIndex = 1),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: _sectionIndex == 0
                          ? _buildKanban(tasks)
                          : _buildNotesSection(item),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildKanban(List<Task> tasks) {
    List<Task> tasksFor(KanbanStatus status) =>
        tasks.where((t) => t.kanbanStatus == status).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 800;

        if (wide) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < _columns.length; i++) ...[
                  if (i > 0) const SizedBox(width: 12),
                  Expanded(
                    child: _KanbanColumnPanel(
                      status: _columns[i].status,
                      label: _columns[i].label,
                      tasks: tasksFor(_columns[i].status),
                      enableDrag: true,
                      onMoveTask: _moveTask,
                      onEditTask: (task) => showTaskFormSheet(
                        context,
                        database: widget.database,
                        initialTask: task,
                        notifications: widget.notifications,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        }

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  for (var i = 0; i < _columns.length; i++) ...[
                    if (i > 0) const SizedBox(width: 6),
                    Expanded(
                      child: _ColumnPillButton(
                        key: ValueKey('kanban_col_${_columns[i].status.name}'),
                        label: _columns[i].label,
                        count: tasksFor(_columns[i].status).length,
                        selected: _mobileKanbanColumn == i,
                        onTap: () => _selectMobileColumn(i),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: PageView.builder(
                controller: _kanbanPageController,
                itemCount: _columns.length,
                onPageChanged: (i) => setState(() => _mobileKanbanColumn = i),
                itemBuilder: (context, index) {
                  final col = _columns[index];
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: _KanbanColumnPanel(
                      status: col.status,
                      label: col.label,
                      tasks: tasksFor(col.status),
                      enableDrag: false,
                      onMoveTask: _moveTask,
                      onEditTask: (task) => showTaskFormSheet(
                        context,
                        database: widget.database,
                        initialTask: task,
                        notifications: widget.notifications,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildNotesSection(ContainerItem item) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: TextField(
              key: const ValueKey('detail_notes_field'),
              controller: _notesController,
              expands: true,
              maxLines: null,
              minLines: null,
              textAlignVertical: TextAlignVertical.top,
              onChanged: (_) {
                if (!_notesDirty) setState(() => _notesDirty = true);
              },
              decoration: const InputDecoration(
                hintText: '# Notas en Markdown\n- Conceptos, enlaces o tareas pendientes…',
                alignLabelWithHint: true,
              ),
            ),
          ),
          const SizedBox(height: 10),
          FilledButton(
            key: const ValueKey('save_container_notes_button'),
            onPressed: _notesDirty ? () => _saveNotes(item) : null,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: AppColors.background,
              disabledBackgroundColor: AppColors.surface,
              disabledForegroundColor: AppColors.textMuted,
              minimumSize: const Size.fromHeight(48),
              shape: const RoundedRectangleBorder(borderRadius: AppRadii.mdAll),
            ),
            child: Text(
              _notesDirty ? 'Guardar notas' : 'Notas al día',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailHeaderCard extends StatelessWidget {
  const _DetailHeaderCard({
    required this.item,
    required this.progress,
    required this.isStudy,
  });

  final ContainerItem item;
  final KanbanProgress progress;
  final bool isStudy;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final meta = <String>[
      if (item.phaseOrTerm != null && item.phaseOrTerm!.isNotEmpty)
        item.phaseOrTerm!,
      if (item.targetDate != null)
        '${isStudy ? 'Próximo examen' : 'Objetivo'}: ${formatShortDateEs(item.targetDate!)}',
    ];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadii.mdAll,
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  meta.isEmpty
                      ? (isStudy ? 'Estudio activo' : 'Proyecto activo')
                      : meta.join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${progress.percentage} %',
                key: const ValueKey('detail_progress_percent'),
                style: textTheme.titleMedium?.copyWith(
                  color: AppColors.accent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: AppRadii.pillAll,
            child: LinearProgressIndicator(
              value: progress.ratio,
              minHeight: 7,
              backgroundColor: AppColors.background,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accent),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${progress.todoCount} por hacer · ${progress.inProgressCount} en proceso · ${progress.doneCount} finalizadas',
            style: textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _KanbanColumnPanel extends StatelessWidget {
  const _KanbanColumnPanel({
    required this.status,
    required this.label,
    required this.tasks,
    required this.enableDrag,
    required this.onMoveTask,
    required this.onEditTask,
  });

  final KanbanStatus status;
  final String label;
  final List<Task> tasks;
  final bool enableDrag;
  final Future<void> Function(Task task, KanbanStatus target) onMoveTask;
  final ValueChanged<Task> onEditTask;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: AppRadii.mdAll,
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                label.toUpperCase(),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: status == KanbanStatus.done
                      ? AppColors.accent
                      : AppColors.textMuted,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '${tasks.length}',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: tasks.isEmpty
                ? Center(
                    child: Text(
                      'Sin tareas en $label',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  )
                : ListView.separated(
                    itemCount: tasks.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      final card = _KanbanTaskCard(
                        task: task,
                        onMoveTask: onMoveTask,
                        onTap: () => onEditTask(task),
                      );
                      if (!enableDrag) return card;
                      return LongPressDraggable<Task>(
                        data: task,
                        feedback: Material(
                          color: Colors.transparent,
                          child: SizedBox(width: 240, child: card),
                        ),
                        childWhenDragging: Opacity(opacity: 0.35, child: card),
                        child: card,
                      );
                    },
                  ),
          ),
        ],
      ),
    );

    if (!enableDrag) return content;

    return DragTarget<Task>(
      onWillAcceptWithDetails: (details) => details.data.kanbanStatus != status,
      onAcceptWithDetails: (details) => onMoveTask(details.data, status),
      builder: (context, candidateData, rejectedData) {
        final hovering = candidateData.isNotEmpty;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          decoration: BoxDecoration(
            borderRadius: AppRadii.mdAll,
            border: hovering
                ? Border.all(color: AppColors.accent, width: 1.5)
                : null,
          ),
          child: content,
        );
      },
    );
  }
}

class _KanbanTaskCard extends StatelessWidget {
  const _KanbanTaskCard({
    required this.task,
    required this.onMoveTask,
    required this.onTap,
  });

  final Task task;
  final Future<void> Function(Task task, KanbanStatus target) onMoveTask;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final keyAccent = ImportanceBadge.cardLeftAccent(task.importance);
    final done = task.kanbanStatus == KanbanStatus.done;

    const actions = [
      (status: KanbanStatus.todo, label: 'Por hacer'),
      (status: KanbanStatus.inProgress, label: 'En proceso'),
      (status: KanbanStatus.done, label: 'Finalizado'),
    ];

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
                  keyAccent != null ? 14 : 12,
                  10,
                  12,
                  10,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        AppIcon(
                          task.iconKey,
                          size: 16,
                          color: done ? AppColors.accent : AppColors.textPrimary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            task.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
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
                        ImportanceBadge(
                          importance: task.importance,
                          showTierLabel: false,
                        ),
                      ],
                    ),
                    if (task.dueAt != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Lím. ${formatShortDateEs(task.dueAt!)} · ${formatTime24(task.dueAt!)}',
                        style: textTheme.bodySmall,
                      ),
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final action in actions)
                          if (action.status != task.kanbanStatus)
                            InkWell(
                              key: ValueKey(
                                'kanban_move_${task.id}_${action.status.name}',
                              ),
                              borderRadius: AppRadii.pillAll,
                              onTap: () => onMoveTask(task, action.status),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: action.status == KanbanStatus.done
                                      ? AppColors.secondary
                                      : AppColors.background,
                                  borderRadius: AppRadii.pillAll,
                                  border: Border.all(
                                    color: action.status == KanbanStatus.done
                                        ? AppColors.accent
                                        : AppColors.borderSubtle,
                                  ),
                                ),
                                child: Text(
                                  action.label,
                                  style: TextStyle(
                                    color: action.status == KanbanStatus.done
                                        ? AppColors.accent
                                        : AppColors.textMuted,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                      ],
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

class _SectionTabButton extends StatelessWidget {
  const _SectionTabButton({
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
    return InkWell(
      borderRadius: AppRadii.smAll,
      onTap: onTap,
      child: Container(
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.secondary : Colors.transparent,
          borderRadius: AppRadii.smAll,
          border: selected ? Border.all(color: AppColors.accent) : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? AppColors.textPrimary : AppColors.textMuted,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _ColumnPillButton extends StatelessWidget {
  const _ColumnPillButton({
    super.key,
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: AppRadii.mdAll,
      onTap: onTap,
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.secondary : AppColors.surface,
          borderRadius: AppRadii.mdAll,
          border: Border.all(
            color: selected ? AppColors.accent : AppColors.borderSubtle,
          ),
        ),
        child: Text(
          '$label ($count)',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: selected ? AppColors.textPrimary : AppColors.textMuted,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
