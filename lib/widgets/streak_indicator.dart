import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_icons.dart';

/// Indicador compacto de racha de disciplina para cabeceras y resúmenes.
class StreakIndicator extends StatelessWidget {
  const StreakIndicator({
    super.key,
    required this.days,
    this.disciplinePercent,
    this.onTap,
  }) : assert(days >= 0);

  final int days;
  final int? disciplinePercent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final active = days > 0;
    final label = days == 1 ? '1 día' : '$days días';
    final detail = disciplinePercent != null ? ' · $disciplinePercent %' : '';

    return Semantics(
      button: onTap != null,
      label: 'Racha de disciplina: $label$detail',
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.pillAll,
          side: BorderSide(
            color: active ? AppColors.secondary : AppColors.borderSubtle,
          ),
        ),
        child: InkWell(
          key: const ValueKey('streak_indicator_button'),
          borderRadius: AppRadii.pillAll,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppIcon(
                  AppIcons.streak,
                  size: 15,
                  color: active ? AppColors.accent : AppColors.textMuted,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    '$label$detail',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: active ? AppColors.textPrimary : AppColors.textMuted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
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
