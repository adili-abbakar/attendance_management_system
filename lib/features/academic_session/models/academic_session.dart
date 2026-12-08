import 'package:attendance_management_system/features/academic_session/tables/academic_session_table.dart';

class AcademicSession {
  final int? id;
  final String uuid;
  final String name;
  final int? institutionId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const AcademicSession({
    this.id,
    required this.uuid,
    required this.name,
    this.institutionId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  AcademicSession copyWith({
    int? id,
    String? uuid,
    String? name,
    int? institutionId,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) {
    return AcademicSession(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      name: name ?? this.name,
      institutionId: institutionId ?? this.institutionId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  factory AcademicSession.fromMap(Map<String, dynamic> map) {
    return AcademicSession(
      id: map[AcademicSessionTable.id] as int?,
      uuid: map[AcademicSessionTable.uuid] as String,
      name: map[AcademicSessionTable.name] as String,
      institutionId: map[AcademicSessionTable.institutionId] as int?,
      createdAt: DateTime.parse(map[AcademicSessionTable.createdAt] as String),
      updatedAt: DateTime.parse(map[AcademicSessionTable.updatedAt] as String),
      deletedAt: map[AcademicSessionTable.deletedAt] != null
          ? DateTime.parse(map[AcademicSessionTable.deletedAt] as String)
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      AcademicSessionTable.id: id,
      AcademicSessionTable.uuid: uuid,
      AcademicSessionTable.name: name,
      AcademicSessionTable.institutionId: institutionId,
      AcademicSessionTable.createdAt: createdAt.toIso8601String(),
      AcademicSessionTable.updatedAt: updatedAt.toIso8601String(),
      AcademicSessionTable.deletedAt: deletedAt?.toIso8601String(),
    };
  }

  factory AcademicSession.empty() {
    final now = DateTime.now();
    return AcademicSession(
      uuid: '',
      name: '',
      createdAt: now,
      updatedAt: now,
    );
  }
}
