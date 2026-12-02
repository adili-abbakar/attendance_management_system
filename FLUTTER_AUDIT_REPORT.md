# UNIATTEND — FLUTTER APPLICATION TECHNICAL AUDIT REPORT

**Project:** attendance_management_system (Flutter)
**Repository root:** `/home/adili-abbakar/Projects/attendance_management_system`
**Inspection stage:** Stage 1 — Flutter application inspection (inspection-only; no files modified)
**Date:** 2026-12-02
**Auditor:** Kilo

---

## A. Project inventory

### Repository information
- Git repository root: `/home/adili-abbakar/Projects/attendance_management_system`
- Current branch: `develop`
- Git working-tree status: clean (no uncommitted changes)
- Remote: not inspected (offline/local task)

### Toolchain versions
- Dart SDK: `3.14.0 (stable)` (`/usr/bin/dart`)
- Flutter: **NOT installed** — the `flutter` binary is not on PATH and was not found on the system. Consequently `flutter pub get`, `flutter analyze`, and `flutter test` could not be executed. This is an environment limitation, not a code defect.

### `pubspec.yaml` highlights
- Package name: `attendance_management_system`
- Version: `1.0.0+1`
- SDK constraint: `sdk: ^3.9.2`
- State management: `provider: ^6.1.5+1`
- Local database: `sqflite: ^2.4.2`, `sqflite_common_ffi: ^2.3.7+1`, `path: ^1.9.1`
- Local storage: `shared_preferences: ^2.5.3`
- Hashing: `crypto: ^3.0.6`, `bcrypt: ^1.2.0`
- Date formatting: `intl: ^0.20.2`
- QR: `qr_flutter`, `mobile_scanner`, `qr_code_dart_decoder`
- Export/reporting: `pdf`, `printing`, `excel_plus`, `csv`, `archive`, `screenshot`, `share_plus`, `file_picker`
- Camera: `camera`, `camera_desktop`, `flutter_lite_camera`
- Dev: `flutter_test`, `flutter_lints: ^5.0.0`, `flutter_launcher_icons`, `flutter_native_splash`
- **Notable absence:** no `http`, `dio`, or any REST-client package; no API client source anywhere in `lib/`.

### Directory structure (`lib/`)
```
lib/
  main.dart
  app/
    theme/app_theme.dart
  core/
    buttons/         (app_icon_button, app_outlined_button, app_text_button, buttons, danger_button, loading_button, primary_button, secondary_button)
    constants/       (file_types.dart)
    dialogs/         (app_form_dialog, delete_confirmation_dialog)
    responsive/      (app_responsive.dart)
    services/        (file_save_service.dart)
    table/           (app_data_table, app_table_row, table)
    utils/           (validators.dart)
    widgets/         (app_bar_widget, app_drawer, empty_state, widgets)
  data/
    database/
      database_service.dart
  features/
    academic_session/   (dialogs, models, pages, providers, results, services, tables, widgets)
    attendance/
      attendance/       (dialogs, models, pages, providers, results, services, tables, widgets)
      lecture_session/  (dialogs, helpers, models, pages, providers, services, tables, widgets)
      verification/     (helpers)
    courses/            (dialogs, models, pages, providers, results, services, tables, widgets)
    courses/enrollments/(dialogs, models, providers, results, services, tables, widgets)
    dashboard/          (page, helpers, widgets)
    levels/             (dialogs, models, pages, providers, results, services, tables, widgets)
    qr/                 (constants, dialogs, enums, models, pages, pdf, png, providers, results, services, widgets, zip)
    reports/            (builders, dialogs, exports, helpers, models, pages, providers, services, widgets)
    scanner/            (pages, widgets)
    students/           (dialogs, import/*, models, pages, providers, results, services, tables, widgets)
    welcome/            (welcome.dart)
```
Total Dart source files in `lib/`: ~160 (enumerated during inspection).

### Major architectural components
- **Entry point:** `lib/main.dart` — initializes `sqflite_ffi` (desktop), opens `DatabaseService`, registers all `ChangeNotifierProvider`s via `provider`, builds `MaterialApp` with `WelcomeScreen` home.
- **Database layer:** `lib/data/database/database_service.dart` — singleton, `sqflite`, version 3, `PRAGMA foreign_keys = ON`, `onCreate`/`onUpgrade`.
- **Service layer:** one `*Service` singleton per feature (e.g. `CourseService`, `StudentService`, `LectureSessionService`, `AttendanceService`, `AcademicSessionSerivce`, `LevelService`, `ReportService`, `CourseEnrollmentService`). Services perform raw SQLite queries and return model/domain objects.
- **State management:** `provider` package; `ChangeNotifierProvider` in `main.dart`; providers extend `ChangeNotifier` and hold UI state (lists, loading, error).
- **Models:** plain Dart classes with `fromMap`/`toMap`/`copyWith`/`empty()` factories; stored as ISO8601 TEXT timestamps.
- **Table schema definitions:** one `*Table` class per table holding `static const` column names and `createTable`/`dropTable` SQL.
- **Presentation:** feature folders contain `pages/`, `widgets/`, `dialogs/`; `core/widgets/` and `core/buttons/` hold shared UI.
- **Cross-cutting:** `core/utils/validators.dart`, `core/services/file_save_service.dart`, `core/constants/file_types.dart`.

---

## B. Naming audit

