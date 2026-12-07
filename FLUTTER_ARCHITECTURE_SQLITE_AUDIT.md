# UNIATTEND — FLUTTER ARCHITECTURE & SQLITE AUDIT REPORT

**Project:** attendance_management_system (Flutter)
**Repository:** `/home/adili-abbakar/Projects/UniAttend/attendance_management_system`
**Branch:** `develop`
**Audit type:** Read-only investigation — no files modified
**Date:** 2026-12-05
**Auditor:** Kilo

---

## 1. Executive Summary

This report audits the Flutter application's local SQLite database architecture and application-layer design, and compares it against the Laravel MySQL backend (`attendance_management_system_web/`). The Flutter app is a working offline-first attendance system with a generally sound layered architecture, but it is **not architecturally aligned** with the Laravel backend in several critical areas: no soft-deletes, no UUIDs, no multi-institution support, no authorization policies, no test suite, and no synchronization/outbox layer for offline-first sync with Laravel.

| Area | Flutter (SQLite) | Laravel (MySQL) | Gap |
|------|-----------------|-----------------|-----|
| Database engine | SQLite via `sqflite: ^2.4.2` | MySQL | Different engines |
| Schema version | 3 (hardcoded) | Migrations (14+ files) | Versioned vs migration-based |
| Domain tables | 7 | 14 domain + 2 device | Flutter missing 7 domain tables |
| UUIDs | None (AUTOINCREMENT INTEGER) | All models use `HasUuid` | No server ID mapping possible |
| Soft deletes | None on any table | All 14 domain models | No deletion tracking |
| Foreign key behavior | Mixed CASCADE/RESTRICT | `restrictOnDelete()` on all domain FKs | Flutter allows cascading deletes |
| Multi-institution | None (`institution_id` absent) | Full (institution-scoped policies) | No data isolation |
| Authorization policies | None | 16 policies | No access control layer |
| Synchronization/outbox | None | `Device`, `DeviceSyncState` | No offline-first sync |
| Test coverage | None (`test/` dir missing) | 58 tests passing | No test safety net |

---

## 2. Flutter Project Inventory

### 2.1 Toolchain

| Item | Version | Status |
|------|---------|--------|
| Dart SDK | 3.14.0 (stable) | Installed (`/usr/bin/dart`) |
| Flutter SDK | Not installed | `flutter` binary not on PATH |
| `pubspec.yaml` version | `1.0.0+1` | — |
| SDK constraint | `^3.9.2` | — |

**Environment limitation:** `flutter pub get`, `flutter analyze`, and `flutter test` could not be executed because the Flutter SDK is not installed. This is an environment limitation, not a code defect.

### 2.2 Key Dependencies (`pubspec.yaml`)

- State management: `provider: ^6.1.5+1`
- Local database: `sqflite: ^2.4.2`, `sqflite_common_ffi: ^2.3.7+1` (desktop)
- Local storage: `shared_preferences: ^2.5.3` (token storage ready for Sanctum)
- Hashing: `crypto: ^3.0.6`, `bcrypt: ^1.2.0`
- QR: `qr_flutter`, `mobile_scanner`, `qr_code_dart_decoder`
- Export/reporting: `pdf`, `printing`, `excel_plus`, `csv`, `archive`, `screenshot`, `share_plus`, `file_picker`
- Camera: `camera`, `camera_desktop`, `flutter_lite_camera`
- Dev: `flutter_test`, `flutter_lints: ^5.0.0`
- **Notable absence:** No `http`, `dio`, or any REST-client package. No API client source exists in `lib/`.

### 2.3 Directory Structure (`lib/`)

```
lib/
  main.dart                      # Composition root: DB init + providers + runApp
  app/theme/app_theme.dart
  core/                          # Shared UI, buttons, constants, dialogs, services, utils, widgets, table
  data/database/database_service.dart  # SQLite singleton, version 3, PRAGMA foreign_keys=ON
  features/
    academic_session/            # models, pages, providers, results, services, tables, widgets, dialogs
    attendance/
      attendance/                # models, pages, providers, results, services, tables, widgets, dialogs
      lecture_session/           # models, pages, providers, results, services, tables, widgets, dialogs, helpers
      verification/              # helpers
    courses/                     # models, pages, providers, results, services, tables, widgets, dialogs
    courses/enrollments/         # models, providers, results, services, tables, widgets, dialogs
    dashboard/                   # page, helpers, widgets
    levels/                      # models, pages, providers, results, services, tables, widgets, dialogs
    qr/                          # constants, dialogs, enums, models, pages, pdf, png, providers, results, services, widgets, zip
    reports/                     # builders, dialogs, exports, helpers, models, pages, providers, services, widgets
    scanner/                     # pages, widgets
    students/                    # models, pages, providers, results, services, tables, widgets, dialogs, import/*
    welcome/                     # welcome.dart
```

