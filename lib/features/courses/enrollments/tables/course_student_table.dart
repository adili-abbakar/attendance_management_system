class CourseStudentTable {
  CourseStudentTable._();

  static const String tableName = 'course_students';
  static const String id = 'id';
  static const String courseId = 'course_id';
  static const String studentId = 'student_id';
  static const String createdAt = 'created_at';

  static const String createTable =
      '''
      CREATE TABLE $tableName (
        $id INTEGER PRIMARY KEY AUTOINCREMENT,
        $courseId INTEGER NOT NULL,
        $studentId INTEGER NOT NULL,
        $createdAt TEXT NOT NULL,

        FOREIGN KEY ($courseId)
          REFERENCES courses(id)
          ON DELETE CASCADE,

        FOREIGN KEY ($studentId)
          REFERENCES students(id)
          ON DELETE CASCADE,

        UNIQUE($courseId, $studentId)
      );
      ''';
}
