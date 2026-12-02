# UNIATTEND — FLUTTER REMEDIATION PLAN

**Source:** `FLUTTER_AUDIT_REPORT.md` (audit findings)
**Status:** Planning only — no application files modified
**Date:** 2026-12-02

---

## 0. Executive summary

The audit identified a working offline-first Flutter app with a generally sound layered architecture (SQLite → `*Service` singletons → `ChangeNotifier` providers → UI). The defects range from a compile-risk class-name typo and dead-code duplication to a data-losing SQLite migration. This plan separates findings into **correct now**, **later roadmap**, and **further investigation**, and gives each a recommended implementation order.

Safety restrictions observed: no source files edited, no schemas/migrations changed, no dependencies added/removed, no branch/commit changes.

---

## 1. Classification of findings

### Correct now (this stage) — defects with clear fixes, low/no data risk

| ID | Finding | Severity |
|----|---------|----------|
| R1 | `AcademicSessionSerivce` class-name typo | High |
| R2 | Duplicate `AddCourseStudentsProvider` (dead code in `services/`) | High |
| R3 | `course_student_table.dart` bare-string FK references | Medium |
| R4 | `course_student_table.dart` missing `String` type on constants + `static String get createTable` | Low |
| R5 | `course_enrollment_service.dart:1` leading whitespace | Low |
| R6 | `course_enrollment_service.dart:11` `static final instance` missing type annotation | Low |
| R7 | `"diffrent name."` spelling (academic_session + level services) | Low |
| R8 | Sparse documentation comments | Low |

### Later roadmap (post this stage) — architectural, requires coordination / new dependencies

| ID | Finding | Severity | Roadmap stage |
|----|---------|----------|---------------|
| R9 | Missing sync/change-tracking schema (`server_id`, `sync_status`, `synced_at`, `deleted_at`) | Critical | Schema/sync stage (after Laravel contract agreed) |
| R10 | v1→v2 migration data loss (`course_students`, `attendance_records`) | Critical | Database migration stage (before any version bump) |
| R11 | No Laravel API client / Sanctum token handling | High | API integration stage |
| R12 | Missing `created_at`/`updated_at` on `attendance_records` | Medium | Database schema stage |
| R13 | Local (non-UTC) timestamps | Medium | Sync stage |
| R14 | `AttendanceRecordStatus` enum only `present` | Medium | Domain/model stage |
| R15 | No logging | Medium | Observability stage |
| R16 | No `test/` directory / no test coverage | Medium | Testing stage |
| R17 | Large service files (`attendance_service.dart`, `lecture_session_service.dart`) | Low | Refactoring stage |

### Further investigation (requires more info before correcting)

| ID | Finding | Why investigation needed |
|----|---------|--------------------------|
| R18 | `users` table `DROP TABLE IF EXISTS` in `onUpgrade` but `users` never created | Confirm whether `users` is a legacy artifact to remove or a planned table; coordinate with Laravel auth model |
| R19 | Whether any installed production app is on DB version < 2 (affected by R10) | Determines urgency and backfill strategy for R10 |
| R20 | Exact Laravel attendance status values (`present`/`absent`/`late`/`excused`) | Needed before extending `AttendanceRecordStatus` (R14) |
| R21 | Whether `institutions`/`lecturers`/`memberships` are in scope for this Flutter release | Determines whether to add those tables now or later |

---

## 2. Detailed remediation items

### R1 — `AcademicSessionSerivce` class-name typo (High — correct now)

**Actual cause:** `lib/features/academic_session/services/academic_session_service.dart:6-8` declares `class AcademicSessionSerivce` (misspelled "Serivce"), with matching constructor and static `instance`.

**Affected files:**
- `lib/features/academic_session/services/academic_session_service.dart:6,7,8` — declaration
- `lib/main.dart:49` — `AcademicSessionProvider(AcademicSessionSerivce.instance)`
- `lib/features/academic_session/providers/academic_session_provider.dart:7` — `final AcademicSessionSerivce _service;`

**Recommended correction:** Rename `AcademicSessionSerivce` → `AcademicSessionService` in the service declaration (class, constructor, static field) and in both reference sites. Do NOT rename the file (it is already `academic_session_service.dart`, matching the corrected name).

**Other references affected:** None beyond the three files above.

**Database migration / existing-data implications:** None (compile-time symbol rename only).

**Tests & verification:** `flutter analyze` reports zero errors; app launches; academic session CRUD (create/read/update/delete) works.

