import 'package:attendance_management_system/core/utils/uuid_util.dart';
import 'package:attendance_management_system/features/courses/enrollments/tables/course_student_table.dart';

class CourseStudent {
  final int? id;
  final String uuid;
  final int courseId;
  final int studentId;
  final int semesterId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const CourseStudent({
    this.id,
    required this.uuid,
    required this.courseId,
    required this.studentId,
    required this.semesterId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  factory CourseStudent.create({
    required int courseId,
    required int studentId,
    required int semesterId,
  }) {
    final now = DateTime.now();
    return CourseStudent(
      uuid: UuidUtil.generate(),
      courseId: courseId,
      studentId: studentId,
      semesterId: semesterId,
      createdAt: now,
      updatedAt: now,
    );
  }

  CourseStudent copyWith({
    int? id,
    String? uuid,
    int? courseId,
    int? studentId,
    int? semesterId,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) {
    return CourseStudent(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      courseId: courseId ?? this.courseId,
      studentId: studentId ?? this.studentId,
      semesterId: semesterId ?? this.semesterId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  factory CourseStudent.fromMap(Map<String, dynamic> map) {
    return CourseStudent(
      id: map[CourseStudentTable.id] as int?,
      uuid: map[CourseStudentTable.uuid] as String,
      courseId: map[CourseStudentTable.courseId] as int,
      studentId: map[CourseStudentTable.studentId] as int,
      semesterId: map[CourseStudentTable.semesterId] as int,
      createdAt: DateTime.parse(map[CourseStudentTable.createdAt] as String),
      updatedAt: DateTime.parse(map[CourseStudentTable.updatedAt] as String),
      deletedAt: map[CourseStudentTable.deletedAt] != null
          ? DateTime.parse(map[CourseStudentTable.deletedAt] as String)
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      CourseStudentTable.id: id,
      CourseStudentTable.uuid: uuid,
      CourseStudentTable.courseId: courseId,
      CourseStudentTable.studentId: studentId,
      CourseStudentTable.semesterId: semesterId,
      CourseStudentTable.createdAt: createdAt.toIso8601String(),
      CourseStudentTable.updatedAt: updatedAt.toIso8601String(),
      CourseStudentTable.deletedAt: deletedAt?.toIso8601String(),
    };
  }
}
