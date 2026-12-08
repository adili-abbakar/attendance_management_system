import 'package:attendance_management_system/features/academic_programs/tables/academic_program_table.dart';

class AcademicProgram {
  final int? id;
  final String uuid;
  final String name;
  final int departmentId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const AcademicProgram({
    this.id,
    required this.uuid,
    required this.name,
    required this.departmentId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  factory AcademicProgram.fromMap(Map<String, dynamic> map) {
    return AcademicProgram(
      id: map[AcademicProgramTable.id] as int?,
      uuid: map[AcademicProgramTable.uuid] as String,
      name: map[AcademicProgramTable.name] as String,
      departmentId: map[AcademicProgramTable.departmentId] as int,
      createdAt: DateTime.parse(map[AcademicProgramTable.createdAt] as String),
      updatedAt: DateTime.parse(map[AcademicProgramTable.updatedAt] as String),
      deletedAt: map[AcademicProgramTable.deletedAt] != null
          ? DateTime.parse(map[AcademicProgramTable.deletedAt] as String)
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      AcademicProgramTable.id: id,
      AcademicProgramTable.uuid: uuid,
      AcademicProgramTable.name: name,
      AcademicProgramTable.departmentId: departmentId,
      AcademicProgramTable.createdAt: createdAt.toIso8601String(),
      AcademicProgramTable.updatedAt: updatedAt.toIso8601String(),
      AcademicProgramTable.deletedAt: deletedAt?.toIso8601String(),
    };
  }
}
