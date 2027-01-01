import 'package:material_ui/material_ui.dart';

import '../../data/database/app_database.dart';
import '../../data/database/converters.dart';
import '../../data/repositories/container_repository.dart';
import '../../data/repositories/habit_repository.dart';
import '../../data/repositories/task_repository.dart';
import '../../services/notification_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/date_formatters.dart';
import '../../widgets/app_icons.dart';
import '../../widgets/habit_carousel_card.dart';
import '../../widgets/habit_timer_sheet.dart';
import '../../widgets/task_tile.dart';

class PlanScreen extends StatefulWidget {
  const PlanScreen({
    super.key,
    required this.database,
    required this.notifications,
    required this.selectedDate,
    required this.onDateChanged,
    required this.nowProvider,
    required this.onEditTask,
  });

  final AppDatabase database;
  final NotificationService notifications;
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateChanged;
  final DateTime Function() nowProvider;
  final ValueChanged<Task> onEditTask;

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  late final TaskRepository _taskRepo;
  late final HabitRepository _habitRepo;
  late final ContainerRepository _containerRepo;

  late Stream<List<Habit>> _habitsStream;
  late Stream<List<ContainerItem>> _containersStream;
  late Stream<List<HabitLog>> _logsStream;
  late Stream<List<Task>> _tasksStream;
  late Stream<List<Task>> _monthTasksStream;

  bool _monthExpanded = false;
  late DateTime _displayedMonth;

  @override
  void initState() {
    super.initState();
    _taskRepo = TaskRepository(
      widget.database,
      notifications: widget.notifications,
    );
    _habitRepo = HabitRepository(widget.database);
    _containerRepo = ContainerRepository(widget.database);
    _habitsStream = _habitRepo.watchAll(activeOnly: true);
    _containersStream = _containerRepo.watchAll(includeArchived: true);
    _displayedMonth = DateTime(
      widget.selectedDate.year,
      widget.selectedDate.month,
    );
    _bindDateStreams(widget.selectedDate);
    _bindMonthStream(_displayedMonth);
  }

