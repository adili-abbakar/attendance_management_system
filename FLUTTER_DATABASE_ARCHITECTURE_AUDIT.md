# UNIATTEND — FLUTTER DATABASE ARCHITECTURE AUDIT REPORT

**Project:** attendance_management_system (Flutter)
**Repository:** `/home/adili-abbakar/Projects/attendance_management_system`
**Branch:** `develop` (working tree clean)
**Audit type:** Read-only investigation — no files modified
**Date:** 2026-12-03
**Auditor:** Kilo

---

## 1. Executive Summary

This report presents a comprehensive audit of the UniAttend Flutter application's local SQLite database architecture. The investigation traced the actual database implementation (DDL in `*Table` classes, migration logic in `DatabaseService`, model serialization, service-layer business rules, and provider state management) rather than relying on assumptions or prior reports.

**Key findings:**

- **Database engine:** SQLite via `sqflite: ^2.4.2` and `sqflite_common_ffi: ^2.3.7+1` (desktop support).
- **Database file:** `attendance_management.db`, stored platform-specifically (Application Support on desktop; standard databases directory on mobile).
- **Schema version:** 3 (hardcoded in `DatabaseService`).
- **Tables implemented (7):** `levels`, `academic_sessions`, `courses`, `students`, `course_students`, `lecture_sessions`, `attendance_records`.
- **Tables missing entirely:** `institutions`, `faculties`, `departments`, `academic_programmes`, `semesters`, `lecturers`, `users`, `institution_memberships`.
- **Legacy artifact:** `users` table is referenced only by a `DROP TABLE IF EXISTS users` in the migration (line 79 of `database_service.dart`); it is never created in `onCreate`.
- **Foreign key enforcement:** Enabled via `PRAGMA foreign_keys = ON` in `onConfigure`.
- **Offline-first:** The app operates 100% offline against SQLite. No synchronization, outbox, change-feed, checkpoint, revision, or device tables exist.
- **Multi-institution support:** Absent. No `institution_id` column exists on any table. All data is stored in a single-tenant local database with no concept of institution boundaries.

**Overall assessment:** The database design is internally consistent for a single-institution, single-user, offline-first attendance system. It is **not** ready for multi-institution support or offline-first synchronization with a Laravel MySQL backend without significant schema changes.

---

## 2. Existing Database Architecture

### 2.1 Database Engine and Dependencies

- **Engine:** SQLite (embedded, file-based).
- **Flutter plugin:** `sqflite: ^2.4.2` (`pubspec.yaml` line 20).
- **Desktop FFI plugin:** `sqflite_common_ffi: ^2.3.7+1` (`pubspec.yaml` line 21).
- **Path utilities:** `path: ^1.9.1` (`pubspec.yaml` line 22), `path_provider: ^2.1.6` (`pubspec.yaml` line 49).
- **No ORM:** Raw SQL is used throughout. Table DDL is defined as Dart string constants in `*Table` classes.

### 2.2 Database Initialization and Connection Management

File: `lib/data/database/database_service.dart`

- **Singleton pattern:** `DatabaseService` is a private-constructor singleton (`instance` static field, line 17).
- **Connection caching:** A single `Database` instance is cached in static field `_database` (line 19) and returned by the `database` getter (lines 23–29).
- **Initialization:** `_initializeDatabase()` (lines 51–65) calls `openDatabase()` with:
  - `version: 3` (line 56)
  - `onConfigure`: sets `PRAGMA foreign_keys = ON` (line 59)
  - `onCreate: _onCreate` (line 62)
  - `onUpgrade: _onUpgrade` (line 63)
- **App startup:** `main.dart` line 35 calls `await DatabaseService.instance.database;` before `runApp()`, blocking startup until the database is open.

### 2.3 Database File Location and Naming Strategy

File: `lib/data/database/database_service.dart`, lines 21–49.

- **Database name:** `attendance_management.db` (line 21, `static const String _databaseName`).
- **Platform-specific directory:**
  - **Desktop (Windows/Linux/macOS):** `getApplicationSupportDirectory()` (line 37).
  - **Mobile (Android/iOS):** `getDatabasesPath()` (line 42).
- **Directory creation:** The target directory is created recursively if missing (line 46).
- **Full path:** `join(directoryPath, _databaseName)` (line 48).

### 2.4 Database Versioning and Migration Mechanism

File: `lib/data/database/database_service.dart`.

- **Current version:** `3` (line 56).
- **Migration handler:** `_onUpgrade(Database db, int oldVersion, int newVersion)` (lines 77–138).
- **Version blocks (two independent `if` statements, not `else if`):**
  - `oldVersion < 3` (line 78): `DROP TABLE IF EXISTS users` (line 79).
  - `oldVersion < 2` (line 82): A table restructure for `students`, `course_students`, and `attendance_records` using temporary backup tables.
- **No downgrade handler:** `onDowngrade` is not implemented.
- **Migration order concern:** The `oldVersion < 3` block runs before `oldVersion < 2`. For a database upgrading from version 1 to 3, both blocks execute. The `users` drop is a no-op (table never created in this schema version).

### 2.5 Table Creation Order (`onCreate`)

File: `lib/data/database/database_service.dart`, lines 67–75.

Tables are created in dependency-respecting order (parents before children):

1. `levels`
2. `academic_sessions`
3. `courses` (depends on `levels`, `academic_sessions`)
4. `students`
5. `course_students` (depends on `courses`, `students`)
6. `lecture_sessions` (depends on `courses`)
7. `attendance_records` (depends on `lecture_sessions`, `students`)