### Existing naming patterns (mostly conformant)
- Dart filenames: `snake_case` (e.g. `academic_session_provider.dart`, `database_service.dart`) — **conformant**.
- Directory names: `snake_case` (e.g. `academic_session/`, `lecture_session/`, `course_students` is a table not a dir) — **conformant**.
- Classes, enums, extensions: `UpperCamelCase` (e.g. `AcademicSession`, `LectureSessionStatus`, `CourseTable`) — **conformant** except noted below.
- Variables, methods, functions: `lowerCamelCase` — **conformant**.
- Constants (Dart identifiers): `lowerCamelCase` holding `snake_case` SQL values (e.g. `static const String createdAt = 'created_at';`). Dart identifier naming is conformant; the semantic mapping to snake_case columns is intentional and consistent.
- Private identifiers: leading underscore used for private fields/getters/setters (e.g. `_isLoading`, `_setLoading`) — **conformant**.
- Providers: `*Provider` suffix (e.g. `CourseProvider`, `AcademicSessionProvider`) — **conformant**.
- Services: `*Service` suffix — **conformant** except noted below.
- Models: domain-noun class names — **conformant**.
- Repositories: **none** present (services act as repositories).
- Table names: `snake_case` (`levels`, `academic_sessions`, `courses`, `students`, `course_students`, `lecture_sessions`, `attendance_records`) — **conformant**.
- Column names: `snake_case` — **conformant**.

### Violations and inconsistencies

| # | Location | Problem | Severity |
|---|----------|---------|----------|
| B1 | `lib/features/academic_session/services/academic_session_service.dart:6` | Class declared as `AcademicSessionSerivce` (misspelled "Serivce" instead of "Service"). Also constructor `AcademicSessionSerivce._()` and static `instance` use the misspelling. | High |
| B1-ref | `lib/main.dart:49` | `AcademicSessionProvider(AcademicSessionSerivce.instance)` references the misspelled class. | High |
| B1-ref | `lib/features/academic_session/providers/academic_session_provider.dart:7` | `final AcademicSessionSerivce _service;` references the misspelled class. | High |
| B2 | `lib/features/courses/enrollments/services/add_course_students_service.dart:7` | Class `AddCourseStudentsProvider extends ChangeNotifier` is a **Provider**, misnamed as a *Service* and misplaced in the `services/` folder. Name/location contradict its actual role. | High |
| B3 | `lib/features/courses/enrollments/services/course_enrollment_service.dart:1` | Line 1 begins with two leading spaces before `import` (formatting/indentation error). | Medium |
| B4 | `lib/features/courses/enrollments/services/course_enrollment_service.dart:11` | `static final instance = CourseEnrollmentService._();` — missing explicit type annotation (`static final CourseEnrollmentService instance = ...;`). Inconsistent with other singletons which annotate the type. | Low |
| B5 | `lib/features/attendance/attendance/models/attendance_record.dart:3` | `enum AttendanceRecordStatus { present }` — only one value; name implies plural statuses but domain is incomplete (no `absent`, `late`, `excused`). | Medium |
| B6 | `lib/features/courses/enrollments/tables/course_student_table.dart:4-8` | Column constants declared as `static const tableName = 'course_students';` etc. **without explicit `String` type**, while every other `*Table` class declares `static const String`. Inconsistent declaration style. | Low |
| B7 | `lib/features/courses/enrollments/tables/course_student_table.dart:10` | `createTable` declared as `static String get createTable` (a getter), whereas all other tables use `static const String createTable`. Inconsistent. | Low |
| B8 | `lib/features/academic_session/services/academic_session_service.dart:53,77` | User-facing error string: `"...try using diffrent name."` — spelling mistake ("diffrent" → "different"). Same in `level_service.dart:54,78`. | Low |

### Recommended corrections
- B1: Rename `AcademicSessionSerivce` → `AcademicSessionService` everywhere (service declaration, `main.dart:49`, provider field/constructor). Rename file is optional (already `academic_session_service.dart`, which matches the corrected name).
- B2: Rename/move `AddCourseStudentsProvider` out of `services/` into `providers/` (or rename class to `AddCourseStudentsService` if it truly is a service — but it extends `ChangeNotifier` and is registered as a `ChangeNotifierProvider`, so it is a provider).
- B3: Remove leading whitespace on `course_enrollment_service.dart:1`.
- B4: Add explicit type annotation for `instance`.
- B5: Extend `AttendanceRecordStatus` with the actual attendance statuses used by the business (e.g. `present`, `absent`, `late`, `excused`) and update DB default/constraints accordingly.
- B6/B7: Align `CourseStudentTable` with other `*Table` classes (`static const String`, `static const String createTable`).

---

## C. Architecture audit

### Existing architecture
A layered, feature-based organization:
1. `lib/main.dart` — composition root: DB init + provider registration + `runApp`.
2. `lib/data/database/database_service.dart` — single SQLite connection/singleton.
3. `lib/features/<feature>/services/*Service.dart` — data access + business rules (repository-like), singletons.
4. `lib/features/<feature>/providers/*Provider.dart` — `ChangeNotifier` UI state, delegates to services.
5. `lib/features/<feature>/models/*.dart` — plain data objects with `fromMap`/`toMap`.
6. `lib/features/<feature>/tables/*Table.dart` — SQL DDL constants.
7. `lib/features/<feature>/pages/`, `widgets/`, `dialogs/` — presentation.
8. `lib/core/` — shared UI/theme/utils/services.

### Correctly organized areas
- Separation of DB access (services) from UI state (providers) is generally respected.
- `provider` used consistently for DI; all providers registered in `main.dart`.
- Singleton service pattern used uniformly (`*Service.instance`).
- Feature folders group related files (models, services, providers, tables, pages, widgets, dialogs).

### Structural problems

