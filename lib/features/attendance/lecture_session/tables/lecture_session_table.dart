class LectureSessionTable {
  static const String tableName = 'lecture_sessions';

  static const String id = 'id';
  static const String uuid = 'uuid';
  static const String courseId = 'course_id';
  static const String semesterId = 'semester_id';
  static const String institutionMembershipId = 'institution_membership_id';
  static const String sessionNumber = 'session_number';
  static const String weekNumber = 'week_number';
  static const String lectureDate = 'lecture_date';
  static const String fromTime = 'from_time';
  static const String toTime = 'to_time';
  static const String startAt = 'start_at';
  static const String endAt = 'end_at';
  static const String durationMinutes = 'duration_minutes';
  static const String status = 'status';
  static const String startedAt = 'started_at';
  static const String createdAt = 'created_at';
  static const String updatedAt = 'updated_at';
  static const String deletedAt = 'deleted_at';

  static const String createTable = '''
    CREATE TABLE $tableName (
      $id INTEGER PRIMARY KEY AUTOINCREMENT,
      $uuid TEXT NOT NULL UNIQUE,
      $courseId INTEGER NOT NULL,
      $semesterId INTEGER NOT NULL,
      $institutionMembershipId INTEGER NOT NULL,
      $sessionNumber INTEGER NOT NULL,
      $weekNumber INTEGER NOT NULL,
      $lectureDate TEXT NOT NULL,
      $fromTime TEXT NOT NULL,
      $toTime TEXT NOT NULL,
      $startAt TEXT,
      $endAt TEXT,
      $durationMinutes INTEGER NOT NULL,
      $status TEXT NOT NULL,
      $startedAt TEXT,
      $createdAt TEXT NOT NULL,
      $updatedAt TEXT NOT NULL,
      $deletedAt TEXT,
      FOREIGN KEY ($courseId) REFERENCES courses(id) ON DELETE RESTRICT,
      FOREIGN KEY ($semesterId) REFERENCES semesters(id) ON DELETE RESTRICT,
      FOREIGN KEY ($institutionMembershipId) REFERENCES institution_memberships(id) ON DELETE RESTRICT,
      UNIQUE ($courseId, $semesterId, $sessionNumber)
    )
  ''';

  static const String dropTable = 'DROP TABLE IF EXISTS $tableName';
}
