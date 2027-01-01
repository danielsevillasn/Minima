import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:material_ui/material_ui.dart';

import '../../data/database/app_database.dart';
import '../../data/database/converters.dart';
import '../../data/repositories/container_repository.dart';
import '../../data/repositories/habit_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/repositories/task_repository.dart';
import '../../domain/services/streak_service.dart';
import '../../services/notification_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/date_formatters.dart';
import '../../widgets/app_icons.dart';
import '../../widgets/habit_carousel_card.dart';
import '../../widgets/habit_timer_sheet.dart';
import '../../widgets/minima_logo.dart';
import '../../widgets/settings_sheet.dart';
import '../../widgets/streak_detail_sheet.dart';
import '../../widgets/streak_indicator.dart';
import '../../widgets/task_tile.dart';

class _DisciplineSnapshot {
  const _DisciplineSnapshot({
    required this.summary,
    required this.threshold,
    this.todayHabitPercent,
    this.activeTimerHabitId,
  });

  final StreakSummary summary;
  final double threshold;
  final int? todayHabitPercent;
  final int? activeTimerHabitId;
}

class TodayScreen extends StatefulWidget {
  const TodayScreen({
    super.key,
    required this.database,
    required this.notifications,
    required this.nowProvider,
    required this.onEditTask,
    required this.onGoToHabits,
  });

  final AppDatabase database;
  final NotificationService notifications;
  final DateTime Function() nowProvider;
  final ValueChanged<Task> onEditTask;
  final VoidCallback onGoToHabits;

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  static const _streakService = StreakService();

  late final TaskRepository _taskRepo;
  late final HabitRepository _habitRepo;
  late final ContainerRepository _containerRepo;
  late final SettingsRepository _settingsRepo;

  late Stream<_DisciplineSnapshot> _disciplineStream;
  late Stream<List<Habit>> _habitsStream;
  late Stream<List<HabitLog>> _logsStream;
  late Stream<List<Task>> _tasksStream;
  late Stream<List<ContainerItem>> _containersStream;
  late Stream<AppSetting> _settingsStream;
  late DateTime _today;

  @override
  void initState() {
    super.initState();
    _taskRepo = TaskRepository(
      widget.database,
      notifications: widget.notifications,
    );
    _habitRepo = HabitRepository(widget.database);
    _containerRepo = ContainerRepository(widget.database);
    _settingsRepo = SettingsRepository(widget.database);
    _today = normalizeDate(widget.nowProvider());

    _disciplineStream = _watchDiscipline(_today);
    _habitsStream = _habitRepo.watchAll(activeOnly: true);
    _logsStream = _habitRepo.watchLogsForDate(_today);
    _tasksStream = _taskRepo.watchForDate(_today);
    _containersStream = _containerRepo.watchAll(includeArchived: true);
    _settingsStream = _settingsRepo.watch();
  }

  Stream<_DisciplineSnapshot> _watchDiscipline(DateTime today) async* {
    yield await _computeDiscipline(today);
    await for (final _ in widget.database.tableUpdates(
      TableUpdateQuery.onAllTables([
        widget.database.habits,
        widget.database.habitLogs,
        widget.database.tasks,
        widget.database.appSettings,
      ]),
    )) {
      yield await _computeDiscipline(today);
    }
  }

  Future<_DisciplineSnapshot> _computeDiscipline(DateTime today) async {
    final settings = await _settingsRepo.get();
    final habits = await _habitRepo.getAll(activeOnly: false);
    final logs = await widget.database.select(widget.database.habitLogs).get();
    final tasks = await _taskRepo.getAll();

    final summary = _streakService.calculateSummary(
      today: today,
      habits: habits,
      logs: logs,
      tasks: tasks,
      threshold: settings.streakThreshold,
    );
    final percent = summary.todayResult.scheduledHabits > 0
        ? (summary.todayResult.habitRate * 100).round()
        : null;

    return _DisciplineSnapshot(
      summary: summary,
      threshold: settings.streakThreshold,
      todayHabitPercent: percent,
      activeTimerHabitId: settings.activeTimerHabitId,
    );
  }

