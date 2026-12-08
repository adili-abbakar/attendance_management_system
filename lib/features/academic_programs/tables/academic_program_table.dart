class AcademicProgramTable {
  static const String tableName = 'academic_programs';

  static const String id = 'id';
  static const String uuid = 'uuid';
  static const String name = 'name';
  static const String departmentId = 'department_id';
  static const String createdAt = 'created_at';
  static const String updatedAt = 'updated_at';
  static const String deletedAt = 'deleted_at';

  static const String createTable = '''
    CREATE TABLE $tableName (
      $id INTEGER PRIMARY KEY AUTOINCREMENT,
      $uuid TEXT NOT NULL UNIQUE,
      $name TEXT NOT NULL,
      $departmentId INTEGER NOT NULL,
      $createdAt TEXT NOT NULL,
      $updatedAt TEXT NOT NULL,
      $deletedAt TEXT,
      FOREIGN KEY ($departmentId) REFERENCES departments(id) ON DELETE RESTRICT
    )
  ''';

  static const String dropTable = 'DROP TABLE IF EXISTS $tableName';
}
