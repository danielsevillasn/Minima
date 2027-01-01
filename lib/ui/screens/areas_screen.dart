import 'package:material_ui/material_ui.dart';

import '../../data/database/app_database.dart';
import '../../data/database/converters.dart';
import '../../services/notification_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_icons.dart';
import 'areas/containers_tab.dart';
import 'areas/habits_tab.dart';
import 'areas/tasks_tab.dart';

/// Módulos independientes dentro de la pestaña `Áreas`.
enum AreasModule { studies, projects, habits, tasks }

/// Pantalla `Áreas` con barra segmentada superior para los 4 módulos independientes.
///
/// Sin FAB `+` global: cada módulo gestiona su propia creación interna.
class AreasScreen extends StatelessWidget {
  const AreasScreen({
    super.key,
    required this.database,
    required this.notifications,
    required this.selectedModule,
    required this.onModuleChanged,
    required this.nowProvider,
  });

  final AppDatabase database;
  final NotificationService notifications;
  final AreasModule selectedModule;
  final ValueChanged<AreasModule> onModuleChanged;
  final DateTime Function() nowProvider;

  static const _segments = [
    (module: AreasModule.studies, label: 'Estudios', iconKey: AppIcons.graduation),
    (module: AreasModule.projects, label: 'Proyectos', iconKey: AppIcons.rocket),
    (module: AreasModule.habits, label: 'Hábitos', iconKey: AppIcons.streak),
    (module: AreasModule.tasks, label: 'Tareas', iconKey: AppIcons.task),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Text('Áreas', style: textTheme.headlineSmall),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppRadii.mdAll,
                border: Border.all(color: AppColors.borderSubtle),
              ),
              child: Row(
                children: [
                  for (final seg in _segments)
                    Expanded(
                      child: _ModuleSegmentButton(
                        key: ValueKey('areas_segment_${seg.module.name}'),
                        label: seg.label,
                        iconKey: seg.iconKey,
                        selected: selectedModule == seg.module,
                        onTap: () => onModuleChanged(seg.module),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: switch (selectedModule) {
              AreasModule.studies => ContainersTab(
                key: const ValueKey('areas_body_studies'),
                database: database,
                notifications: notifications,
                type: ContainerType.study,
                nowProvider: nowProvider,
              ),
              AreasModule.projects => ContainersTab(
                key: const ValueKey('areas_body_projects'),
                database: database,
                notifications: notifications,
                type: ContainerType.project,
                nowProvider: nowProvider,
              ),
              AreasModule.habits => HabitsTab(
                key: const ValueKey('areas_body_habits'),
                database: database,
                nowProvider: nowProvider,
              ),
              AreasModule.tasks => TasksTab(
                key: const ValueKey('areas_body_tasks'),
                database: database,
                notifications: notifications,
                nowProvider: nowProvider,
              ),
            },
          ),
        ],
      ),
    );
  }
}

class _ModuleSegmentButton extends StatelessWidget {
  const _ModuleSegmentButton({
    super.key,
    required this.label,
    required this.iconKey,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String iconKey;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        borderRadius: AppRadii.smAll,
        onTap: onTap,
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: selected ? AppColors.secondary : Colors.transparent,
            borderRadius: AppRadii.smAll,
            border: selected ? Border.all(color: AppColors.accent) : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppIcon(
                iconKey,
                size: 16,
                color: selected ? AppColors.accent : AppColors.textMuted,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? AppColors.textPrimary : AppColors.textMuted,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
