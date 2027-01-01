import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_icons.dart';

/// Indicador compacto de racha de disciplina para cabeceras y resúmenes.
class StreakIndicator extends StatelessWidget {
  const StreakIndicator({
    super.key,
    required this.days,
    this.disciplinePercent,
  }) : assert(days >= 0);

  final int days;
  final int? disciplinePercent;

  @override
  Widget build(BuildContext context) {
    final active = days > 0;
    final label = days == 1 ? '1 día' : '$days días';
    final detail = disciplinePercent != null ? ' · $disciplinePercent %' : '';

    return Semantics(
      label: 'Racha de disciplina: $label$detail',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadii.pillAll,
          border: Border.all(
            color: active ? AppColors.secondary : AppColors.borderSubtle,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIcon(
              AppIcons.streak,
              size: 15,
              color: active ? AppColors.accent : AppColors.textMuted,
            ),
            const SizedBox(width: 6),
            Text(
              '$label$detail',
              style: TextStyle(
                color: active ? AppColors.textPrimary : AppColors.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
