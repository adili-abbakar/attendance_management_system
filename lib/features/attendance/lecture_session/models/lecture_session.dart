import 'package:attendance_management_system/features/attendance/lecture_session/tables/lecture_session_table.dart';

enum LectureSessionStatus { scheduled, active, completed }

class LectureSession {
  final int? id;
  final String uuid;
  final int courseId;
  final int semesterId;
  final int institutionMembershipId;
  final int sessionNumber;
  final int weekNumber;
  final DateTime lectureDate;
  final String fromTime;
  final String toTime;
  final String? startAt;
  final String? endAt;
  final int durationMinutes;
  final LectureSessionStatus status;
  final DateTime? startedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const LectureSession({
    this.id,
    required this.uuid,
    required this.courseId,
    required this.semesterId,
    required this.institutionMembershipId,
    required this.sessionNumber,
    required this.weekNumber,
    required this.lectureDate,
    required this.fromTime,
    required this.toTime,
    this.startAt,
    this.endAt,
    required this.durationMinutes,
    required this.status,
    this.startedAt,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  factory LectureSession.fromMap(Map<String, dynamic> map) {
    return LectureSession(
      id: map[LectureSessionTable.id] as int?,
      uuid: map[LectureSessionTable.uuid] as String,
      courseId: map[LectureSessionTable.courseId] as int,
      semesterId: map[LectureSessionTable.semesterId] as int,
      institutionMembershipId: map[LectureSessionTable.institutionMembershipId] as int,
      sessionNumber: map[LectureSessionTable.sessionNumber] as int,
      weekNumber: map[LectureSessionTable.weekNumber] as int,
      lectureDate: DateTime.parse(map[LectureSessionTable.lectureDate] as String),
      fromTime: map[LectureSessionTable.fromTime] as String,
      toTime: map[LectureSessionTable.toTime] as String,
      startAt: map[LectureSessionTable.startAt] as String?,
      endAt: map[LectureSessionTable.endAt] as String?,
      durationMinutes: map[LectureSessionTable.durationMinutes] as int,
      status: LectureSessionStatus.values.firstWhere(
        (value) => value.name == map[LectureSessionTable.status],
        orElse: () => LectureSessionStatus.scheduled,
      ),
      startedAt: map[LectureSessionTable.startedAt] != null
          ? DateTime.parse(map[LectureSessionTable.startedAt] as String)
          : null,
      createdAt: DateTime.parse(map[LectureSessionTable.createdAt] as String),
      updatedAt: DateTime.parse(map[LectureSessionTable.updatedAt] as String),
      deletedAt: map[LectureSessionTable.deletedAt] != null
          ? DateTime.parse(map[LectureSessionTable.deletedAt] as String)
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      LectureSessionTable.id: id,
      LectureSessionTable.uuid: uuid,
      LectureSessionTable.courseId: courseId,
      LectureSessionTable.semesterId: semesterId,
      LectureSessionTable.institutionMembershipId: institutionMembershipId,
      LectureSessionTable.sessionNumber: sessionNumber,
      LectureSessionTable.weekNumber: weekNumber,
      LectureSessionTable.lectureDate: lectureDate.toIso8601String(),
      LectureSessionTable.fromTime: fromTime,
      LectureSessionTable.toTime: toTime,
      LectureSessionTable.startAt: startAt,
      LectureSessionTable.endAt: endAt,
      LectureSessionTable.durationMinutes: durationMinutes,
      LectureSessionTable.status: status.name,
      LectureSessionTable.startedAt: startedAt?.toIso8601String(),
      LectureSessionTable.createdAt: createdAt.toIso8601String(),
      LectureSessionTable.updatedAt: updatedAt.toIso8601String(),
      LectureSessionTable.deletedAt: deletedAt?.toIso8601String(),
    };
  }

  LectureSession copyWith({
    int? id,
    String? uuid,
    int? courseId,
    int? semesterId,
    int? institutionMembershipId,
    int? sessionNumber,
    int? weekNumber,
    DateTime? lectureDate,
    String? fromTime,
    String? toTime,
    String? startAt,
    String? endAt,
    int? durationMinutes,
    LectureSessionStatus? status,
    DateTime? startedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) {
    return LectureSession(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      courseId: courseId ?? this.courseId,
      semesterId: semesterId ?? this.semesterId,
      institutionMembershipId: institutionMembershipId ?? this.institutionMembershipId,
      sessionNumber: sessionNumber ?? this.sessionNumber,
      weekNumber: weekNumber ?? this.weekNumber,
      lectureDate: lectureDate ?? this.lectureDate,
      fromTime: fromTime ?? this.fromTime,
      toTime: toTime ?? this.toTime,
      startAt: startAt ?? this.startAt,
      endAt: endAt ?? this.endAt,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      status: status ?? this.status,
      startedAt: startedAt ?? this.startedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  String get lectureSessionName => 'Lecture Session $sessionNumber';

  bool get isScheduled => status == LectureSessionStatus.scheduled;

  bool get isActive => status == LectureSessionStatus.active;

  bool get isCompleted => status == LectureSessionStatus.completed;
}
