# Tasks: To-Do List Application

**Input**: Design documents from `/specs/001-todo-list-app/`

**Prerequisites**: [plan.md](./plan.md), [spec.md](./spec.md), [data-model.md](./data-model.md)

**Status**: All tasks below are already implemented in the current codebase.
This file documents the implementation retroactively, organized per the Spec
Kit task format, so future changes can be diffed against a known baseline.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Could have run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (US1/US2/US3, see [spec.md](./spec.md))

---

## Phase 1: Setup (Shared Infrastructure)

- [X] T001 Create SQL Server database `TodoApp` and `Tasks` table with seed
  data in `TodoApp.sql`
- [X] T002 Create the Delphi VCL project (`TodoApp.dpr`, `TodoApp.dproj`)
  registering `TdmTodo` (data module) and `TfrmMain` (main form) as
  auto-created forms

---

## Phase 2: Foundational (Blocking Prerequisites)

- [X] T003 [P] Configure `fdConnection: TFDConnection` in `DataModule.dfm`
  using the FireDAC `MSSQL` driver against database `TodoApp` with
  `OSAuthent = Yes`
- [X] T004 [P] Add `fdqTasks: TFDQuery` and `dsTasks: TDataSource` to
  `DataModule.pas`/`.dfm`
- [X] T005 Implement `TdmTodo.LoadTasks` in `DataModule.pas` — closes
  `fdqTasks` if open, sets its SQL to
  `SELECT TaskID, Title, IsComplete FROM Tasks ORDER BY IsComplete ASC, CreatedAt ASC`,
  and opens it

**Checkpoint**: Foundation ready — user story implementation can build on
`dmTodo`.

---

## Phase 3: User Story 1 - View Task List (Priority: P1) 🎯 MVP

**Goal**: Show the persisted task list with correct checkbox state and a
completion summary on startup.

**Independent Test**: Seed `Tasks` with mixed `IsComplete` values, launch the
app, and verify the checklist contents/order and the status bar text.

### Implementation for User Story 1

- [X] T006 [P] [US1] Lay out `MainForm.dfm`: `lblTitle` (alTop),
  `clbTasks: TCheckListBox` (alClient), `pnlBottom` with `edtNewTask` +
  `btnAddTask`, and `sbStatus: TStatusBar`
- [X] T007 [US1] Declare `FTaskIDs: TArray<Integer>` in `TfrmMain` (private
  section of `MainForm.pas`) as the parallel checklist-row → `TaskID` map
- [X] T008 [US1] Implement `TfrmMain.LoadTasksIntoChecklist` in
  `MainForm.pas` — calls `dmTodo.LoadTasks`, iterates `fdqTasks` rows,
  populates `clbTasks.Items`/`Checked`, and rebuilds `FTaskIDs`
- [X] T009 [US1] Implement `TfrmMain.UpdateStatusBar` in `MainForm.pas` —
  counts checked items and sets `sbStatus.SimpleText` to
  "M of N tasks complete"
- [X] T010 [US1] Implement `TfrmMain.FormCreate` — re-parents
  `pnlBottom`/`sbStatus` into a wrapper panel, ensures `dmTodo` exists and
  `fdConnection.Connected = True`, then calls `LoadTasksIntoChecklist`

**Checkpoint**: User Story 1 is fully functional — launching the app shows
the persisted, correctly-ordered, correctly-checked task list with an
accurate status bar count.

---

## Phase 4: User Story 2 - Mark a Task Complete or Incomplete (Priority: P2)

**Goal**: Persist checkbox toggles immediately, with rollback on failure.

**Independent Test**: Toggle a checkbox, confirm the status bar updates and
the change survives an app restart; simulate a failure and confirm the
checkbox reverts with an error message.

### Implementation for User Story 2

- [X] T011 [US2] Implement `TdmTodo.SetTaskComplete(ATaskID, AComplete)` in
  `DataModule.pas` — short-lived `TFDQuery` running
  `UPDATE Tasks SET IsComplete = :IsComplete WHERE TaskID = :TaskID`