**Stage:** Correct now. **Order:** 1.

---

### R2 — Duplicate `AddCourseStudentsProvider` / dead code (High — correct now)

**Actual cause:** `AddCourseStudentsProvider extends ChangeNotifier` is defined in TWO files:
- `lib/features/courses/enrollments/providers/add_course_students_provider.dart` (line 8) — imported and used; richer version (`createAndEnrollStudent`, `selectedCount`, `addSelectedStudents` returns `int`).
- `lib/features/courses/enrollments/services/add_course_students_service.dart` (line 7) — NOT imported anywhere (verified by grep: zero importers). Dead code; older/simpler version (`addSelectedStudents` returns `Future<void>`, no `createAndEnrollStudent`, no `selectedCount`).

Both files declare the same top-level class name `AddCourseStudentsProvider`. Only the `providers/` version is wired in `main.dart` (via `ChangeNotifierProvider`) and used by `course_details_page.dart:98` and `add_course_students_dialog.dart:34/55/74`.

**Affected files:**
- `lib/features/courses/enrollments/services/add_course_students_service.dart` — dead duplicate (delete)
- `lib/features/courses/enrollments/providers/add_course_students_provider.dart` — canonical (keep)
- `lib/main.dart:55-57` — registers `AddCourseStudentsProvider` (verify it imports the providers version — confirmed via `course_details_page.dart:7` and `add_course_students_dialog.dart:1`)
- `lib/features/courses/pages/course_details_page.dart:7,98`
- `lib/features/courses/enrollments/dialogs/add_course_students_dialog.dart:1,34,55,74`

**Recommended correction:** Delete `lib/features/courses/enrollments/services/add_course_students_service.dart` (dead duplicate). Keep the `providers/` version. No import changes needed because nothing imports the `services/` version.

**Other references affected:** None (the dead file has zero importers).

**Database migration / existing-data implications:** None.

**Tests & verification:** `flutter analyze` zero errors; `Add Students` dialog still opens, loads students, toggles selection, adds students, creates+enrolls a student.

**Stage:** Correct now. **Order:** 2.

---

### R3 — `course_student_table.dart` bare-string FK references (Medium — correct now)

**Actual cause:** `lib/features/courses/enrollments/tables/course_student_table.dart:19` uses `REFERENCES courses(id)` and line 23 uses `REFERENCES students(id)` — bare string literals instead of `${CourseTable.tableName}(${CourseTable.id})` / `${StudentTable.tableName}(${StudentTable.id})` constants, unlike `CourseTable`, `LectureSessionTable`, and `AttendanceRecordTable`.

**Affected files:**
- `lib/features/courses/enrollments/tables/course_student_table.dart:19,23`

**Recommended correction:** Replace bare literals with table-constant references:
- `REFERENCES ${CourseTable.tableName}(${CourseTable.id})`
- `REFERENCES ${StudentTable.tableName}(${StudentTable.id})`
Add `import` for `course_table.dart` and `student_table.dart` if not already present (check current imports — file currently has no imports; it will need them).

**Other references affected:** Any migration/SQL that references `course_students` FKs by string; only `database_service.dart` `_onCreate`/`_onUpgrade` execute this DDL.

**Database migration / existing-data implications:** None at runtime if table/column names unchanged. Reduces breakage risk on future renames. No schema change.

**Tests & verification:** `flutter analyze`; database opens and `course_students` table creates successfully; enrolment insert works.

**Stage:** Correct now. **Order:** 3.

---

### R4 — `course_student_table.dart` inconsistent declarations (Low — correct now)

**Actual cause:** `lib/features/courses/enrollments/tables/course_student_table.dart:4-8` declares `static const tableName`, `id`, `courseId`, `studentId`, `createdAt` WITHOUT explicit `String` type (all other `*Table` classes use `static const String`). Line 10 declares `createTable` as `static String get createTable` (a getter) instead of `static const String createTable`.

**Affected files:**
- `lib/features/courses/enrollments/tables/course_student_table.dart:4-10`

**Recommended correction:** Add `String` type annotations to all five constants; change `static String get createTable` to `static const String createTable`.

**Other references affected:** None.

**Database migration / existing-data implications:** None.

**Tests & verification:** `dart format --dry-run` clean; `flutter analyze` zero lint/errors on this file.

**Stage:** Correct now. **Order:** 4.

---