Total Dart source files in `lib/`: ~160.

---

## 3. Database Architecture

### 3.1 Database Engine and Initialization

- **Engine:** SQLite (embedded, file-based)
- **Plugin:** `sqflite: ^2.4.2` + `sqflite_common_ffi: ^2.3.7+1` (desktop FFI)
- **Database file:** `attendance_management.db`, platform-specific directory
- **Singleton:** `DatabaseService` (private constructor, cached `_database` static field)
- **Version:** 3 (hardcoded)
- **`onConfigure`:** `PRAGMA foreign_keys = ON`
- **`onCreate`:** 7 tables in dependency order (parents before children)
- **`onUpgrade`:** Two version blocks (`oldVersion < 3`, `oldVersion < 2`)
- **Startup:** `main.dart` blocks on `DatabaseService.instance.database` before `runApp()`

### 3.2 Table Inventory (7 tables)

| # | Table | Purpose | FKs |
|---|-------|---------|-----|
| 1 | `levels` | Academic levels | none |
| 2 | `academic_sessions` | Academic sessions | none |
| 3 | `courses` | Courses within level/session | `level_id`, `academic_session_id` |
| 4 | `students` | Student records | none |
| 5 | `course_students` | Junction: enrolments | `course_id` (CASCADE), `student_id` (CASCADE) |
| 6 | `lecture_sessions` | Lecture sessions | `course_id` (RESTRICT) |
| 7 | `attendance_records` | Attendance marks | `lecture_session_id` (CASCADE), `student_id` (RESTRICT) |

### 3.3 Tables Missing from Flutter (present in Laravel)

| Table | Laravel equivalent | Status in Flutter |
|-------|-------------------|-------------------|
| `institutions` | Multi-tenancy root | MISSING |
| `users` | Platform users | MISSING |
| `institution_memberships` | User↔institution junction | MISSING |
| `faculties` | Academic unit | MISSING |
| `departments` | Academic unit | MISSING |
| `academic_programs` | Academic program | MISSING |
| `semesters` | Semester (Flutter uses `semester` INT column on `courses`) | MISSING as table |
| `lecturers` | Lecturer records | MISSING |
| `devices` | Device registration | MISSING |
| `device_sync_states` | Sync state tracking | MISSING |

### 3.4 Column-Level Comparison: Soft Deletes

| Feature | Flutter | Laravel |
|---------|---------|---------|
| `deleted_at` column | None on any table | All 14 domain models |
| Soft delete behavior | Permanent deletion | `SoftDeletes` trait + `deleted_at` |
| Restore capability | None | `restore()` per model |
| Force delete | None | `forceDelete()` — super user only |

**Impact:** Flutter has no mechanism to track deleted records for synchronization. When a record is deleted locally, it is permanently gone with no tombstone to propagate to the Laravel backend during sync.

### 3.5 Column-Level Comparison: Foreign Key Behavior

| FK Relationship | Flutter ON DELETE | Laravel ON DELETE |
|-----------------|-------------------|-------------------|
| `courses.level_id` → `levels` | RESTRICT | restrictOnDelete |
| `courses.academic_session_id` → `academic_sessions` | RESTRICT | restrictOnDelete |
| `course_students.course_id` → `courses` | CASCADE | restrictOnDelete |
| `course_students.student_id` → `students` | CASCADE | restrictOnDelete |
| `lecture_sessions.course_id` → `courses` | RESTRICT | restrictOnDelete |
| `attendance_records.lecture_session_id` → `lecture_sessions` | CASCADE | restrictOnDelete |
| `attendance_records.student_id` → `students` | RESTRICT | restrictOnDelete |

**Impact:** Flutter uses `ON DELETE CASCADE` on junction and attendance tables, meaning deleting a parent record silently removes children. Laravel uses `restrictOnDelete()` on all domain FKs, preventing deletion of referenced records and requiring explicit safe-deletion ordering.

### 3.6 Primary Keys and Identifiers

| Aspect | Flutter | Laravel |
|--------|---------|---------|
| PK type | `INTEGER PRIMARY KEY AUTOINCREMENT` | `BIGINT` + `uuid` (UUID) |
| Server ID mapping | None | `HasUuid` trait on all models |
| Sync identifier | None | UUIDs enable client-server mapping |

