import 'package:attendance_management_system/features/faculties/tables/faculty_table.dart';

class Faculty {
  final int? id;
  final String uuid;
  final String name;
  final int institutionId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const Faculty({
    this.id,
    required this.uuid,
    required this.name,
    required this.institutionId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  factory Faculty.fromMap(Map<String, dynamic> map) {
    return Faculty(
      id: map[FacultyTable.id] as int?,
      uuid: map[FacultyTable.uuid] as String,
      name: map[FacultyTable.name] as String,
      institutionId: map[FacultyTable.institutionId] as int,
      createdAt: DateTime.parse(map[FacultyTable.createdAt] as String),
      updatedAt: DateTime.parse(map[FacultyTable.updatedAt] as String),
      deletedAt: map[FacultyTable.deletedAt] != null
          ? DateTime.parse(map[FacultyTable.deletedAt] as String)
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      FacultyTable.id: id,
      FacultyTable.uuid: uuid,
      FacultyTable.name: name,
      FacultyTable.institutionId: institutionId,
      FacultyTable.createdAt: createdAt.toIso8601String(),
      FacultyTable.updatedAt: updatedAt.toIso8601String(),
      FacultyTable.deletedAt: deletedAt?.toIso8601String(),
    };
  }
}