  @override
  void didUpdateWidget(covariant PlanScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!isSameCalendarDay(oldWidget.selectedDate, widget.selectedDate)) {
      _bindDateStreams(widget.selectedDate);
      if (widget.selectedDate.year != _displayedMonth.year ||
          widget.selectedDate.month != _displayedMonth.month) {
        _displayedMonth = DateTime(
          widget.selectedDate.year,
          widget.selectedDate.month,
        );
        _bindMonthStream(_displayedMonth);
      }
    }
  }

  void _bindDateStreams(DateTime date) {
    _logsStream = _habitRepo.watchLogsForDate(date);
    _tasksStream = _taskRepo.watchForDate(date);
  }

  void _bindMonthStream(DateTime month) {
    final first = DateTime(month.year, month.month, 1);
    final last = DateTime(month.year, month.month + 1, 0);
    _monthTasksStream = _taskRepo.watchInDateRange(first, last);
  }

  void _shiftMonth(int delta) {
    setState(() {
      _displayedMonth = DateTime(
        _displayedMonth.year,
        _displayedMonth.month + delta,
      );
      _bindMonthStream(_displayedMonth);
    });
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
    final today = normalizeDate(widget.nowProvider());
    final selected = normalizeDate(widget.selectedDate);
    final isTodaySelected = isSameCalendarDay(selected, today);
    final textTheme = Theme.of(context).textTheme;

    final visibleDays = [
      for (var offset = -3; offset <= 3; offset++)
        addCalendarDays(selected, offset),
    ];

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
        children: [
          Row(
            children: [
              Text('Planificar', style: textTheme.headlineSmall),
              const Spacer(),
              IconButton(
                key: const ValueKey('plan_calendar_toggle'),
                onPressed: () =>
                    setState(() => _monthExpanded = !_monthExpanded),
                tooltip: _monthExpanded
                    ? 'Ver tira semanal'
                    : 'Ver calendario mensual',
                style: IconButton.styleFrom(
                  backgroundColor: _monthExpanded
                      ? AppColors.secondary
                      : AppColors.surface,
                  side: BorderSide(
                    color: _monthExpanded
                        ? AppColors.accent
                        : AppColors.borderSubtle,
                  ),
                ),
                icon: AppIcon(
                  AppIcons.calendar,
                  size: 18,
                  color: _monthExpanded
                      ? AppColors.accent
                      : AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                key: const ValueKey('plan_today_button'),
                onPressed: isTodaySelected
                    ? null
                    : () => widget.onDateChanged(today),
                style: OutlinedButton.styleFrom(
                  foregroundColor: isTodaySelected
                      ? AppColors.textMuted
                      : AppColors.accent,
                  side: BorderSide(
                    color: isTodaySelected
                        ? AppColors.borderSubtle
                        : AppColors.secondary,
                  ),
                  minimumSize: const Size(64, 40),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadii.pillAll,
                  ),
                ),
                child: const Text('Hoy'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_monthExpanded)
            StreamBuilder<List<Task>>(
              stream: _monthTasksStream,
              builder: (context, monthSnap) {
                return _MonthlyCalendarCard(
                  displayedMonth: _displayedMonth,
                  selectedDate: selected,
                  today: today,
                  monthTasks: monthSnap.data ?? const [],
                  onPrevMonth: () => _shiftMonth(-1),
                  onNextMonth: () => _shiftMonth(1),
                  onSelectDate: widget.onDateChanged,
                );
              },
            )
          else
            Row(
              children: [
                IconButton(
                  key: const ValueKey('plan_prev_day'),
                  onPressed: () =>
                      widget.onDateChanged(addCalendarDays(selected, -1)),
                  tooltip: 'Día anterior',
                  icon: const Icon(
                    Icons.chevron_left,
                    color: AppColors.textPrimary,
                  ),
                ),
                Expanded(
                  child: Row(
                    children: [
                      for (final day in visibleDays)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: _DayStripPill(
                              date: day,
                              selected: isSameCalendarDay(day, selected),
                              isToday: isSameCalendarDay(day, today),
                              onTap: () => widget.onDateChanged(day),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  key: const ValueKey('plan_next_day'),
                  onPressed: () =>
                      widget.onDateChanged(addCalendarDays(selected, 1)),
                  tooltip: 'Día siguiente',
                  icon: const Icon(
                    Icons.chevron_right,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          const SizedBox(height: 14),
          StreamBuilder<List<Habit>>(
            stream: _habitsStream,
            builder: (context, habitsSnap) {
              final scheduledHabits = (habitsSnap.data ?? const <Habit>[])
                  .where((h) => isHabitScheduledOn(h.frequencyMask, selected))
                  .toList();

              return StreamBuilder<List<Task>>(
                stream: _tasksStream,
                builder: (context, tasksSnap) {
                  final tasks = tasksSnap.data ?? const <Task>[];
                  final keyCount =
                      tasks.where((t) => t.importance == 10).length;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _DayLoadSummaryCard(
                        date: selected,
                        taskCount: tasks.length,
                        habitCount: scheduledHabits.length,
                        keyTaskCount: keyCount,
                      ),
                      const SizedBox(height: 18),
                      Text('HÁBITOS PROGRAMADOS', style: textTheme.labelSmall),
                      const SizedBox(height: 8),
                      if (scheduledHabits.isEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: AppRadii.mdAll,
                            border: Border.all(color: AppColors.borderSubtle),
                          ),
                          child: Text(
                            'Sin hábitos programados para esta fecha.',
                            style: textTheme.bodySmall,
                          ),
                        )
                      else
                        StreamBuilder<List<HabitLog>>(
                          stream: _logsStream,
                          builder: (context, logsSnap) {
                            final logsByHabit = {
                              for (final log
                                  in logsSnap.data ?? const <HabitLog>[])
                                log.habitId: log,
                            };
                            return SizedBox(
                              height: 92,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: scheduledHabits.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(width: 8),
                                itemBuilder: (context, index) {
                                  final habit = scheduledHabits[index];
                                  final log = logsByHabit[habit.id];
                                  final count = log?.completedCount ?? 0;
                                  final elapsed = log?.elapsedSeconds ?? 0;
                                  return HabitCarouselCard(
                                    habit: habit,
                                    completedCount: count,
                                    elapsedSeconds: elapsed,
                                    onTap: () {
                                      if (habit.trackingMode ==
                                          HabitTrackingMode.timer) {
                                        showHabitTimerSheet(
                                          context,
                                          database: widget.database,
                                          habit: habit,
                                          date: selected,
                                          nowProvider: widget.nowProvider,
                                        );
                                      } else {
                                        toggleOrIncrementHabit(
                                          _habitRepo,
                                          habit: habit,
                                          date: selected,
                                          currentCount: count,
                                        );
                                      }
                                    },
                                  );
                                },
                              ),
                            );
                          },
                        ),
                      const SizedBox(height: 22),
                      Text('TAREAS DEL DÍA', style: textTheme.labelSmall),
                      const SizedBox(height: 8),
                      if (tasks.isEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 18,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: AppRadii.mdAll,
                            border: Border.all(color: AppColors.borderSubtle),
                          ),
                          child: Row(
                            children: [
                              const AppIcon(
                                AppIcons.calendar,
                                size: 20,
                                color: AppColors.textMuted,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Sin tareas planificadas para ${formatShortDateEs(selected)}.',
                                  style: textTheme.bodySmall,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        StreamBuilder<List<ContainerItem>>(
                          stream: _containersStream,
                          builder: (context, containersSnap) {
                            final containerNames = {
                              for (final c in containersSnap.data ??
                                  const <ContainerItem>[])
                                c.id: c.name,
                            };
                            return Column(
                              children: [
                                for (var i = 0; i < tasks.length; i++) ...[
                                  if (i > 0) const SizedBox(height: 8),
                                  TaskTile(
                                    task: tasks[i],
                                    referenceDay: selected,
                                    containerName:
                                        containerNames[tasks[i].containerId],
                                    onToggleCompleted: () =>
                                        _toggleTask(tasks[i]),
                                    onTap: () => widget.onEditTask(tasks[i]),
                                  ),
                                ],
                              ],
                            );
                          },
                        ),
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

class _MonthlyCalendarCard extends StatelessWidget {
  const _MonthlyCalendarCard({
    required this.displayedMonth,
    required this.selectedDate,
    required this.today,
    required this.monthTasks,
    required this.onPrevMonth,
    required this.onNextMonth,
    required this.onSelectDate,
  });

  final DateTime displayedMonth;
  final DateTime selectedDate;
  final DateTime today;
  final List<Task> monthTasks;
  final VoidCallback onPrevMonth;
  final VoidCallback onNextMonth;
  final ValueChanged<DateTime> onSelectDate;

  static const _headers = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(displayedMonth.year, displayedMonth.month, 1);
    final daysInMonth = DateTime(
      displayedMonth.year,
      displayedMonth.month + 1,
      0,
    ).day;
    final leadingBlanks = firstDay.weekday - 1;
    final totalCells = ((leadingBlanks + daysInMonth + 6) ~/ 7) * 7;

    // Mapa día -> true si tiene al menos una tarea Clave (10), false si solo tiene tareas 1..9.
    final dayIndicator = <int, bool>{};
    for (final task in monthTasks) {
      final d = task.scheduledDate;
      if (d == null ||
          d.year != displayedMonth.year ||
          d.month != displayedMonth.month) {
        continue;
      }
      final currentIsKey = dayIndicator[d.day] ?? false;
      dayIndicator[d.day] = currentIsKey || task.importance == 10;
    }

    return Container(
      key: const ValueKey('plan_monthly_calendar'),
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadii.mdAll,
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                key: const ValueKey('plan_prev_month'),
                onPressed: onPrevMonth,
                tooltip: 'Mes anterior',
                icon: const Icon(
                  Icons.chevron_left,
                  color: AppColors.textPrimary,
                ),
              ),
              Expanded(
                child: Text(
                  formatMonthYearEs(displayedMonth),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                key: const ValueKey('plan_next_month'),
                onPressed: onNextMonth,
                tooltip: 'Mes siguiente',
                icon: const Icon(
                  Icons.chevron_right,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              for (final h in _headers)
                Expanded(
                  child: Text(
                    h,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          for (var row = 0; row < totalCells ~/ 7; row++)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Row(
                children: [
                  for (var col = 0; col < 7; col++)
                    Expanded(
                      child: Builder(
                        builder: (context) {
                          final cellIndex = row * 7 + col;
                          final dayNumber = cellIndex - leadingBlanks + 1;
                          if (dayNumber < 1 || dayNumber > daysInMonth) {
                            return const SizedBox(height: 40);
                          }
                          final date = DateTime(
                            displayedMonth.year,
                            displayedMonth.month,
                            dayNumber,
                          );
                          final isSelected = isSameCalendarDay(
                            date,
                            selectedDate,
                          );
                          final isToday = isSameCalendarDay(date, today);
                          final hasTask = dayIndicator.containsKey(dayNumber);
                          final hasKeyTask = dayIndicator[dayNumber] == true;

                          return InkWell(
                            key: ValueKey(
                              'plan_month_day_${formatDateOnly(date)}',
                            ),
                            borderRadius: AppRadii.smAll,
                            onTap: () => onSelectDate(date),
                            child: Container(
                              height: 40,
                              margin: const EdgeInsets.all(1),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.secondary
                                    : Colors.transparent,
                                borderRadius: AppRadii.smAll,
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.accent
                                      : (isToday
                                            ? AppColors.secondary
                                            : Colors.transparent),
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    '$dayNumber',
                                    style: TextStyle(
                                      color: isSelected
                                          ? AppColors.textPrimary
                                          : (isToday
                                                ? AppColors.accent
                                                : AppColors.textPrimary),
                                      fontSize: 13,
                                      fontWeight: isSelected || isToday
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Container(
                                    width: 5,
                                    height: 5,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: hasTask
                                          ? (hasKeyTask
                                                ? AppColors.accent
                                                : AppColors.secondary)
                                          : Colors.transparent,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _DayStripPill extends StatelessWidget {
  const _DayStripPill({
    required this.date,
    required this.selected,
    required this.isToday,
    required this.onTap,
  });

  final DateTime date;
  final bool selected;
  final bool isToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: formatLongDayEs(date),
      child: Material(
        color: selected ? AppColors.secondary : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.mdAll,
          side: BorderSide(
            color: selected ? AppColors.accent : AppColors.borderSubtle,
            width: selected ? 1.4 : 1,
          ),
        ),
        child: InkWell(
          key: ValueKey('plan_day_${formatDateOnly(date)}'),
          borderRadius: AppRadii.mdAll,
          onTap: onTap,
          child: SizedBox(
            height: 58,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  weekdayShortEs(date),
                  maxLines: 1,
                  style: TextStyle(
                    color: selected ? AppColors.accent : AppColors.textMuted,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${date.day}',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Container(
                  width: 4,
                  height: 4,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isToday ? AppColors.accent : Colors.transparent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DayLoadSummaryCard extends StatelessWidget {
  const _DayLoadSummaryCard({
    required this.date,
    required this.taskCount,
    required this.habitCount,
    required this.keyTaskCount,
  });

  final DateTime date;
  final int taskCount;
  final int habitCount;
  final int keyTaskCount;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final tasksLabel = taskCount == 1 ? '1 tarea' : '$taskCount tareas';
    final habitsLabel = habitCount == 1 ? '1 hábito' : '$habitCount hábitos';
    final keyLabel = keyTaskCount == 1 ? '1 clave' : '$keyTaskCount clave';

    return Container(
      key: const ValueKey('plan_day_summary'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadii.mdAll,
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(formatLongDayEs(date), style: textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            '$tasksLabel · $habitsLabel · $keyLabel',
            style: textTheme.bodySmall?.copyWith(
              color: keyTaskCount > 0 ? AppColors.accent : AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
