class CourseTable {
  static const String tableName = 'courses';

  static const String id = 'id';
  static const String uuid = 'uuid';
  static const String code = 'code';
  static const String title = 'title';
  static const String levelId = 'level_id';
  static const String isActive = 'is_active';
  static const String createdAt = 'created_at';
  static const String updatedAt = 'updated_at';
  static const String deletedAt = 'deleted_at';

  static const String createTable = '''
    CREATE TABLE $tableName (
      $id INTEGER PRIMARY KEY AUTOINCREMENT,
      $uuid TEXT NOT NULL UNIQUE,
      $code TEXT NOT NULL,
      $title TEXT NOT NULL,
      $levelId INTEGER NOT NULL,
      $isActive INTEGER NOT NULL DEFAULT 1,
      $createdAt TEXT NOT NULL,
      $updatedAt TEXT NOT NULL,
      $deletedAt TEXT,
      FOREIGN KEY ($levelId) REFERENCES levels(id) ON DELETE RESTRICT
    )
  ''';

  static const String dropTable = 'DROP TABLE IF EXISTS $tableName';
}