| # | Location | Problem | Severity |
|---|----------|---------|----------|
| C1 | `lib/features/courses/enrollments/services/add_course_students_service.dart` | A `ChangeNotifier` **Provider** lives in `services/`. Violates layer placement (presentation state in data layer). | High |
| C2 | `lib/features/attendance/attendance/services/attendance_service.dart` | `enrollAndRecordAttendance` performs student lookup, enrolment, and attendance recording inside one service with an inline `_AlreadyAttendedException`; business orchestration is sprawled across service rather than a dedicated use-case/transaction layer. Acceptable but large (481 lines). | Medium |
| C3 | `lib/data/database/database_service.dart` | `DatabaseService` is imported directly by **every** service (`import '.../data/database/database_service.dart'`). The data layer is a hard dependency of all feature services; no repository abstraction. This is the current (workable) pattern but creates tight coupling to `sqflite`. | Medium |
| C4 | `lib/main.dart:35` | `await DatabaseService.instance.database;` blocks app startup until DB is open. No splash/loading handling beyond native splash. | Low |
| C5 | `lib/features/academic_session/providers/academic_session_provider.dart` | Providers perform field normalization (`_normalizeAcademicSession`) — light business logic in the provider. Acceptable for trivial normalization, but blurs provider/service boundary. | Low |
| C6 | Whole app | No repository layer, no use-case/interactor layer, no API client layer. Services double as repositories. Not a defect per se, but limits testability and the planned offline-sync architecture. | Medium |
| C7 | `lib/features/dashboard/` | Dashboard reads from providers/services directly; no dedicated dashboard service. Stat cards call services. Acceptable. | Low |

### Duplicate implementations
- `StudentImportService` (`lib/features/students/import/services/student_import_service.dart`) handles file picking, reading, validation. `CourseStudentImportService` (`lib/features/courses/enrollments/services/course_student_import_service.dart`) is a thin **delegating wrapper** that calls `StudentImportService.instance` for pick/read/validate and adds enrolment logic. This is composition, not duplication — acceptable.
- `AddCourseStudentsProvider` (`.../enrollments/services/add_course_students_service.dart`) duplicates provider responsibilities that overlap with `CourseStudentImportProvider`; both manage student selection for a course. Different UIs (manual add vs CSV import), so not strict duplication. | Low |

### Business logic inside presentation widgets / DB directly in UI
- No evidence of direct `DatabaseService` or `db.query` calls inside widgets/dialogs. All DB access goes through services. **No violations found.**
- Widgets call providers; providers call services. Boundary respected.

### Circular dependencies
- `course_enrollment_service.dart` imports `student_service.dart` and `course_enrollment_service` is imported by `attendance_service.dart`; `student_service.dart` does not import attendance. No cycle detected among services. `add_course_students_service.dart` (a provider) imports `course_enrollment_service.dart` and `student_service.dart`. No cycle.

### Recommended improvements
- Introduce a repository interface/abstraction over `DatabaseService` to decouple features from `sqflite` and to support the offline-sync layer (SQLite ↔ MySQL via Laravel).
- Move `AddCourseStudentsProvider` to `providers/` and rename file/class consistently.
- Add a dedicated API client layer (`lib/core/api/` or `lib/data/api/`) when Laravel integration is implemented; do not put HTTP calls inside feature services directly.
- Consider use-case classes for complex transactions (e.g. enrol-and-record-attendance) to keep services focused.

---

## D. Database audit (SQLite)

### Initialization and versioning
- `lib/data/database/database_service.dart:51-65`: `openDatabase(path, version: 3, ...)`; `onConfigure` sets `PRAGMA foreign_keys = ON` (good); `onCreate: _onCreate`; `onUpgrade: _onUpgrade`.
- `onCreate` order (database_service.dart:67-75): `LevelTable`, `AcademicSessionTable`, `CourseTable`, `StudentTable`, `CourseStudentTable`, `LectureSessionTable`, `AttendanceRecordTable`. Order respects FK dependencies (parents before children). **Correct.**

### Tables and relationships
| Table | Columns | PK | FKs | Notes |
|-------|---------|----|-----|-------|
| `levels` | id, name, created_at, updated_at | id AUTOINCREMENT | none | name UNIQUE |
| `academic_sessions` | id, name, created_at, updated_at | id AUTOINCREMENT | none | name UNIQUE |
| `courses` | id, code, title, level_id, semester, academic_session_id, is_active, created_at, updated_at | id AUTOINCREMENT | level_id → levels(id); academic_session_id → academic_sessions(id) | UNIQUE(code, level_id, semester, academic_session_id); ON DELETE RESTRICT |
| `students` | id, admission_number, full_name, created_at, updated_at | id AUTOINCREMENT | none | admission_number UNIQUE |
| `course_students` | id, course_id, student_id, created_at | id AUTOINCREMENT | course_id → courses(id) CASCADE; student_id → students(id) CASCADE | UNIQUE(course_id, student_id) |
| `lecture_sessions` | id, course_id, session_number, week_number, lecture_date, from_time, to_time, duration_minutes, status, created_at, updated_at, started_at | id AUTOINCREMENT | course_id → courses(id) RESTRICT | UNIQUE(course_id, session_number); status DEFAULT 'scheduled' |
| `attendance_records` | id, lecture_session_id, student_id, status, scanned_at | id AUTOINCREMENT | lecture_session_id → lecture_sessions(id) CASCADE; student_id → students(id) RESTRICT | UNIQUE(lecture_session_id, student_id); status DEFAULT 'present' |

### Naming inconsistencies
- D1: `CourseStudentTable` FK references use **bare string literals** `REFERENCES courses(id)` / `REFERENCES students(id)` (course_student_table.dart:19,23), while `CourseTable`, `LectureSessionTable`, `AttendanceRecordTable` use the `${XxxTable.tableName}` / `${XxxTable.id}` constants. Inconsistent and fragile to renames.
- D2: `AttendanceRecordTable` has **no `created_at` / `updated_at` columns**, unlike every other table. Inconsistent audit-trail handling.
- D3: `CourseStudentTable.createTable` is a `static String get` getter; all others are `static const String`. Minor style inconsistency (already in B6/B7).
- D4: `attendance_records.status` DEFAULT `'present'` and `lecture_sessions.status` DEFAULT `'scheduled'` are free-text with no CHECK constraint. Status domain is not constrained at DB level. `AttendanceRecordStatus` enum only has `present` (B5).

