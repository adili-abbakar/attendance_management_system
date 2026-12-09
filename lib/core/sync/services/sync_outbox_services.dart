import 'package:attendance_management_system/core/sync/models/sync_outbox.dart';
import 'package:attendance_management_system/core/sync/tables/sync_outbox_table.dart';
import 'package:attendance_management_system/data/database/database_service.dart';
import 'package:sqflite/sqflite.dart';

class SyncOutboxService {
  SyncOutboxService._();

  static final SyncOutboxService instance = SyncOutboxService._();

  final DatabaseService _databaseService = DatabaseService.instance;

  Future<DatabaseExecutor> _getExecutor(DatabaseExecutor? executor) async {
    return executor ?? await _databaseService.database;
  }

  /// Records a newly created record.
  ///
  /// If an entry already exists, it is left unchanged.
  Future<void> recordCreated({
    required String tableName,
    required String recordUuid,
    DatabaseExecutor? executor,
  }) async {
    _validate(tableName, recordUuid);

    final db = await _getExecutor(executor);

    final now = DateTime.now().toIso8601String();

    await db.rawInsert(
      '''
      INSERT INTO ${SyncOutboxTable.tableName} (
        ${SyncOutboxTable.tableNameColumn},
        ${SyncOutboxTable.recordUuid},
        ${SyncOutboxTable.operation},
        ${SyncOutboxTable.createdAt}
      )
      VALUES (?, ?, ?, ?)
      ON CONFLICT(
        ${SyncOutboxTable.tableNameColumn},
        ${SyncOutboxTable.recordUuid}
      ) DO NOTHING
      ''',
      [tableName, recordUuid, SyncOutbox.createOperation, now],
    );
  }

  /// Records an updated record.
  ///
  /// If the record is already marked as 'create',
  /// its operation remains 'create'.
  ///
  /// Otherwise, its operation becomes 'update'.
  Future<void> recordUpdated({
    required String tableName,
    required String recordUuid,
    DatabaseExecutor? executor,
  }) async {
    _validate(tableName, recordUuid);

    final db = await _getExecutor(executor);

    final now = DateTime.now().toIso8601String();

    await db.rawInsert(
      '''
      INSERT INTO ${SyncOutboxTable.tableName} (
        ${SyncOutboxTable.tableNameColumn},
        ${SyncOutboxTable.recordUuid},
        ${SyncOutboxTable.operation},
        ${SyncOutboxTable.createdAt}
      )
      VALUES (?, ?, ?, ?)
      ON CONFLICT(
        ${SyncOutboxTable.tableNameColumn},
        ${SyncOutboxTable.recordUuid}
      )
      DO UPDATE SET
        ${SyncOutboxTable.operation} =
          CASE
            WHEN ${SyncOutboxTable.tableName}.operation = 'create'
            THEN 'create'
            ELSE 'update'
          END
      ''',
      [tableName, recordUuid, SyncOutbox.updateOperation, now],
    );
  }

  /// Retrieves all pending entries.
  Future<List<SyncOutbox>> getPendingEntries({
    String? tableName,
    String? operation,
  }) async {
    final db = await _databaseService.database;

    final conditions = <String>[];
    final arguments = <Object>[];

    if (tableName != null) {
      conditions.add('${SyncOutboxTable.tableNameColumn} = ?');
      arguments.add(tableName);
    }

    if (operation != null) {
      conditions.add('${SyncOutboxTable.operation} = ?');
      arguments.add(operation);
    }

    final results = await db.query(
      SyncOutboxTable.tableName,
      where: conditions.isEmpty ? null : conditions.join(' AND '),
      whereArgs: arguments.isEmpty ? null : arguments,
      orderBy: '${SyncOutboxTable.id} ASC',
    );

    return results.map(SyncOutbox.fromMap).toList();
  }

  /// Retrieves pending entries grouped by table and operation.
  ///
  /// Example:
  /// {
  ///   'students': {
  ///     'create': [...],
  ///     'update': [...]
  ///   }
  /// }
  Future<Map<String, Map<String, List<SyncOutbox>>>> getPendingGrouped() async {
    final entries = await getPendingEntries();

    final grouped = <String, Map<String, List<SyncOutbox>>>{};

    for (final entry in entries) {
      grouped
          .putIfAbsent(entry.tableName, () => {})
          .putIfAbsent(entry.operation, () => [])
          .add(entry);
    }

    return grouped;
  }

  /// Removes an entry after Laravel successfully processes it.
  Future<void> removePendingEntry({
    required String tableName,
    required String recordUuid,
    DatabaseExecutor? executor,
  }) async {
    final db = await _getExecutor(executor);

    await db.delete(
      SyncOutboxTable.tableName,
      where:
          '''
        ${SyncOutboxTable.tableNameColumn} = ?
        AND ${SyncOutboxTable.recordUuid} = ?
      ''',
      whereArgs: [tableName, recordUuid],
    );
  }

  /// Cancels a locally created record that was deleted
  /// before its first successful synchronization.
  ///
  /// Only removes entries marked 'create'.
  Future<void> cancelUnsyncedCreation({
    required String tableName,
    required String recordUuid,
    DatabaseExecutor? executor,
  }) async {
    final db = await _getExecutor(executor);

    await db.delete(
      SyncOutboxTable.tableName,
      where:
          '''
        ${SyncOutboxTable.tableNameColumn} = ?
        AND ${SyncOutboxTable.recordUuid} = ?
        AND ${SyncOutboxTable.operation} = ?
      ''',
      whereArgs: [tableName, recordUuid, SyncOutbox.createOperation],
    );
  }

  void _validate(String tableName, String recordUuid) {
    if (tableName.trim().isEmpty) {
      throw ArgumentError('Table name cannot be empty.');
    }

    if (recordUuid.trim().isEmpty) {
      throw ArgumentError('Record UUID cannot be empty.');
    }
  }
}