---

## 3. Complete Table Inventory

| # | Table | File (DDL) | Purpose | Row count (known) |
|---|-------|------------|---------|-------------------|
| 1 | `levels` | `lib/features/levels/tables/level_table.dart` | Academic levels (e.g., 100, 200, 300 level) | Not tracked |
| 2 | `academic_sessions` | `lib/features/academic_session/tables/academic_session_table.dart` | Academic sessions (e.g., 2023/2024) | Not tracked |
| 3 | `courses` | `lib/features/courses/tables/course_table.dart` | Courses offered within a level and session | Not tracked |
| 4 | `students` | `lib/features/students/tables/student_table.dart` | Student records | Not tracked |
| 5 | `course_students` | `lib/features/courses/enrollments/tables/course_student_table.dart` | Junction table: student course enrolments | Not tracked |
| 6 | `lecture_sessions` | `lib/features/attendance/lecture_session/tables/lecture_session_table.dart` | Individual lecture sessions | Not tracked |
| 7 | `attendance_records` | `lib/features/attendance/attendance/tables/attendance_record_table.dart` | Attendance marks | Not tracked |

**Tables NOT present (confirmed by grep across `lib/`):**
- `institutions`
- `faculties`
- `departments`
- `academic_programmes`
- `semesters` (semester exists as an integer column on `courses`, not a table)
- `lecturers`
- `users`
- `institution_memberships`
- Any synchronization/outbox/checkpoint/device/revision tables

Row counts are not available (no database file was inspected; this is a schema-only audit).

---

## 4. Detailed Table Schemas

The following SQL is extracted verbatim from the Dart `createTable` constants in each `*Table` class.

### 4.1 `levels`

**File:** `lib/features/levels/tables/level_table.dart` (lines 9–16)

```sql
CREATE TABLE levels (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL UNIQUE,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);
```

| Column | Type | Nullable | Default | Notes |
|--------|------|----------|---------|-------|
| id | INTEGER | NO | PK AUTOINCREMENT | Primary key |
| name | TEXT | NO | UNIQUE | Level name (e.g., "100 Level") |
| created_at | TEXT | NO | — | ISO8601 timestamp |
| updated_at | TEXT | NO | — | ISO8601 timestamp |

### 4.2 `academic_sessions`

**File:** `lib/features/academic_session/tables/academic_session_table.dart` (lines 9–16)

```sql
CREATE TABLE academic_sessions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL UNIQUE,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);
```

| Column | Type | Nullable | Default | Notes |
|--------|------|----------|---------|-------|
| id | INTEGER | NO | PK AUTOINCREMENT | Primary key |
| name | TEXT | NO | UNIQUE | Session name (e.g., "2023/2024") |
| created_at | TEXT | NO | — | ISO8601 timestamp |
| updated_at | TEXT | NO | — | ISO8601 timestamp |

### 4.3 `courses`

**File:** `lib/features/courses/tables/course_table.dart` (lines 17–44)

```sql
CREATE TABLE courses (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  code TEXT NOT NULL,
  title TEXT NOT NULL,
  level_id INTEGER NOT NULL,
  semester INTEGER NOT NULL,
  academic_session_id INTEGER NOT NULL,
  is_active INTEGER NOT NULL DEFAULT 1,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  FOREIGN KEY (level_id)
    REFERENCES levels(id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,
  FOREIGN KEY (academic_session_id)
    REFERENCES academic_sessions(id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,
  UNIQUE(code, level_id, semester, academic_session_id)
);
```

| Column | Type | Nullable | Default | Notes |
|--------|------|----------|---------|-------|
| id | INTEGER | NO | PK AUTOINCREMENT | Primary key |
| code | TEXT | NO | — | Course code |
| title | TEXT | NO | — | Course title |
| level_id | INTEGER | NO | — | FK → levels.id |
| semester | INTEGER | NO | — | 1 = First, 2 = Second (app convention, not DB-enforced) |
| academic_session_id | INTEGER | NO | — | FK → academic_sessions.id |
| is_active | INTEGER | NO | 1 | 1 = active, 0 = inactive (boolean stored as integer) |
| created_at | TEXT | NO | — | ISO8601 timestamp |
| updated_at | TEXT | NO | — | ISO8601 timestamp |

### 4.4 `students`

**File:** `lib/features/students/tables/student_table.dart` (lines 11–23)

```sql
CREATE TABLE students (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  admission_number TEXT NOT NULL,
  full_name TEXT NOT NULL,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  UNIQUE(admission_number)
);
```

| Column | Type | Nullable | Default | Notes |
|--------|------|----------|---------|-------|
| id | INTEGER | NO | PK AUTOINCREMENT | Primary key |
| admission_number | TEXT | NO | UNIQUE | Student admission number |
| full_name | TEXT | NO | — | Student full name |
| created_at | TEXT | NO | — | ISO8601 timestamp |
| updated_at | TEXT | NO | — | ISO8601 timestamp |

### 4.5 `course_students` (junction table)

**File:** `lib/features/courses/enrollments/tables/course_student_table.dart` (lines 10–28)

```sql
CREATE TABLE course_students (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  course_id INTEGER NOT NULL,
  student_id INTEGER NOT NULL,
  created_at TEXT NOT NULL,
  FOREIGN KEY (course_id)
    REFERENCES courses(id)
    ON DELETE CASCADE,
  FOREIGN KEY (student_id)
    REFERENCES students(id)
    ON DELETE CASCADE,
  UNIQUE(course_id, student_id)
);
```