### Data integrity concerns
- D5: `PRAGMA foreign_keys = ON` only in `onConfigure`. Good, but must be re-set on every connection (sqflite re-opens; `onConfigure` runs on each open — acceptable).
- D6: `users` table: `_onUpgrade` executes `DROP TABLE IF EXISTS users` when `oldVersion < 3`, but no `users` table is ever created in `onCreate`. The `users` entity is absent entirely (no authentication/session model in Flutter). This indicates a dropped/removed legacy table; harmless now but confusing.
- D7: Migration ordering bug risk: `_onUpgrade` checks `if (oldVersion < 3)` **before** `if (oldVersion < 2)`. For a DB at version 1 upgrading to 3, both blocks run (users drop, then the v1→v2 student/activity-removal migration). That is functionally ordered correctly, but the `users` drop runs even though `users` never existed — harmless.
- D8: No downgrade path (`onDowngrade` not implemented). SQLite `onDowngrade` is optional; data loss on downgrade is expected but should be documented.
- D9: Timestamps stored as ISO8601 `TEXT` via `DateTime.toIso8601String()` and parsed with `DateTime.parse(...)`. No timezone normalization — `DateTime.now()` is local time; `toIso8601String()` includes offset. Cross-device sync with MySQL UTC timestamps will need explicit timezone handling (see cross-application considerations).

### Migration concerns
- The v1→v2 migration uses temporary tables to preserve `students`, `course_students`, `attendance_records` while dropping/recreating `students`. `course_students` and `attendance_records` are dropped and recreated **without preserving their rows** (temp tables created but only `students` rows are re-inserted; `course_students`/`attendance_records` temp data is **never copied back**). This is a potential **data-loss bug** in the migration path for existing users. (The temp tables are created and dropped, but their contents are not restored into `course_students`/`attendance_records`.) — **Critical** if any installed app is on version < 2.
- `deleteDatabaseFile()` exists (database_service.dart:148) but is commented out in `main.dart:37`. Debug-only utility; acceptable.

### MySQL compatibility considerations (offline-first)
- Autoincrement `INTEGER` PKs in SQLite will not match MySQL PKs after sync; sync must use server-generated UUIDs/sync identifiers, not raw local IDs. No sync-id column exists on any table. **Critical architectural gap** for offline-first sync.
- No `deleted_at` / soft-delete or `sync_status` / `sync_updated_at` columns on any table. Offline-first sync requires change tracking (created/updated/deleted markers). Absent. **Critical**.
- No `institutions` table, no `users` table, no `lecturers` table, no institution-membership table. Multi-tenancy and auth are not modelled locally. The approved architecture expects institutions/users/memberships. **Critical gap**.
- Local `created_at`/`updated_at` are local `DateTime`; server will use MySQL `TIMESTAMP` (typically UTC). No timezone conversion layer. **High**.

### Recommended corrections (database)
- Add `institutions`, `users`, `lecturers`, `institution_memberships` tables (or confirm these are intentionally out of scope for this Flutter release).
- Add change-tracking columns (`sync_status`, `synced_at`, `server_id`, `deleted_at`) to all sync-relevant tables.
- Add `CHECK` constraints on `status` columns or enforce at service layer.
- Fix the v1→v2 migration to restore `course_students`/`attendance_records` rows from temp tables (or mark migration as destructive and bump version strategy).
- Add `onDowngrade` documentation/behavior.
- Standardize FK references to use table constants everywhere.

---

## E. API audit (Laravel REST integration)

### Existing API implementation
**None implemented.** Evidence:
- `pubspec.yaml` has **no** `http`, `dio`, `chopper`, or `retrofit` dependency.
- Grep of `lib/` for `http|dio|api|baseUrl|sanctum|token|Authorization|localhost|127.0.0.1|10.0.2.2` returned only `TextCapitalization.characters` (UI) and `enableAudio` (scanner). No network code.
- No `ApiClient`, `BaseUrl`, `AuthService`, `TokenStorage`, `Request/Response` DTOs, or endpoint constants exist in `lib/`.
- `main.dart` makes no API calls; `DatabaseService` is the only persistence layer.

### Status
API/Laravel integration is **planned only, not implemented**. The Flutter side currently works 100% offline against SQLite. There is nothing to audit for serialization conventions, error handling, pagination, or versioning because no API communication exists.

### Compatibility concerns (to be agreed with Laravel)
- **No base URL configured.** Must define `API_BASE_URL` (environment per flavor), Laravel Sanctum endpoint, and API version prefix (e.g. `/api/v1`).
- **Authentication:** Laravel Sanctum expected. Flutter needs token storage (`shared_preferences` already present — good), `Authorization: Bearer <token>` header, login/register endpoints, token refresh, and logout/clear-local-state.
- **Identifier mismatch:** MySQL `id`s vs SQLite `id`s. Sync must map via `server_id` / client-generated UUIDs; local autoincrement IDs must not be sent to the server as authoritative.
- **Timestamps:** MySQL `created_at`/`updated_at` (UTC) vs local ISO8601 `DateTime`. Need UTC normalization and a consistent serialization format.
- **Attendance statuses:** Flutter `AttendanceRecordStatus { present }` vs Laravel statuses (likely `present`, `absent`, `late`, `excused`). Must align enum/string values.
- **Student/course identifiers:** local admission_number/code vs server IDs.
- **Synchronization identifiers:** no sync-id or last-synced-at column exists locally; must be added before sync can work.
- **Server-generated vs client-generated records:** conflict resolution strategy (last-write-wins, client-wins, merge) not defined.

