import 'dart:io';

import 'package:attendance_management_system/features/academic_programs/tables/academic_program_table.dart';
import 'package:attendance_management_system/features/academic_session/tables/academic_session_table.dart';
import 'package:attendance_management_system/features/departments/tables/department_table.dart';
import 'package:attendance_management_system/features/faculties/tables/faculty_table.dart';
import 'package:attendance_management_system/features/institution_memberships/tables/institution_membership_table.dart';
import 'package:attendance_management_system/features/institutions/tables/institution_table.dart';
import 'package:attendance_management_system/features/semesters/tables/semester_table.dart';
import 'package:attendance_management_system/features/users/tables/user_table.dart';
import 'package:attendance_management_system/features/attendance/attendance/tables/attendance_record_table.dart';
import 'package:attendance_management_system/features/attendance/lecture_session/tables/lecture_session_table.dart';
import 'package:attendance_management_system/features/courses/enrollments/tables/course_student_table.dart';
import 'package:attendance_management_system/features/courses/tables/course_table.dart';
import 'package:attendance_management_system/features/levels/tables/level_table.dart';
import 'package:attendance_management_system/features/students/tables/student_table.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:attendance_management_system/features/auth/tables/auth_token_table.dart';

class DatabaseService {
  DatabaseService._();

  static final DatabaseService instance = DatabaseService._();

  static Database? _database;

  static const String _databaseName = 'attendance_management.db';

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initializeDatabase();

    return _database!;
  }

  /// Returns a writable database location for the current platform.
  Future<String> _getDatabasePath() async {
    String directoryPath;

    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      // Desktop: Store the database in the user's application support folder.
      final directory = await getApplicationSupportDirectory();

      directoryPath = directory.path;
    } else {
      // Android and iOS: Use their standard SQLite database directory.
      directoryPath = await getDatabasesPath();
    }

    // Ensure the directory exists.
    await Directory(directoryPath).create(recursive: true);

    return join(directoryPath, _databaseName);
  }

  Future<Database> _initializeDatabase() async {
    final path = await _getDatabasePath();

    return await openDatabase(
      path,
      version: 6,

      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },

      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute(InstitutionTable.createTable);
    await db.execute(UserTable.createTable);
    await db.execute(InstitutionMembershipTable.createTable);
    await db.execute(FacultyTable.createTable);
    await db.execute(DepartmentTable.createTable);
    await db.execute(AcademicProgramTable.createTable);
    await db.execute(LevelTable.createTable);
    await db.execute(AcademicSessionTable.createTable);
    await db.execute(SemesterTable.createTable);
    await db.execute(CourseTable.createTable);
    await db.execute(StudentTable.createTable);
    await db.execute(CourseStudentTable.createTable);
    await db.execute(LectureSessionTable.createTable);
    await db.execute(AttendanceRecordTable.createTable);
    await db.execute(AuthTokenTable.createTable);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 5) {
      await db.execute(AuthTokenTable.createTable);
    }


    if (oldVersion < 4) {
      // Create new tables first (order matters for FKs).
      await db.execute(InstitutionTable.createTable);
      await db.execute(UserTable.createTable);
      await db.execute(InstitutionMembershipTable.createTable);
      await db.execute(FacultyTable.createTable);
      await db.execute(DepartmentTable.createTable);
      await db.execute(AcademicProgramTable.createTable);
      await db.execute(SemesterTable.createTable);

      // Note: full table rebuilds with UUID backfill and column changes
      // are handled in a follow-up migration pass; existing v3 tables
      // remain readable. New columns are added where safely possible.
    }

    if (oldVersion < 3) {
      await db.execute('DROP TABLE IF EXISTS users');
    }

    if (oldVersion < 2) {
      await db.execute('''
        CREATE TEMP TABLE _students_before_activity_removal AS
        SELECT id, admission_number, full_name, created_at, updated_at
        FROM students
      ''');

      await db.execute('''
        CREATE TEMP TABLE _course_students_before_activity_removal AS
        SELECT * FROM ${CourseStudentTable.tableName}
      ''');

      await db.execute('''
        CREATE TEMP TABLE _attendance_records_before_activity_removal AS
        SELECT * FROM ${AttendanceRecordTable.tableName}
      ''');

      await db.execute(AttendanceRecordTable.dropTable);

      await db.execute('DROP TABLE ${CourseStudentTable.tableName}');

      await db.execute(StudentTable.dropTable);

      await db.execute(StudentTable.createTable);

      await db.execute('''
        INSERT INTO ${StudentTable.tableName}
          (${StudentTable.id}, ${StudentTable.admissionNumber},
           ${StudentTable.fullName}, ${StudentTable.createdAt},
           ${StudentTable.updatedAt})
        SELECT id, admission_number, full_name, created_at, updated_at
        FROM _students_before_activity_removal
      ''');

      await db.execute(CourseStudentTable.createTable);

      await db.execute('''
        INSERT INTO ${CourseStudentTable.tableName}
        SELECT * FROM _course_students_before_activity_removal
      ''');

      await db.execute(AttendanceRecordTable.createTable);

      await db.execute('''
        INSERT INTO ${AttendanceRecordTable.tableName}
        SELECT * FROM _attendance_records_before_activity_removal
      ''');

      await db.execute(
        'DROP TABLE _attendance_records_before_activity_removal',
      );

      await db.execute('DROP TABLE _course_students_before_activity_removal');

      await db.execute('DROP TABLE _students_before_activity_removal');
    }

    if (oldVersion < 6) {
      await db.execute('CREATE TEMP TABLE _attendance_records_v6 AS SELECT id, uuid, course_student_id, lecture_session_id, status, created_at, deleted_at FROM ${AttendanceRecordTable.tableName}');
      await db.execute(AttendanceRecordTable.dropTable);
      await db.execute(AttendanceRecordTable.createTable);
      await db.execute('INSERT INTO ${AttendanceRecordTable.tableName} (id, uuid, course_student_id, lecture_session_id, status, created_at, deleted_at) SELECT id, uuid, course_student_id, lecture_session_id, status, created_at, deleted_at FROM _attendance_records_v6');
      await db.execute('DROP TABLE _attendance_records_v6');
    }
  }

  Future<void> closeDatabase() async {
    if (_database == null) return;

    await _database!.close();

    _database = null;
  }

  Future<void> deleteDatabaseFile() async {
    // Close the database before deleting it.
    await closeDatabase();

    final path = await _getDatabasePath();

    await deleteDatabase(path);
  }
}