  Future<void> _toggleTask(Task task) async {
    final done =
        task.kanbanStatus == KanbanStatus.done || task.completedAt != null;
    await _taskRepo.setCompleted(
      task.id,
      completed: !done,
      now: widget.nowProvider(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
        children: [
          Row(
            children: [
              const MinimaLogo(size: 28, showWordmark: true),
              const SizedBox(width: 8),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: StreamBuilder<_DisciplineSnapshot>(
                    stream: _disciplineStream,
                    builder: (context, snapshot) {
                      final data = snapshot.data;
                      return StreakIndicator(
                        days: data?.summary.currentStreak ?? 0,
                        disciplinePercent: data?.todayHabitPercent,
                        onTap: data == null
                            ? null
                            : () => showStreakDetailSheet(
                                context,
                                summary: data.summary,
                                threshold: data.threshold,
                              ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(width: 6),
              IconButton(
                key: const ValueKey('today_settings_button'),
                onPressed: () => showSettingsSheet(
                  context,
                  database: widget.database,
                  notifications: widget.notifications,
                ),
                tooltip: 'Ajustes',
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.surface,
                  side: const BorderSide(color: AppColors.borderSubtle),
                ),
                icon: const AppIcon(
                  AppIcons.settings,
                  size: 18,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text('Hoy', style: textTheme.headlineSmall),
          const SizedBox(height: 2),
          Text(formatLongDayEs(_today), style: textTheme.bodySmall),
          const SizedBox(height: 18),
          Text('HÁBITOS DE HOY', style: textTheme.labelSmall),
          const SizedBox(height: 8),
          StreamBuilder<List<Habit>>(
            stream: _habitsStream,
            builder: (context, habitsSnap) {
              final allActive = habitsSnap.data ?? const [];
              final scheduled = allActive
                  .where((h) => isHabitScheduledOn(h.frequencyMask, _today))
                  .toList();

              if (scheduled.isEmpty) {
                return _EmptyHabitsPrompt(
                  hasAnyHabit: allActive.isNotEmpty,
                  onGoToHabits: widget.onGoToHabits,
                );
              }

              return StreamBuilder<AppSetting>(
                stream: _settingsStream,
                builder: (context, settingsSnap) {
                  final activeTimerHabitId =
                      settingsSnap.data?.activeTimerHabitId;

                  return StreamBuilder<List<HabitLog>>(
                    stream: _logsStream,
                    builder: (context, logsSnap) {
                      final logsByHabit = {
                        for (final log in logsSnap.data ?? const <HabitLog>[])
                          log.habitId: log,
                      };

                      return SizedBox(
                        height: 92,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: scheduled.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final habit = scheduled[index];
                            final log = logsByHabit[habit.id];
                            final count = log?.completedCount ?? 0;
                            final elapsed = log?.elapsedSeconds ?? 0;
                            final isRunning = activeTimerHabitId == habit.id;

                            return HabitCarouselCard(
                              habit: habit,
                              completedCount: count,
                              elapsedSeconds: elapsed,
                              isTimerRunning: isRunning,
                              onTap: () {
                                if (habit.trackingMode ==
                                    HabitTrackingMode.timer) {
                                  showHabitTimerSheet(
                                    context,
                                    database: widget.database,
                                    habit: habit,
                                    date: _today,
                                    nowProvider: widget.nowProvider,
                                  );
                                } else {
                                  toggleOrIncrementHabit(
                                    _habitRepo,
                                    habit: habit,
                                    date: _today,
                                    currentCount: count,
                                  );
                                }
                              },
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              );
            },
          ),
          const SizedBox(height: 22),
          Text('TAREAS DEL DÍA', style: textTheme.labelSmall),
          const SizedBox(height: 8),
          StreamBuilder<List<ContainerItem>>(
            stream: _containersStream,
            builder: (context, containersSnap) {
              final containerNames = {
                for (final c in containersSnap.data ?? const <ContainerItem>[])
                  c.id: c.name,
              };

              return StreamBuilder<List<Task>>(
                stream: _tasksStream,
                builder: (context, tasksSnap) {
                  final tasks = tasksSnap.data ?? const [];
                  if (tasks.isEmpty) {
                    return const _EmptyDayTasksCard(
                      message: 'Sin tareas para hoy. Pulsa + para añadir una.',
                    );
                  }

                  return Column(
                    children: [
                      for (var i = 0; i < tasks.length; i++) ...[
                        if (i > 0) const SizedBox(height: 8),
                        TaskTile(
                          task: tasks[i],
                          referenceDay: _today,
                          containerName: containerNames[tasks[i].containerId],
                          onToggleCompleted: () => _toggleTask(tasks[i]),
                          onTap: () => widget.onEditTask(tasks[i]),
                        ),
                      ],
                    ],
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

class _EmptyHabitsPrompt extends StatelessWidget {
  const _EmptyHabitsPrompt({
    required this.hasAnyHabit,
    required this.onGoToHabits,
  });

  final bool hasAnyHabit;
  final VoidCallback onGoToHabits;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadii.mdAll,
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        children: [
          const AppIcon(AppIcons.check, size: 20, color: AppColors.textMuted),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              hasAnyHabit
                  ? 'Sin hábitos programados para hoy.'
                  : 'Aún no tienes hábitos diarios.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          if (!hasAnyHabit)
            TextButton(
              key: const ValueKey('go_to_habits_button'),
              onPressed: onGoToHabits,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.accent,
                minimumSize: const Size(48, 40),
              ),
              child: const Text('Ir a Hábitos'),
            ),
        ],
      ),
    );
  }
}

class _EmptyDayTasksCard extends StatelessWidget {
  const _EmptyDayTasksCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadii.mdAll,
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        children: [
          const AppIcon(AppIcons.task, size: 20, color: AppColors.textMuted),
          const SizedBox(width: 10),
          Expanded(
            child: Text(message, style: Theme.of(context).textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}