**Impact:** Flutter's AUTOINCREMENT IDs will collide with MySQL IDs during sync. No `server_id` or UUID column exists for mapping local records to server records.

---

## 4. Application-Layer Comparison

### 4.1 Authorization

| Aspect | Flutter | Laravel |
|--------|---------|---------|
| Authorization policies | None | 16 policies |
| Role-based access | None | Admin / Lecturer / Super User |
| Institution-scoped access | None | All policies scope by institution |
| Device ownership | None | `DevicePolicy` — user owns their devices |
| Authentication | None planned locally | Session-based web auth + Sanctum planned |

**Impact:** Flutter has no authorization layer. Any user can perform any operation. No enforcement of admin-only or lecturer-only operations exists at any layer.

### 4.2 Architecture Pattern

| Aspect | Flutter | Laravel |
|--------|---------|---------|
| Pattern | Feature-based layered | MVC + Policies + Migrations |
| Data access | `*Service` singletons (raw SQL) | Eloquent ORM + Query Builder |
| State management | `provider` (`ChangeNotifier`) | N/A (server-side) |
| Models | Plain Dart (`fromMap`/`toMap`) | Eloquent models (casts, relationships) |
| DI | Manual singletons + `provider` | Service container |
| Repository layer | None (services act as repos) | Eloquent models |
| Test directory | Missing (`test/` does not exist) | `tests/Unit/` + `tests/Feature/` |

### 4.3 Named Issues Found in Prior Audits

Critical/High findings from `FLUTTER_AUDIT_REPORT.md` (2026-12-02):

1. **`AcademicSessionSerivce` class-name typo** (High) — misspelled "Serivce" in service declaration, `main.dart`, and provider
2. **`AddCourseStudentsProvider` in `services/`** (High) — `ChangeNotifier` Provider misplaced in data layer; dead duplicate exists
3. **No API client** (High) — No `http`/`dio`, no Sanctum token handling, no endpoints
4. **Missing `created_at`/`updated_at` on `attendance_records`** (Medium)
5. **Local (non-UTC) timestamps** (Medium)
6. **`AttendanceRecordStatus` enum only `present`** (Medium)
7. **No logging** (Medium)
8. **No `test/` directory** (Medium)

Errata applied: The v1→v2 migration **data-loss claim was retracted** — direct source inspection confirmed the migration IS data-preserving (temp tables created and rows restored). The genuine remaining concern is that the migration is **not wrapped in a transaction**.

---

## 5. Soft Deletes and Safe Deletion: Flutter vs Laravel

### 5.1 Laravel Implementation (reference)

All 14 domain tables in Laravel have:
- `$table->softDeletes()` added after `timestamps()` in migrations
- `SoftDeletes` trait imported and used in all 14 models
- `restrictOnDelete()` on all foreign keys (prevents orphaned children)
- `setNullOnDelete()` preserved for optional `admission_session_id`
- Policies enforce `restore()` (admin/super user) and `forceDelete()` (super user only)

### 5.2 Flutter Current State

- **Zero tables** have `deleted_at` or any soft-delete column
- **Zero models** override `delete` behavior
- **Foreign keys use CASCADE** on `course_students` and `attendance_records` — deleting a parent silently removes children
- **No restore capability** exists anywhere
- **No authorization** gates deletion operations

### 5.3 Gap Analysis for Safe Deletion

To match Laravel's safe-deletion guarantees, Flutter would need:

| Change | Flutter files affected | Laravel equivalent |
|--------|----------------------|-------------------|
| Add `deleted_at` column to all 7 tables | All `*_table.dart` | `$table->softDeletes()` |
| Add soft-delete check in service queries | All `*Service.dart` | `SoftDeletes` trait (automatic) |
| Change CASCADE → RESTRICT on FKs | `course_student_table.dart`, `attendance_record_table.dart` | `restrictOnDelete()` |
| Add authorization policies | New `*Policy.dart` files | 16 policies |
| Add restore/delete confirmation UI | Feature dialogs/pages | Policy `restore()`/`delete()` |

---

## 6. Synchronization Readiness Assessment

Flutter is **not ready** for offline-first synchronization with the Laravel MySQL backend. Required additions:

| Requirement | Flutter status | Laravel reference |
|-------------|---------------|-------------------|
| `server_id` column for ID mapping | Absent | UUIDs on all models |
| `sync_status` / `synced_at` columns | Absent | DeviceSyncState model |
| `deleted_at` for deletion propagation | Absent | SoftDeletes on all models |
| `institutions` / `users` / `memberships` tables | Absent | 3 core tables |
| `devices` / `device_sync_states` tables | Absent | 2 device tables |
| API client (HTTP/Dio + Sanctum) | Absent | Laravel Sanctum API |
| Outbox/change-feed table | Absent | Not yet implemented in Laravel either |

