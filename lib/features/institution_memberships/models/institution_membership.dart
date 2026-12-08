import 'package:attendance_management_system/features/institution_memberships/tables/institution_membership_table.dart';

class InstitutionMembership {
  final int? id;
  final String uuid;
  final int userId;
  final int institutionId;
  final String role;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const InstitutionMembership({
    this.id,
    required this.uuid,
    required this.userId,
    required this.institutionId,
    required this.role,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  factory InstitutionMembership.fromMap(Map<String, dynamic> map) {
    return InstitutionMembership(
      id: map[InstitutionMembershipTable.id] as int?,
      uuid: map[InstitutionMembershipTable.uuid] as String,
      userId: map[InstitutionMembershipTable.userId] as int,
      institutionId: map[InstitutionMembershipTable.institutionId] as int,
      role: map[InstitutionMembershipTable.role] as String,
      status: map[InstitutionMembershipTable.status] as String,
      createdAt: DateTime.parse(map[InstitutionMembershipTable.createdAt] as String),
      updatedAt: DateTime.parse(map[InstitutionMembershipTable.updatedAt] as String),
      deletedAt: map[InstitutionMembershipTable.deletedAt] != null
          ? DateTime.parse(map[InstitutionMembershipTable.deletedAt] as String)
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      InstitutionMembershipTable.id: id,
      InstitutionMembershipTable.uuid: uuid,
      InstitutionMembershipTable.userId: userId,
      InstitutionMembershipTable.institutionId: institutionId,
      InstitutionMembershipTable.role: role,
      InstitutionMembershipTable.status: status,
      InstitutionMembershipTable.createdAt: createdAt.toIso8601String(),
      InstitutionMembershipTable.updatedAt: updatedAt.toIso8601String(),
      InstitutionMembershipTable.deletedAt: deletedAt?.toIso8601String(),
    };
  }
}
