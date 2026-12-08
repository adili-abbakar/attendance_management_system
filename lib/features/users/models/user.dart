import 'package:attendance_management_system/features/users/tables/user_table.dart';

class User {
  final int? id;
  final String uuid;
  final String name;
  final String email;
  final bool isSuperUser;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const User({
    this.id,
    required this.uuid,
    required this.name,
    required this.email,
    this.isSuperUser = false,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map[UserTable.id] as int?,
      uuid: map[UserTable.uuid] as String,
      name: map[UserTable.name] as String,
      email: map[UserTable.email] as String,
      isSuperUser: (map[UserTable.isSuperUser] as int) == 1,
      createdAt: DateTime.parse(map[UserTable.createdAt] as String),
      updatedAt: DateTime.parse(map[UserTable.updatedAt] as String),
      deletedAt: map[UserTable.deletedAt] != null
          ? DateTime.parse(map[UserTable.deletedAt] as String)
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      UserTable.id: id,
      UserTable.uuid: uuid,
      UserTable.name: name,
      UserTable.email: email,
      UserTable.isSuperUser: isSuperUser ? 1 : 0,
      UserTable.createdAt: createdAt.toIso8601String(),
      UserTable.updatedAt: updatedAt.toIso8601String(),
      UserTable.deletedAt: deletedAt?.toIso8601String(),
    };
  }
}
