import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:minima_app/data/database/app_database.dart';
import 'package:minima_app/data/repositories/habit_repository.dart';
import 'package:minima_app/data/repositories/task_repository.dart';
import 'package:minima_app/main.dart';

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

  group('AppShell navegación y regla del FAB', () {
    testWidgets('shows FAB only on Hoy and Planificar, never on Áreas', (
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

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
      expect(find.byKey(const ValueKey('global_add_task_fab')), findsOneWidget);

      // Cambiar a Áreas -> FAB debe desaparecer.
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Áreas'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('global_add_task_fab')), findsNothing);

      // Cambiar a Planificar -> FAB vuelve a aparecer.
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Planificar'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('global_add_task_fab')), findsOneWidget);
    });

    testWidgets('switches to NavigationRail when width >= 800', (tester) async {
      final db = createDb();
      tester.view.physicalSize = const Size(960, 720);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MinimaApp(database: db, nowProvider: () => fixedToday),
      );
      await tester.pumpAndSettle();

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
    });
  });

  group('Pantalla Hoy: creación, orden 10 -> 1, completado y racha en vivo', () {
    testWidgets('creates a level 10 task, orders it first, completes habit + task and updates streak', (
      tester,
    ) async {
      final db = createDb();
      final habitRepo = HabitRepository(db);
      final taskRepo = TaskRepository(db);

      final habitId = await habitRepo.create(
        HabitsCompanion.insert(title: 'Agua 2L'),
      );
      await taskRepo.create(
        TasksCompanion.insert(
          title: 'Comprar café',
          importance: const Value(3),
          scheduledDate: Value(DateTime(2027, 1, 1)),
        ),
      );

      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MinimaApp(database: db, nowProvider: () => fixedToday),
      );
      await tester.pumpAndSettle();

      expect(find.text('Agua 2L'), findsOneWidget);
      expect(find.text('Comprar café'), findsOneWidget);
      expect(find.text('0 días · 0 %'), findsOneWidget);

      // Crear tarea nivel 10 desde el FAB.
      await tester.tap(find.byKey(const ValueKey('global_add_task_fab')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('task_title_field')),
        'Entregar práctica',
      );
      await tester.tap(find.byKey(const ValueKey('importance_option_10')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('save_task_button')));
      await tester.pumpAndSettle();

      // Orden 10 -> 1: la tarea clave aparece por encima de la tarea nivel 3.
      final keyPos = tester.getTopLeft(find.text('Entregar práctica'));
      final lowPos = tester.getTopLeft(find.text('Comprar café'));
      expect(keyPos.dy, lessThan(lowPos.dy));

      // Completar hábito en 1 toque -> 100 % hábitos, pero falta la tarea nivel 10 (racha sigue en 0).
      await tester.tap(find.byKey(ValueKey('habit_card_$habitId')));
      await tester.pumpAndSettle();
      expect(find.text('0 días · 100 %'), findsOneWidget);

      // Completar tarea nivel 10 -> racha sube a 1 día en tiempo real.
      final allToday = await taskRepo.getForDate(fixedToday);
      final keyTask = allToday.firstWhere((t) => t.title == 'Entregar práctica');
      await tester.tap(find.byKey(ValueKey('task_check_${keyTask.id}')));
      await tester.pumpAndSettle();
      expect(find.text('1 día · 100 %'), findsOneWidget);
    });
  });

  group('Pantalla Planificar: navegación de fechas y FAB pre-rellenado', () {
    testWidgets('navigates past/future days, returns to Hoy and prefills selected date in FAB', (
      tester,
    ) async {
      final db = createDb();
      final taskRepo = TaskRepository(db);

      await taskRepo.create(
        TasksCompanion.insert(
          title: 'Tarea de ayer',
          importance: const Value(6),
          scheduledDate: Value(DateTime(2026, 12, 31)),
        ),
      );
      await taskRepo.create(
        TasksCompanion.insert(
          title: 'Tarea de hoy',
          importance: const Value(8),
          scheduledDate: Value(DateTime(2027, 1, 1)),
        ),
      );
      await taskRepo.create(
        TasksCompanion.insert(
          title: 'Tarea de mañana',
          importance: const Value(10),
          scheduledDate: Value(DateTime(2027, 1, 2)),
        ),
      );

      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MinimaApp(database: db, nowProvider: () => fixedToday),
      );
      await tester.pumpAndSettle();

      // Abrir pestaña Planificar.
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Planificar'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Tarea de hoy'), findsWidgets);

      // Ir al día anterior (historial: 31 dic).
      await tester.tap(find.byKey(const ValueKey('plan_prev_day')));
      await tester.pumpAndSettle();
      expect(find.text('Tarea de ayer'), findsOneWidget);
      expect(find.text('Jueves, 31 dic'), findsOneWidget);

      // Volver rápido con botón Hoy.
      await tester.tap(find.byKey(const ValueKey('plan_today_button')));
      await tester.pumpAndSettle();
      expect(find.text('Viernes, 1 ene'), findsWidgets);

      // Ir al día siguiente (agenda futura: 2 ene).
      await tester.tap(find.byKey(const ValueKey('plan_next_day')));
      await tester.pumpAndSettle();
      expect(find.text('Tarea de mañana'), findsOneWidget);
      expect(find.text('Sábado, 2 ene'), findsOneWidget);

      // Abrir FAB -> debe preseleccionar '2 ene'.
      await tester.tap(find.byKey(const ValueKey('global_add_task_fab')));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('scheduled_date_chip')),
          matching: find.text('2 ene'),
        ),
        findsOneWidget,
      );

      await tester.enterText(
        find.byKey(const ValueKey('task_title_field')),
        'Repasar tema 5',
      );
      await tester.tap(find.byKey(const ValueKey('save_task_button')));
      await tester.pumpAndSettle();

      expect(find.text('Repasar tema 5'), findsOneWidget);
      final tomorrowTasks = await taskRepo.getForDate(DateTime(2027, 1, 2));
      expect(tomorrowTasks.map((t) => t.title), contains('Repasar tema 5'));
    });
  });
}
