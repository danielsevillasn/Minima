import 'package:material_ui/material_ui.dart';

import '../data/database/app_database.dart';
import '../data/database/converters.dart';
import '../data/repositories/habit_repository.dart';
import '../theme/app_theme.dart';
import 'app_icons.dart';
import 'habit_timer_sheet.dart';

/// Tarjeta compacta de hábito tocable en 1 gesto para `Hoy` y `Planificar`.
class HabitCarouselCard extends StatelessWidget {
  const HabitCarouselCard({
    super.key,
    required this.habit,
    required this.completedCount,
    required this.onTap,
    this.elapsedSeconds = 0,
    this.isTimerRunning = false,
  });

  final Habit habit;
  final int completedCount;
  final int elapsedSeconds;
  final bool isTimerRunning;
  final VoidCallback onTap;

  bool get _isTimer => habit.trackingMode == HabitTrackingMode.timer;

  bool get _isCompleted => isHabitRequirementMet(
    mode: habit.trackingMode,
    targetCount: habit.targetCount,
    completedCount: completedCount,
    elapsedSeconds: elapsedSeconds,
  );

  @override
  Widget build(BuildContext context) {
    final completed = _isCompleted;
    final partial =
        !completed && (_isTimer ? elapsedSeconds > 0 : completedCount > 0);

    final String progressLabel;
    if (_isTimer) {
      progressLabel = isTimerRunning
          ? 'En curso'
          : formatTimerProgressShort(elapsedSeconds, habit.targetCount);
    } else if (habit.targetCount > 1) {
      progressLabel = '$completedCount/${habit.targetCount}';
    } else {
      progressLabel = completed ? 'Listo' : 'Pendiente';
    }

    return Semantics(
      button: true,
      checked: completed,
      label: '${habit.title}, $progressLabel',
      child: Material(
        color: completed ? AppColors.secondary : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.mdAll,
          side: BorderSide(
            color: completed || isTimerRunning
                ? AppColors.accent
                : (partial ? AppColors.secondary : AppColors.borderSubtle),
            width: completed || isTimerRunning ? 1.4 : 1,
          ),
        ),
        child: InkWell(
          key: ValueKey('habit_card_${habit.id}'),
          borderRadius: AppRadii.mdAll,
          onTap: onTap,
          child: SizedBox(
            width: 92,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppIcon(
                    habit.iconKey,
                    size: 22,
                    color: completed || isTimerRunning
                        ? AppColors.accent
                        : AppColors.textPrimary,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    habit.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    progressLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: completed || partial || isTimerRunning
                          ? AppColors.accent
                          : AppColors.textMuted,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Alterna o incrementa en 1 toque el registro diario de un hábito contador.
Future<void> toggleOrIncrementHabit(
  HabitRepository repo, {
  required Habit habit,
  required DateTime date,
  required int currentCount,
}) async {
  final next = currentCount >= habit.targetCount ? 0 : currentCount + 1;
  await repo.upsertLog(habitId: habit.id, date: date, completedCount: next);
}
