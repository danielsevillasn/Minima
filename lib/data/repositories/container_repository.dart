import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../database/converters.dart';

class ContainerRepository {
  ContainerRepository(this._db);

  final AppDatabase _db;

  Future<int> create(ContainersCompanion entry) =>
      _db.into(_db.containers).insert(entry);

  Future<ContainerItem?> getById(int id) =>
      (_db.select(_db.containers)..where((c) => c.id.equals(id)))
          .getSingleOrNull();

  Future<List<ContainerItem>> getAll({
    ContainerType? type,
    bool includeArchived = false,
  }) => _queryAll(type: type, includeArchived: includeArchived).get();

  Stream<List<ContainerItem>> watchAll({
    ContainerType? type,
    bool includeArchived = false,
  }) => _queryAll(type: type, includeArchived: includeArchived).watch();

  Future<bool> update(ContainersCompanion entry) {
    assert(entry.id.present, 'Container id is required for update');
    return (_db.update(_db.containers)
          ..where((c) => c.id.equals(entry.id.value)))
        .write(entry)
        .then((rows) => rows > 0);
  }

  Future<bool> setArchived(int id, {required bool archived}) =>
      (_db.update(_db.containers)..where((c) => c.id.equals(id)))
          .write(ContainersCompanion(archived: Value(archived)))
          .then((rows) => rows > 0);

  Future<int> delete(int id) =>
      (_db.delete(_db.containers)..where((c) => c.id.equals(id))).go();

  SimpleSelectStatement<$ContainersTable, ContainerItem> _queryAll({
    ContainerType? type,
    required bool includeArchived,
  }) {
    final query = _db.select(_db.containers);
    if (type != null) {
      query.where((c) => c.type.equalsValue(type));
    }
    if (!includeArchived) {
      query.where((c) => c.archived.equals(false));
    }
    query.orderBy([
      (c) => OrderingTerm.asc(c.name),
      (c) => OrderingTerm.asc(c.id),
    ]);
    return query;
  }
}
