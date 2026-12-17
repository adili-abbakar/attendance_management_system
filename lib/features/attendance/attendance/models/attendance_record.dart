import 'package:attendance_management_system/features/attendance/attendance/tables/attendance_record_table.dart';

class AttendanceRecord {
  final int? id;
  final String uuid;
  final int courseStudentId;
  final int lectureSessionId;
  final DateTime createdAt;
  final DateTime? deletedAt;

  const AttendanceRecord({
    this.id,
    required this.uuid,
    required this.courseStudentId,
    required this.lectureSessionId,
    required this.createdAt,
    this.deletedAt,
  });

  factory AttendanceRecord.fromMap(Map<String, dynamic> map) {
    return AttendanceRecord(
      id: map[AttendanceRecordTable.id] as int?,
      uuid: map[AttendanceRecordTable.uuid] as String,
      courseStudentId: map[AttendanceRecordTable.courseStudentId] as int,
      lectureSessionId: map[AttendanceRecordTable.lectureSessionId] as int,
      createdAt: DateTime.parse(map[AttendanceRecordTable.createdAt] as String),
      deletedAt: map[AttendanceRecordTable.deletedAt] != null
          ? DateTime.parse(map[AttendanceRecordTable.deletedAt] as String)
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      AttendanceRecordTable.id: id,
      AttendanceRecordTable.uuid: uuid,
      AttendanceRecordTable.courseStudentId: courseStudentId,
      AttendanceRecordTable.lectureSessionId: lectureSessionId,
      AttendanceRecordTable.createdAt: createdAt.toIso8601String(),
      AttendanceRecordTable.deletedAt: deletedAt?.toIso8601String(),
    };
  }

  AttendanceRecord copyWith({
    int? id,
    String? uuid,
    int? courseStudentId,
    int? lectureSessionId,
    DateTime? createdAt,
    DateTime? deletedAt,
  }) {
    return AttendanceRecord(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      courseStudentId: courseStudentId ?? this.courseStudentId,
      lectureSessionId: lectureSessionId ?? this.lectureSessionId,
      createdAt: createdAt ?? this.createdAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }
}
