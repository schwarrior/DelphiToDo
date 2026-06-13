# Feature Specification: To-Do List Application

**Feature Branch**: `001-todo-list-app`

**Created**: 2026-06-13

**Status**: Implemented

**Input**: User description: "A desktop To-Do application that lets a user view their tasks, mark tasks as complete, and add new tasks, with all data persisted to a SQL Server database."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - View Task List (Priority: P1)

A user opens the application and sees their full list of tasks, with
previously completed tasks already shown as checked, and a summary of how
many tasks are complete out of the total.

**Why this priority**: Without a visible, persisted list of tasks, the
application has no value — this is the minimum viable product.

**Independent Test**: Seed the `Tasks` table with a mix of complete and
incomplete tasks, launch the application, and confirm every row appears in
the checklist with the correct checkbox state and the status bar shows the
correct "X of Y tasks complete" count.

**Acceptance Scenarios**:

1. **Given** the `Tasks` table contains rows with `IsComplete = 0` and
   `IsComplete = 1`, **When** the application starts, **Then** every task
   title appears in the checklist, ordered with incomplete tasks first (then
   by creation date), and each checkbox matches its `IsComplete` value.
2. **Given** the application has loaded N tasks of which M are complete,
   **When** the form finishes loading, **Then** the status bar displays
   "M of N tasks complete".
3. **Given** the `Tasks` table is empty, **When** the application starts,
   **Then** the checklist is empty and the status bar displays
   "0 of 0 tasks complete".

---

### User Story 2 - Mark a Task Complete or Incomplete (Priority: P2)

A user clicks the checkbox next to a task to mark it complete (or clicks it
again to mark it incomplete again), and that change is saved immediately so
it is still reflected the next time the application is opened.

**Why this priority**: Tracking completion is the core interaction of a
to-do list; without it the list is read-only and provides little ongoing
value.

**Independent Test**: With the application running, click a task's checkbox
and confirm the status bar count updates immediately; close and reopen the
application and confirm the checkbox state was persisted.

**Acceptance Scenarios**:

1. **Given** an incomplete task is displayed unchecked, **When** the user
   clicks its checkbox, **Then** the task's `IsComplete` value in the
   database becomes `1` and the status bar count of completed tasks
   increases by one.
2. **Given** a completed task is displayed checked, **When** the user clicks
   its checkbox to uncheck it, **Then** the task's `IsComplete` value in the
   database becomes `0` and the status bar count of completed tasks
   decreases by one.
3. **Given** the database update for a checkbox toggle fails (e.g.,
   connection lost), **When** the user clicks the checkbox, **Then** the
   checkbox visually reverts to its previous state and an error message is
   shown describing the failure.
4. **Given** the user closes and reopens the application after toggling a
   task, **When** the application reloads the task list, **Then** the
   checkbox reflects the persisted state from the last session.

---

### User Story 3 - Add a New Task (Priority: P3)

A user types a description for a new task into the input field at the bottom
of the window and adds it to the list (via a button or the Enter key), where
it appears unchecked and is saved for future sessions.

**Why this priority**: Viewing and completing tasks (US1/US2) deliver value
for a pre-populated list, but a usable to-do app must let users grow their
own list — this rounds out the MVP.

**Independent Test**: With the application running, type a new task title,
add it, and confirm it appears at the end of the checklist unchecked; close
and reopen the application and confirm the new task is still present.

**Acceptance Scenarios**:

1. **Given** the input field contains a non-empty title, **When** the user
   clicks "Add Task" (or presses Enter in the field), **Then** a new row is
   inserted into the `Tasks` table with that title, `IsComplete = 0`, and a
   `CreatedAt` timestamp, the title appears as a new unchecked item at the
   end of the checklist, and the input field is cleared and refocused.
2. **Given** the input field is empty or contains only whitespace, **When**
   the user clicks "Add Task" (or presses Enter), **Then** no row is inserted,
   a message is shown asking the user to enter a task title, and focus
   returns to the input field.
3. **Given** the database insert for a new task fails, **When** the user
   submits the new task, **Then** no item is added to the checklist and an
   error message describing the failure is shown.
4. **Given** the user adds a new task and reopens the application, **When**
   the task list reloads, **Then** the new task is present (sorted among
   incomplete tasks by creation order).

---

### Edge Cases

