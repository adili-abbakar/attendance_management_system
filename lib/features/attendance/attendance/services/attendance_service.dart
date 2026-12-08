import 'package:attendance_management_system/core/utils/uuid_util.dart';
import 'package:attendance_management_system/data/database/database_service.dart';
import 'package:attendance_management_system/features/attendance/attendance/models/models.dart';
import 'package:attendance_management_system/features/attendance/attendance/results/attendance_result.dart';
import 'package:attendance_management_system/features/attendance/attendance/results/attendance_verification_result.dart';
import 'package:attendance_management_system/features/attendance/attendance/tables/attendance_record_table.dart';
import 'package:attendance_management_system/features/attendance/lecture_session/models/lecture_session.dart';
import 'package:attendance_management_system/features/attendance/lecture_session/services/lecture_session_service.dart';
import 'package:attendance_management_system/features/attendance/lecture_session/tables/lecture_session_table.dart';
import 'package:attendance_management_system/features/courses/models/course.dart';
import 'package:attendance_management_system/features/students/services/student_service.dart';
import 'package:attendance_management_system/features/courses/enrollments/services/course_enrollment_service.dart';
import 'package:attendance_management_system/features/courses/enrollments/models/course_student.dart';

class AttendanceService {
  AttendanceService._();

  static final AttendanceService instance = AttendanceService._();

  final DatabaseService _databaseService = DatabaseService.instance;

  final StudentService _studentService = StudentService.instance;

  final CourseEnrollmentService _courseEnrollmentService =
      CourseEnrollmentService.instance;

  final LectureSessionService _lectureSessionService =
      LectureSessionService.instance;

  Future<List<AttendanceRecord>> getRecordsByLectureSession(
    int lectureSessionId,
  ) async {
    final db = await _databaseService.database;

    final maps = await db.query(
      AttendanceRecordTable.tableName,
      where: '${AttendanceRecordTable.lectureSessionId} = ?',
      whereArgs: [lectureSessionId],
      orderBy: '${AttendanceRecordTable.scannedAt} ASC',
    );

    return maps.map(AttendanceRecord.fromMap).toList();
  }

  Future<int?> _resolveCourseStudentId({
    required int lectureSessionId,
    required int studentId,
  }) async {
    final lectureSession =
        await _lectureSessionService.getLectureSessionById(lectureSessionId);

    if (lectureSession == null) {
      return null;
    }

    return _courseEnrollmentService.getCourseStudentId(
      courseId: lectureSession.courseId,
      studentId: studentId,
    );
  }

  Future<AttendanceRecord?> getAttendanceRecord({
    required int lectureSessionId,
    required int studentId,
  }) async {
    final courseStudentId = await _resolveCourseStudentId(
      lectureSessionId: lectureSessionId,
      studentId: studentId,
    );

    if (courseStudentId == null) {
      return null;
    }

    final db = await _databaseService.database;

    final maps = await db.query(
      AttendanceRecordTable.tableName,
      where:
          '${AttendanceRecordTable.lectureSessionId} = ? AND '
          '${AttendanceRecordTable.courseStudentId} = ?',
      whereArgs: [lectureSessionId, courseStudentId],
      limit: 1,
    );

    if (maps.isEmpty) {
      return null;
    }

    return AttendanceRecord.fromMap(maps.first);
  }

  Future<bool> hasStudentAttended({
    required int lectureSessionId,
    required int studentId,
  }) async {
    final record = await getAttendanceRecord(
      lectureSessionId: lectureSessionId,
      studentId: studentId,
    );

    return record != null;
  }

  Future<bool> isStudentEnrolledForLectureSession({
    required int lectureSessionId,
    required int studentId,
  }) async {
    final lectureSession = await _lectureSessionService.getLectureSessionById(
      lectureSessionId,
    );

    if (lectureSession == null) {
      return false;
    }

    return _courseEnrollmentService.isStudentEnrolled(
      courseId: lectureSession.courseId,
      studentId: studentId,
    );
  }

