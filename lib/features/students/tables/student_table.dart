class StudentTable {
  static const String tableName = 'students';

  static const String id = 'id';
  static const String uuid = 'uuid';
  static const String admissionNumber = 'admission_number';
  static const String name = 'name';
  static const String institutionId = 'institution_id';
  static const String academicProgramId = 'academic_program_id';
  static const String admissionSessionId = 'admission_session_id';
  static const String createdAt = 'created_at';
  static const String updatedAt = 'updated_at';
  static const String deletedAt = 'deleted_at';

  static const String createTable = '''
    CREATE TABLE $tableName (
      $id INTEGER PRIMARY KEY AUTOINCREMENT,
      $uuid TEXT NOT NULL UNIQUE,
      $admissionNumber TEXT,
      $name TEXT NOT NULL,
      $institutionId INTEGER NOT NULL,
      $academicProgramId INTEGER NOT NULL,
      $admissionSessionId INTEGER,
      $createdAt TEXT NOT NULL,
      $updatedAt TEXT NOT NULL,
      $deletedAt TEXT,
      FOREIGN KEY ($institutionId) REFERENCES institutions(id) ON DELETE RESTRICT,
      FOREIGN KEY ($academicProgramId) REFERENCES academic_programs(id) ON DELETE RESTRICT,
      FOREIGN KEY ($admissionSessionId) REFERENCES academic_sessions(id) ON DELETE SET NULL,
      UNIQUE ($institutionId, $admissionNumber)
    )
  ''';

  static const String dropTable = 'DROP TABLE IF EXISTS $tableName';
}
