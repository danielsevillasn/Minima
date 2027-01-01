import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:minima_app/data/database/app_database.dart';
import 'package:minima_app/data/database/converters.dart';
import 'package:minima_app/data/repositories/container_repository.dart';
import 'package:minima_app/data/repositories/habit_repository.dart';
import 'package:minima_app/data/repositories/task_repository.dart';
import 'package:minima_app/main.dart';
import 'package:minima_app/utils/date_formatters.dart';

void main() {
  final fixedToday = DateTime(2027, 1, 1, 10, 0);

  AppDatabase createDb() {
    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);
    return db;
  }

  group('Fase 3B · Planificar calendario mensual y redirección desde Hoy', () {
    testWidgets('expands monthly calendar, navigates months, picks day and collapses', (
      tester,
    ) async {
      final db = createDb();
      final taskRepo = TaskRepository(db);

      await taskRepo.create(
        TasksCompanion.insert(
          title: 'Examen SQL',
          importance: const Value(10),
          scheduledDate: Value(DateTime(2027, 1, 15)),
        ),
      );

      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MinimaApp(database: db, nowProvider: () => fixedToday),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Planificar'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('plan_monthly_calendar')), findsNothing);

      // Desplegar calendario mensual.
      await tester.tap(find.byKey(const ValueKey('plan_calendar_toggle')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('plan_monthly_calendar')),
        findsOneWidget,
      );
      expect(find.text('Enero 2027'), findsOneWidget);

      // Cambiar a mes anterior y volver.
      await tester.tap(find.byKey(const ValueKey('plan_prev_month')));
      await tester.pumpAndSettle();
      expect(find.text('Diciembre 2026'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('plan_next_month')));
      await tester.pumpAndSettle();
      expect(find.text('Enero 2027'), findsOneWidget);

      // Tocar el día 15 y verificar que muestra la tarea de esa fecha.
      await tester.tap(find.byKey(const ValueKey('plan_month_day_2027-01-15')));
      await tester.pumpAndSettle();
      expect(find.text('Examen SQL'), findsOneWidget);
      expect(find.text('Viernes, 15 ene'), findsOneWidget);

      // Contraer de nuevo a tira semanal.
      await tester.tap(find.byKey(const ValueKey('plan_calendar_toggle')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('plan_monthly_calendar')), findsNothing);
    });

    testWidgets('empty habits prompt in Hoy navigates directly to Áreas -> Hábitos without global FAB', (
      tester,
    ) async {
      final db = createDb();
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MinimaApp(database: db, nowProvider: () => fixedToday),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('go_to_habits_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('areas_body_habits')), findsOneWidget);
      expect(find.byKey(const ValueKey('global_add_task_fab')), findsNothing);
    });
  });

  group('Fase 3B · Áreas Estudios/Proyectos y tablero Kanban', () {
    testWidgets('creates study, adds tasks, moves Kanban to Finalizado and updates % + notes', (
      tester,
    ) async {
      final db = createDb();
      final taskRepo = TaskRepository(db);
      final containerRepo = ContainerRepository(db);

      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MinimaApp(database: db, nowProvider: () => fixedToday),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Áreas'),
        ),
      );
      await tester.pumpAndSettle();

      // Crear un Estudio desde el botón interno.
      await tester.tap(find.byKey(const ValueKey('add_container_study')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('container_name_field')),
        'Bases de Datos',
      );
      await tester.tap(find.byKey(const ValueKey('save_container_button')));
      await tester.pumpAndSettle();

      expect(find.text('Bases de Datos'), findsOneWidget);
      final created = (await containerRepo.getAll(type: ContainerType.study)).single;

      // Abrir detalle del estudio.
      await tester.tap(find.byKey(ValueKey('container_card_${created.id}')));
      await tester.pumpAndSettle();
      expect(find.text('0 %'), findsOneWidget);

      // Añadir 2 tareas vinculadas al estudio.
      for (final title in ['Tema 1: Modelo ER', 'Tema 2: SQL']) {
        await tester.tap(find.byKey(const ValueKey('detail_add_task_button')));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const ValueKey('task_title_field')),
          title,
        );
        await tester.tap(find.byKey(const ValueKey('save_task_button')));
        await tester.pumpAndSettle();
      }

      final tasks = await taskRepo.getByContainer(created.id);
      expect(tasks, hasLength(2));

      // Mover primera tarea a Finalizado -> % sube a 50 % y completedAt queda registrado.
      await tester.tap(find.byKey(ValueKey('kanban_move_${tasks.first.id}_done')));
      await tester.pumpAndSettle();

      expect(find.text('50 %'), findsOneWidget);
      final moved = await taskRepo.getById(tasks.first.id);
      expect(moved!.kanbanStatus, KanbanStatus.done);
      expect(moved.completedAt, isNotNull);

      // Editar y guardar notas Markdown.
      await tester.tap(find.byKey(const ValueKey('detail_tab_notes')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('detail_notes_field')),
        '# Apuntes\n- 3FN y BCNF',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('save_container_notes_button')));
      await tester.pumpAndSettle();

      final updatedContainer = await containerRepo.getById(created.id);
      expect(updatedContainer!.notesMd, '# Apuntes\n- 3FN y BCNF');
    });
  });

  group('Fase 3B · Áreas Hábitos (gráfico 14 días y ordenación)', () {
    testWidgets('renders 14-day mini charts and toggles sort order by monthly compliance', (
      tester,
    ) async {
      final db = createDb();
      final habitRepo = HabitRepository(db);

      final highId = await habitRepo.create(
        HabitsCompanion.insert(title: 'Agua 2L'),
      );
      final lowId = await habitRepo.create(
        HabitsCompanion.insert(title: 'Meditar'),
      );

      // 10 días completados para Agua vs 2 días para Meditar.
      for (var i = 0; i < 10; i++) {
        await habitRepo.upsertLog(
          habitId: highId,
          date: addCalendarDays(fixedToday, -i),
          completedCount: 1,
        );
      }
      for (var i = 0; i < 2; i++) {
        await habitRepo.upsertLog(
          habitId: lowId,
          date: addCalendarDays(fixedToday, -i),
          completedCount: 1,
        );
      }

      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MinimaApp(database: db, nowProvider: () => fixedToday),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Áreas'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('areas_segment_habits')));
      await tester.pumpAndSettle();

      expect(find.byKey(ValueKey('habit_chart_$highId')), findsOneWidget);
      expect(find.byKey(ValueKey('habit_chart_$lowId')), findsOneWidget);

      // Por defecto: menor cumplimiento primero (Meditar arriba de Agua 2L).
      expect(
        tester.getTopLeft(find.text('Meditar')).dy,
        lessThan(tester.getTopLeft(find.text('Agua 2L')).dy),
      );

      // Invertir orden a Mayor % primero.
      await tester.tap(find.byKey(const ValueKey('habits_sort_toggle')));
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.text('Agua 2L')).dy,
        lessThan(tester.getTopLeft(find.text('Meditar')).dy),
      );
    });
  });

  group('Fase 3B · Áreas Tareas (filtros y descripción completa)', () {
    testWidgets('displays full description and filters by status, importance and area', (
      tester,
    ) async {
      final db = createDb();
      final containerRepo = ContainerRepository(db);
      final taskRepo = TaskRepository(db);

      final studyId = await containerRepo.create(
        ContainersCompanion.insert(name: 'Redes', type: ContainerType.study),
      );
      final t1 = await taskRepo.create(
        TasksCompanion.insert(
          title: 'Práctica sockets',
          description: const Value(
            'Implementar servidor TCP y pruebas de latencia con captura Wireshark.',
          ),
          importance: const Value(10),
          containerId: Value(studyId),
          kanbanStatus: const Value(KanbanStatus.inProgress),
        ),
      );
      final t2 = await taskRepo.create(
        TasksCompanion.insert(
          title: 'Comprar cable',
          importance: const Value(3),
        ),
      );
      await taskRepo.setCompleted(t2, completed: true, now: fixedToday);

      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MinimaApp(database: db, nowProvider: () => fixedToday),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Áreas'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('areas_segment_tasks')));
      await tester.pumpAndSettle();

      // Pendientes por defecto: muestra t1 con su descripción completa y estado Kanban, oculta t2 completada.
      expect(find.text('Práctica sockets'), findsOneWidget);
      expect(
        find.text(
          'Implementar servidor TCP y pruebas de latencia con captura Wireshark.',
        ),
        findsOneWidget,
      );
      expect(find.text('En proceso'), findsOneWidget);
      expect(find.text('Comprar cable'), findsNothing);

      // Filtrar por Completadas -> muestra t2 y oculta t1.
      await tester.tap(
        find.byKey(const ValueKey('tasks_filter_status_completed')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Comprar cable'), findsOneWidget);
      expect(find.text('Práctica sockets'), findsNothing);

      // Volver a Todas + Clave 10 + Área Redes -> solo t1.
      await tester.tap(find.byKey(const ValueKey('tasks_filter_status_all')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('tasks_filter_imp_key')));
      await tester.pumpAndSettle();
      final areaFilter = find.byKey(ValueKey('tasks_filter_area_$studyId'));
      await tester.ensureVisible(areaFilter);
      await tester.pumpAndSettle();
      await tester.tap(areaFilter);
      await tester.pumpAndSettle();

      expect(find.text('Práctica sockets'), findsOneWidget);
      expect(find.text('Comprar cable'), findsNothing);
      expect(t1, greaterThan(0));
    });
  });
}