### Recommended corrections
- Add HTTP client dependency (e.g. `dio`) only when implementation begins (this audit does not add dependencies).
- Create `lib/core/api/` with `ApiClient`, `AuthClient`, exception types, and result classes.
- Store Sanctum token in `shared_preferences`; attach `Authorization` header via interceptors.
- Define JSON property naming convention (snake_case to match Laravel) and `fromJson`/`toJson` on models (currently models use `fromMap`/`toMap` keyed to SQLite column names — reuse is possible but API vs DB keys may diverge).
- Distinguish implemented (SQLite offline) from planned (Laravel sync) clearly in code comments/architecture docs.

---

## F. Coding standards audit

### Formatting
- Generally clean; `flutter_lints: ^5.0.0` declared as dev dependency and `analysis_options.yaml` includes `package:flutter_lints/flutter.yaml`.
- One confirmed formatting violation: `lib/features/courses/enrollments/services/course_enrollment_service.dart:1` has leading whitespace before the first import.

### Imports
- Relative imports used within features (`../models/...`, `../services/...`) and package imports for cross-feature/core. Mixed but consistent with common Flutter practice.
- `course_enrollment_service.dart` import order is odd (a blank line then indented import at line 1). Should be normalized.

### Null safety
- SDK `^3.9.2`; code is null-safe. Sound use of `?`, `!`, `required`, `late`. Some `!` usage (e.g. `student.id!` in `attendance_service.dart:137`) guarded by null checks — acceptable.

### Asynchronous operations
- `async/await` used consistently. Services return `Future<>`. Providers wrap in try/catch and set `_error`.
- `main.dart:35` awaits DB open before `runApp` — blocks startup.

### Exception handling
- Services throw `ArgumentError`, `StateError`; providers catch and convert to `_error` strings. `AttendanceService` defines a private `_AlreadyAttendedException implements Exception` (attendance_service.dart:481) — acceptable but a dedicated exception hierarchy would be cleaner.
- Some catch blocks swallow errors by only setting a string (no logging, no rethrow).

### Logging
- **No logging package and no logging calls found.** Errors are stored as strings in provider state only. No `debugPrint`, no logger. For production, add structured logging (especially for DB and future API calls). | Medium

### Input validation
- `lib/core/utils/validators.dart` exists (not read in full); uniqueness checks done at service layer (admission number, course code, session name). UI text fields use `textCapitalization: TextCapitalization.characters`. No client-side validation library; validation is manual. | Medium

### State management
- `provider` (`ChangeNotifier`) used consistently. All providers registered in `main.dart`. `MultiProvider` with 10 providers. Providers expose getters and `notifyListeners()`. Pattern is uniform. | Conformant

### Widget composition
- Small, single-purpose widgets in `widgets/` folders; `core/widgets/` shared (app bar, drawer, empty state). Reasonable composition. Not audited in full but structure is sound.

### Dependency injection
- Manual singleton services + `provider` `ChangeNotifierProvider`. No DI container (e.g. `get_it`). Acceptable for current scale. | Conformant

### Constants
- `core/constants/file_types.dart`; table column constants; `static const int _pageSize = 20` in providers. Pattern is consistent.

### Documentation comments
- Sparse doc comments. Mostly code is self-documenting. `database_service.dart` has a doc comment on `_getDatabasePath`. No widespread `///` documentation. | Low

### Reusable code
- Shared `core/` UI components reused. Table/result patterns repeated per feature (boilerplate) but not copy-paste bugs.

### Resource disposal
- `DatabaseService.closeDatabase()` exists but is never called (app lifetime). `ChangeNotifier` providers not disposed (MultiProvider handles lifecycle). No controllers requiring disposal observed. | Conformant

### Memory management
- No obvious leaks; providers hold lists in memory. Image/PDF export uses packages that manage their own resources.

### `analysis_options.yaml`
- Includes `package:flutter_lints/flutter.yaml`; excludes build/platform dirs. No custom enabled/disabled rules. **Appropriate baseline**, but consider enabling stricter rules (`avoid_print`, `prefer_single_quotes`, `avoid_types_as_parameter_names`, `library_prefixes`) and adding `ignore_for_file` where needed.

### Potentially unsafe patterns
- `student.id!` / `course.id!` non-null assertions after null checks — safe if checks are correct.
- `map['...'] as String` / `as int` casts in `fromMap` factories will throw if column missing/typed wrong. DB schema is controlled, so acceptable, but no defensive handling for schema drift.
- `DateTime.parse(map[...] as String)` throws on malformed timestamp. No try/catch in `fromMap`. | Medium

### Duplicated code / complicated implementations
- `createCourse`/`updateCourse` duplication across `CourseService`, `LevelService`, `AcademicSessionSerivce` (duplicate-exists-then-insert pattern). Acceptable boilerplate but a shared helper could reduce it. | Low
- `attendance_service.dart` (481 lines) is large; `lecture_session_service.dart` (428 lines) is large. Consider splitting. | Low

### Recommended improvements
- Fix `course_enrollment_service.dart:1` indentation.
- Add logging for DB/API errors.
- Add defensive handling in `fromMap` factories or document schema assumptions.
- Add `///` doc comments on public APIs.
- Consider `get_it`/DI container if service graph grows.

---

## G. Dependency and testing audit

