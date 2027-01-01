import 'package:material_ui/material_ui.dart';

import '../data/database/converters.dart';
import '../domain/services/streak_service.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatters.dart';
import 'app_icons.dart';

/// Abre la hoja modal con detalle interactivo de racha y cuadrícula de 30 días.
Future<void> showStreakDetailSheet(
  BuildContext context, {
  required StreakSummary summary,
  required double threshold,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.lg)),
    ),
    builder: (context) => StreakDetailSheet(
      summary: summary,
      threshold: threshold,
    ),
  );
}

class StreakDetailSheet extends StatefulWidget {
  const StreakDetailSheet({
    super.key,
    required this.summary,
    required this.threshold,
  });

  final StreakSummary summary;
  final double threshold;

  @override
  State<StreakDetailSheet> createState() => _StreakDetailSheetState();
}

class _StreakDetailSheetState extends State<StreakDetailSheet> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.summary.last30Days.length - 1;
  }

  String _statusLabel(DayStreakStatus status) => switch (status) {
    DayStreakStatus.met => 'Cumplido',
    DayStreakStatus.missed => 'Fallado',
    DayStreakStatus.rest => 'Descanso',
    DayStreakStatus.pending => 'En curso',
  };

  String _reasonText(DayDisciplineResult day) {
    final pctRequired = (widget.threshold * 100).round();
    if (day.status == DayStreakStatus.rest) {
      return 'Sin hábitos programados ni tareas clave. No penaliza.';
    }
    if (day.status == DayStreakStatus.met) {
      return 'Cumplió el objetivo diario (>= $pctRequired % hábitos y 100 % tareas clave).';
    }
    final reasons = <String>[];
    if (day.scheduledHabits > 0 && day.habitRate + 1e-9 < widget.threshold) {
      reasons.add('hábitos por debajo del $pctRequired %');
    }
    if (day.keyTasksCompleted < day.keyTasksTotal) {
      final missing = day.keyTasksTotal - day.keyTasksCompleted;
      reasons.add('$missing tarea(s) clave sin completar');
    }
    if (reasons.isEmpty) return 'Día aún en curso.';
    final prefix = day.status == DayStreakStatus.pending ? 'Pendiente: ' : 'Falló por ';
    return '$prefix${reasons.join(' y ')}.';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final days = widget.summary.last30Days;
    final selected = days[_selectedIndex];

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
                  const AppIcon(
                    AppIcons.streak,
                    size: 20,
                    color: AppColors.accent,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Racha de disciplina',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: 'Cerrar',
                    icon: const Icon(Icons.close, color: AppColors.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _StatTile(
                      label: 'Actual',
                      value: '${widget.summary.currentStreak} d',
                      accent: widget.summary.currentStreak > 0,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _StatTile(
                      label: 'Mejor',
                      value: '${widget.summary.bestStreak} d',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _StatTile(
                      label: 'Margen',
                      value:
                          '${widget.summary.consecutiveMisses}/${StreakService.maxConsecutiveMisses}',
                      accent: widget.summary.consecutiveMisses == 0,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'La racha solo se reinicia tras más de 2 días seguidos fallados.',
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: 14),
              Text('ÚLTIMOS 30 DÍAS', style: textTheme.labelSmall),
              const SizedBox(height: 8),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: days.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 10,
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 6,
                ),
                itemBuilder: (context, index) {
                  final item = days[index];
                  final isSelected = index == _selectedIndex;
                  final (bg, fg, border) = switch (item.status) {
                    DayStreakStatus.met => (
                      AppColors.accent,
                      AppColors.background,
                      AppColors.accent,
                    ),
                    DayStreakStatus.pending => (
                      AppColors.secondary,
                      AppColors.textPrimary,
                      AppColors.accent,
                    ),
                    DayStreakStatus.missed => (
                      AppColors.background,
                      AppColors.textMuted,
                      AppColors.borderStrong,
                    ),
                    DayStreakStatus.rest => (
                      AppColors.surface,
                      AppColors.textMuted,
                      AppColors.borderSubtle,
                    ),
                  };

                  return InkWell(
                    key: ValueKey('streak_day_${formatDateOnly(item.date)}'),
                    borderRadius: AppRadii.smAll,
                    onTap: () => setState(() => _selectedIndex = index),
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: AppRadii.smAll,
                        border: Border.all(
                          color: isSelected ? AppColors.textPrimary : border,
                          width: isSelected ? 1.8 : 1,
                        ),
                      ),
                      child: Text(
                        '${item.date.day}',
                        style: TextStyle(
                          color: fg,
                          fontSize: 11,
                          fontWeight: isSelected || item.status == DayStreakStatus.met
                              ? FontWeight.w800
                              : FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),
              Container(
                key: const ValueKey('streak_selected_day_detail'),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: AppRadii.mdAll,
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            formatLongDayEs(selected.date),
                            style: textTheme.titleMedium,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: selected.status == DayStreakStatus.met
                                ? AppColors.accent
                                : (selected.status == DayStreakStatus.pending
                                      ? AppColors.secondary
                                      : AppColors.surface),
                            borderRadius: AppRadii.pillAll,
                          ),
                          child: Text(
                            _statusLabel(selected.status),
                            style: TextStyle(
                              color: selected.status == DayStreakStatus.met
                                  ? AppColors.background
                                  : AppColors.textPrimary,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Hábitos: ${selected.completedHabits}/${selected.scheduledHabits}'
                      '${selected.scheduledHabits > 0 ? ' (${(selected.habitRate * 100).round()} %)' : ''}'
                      ' · Tareas clave: ${selected.keyTasksCompleted}/${selected.keyTasksTotal}',
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(_reasonText(selected), style: textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    this.accent = false,
  });

  final String label;
  final String value;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: AppRadii.mdAll,
        border: Border.all(
          color: accent ? AppColors.secondary : AppColors.borderSubtle,
        ),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: accent ? AppColors.accent : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }
}
