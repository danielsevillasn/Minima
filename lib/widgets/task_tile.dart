import 'package:material_ui/material_ui.dart';

import '../data/database/app_database.dart';
import '../data/database/converters.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatters.dart';
import 'app_icons.dart';
import 'importance_badge.dart';

/// Casilla compacta de tarea en 2 líneas para `Hoy` y `Planificar`.
///
/// Muestra check circular + SVG | título + resumen (`Área · Hora · Lím. Fecha`) |
/// `ImportanceBadge` y borde izquierdo `#5DD62C` cuando `importance == 10`.
class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.task,
    required this.referenceDay,
    required this.onToggleCompleted,
    required this.onTap,
    this.containerName,
  });

  final Task task;
  final DateTime referenceDay;
  final VoidCallback onToggleCompleted;
  final VoidCallback onTap;
  final String? containerName;

  bool get _isDone =>
      task.kanbanStatus == KanbanStatus.done || task.completedAt != null;

  String _buildSummaryLine() {
    final parts = <String>[];
    if (containerName != null && containerName!.isNotEmpty) {
      parts.add(containerName!);
    }
    final dueAt = task.dueAt;
    if (dueAt != null) {
      parts.add(formatTime24(dueAt));
      parts.add(formatDueLabelEs(dueAt, referenceDay));
    }
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final done = _isDone;
    final summary = _buildSummaryLine();
    final keyAccent = ImportanceBadge.cardLeftAccent(task.importance);
    final textTheme = Theme.of(context).textTheme;

    return Dismissible(
      key: ValueKey('task_swipe_${task.id}'),
      direction: DismissDirection.startToEnd,
      confirmDismiss: (_) async {
        onToggleCompleted();
        return false;
      },
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          color: done ? AppColors.surface : AppColors.secondary,
          borderRadius: AppRadii.mdAll,
        ),
        child: AppIcon(
          AppIcons.check,
          size: 20,
          color: done ? AppColors.textMuted : AppColors.accent,
        ),
      ),
      child: ClipRRect(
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
                    keyAccent != null ? 7 : 4,
                    6,
                    12,
                    6,
                  ),
                  child: Row(
                    children: [
                      // Objetivo táctil >= 48x48 dp para el check circular.
                      Semantics(
                        button: true,
                        checked: done,
                        label: done
                            ? 'Marcar "${task.title}" como pendiente'
                            : 'Completar "${task.title}"',
                        child: InkResponse(
                          key: ValueKey('task_check_${task.id}'),
                          onTap: onToggleCompleted,
                          radius: 22,
                          child: SizedBox(
                            width: 48,
                            height: 48,
                            child: Center(
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 140),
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
                      ),
                      AppIcon(
                        task.iconKey,
                        size: 18,
                        color: done ? AppColors.accent : AppColors.textPrimary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              task.title,
                              maxLines: 1,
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
                            if (summary.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                summary,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall,
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      ImportanceBadge(importance: task.importance),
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
      ),
    );
  }
}