### R5 — `course_enrollment_service.dart:1` leading whitespace (Low — correct now)

**Actual cause:** Line 1 begins with leading spaces before the `import` statement.

**Affected files:**
- `lib/features/courses/enrollments/services/course_enrollment_service.dart:1`

**Recommended correction:** Remove leading whitespace; run `dart format` on the file.

**Other references affected:** None.

**Database migration / existing-data implications:** None.

**Tests & verification:** `dart format --dry-run` clean; `flutter analyze` clean.

**Stage:** Correct now. **Order:** 5.

---

### R6 — `course_enrollment_service.dart:11` missing type annotation on `instance` (Low — correct now)

**Actual cause:** `static final instance = CourseEnrollmentService._();` lacks the explicit type (`static final CourseEnrollmentService instance = ...;`), inconsistent with all other singletons.

**Affected files:**
- `lib/features/courses/enrollments/services/course_enrollment_service.dart:11`

**Recommended correction:** Add explicit type annotation.

**Other references affected:** None.

**Database migration / existing-data implications:** None.

**Tests & verification:** `flutter analyze` clean.

**Stage:** Correct now. **Order:** 6.

---

### R7 — `"diffrent name."` spelling (Low — correct now)

**Actual cause:** User-facing error string misspells "different" as "diffrent".

**Affected files:**
- `lib/features/academic_session/services/academic_session_service.dart:53,77`
- `lib/features/levels/services/level_service.dart:54,78`

**Recommended correction:** Change `"diffrent name."` → `"different name."` in all four sites.

**Other references affected:** Any test asserting these exact strings (none currently, since no tests exist).

**Database migration / existing-data implications:** None.

**Tests & verification:** Unit/UI test asserting error message text (if tests added later).

**Stage:** Correct now. **Order:** 7.

---

### R8 — Sparse documentation comments (Low — correct now, optional)

**Actual cause:** Few `///` doc comments on public APIs across `lib/`.

**Recommended correction:** Add doc comments to public classes, methods, and constants (focus on services and providers first).

**Stage:** Correct now (optional) / later. **Order:** 8 (low priority).

---

### R9 — Missing sync/change-tracking schema (Critical — LATER roadmap)

**Actual cause:** No `server_id`, `sync_status`, `synced_at`, `deleted_at` columns on any table; no `institutions`, `users`, `lecturers`, or `institution_memberships` tables. Offline-first SQLite↔MySQL sync via Laravel cannot be implemented without these.

**Affected files:** `lib/data/database/database_service.dart` and all `features/*/tables/*_table.dart`; all models/services that call `toMap`/`fromMap`.

**Recommended correction:** Do NOT implement now. This requires:
1. Agreeing the Laravel MySQL schema (institutions, users, lecturers, memberships, sync-id convention).
2. Designing client-generated UUID/sync-id strategy (so local autoincrement IDs are not sent as authoritative).
3. Adding change-tracking columns and new tables via a new DB version migration.

**Database migration / existing-data implications:** Schema change — requires a new `database_version` bump and an `onUpgrade` migration that preserves existing data (add nullable columns). Must not repeat the R10 data-loss pattern.

**Tests & verification:** Migration tests; sync-mapping tests once API layer exists.

**Stage:** LATER — Schema/sync stage (after Laravel contract agreed). **Do not implement now** per safety restrictions (no premature sync tables).

---

### R10 — v1 → v2 migration data loss (Critical — LATER roadmap, investigate first)

**Actual cause:** `lib/data/database/database_service.dart:82-137` (`_onUpgrade`, block `if (oldVersion < 2)`):
1. Creates temp table `_students_before_activity_removal` (id, admission_number, full_name, created_at, updated_at) from `students`.
2. Creates temp table `_course_students_before_activity_removal` (`SELECT * FROM course_students`).
3. Creates temp table `_attendance_records_before_activity_removal` (`SELECT * FROM attendance_records`).
4. `DROP TABLE` + `CREATE TABLE` for `attendance_records`, `course_students`, `students`.
5. Re-inserts ONLY `students` rows from `_students_before_activity_removal`.
6. `DROP TABLE` the three temp tables — **but `_course_students_before_activity_removal` and `_attendance_records_before_activity_removal` row data are never copied back** into the recreated `course_students` and `attendance_records` tables.

