import 'package:material_ui/material_ui.dart';

import '../data/database/app_database.dart';
import '../data/database/converters.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_icons.dart';
import '../widgets/minima_logo.dart';
import '../widgets/task_form_sheet.dart';
import 'screens/areas_screen.dart';
import 'screens/plan_screen.dart';
import 'screens/today_screen.dart';

/// Shell de navegación adaptable de 3 pestañas (`Hoy`, `Áreas`, `Planificar`).
///
/// Usa barra inferior fija en móvil (`width < 800`) y `NavigationRail` en
/// pantallas anchas (`width >= 800`). El FAB `+` solo se muestra en `Hoy` y `Planificar`.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.database,
    required this.notifications,
    this.nowProvider = DateTime.now,
  });

  final AppDatabase database;
  final NotificationService notifications;
  final DateTime Function() nowProvider;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;
  AreasModule _areasModule = AreasModule.studies;
  late DateTime _plannedDate;

  static const _destinations = [
    (label: 'Hoy', iconKey: AppIcons.streak),
    (label: 'Áreas', iconKey: AppIcons.folder),
    (label: 'Planificar', iconKey: AppIcons.calendar),
  ];

  @override
  void initState() {
    super.initState();
    _plannedDate = normalizeDate(widget.nowProvider());
  }

  bool get _showGlobalFab => _selectedIndex == 0 || _selectedIndex == 2;

  void _openHabitsModule() {
    setState(() {
      _areasModule = AreasModule.habits;
      _selectedIndex = 1;
    });
  }

  Future<void> _openCreateTask() {
    final initialDate = _selectedIndex == 2
        ? _plannedDate
        : normalizeDate(widget.nowProvider());
    return showTaskFormSheet(
      context,
      database: widget.database,
      initialDate: initialDate,
      notifications: widget.notifications,
    );
  }

  Future<void> _openEditTask(Task task) {
    return showTaskFormSheet(
      context,
      database: widget.database,
      initialTask: task,
      notifications: widget.notifications,
    );
  }

  Widget _buildBody() {
    return IndexedStack(
      index: _selectedIndex,
      children: [
        TodayScreen(
          database: widget.database,
          notifications: widget.notifications,
          nowProvider: widget.nowProvider,
          onEditTask: _openEditTask,
          onGoToHabits: _openHabitsModule,
        ),
        AreasScreen(
          database: widget.database,
          notifications: widget.notifications,
          selectedModule: _areasModule,
          onModuleChanged: (module) => setState(() => _areasModule = module),
          nowProvider: widget.nowProvider,
        ),
        PlanScreen(
          database: widget.database,
          notifications: widget.notifications,
          selectedDate: _plannedDate,
          onDateChanged: (date) =>
              setState(() => _plannedDate = normalizeDate(date)),
          nowProvider: widget.nowProvider,
          onEditTask: _openEditTask,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final useRail = constraints.maxWidth >= 800;

        final fab = _showGlobalFab
            ? FloatingActionButton(
                key: const ValueKey('global_add_task_fab'),
                onPressed: _openCreateTask,
                tooltip: 'Nueva tarea',
                backgroundColor: AppColors.accent,
                foregroundColor: AppColors.background,
                child: const Icon(Icons.add, size: 26),
              )
            : null;

        if (useRail) {
          return Scaffold(
            floatingActionButton: fab,
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (i) =>
                      setState(() => _selectedIndex = i),
                  labelType: NavigationRailLabelType.all,
                  leading: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: MinimaLogo(size: 32),
                  ),
                  destinations: [
                    for (final item in _destinations)
                      NavigationRailDestination(
                        icon: AppIcon(
                          item.iconKey,
                          size: 22,
                          color: AppColors.textMuted,
                        ),
                        selectedIcon: AppIcon(
                          item.iconKey,
                          size: 22,
                          color: AppColors.accent,
                        ),
                        label: Text(item.label),
                      ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: _buildBody()),
              ],
            ),
          );
        }

        return Scaffold(
          floatingActionButton: fab,
          body: _buildBody(),
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.borderSubtle)),
            ),
            child: NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (i) => setState(() => _selectedIndex = i),
              destinations: [
                for (final item in _destinations)
                  NavigationDestination(
                    icon: AppIcon(
                      item.iconKey,
                      size: 22,
                      color: AppColors.textMuted,
                    ),
                    selectedIcon: AppIcon(
                      item.iconKey,
                      size: 22,
                      color: AppColors.accent,
                    ),
                    label: item.label,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
