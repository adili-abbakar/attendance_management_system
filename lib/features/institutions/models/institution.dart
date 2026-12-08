import 'package:attendance_management_system/features/institutions/tables/institution_table.dart';

class Institution {
  final int? id;
  final String uuid;
  final String name;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const Institution({
    this.id,
    required this.uuid,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  factory Institution.fromMap(Map<String, dynamic> map) {
    return Institution(
      id: map[InstitutionTable.id] as int?,
      uuid: map[InstitutionTable.uuid] as String,
      name: map[InstitutionTable.name] as String,
      createdAt: DateTime.parse(map[InstitutionTable.createdAt] as String),
      updatedAt: DateTime.parse(map[InstitutionTable.updatedAt] as String),
      deletedAt: map[InstitutionTable.deletedAt] != null
          ? DateTime.parse(map[InstitutionTable.deletedAt] as String)
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      InstitutionTable.id: id,
      InstitutionTable.uuid: uuid,
      InstitutionTable.name: name,
      InstitutionTable.createdAt: createdAt.toIso8601String(),
      InstitutionTable.updatedAt: updatedAt.toIso8601String(),
      InstitutionTable.deletedAt: deletedAt?.toIso8601String(),
    };
  }
}
