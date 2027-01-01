import 'package:material_ui/material_ui.dart';

import '../../../data/database/app_database.dart';
import '../../../data/database/converters.dart';
import '../../../data/repositories/habit_repository.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/date_formatters.dart';
import '../../../widgets/app_icons.dart';
import '../../../widgets/habit_form_sheet.dart';
import '../../../widgets/habit_timer_sheet.dart';

enum HabitBarState { completed, partial, missed, unscheduled }

class HabitBarSample {
  const HabitBarSample({required this.state, required this.fillRatio});

  final HabitBarState state;
  final double fillRatio;
}

class _HabitPerformance {
  const _HabitPerformance({
    required this.habit,
    required this.monthlyPercent,
    required this.todayElapsedSeconds,
    required this.last14Days,
  });

  final Habit habit;
  final int monthlyPercent;
  final int todayElapsedSeconds;
  final List<HabitBarSample> last14Days;
}

/// Módulo `Áreas -> Hábitos` con mini gráfico de 14 días, % mensual y soporte cronómetro.
class HabitsTab extends StatefulWidget {
  const HabitsTab({
    super.key,
    required this.database,
    required this.nowProvider,
  });

  final AppDatabase database;
  final DateTime Function() nowProvider;

  @override
  State<HabitsTab> createState() => _HabitsTabState();
}

class _HabitsTabState extends State<HabitsTab> {
  late final HabitRepository _habitRepo;
  late final Stream<List<Habit>> _habitsStream;
  late final Stream<List<HabitLog>> _logsStream;
  late final DateTime _today;

  bool _lowestFirst = true;

  @override
  void initState() {
    super.initState();
    _habitRepo = HabitRepository(widget.database);
    _today = normalizeDate(widget.nowProvider());
    _habitsStream = _habitRepo.watchAll(activeOnly: false);
    _logsStream = _habitRepo.watchLogsInRange(
      addCalendarDays(_today, -29),
      _today,
    );
  }

