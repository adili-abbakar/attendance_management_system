import 'package:attendance_management_system/core/utils/uuid_util.dart';
import 'package:attendance_management_system/features/students/tables/student_table.dart';

class Student {
  final int? id;
  final String uuid;
  final String admissionNumber;
  final String fullName;
  final int institutionId;
  final int academicProgramId;
  final int? admissionSessionId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const Student({
    this.id,
    required this.uuid,
    required this.admissionNumber,
    required this.fullName,
    required this.institutionId,
    required this.academicProgramId,
    this.admissionSessionId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  Student copyWith({
    int? id,
    String? uuid,
    String? admissionNumber,
    String? fullName,
    int? institutionId,
    int? academicProgramId,
    int? admissionSessionId,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) {
    return Student(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      admissionNumber: admissionNumber ?? this.admissionNumber,
      fullName: fullName ?? this.fullName,
      institutionId: institutionId ?? this.institutionId,
      academicProgramId: academicProgramId ?? this.academicProgramId,
      admissionSessionId: admissionSessionId ?? this.admissionSessionId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  factory Student.create({
    required String admissionNumber,
    required String fullName,
    required int institutionId,
    required int academicProgramId,
    int? admissionSessionId,
  }) {
    final now = DateTime.now();
    return Student(
      uuid: UuidUtil.generate(),
      admissionNumber: admissionNumber,
      fullName: fullName,
      institutionId: institutionId,
      academicProgramId: academicProgramId,
      admissionSessionId: admissionSessionId,
      createdAt: now,
      updatedAt: now,
    );
  }

  factory Student.fromMap(Map<String, dynamic> map) {
    return Student(
      id: map[StudentTable.id] as int?,
      uuid: map[StudentTable.uuid] as String,
      admissionNumber: map[StudentTable.admissionNumber] as String,
      fullName: map[StudentTable.fullName] as String,
      institutionId: map[StudentTable.institutionId] as int,
      academicProgramId: map[StudentTable.academicProgramId] as int,
      admissionSessionId: map[StudentTable.admissionSessionId] as int?,
      createdAt: DateTime.parse(map[StudentTable.createdAt] as String),
      updatedAt: DateTime.parse(map[StudentTable.updatedAt] as String),
      deletedAt: map[StudentTable.deletedAt] != null
          ? DateTime.parse(map[StudentTable.deletedAt] as String)
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      StudentTable.id: id,
      StudentTable.uuid: uuid,
      StudentTable.admissionNumber: admissionNumber,
      StudentTable.fullName: fullName,
      StudentTable.institutionId: institutionId,
      StudentTable.academicProgramId: academicProgramId,
      StudentTable.admissionSessionId: admissionSessionId,
      StudentTable.createdAt: createdAt.toIso8601String(),
      StudentTable.updatedAt: updatedAt.toIso8601String(),
      StudentTable.deletedAt: deletedAt?.toIso8601String(),
    };
  }

  factory Student.empty() {
    final now = DateTime.now();
    return Student(
      uuid: '',
      admissionNumber: '',
      fullName: '',
      institutionId: 1,
      academicProgramId: 1,
      createdAt: now,
      updatedAt: now,
    );
  }
}