| Column | Type | Nullable | Default | Notes |
|--------|------|----------|---------|-------|
| id | INTEGER | NO | PK AUTOINCREMENT | Primary key |
| course_id | INTEGER | NO | — | FK → courses.id, cascade delete |
| student_id | INTEGER | NO | — | FK → students.id, cascade delete |
| created_at | TEXT | NO | — | ISO8601 timestamp |

### 4.6 `lecture_sessions`

**File:** `lib/features/attendance/lecture_session/tables/lecture_session_table.dart` (lines 19–46)

```sql
CREATE TABLE lecture_sessions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  course_id INTEGER NOT NULL,
  session_number INTEGER NOT NULL,
  week_number INTEGER NOT NULL,
  lecture_date TEXT NOT NULL,
  from_time TEXT NOT NULL,
  to_time TEXT NOT NULL,
  duration_minutes INTEGER NOT NULL,
  status TEXT NOT NULL DEFAULT 'scheduled',
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  started_at TEXT,
  FOREIGN KEY (course_id)
    REFERENCES courses(id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,
  UNIQUE(course_id, session_number)
);
```

| Column | Type | Nullable | Default | Notes |
|--------|------|----------|---------|-------|
| id | INTEGER | NO | PK AUTOINCREMENT | Primary key |
| course_id | INTEGER | NO | — | FK → courses.id |
| session_number | INTEGER | NO | — | Session number within course |
| week_number | INTEGER | NO | — | Week number |
| lecture_date | TEXT | NO | — | ISO8601 date |
| from_time | TEXT | NO | — | Start time (HH:MM) |
| to_time | TEXT | NO | — | End time (HH:MM) |
| duration_minutes | INTEGER | NO | — | Duration in minutes |
| status | TEXT | NO | 'scheduled' | 'scheduled'/'active'/'completed' (app enum, not DB-constrained) |
| created_at | TEXT | NO | — | ISO8601 timestamp |
| updated_at | TEXT | NO | — | ISO8601 timestamp |
| started_at | TEXT | YES | — | ISO8601 timestamp when started |

### 4.7 `attendance_records`

**File:** `lib/features/attendance/attendance/tables/attendance_record_table.dart` (lines 13–36)

```sql
CREATE TABLE attendance_records (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  lecture_session_id INTEGER NOT NULL,
  student_id INTEGER NOT NULL,
  status TEXT NOT NULL DEFAULT 'present',
  scanned_at TEXT NOT NULL,
  FOREIGN KEY (lecture_session_id)
    REFERENCES lecture_sessions(id)
    ON UPDATE CASCADE
    ON DELETE CASCADE,
  FOREIGN KEY (student_id)
    REFERENCES students(id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,
  UNIQUE(lecture_session_id, student_id)
);
```

| Column | Type | Nullable | Default | Notes |
|--------|------|----------|---------|-------|
| id | INTEGER | NO | PK AUTOINCREMENT | Primary key |
| lecture_session_id | INTEGER | NO | — | FK → lecture_sessions.id, cascade delete |
| student_id | INTEGER | NO | — | FK → students.id, restrict delete |
| status | TEXT | NO | 'present' | Attendance status (app enum; only 'present' implemented) |
| scanned_at | TEXT | NO | — | ISO8601 timestamp when scanned |

---

## 5. Entity Relationships

### 5.1 Relationship Inventory

| # | Parent | Child | Cardinality | FK Column | Enforced by SQLite | ON DELETE | ON UPDATE |
|---|--------|-------|-------------|-----------|-------------------|-----------|-----------|
| 1 | `levels` | `courses` | 1:N | `courses.level_id` | YES | RESTRICT | CASCADE |
| 2 | `academic_sessions` | `courses` | 1:N | `courses.academic_session_id` | YES | RESTRICT | CASCADE |
| 3 | `courses` | `course_students` | 1:N | `course_students.course_id` | YES | CASCADE | (not specified) |
| 4 | `students` | `course_students` | 1:N | `course_students.student_id` | YES | CASCADE | (not specified) |
| 5 | `courses` | `lecture_sessions` | 1:N | `lecture_sessions.course_id` | YES | RESTRICT | CASCADE |
| 6 | `lecture_sessions` | `attendance_records` | 1:N | `attendance_records.lecture_session_id` | YES | CASCADE | CASCADE |
| 7 | `students` | `attendance_records` | 1:N | `attendance_records.student_id` | YES | RESTRICT | CASCADE |

### 5.2 Many-to-Many Relationships

**Students ↔ Courses (enrolment):**
- Implemented via junction table `course_students`.
- Cardinality: Many-to-Many.
- UNIQUE constraint on `(course_id, student_id)` prevents duplicate enrolments.
- Both FKs use `ON DELETE CASCADE`: deleting a course or student removes their enrolment records.

### 5.3 Multi-Institution Support

**Not supported.** No table has an `institution_id` column. There is no `institutions` table. All data resides in a single logical namespace. Multiple institutions cannot coexist in the same database without adding institution scoping.

---

## 6. Entity Relationship Diagram (Mermaid)