**Records and tables lost on upgrade from version < 2:**
- All `course_students` enrolment rows (course_id ↔ student_id links).
- All `attendance_records` rows (scanned attendance).
- `students` rows are preserved (re-inserted).
- `levels`, `academic_sessions`, `courses`, `lecture_sessions` are untouched by this block.

**Could existing installations be affected?** Only if an installed app is on SQLite database version 1 and upgrades to version ≥ 2. Need to verify (R19) whether any production/dev install is on version < 2. If yes, data loss has already occurred or will occur on next upgrade.

**Recommended correction (data-preserving migration strategy):**
1. Keep the temp-table approach but, after recreating `course_students` and `attendance_records`, `INSERT ... SELECT` the rows back from the temp tables before dropping them.
2. Order of operations: recreate `students` and re-insert students; recreate `course_students` and re-insert from `_course_students_before_activity_removal`; recreate `attendance_records` and re-insert from `_attendance_records_before_activity_removal`; then drop temp tables.
3. Alternatively, if the migration is only ever run in development, document it as destructive and bump to a clean version strategy — but for production safety, use the data-preserving approach.
4. Add unit/device tests that simulate v1→v3 upgrade and assert row counts for `course_students` and `attendance_records` are preserved.

**Affected files:** `lib/data/database/database_service.dart:82-137`.

**Other references affected:** `StudentTable`, `CourseStudentTable`, `AttendanceRecordTable` DDL; any code relying on enrolment/attendance data after upgrade.

**Database migration / existing-data implications:** Direct data impact — this fix prevents data loss. Must be tested with a simulated v1 database file.

**Stage:** LATER — Database migration stage. **Order:** first database-related item (before any version bump). **Investigate first (R19):** confirm whether any install is on version < 2.

---

### R11 — No Laravel API client / Sanctum token handling (High — LATER roadmap)

**Actual cause:** `pubspec.yaml` has no `http`/`dio`/REST client; `lib/` has no `ApiClient`, `AuthClient`, base URL, token storage, or endpoint constants. Confirmed by grep: no network code in `lib/`.

**Recommended correction:** Do NOT implement now. When the API stage begins:
1. Add HTTP client dependency (only then).
2. Create `lib/core/api/` (`ApiClient`, `AuthClient`, exceptions, result types).
3. Store Sanctum token in `shared_preferences` (already a dependency).
4. Attach `Authorization: Bearer <token>` via interceptors.
5. Define JSON naming convention (snake_case to match Laravel) and `fromJson`/`toJson` on models.

**Stage:** LATER — API integration stage. **Do not implement now.**

---

### R12 — Missing `created_at`/`updated_at` on `attendance_records` (Medium — LATER roadmap)

**Actual cause:** `lib/features/attendance/attendance/tables/attendance_record_table.dart` has no `created_at`/`updated_at` columns, unlike every other table.

**Recommended correction:** Add `created_at TEXT NOT NULL` and `updated_at TEXT NOT NULL`; update `AttendanceRecord` model and `AttendanceService` inserts. Requires a DB migration (new version) with backfill/default for existing rows.

**Stage:** LATER — Database schema stage.

---

### R13 — Local (non-UTC) timestamps (Medium — LATER roadmap)

**Actual cause:** `DateTime.now()` stored via `toIso8601String()` (local time with offset) in models/services; no UTC normalization for sync with MySQL UTC timestamps.

**Recommended correction:** Store timestamps in UTC (`DateTime.now().toUtc()`); convert to local for display; document convention. Coordinate with Laravel `created_at`/`updated_at` (UTC).

**Stage:** LATER — Sync stage.

---

### R14 — `AttendanceRecordStatus` enum only `present` (Medium — LATER roadmap)

**Actual cause:** `lib/features/attendance/attendance/models/attendance_record.dart:3` declares `enum AttendanceRecordStatus { present }` only.

**Recommended correction:** Do NOT extend until Laravel status values are confirmed (R20). Then add `absent`, `late`, `excused` (or per Laravel contract), update DB `status` DEFAULT/CHECK, and UI.

**Stage:** LATER — Domain/model stage (after R20).

---

### R15 — No logging (Medium — correct now / later)

**Actual cause:** No logger/`debugPrint`; errors stored only as provider strings.

**Recommended correction:** Add a logging wrapper (or `debugPrint` behind `kDebugMode`) for service and DB errors. Low risk.

**Stage:** Correct now (optional) or Observability stage.

---

### R16 — No `test/` directory / no test coverage (Medium — LATER roadmap)

**Actual cause:** No `test/` directory; `flutter_test` declared but unused.

