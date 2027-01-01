import '../../data/database/app_database.dart';
import '../../data/database/converters.dart';

/// Resultado de disciplina diaria para una fecha concreta.
class DayDisciplineResult {
  const DayDisciplineResult({
    required this.date,
    required this.scheduledHabits,
    required this.completedHabits,
    required this.habitRate,
    required this.keyTasksTotal,
    required this.keyTasksCompleted,
    required this.qualifies,
  });

  final DateTime date;
  final int scheduledHabits;
  final int completedHabits;
  final double habitRate;
  final int keyTasksTotal;
  final int keyTasksCompleted;
  final bool qualifies;
}

/// Servicio puro para evaluar disciplina diaria y calcular la racha actual.
///
/// Regla de negocio (AGENTS.md): un día suma racha si cumple `>= threshold`
/// (por defecto 80 %) de los hábitos diarios programados y el 100 % de las
/// tareas nivel 10 de ese día. Si no hay tareas nivel 10, bastan los hábitos.
class StreakService {
  const StreakService();

  static const double defaultThreshold = 0.8;
  static const double _epsilon = 1e-9;

  DayDisciplineResult evaluateDay({
    required DateTime date,
    required Iterable<Habit> habits,
    required Iterable<HabitLog> logs,
    required Iterable<Task> tasks,
    double threshold = defaultThreshold,
  }) {
    final day = normalizeDate(date);
    final countsByHabit = <int, int>{};
    for (final log in logs) {
      if (normalizeDate(log.logDate) == day) {
        countsByHabit[log.habitId] = log.completedCount;
      }
    }

    final keyTasks = tasks.where(
      (t) =>
          t.importance == 10 &&
          t.scheduledDate != null &&
          normalizeDate(t.scheduledDate!) == day,
    );

    return _evaluateIndexedDay(
      day: day,
      activeHabits: habits.where((h) => h.active),
      countsByHabit: countsByHabit,
      keyTasks: keyTasks,
      threshold: threshold,
    );
  }

  /// Calcula los días consecutivos de disciplina hasta [today].
  ///
  /// Si [today] aún no cumple la regla, evalúa desde ayer para no romper la
  /// racha en curso antes de terminar el día.
  int calculateCurrentStreak({
    required DateTime today,
    required Iterable<Habit> habits,
    required Iterable<HabitLog> logs,
    required Iterable<Task> tasks,
    double threshold = defaultThreshold,
  }) {
    final normalizedToday = normalizeDate(today);
    final activeHabits = habits.where((h) => h.active).toList();

    final logsByDay = <DateTime, Map<int, int>>{};
    DateTime? earliest;

    for (final log in logs) {
      final day = normalizeDate(log.logDate);
      if (day.isAfter(normalizedToday)) continue;
      (logsByDay[day] ??= {})[log.habitId] = log.completedCount;
      if (earliest == null || day.isBefore(earliest)) earliest = day;
    }

    final keyTasksByDay = <DateTime, List<Task>>{};
    for (final task in tasks) {
      if (task.importance != 10 || task.scheduledDate == null) continue;
      final day = normalizeDate(task.scheduledDate!);
      if (day.isAfter(normalizedToday)) continue;
      (keyTasksByDay[day] ??= []).add(task);
      if (earliest == null || day.isBefore(earliest)) earliest = day;
    }

    if (earliest == null) return 0;

    bool qualifiesOn(DateTime day) => _evaluateIndexedDay(
      day: day,
      activeHabits: activeHabits,
      countsByHabit: logsByDay[day] ?? const {},
      keyTasks: keyTasksByDay[day] ?? const [],
      threshold: threshold,
    ).qualifies;

    var cursor = qualifiesOn(normalizedToday)
        ? normalizedToday
        : _previousDay(normalizedToday);

    var streak = 0;
    while (!cursor.isBefore(earliest) && qualifiesOn(cursor)) {
      streak++;
      cursor = _previousDay(cursor);
    }
    return streak;
  }

  DayDisciplineResult _evaluateIndexedDay({
    required DateTime day,
    required Iterable<Habit> activeHabits,
    required Map<int, int> countsByHabit,
    required Iterable<Task> keyTasks,
    required double threshold,
  }) {
    var scheduledHabits = 0;
    var completedHabits = 0;

    for (final habit in activeHabits) {
      if (!isHabitScheduledOn(habit.frequencyMask, day)) continue;
      scheduledHabits++;
      if ((countsByHabit[habit.id] ?? 0) >= habit.targetCount) {
        completedHabits++;
      }
    }

    var keyTasksTotal = 0;
    var keyTasksCompleted = 0;
    for (final task in keyTasks) {
      keyTasksTotal++;
      if (task.kanbanStatus == KanbanStatus.done || task.completedAt != null) {
        keyTasksCompleted++;
      }
    }

    final habitRate = scheduledHabits == 0
        ? 0.0
        : completedHabits / scheduledHabits;
    final hasWork = scheduledHabits > 0 || keyTasksTotal > 0;
    final habitsOk =
        scheduledHabits == 0 || (habitRate + _epsilon >= threshold);
    final keyTasksOk = keyTasksCompleted == keyTasksTotal;

    return DayDisciplineResult(
      date: day,
      scheduledHabits: scheduledHabits,
      completedHabits: completedHabits,
      habitRate: habitRate,
      keyTasksTotal: keyTasksTotal,
      keyTasksCompleted: keyTasksCompleted,
      qualifies: hasWork && habitsOk && keyTasksOk,
    );
  }

  DateTime _previousDay(DateTime day) =>
      DateTime(day.year, day.month, day.day - 1);
}