  Future<AttendanceResult> recordAttendance({
    required int lectureSessionId,
    required String admissionNumber,
  }) async {
    final lectureSession = await _lectureSessionService.getLectureSessionById(
      lectureSessionId,
    );

    if (lectureSession == null) {
      return const AttendanceResult.failure(
        status: AttendanceResultStatus.error,
        message: 'Lecture session not found.',
      );
    }

    if (!lectureSession.isActive) {
      return const AttendanceResult.failure(
        status: AttendanceResultStatus.lectureSessionNotActive,
        message: 'This lecture session is not active.',
      );
    }

    final student = await _studentService.getStudentByAdmissionNumber(
      admissionNumber,
    );

    if (student == null) {
      return const AttendanceResult.failure(
        status: AttendanceResultStatus.studentNotFound,
        message: 'No student was found with this admission number.',
      );
    }

    if (student.id == null) {
      return AttendanceResult.failure(
        status: AttendanceResultStatus.error,
        message: 'The student record is invalid.',
        student: student,
      );
    }

    final studentId = student.id!;

    final alreadyAttended = await hasStudentAttended(
      lectureSessionId: lectureSessionId,
      studentId: studentId,
    );

    if (alreadyAttended) {
      return AttendanceResult.failure(
        status: AttendanceResultStatus.alreadyAttended,
        message: 'Attendance has already been recorded for this student.',
        student: student,
      );
    }

    final isEnrolled = await isStudentEnrolledForLectureSession(
      lectureSessionId: lectureSessionId,
      studentId: studentId,
    );

    if (!isEnrolled) {
      return AttendanceResult.failure(
        status: AttendanceResultStatus.studentNotEnrolled,
        message:
            'This student exists in the system, but is not enrolled in this course.',
        student: student,
      );
    }

    final courseStudentId = await _resolveCourseStudentId(
      lectureSessionId: lectureSessionId,
      studentId: studentId,
    );

    if (courseStudentId == null) {
      return AttendanceResult.failure(
        status: AttendanceResultStatus.studentNotEnrolled,
        message:
            'This student is not enrolled in this course for the lecture session semester.',
        student: student,
      );
    }

    final now = DateTime.now();

    final record = AttendanceRecord(
      uuid: UuidUtil.generate(),
      courseStudentId: courseStudentId,
      lectureSessionId: lectureSessionId,
      status: AttendanceRecordStatus.present,
      scannedAt: now,
      createdAt: now,
      updatedAt: now,
    );

    final db = await _databaseService.database;

    final data = record.toMap()..remove(AttendanceRecordTable.id);

    final id = await db.insert(AttendanceRecordTable.tableName, data);

    return AttendanceResult.success(
      record: record.copyWith(id: id),
      student: student,
    );
  }