```mermaid
erDiagram
    levels ||--o{ courses : "level_id FK (RESTRICT/CASCADE)"
    academic_sessions ||--o{ courses : "academic_session_id FK (RESTRICT/CASCADE)"
    courses ||--o{ course_students : "course_id FK (CASCADE)"
    students ||--o{ course_students : "student_id FK (CASCADE)"
    courses ||--o{ lecture_sessions : "course_id FK (RESTRICT/CASCADE)"
    lecture_sessions ||--o{ attendance_records : "lecture_session_id FK (CASCADE/CASCADE)"
    students ||--o{ attendance_records : "student_id FK (RESTRICT/CASCADE)"

    %% MISSING ENTITIES (not in schema)
    %% institutions }o--|| levels : "institution_id"
    %% institutions }o--|| academic_sessions : "institution_id"
    %% users }o--|| institution_memberships : "user_id"
    %% institutions }o--|| institution_memberships : "institution_id"
    %% lecturers }o--|| courses : "lecturer_id"
```

**Legend:** Solid lines = implemented relationships. Dashed/absent entities = not present in the schema.

---

## 7. Attendance and Student Data Flow

### 7.1 How Students Are Identified

- **Primary key:** `students.id` (INTEGER AUTOINCREMENT).
- **Business identifier:** `students.admission_number` (TEXT, UNIQUE).
- Lookup by admission number: `StudentService.getStudentByAdmissionNumber()` (`lib/features/students/services/student_service.dart`, line 165).

### 7.2 How Courses Are Assigned to Students

- **Mechanism:** Junction table `course_students` records enrolments.
- **Service:** `CourseEnrollmentService` (`lib/features/courses/enrollments/services/course_enrollment_service.dart`).
- **Operations:** `enrollStudent()`, `enrollStudents()`, `isStudentEnrolled()`, `getStudentsForCourse()`, `removeStudentFromCourse()`.
- **Uniqueness:** DB-level `UNIQUE(course_id, student_id)` prevents duplicate enrolments.

### 7.3 How Lecturers Are Associated with Courses

**Not implemented.** There is no `lecturers` table and no `lecturer_id` column on `courses`. Courses have no lecturer association in the database.

### 7.4 How Lecture Sessions Are Created

- **Service:** `LectureSessionService.createLectureSession()` (`lib/features/attendance/lecture_session/services/lecture_session_service.dart`, line 78).
- **Session number:** Auto-computed via `getNextLectureSessionNumber()` (line 61) using `MAX(session_number) + 1` per course.
- **Status:** Defaults to `'scheduled'`.
- **Timestamps:** `createdAt` and `updatedAt` set to `DateTime.now()`.

### 7.5 How Attendance Is Recorded

- **Entry point:** `AttendanceService.recordAttendance()` (`lib/features/attendance/attendance/services/attendance_service.dart`, line 96).
- **Inputs:** `lectureSessionId` (int), `admissionNumber` (String).
- **Validation sequence:**
  1. Lecture session must exist.
  2. Lecture session must be active (`isActive` getter checks `status == LectureSessionStatus.active`).
  3. Student must exist (lookup by admission number).
  4. Student must not have already attended (unique constraint + `hasStudentAttended()` check).
  5. Student must be enrolled in the course (`isStudentEnrolledForLectureSession()`).
- **Insert:** Creates `AttendanceRecord` with `status = present`, `scannedAt = DateTime.now()`.
- **Transaction variant:** `enrollAndRecordAttendance()` (line 185) wraps enrolment + attendance in a `db.transaction()`.

### 7.6 How Duplicate Attendance Is Prevented

1. **Database constraint:** `UNIQUE(lecture_session_id, student_id)` on `attendance_records` (line 34 of `attendance_record_table.dart`).
2. **Application check:** `hasStudentAttended()` queries before insert (line 66 of `attendance_service.dart`).
3. **Transaction variant:** Re-checks inside the transaction (line 233 of `attendance_service.dart`).

### 7.7 How QR-Based Attendance Works

**Partially implemented.** QR-related packages are present (`qr_flutter`, `mobile_scanner`, `qr_code_dart_decoder`) and QR UI pages/widgets exist (`lib/features/qr/` and `lib/features/scanner/`), but the grep for network/API code found no QR-to-attendance server integration. QR codes appear to be used for student identification cards (`lib/features/qr/`) and scanning UI (`lib/features/scanner/`), but the actual binding of a scanned QR to an attendance record follows the standard `recordAttendance()` flow using an admission number.

### 7.8 How Attendance Status Is Represented

- **Database column:** `attendance_records.status` (TEXT, DEFAULT 'present').
- **Dart enum:** `AttendanceRecordStatus { present }` (`lib/features/attendance/attendance/models/attendance_record.dart`, line 3).
- **Gap:** Only `present` is implemented. No `absent`, `late`, or `excused` values exist in the enum or database constraint.

### 7.9 How Attendance History and Reports Are Retrieved

- **Per lecture session:** `AttendanceService.getRecordsByLectureSession()` (line 29).
- **Per student verification:** `AttendanceService.verifyStudentAttendance()` (line 384) returns all lecture sessions for a course with attendance status per session.
- **Statistics:** `LectureSessionService.getLectureSessionAttendanceStats()` (line 343), `calculateAverageAttendance()` (line 192), `calculateCourseAverageAttendance()` (line 261).
- **Reports:** `ReportService` (`lib/features/reports/services/report_service.dart`) builds Excel/PDF reports using raw SQL joins across courses, lecture sessions, and attendance records.

### 7.10 Participation Monitoring

**Not implemented as a separate entity.** Participation is derived from `attendance_records`. There is no separate `participation` or `student_participation` table.

### 7.11 Implemented vs. Planned

