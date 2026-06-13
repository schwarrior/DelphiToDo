# Implementation Plan: To-Do List Application

**Branch**: `001-todo-list-app` | **Date**: 2026-06-13 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `/specs/001-todo-list-app/spec.md`

## Summary

A single-form Windows VCL desktop application (`TfrmMain`) backed by a data
module (`TdmTodo`) that connects to SQL Server via FireDAC. On startup the
app loads all rows from the `Tasks` table into a `TCheckListBox`, keeping a
parallel array of `TaskID`s so checkbox toggles and new rows can be mapped
back to database records. Toggling a checkbox issues a parameterized
`UPDATE`; adding a task issues a parameterized `INSERT` and reads back the
new identity via `SCOPE_IDENTITY()`. A status bar shows a live
"X of Y tasks complete" count.

## Technical Context

**Language/Version**: Object Pascal, Embarcadero Delphi 13 Athens (compiler 29.0)

**Primary Dependencies**: VCL (`Vcl.Forms`, `Vcl.CheckLst`, `Vcl.ComCtrls`, `Vcl.StdCtrls`), FireDAC (`FireDAC.Phys.MSSQL`, `FireDAC.Comp.Client`)

**Storage**: Microsoft SQL Server 2019+, database `TodoApp`, table `Tasks` (see [data-model.md](./data-model.md))

**Testing**: Manual verification per spec acceptance scenarios (README "Running and Testing the Application"); no automated test project is configured

**Target Platform**: Windows desktop (Win64 VCL Forms Application)

**Project Type**: desktop-app (single project)

**Performance Goals**: Task list loads and renders in under 2 seconds against a local SQL Server instance (SC-001); checkbox toggle and add-task round trips feel instantaneous (<1s) on a local connection

**Constraints**: Single shared `TFDConnection` (`fdConnection`) using Windows Authentication; one-off writes use short-lived `TFDQuery` instances per [[constitution]] Principle III; no offline mode — the app requires a live SQL Server connection

**Scale/Scope**: Single user, single workstation, task lists in the tens-to-low-hundreds of rows

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Status | Notes |
|-----------|--------|-------|
| I. Thin Forms, Fat Data Modules | PASS | `TfrmMain` only manipulates `clbTasks`/`sbStatus`/`edtNewTask`; all SQL lives in `TdmTodo` (`DataModule.pas`). |
| II. Parameterized Queries Only | PASS | `AddTask` and `SetTaskComplete` use `:Title`, `:IsComplete`, `:TaskID` parameters; `LoadTasks` has no user input. |
| III. FireDAC + SQL Server | PASS | `fdConnection` uses `FireDAC.Phys.MSSQL` with `OSAuthent=Yes` against `TodoApp`. |
| IV. Defensive UI State | PASS | `clbTasksClickCheck` reverts the checkbox and shows `ShowMessage` on failure; `btnAddTaskClick` shows `ShowMessage` and skips the list update on failure. |
| V. Simplicity / YAGNI | PASS | Single project, single form, single data module — no repository layer, config file, or extra projects introduced. |

No violations — Complexity Tracking section is not needed.

## Project Structure

### Documentation (this feature)

```text
specs/001-todo-list-app/
├── plan.md              # This file
├── spec.md              # Feature specification
├── data-model.md         # Tasks entity definition
└── tasks.md              # Task breakdown (implementation status)
```

### Source Code (repository root)

```text
TodoApp.dpr          # Program entry point; creates dmTodo then frmMain
TodoApp.dproj        # Delphi project file (Win64 VCL Forms Application)
TodoApp.sql          # Database/table creation + seed data script

MainForm.pas         # TfrmMain: UI logic (checklist, add-task panel, status bar)
MainForm.dfm         # TfrmMain layout

DataModule.pas       # TdmTodo: fdConnection, fdqTasks, dsTasks + LoadTasks/AddTask/SetTaskComplete
DataModule.dfm       # TdmTodo component layout (FireDAC connection settings)
```

**Structure Decision**: Single-project desktop app. There is no `src/` or
`tests/` split — Delphi VCL projects conventionally keep form/data-module
units at the project root, and the data module (`DataModule.pas`) serves the
role that `src/services/` and `src/models/` would play in a typical
multi-layer layout, per [[constitution]] Principle V (Simplicity / YAGNI).

## Complexity Tracking

*No entries — Constitution Check has no violations.*