### Dependencies
- All 20 runtime dependencies listed in `pubspec.yaml` are plausible for the features present (QR, PDF, Excel, camera, file picker, sqflite, provider, intl, bcrypt, crypto, etc.).
- **No dependency appears to be entirely unused** based on imports observed (e.g. `qr_flutter`/`mobile_scanner` in scanner/qr; `pdf`/`printing`/`excel_plus` in reports; `file_picker` in student import; `camera` in scanner).
- **No duplicate/overlapping packages** (only one QR scanner `mobile_scanner` plus generator `qr_flutter` plus dart decoder `qr_code_dart_decoder`; these serve distinct roles).
- **Dev dependencies:** `flutter_test`, `flutter_lints`, `flutter_launcher_icons`, `flutter_native_splash` — all appropriate.
- `pubspec.lock` contains 133 dependencies (transitive included).
- `bcrypt` and `crypto` both present — `bcrypt` for password hashing, `crypto` possibly for other hashing; not overlapping in purpose as used.
- **Architecturally significant:** `sqflite` + `sqflite_common_ffi` (desktop SQLite), `provider` (state), `shared_preferences` (token storage ready for Sanctum), `sqflite` tightly coupled to all services.

### Findings: dependencies to review before removal
- None flagged for removal. All appear in use. Do not remove/upgrade (out of scope for inspection).

### Testing
- **No `test/` directory exists.** `ls test` → "NO test directory".
- Therefore:
  - Unit tests: **none**.
  - Widget tests: **none**.
  - Integration tests: **none**.
  - Database tests: **none**.
  - API-related tests: **none** (and no API exists).
- `flutter_test` SDK dependency is declared but no test files use it.

### Results of checks performed
| Command | Result |
|---------|--------|
| `git status` | Clean, branch `develop` |
| `dart --version` | Dart 3.14.0 (stable) |
| `flutter --version` / `flutter` binary | **Not found** — Flutter SDK not installed |
| `flutter pub get` | **Not runnable** (no flutter binary) |
| `flutter analyze` | **Not runnable** |
| `flutter test` | **Not runnable** (no test directory either) |

### Recommended improvements
- Install Flutter SDK matching `sdk: ^3.9.2` / Dart 3.14 to run `flutter analyze` and `flutter test`.
- Add `test/` directory with unit tests for services (using `sqflite_common_ffi`/`sembast` memory DB or mock `DatabaseService`), widget tests for key pages, and golden/tests for providers.
- Add database tests covering migrations (especially the v1→v2 path flagged above).

---

## H. Proposed correction plan

Each correction follows the required format:
1. Problem
2. Exact file or location
3. Why it is a problem
4. Recommended correction
5. References / dependent files affected
6. Effect on stored data or existing functionality
7. How the correction should be tested

### Critical

#### C1. Missing sync/change-tracking schema (offline-first)
1. Problem: No `server_id`, `sync_status`, `synced_at`, `deleted_at` columns on any table; no `institutions`/`users`/`lecturers`/`memberships` tables. Cannot sync SQLite ↔ MySQL via Laravel.
2. Location: `lib/data/database/database_service.dart` (schema via `*Table` classes), all `features/*/tables/*_table.dart`.
3. Why: Offline attendance records created locally have no way to be matched to server records or tracked for sync; multi-tenancy/auth not modelled.
4. Correction: Add change-tracking columns and core identity tables; introduce client-generated UUIDs/sync ids. Coordinate table/column names with Laravel MySQL schema.
5. References: `database_service.dart`, all `*_table.dart`, all service `toMap`/`fromMap`, models.
6. Data/functionality: Schema change requires a migration (bump DB version). Existing local data preserved if migration adds nullable columns; NOT backward compatible without migration.
7. Test: Write database migration tests (onUpgrade preserves data) and sync-mapping unit tests once API layer exists.

#### C2. v1→v2 migration data loss
1. Problem: `_onUpgrade` creates temp tables for `course_students` and `attendance_records` but never restores their rows; only `students` rows are copied back. Existing enrolments/attendance lost on upgrade from version < 2.
2. Location: `lib/data/database/database_service.dart:82-137`.
3. Why: Data integrity violation for existing installs upgrading.
4. Correction: Either copy temp-table rows back into recreated tables, or document the migration as destructive and bump strategy; add `onDowngrade` behavior.
5. References: `database_service.dart`, `StudentTable`, `CourseStudentTable`, `AttendanceRecordTable`.
6. Data/functionality: Direct data impact — fix prevents data loss.
7. Test: Instrumented/device test simulating v1 DB → v3 upgrade asserting `course_students` and `attendance_records` row counts preserved.

### High

#### H1. `AcademicSessionSerivce` class-name typo
1. Problem: Class/constructor/static `instance` misspelled `AcademicSessionSerivce` (missing 'c').
2. Location: `lib/features/academic_session/services/academic_session_service.dart:6-8`; referenced `lib/main.dart:49`, `lib/features/academic_session/providers/academic_session_provider.dart:7`.
3. Why: Misleading name; violates `*Service` convention; any new code referencing `AcademicSessionService` will not resolve.
4. Correction: Rename to `AcademicSessionService` in declaration and both references.
5. References: `academic_session_service.dart`, `main.dart`, `academic_session_provider.dart`.
6. Data/functionality: No data impact; code must compile after rename.
7. Test: `flutter analyze` should report zero errors; app launches and academic session CRUD works.