  _HabitPerformance _computePerformance(
    Habit habit,
    Map<DateTime, HabitLog> logsByDay,
  ) {
    var scheduled30 = 0;
    var completed30 = 0;
    for (var offset = -29; offset <= 0; offset++) {
      final day = addCalendarDays(_today, offset);
      if (!isHabitScheduledOn(habit.frequencyMask, day)) continue;
      scheduled30++;
      final log = logsByDay[day];
      if (isHabitRequirementMet(
        mode: habit.trackingMode,
        targetCount: habit.targetCount,
        completedCount: log?.completedCount ?? 0,
        elapsedSeconds: log?.elapsedSeconds ?? 0,
      )) {
        completed30++;
      }
    }
    final monthlyPercent = scheduled30 == 0
        ? 0
        : ((completed30 / scheduled30) * 100).round();

    final last14 = <HabitBarSample>[];
    for (var offset = -13; offset <= 0; offset++) {
      final day = addCalendarDays(_today, offset);
      if (!isHabitScheduledOn(habit.frequencyMask, day)) {
        last14.add(
          const HabitBarSample(state: HabitBarState.unscheduled, fillRatio: 0),
        );
        continue;
      }
      final log = logsByDay[day];
      final ratio = habitProgressRatio(
        mode: habit.trackingMode,
        targetCount: habit.targetCount,
        completedCount: log?.completedCount ?? 0,
        elapsedSeconds: log?.elapsedSeconds ?? 0,
      );
      if (ratio >= 1.0) {
        last14.add(
          const HabitBarSample(state: HabitBarState.completed, fillRatio: 1),
        );
      } else if (ratio > 0) {
        last14.add(
          HabitBarSample(
            state: HabitBarState.partial,
            fillRatio: ratio.clamp(0.25, 0.95),
          ),
        );
      } else {
        last14.add(
          const HabitBarSample(state: HabitBarState.missed, fillRatio: 0.2),
        );
      }
    }

    return _HabitPerformance(
      habit: habit,
      monthlyPercent: monthlyPercent,
      todayElapsedSeconds: logsByDay[_today]?.elapsedSeconds ?? 0,
      last14Days: last14,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return StreamBuilder<List<Habit>>(
      stream: _habitsStream,
      builder: (context, habitsSnap) {
        final habits = habitsSnap.data ?? const <Habit>[];

        return StreamBuilder<List<HabitLog>>(
          stream: _logsStream,
          builder: (context, logsSnap) {
            final logsByHabit = <int, Map<DateTime, HabitLog>>{};
            for (final log in logsSnap.data ?? const <HabitLog>[]) {
              (logsByHabit[log.habitId] ??= {})[normalizeDate(log.logDate)] =
                  log;
            }

            final performances = [
              for (final h in habits)
                _computePerformance(h, logsByHabit[h.id] ?? const {}),
            ];

            performances.sort((a, b) {
              if (a.habit.active != b.habit.active) {
                return a.habit.active ? -1 : 1;
              }
              final cmp = a.monthlyPercent.compareTo(b.monthlyPercent);
              if (cmp != 0) return _lowestFirst ? cmp : -cmp;
              return a.habit.id.compareTo(b.habit.id);
            });

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Hábitos (${habits.length})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleLarge,
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      key: const ValueKey('habits_sort_toggle'),
                      onPressed: () =>
                          setState(() => _lowestFirst = !_lowestFirst),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        side: const BorderSide(color: AppColors.borderSubtle),
                        minimumSize: const Size(48, 40),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppRadii.mdAll,
                        ),
                      ),
                      child: Text(
                        _lowestFirst ? 'Menor %' : 'Mayor %',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      key: const ValueKey('add_habit_button'),
                      onPressed: () => showHabitFormSheet(
                        context,
                        database: widget.database,
                      ),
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
                if (performances.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: AppRadii.mdAll,
                      border: Border.all(color: AppColors.borderSubtle),
                    ),
                    child: Row(
                      children: [
                        const AppIcon(
                          AppIcons.streak,
                          size: 20,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Sin hábitos creados. Crea el primero para medir tu tendencia de 14 días y % mensual.',
                            style: textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  for (var i = 0; i < performances.length; i++) ...[
                    if (i > 0) const SizedBox(height: 10),
                    _HabitPerformanceCard(
                      performance: performances[i],
                      onTap: () => showHabitFormSheet(
                        context,
                        database: widget.database,
                        initialHabit: performances[i].habit,
                      ),
                      onOpenTimer:
                          performances[i].habit.trackingMode ==
                              HabitTrackingMode.timer
                          ? () => showHabitTimerSheet(
                              context,
                              database: widget.database,
                              habit: performances[i].habit,
                              date: _today,
                              nowProvider: widget.nowProvider,
                            )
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

class _HabitPerformanceCard extends StatelessWidget {
  const _HabitPerformanceCard({
    required this.performance,
    required this.onTap,
    this.onOpenTimer,
  });

  final _HabitPerformance performance;
  final VoidCallback onTap;
  final VoidCallback? onOpenTimer;

  @override
  Widget build(BuildContext context) {
    final habit = performance.habit;
    final pct = performance.monthlyPercent;
    final textTheme = Theme.of(context).textTheme;
    final freq = formatFrequencyMaskEs(habit.frequencyMask);
    final isTimer = habit.trackingMode == HabitTrackingMode.timer;

    final String subtitle;
    if (isTimer) {
      subtitle =
          '$freq · Hoy ${formatTimerProgressShort(performance.todayElapsedSeconds, habit.targetCount)}';
    } else if (habit.targetCount > 1) {
      subtitle = '$freq · Objetivo ${habit.targetCount}/día';
    } else {
      subtitle = freq;
    }

    return Opacity(
      opacity: habit.active ? 1.0 : 0.55,
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.mdAll,
          side: const BorderSide(color: AppColors.borderSubtle),
        ),
        child: InkWell(
          key: ValueKey('habit_perf_card_${habit.id}'),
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
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: AppRadii.smAll,
                        border: Border.all(color: AppColors.borderSubtle),
                      ),
                      child: Center(
                        child: AppIcon(
                          habit.iconKey,
                          size: 19,
                          color: pct >= 80
                              ? AppColors.accent
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            habit.active
                                ? habit.title
                                : '${habit.title} (inactivo)',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    if (onOpenTimer != null) ...[
                      const SizedBox(width: 6),
                      IconButton(
                        key: ValueKey('habit_open_timer_${habit.id}'),
                        onPressed: onOpenTimer,
                        tooltip: 'Abrir cronómetro',
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.background,
                          side: const BorderSide(color: AppColors.secondary),
                        ),
                        icon: const AppIcon(
                          AppIcons.clock,
                          size: 18,
                          color: AppColors.accent,
                        ),
                      ),
                    ],
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '$pct %',
                          style: textTheme.titleMedium?.copyWith(
                            color: pct >= 80
                                ? AppColors.accent
                                : AppColors.textPrimary,
                          ),
                        ),
                        Text('30 días', style: textTheme.labelSmall),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 30,
                  width: double.infinity,
                  child: CustomPaint(
                    key: ValueKey('habit_chart_${habit.id}'),
                    painter: HabitMiniChartPainter(performance.last14Days),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Hace 14 días', style: textTheme.labelSmall),
                    Text('Hoy', style: textTheme.labelSmall),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Gráfico compacto de barras de 14 días sin dependencias externas.
class HabitMiniChartPainter extends CustomPainter {
  HabitMiniChartPainter(this.samples);

  final List<HabitBarSample> samples;

  @override
  void paint(Canvas canvas, Size size) {
    if (samples.isEmpty || size.width <= 0 || size.height <= 0) return;

    const gap = 4.0;
    final count = samples.length;
    final barWidth = ((size.width - gap * (count - 1)) / count).clamp(
      2.0,
      double.infinity,
    );

    final completedPaint = Paint()..color = AppColors.accent;
    final partialPaint = Paint()..color = AppColors.secondary;
    final missedFillPaint = Paint()..color = AppColors.background;
    final missedStrokePaint = Paint()
      ..color = AppColors.borderSubtle
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final unscheduledPaint = Paint()..color = AppColors.borderSubtle;

    for (var i = 0; i < count; i++) {
      final sample = samples[i];
      final x = i * (barWidth + gap);

      switch (sample.state) {
        case HabitBarState.completed:
          final rect = RRect.fromRectAndRadius(
            Rect.fromLTWH(x, 0, barWidth, size.height),
            const Radius.circular(3),
          );
          canvas.drawRRect(rect, completedPaint);
        case HabitBarState.partial:
          final h = (size.height * sample.fillRatio).clamp(6.0, size.height);
          final rect = RRect.fromRectAndRadius(
            Rect.fromLTWH(x, size.height - h, barWidth, h),
            const Radius.circular(3),
          );
          canvas.drawRRect(rect, partialPaint);
        case HabitBarState.missed:
          final h = (size.height * 0.35).clamp(6.0, size.height);
          final rect = RRect.fromRectAndRadius(
            Rect.fromLTWH(x, size.height - h, barWidth, h),
            const Radius.circular(3),
          );
          canvas.drawRRect(rect, missedFillPaint);
          canvas.drawRRect(rect, missedStrokePaint);
        case HabitBarState.unscheduled:
          final rect = RRect.fromRectAndRadius(
            Rect.fromLTWH(x, size.height - 3, barWidth, 3),
            const Radius.circular(1.5),
          );
          canvas.drawRRect(rect, unscheduledPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant HabitMiniChartPainter oldDelegate) =>
      oldDelegate.samples != samples;
}
