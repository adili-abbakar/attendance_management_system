class SyncOutboxTable {
  SyncOutboxTable._();

  static const String tableName = 'sync_outbox';

  static const String id = 'id';
  static const String tableNameColumn = 'table_name';
  static const String recordUuid = 'record_uuid';
  static const String operation = 'operation';
  static const String createdAt = 'created_at';

  static const String createTable =
      '''
    CREATE TABLE $tableName (
      $id INTEGER PRIMARY KEY AUTOINCREMENT,
      $tableNameColumn TEXT NOT NULL,
      $recordUuid TEXT NOT NULL,
      $operation TEXT NOT NULL
        CHECK ($operation IN ('create', 'update')),
      $createdAt TEXT NOT NULL,

      UNIQUE ($tableNameColumn, $recordUuid)
    )
  ''';

  static const String dropTable =
      '''
    DROP TABLE IF EXISTS $tableName
  ''';
}