  Future<AttendanceResult> enrollAndRecordAttendance({
    required int lectureSessionId,
    required String admissionNumber,
  }) async {
    final lectureSession = await _lectureSessionService.getLectureSessionById(
      lectureSessionId,
    );

    if (lectureSession == null) {
      return const AttendanceResult.failure(
        status: AttendanceResultStatus.error,
        message: 'Lecture session not found.',
      );
    }

    if (!lectureSession.isActive) {
      return const AttendanceResult.failure(
        status: AttendanceResultStatus.lectureSessionNotActive,
        message: 'This lecture session is not active.',
      );
    }

    final student = await _studentService.getStudentByAdmissionNumber(
      admissionNumber,
    );

    if (student == null) {
      return const AttendanceResult.failure(
        status: AttendanceResultStatus.studentNotFound,
        message: 'No student was found with this admission number.',
      );
    }

    if (student.id == null) {
      return AttendanceResult.failure(
        status: AttendanceResultStatus.error,
        message: 'The student record is invalid.',
        student: student,
      );
    }

    final studentId = student.id!;
    final db = await _databaseService.database;

    try {
      late AttendanceRecord savedRecord;

      await db.transaction((txn) async {
        final courseStudentId =
            await _courseEnrollmentService.getCourseStudentId(
          courseId: lectureSession.courseId,
          studentId: studentId,
          executor: txn,
        );

        if (courseStudentId != null) {
          final existing = await txn.query(
            AttendanceRecordTable.tableName,
            where:
                '${AttendanceRecordTable.lectureSessionId} = ? AND '
                '${AttendanceRecordTable.courseStudentId} = ?',
            whereArgs: [lectureSessionId, courseStudentId],
            limit: 1,
          );

          if (existing.isNotEmpty) {
            throw _AlreadyAttendedException();
          }
        }

        final enrollmentIds = await _courseEnrollmentService
            .alreadyEnrolledStudentIds(lectureSession.courseId, [
              studentId,
            ], executor: txn);

        if (!enrollmentIds.contains(studentId)) {
          final enrollment = CourseStudent.create(
            courseId: lectureSession.courseId,
            studentId: studentId,
            semesterId: lectureSession.semesterId,
          );

          await _courseEnrollmentService.enrollStudent(
            enrollment,
            executor: txn,
          );
        }

        final resolvedCourseStudentId =
            await _courseEnrollmentService.getCourseStudentId(
          courseId: lectureSession.courseId,
          studentId: studentId,
          executor: txn,
        );

        if (resolvedCourseStudentId == null) {
          throw Exception('Failed to resolve course student record.');
        }

        final now = DateTime.now();

        final record = AttendanceRecord(
          uuid: UuidUtil.generate(),
          courseStudentId: resolvedCourseStudentId,
          lectureSessionId: lectureSessionId,
          status: AttendanceRecordStatus.present,
          scannedAt: now,
          createdAt: now,
          updatedAt: now,
        );

        final data = record.toMap()..remove(AttendanceRecordTable.id);

        final id = await txn.insert(AttendanceRecordTable.tableName, data);

        savedRecord = record.copyWith(id: id);
      });

      return AttendanceResult.success(record: savedRecord, student: student);
    } on _AlreadyAttendedException {
      return AttendanceResult.failure(
        status: AttendanceResultStatus.alreadyAttended,
        message: 'Attendance has already been recorded for this student.',
        student: student,
      );
    } catch (e) {
      return AttendanceResult.failure(
        status: AttendanceResultStatus.error,
        message: 'Failed to enroll the student and record attendance.',
        student: student,
      );
    }
  }

  Future<AttendanceResult> enrollStudent({
    required int lectureSessionId,
    required String admissionNumber,
  }) async {
    final lectureSession = await _lectureSessionService.getLectureSessionById(
      lectureSessionId,
    );

    if (lectureSession == null) {
      return const AttendanceResult.failure(
        status: AttendanceResultStatus.error,
        message: 'Lecture session not found.',
      );
    }

    final student = await _studentService.getStudentByAdmissionNumber(
      admissionNumber,
    );

    if (student == null) {
      return const AttendanceResult.failure(
        status: AttendanceResultStatus.studentNotFound,
        message: 'No student was found with this admission number.',
      );
    }

    if (student.id == null) {
      return AttendanceResult.failure(
        status: AttendanceResultStatus.error,
        message: 'The student record is invalid.',
        student: student,
      );
    }

    final studentId = student.id!;

    try {
      final isEnrolled = await _courseEnrollmentService.isStudentEnrolled(
        courseId: lectureSession.courseId,
        studentId: studentId,
      );

      if (!isEnrolled) {
        final enrollment = CourseStudent.create(
          courseId: lectureSession.courseId,
          studentId: studentId,
          semesterId: lectureSession.semesterId,
        );

        await _courseEnrollmentService.enrollStudent(enrollment);
      }

      return AttendanceResult(
        status: AttendanceResultStatus.success,
        student: student,
      );
    } catch (e) {
      return AttendanceResult.failure(
        status: AttendanceResultStatus.error,
        message: 'Failed to add the student to this course.',
        student: student,
      );
    }
  }

