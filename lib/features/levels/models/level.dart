import 'package:attendance_management_system/features/levels/tables/level_table.dart';

class Level {
  final int? id;
  final String uuid;
  final String name;
  final int? academicProgramId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const Level({
    this.id,
    required this.uuid,
    required this.name,
    this.academicProgramId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  Level copyWith({
    int? id,
    String? uuid,
    String? name,
    int? academicProgramId,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) {
    return Level(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      name: name ?? this.name,
      academicProgramId: academicProgramId ?? this.academicProgramId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  factory Level.fromMap(Map<String, dynamic> map) {
    return Level(
      id: map[LevelTable.id] as int?,
      uuid: map[LevelTable.uuid] as String,
      name: map[LevelTable.name] as String,
      academicProgramId: map[LevelTable.academicProgramId] as int?,
      createdAt: DateTime.parse(map[LevelTable.createdAt] as String),
      updatedAt: DateTime.parse(map[LevelTable.updatedAt] as String),
      deletedAt: map[LevelTable.deletedAt] != null
          ? DateTime.parse(map[LevelTable.deletedAt] as String)
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      LevelTable.id: id,
      LevelTable.uuid: uuid,
      LevelTable.name: name,
      LevelTable.academicProgramId: academicProgramId,
      LevelTable.createdAt: createdAt.toIso8601String(),
      LevelTable.updatedAt: updatedAt.toIso8601String(),
      LevelTable.deletedAt: deletedAt?.toIso8601String(),
    };
  }

  factory Level.empty() {
    final now = DateTime.now();
    return Level(
      uuid: '',
      name: '',
      createdAt: now,
      updatedAt: now,
    );
  }
}