**Recommended correction:** Add `test/` with unit tests for services/providers, widget tests for key pages, and migration tests (especially R10). Requires Flutter SDK installed to run.

**Stage:** LATER — Testing stage.

---

### R17 — Large service files (Low — LATER roadmap)

**Actual cause:** `attendance_service.dart` (481 lines), `lecture_session_service.dart` (428 lines).

**Recommended correction:** Split into smaller services or extract transaction use-cases (refactor only; preserve behavior).

**Stage:** LATER — Refactoring stage.

---

### R18 — `users` table `DROP TABLE IF EXISTS` but never created (Further investigation)

**Actual cause:** `lib/data/database/database_service.dart:79` drops `users` when `oldVersion < 3`, but no `users` table is created in `onCreate`. Likely a legacy artifact.

**Investigation needed:** Confirm whether `users` is a leftover to remove or a planned table; coordinate with Laravel auth model before removing the drop line.

**Stage:** Further investigation.

---

### R19 — Production DB version < 2 affected? (Further investigation)

**Investigation needed:** Determine whether any installed/dev database is on version 1 (affected by R10 data loss). Determines urgency of R10 fix.

**Stage:** Further investigation.

---

### R20 — Laravel attendance status values (Further investigation)

**Investigation needed:** Confirm exact Laravel status enum values before extending `AttendanceRecordStatus` (R14).

**Stage:** Further investigation.

---

### R21 — Scope of `institutions`/`lecturers`/`memberships` (Further investigation)

**Investigation needed:** Confirm whether these entities are in scope for this Flutter release before adding tables (R9).

**Stage:** Further investigation.

---

## 3. Recommended implementation order

| Order | ID | Finding | Severity | Stage |
|-------|----|---------|----------|-------|
| 1 | R1 | `AcademicSessionSerivce` typo | High | Correct now |
| 2 | R2 | Duplicate `AddCourseStudentsProvider` dead code | High | Correct now |
| 3 | R3 | Bare-string FK refs in `course_student_table` | Medium | Correct now |
| 4 | R4 | Missing `String` type / getter-style `createTable` | Low | Correct now |
| 5 | R5 | Leading whitespace `course_enrollment_service.dart:1` | Low | Correct now |
| 6 | R6 | Missing type annotation on `instance` | Low | Correct now |
| 7 | R7 | `"diffrent name."` spelling | Low | Correct now |
| 8 | R8 | Sparse doc comments | Low | Correct now (optional) |
| 9 | R15 | No logging | Medium | Correct now (optional) |
| 10 | R19 | Investigate production DB version < 2 | — | Further investigation |
| 11 | R18 | Investigate `users` table drop | — | Further investigation |
| 12 | R20 | Confirm Laravel attendance statuses | — | Further investigation |
| 13 | R21 | Confirm `institutions`/`lecturers` scope | — | Further investigation |
| 14 | R10 | Fix v1→v2 migration data loss | Critical | Later — database migration |
| 15 | R9 | Add sync/change-tracking schema | Critical | Later — schema/sync stage |
| 16 | R12 | Add `created_at`/`updated_at` to `attendance_records` | Medium | Later — database schema |
| 17 | R13 | UTC timestamp normalization | Medium | Later — sync stage |
| 18 | R14 | Extend `AttendanceRecordStatus` | Medium | Later — domain/model (after R20) |
| 19 | R11 | Laravel API client / Sanctum | High | Later — API integration |
| 20 | R16 | Add `test/` directory & coverage | Medium | Later — testing |
| 21 | R17 | Split large service files | Low | Later — refactoring |

---

## 4. Safety & approval notes

- No application source files were modified in producing this plan.
- No database schemas or migrations were modified.
- No dependencies added, removed, or upgraded.
- No Git branches or commits changed.
- `FLUTTER_AUDIT_REPORT.md` preserved.
- Items R9, R11, R12, R13, R14 intentionally deferred: they introduce new tables/API/behavior and must wait for the Laravel contract and an approved roadmap stage.
- Item R10 (migration data loss) is marked **Critical** but deferred to the database-migration stage because correcting it requires a version bump and tested migration; it must not be done prematurely without confirming R19.

Please review and approve the plan before any implementation begins.

---

## ERRATA — CORRECTION OF V1→V2 MIGRATION FINDING

**Date of correction:** 2026-12-02
**Corrected by:** Direct source inspection of `lib/data/database/database_service.dart` (lines 77–138)

