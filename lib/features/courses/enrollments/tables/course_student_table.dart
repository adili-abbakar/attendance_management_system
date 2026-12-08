class CourseStudentTable {
  static const String tableName = 'course_students';

  static const String id = 'id';
  static const String uuid = 'uuid';
  static const String courseId = 'course_id';
  static const String studentId = 'student_id';
  static const String semesterId = 'semester_id';
  static const String createdAt = 'created_at';
  static const String updatedAt = 'updated_at';
  static const String deletedAt = 'deleted_at';

  static const String createTable = '''
    CREATE TABLE $tableName (
      $id INTEGER PRIMARY KEY AUTOINCREMENT,
      $uuid TEXT NOT NULL UNIQUE,
      $courseId INTEGER NOT NULL,
      $studentId INTEGER NOT NULL,
      $semesterId INTEGER NOT NULL,
      $createdAt TEXT NOT NULL,
      $updatedAt TEXT NOT NULL,
      $deletedAt TEXT,
      FOREIGN KEY ($courseId) REFERENCES courses(id) ON DELETE RESTRICT,
      FOREIGN KEY ($studentId) REFERENCES students(id) ON DELETE RESTRICT,
      FOREIGN KEY ($semesterId) REFERENCES semesters(id) ON DELETE RESTRICT,
      UNIQUE ($courseId, $studentId, $semesterId)
    )
  ''';

  static const String dropTable = 'DROP TABLE IF EXISTS $tableName';
}