| Functionality | Status | Evidence |
|---------------|--------|----------|
| Student CRUD | Implemented | `StudentService`, `StudentProvider` |
| Course CRUD | Implemented | `CourseService`, `CourseProvider` |
| Level CRUD | Implemented | `LevelService`, `LevelProvider` |
| Academic session CRUD | Implemented | `AcademicSessionService`, `AcademicSessionProvider` |
| Course enrolment | Implemented | `CourseEnrollmentService` |
| Lecture session management | Implemented | `LectureSessionService` |
| Attendance recording | Implemented | `AttendanceService` |
| Attendance reports (Excel/PDF) | Implemented | `ReportService`, report builders |
| QR student cards | Implemented (UI only) | `lib/features/qr/` |
| Lecturer management | Not implemented | No table/model |
| Institution management | Not implemented | No table/model |
| User authentication | Not implemented | No table/model (Sanctum planned) |
| Offline sync | Not implemented | No sync tables |

---

## 8. Database Services and Data Access

### 8.1 Database Service Class

**File:** `lib/data/database/database_service.dart`

- Singleton, raw `sqflite` access.
- Exposes `database` getter (cached `Database` instance).
- `closeDatabase()` and `deleteDatabaseFile()` utilities (the latter commented out in `main.dart` line 37).
- No repository or DAO abstraction layer. All feature services import `DatabaseService` directly.

### 8.2 Service Layer (Repository-like)

Each feature has a `*Service` singleton class that performs raw SQL queries and returns domain model objects:

| Service | File | Key Responsibilities |
|---------|------|---------------------|
| `AcademicSessionService` | `features/academic_session/services/academic_session_service.dart` | CRUD + duplicate name check |
| `LevelService` | `features/levels/services/level_service.dart` | CRUD + duplicate name check |
| `CourseService` | `features/courses/services/course_service.dart` | CRUD + duplicate course check + enrollment count queries |
| `StudentService` | `features/students/services/student_service.dart` | CRUD + duplicate admission number + batch lookups |
| `LectureSessionService` | `features/attendance/lecture_session/services/lecture_session_service.dart` | CRUD + status transitions + attendance statistics |
| `AttendanceService` | `features/attendance/attendance/services/attendance_service.dart` | Attendance recording + verification + enrol-and-record |
| `CourseEnrollmentService` | `features/courses/enrollments/services/course_enrollment_service.dart` | Enrolment CRUD + batch operations |
| `ReportService` | `features/reports/services/report_service.dart` | Report data aggregation |

### 8.3 Models and Serialization

Each model is a plain Dart class with:
- `fromMap(Map<String, dynamic>)` — constructs from SQLite row map.
- `toMap()` — converts to SQLite column map.
- `copyWith()` — immutable update pattern.
- `empty()` — factory returning a blank instance.

Timestamps are stored as ISO8601 `TEXT` via `DateTime.toIso8601String()` and parsed with `DateTime.parse()`.

**Contradiction between schema and models:** `Course` model includes denormalized fields `levelName` and `academicSessionName` (nullable Strings) that are not columns in the `courses` table. These are populated by `CourseService.getCourses()` via a SQL JOIN with alias (`l.name AS level_name`, `s.name AS academic_session_name`, lines 23–28 of `course_service.dart`).

### 8.4 Providers and State Management

- **Package:** `provider: ^6.1.5+1`.
- **Pattern:** `ChangeNotifier` providers registered in `main.dart` (`lib/main.dart`, lines 39–74).
- **Providers:** `CourseProvider`, `LevelProvider`, `AcademicSessionProvider`, `StudentProvider`, `StudentImportProvider`, `QrExportProvider`, `LectureSessionProvider`, `AttendanceProvider`, `ReportProvider`.
- **DI:** Services are passed into providers via constructors; all services are singletons accessed via `.instance`.

### 8.5 Database Transactions

- **`AttendanceService.enrollAndRecordAttendance()`** (line 232): Uses `db.transaction((txn) async { ... })` for atomic enrolment + attendance.
- **`CourseStudentImportService.importStudents()`** (`lib/features/courses/enrollments/services/course_student_import_service.dart`, line 79): Uses `db.transaction()` for batch student creation + enrolment.
- **Migration:** `_onUpgrade()` is **not** wrapped in a transaction (see Section 10).

### 8.6 Cascading Deletes

| Deleted table | Affected child | ON DELETE behavior |
|---------------|---------------|-------------------|
| `courses` | `course_students` | CASCADE |
| `courses` | `lecture_sessions` | RESTRICT |
| `students` | `course_students` | CASCADE |
| `students` | `attendance_records` | RESTRICT |
| `lecture_sessions` | `attendance_records` | CASCADE |
| `levels` | `courses` | RESTRICT |
| `academic_sessions` | `courses` | RESTRICT |

### 8.7 Data Import/Export

- **Student import:** CSV/Excel file picking (`file_picker`), header mapping (`header_mapper.dart`), validation, batch creation + enrolment (`CourseStudentImportService`).
- **Reports:** Excel (`excel_plus`) and PDF (`pdf`) report generation.
- **QR export:** `QrExportProvider` with PDF/PNG/ZIP services.

### 8.8 Backup and Recovery

**None.** No backup, export-of-database, or recovery mechanism exists beyond `deleteDatabaseFile()` (destructive, debug-only).

---

## 9. Offline-First and Synchronization Findings

### 9.1 Offline-First Operation

