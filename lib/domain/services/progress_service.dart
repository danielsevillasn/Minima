import '../../data/database/app_database.dart';
import '../../data/database/converters.dart';

/// Resumen de avance Kanban para un conjunto de tareas.
class KanbanProgress {
  const KanbanProgress({
    required this.todoCount,
    required this.inProgressCount,
    required this.doneCount,
  });

  final int todoCount;
  final int inProgressCount;
  final int doneCount;

  int get totalCount => todoCount + inProgressCount + doneCount;

  /// Progreso normalizado en el rango `0.0..1.0`.
  double get ratio => totalCount == 0 ? 0.0 : doneCount / totalCount;

  /// Porcentaje entero redondeado (`0..100`).
  int get percentage => (ratio * 100).round();
}

/// Servicio puro para calcular el avance Kanban por contenedor.
class ProgressService {
  const ProgressService();

  KanbanProgress calculate(Iterable<Task> tasks) {
    var todo = 0;
    var inProgress = 0;
    var done = 0;

    for (final task in tasks) {
      switch (task.kanbanStatus) {
        case KanbanStatus.todo:
          todo++;
        case KanbanStatus.inProgress:
          inProgress++;
        case KanbanStatus.done:
          done++;
      }
    }

    return KanbanProgress(
      todoCount: todo,
      inProgressCount: inProgress,
      doneCount: done,
    );
  }

  KanbanProgress calculateForContainer(int containerId, Iterable<Task> tasks) =>
      calculate(tasks.where((t) => t.containerId == containerId));
}
