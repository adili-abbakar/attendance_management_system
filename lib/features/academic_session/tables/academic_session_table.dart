class AcademicSessionTable {
  static const String tableName = 'academic_sessions';

  static const String id = 'id';
  static const String uuid = 'uuid';
  static const String name = 'name';
  static const String institutionId = 'institution_id';
  static const String createdAt = 'created_at';
  static const String updatedAt = 'updated_at';
  static const String deletedAt = 'deleted_at';

  static const String createTable = '''
    CREATE TABLE $tableName (
      $id INTEGER PRIMARY KEY AUTOINCREMENT,
      $uuid TEXT NOT NULL UNIQUE,
      $name TEXT NOT NULL,
      $institutionId INTEGER NOT NULL,
      $createdAt TEXT NOT NULL,
      $updatedAt TEXT NOT NULL,
      $deletedAt TEXT,
      FOREIGN KEY ($institutionId) REFERENCES institutions(id) ON DELETE RESTRICT
    )
  ''';

  static const String dropTable = 'DROP TABLE IF EXISTS $tableName';
}
