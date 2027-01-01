import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';

import '../data/database/app_database.dart';
import '../data/repositories/habit_repository.dart';
import '../theme/app_theme.dart';
import 'app_icons.dart';

/// Tarjeta compacta de hábito tocable en 1 gesto para `Hoy` y `Planificar`.
class HabitCarouselCard extends StatelessWidget {
  const HabitCarouselCard({
    super.key,
    required this.habit,
    required this.completedCount,
    required this.onTap,
  });

  final Habit habit;
  final int completedCount;
  final VoidCallback onTap;

  bool get _isCompleted => completedCount >= habit.targetCount;

  @override
  Widget build(BuildContext context) {
    final completed = _isCompleted;
    final partial = !completed && completedCount > 0;
    final progressLabel = habit.targetCount > 1
        ? '$completedCount/${habit.targetCount}'
        : (completed ? 'Listo' : 'Pendiente');

    return Semantics(
      button: true,
      checked: completed,
      label: '${habit.title}, $progressLabel',
      child: Material(
        color: completed ? AppColors.secondary : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.mdAll,
          side: BorderSide(
            color: completed
                ? AppColors.accent
                : (partial ? AppColors.secondary : AppColors.borderSubtle),
            width: completed ? 1.4 : 1,
          ),
        ),
        child: InkWell(
          key: ValueKey('habit_card_${habit.id}'),
          borderRadius: AppRadii.mdAll,
          onTap: onTap,
          child: SizedBox(
            width: 88,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppIcon(
                    habit.iconKey,
                    size: 22,
                    color: completed ? AppColors.accent : AppColors.textPrimary,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    habit.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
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
                      color: completed || partial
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

/// Alterna o incrementa en 1 toque el registro diario de un hábito.
Future<void> toggleOrIncrementHabit(
  HabitRepository repo, {
  required Habit habit,
  required DateTime date,
  required int currentCount,
}) async {
  final next = currentCount >= habit.targetCount ? 0 : currentCount + 1;
  await repo.upsertLog(habitId: habit.id, date: date, completedCount: next);
}

/// Hoja rápida para crear un hábito diario desde `Hoy` cuando aún no existe ninguno.
Future<bool?> showQuickHabitSheet(
  BuildContext context, {
  required HabitRepository habitRepository,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.lg)),
    ),
    builder: (context) => _QuickHabitSheet(habitRepository: habitRepository),
  );
}

class _QuickHabitSheet extends StatefulWidget {
  const _QuickHabitSheet({required this.habitRepository});

  final HabitRepository habitRepository;

  @override
  State<_QuickHabitSheet> createState() => _QuickHabitSheetState();
}

class _QuickHabitSheetState extends State<_QuickHabitSheet> {
  final _titleController = TextEditingController();
  String _iconKey = AppIcons.check;
  int _targetCount = 1;
  String? _error;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _error = 'Escribe un nombre para el hábito');
      return;
    }
    await widget.habitRepository.create(
      HabitsCompanion.insert(
        title: title,
        iconKey: Value(_iconKey),
        targetCount: Value(_targetCount),
      ),
    );
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Nuevo hábito diario', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            TextField(
              controller: _titleController,
              autofocus: true,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
              decoration: InputDecoration(
                hintText: 'Ej. Agua 2L, Leer 20 min…',
                errorText: _error,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  'Objetivo diario',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const Spacer(),
                IconButton(
                  onPressed: _targetCount > 1
                      ? () => setState(() => _targetCount--)
                      : null,
                  icon: const Icon(Icons.remove),
                  tooltip: 'Reducir objetivo',
                ),
                Text(
                  '$_targetCount',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                IconButton(
                  onPressed: () => setState(() => _targetCount++),
                  icon: const Icon(Icons.add),
                  tooltip: 'Aumentar objetivo',
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: AppIcons.allKeys.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final key = AppIcons.allKeys[index];
                  final selected = key == _iconKey;
                  return InkWell(
                    borderRadius: AppRadii.smAll,
                    onTap: () => setState(() => _iconKey = key),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.secondary
                            : AppColors.background,
                        borderRadius: AppRadii.smAll,
                        border: Border.all(
                          color: selected
                              ? AppColors.accent
                              : AppColors.borderSubtle,
                        ),
                      ),
                      child: Center(
                        child: AppIcon(
                          key,
                          size: 20,
                          color: selected
                              ? AppColors.accent
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _save,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: AppColors.background,
                minimumSize: const Size.fromHeight(48),
                shape: const RoundedRectangleBorder(
                  borderRadius: AppRadii.mdAll,
                ),
              ),
              child: const Text('Crear hábito'),
            ),
          ],
        ),
      ),
    );
  }
}