**Yes — fully offline.** The application performs all read/write operations against the local SQLite database. There is no HTTP client (`http`, `dio`) in `pubspec.yaml`, and no API client code exists in `lib/` (confirmed by grep). The app can create students, courses, lecture sessions, and attendance records without network access.

### 9.2 Synchronization Tables

**None exist.** There are no:
- Outbox tables
- Change-feed tables
- Checkpoint/revision tables
- Device registration tables
- Sync status columns
- `deleted_at` / soft-delete columns
- `server_id` / `synced_at` columns

### 9.3 Synchronization-Related Fields in Academic Tables

**None.** All academic tables (`levels`, `academic_sessions`, `courses`, `students`, `course_students`, `lecture_sessions`, `attendance_records`) use local AUTOINCREMENT `id` as primary key with no server-identifier mapping.

### 9.4 Old Synchronization Implementation

**None found.** The `users` table DROP in the migration is a legacy schema cleanup, not a sync artifact.

### 9.5 Multi-Institution Data Isolation

**Not supported.** No `institution_id` on any table. All data shares a single namespace. There is no mechanism to prevent data mixing between institutions if the app were deployed for multiple institutions.

### 9.6 Risks

- **Primary key collision on sync:** Local AUTOINCREMENT IDs will not match MySQL IDs. No `server_id` or UUID column exists for mapping.
- **No change tracking:** No `updated_at`-based or `sync_status`-based change detection is possible (though `updated_at` exists on most tables, it is not used for sync).
- **No soft delete:** Deletions are permanent; no `deleted_at` column exists on any table.
- **Timestamp timezone:** `DateTime.now()` is local time; no UTC normalization for cross-device/server sync.

---

## 10. Data Integrity and Design Issues

### Critical

| # | Issue | Location | Why it matters |
|---|-------|----------|----------------|
| C1 | No `server_id`/UUID column on any table | All `*_table.dart` | Local AUTOINCREMENT IDs cannot be mapped to MySQL server IDs during sync. |
| C2 | No change-tracking columns (`deleted_at`, `sync_status`, `synced_at`) | All `*_table.dart` | Impossible to implement incremental offline-first sync without knowing what changed. |
| C3 | No `institutions` table or `institution_id` FK | All tables | No multi-tenant data isolation; all institutions share one namespace. |

### High

| # | Issue | Location | Why it matters |
|---|-------|----------|----------------|
| H1 | Migration not wrapped in a transaction | `database_service.dart:77–138` | A mid-migration failure leaves a partially migrated, inconsistent database. |
| H2 | `AttendanceRecordStatus` enum has only `present` | `attendance_record.dart:3` | Cannot represent absent/late/excused; mismatches expected attendance domain. |
| H3 | `attendance_records` lacks `created_at`/`updated_at` | `attendance_record_table.dart` | Inconsistent audit trail vs. all other tables; no change tracking for sync. |
| H4 | `status` columns are free TEXT with no CHECK constraint | `lecture_session_table.dart:33`, `attendance_record_table.dart:21` | Invalid status values can be inserted at the DB level. |
| H5 | `course_student_table.dart` uses bare-string FK references | `course_student_table.dart:19,23` | `REFERENCES courses(id)` / `REFERENCES students(id)` are fragile to renames; other tables use table constants. |

### Medium

| # | Issue | Location | Why it matters |
|---|-------|----------|----------------|
| M1 | `users` table DROP without CREATE | `database_service.dart:79` | Legacy artifact; confusing, refers to a table that never exists in this schema. |
| M2 | No downgrade path (`onDowngrade`) | `database_service.dart` | Downgrading the app version may leave an incompatible schema. |
| M3 | Timestamps stored as local `DateTime` without UTC normalization | Models' `toMap()` / `empty()` | Cross-device/server sync will compare mismatched timezones. |
| M4 | `semester` is a bare INTEGER with no domain constraint | `course_table.dart:25` | Values other than 1/2 can be inserted; no DB-level validation. |
| M5 | `Course` model denormalizes `levelName`/`academicSessionName` | `course.dart:9,10` | These fields are not DB columns; populated via JOIN only in `getCourses()`, causing model/schema divergence. |

### Low

| # | Issue | Location | Why it matters |
|---|-------|----------|----------------|
| L1 | `lecture_sessions.started_at` nullable with no NOT NULL | `lecture_session_table.dart:37` | Acceptable, but inconsistent with other timestamp columns. |
| L2 | No indexes beyond PK/UNIQUE | All tables | Query performance on FK columns (`course_id`, `student_id`, `lecture_session_id`) relies on SQLite auto-indexing for UNIQUE constraints only. |
| L3 | `attendance_records.scanned_at` is the only timestamp; no `created_at`/`updated_at` | `attendance_record_table.dart` | Already covered in H3. |

---

## 11. Multi-Institution Compatibility Assessment

The Laravel backend design specifies:
- Users separate from institution memberships.
- Users can belong to multiple institutions.
- Roles: Institution Admin, Lecturer; Super Users (platform-level, not memberships).
- Institution statuses: active, inactive, suspended.
- Membership statuses: active, inactive.

### 11.1 Existing Tables That Can Be Retained

| Table | Assessment | Reason |
|-------|-----------|--------|
| `levels` | KEEP + MODIFY | Add `institution_id` FK. Levels are institution-specific. |
| `academic_sessions` | KEEP + MODIFY | Add `institution_id` FK. Sessions are institution-specific. |
| `courses` | KEEP + MODIFY | Add `institution_id` FK. Courses belong to an institution. |
| `students` | KEEP + MODIFY | Add `institution_id` FK. Students belong to an institution. |
| `course_students` | KEEP | Junction table; inherits institution scope via `courses` and `students`. |
| `lecture_sessions` | KEEP + MODIFY | Add `institution_id` FK (or inherit via `courses`). |
| `attendance_records` | KEEP + MODIFY | Add `institution_id` FK (or inherit via `lecture_sessions`/`students`). |

