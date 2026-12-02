# SQLITE MIGRATION REPAIR PROPOSAL — v1 → v2 DATA LOSS

**Project:** attendance_management_system (Flutter)
**File under investigation:** `lib/data/database/database_service.dart`
**Status:** Investigation only — no migration or schema modified
**Date:** 2026-12-02

---

## 1. Exact migration code

Location: `lib/data/database/database_service.dart`, method `_onUpgrade` (lines 77–138).

Database is opened at `version: 3` (line 56). The upgrade handler contains two version blocks:

```dart
if (oldVersion < 3) {
  await db.execute('DROP TABLE IF EXISTS users');
}

if (oldVersion < 2) {
  // ... v1 → v2 migration (see below)
}
```

The v1 → v2 block (lines 82–137):

```dart
await db.execute('''
  CREATE TEMP TABLE _students_before_activity_removal AS
  SELECT id, admission_number, full_name, created_at, updated_at
  FROM students
''');

await db.execute('''
  CREATE TEMP TABLE _course_students_before_activity_removal AS
  SELECT * FROM course_students
''');

await db.execute('''
  CREATE TEMP TABLE _attendance_records_before_activity_removal AS
  SELECT * FROM attendance_records
''');

await db.execute(AttendanceRecordTable.dropTable);
await db.execute('DROP TABLE course_students');
await db.execute(StudentTable.dropTable);
await db.execute(StudentTable.createTable);

// Re-insert ONLY students:
await db.execute('''
  INSERT INTO students (id, admission_number, full_name, created_at, updated_at)
  SELECT id, admission_number, full_name, created_at, updated_at
  FROM _students_before_activity_removal
''');

await db.execute(CourseStudentTable.createTable);
await db.execute(AttendanceRecordTable.createTable);

// Temp tables dropped WITHOUT restoring course_students / attendance_records rows:
await db.execute('DROP TABLE _attendance_records_before_activity_removal');
await db.execute('DROP TABLE _course_students_before_activity_removal');
await db.execute('DROP TABLE _students_before_activity_removal');
```

---

## 2. Which records and tables are lost

For an installation upgrading from SQLite database **version 1 → 2+**:

| Table | Fate | Rows preserved? |
|-------|------|-----------------|
| `students` | Dropped and recreated | **YES** — re-inserted from `_students_before_activity_removal` |
| `course_students` | Dropped and recreated | **NO** — temp table `_course_students_before_activity_removal` created but rows never copied back |
| `attendance_records` | Dropped and recreated | **NO** — temp table `_attendance_records_before_activity_removal` created but rows never copied back |
| `levels`, `academic_sessions`, `courses`, `lecture_sessions` | Untouched | N/A |

**Lost data:**
- All `course_students` enrolment links (`course_id` ↔ `student_id`).
- All `attendance_records` (scanned attendance).
- `students` rows are preserved.

This is a **data-losing migration** for any installation on version 1 that upgrades to version 2 or higher.

---

## 3. Which existing installations could be affected

**Condition for impact:** An installed copy of the app whose local SQLite database is at **version 1** (or lower) when it is upgraded to **version 2 or higher**.

- Fresh installs (database created at version 3 via `onCreate`) are **not affected** — `onUpgrade` only runs on existing databases with `oldVersion < newVersion`.
- Installations already at version 2 or 3 are **not affected** by this block (`oldVersion < 2` is false).
- **Cannot determine from source alone** whether any production/dev installation is currently on version 1. This requires checking deployed databases (file `attendance_management.db` and its `PRAGMA user_version`).

**Investigation needed (R19):** Query `PRAGMA user_version` on any existing `attendance_management.db` files to confirm whether any installation sits at version 1. If none exist, the defect is latent but still present in the code and must be fixed before any future upgrade path is used.

---

## 4. Data-preserving migration strategy (repair proposal)

**Do not implement yet — awaiting approval.** The proposed repair:

### Step A — Reorder and complete the v1 → v2 block

After recreating each table, re-insert its rows from the corresponding temp table **before** dropping the temp tables:

1. Create `_students_before_activity_removal` from `students`.
2. Create `_course_students_before_activity_removal` from `course_students`.
3. Create `_attendance_records_before_activity_removal` from `attendance_records`.
4. Drop `attendance_records`, `course_students`, `students`.
5. Recreate `students` → re-insert students from temp table (already done).
6. Recreate `course_students` → **INSERT ... SELECT from `_course_students_before_activity_removal`**.
7. Recreate `attendance_records` → **INSERT ... SELECT from `_attendance_records_before_activity_removal`**.
8. Drop all three temp tables.

### Step B — Guard against repeated execution

The block `if (oldVersion < 2)` already guards execution to once per installation (SQLite runs `onUpgrade` with monotonically increasing versions). No additional guard needed, but the repair must ensure the re-insert happens exactly as part of this single upgrade pass.

### Step C — Add a test

Add a database migration test (when the `test/` stage is reached) that:
1. Creates a version-1 database with sample rows in `students`, `course_students`, and `attendance_records`.
2. Upgrades to version 3.
3. Asserts row counts for `course_students` and `attendance_records` are preserved (not zero).

---

## 5. Scope per current approval

- **Not approved for implementation** in this code-cleanup task (per user restriction: "Do not modify database migrations or schemas yet").
- **Approved for investigation only** — this proposal documents the defect and the repair strategy.
- **Wait for further approval** before changing `database_service.dart` or bumping the database version.

---

## 6. Related findings deferred to later stages

- Missing `server_id`/`sync_status`/`deleted_at` columns (offline-first sync schema) — later schema/sync stage.
- `users` table `DROP TABLE IF EXISTS` with no corresponding `CREATE TABLE` — legacy artifact needing coordination with Laravel auth model (further investigation R18).
- No `institutions`/`lecturers`/`memberships` tables — later schema stage, pending scope confirmation (R21).