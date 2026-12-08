import 'package:attendance_management_system/features/departments/tables/department_table.dart';

class Department {
  final int? id;
  final String uuid;
  final String name;
  final int facultyId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const Department({
    this.id,
    required this.uuid,
    required this.name,
    required this.facultyId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  factory Department.fromMap(Map<String, dynamic> map) {
    return Department(
      id: map[DepartmentTable.id] as int?,
      uuid: map[DepartmentTable.uuid] as String,
      name: map[DepartmentTable.name] as String,
      facultyId: map[DepartmentTable.facultyId] as int,
      createdAt: DateTime.parse(map[DepartmentTable.createdAt] as String),
      updatedAt: DateTime.parse(map[DepartmentTable.updatedAt] as String),
      deletedAt: map[DepartmentTable.deletedAt] != null
          ? DateTime.parse(map[DepartmentTable.deletedAt] as String)
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      DepartmentTable.id: id,
      DepartmentTable.uuid: uuid,
      DepartmentTable.name: name,
      DepartmentTable.facultyId: facultyId,
      DepartmentTable.createdAt: createdAt.toIso8601String(),
      DepartmentTable.updatedAt: updatedAt.toIso8601String(),
      DepartmentTable.deletedAt: deletedAt?.toIso8601String(),
    };
  }
}