### 11.2 Tables Needing Institution-Related Foreign Keys

All seven existing tables need an `institution_id` column referencing a new `institutions` table, unless institution scope is inherited through a parent FK chain (e.g., `attendance_records` → `lecture_sessions` → `courses` → `institutions`).

**Recommended approach:** Add `institution_id` directly to all tables for simpler queries and row-level isolation, OR rely on transitive FK chains. Direct `institution_id` on every table is simpler for RLS (row-level security) and sync filtering.

### 11.3 Existing Relationships Needing Adjustment

- **`courses.level_id` → `levels.id`:** Must ensure both course and level belong to the same institution (add application-level check or composite FK).
- **`courses.academic_session_id` → `academic_sessions.id`:** Same institution-scope consistency required.
- **`course_students`:** Both `course_id` and `student_id` must reference records in the same institution.
- **`attendance_records`:** `lecture_session_id` and `student_id` must be institution-consistent.

### 11.4 Missing Entities

| Entity | Status | Required for multi-institution |
|--------|--------|-------------------------------|
| `institutions` | MISSING | Required (ADD) |
| `users` | MISSING | Required (ADD) — separate from memberships |
| `lecturers` | MISSING | Required (ADD) — or `users` with role |
| `institution_memberships` | MISSING | Required (ADD) — user ↔ institution junction |
| `faculties` | MISSING | Optional — not in Laravel design notes |
| `departments` | MISSING | Optional — not in Laravel design notes |
| `academic_programmes` | MISSING | Optional — not in Laravel design notes |
| `semesters` | MISSING (column only) | Optional — semester exists as INT column on `courses` |

### 11.4 Tables to Introduce

| Table | Purpose |
|-------|---------|
| `institutions` | Institution records (name, status: active/inactive/suspended). |
| `users` | Platform users (separate from memberships). |
| `lecturers` | Lecturer records (could be a role on `users` or separate table). |
| `institution_memberships` | Junction: user ↔ institution with role and status. |

### 11.5 Institution-Level Data Isolation

**Mechanism:** Add `institution_id` to all academic tables. All queries must filter by `institution_id`. The Flutter app would need to know the current institution context (stored locally, e.g., in `shared_preferences`).

**Mapping to Laravel MySQL:**
- Flutter `institutions.id` (local AUTOINCREMENT) ↔ MySQL `institutions.id` (server-generated). Requires `server_id` mapping for sync.
- Flutter local IDs are not trustworthy as cross-system identifiers.

### 11.6 Local-Only Data Structures

The following should remain local-only (not synced to Laravel):
- UI state (provider `_isLoading`, `_error`, etc.) — not in DB anyway.
- Local-only cache/denormalized values (e.g., `Course.levelName`, `Course.academicSessionName`).

---

## 12. Recommended Database Changes

| # | Recommendation | Classification | Location | Reason |
|---|---------------|---------------|----------|--------|
| 1 | Add `institutions` table | ADD | New file `lib/features/institutions/tables/institution_table.dart` | Required for multi-institution support. Columns: `id`, `name`, `status` (active/inactive/suspended), `created_at`, `updated_at`. |
| 2 | Add `institution_id` to all academic tables | MODIFY | All `*_table.dart` createTable SQL | Enables row-level data isolation per institution. |
| 3 | Add `users` table | ADD | New file | Required for authentication (Sanctum). Separate from memberships per Laravel design. |
| 4 | Add `lecturers` table | ADD | New file | Required for lecturer-course association. |
| 5 | Add `institution_memberships` table | ADD | New file | Junction: user ↔ institution with role and status. |
| 6 | Add `server_id` column to all sync-relevant tables | ADD | All `*_table.dart` | Maps local AUTOINCREMENT IDs to MySQL server IDs during sync. |
| 7 | Add `deleted_at` (soft delete) to all tables | ADD | All `*_table.dart` | Enables sync of deletions; preserves data integrity. |
| 8 | Add `synced_at` / `sync_status` columns | ADD | All sync-relevant tables | Enables incremental change tracking for offline-first sync. |
| 9 | Add `CHECK` constraint on `status` columns | MODIFY | `lecture_session_table.dart`, `attendance_record_table.dart` | Prevents invalid status values at DB level. |
| 10 | Extend `AttendanceRecordStatus` enum | MODIFY | `attendance_record.dart` | Add `absent`, `late`, `excused` to match attendance domain. |
| 11 | Normalize timestamps to UTC | MODIFY | All model `toMap()` / `empty()` | Ensures consistent timestamp comparison across devices and server. |
| 12 | Wrap migration in `db.transaction()` | MODIFY | `database_service.dart:77–138` | Atomic migration; prevents partial-state corruption on failure. |
| 13 | Remove legacy `users` DROP | MODIFY | `database_service.dart:78–80` | Table never created; confusing legacy artifact. |
| 14 | Standardize FK references to table constants | MODIFY | `course_student_table.dart:19,23` | Use `${XxxTable.tableName}(${XxxTable.id})` like other tables. |
| 15 | Add `created_at`/`updated_at` to `attendance_records` | MODIFY | `attendance_record_table.dart` | Consistent audit trail with all other tables. |
| 16 | Add indexes on FK columns | ADD | All `*_table.dart` | Improves query performance on `course_id`, `student_id`, `lecture_session_id`. |

