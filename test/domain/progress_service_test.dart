import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minima_app/data/database/app_database.dart';
import 'package:minima_app/data/database/converters.dart';
import 'package:minima_app/data/repositories/container_repository.dart';
import 'package:minima_app/data/repositories/task_repository.dart';
import 'package:minima_app/domain/services/progress_service.dart';

Task _task({
  required int id,
  required KanbanStatus status,
  int? containerId,
}) => Task(
  id: id,
  title: 'T$id',
  importance: 5,
  kanbanStatus: status,
  containerId: containerId,
  iconKey: 'task',
  createdAt: DateTime(2027, 1, 1),
);

void main() {
  const service = ProgressService();

  group('ProgressService (puro)', () {
    test('returns 0% for empty task list', () {
      final result = service.calculate(const []);
      expect(result.totalCount, 0);
      expect(result.todoCount, 0);
      expect(result.inProgressCount, 0);
      expect(result.doneCount, 0);
      expect(result.ratio, 0.0);
      expect(result.percentage, 0);
    });

    test('computes Kanban counts, ratio and rounded percentage', () {
      final tasks = [
        _task(id: 1, status: KanbanStatus.todo, containerId: 10),
        _task(id: 2, status: KanbanStatus.inProgress, containerId: 10),
        _task(id: 3, status: KanbanStatus.done, containerId: 10),
        _task(id: 4, status: KanbanStatus.done, containerId: 10),
        _task(id: 5, status: KanbanStatus.done, containerId: 20),
        _task(id: 6, status: KanbanStatus.todo),
      ];

      final c10 = service.calculateForContainer(10, tasks);
      expect(c10.todoCount, 1);
      expect(c10.inProgressCount, 1);
      expect(c10.doneCount, 2);
      expect(c10.totalCount, 4);
      expect(c10.ratio, 0.5);
      expect(c10.percentage, 50);

      final c20 = service.calculateForContainer(20, tasks);
      expect(c20.totalCount, 1);
      expect(c20.percentage, 100);

      final c99 = service.calculateForContainer(99, tasks);
      expect(c99.totalCount, 0);
      expect(c99.percentage, 0);
    });

    test('rounds fractional percentages cleanly (2/3 -> 67%)', () {
      final tasks = [
        _task(id: 1, status: KanbanStatus.done),
        _task(id: 2, status: KanbanStatus.done),
        _task(id: 3, status: KanbanStatus.inProgress),
      ];
      final result = service.calculate(tasks);
      expect(result.percentage, 67);
    });
  });

  group('ProgressService con SQLite en memoria', () {
    test('recalculates container progress as tasks move across Kanban columns', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final containers = ContainerRepository(db);
      final tasks = TaskRepository(db);

      final projectId = await containers.create(
        ContainersCompanion.insert(name: 'Mínima', type: ContainerType.project),
      );
      final t1 = await tasks.create(
        TasksCompanion.insert(title: 'Esquema', containerId: Value(projectId)),
      );
      final t2 = await tasks.create(
        TasksCompanion.insert(title: 'Repos', containerId: Value(projectId)),
      );
      await tasks.create(
        TasksCompanion.insert(title: 'Tests', containerId: Value(projectId)),
      );

      var progress = service.calculate(await tasks.getByContainer(projectId));
      expect(progress.percentage, 0);

      await tasks.updateKanbanStatus(t1, KanbanStatus.done);
      await tasks.updateKanbanStatus(t2, KanbanStatus.inProgress);

      progress = service.calculate(await tasks.getByContainer(projectId));
      expect(progress.todoCount, 1);
      expect(progress.inProgressCount, 1);
      expect(progress.doneCount, 1);
      expect(progress.percentage, 33);
    });
  });
}
