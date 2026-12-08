import 'package:attendance_management_system/features/attendance/attendance/tables/attendance_record_table.dart';

enum AttendanceRecordStatus { present }

class AttendanceRecord {
  final int? id;
  final String uuid;
  final int courseStudentId;
  final int lectureSessionId;
  final AttendanceRecordStatus status;
  final DateTime scannedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const AttendanceRecord({
    this.id,
    required this.uuid,
    required this.courseStudentId,
    required this.lectureSessionId,
    required this.status,
    required this.scannedAt,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  factory AttendanceRecord.fromMap(Map<String, dynamic> map) {
    return AttendanceRecord(
      id: map[AttendanceRecordTable.id] as int?,
      uuid: map[AttendanceRecordTable.uuid] as String,
      courseStudentId: map[AttendanceRecordTable.courseStudentId] as int,
      lectureSessionId: map[AttendanceRecordTable.lectureSessionId] as int,
      status: AttendanceRecordStatus.values.firstWhere(
        (value) => value.name == map[AttendanceRecordTable.status],
        orElse: () => AttendanceRecordStatus.present,
      ),
      scannedAt: DateTime.parse(map[AttendanceRecordTable.scannedAt] as String),
      createdAt: DateTime.parse(map[AttendanceRecordTable.createdAt] as String),
      updatedAt: DateTime.parse(map[AttendanceRecordTable.updatedAt] as String),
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
      AttendanceRecordTable.status: status.name,
      AttendanceRecordTable.scannedAt: scannedAt.toIso8601String(),
      AttendanceRecordTable.createdAt: createdAt.toIso8601String(),
      AttendanceRecordTable.updatedAt: updatedAt.toIso8601String(),
      AttendanceRecordTable.deletedAt: deletedAt?.toIso8601String(),
    };
  }

  AttendanceRecord copyWith({
    int? id,
    String? uuid,
    int? courseStudentId,
    int? lectureSessionId,
    AttendanceRecordStatus? status,
    DateTime? scannedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) {
    return AttendanceRecord(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      courseStudentId: courseStudentId ?? this.courseStudentId,
      lectureSessionId: lectureSessionId ?? this.lectureSessionId,
      status: status ?? this.status,
      scannedAt: scannedAt ?? this.scannedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }
}