  Future<int> getAttendanceCount(int lectureSessionId) async {
    final db = await _databaseService.database;

    final result = await db.rawQuery(
      '''
      SELECT COUNT(*) AS count
      FROM ${AttendanceRecordTable.tableName}
      WHERE ${AttendanceRecordTable.lectureSessionId} = ?
      ''',
      [lectureSessionId],
    );

    return (result.first['count'] as int?) ?? 0;
  }

  Future<int> deleteAttendanceRecord(int recordId) async {
    final db = await _databaseService.database;

    return db.delete(
      AttendanceRecordTable.tableName,
      where: '${AttendanceRecordTable.id} = ?',
      whereArgs: [recordId],
    );
  }

  Future<AttendanceVerificationResult> verifyStudentAttendance({
    required Course course,
    required String admissionNumber,
  }) async {
    final student = await _studentService.getStudentByAdmissionNumber(
      admissionNumber,
    );

    if (student == null) {
      return const AttendanceVerificationResult(
        status: AttendanceVerificationResultStatus.studentNotFound,
        message: 'No student was found with this admission number.',
      );
    }

    if (student.id == null) {
      return AttendanceVerificationResult(
        status: AttendanceVerificationResultStatus.invalidStudent,
        student: student,
        message: 'The student record is invalid.',
      );
    }

    if (course.id == null) {
      return AttendanceVerificationResult(
        status: AttendanceVerificationResultStatus.error,
        student: student,
        message: 'The selected course is invalid.',
      );
    }

    final isEnrolled = await _courseEnrollmentService.isStudentEnrolled(
      courseId: course.id!,
      studentId: student.id!,
    );

    if (!isEnrolled) {
      return AttendanceVerificationResult(
        status: AttendanceVerificationResultStatus.studentNotEnrolled,
        student: student,
        message: 'This student is not enrolled in the selected course.',
      );
    }

    final courseStudentId = await _courseEnrollmentService.getCourseStudentId(
      courseId: course.id!,
      studentId: student.id!,
    );

    if (courseStudentId == null) {
      return AttendanceVerificationResult(
        status: AttendanceVerificationResultStatus.studentNotEnrolled,
        student: student,
        message:
            'This student has no enrollment record for the selected course.',
      );
    }

    final db = await _databaseService.database;

    final result = await db.rawQuery(
      '''
    SELECT
      ls.*,
      ar.${AttendanceRecordTable.id} AS attendance_record_id,
      ar.${AttendanceRecordTable.status} AS attendance_status,
      ar.${AttendanceRecordTable.scannedAt} AS attendance_scanned_at
    FROM ${LectureSessionTable.tableName} ls

    LEFT JOIN ${AttendanceRecordTable.tableName} ar
      ON ar.${AttendanceRecordTable.lectureSessionId} =
         ls.${LectureSessionTable.id}
      AND ar.${AttendanceRecordTable.courseStudentId} = ?

    WHERE ls.${LectureSessionTable.courseId} = ?

    ORDER BY
      ls.${LectureSessionTable.lectureDate} ASC,
      ls.${LectureSessionTable.sessionNumber} ASC
    ''',
      [courseStudentId, course.id!],
    );

    final sessions = result.map((row) {
      final lectureSession = LectureSession.fromMap(row);

      final attendanceRecordId = row['attendance_record_id'] as int?;

      final scannedAtValue = row['attendance_scanned_at'] as String?;

      return AttendanceVerificationSession(
        lectureSession: lectureSession,
        isPresent: attendanceRecordId != null,
        scannedAt: scannedAtValue == null
            ? null
            : DateTime.parse(scannedAtValue),
      );
    }).toList();

    return AttendanceVerificationResult(
      status: AttendanceVerificationResultStatus.success,
      verification: AttendanceVerification(
        student: student,
        course: course,
        sessions: sessions,
      ),
      student: student,
    );
  }
}

class _AlreadyAttendedException implements Exception {}
