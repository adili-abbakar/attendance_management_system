import 'package:attendance_management_system/features/courses/tables/course_table.dart';

class Course {
  final int? id;
  final String uuid;
  final String code;
  final String title;
  final int levelId;
  final String? levelName;
  final int? studentCount;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const Course({
    this.id,
    required this.uuid,
    required this.code,
    required this.title,
    required this.levelId,
    this.levelName,
    this.studentCount = 0,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  Course copyWith({
    int? id,
    String? uuid,
    String? code,
    String? title,
    int? levelId,
    String? levelName,
    int? studentCount,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) {
    return Course(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      code: code ?? this.code,
      title: title ?? this.title,
      levelId: levelId ?? this.levelId,
      levelName: levelName ?? this.levelName,
      studentCount: studentCount ?? this.studentCount,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  factory Course.fromMap(Map<String, dynamic> map) {
    return Course(
      id: map[CourseTable.id] as int?,
      uuid: map[CourseTable.uuid] as String,
      code: map[CourseTable.code] as String,
      title: map[CourseTable.title] as String,
      levelId: map[CourseTable.levelId] as int,
      levelName: map['level_name'] as String?,
      studentCount: (map['student_count'] as int?) ?? 0,
      isActive: (map[CourseTable.isActive] as int) == 1,
      createdAt: DateTime.parse(map[CourseTable.createdAt] as String),
      updatedAt: DateTime.parse(map[CourseTable.updatedAt] as String),
      deletedAt: map[CourseTable.deletedAt] != null
          ? DateTime.parse(map[CourseTable.deletedAt] as String)
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      CourseTable.id: id,
      CourseTable.uuid: uuid,
      CourseTable.code: code,
      CourseTable.title: title,
      CourseTable.levelId: levelId,
      CourseTable.isActive: isActive ? 1 : 0,
      CourseTable.createdAt: createdAt.toIso8601String(),
      CourseTable.updatedAt: updatedAt.toIso8601String(),
      CourseTable.deletedAt: deletedAt?.toIso8601String(),
    };
  }

  factory Course.empty() {
    final now = DateTime.now();
    return Course(
      uuid: '',
      code: '',
      title: '',
      levelId: 1,
      isActive: true,
      createdAt: now,
      updatedAt: now,
    );
  }
}
