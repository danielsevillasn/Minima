import 'package:drift/drift.dart';

import '../../services/notification_service.dart';
import '../database/app_database.dart';
import '../database/converters.dart';

class TaskRepository {
  TaskRepository(this._db, {this.notifications});

  final AppDatabase _db;
  final NotificationService? notifications;

  Future<int> create(TasksCompanion entry) async {
    if (entry.importance.present) {
      RangeError.checkValueInInterval(entry.importance.value, 1, 10, 'importance');
    }
    final id = await _db.into(_db.tasks).insert(entry);
    final created = await getById(id);
    if (created != null) {
      await notifications?.syncTaskAlert(created);
    }
    return id;
  }

  Future<Task?> getById(int id) =>
      (_db.select(_db.tasks)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<List<Task>> getForDate(DateTime date) => _queryForDate(date).get();

  Stream<List<Task>> watchForDate(DateTime date) => _queryForDate(date).watch();

  Future<List<Task>> getByContainer(int containerId) =>
      _queryAll(containerId: containerId).get();

  Stream<List<Task>> watchByContainer(int containerId) =>
      _queryAll(containerId: containerId).watch();

  Future<List<Task>> getAll({
    int? containerId,
    int? importance,
    KanbanStatus? status,
  }) => _queryAll(
    containerId: containerId,
    importance: importance,
    status: status,
  ).get();

  Stream<List<Task>> watchAll({
    int? containerId,
    int? importance,
    KanbanStatus? status,
  }) => _queryAll(
    containerId: containerId,
    importance: importance,
    status: status,
  ).watch();

  Future<List<Task>> getInDateRange(DateTime start, DateTime end) =>
      _queryInDateRange(start, end).get();

  Stream<List<Task>> watchInDateRange(DateTime start, DateTime end) =>
      _queryInDateRange(start, end).watch();

  SimpleSelectStatement<$TasksTable, Task> _queryInDateRange(
    DateTime start,
    DateTime end,
  ) {
    final from = formatDateOnly(start);
    final to = formatDateOnly(end);
    return _db.select(_db.tasks)
      ..where(
        (t) =>
            t.scheduledDate.isBiggerOrEqualValue(from) &
            t.scheduledDate.isSmallerOrEqualValue(to),
      )
      ..orderBy(_priorityOrder);
  }

  Future<bool> update(TasksCompanion entry) async {
    assert(entry.id.present, 'Task id is required for update');
    if (entry.importance.present) {
      RangeError.checkValueInInterval(entry.importance.value, 1, 10, 'importance');
    }
    final rows = await (_db.update(_db.tasks)
          ..where((t) => t.id.equals(entry.id.value)))
        .write(entry);
    if (rows > 0) {
      final updated = await getById(entry.id.value);
      if (updated != null) {
        await notifications?.syncTaskAlert(updated);
      }
      return true;
    }
    return false;
  }

  Future<bool> updateKanbanStatus(
    int id,
    KanbanStatus status, {
    DateTime? now,
  }) async {
    final completedAt = status == KanbanStatus.done
        ? (now ?? DateTime.now())
        : null;
    final rows = await (_db.update(_db.tasks)..where((t) => t.id.equals(id)))
        .write(
          TasksCompanion(
            kanbanStatus: Value(status),
            completedAt: Value(completedAt),
          ),
        );
    if (rows > 0) {
      final updated = await getById(id);
      if (updated != null) {
        await notifications?.syncTaskAlert(updated);
      }
      return true;
    }
    return false;
  }

  Future<bool> setCompleted(int id, {required bool completed, DateTime? now}) =>
      updateKanbanStatus(
        id,
        completed ? KanbanStatus.done : KanbanStatus.todo,
        now: now,
      );

  Future<int> delete(int id) async {
    final deleted = await (_db.delete(_db.tasks)
          ..where((t) => t.id.equals(id)))
        .go();
    if (deleted > 0) {
      await notifications?.cancelTaskAlert(id);
    }
    return deleted;
  }

  SimpleSelectStatement<$TasksTable, Task> _queryForDate(DateTime date) {
    final day = formatDateOnly(date);
    return _db.select(_db.tasks)
      ..where((t) => t.scheduledDate.equals(day))
      ..orderBy(_priorityOrder);
  }

  SimpleSelectStatement<$TasksTable, Task> _queryAll({
    int? containerId,
    int? importance,
    KanbanStatus? status,
  }) {
    final query = _db.select(_db.tasks);
    if (containerId != null) {
      query.where((t) => t.containerId.equals(containerId));
    }
    if (importance != null) {
      query.where((t) => t.importance.equals(importance));
    }
    if (status != null) {
      query.where((t) => t.kanbanStatus.equalsValue(status));
    }
    query.orderBy(_priorityOrder);
    return query;
  }

  // Orden obligatorio 10 -> 1; desempate por fecha límite ascendente (nulos al final) e id.
  List<OrderingTerm Function($TasksTable)> get _priorityOrder => [
    (t) => OrderingTerm.desc(t.importance),
    (t) => OrderingTerm(expression: t.dueAt.isNull()),
    (t) => OrderingTerm.asc(t.dueAt),
    (t) => OrderingTerm.asc(t.id),
  ];
}