### 1. What was incorrectly claimed

Item R10 in this plan classified the v1 → v2 SQLite migration as **Critical** with a claim of data loss: "`course_students` and `attendance_records` rows lost on upgrade from version < 2."

### 2. Verified finding (corrected)

This claim is **incorrect**. Direct inspection confirms the migration **is data-preserving**:

1. **Backups:** Creates temporary tables using `CREATE TEMP TABLE ... AS SELECT * FROM ...` for `students`, `course_students`, and `attendance_records`.
2. **Drop & recreate:** Drops and recreates the affected tables (`attendance_records`, `course_students`, `students`).
3. **Restoration:** Restores all original records using `INSERT INTO ... SELECT * FROM <temp_table>` — including `course_students` (lines 116–121) and `attendance_records` (lines 123–128).
4. **Cleanup:** Drops temporary tables after restoration (lines 130–136).

**Primary keys, original values, and relationships are preserved** subject to successful migration execution. Item R10 is **retracted** and removed from the remediation list.

### 3. Genuine remaining concerns (not data loss)

1. **Migration is not wrapped in one transaction.** Each `db.execute()` autocommits independently. A failure mid-migration can leave a partially migrated database (e.g., `students` restored but `course_students`/`attendance_records` not yet restored). No rollback is possible. Wrapping the `oldVersion < 2` block in `db.transaction()` is the recommended correction if atomicity is desired.

2. **Legacy `users` table drop** (line 79): `DROP TABLE IF EXISTS users` runs when `oldVersion < 3`, but no `users` table is ever created in `onCreate`. Harmless (no-op if absent) but confusing; likely a legacy artifact.

3. **Missing downgrade path:** `onDowngrade` is not implemented.

4. **Unknown production database versions:** Cannot determine from source whether any installed database is on version 1 (which triggers this migration). Requires querying `PRAGMA user_version` on deployed `attendance_management.db` files.

### 4. Updated implementation order (corrected)

R10 is removed from the order table. The corrected order is:

| Order | ID | Finding | Severity | Stage |
|-------|----|---------|----------|-------|
| 1 | R1 | `AcademicSessionSerivce` typo | High | Correct now |
| 2 | R2 | Duplicate `AddCourseStudentsProvider` dead code | High | Correct now |
| 3 | R3 | Bare-string FK refs in `course_student_table` | Medium | Correct now |
| 4 | R4 | Missing `String` type / getter-style `createTable` | Low | Correct now |
| 5 | R5 | Leading whitespace `course_enrollment_service.dart:1` | Low | Correct now |
| 6 | R6 | Missing type annotation on `instance` | Low | Correct now |
| 7 | R7 | `"diffrent name."` spelling | Low | Correct now |
| 8 | R8 | Sparse doc comments | Low | Correct now (optional) |
| 9 | R15 | No logging | Medium | Correct now (optional) |
| 10 | R19 | Investigate production DB version < 2 | — | Further investigation |
| 11 | R18 | Investigate `users` table drop | — | Further investigation |
| 12 | R20 | Confirm Laravel attendance statuses | — | Further investigation |
| 13 | R21 | Confirm `institutions`/`lecturers` scope | — | Further investigation |
| 14 | R9 | Add sync/change-tracking schema | Critical | Later — schema/sync stage |
| 15 | R12 | Add `created_at`/`updated_at` to `attendance_records` | Medium | Later — database schema |
| 16 | R13 | UTC timestamp normalization | Medium | Later — sync stage |
| 17 | R14 | Extend `AttendanceRecordStatus` | Medium | Later — domain/model (after R20) |
| 18 | R11 | Laravel API client / Sanctum | High | Later — API integration |
| 19 | R16 | Add `test/` directory & coverage | Medium | Later — testing |
| 20 | R17 | Split large service files | Low | Later — refactoring |

### 5. Safety & approval notes (updated)

- No application source files were modified in producing this plan.
- No database schemas or migrations were modified.
- No dependencies added, removed, or upgraded.
- No Git branches or commits changed.
- `FLUTTER_AUDIT_REPORT.md` preserved (with errata appended).
- Item R10 (migration data loss) is **retracted** — no migration repair is required for data preservation.
- Items R9, R11, R12, R13, R14 intentionally deferred: they introduce new tables/API/behavior and must wait for the Laravel contract and an approved roadmap stage.

All other valid findings in this plan remain unchanged.