---

## 7. Authorization Policy Comparison

Laravel has 16 policies covering all domain models. Flutter has **zero** policies.

| Laravel Policy | Flutter Equivalent | Status |
|---------------|-------------------|--------|
| `InstitutionPolicy` | None | Missing |
| `FacultyPolicy` | None | Missing |
| `DepartmentPolicy` | None | Missing |
| `AcademicProgramPolicy` | None | Missing |
| `AcademicSessionPolicy` | None | Missing |
| `SemesterPolicy` | None | Missing |
| `LevelPolicy` | None | Missing |
| `StudentPolicy` | None | Missing |
| `CoursePolicy` | None | Missing |
| `CourseStudentPolicy` | None | Missing |
| `LectureSessionPolicy` | None | Missing |
| `AttendanceRecordPolicy` | None | Missing |
| `DevicePolicy` | None | Missing |
| `DeviceSyncStatePolicy` | None | Missing |
| `InstitutionMembershipPolicy` | None | Missing |
| `UserPolicy` | None | Missing |

---

## 8. Test Coverage Comparison

| Metric | Flutter | Laravel |
|--------|---------|---------|
| Test directory | Missing | `tests/Unit/`, `tests/Feature/` |
| Unit tests | 0 | 58 |
| Policy tests | 0 | 40 (AuthorizationTest) |
| Database migration tests | 0 | 0 |
| Widget tests | 0 | 0 |
| Integration tests | 0 | 0 |
| `flutter analyze` | Not runnable (no SDK) | N/A (PHP) |

---

## 9. Recommendations

### Phase 1 — Correct now (low data risk)

1. Fix `AcademicSessionSerivce` → `AcademicSessionService` class-name typo
2. Remove dead `AddCourseStudentsProvider` from `services/` (keep `providers/` version)
3. Fix `course_student_table.dart` bare-string FK references → table constants
4. Fix `course_student_table.dart` missing `String` type + getter-style `createTable`
5. Fix `course_enrollment_service.dart:1` leading whitespace
6. Add type annotation on `course_enrollment_service.dart:11` `instance`
7. Fix `"diffrent name."` spelling in two service files

### Phase 2 — Database schema (requires migration)

8. Add `deleted_at` column to all 7 tables (soft deletes)
9. Change `ON DELETE CASCADE` → `ON DELETE RESTRICT` on junction/attendance FKs
10. Add `created_at`/`updated_at` to `attendance_records`
11. Add `institutions`, `users`, `lecturers`, `institution_memberships` tables
12. Add `institution_id` to all academic tables

### Phase 3 — Synchronization readiness

13. Add `server_id`, `sync_status`, `synced_at` columns to sync-relevant tables
14. Add UUIDs or client-generated identifiers for sync mapping
15. Normalize timestamps to UTC
16. Extend `AttendanceRecordStatus` enum (`absent`, `late`, `excused`)
17. Implement API client (`dio`/http) + Sanctum token handling
18. Wrap migrations in `db.transaction()`

### Phase 4 — Authorization and testing

19. Implement authorization policies mirroring Laravel's 16 policies
20. Add `test/` directory with unit, widget, and migration tests
21. Add logging for service/DB errors
22. Install Flutter SDK to enable `flutter analyze` and `flutter test`

---

## 10. Files Referenced

| File | Purpose |
|------|---------|
| `lib/data/database/database_service.dart` | SQLite connection, version 3, migration, DDL orchestration |
| `lib/features/*/tables/*_table.dart` | Table DDL (7 files) |
| `lib/features/*/models/*.dart` | Model serialization (`fromMap`/`toMap`) |
| `lib/features/*/services/*.dart` | Service-layer business rules (7 services) |
| `lib/features/*/providers/*.dart` | `ChangeNotifier` state management |
| `lib/main.dart` | App entry point, DB initialization, provider registration |
| `pubspec.yaml` | Dependency declarations |
| `pubspec.lock` | 133 transitive dependencies |
| **Laravel reference:** `attendance_management_system_web/app/Policies/*.php` | 16 authorization policies |
| **Laravel reference:** `attendance_management_system_web/database/migrations/*.php` | 14 domain + 2 device migrations |
| **Laravel reference:** `attendance_management_system_web/tests/Unit/Policies/AuthorizationTest.php` | 40 policy tests, all passing |

---

**End of report. No application files were modified during this investigation.**