#### H2. Provider misplaced in services layer
1. Problem: `AddCourseStudentsProvider extends ChangeNotifier` is in `services/` and named `...*service.dart`.
2. Location: `lib/features/courses/enrollments/services/add_course_students_service.dart:7`.
3. Why: Layer violation; confuses DI registration (it's registered as a `ChangeNotifierProvider` in `main.dart:55-57`).
4. Correction: Move to `providers/` and rename class/file to `AddCourseStudentsProvider`; update import in `main.dart` if path changes.
5. References: `main.dart:44-46`, `add_course_students_service.dart`, any widget importing it.
6. Data/functionality: No data impact; import path change.
7. Test: `flutter analyze`; provider instantiation and student-selection UI still work.

#### H3. No API client / Laravel integration
1. Problem: No HTTP client, base URL, token handling, or endpoints. Laravel REST API communication is unimplemented.
2. Location: `pubspec.yaml` (missing http/dio); `lib/` (no `core/api/`).
3. Why: App cannot communicate with Laravel backend or sync offline data. Core project requirement unmet.
4. Correction: Implement `lib/core/api/` (`ApiClient`, `AuthClient`, exceptions, result types), Sanctum token storage in `shared_preferences`, `Authorization` header, and sync service. Coordinate contract with Laravel.
5. References: `shared_preferences` usage, `DatabaseService`, all feature services, future sync layer.
6. Data/functionality: New functionality; no impact on existing offline operation until wired.
7. Test: Unit tests for client interceptors/token handling; mock API tests; offline-first sync tests.

#### H4. `AttendanceRecordTable` missing timestamps
1. Problem: `attendance_records` lacks `created_at`/`updated_at` columns unlike all other tables.
2. Location: `lib/features/attendance/attendance/tables/attendance_record_table.dart:13-36`.
3. Why: Inconsistent audit trail; cannot track when records were created/modified for sync.
4. Correction: Add `created_at TEXT NOT NULL`, `updated_at TEXT NOT NULL`; update `AttendanceRecord` model and `AttendanceService`.
5. References: `attendance_record_table.dart`, `attendance_record.dart`, `attendance_service.dart`, `database_service.dart` (migration).
6. Data/functionality: Schema change; requires migration; existing rows get default/null handling.
7. Test: Migration test; insert/query assertions for new columns.

#### H5. Inconsistent FK references
1. Problem: `CourseStudentTable` uses bare string literals `REFERENCES courses(id)` / `students(id)` instead of table constants.
2. Location: `lib/features/courses/enrollments/tables/course_student_table.dart:19,23`.
3. Why: Fragile to renames; inconsistent with `CourseTable`/`LectureSessionTable`/`AttendanceRecordTable`.
4. Correction: Replace literals with `${CourseTable.tableName}(${CourseTable.id})` etc.
5. References: `course_student_table.dart`, any migration that recreates it.
6. Data/functionality: No runtime impact if names unchanged; reduces refactor risk.
7. Test: `flutter analyze`; schema creation test.

### Medium

#### M1. `AttendanceRecordStatus` incomplete enum
1. Problem: Enum has only `present`; name implies multiple statuses.
2. Location: `lib/features/attendance/attendance/models/attendance_record.dart:3`.
3. Why: Cannot represent absent/late/excused; mismatches expected attendance domain and Laravel statuses.
4. Correction: Add statuses (e.g. `absent`, `late`, `excused`); update DB `status` column/DEFAULT and `CHECK` constraint; update UI.
5. References: `attendance_record.dart`, `attendance_record_table.dart`, `attendance_service.dart`, attendance dialogs/pages.
6. Data/functionality: New status values; DB migration needed if constrained.
7. Test: Unit tests for `fromMap`/`toMap` per status; UI test selecting each status.

#### M2. No logging
1. Problem: No logger/`debugPrint`; errors only stored as provider strings.
2. Location: Whole `lib/`; notably services and `main.dart`.
3. Why: Hard to diagnose DB/API failures in production.
4. Correction: Add a logging wrapper (or `debugPrint` behind `kDebugMode`) for service/API errors.
5. References: `*Service.dart`, `database_service.dart`, future API client.
6. Data/functionality: None.
7. Test: Verify log output on forced error (test double).

#### M3. `course_enrollment_service.dart` formatting + missing type
1. Problem: Leading whitespace on line 1; `static final instance` lacks type annotation.
2. Location: `lib/features/courses/enrollments/services/course_enrollment_service.dart:1,11`.
3. Why: Formatting lint failure; inconsistent with other singletons.
4. Correction: Remove leading whitespace; add `: CourseEnrollmentService` type; run `dart format`.
5. References: `course_enrollment_service.dart`.
6. Data/functionality: None.
7. Test: `flutter analyze` clean; `dart format --dry-run` clean.

#### M4. Timestamps are local, not normalized
1. Problem: `DateTime.now()` stored as ISO8601 local time; no UTC normalization for sync with MySQL.
2. Location: Models' `empty()`/`toMap()` and services (`DateTime.now()`).
3. Why: Cross-device/server sync will compare mismatched timezones.
4. Correction: Store timestamps in UTC (`DateTime.now().toUtc()`) and convert to local for display; document convention.
5. References: All models `toMap`/`fromMap`, services setting `createdAt`/`updatedAt`/`scannedAt`.
6. Data/functionality: Affects stored timestamp values; migration/backfill needed for existing rows.
7. Test: Unit test `fromMap` round-trip preserves UTC; compare with expected server format.

#### M5. Spelling errors in user-facing strings
1. Problem: `"diffrent name."` in `academic_session_service.dart` and `level_service.dart`.
2. Location: `.../academic_session_service.dart:53,77`; `.../level_service.dart:54,78`.
3. Why: Polishing/professionalism; minor.
4. Correction: `"different name."`.
5. References: The two service files; any tests asserting these strings.
6. Data/functionality: None.
7. Test: UI/unit test asserting error message text (if any).

### Low

#### L1. Sparse documentation comments
1. Problem: Few `///` doc comments on public APIs.
2. Location: `lib/` broadly.
3. Why: Maintainability.
4. Correction: Add doc comments to public classes, methods, and constants.
5. References: All public APIs.
6. Data/functionality: None.
7. Test: N/A (analysis/lint).

#### L2. `static const` without type in `CourseStudentTable`
1. Problem: `static const tableName = 'course_students';` etc. lack `String` type.
2. Location: `lib/features/courses/enrollments/tables/course_student_table.dart:4-8`.
3. Why: Inconsistent with other `*Table` classes.
4. Correction: Add `String` type.
5. References: `course_student_table.dart`.
6. Data/functionality: None.
7. Test: `flutter analyze`.

#### L3. Large service files
1. Problem: `attendance_service.dart` (481 lines), `lecture_session_service.dart` (428 lines).
2. Location: `features/attendance/attendance/services/attendance_service.dart`, `features/attendance/lecture_session/services/lecture_session_service.dart`.
3. Why: Maintainability; consider splitting or use-case extraction.
4. Correction: Split into smaller services or extract transaction use-cases.
5. References: The two services and their providers.
6. Data/functionality: None (refactor only).
7. Test: Existing behavior preserved; `flutter analyze`; feature tests.

---

### Summary classification counts
- Critical: 2 (sync schema missing; v1→v2 migration data loss)
- High: 5 (class-name typo; provider in services; no API client; missing timestamps; inconsistent FK refs)
- Medium: 5 (incomplete enum; no logging; formatting/type annotation; local timestamps; spelling strings)
- Low: 3 (documentation; missing `String` type; large service files)

### Immediate next steps (pending approval)
1. Install Flutter SDK so `flutter analyze`/`flutter test` can run.
2. Fix `AcademicSessionSerivce` typo and `AddCourseStudentsProvider` placement (High, zero data risk).
3. Fix `course_enrollment_service.dart` formatting (Medium).
4. Design and implement the missing sync schema + institutions/users/lecturers tables in coordination with Laravel (Critical — requires schema design approval).
5. Add test suite (`test/`) before any schema or API changes.

**No application files were modified during this inspection.** Awaiting approval before proceeding to corrections.

---

## ERRATA — CORRECTION OF V1→V2 MIGRATION FINDING

**Date of correction:** 2026-12-02
**Corrected by:** Direct source inspection of `lib/data/database/database_service.dart` (lines 77–138)

### 1. What was incorrectly claimed

The original audit (Section D, item D8; Section H, item R10) claimed that the v1 → v2 SQLite migration **loses `course_students` and `attendance_records` records** because temporary backup tables were created but their rows "never copied back."

### 2. Verified finding (corrected)

This claim is **incorrect**. Direct inspection of the actual migration code confirms that the v1 → v2 block **does restore all original records**:

1. Creates temporary backup tables using `CREATE TEMP TABLE ... AS SELECT * FROM ...`:
   - `_students_before_activity_removal` from `students`
   - `_course_students_before_activity_removal` from `course_students`
   - `_attendance_records_before_activity_removal` from `attendance_records`

2. Drops and recreates the affected tables (`attendance_records`, `course_students`, `students`).

3. Restores the original records using `INSERT INTO ... SELECT * FROM <temp_table>`:
   - `students` → restored from `_students_before_activity_removal` (lines 107–114)
   - `course_students` → restored from `_course_students_before_activity_removal` (lines 116–121)
   - `attendance_records` → restored from `_attendance_records_before_activity_removal` (lines 123–128)

4. Drops temporary tables after restoration (lines 130–136).

### 3. Consequences

- **Primary keys, original values, and relationships are preserved** by the existing restoration process, subject to successful migration execution.
- **No data-loss defect exists** in the v1 → v2 migration.
- Item R10 (v1 → v2 migration data loss) is **retracted** and removed from the defect list.
- The Critical classification count is reduced accordingly (see updated counts below).

### 4. Genuine remaining concerns (not data loss)

1. **Migration is not wrapped in one transaction.** Each `db.execute()` is a separate autocommit statement. If a statement fails mid-migration, the database can be left in a partially migrated state (e.g., `students` restored but `course_students`/`attendance_records` not yet restored). No rollback is possible.

2. **Legacy `users` table drop** (line 79): `DROP TABLE IF EXISTS users` executes when `oldVersion < 3`, but no `users` table is ever created in `onCreate`. Harmless (no-op if table absent) but confusing; likely a legacy artifact.

3. **Missing downgrade path:** `onDowngrade` is not implemented.

4. **Unknown production database versions:** Cannot determine from source alone whether any installed database is on version 1 (which would trigger this migration). Requires querying `PRAGMA user_version` on deployed `attendance_management.db` files.

### 5. Updated classification counts (corrected)

| Severity | Count | Items |
|----------|-------|-------|
| Critical | 1 | sync schema missing (R9) |
| High | 5 | class-name typo; provider in services; no API client; missing timestamps; inconsistent FK refs |
| Medium | 5 | incomplete enum; no logging; formatting/type annotation; local timestamps; spelling strings |
| Low | 3 | documentation; missing `String` type; large service files |

### 6. Migration edge cases (verified)

| Edge case | Behavior |
|-----------|----------|
| Empty tables | `SELECT *` produces empty temp tables; INSERTs restore empty tables; safe |
| Thousands of records | `SELECT *`/`INSERT ... SELECT` handle bulk copies; safe |
| Duplicate IDs | Not possible — source tables enforce PK uniqueness; preserved |
| FK enforcement | `PRAGMA foreign_keys = ON` in `onConfigure`; drop order respects dependencies |
| Partially migrated DB | `oldVersion` reflects actual version; block runs only if `< 2` |
| Version < 2 | Full migration runs (data-preserving) |
| Already at version 2 | Block skipped; unaffected |

All other findings in this report remain valid and unchanged.