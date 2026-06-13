# Data Model: To-Do List Application

**Input**: Derived from [spec.md](./spec.md) Key Entities and `TodoApp.sql`

## Entity: Task

Represents a single to-do item, stored in the `Tasks` table of the `TodoApp`
database.

| Field        | Type            | Constraints                                  | Notes |
|--------------|-----------------|-----------------------------------------------|-------|
| `TaskID`     | `INT`           | `IDENTITY(1,1)`, `PRIMARY KEY`                | Surrogate key; used as the row-to-checklist-item mapping (`FTaskIDs` in `MainForm.pas`). |
| `Title`      | `NVARCHAR(255)` | `NOT NULL`                                     | Trimmed of leading/trailing whitespace before insert (FR-009); must be non-empty after trim (FR-008). |
| `IsComplete` | `BIT`           | `NOT NULL DEFAULT 0`                          | `0` = pending, `1` = complete. Drives checklist checkbox state (FR-002) and the status bar count (FR-005). |
| `CreatedAt`  | `DATETIME2`     | `NOT NULL DEFAULT SYSDATETIME()`              | Set automatically by SQL Server on insert; used as the secondary sort key (FR-001). |

### Validation Rules

- `Title` must be non-empty after `Trim` — enforced in `TdmTodo.AddTask`
  before any database call is made (FR-008).
- `IsComplete` is only ever set to `0` (on insert) or toggled between `0`/`1`
  via `TdmTodo.SetTaskComplete` (FR-004).

### State Transitions

```text
[new task] --AddTask--> IsComplete = 0
IsComplete = 0 --user checks box / SetTaskComplete(True)--> IsComplete = 1
IsComplete = 1 --user unchecks box / SetTaskComplete(False)--> IsComplete = 0
```

### Ordering

`LoadTasks` (and the initial `fdqTasks.SQL`) select rows with:

```sql
SELECT TaskID, Title, IsComplete
FROM Tasks
ORDER BY IsComplete ASC, CreatedAt ASC
```

This places all incomplete tasks before completed tasks, and within each
group orders by creation time (oldest first) — satisfying FR-001.

### Relationships

None — `Tasks` is the only table in the data model. No foreign keys or
related entities exist for this feature.
