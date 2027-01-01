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

  group('Fase 3C · Fecha y hora límite en TaskFormSheet', () {
    testWidgets('shows separate due date + due time controls and preserves HH:mm on edit', (
      tester,
    ) async {
      final db = createDb();
      final taskRepo = TaskRepository(db);

      await taskRepo.create(
        TasksCompanion.insert(
          title: 'Entregar memoria',
          importance: const Value(10),
          scheduledDate: Value(DateTime(2027, 1, 1)),
          dueAt: Value(DateTime(2027, 1, 1, 18, 30)),
        ),
      );

      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MinimaApp(database: db, nowProvider: () => fixedToday),
      );
      await tester.pumpAndSettle();

      // TaskTile muestra hora HH:mm + Lím. Hoy.
      expect(find.textContaining('18:30'), findsOneWidget);

      // Abrir edición -> muestra ambos controles Fecha límite y Hora límite.
      await tester.tap(find.text('Entregar memoria'));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('due_date_chip')), findsOneWidget);
      expect(find.byKey(const ValueKey('due_time_chip')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('due_time_chip')),
          matching: find.text('18:30'),
        ),
        findsOneWidget,
      );
    });
  });

  group('Fase 3C · Hábito cronómetro y detalle interactivo de racha', () {
    testWidgets('logs timer habit session, completes habit, and opens StreakDetailSheet', (
      tester,
    ) async {
      final db = createDb();
      final habitRepo = HabitRepository(db);

      final habitId = await habitRepo.create(
        HabitsCompanion.insert(
          title: 'Estudiar',
          trackingMode: const Value(HabitTrackingMode.timer),
          targetCount: const Value(25),
        ),
      );

      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MinimaApp(database: db, nowProvider: () => fixedToday),
      );
      await tester.pumpAndSettle();

      expect(find.text('0m / 25m'), findsOneWidget);

      // Tocar hábito cronómetro -> abre HabitTimerSheet.
      await tester.tap(find.byKey(ValueKey('habit_card_$habitId')));
      await tester.pumpAndSettle();

      // Sumar 15m + 15m = 30m (>= 25m) y guardar sesión.
      await tester.tap(find.byKey(const ValueKey('timer_plus_15m')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('timer_plus_15m')));
      await tester.pumpAndSettle();
      expect(find.text('30:00'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('timer_save_button')));
      await tester.pumpAndSettle();

      expect(find.text('30m / 25m'), findsOneWidget);
      expect(find.text('1 día · 100 %'), findsOneWidget);

      // Tocar indicador de racha -> abre StreakDetailSheet con 30 días y margen 0/2.
      await tester.tap(find.byKey(const ValueKey('streak_indicator_button')));
      await tester.pumpAndSettle();

      expect(find.text('Racha de disciplina'), findsOneWidget);
      expect(find.text('0/2'), findsOneWidget);
      expect(find.byKey(const ValueKey('streak_day_2027-01-01')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('streak_selected_day_detail')),
        findsOneWidget,
      );
    });
  });

  group('Fase 3C · Archivados y desarchivado en Estudios/Proyectos', () {
    testWidgets('shows Archivados filter and unarchives container with 1 tap', (
      tester,
    ) async {
      final db = createDb();
      final containerRepo = ContainerRepository(db);

      final archivedId = await containerRepo.create(
        ContainersCompanion.insert(
          name: 'Cálculo I',
          type: ContainerType.study,
          archived: const Value(true),
        ),
      );
      await containerRepo.create(
        ContainersCompanion.insert(
          name: 'Bases de Datos',
          type: ContainerType.study,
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
          matching: find.text('Áreas'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Bases de Datos'), findsOneWidget);
      expect(find.text('Cálculo I'), findsNothing);
      expect(find.text('Archivados (1)'), findsOneWidget);

      // Cambiar a vista Archivados y pulsar Desarchivar.
      await tester.tap(find.byKey(const ValueKey('containers_filter_archived')));
      await tester.pumpAndSettle();
      expect(find.text('Cálculo I'), findsOneWidget);

      await tester.tap(find.byKey(ValueKey('unarchive_container_$archivedId')));
      await tester.pumpAndSettle();

      // Al desarchivar el último archivado, vuelve a Activos mostrando ambos estudios.
      expect(find.text('Cálculo I'), findsOneWidget);
      expect(find.text('Bases de Datos'), findsOneWidget);
      expect((await containerRepo.getById(archivedId))!.archived, isFalse);
    });
  });
}
