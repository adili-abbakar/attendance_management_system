class AttendanceRecordTable {
  static const String tableName = 'attendance_records';

  static const String id = 'id';
  static const String uuid = 'uuid';
  static const String courseStudentId = 'course_student_id';
  static const String lectureSessionId = 'lecture_session_id';
  static const String status = 'status';
  static const String scannedAt = 'scanned_at';
  static const String createdAt = 'created_at';
  static const String updatedAt = 'updated_at';
  static const String deletedAt = 'deleted_at';

  static const String createTable = '''
    CREATE TABLE $tableName (
      $id INTEGER PRIMARY KEY AUTOINCREMENT,
      $uuid TEXT NOT NULL UNIQUE,
      $courseStudentId INTEGER NOT NULL,
      $lectureSessionId INTEGER NOT NULL,
      $status TEXT NOT NULL,
      $scannedAt TEXT NOT NULL,
      $createdAt TEXT NOT NULL,
      $updatedAt TEXT NOT NULL,
      $deletedAt TEXT,
      FOREIGN KEY ($courseStudentId) REFERENCES course_students(id) ON DELETE RESTRICT,
      FOREIGN KEY ($lectureSessionId) REFERENCES lecture_sessions(id) ON DELETE RESTRICT,
      UNIQUE ($courseStudentId, $lectureSessionId)
    )
  ''';

  static const String dropTable = 'DROP TABLE IF EXISTS $tableName';
}
