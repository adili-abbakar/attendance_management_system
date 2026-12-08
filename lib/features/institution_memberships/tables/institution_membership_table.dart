class InstitutionMembershipTable {
  static const String tableName = 'institution_memberships';

  static const String id = 'id';
  static const String uuid = 'uuid';
  static const String userId = 'user_id';
  static const String institutionId = 'institution_id';
  static const String role = 'role';
  static const String status = 'status';
  static const String createdAt = 'created_at';
  static const String updatedAt = 'updated_at';
  static const String deletedAt = 'deleted_at';

  static const String createTable = '''
    CREATE TABLE $tableName (
      $id INTEGER PRIMARY KEY AUTOINCREMENT,
      $uuid TEXT NOT NULL UNIQUE,
      $userId INTEGER NOT NULL,
      $institutionId INTEGER NOT NULL,
      $role TEXT NOT NULL,
      $status TEXT NOT NULL,
      $createdAt TEXT NOT NULL,
      $updatedAt TEXT NOT NULL,
      $deletedAt TEXT,
      FOREIGN KEY ($userId) REFERENCES users(id) ON DELETE RESTRICT,
      FOREIGN KEY ($institutionId) REFERENCES institutions(id) ON DELETE RESTRICT
    )
  ''';

  static const String dropTable = 'DROP TABLE IF EXISTS $tableName';
}