---

## 13. Proposed Future Entity Relationship Diagram (Mermaid)

```mermaid
erDiagram
    institutions ||--o{ levels : "institution_id"
    institutions ||--o{ academic_sessions : "institution_id"
    institutions ||--o{ courses : "institution_id"
    institutions ||--o{ students : "institution_id"
    institutions ||--o{ lecture_sessions : "institution_id"
    institutions ||--o{ attendance_records : "institution_id"
    institutions ||--o{ institution_memberships : "institution_id"
    users ||--o{ institution_memberships : "user_id"
    users ||--o{ lecturers : "user_id" (or role)
    levels ||--o{ courses : "level_id (RESTRICT)"
    academic_sessions ||--o{ courses : "academic_session_id (RESTRICT)"
    courses ||--o{ course_students : "course_id (CASCADE)"
    students ||--o{ course_students : "student_id (CASCADE)"
    courses ||--o{ lecture_sessions : "course_id (RESTRICT)"
    lecturers ||--o{ courses : "lecturer_id (NEW)"
    lecture_sessions ||--o{ attendance_records : "lecture_session_id (CASCADE)"
    students ||--o{ attendance_records : "student_id (RESTRICT)"

    %% Solid = to be implemented
    %% Dashed = existing relationships retained
```

**New entities:** `institutions`, `users`, `lecturers`, `institution_memberships`.

**Modified existing entities:** All seven existing tables gain `institution_id`; `attendance_records` gains `created_at`/`updated_at`; status columns get CHECK constraints.

---

## 14. Migration and Backward Compatibility Considerations

### 14.1 Current Migration State

- Current version: `3`.
- No migration has been written for multi-institution changes.
- Any new schema version (e.g., `4`) requires an `onUpgrade` block.

### 14.2 Backward Compatibility Strategy

1. **Additive changes only:** New tables (`institutions`, `users`, etc.) and new columns (`institution_id`, `server_id`, `deleted_at`, etc.) should be added as `ALTER TABLE ... ADD COLUMN` or `CREATE TABLE IF NOT EXISTS` in an `oldVersion < N` block.
2. **Nullable new columns:** `institution_id`, `server_id`, `deleted_at` should be nullable initially to avoid breaking existing rows.
3. **Data backfill:** Existing rows would need `institution_id` backfilled (e.g., a default institution) or the app would require institution selection before use.
4. **No downgrade:** `onDowngrade` should remain unimplemented (destructive by design), documented as such.

### 14.3 Migration Risks

- The existing v1→v2 migration is not transaction-wrapped (Issue H1). Any new migration should use `db.transaction()`.
- Existing local AUTOINCREMENT IDs will conflict with MySQL IDs; sync mapping must use `server_id`, not local `id`.
- Existing data has no `institution_id`; backfilling requires business logic (which institution does legacy data belong to?).

---

## 15. Questions and Decisions Requiring Clarification

1. **Institution scoping strategy:** Should `institution_id` be added directly to every table, or should institution scope be enforced transitively through parent FK chains?
2. **Lecturer model:** Should `lecturers` be a separate table, or a role on `users`?
3. **Super User handling:** How are platform-level Super Users represented in the Flutter app (local-only, no institution)?
4. **Semester domain:** Should `semester` remain an integer column on `courses`, or become a `semesters` table?
5. **Faculty/Department/Programme:** Are these in scope for the Flutter app, or purely Laravel-side?
6. **Sync identifier strategy:** UUIDs vs. `server_id` mapping vs. composite keys for sync conflict resolution.
7. **Timestamp convention:** UTC storage in SQLite vs. local time, and how this maps to MySQL `TIMESTAMP`.
8. **Existing data migration:** If any production databases exist at version < 3, how should `institution_id` be backfilled for legacy rows?
9. **Authentication flow:** Does Flutter handle login/token storage locally (`shared_preferences`), or is auth deferred to a web view?
10. **Attendance statuses:** What is the complete list of statuses Laravel expects (`present`, `absent`, `late`, `excused`, other)?

---

## 16. Appendix: File References

| File | Purpose |
|------|---------|
| `lib/data/database/database_service.dart` | Database connection, versioning, migration, DDL orchestration |
| `lib/features/levels/tables/level_table.dart` | `levels` table DDL |
| `lib/features/academic_session/tables/academic_session_table.dart` | `academic_sessions` table DDL |
| `lib/features/courses/tables/course_table.dart` | `courses` table DDL |
| `lib/features/students/tables/student_table.dart` | `students` table DDL |
| `lib/features/courses/enrollments/tables/course_student_table.dart` | `course_students` table DDL |
| `lib/features/attendance/lecture_session/tables/lecture_session_table.dart` | `lecture_sessions` table DDL |
| `lib/features/attendance/attendance/tables/attendance_record_table.dart` | `attendance_records` table DDL |
| `lib/features/*/models/*.dart` | Model serialization (`fromMap`/`toMap`) |
| `lib/features/*/services/*.dart` | Service-layer business rules and data access |
| `lib/features/*/providers/*.dart` | `ChangeNotifier` state management |
| `lib/main.dart` | App entry point, DB initialization, provider registration |
| `pubspec.yaml` | Dependency declarations (sqflite, provider, etc.) |

---

**End of report. No application files were modified during this investigation.**