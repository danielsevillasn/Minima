import 'package:drift/drift.dart';

/// Tipo de contenedor en el módulo Áreas.
enum ContainerType { study, project }

/// Estado de una tarea dentro del tablero Kanban.
enum KanbanStatus { todo, inProgress, done }

/// Modo de seguimiento de un hábito (`count` = repeticiones, `timer` = minutos mínimos).
enum HabitTrackingMode { count, timer }

/// Mapea [KanbanStatus] a los literales SQL definidos en AGENTS.md.
class KanbanStatusConverter extends TypeConverter<KanbanStatus, String> {
  const KanbanStatusConverter();

  @override
  KanbanStatus fromSql(String fromDb) => switch (fromDb) {
    'todo' => KanbanStatus.todo,
    'in_progress' => KanbanStatus.inProgress,
    'done' => KanbanStatus.done,
    _ => throw ArgumentError.value(fromDb, 'fromDb', 'Invalid kanban_status'),
  };

  @override
  String toSql(KanbanStatus value) => switch (value) {
    KanbanStatus.todo => 'todo',
    KanbanStatus.inProgress => 'in_progress',
    KanbanStatus.done => 'done',
  };
}

/// Persiste fechas sin hora como ISO-8601 (`YYYY-MM-DD`) para evitar desplazamientos por zona horaria o DST.
class DateOnlyConverter extends TypeConverter<DateTime, String> {
  const DateOnlyConverter();

  @override
  DateTime fromSql(String fromDb) {
    final parts = fromDb.split('-');
    if (parts.length != 3) {
      throw FormatException('Invalid ISO date-only string', fromDb);
    }
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  @override
  String toSql(DateTime value) => formatDateOnly(value);
}

/// Devuelve la fecha normalizada a medianoche local (solo año, mes y día).
DateTime normalizeDate(DateTime date) => DateTime(date.year, date.month, date.day);

/// Formatea [date] como `YYYY-MM-DD`.
String formatDateOnly(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/// Comprueba si un hábito está programado en [date] usando máscara de 7 bits (bit 0 = lunes .. bit 6 = domingo).
bool isHabitScheduledOn(int frequencyMask, DateTime date) =>
    (frequencyMask & (1 << (date.weekday - 1))) != 0;

/// Evalúa si un hábito está cumplido según su modo (`count` o `timer`).
bool isHabitRequirementMet({
  required HabitTrackingMode mode,
  required int targetCount,
  required int completedCount,
  required int elapsedSeconds,
}) {
  return switch (mode) {
    HabitTrackingMode.count => completedCount >= targetCount,
    HabitTrackingMode.timer => elapsedSeconds >= targetCount * 60,
  };
}

/// Progreso normalizado `0.0..1.0` de un hábito en un día.
double habitProgressRatio({
  required HabitTrackingMode mode,
  required int targetCount,
  required int completedCount,
  required int elapsedSeconds,
}) {
  if (targetCount <= 0) return 0.0;
  return switch (mode) {
    HabitTrackingMode.count => (completedCount / targetCount).clamp(0.0, 1.0),
    HabitTrackingMode.timer =>
      (elapsedSeconds / (targetCount * 60)).clamp(0.0, 1.0),
  };
}