- [X] T012 [US2] Implement `TfrmMain.clbTasksClickCheck` in `MainForm.pas` —
  reads `ItemIndex`/`FTaskIDs`/`Checked`, calls `dmTodo.SetTaskComplete`,
  calls `UpdateStatusBar` on success, and on exception reverts
  `clbTasks.Checked[ItemIndex]` and shows `ShowMessage` with the error
- [X] T013 [US2] Wire `clbTasks.OnClickCheck` to `clbTasksClickCheck` (set in
  `MainForm.dfm`)

**Checkpoint**: User Stories 1 and 2 both work — toggling persists and
recovers from failure without desyncing the UI.

---

## Phase 5: User Story 3 - Add a New Task (Priority: P3)

**Goal**: Let the user add new tasks that persist and appear in the list.

**Independent Test**: Add a task via the button and via Enter; confirm it
appears unchecked at the end of the list and survives an app restart; confirm
an empty title is rejected without a database write.

### Implementation for User Story 3

- [X] T014 [US3] Implement `TdmTodo.AddTask(ATitle)` in `DataModule.pas` —
  raises an exception if `ATitle.Trim` is empty, otherwise runs
  `INSERT INTO Tasks (Title, IsComplete) VALUES (:Title, 0); SELECT SCOPE_IDENTITY() AS NewID;`
  via a short-lived `TFDQuery` and returns the new `TaskID`
- [X] T015 [US3] Implement `TfrmMain.btnAddTaskClick` in `MainForm.pas` —
  trims `edtNewTask.Text`, shows a message and refocuses the field if empty,
  otherwise calls `dmTodo.AddTask`, appends to `clbTasks`/`FTaskIDs`, clears
  and refocuses `edtNewTask`, and calls `UpdateStatusBar`; wraps the whole
  flow in a try/except that shows `ShowMessage` on failure
- [X] T016 [US3] Implement `TfrmMain.edtNewTaskKeyPress` in `MainForm.pas` —
  intercepts Enter (`#13`), suppresses the beep, and invokes
  `btnAddTaskClick`
- [X] T017 [US3] Wire `btnAddTask.OnClick` to `btnAddTaskClick` and
  `edtNewTask.OnKeyPress` to `edtNewTaskKeyPress` (set in `MainForm.dfm`)

**Checkpoint**: All three user stories work independently — US1, US2, and US3
acceptance scenarios from [spec.md](./spec.md) all pass.

---

## Phase 6: Polish & Cross-Cutting Concerns

- [X] T018 [P] Document setup, build, and manual test steps in `README.md`
  ("Running and Testing the Application")
- [ ] T019 Add an automated test project (no test framework is currently
  configured for this Delphi project)

---

## Backlog (Not Yet Specced)

The following ideas from `README.md` "Next Steps and Enhancements" are
candidate future features. None are started; each would need its own
`specs/00X-*/spec.md` before implementation, per [[constitution]]:

- Delete a task (`TdmTodo.DeleteTask`, "Delete Selected" button)
- Edit an existing task's title (double-click → `InputBox`)
- Due dates (new `DueDate` column + `TDateTimePicker`)
- Filtering (All / Pending / Complete combo box)
- Strikethrough rendering for completed items (`OnDrawItem`)
- Repository pattern / `TTaskRepository` extraction
- External connection configuration (INI file)
- Error logging to file

---

## Dependencies & Execution Order

- **Setup (Phase 1)** → **Foundational (Phase 2)**: T003–T005 depend on the
  database existing (T001) and the project skeleton existing (T002).
- **Foundational (Phase 2)** blocks all user stories: US1 (T006–T010), US2
  (T011–T013), and US3 (T014–T017) all call `dmTodo` methods/state set up in
  Phase 2.
- **US2** (checkbox persistence) and **US3** (add task) both extend
  `FTaskIDs` and `clbTasks`, which **US1** establishes in T007/T008 — so US1
  must land before US2/US3, but US2 and US3 do not depend on each other.
- **Polish (Phase 6)** depends on all three user stories being complete.
