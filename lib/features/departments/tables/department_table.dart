class DepartmentTable {
  static const String tableName = 'departments';

  static const String id = 'id';
  static const String uuid = 'uuid';
  static const String name = 'name';
  static const String facultyId = 'faculty_id';
  static const String createdAt = 'created_at';
  static const String updatedAt = 'updated_at';
  static const String deletedAt = 'deleted_at';

  static const String createTable = '''
    CREATE TABLE $tableName (
      $id INTEGER PRIMARY KEY AUTOINCREMENT,
      $uuid TEXT NOT NULL UNIQUE,
      $name TEXT NOT NULL,
      $facultyId INTEGER NOT NULL,
      $createdAt TEXT NOT NULL,
      $updatedAt TEXT NOT NULL,
      $deletedAt TEXT,
      FOREIGN KEY ($facultyId) REFERENCES faculties(id) ON DELETE RESTRICT
    )
  ''';

  static const String dropTable = 'DROP TABLE IF EXISTS $tableName';
}
