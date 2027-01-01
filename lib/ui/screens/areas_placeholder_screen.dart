import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../../widgets/app_icons.dart';

/// Placeholder limpio de `Áreas` para Fase 3A (los 4 módulos se implementan en Fase 3B).
class AreasPlaceholderScreen extends StatelessWidget {
  const AreasPlaceholderScreen({super.key});

  static const _modules = [
    (AppIcons.graduation, 'Estudios', 'Asignaturas, exámenes, notas y Kanban'),
    (AppIcons.rocket, 'Proyectos', 'Fases, avance automático y exportación .md'),
    (AppIcons.streak, 'Hábitos', 'Tendencia 7–14 días y % mensual'),
    (AppIcons.task, 'Tareas', 'Vista global filtrable con descripciones'),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
        children: [
          Text('Áreas', style: textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(
            'Módulos independientes · próximos en Fase 3B',
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: 18),
          for (var i = 0; i < _modules.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppRadii.mdAll,
                border: Border.all(color: AppColors.borderSubtle),
              ),
              child: Row(
                children: [
                  AppIcon(_modules[i].$1, size: 22, color: AppColors.accent),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_modules[i].$2, style: textTheme.titleMedium),
                        const SizedBox(height: 2),
                        Text(_modules[i].$3, style: textTheme.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
