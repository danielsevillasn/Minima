import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Nivel semántico derivado de la escala de importancia `1..10`.
enum ImportanceTier { key, important, low }

/// Insignia reutilizable de importancia según la escala `1..10` de Mínima.
///
/// - `10`: Clave (sólido `#5DD62C`, texto `#0F0F0F` en negrita).
/// - `6..9`: Importante (`#337418`, texto `#F8F8F8`).
/// - `1..5`: Leve (`#0F0F0F`, borde sutil, texto `#F8F8F8` atenuado).
class ImportanceBadge extends StatelessWidget {
  const ImportanceBadge({
    super.key,
    required this.importance,
    this.showTierLabel = true,
  }) : assert(importance >= 1 && importance <= 10);

  final int importance;
  final bool showTierLabel;

  static ImportanceTier tierOf(int importance) {
    if (importance >= 10) return ImportanceTier.key;
    if (importance >= 6) return ImportanceTier.important;
    return ImportanceTier.low;
  }

  /// Borde izquierdo fino `#5DD62C` reservado a tareas nivel 10.
  static Color? cardLeftAccent(int importance) =>
      importance >= 10 ? AppColors.accent : null;

  @override
  Widget build(BuildContext context) {
    final tier = tierOf(importance);
    final (bg, fg, border, shortLabel, semanticLabel) = switch (tier) {
      ImportanceTier.key => (
        AppColors.accent,
        AppColors.background,
        null,
        'CLAVE',
        'Clave',
      ),
      ImportanceTier.important => (
        AppColors.secondary,
        AppColors.textPrimary,
        null,
        'IMP',
        'Importante',
      ),
      ImportanceTier.low => (
        AppColors.background,
        AppColors.textMuted,
        AppColors.borderSubtle,
        'LEVE',
        'Leve',
      ),
    };

    return Semantics(
      label: 'Importancia $importance, $semanticLabel',
      child: Container(
        constraints: const BoxConstraints(minWidth: 44),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: AppRadii.smAll,
          border: border != null ? Border.all(color: border) : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$importance',
              style: TextStyle(
                color: fg,
                fontSize: 13,
                height: 1.1,
                fontWeight: tier == ImportanceTier.key
                    ? FontWeight.w800
                    : FontWeight.w700,
              ),
            ),
            if (showTierLabel)
              Text(
                shortLabel,
                style: TextStyle(
                  color: fg,
                  fontSize: 9,
                  height: 1.15,
                  letterSpacing: 0.4,
                  fontWeight: tier == ImportanceTier.key
                      ? FontWeight.w800
                      : FontWeight.w600,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
