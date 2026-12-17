class SemesterTable {
  static const String tableName = 'semesters';

  static const String id = 'id';
  static const String uuid = 'uuid';
  static const String academicSessionId = 'academic_session_id';
  static const String value = 'value';
  static const String name = 'name';
  static const String createdAt = 'created_at';
  static const String updatedAt = 'updated_at';
  static const String deletedAt = 'deleted_at';

  static const String createTable = '''
    CREATE TABLE $tableName (
      $id INTEGER PRIMARY KEY AUTOINCREMENT,
      $uuid TEXT NOT NULL UNIQUE,
      $academicSessionId INTEGER NOT NULL,
      $value INTEGER NOT NULL,
      $name TEXT NOT NULL,
      $createdAt TEXT NOT NULL,
      $updatedAt TEXT NOT NULL,
      $deletedAt TEXT,
      FOREIGN KEY ($academicSessionId) REFERENCES academic_sessions(id) ON DELETE RESTRICT
    )
  ''';

  static const String dropTable = 'DROP TABLE IF EXISTS $tableName';
}
