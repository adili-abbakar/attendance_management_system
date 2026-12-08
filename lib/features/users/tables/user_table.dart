class UserTable {
  static const String tableName = 'users';

  static const String id = 'id';
  static const String uuid = 'uuid';
  static const String name = 'name';
  static const String email = 'email';
  static const String isSuperUser = 'is_super_user';
  static const String createdAt = 'created_at';
  static const String updatedAt = 'updated_at';
  static const String deletedAt = 'deleted_at';

  static const String createTable = '''
    CREATE TABLE $tableName (
      $id INTEGER PRIMARY KEY AUTOINCREMENT,
      $uuid TEXT NOT NULL UNIQUE,
      $name TEXT NOT NULL,
      $email TEXT NOT NULL UNIQUE,
      $isSuperUser INTEGER NOT NULL DEFAULT 0,
      $createdAt TEXT NOT NULL,
      $updatedAt TEXT NOT NULL,
      $deletedAt TEXT
    )
  ''';

  static const String dropTable = 'DROP TABLE IF EXISTS $tableName';
}
