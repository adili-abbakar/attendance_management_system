class AuthTokenTable {
  AuthTokenTable._();
  static const String tableName = 'auth_tokens';

  static const String id = 'id';
  static const String encryptedToken = 'encrypted_token';
  static const String encryptionKey = 'encryption_key';
  static const String createdAt = 'created_at';
  static const String updatedAt = 'updated_at';

  static const String createTable =
      '''
    CREATE TABLE $tableName (
      $id INTEGER PRIMARY KEY AUTOINCREMENT,
      $encryptedToken TEXT NOT NULL,
      $encryptionKey TEXT NOT NULL,
      $createdAt TEXT NOT NULL,
      $updatedAt TEXT NOT NULL
    )
  ''';

  static const String dropTable = 'DROP TABLE IF EXISTS $tableName';
}
