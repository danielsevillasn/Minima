import '../../data/database/app_database.dart';
import '../../data/database/converters.dart';

/// Estado diario dentro del historial de racha.
enum DayStreakStatus { met, missed, rest, pending }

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
    required this.status,
  });

  final DateTime date;
  final int scheduledHabits;
  final int completedHabits;
  final double habitRate;
  final int keyTasksTotal;
  final int keyTasksCompleted;
  final bool qualifies;
  final DayStreakStatus status;
}

/// Resumen completo de racha e historial de los últimos 30 días.
class StreakSummary {
  const StreakSummary({
    required this.currentStreak,
    required this.bestStreak,
    required this.consecutiveMisses,
    required this.todayResult,
    required this.last30Days,
  });

  final int currentStreak;
  final int bestStreak;
  final int consecutiveMisses; // 0..2 días de gracia consumidos
  final DayDisciplineResult todayResult;
  final List<DayDisciplineResult> last30Days;
}

/// Servicio puro para evaluar disciplina diaria y calcular rachas.
///
/// Reglas de negocio (AGENTS.md):
/// - Un día cumple si alcanza `>= threshold` (por defecto 80 %) de los hábitos
///   programados y el 100 % de las tareas nivel 10 de ese día.
/// - Tolerancia: 1 o 2 días consecutivos fallados no suman ni rompen la racha;
///   la racha se reinicia a 0 solo con > 2 días consecutivos fallados (>= 3).
/// - Los días sin hábitos programados ni tareas clave (`rest`) no penalizan.
class StreakService {
  const StreakService();

  static const double defaultThreshold = 0.8;
  static const int maxConsecutiveMisses = 2;
  static const double _epsilon = 1e-9;

  DayDisciplineResult evaluateDay({
    required DateTime date,
    required Iterable<Habit> habits,
    required Iterable<HabitLog> logs,
    required Iterable<Task> tasks,
    double threshold = defaultThreshold,
    DateTime? today,
  }) {
    final day = normalizeDate(date);
    final normalizedToday = today != null ? normalizeDate(today) : null;
    final logsByHabit = <int, HabitLog>{};
    for (final log in logs) {
      if (normalizeDate(log.logDate) == day) {
        logsByHabit[log.habitId] = log;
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
      isToday: normalizedToday != null && day == normalizedToday,
      activeHabits: habits.where((h) => h.active),
      logsByHabit: logsByHabit,
      keyTasks: keyTasks,
      threshold: threshold,
    );
  }

  /// Calcula el resumen de racha (`currentStreak`, `bestStreak`, `consecutiveMisses`
  /// en `0..2`) y el historial detallado de los últimos 30 días.
  StreakSummary calculateSummary({
    required DateTime today,
    required Iterable<Habit> habits,
    required Iterable<HabitLog> logs,
    required Iterable<Task> tasks,
    double threshold = defaultThreshold,
  }) {
    final normalizedToday = normalizeDate(today);
    final activeHabits = habits.where((h) => h.active).toList();

    final logsByDay = <DateTime, Map<int, HabitLog>>{};
    DateTime? earliest;

    for (final log in logs) {
      final day = normalizeDate(log.logDate);
      if (day.isAfter(normalizedToday)) continue;
      (logsByDay[day] ??= {})[log.habitId] = log;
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

    DayDisciplineResult eval(DateTime day) => _evaluateIndexedDay(
      day: day,
      isToday: day == normalizedToday,
      activeHabits: activeHabits,
      logsByHabit: logsByDay[day] ?? const {},
      keyTasks: keyTasksByDay[day] ?? const [],
      threshold: threshold,
    );

    var currentStreak = 0;
    var bestStreak = 0;
    var consecutiveMisses = 0;

    if (earliest != null) {
      var cursor = earliest;
      while (!cursor.isAfter(normalizedToday)) {
        final result = eval(cursor);
        switch (result.status) {
          case DayStreakStatus.met:
            currentStreak++;
            consecutiveMisses = 0;
            if (currentStreak > bestStreak) bestStreak = currentStreak;
          case DayStreakStatus.missed:
            if (currentStreak > 0) {
              consecutiveMisses++;
              if (consecutiveMisses > maxConsecutiveMisses) {
                currentStreak = 0;
                consecutiveMisses = 0;
              }
            }
          case DayStreakStatus.rest:
          case DayStreakStatus.pending:
            break;
        }
        cursor = _nextDay(cursor);
      }
    }

    final last30Days = <DayDisciplineResult>[];
    for (var offset = -29; offset <= 0; offset++) {
      final day = DateTime(
        normalizedToday.year,
        normalizedToday.month,
        normalizedToday.day + offset,
      );
      last30Days.add(eval(day));
    }

    return StreakSummary(
      currentStreak: currentStreak,
      bestStreak: bestStreak,
      consecutiveMisses: currentStreak == 0 ? 0 : consecutiveMisses,
      todayResult: last30Days.last,
      last30Days: last30Days,
    );
  }

  /// Devuelve el contador de racha actual aplicando la tolerancia de hasta 2 días fallados.
  int calculateCurrentStreak({
    required DateTime today,
    required Iterable<Habit> habits,
    required Iterable<HabitLog> logs,
    required Iterable<Task> tasks,
    double threshold = defaultThreshold,
  }) => calculateSummary(
    today: today,
    habits: habits,
    logs: logs,
    tasks: tasks,
    threshold: threshold,
  ).currentStreak;

  DayDisciplineResult _evaluateIndexedDay({
    required DateTime day,
    required bool isToday,
    required Iterable<Habit> activeHabits,
    required Map<int, HabitLog> logsByHabit,
    required Iterable<Task> keyTasks,
    required double threshold,
  }) {
    var scheduledHabits = 0;
    var completedHabits = 0;

    for (final habit in activeHabits) {
      if (!isHabitScheduledOn(habit.frequencyMask, day)) continue;
      scheduledHabits++;
      final log = logsByHabit[habit.id];
      if (isHabitRequirementMet(
        mode: habit.trackingMode,
        targetCount: habit.targetCount,
        completedCount: log?.completedCount ?? 0,
        elapsedSeconds: log?.elapsedSeconds ?? 0,
      )) {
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
    final qualifies = hasWork && habitsOk && keyTasksOk;

    final DayStreakStatus status;
    if (!hasWork) {
      status = DayStreakStatus.rest;
    } else if (qualifies) {
      status = DayStreakStatus.met;
    } else if (isToday) {
      status = DayStreakStatus.pending;
    } else {
      status = DayStreakStatus.missed;
    }

    return DayDisciplineResult(
      date: day,
      scheduledHabits: scheduledHabits,
      completedHabits: completedHabits,
      habitRate: habitRate,
      keyTasksTotal: keyTasksTotal,
      keyTasksCompleted: keyTasksCompleted,
      qualifies: qualifies,
      status: status,
    );
  }

  DateTime _nextDay(DateTime day) => DateTime(day.year, day.month, day.day + 1);
}
