import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';

import '../data/database/app_database.dart';
import '../data/repositories/habit_repository.dart';
import '../theme/app_theme.dart';
import 'app_icons.dart';

/// Abre la hoja modal para crear, editar o desactivar un hábito.
Future<bool?> showHabitFormSheet(
  BuildContext context, {
  required AppDatabase database,
  Habit? initialHabit,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.lg)),
    ),
    builder: (context) => HabitFormSheet(
      database: database,
      initialHabit: initialHabit,
    ),
  );
}

class HabitFormSheet extends StatefulWidget {
  const HabitFormSheet({
    super.key,
    required this.database,
    this.initialHabit,
  });

  final AppDatabase database;
  final Habit? initialHabit;

  @override
  State<HabitFormSheet> createState() => _HabitFormSheetState();
}

class _HabitFormSheetState extends State<HabitFormSheet> {
  static const _dayLabels = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];

  late final HabitRepository _repo;
  late final TextEditingController _titleController;
  late String _iconKey;
  late int _frequencyMask;
  late int _targetCount;
  late bool _active;
  String? _titleError;
  bool _saving = false;

  bool get _isEditing => widget.initialHabit != null;

  @override
  void initState() {
    super.initState();
    _repo = HabitRepository(widget.database);
    final habit = widget.initialHabit;
    _titleController = TextEditingController(text: habit?.title ?? '');
    _iconKey = habit?.iconKey ?? AppIcons.check;
    _frequencyMask = habit?.frequencyMask ?? 127;
    _targetCount = habit?.targetCount ?? 1;
    _active = habit?.active ?? true;
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _toggleDayBit(int bitIndex) {
    final bit = 1 << bitIndex;
    final next = _frequencyMask ^ bit;
    // Evita dejar un hábito con 0 días seleccionados.
    if (next == 0) return;
    setState(() => _frequencyMask = next);
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _titleError = 'Escribe un nombre para el hábito');
      return;
    }
    if (_saving) return;
    setState(() => _saving = true);

    if (_isEditing) {
      await _repo.update(
        HabitsCompanion(
          id: Value(widget.initialHabit!.id),
          title: Value(title),
          iconKey: Value(_iconKey),
          frequencyMask: Value(_frequencyMask),
          targetCount: Value(_targetCount),
          active: Value(_active),
        ),
      );
    } else {
      await _repo.create(
        HabitsCompanion.insert(
          title: title,
          iconKey: Value(_iconKey),
          frequencyMask: Value(_frequencyMask),
          targetCount: Value(_targetCount),
          active: Value(_active),
        ),
      );
    }

    if (mounted) Navigator.of(context).pop(true);
  }

  Future<void> _delete() async {
    final habit = widget.initialHabit;
    if (habit == null) return;
    await _repo.delete(habit.id);
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(
                    _isEditing ? 'Editar hábito' : 'Nuevo hábito',
                    style: textTheme.titleLarge,
                  ),
                  const Spacer(),
                  if (_isEditing)
                    IconButton(
                      onPressed: _delete,
                      tooltip: 'Eliminar hábito',
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AppColors.textMuted,
                      ),
                    ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    tooltip: 'Cerrar',
                    icon: const Icon(Icons.close, color: AppColors.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                key: const ValueKey('habit_title_field'),
                controller: _titleController,
                autofocus: !_isEditing,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: 'Título',
                  hintText: 'Ej. Agua 2L, Leer 20 min…',
                  errorText: _titleError,
                  fillColor: AppColors.background,
                ),
                onChanged: (_) {
                  if (_titleError != null) setState(() => _titleError = null);
                },
              ),
              const SizedBox(height: 14),
              Text('FRECUENCIA SEMANAL', style: textTheme.labelSmall),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (var i = 0; i < 7; i++)
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: i < 6 ? 6 : 0),
                        child: _WeekdayToggle(
                          key: ValueKey('habit_day_bit_$i'),
                          label: _dayLabels[i],
                          selected: (_frequencyMask & (1 << i)) != 0,
                          onTap: () => _toggleDayBit(i),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Text('Objetivo diario', style: textTheme.bodyMedium),
                  const Spacer(),
                  IconButton(
                    key: const ValueKey('habit_target_minus'),
                    onPressed: _targetCount > 1
                        ? () => setState(() => _targetCount--)
                        : null,
                    tooltip: 'Reducir objetivo',
                    icon: const Icon(Icons.remove),
                  ),
                  Text('$_targetCount', style: textTheme.titleMedium),
                  IconButton(
                    key: const ValueKey('habit_target_plus'),
                    onPressed: () => setState(() => _targetCount++),
                    tooltip: 'Aumentar objetivo',
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text('ICONO', style: textTheme.labelSmall),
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
              if (_isEditing) ...[
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _active,
                  activeThumbColor: AppColors.accent,
                  activeTrackColor: AppColors.secondary,
                  title: Text('Hábito activo', style: textTheme.bodyMedium),
                  subtitle: Text(
                    'Si se desactiva, deja de contar en la racha diaria',
                    style: textTheme.bodySmall,
                  ),
                  onChanged: (v) => setState(() => _active = v),
                ),
              ],
              const SizedBox(height: 16),
              FilledButton(
                key: const ValueKey('save_habit_button'),
                onPressed: _saving ? null : _save,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: AppColors.background,
                  minimumSize: const Size.fromHeight(48),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadii.mdAll,
                  ),
                ),
                child: Text(
                  _isEditing ? 'Guardar cambios' : 'Crear hábito',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeekdayToggle extends StatelessWidget {
  const _WeekdayToggle({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.secondary : AppColors.background,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.smAll,
        side: BorderSide(
          color: selected ? AppColors.accent : AppColors.borderSubtle,
        ),
      ),
      child: InkWell(
        borderRadius: AppRadii.smAll,
        onTap: onTap,
        child: SizedBox(
          height: 44,
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: selected ? AppColors.textPrimary : AppColors.textMuted,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