- What happens when the `Tasks` table is empty on first launch? The checklist
  is empty and the status bar reads "0 of 0 tasks complete" (covered by US1
  Scenario 3).
- How does the system handle a task title that is only whitespace? It is
  trimmed and treated as empty, triggering the same validation message as an
  empty title (US3 Scenario 2).
- How does the system handle a database connection failure at startup? The
  application currently relies on FireDAC raising a connection error; no
  custom startup error handling is implemented beyond opening the connection.
- How does the system handle a checkbox toggle while the underlying task no
  longer exists in the database (e.g., deleted by another process)? The
  `UPDATE` affects zero rows but does not raise an error, so the UI shows the
  toggle as successful even though no database row changed.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST, on startup, load all rows from the `Tasks` table
  ordered by `IsComplete ASC, CreatedAt ASC`.
- **FR-002**: System MUST display each task's `Title` as an item in a
  checklist, with the checkbox state reflecting that task's `IsComplete`
  value.
- **FR-003**: System MUST maintain a mapping from each checklist row to its
  underlying `TaskID` so that actions on a row can be applied to the correct
  database record.
- **FR-004**: Users MUST be able to toggle a task's checkbox, and the system
  MUST persist the new `IsComplete` value to the database immediately via a
  parameterized `UPDATE` statement.
- **FR-005**: System MUST display, at all times, a count of completed tasks
  versus total tasks in the format "X of Y tasks complete".
- **FR-006**: If persisting a checkbox toggle fails, the system MUST revert
  the checkbox to its prior visual state and show the user an error message
  containing the underlying exception's message.
- **FR-007**: Users MUST be able to enter a new task title in a text field and
  submit it either by clicking an "Add Task" button or by pressing Enter
  while the field is focused.
- **FR-008**: System MUST reject submission of a new task whose title is
  empty after trimming whitespace, showing a message prompting the user to
  enter a title, and MUST NOT write anything to the database in that case.
- **FR-009**: On successful submission of a new task, the system MUST insert
  a row into `Tasks` with the trimmed title, `IsComplete = 0`, and a
  server-generated `CreatedAt` timestamp, using a parameterized `INSERT`
  statement, and retrieve the generated `TaskID` via `SCOPE_IDENTITY()`.
- **FR-010**: On successful submission of a new task, the system MUST append
  the new title as an unchecked item at the end of the checklist, record its
  `TaskID` in the row-to-task mapping, clear the input field, and return
  keyboard focus to it.
- **FR-011**: If the database insert for a new task fails, the system MUST
  show an error message containing the underlying exception's message and
  MUST NOT add an item to the checklist.
- **FR-012**: All database connections MUST use the FireDAC `MSSQL` driver
  against the `TodoApp` database with Windows Authentication
  (`OSAuthent = Yes`) by default.

### Key Entities

- **Task**: Represents a single to-do item.
  - `TaskID` — integer identity, primary key, uniquely identifies the task.
  - `Title` — text (up to 255 characters), the user-visible description.
  - `IsComplete` — boolean flag indicating whether the task is done.
  - `CreatedAt` — timestamp of when the task was created, set automatically
    by the database and used as the secondary sort key.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: On a local SQL Server instance, the application displays the
  full, correctly-ordered, correctly-checked task list within 2 seconds of
  launch.
- **SC-002**: 100% of checkbox toggles either persist successfully (and update
  the status bar count) or revert visually with an error message — the UI
  never shows a checkbox state that disagrees with the database after the
  action completes.
- **SC-003**: 100% of "Add Task" submissions with a non-empty (after trim)
  title result in the task appearing in the checklist and surviving an
  application restart.
- **SC-004**: 100% of "Add Task" submissions with an empty or whitespace-only
  title are rejected with a visible message and produce no database write.

## Assumptions

- Single user, single workstation — there is no handling for concurrent
  edits from multiple application instances or other clients of the `Tasks`
  table.
- The SQL Server instance hosting the `TodoApp` database is reachable using
  Windows Authentication with the default connection settings described in
  `TodoApp.sql` and the data module configuration.
- The application does not implement its own user accounts, authentication,
  or authorization — access control is whatever the underlying SQL Server
  login provides.
- Deleting tasks, editing existing task titles, due dates, filtering, and
  custom drawing of completed items are out of scope for this spec; they are
  documented as candidate future enhancements in `README.md` and would be
  captured in their own feature spec(s) if pursued.
