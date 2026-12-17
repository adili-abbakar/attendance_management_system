import 'package:attendance_management_system/features/semesters/tables/semester_table.dart';

class Semester {
  final int? id;
  final String uuid;
  final int academicSessionId;
  final int value;
  final String name;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const Semester({
    this.id,
    required this.uuid,
    required this.academicSessionId,
    required this.value,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  factory Semester.fromMap(Map<String, dynamic> map) {
    return Semester(
      id: map[SemesterTable.id] as int?,
      uuid: map[SemesterTable.uuid] as String,
      academicSessionId: map[SemesterTable.academicSessionId] as int,
      value: map[SemesterTable.value] as int,
      name: map[SemesterTable.name] as String,
      createdAt: DateTime.parse(map[SemesterTable.createdAt] as String),
      updatedAt: DateTime.parse(map[SemesterTable.updatedAt] as String),
      deletedAt: map[SemesterTable.deletedAt] != null
          ? DateTime.parse(map[SemesterTable.deletedAt] as String)
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      SemesterTable.id: id,
      SemesterTable.uuid: uuid,
      SemesterTable.academicSessionId: academicSessionId,
      SemesterTable.value: value,
      SemesterTable.name: name,
      SemesterTable.createdAt: createdAt.toIso8601String(),
      SemesterTable.updatedAt: updatedAt.toIso8601String(),
      SemesterTable.deletedAt: deletedAt?.toIso8601String(),
    };
  }
}
