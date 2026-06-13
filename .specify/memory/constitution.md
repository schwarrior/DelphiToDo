# DelphiToDo Constitution

## Core Principles

### I. Thin Forms, Fat Data Modules
All database access lives in data modules (e.g., `TdmTodo`), never directly in
form units. Forms are responsible only for presentation and input handling;
they call data module methods and react to their results. This keeps UI code
minimal, makes data access reusable, and isolates FireDAC/SQL Server details
from the VCL layer.

### II. Parameterized Queries Only (NON-NEGOTIABLE)
Every SQL statement that includes user-supplied or variable data MUST use
FireDAC parameters (`:ParamName`), never string concatenation or formatting
of values into SQL text. This applies to inserts, updates, deletes, and any
ad-hoc queries added in the future. No exceptions, even for "trusted" internal
values.

### III. FireDAC + SQL Server as the Data Layer
The application targets SQL Server (2019+) via FireDAC's `MSSQL` driver.
Connections default to Windows Authentication (`OSAuthent=Yes`). One shared
`TFDConnection` is owned by the data module; one-off operations (inserts,
updates) use short-lived `TFDQuery` instances created, used, and freed within
a single method rather than sharing the primary query component.

### IV. Defensive UI State
Any UI action that persists a change to the database (e.g., toggling a
checkbox) must handle failure by reverting the visual state to its prior value
and showing the user a clear error message via `ShowMessage`. The UI must
never silently diverge from the database, and must never crash on a failed
database call.

### V. Simplicity / YAGNI
Prefer the simplest structure that works: a single VCL forms application with
one data module. Do not introduce repository layers, configuration files,
ORMs, or additional projects until a specific feature requires them. Ideas
listed under "Next Steps" in the README are backlog candidates, not
requirements, until they are captured in their own feature spec.

## Technology Stack Constraints

- **Platform**: Windows desktop, VCL Forms Application (Win64).
- **Language/Toolchain**: Embarcadero Delphi 13 Athens (compiler 29.0) or later.
- **Database**: Microsoft SQL Server 2019+, database `TodoApp`.
- **Data access**: FireDAC (`FireDAC.Phys.MSSQL` driver) only — no other data
  access layers (no DBX, no ADO) without a constitution amendment.
- **Schema changes**: Any change to the `Tasks` table or new tables must be
  reflected in `TodoApp.sql` so the database can be recreated from scratch.

## Development Workflow

- New or changed functionality is described as a feature spec under
  `specs/NNN-feature-name/` (spec → plan → tasks), following the Spec Kit
  templates in `.specify/templates/`.
- Each feature spec's user stories are prioritized (P1, P2, P3, ...) and each
  must be independently testable, even though this project currently has no
  automated test suite — "testable" means manually verifiable per the
  spec's acceptance scenarios.
- Database schema changes are written into `TodoApp.sql` as additive scripts
  (new `ALTER TABLE` / `CREATE TABLE` statements) so existing databases can be
  upgraded in place.

## Governance

This constitution governs all feature specs and plans in this repository.
Any plan that violates Principle I, II, III, or IV must document the
violation and justification in that plan's Complexity Tracking section before
implementation proceeds. Amendments to this constitution require updating the
version and date below and noting the change in the amending feature's spec.

**Version**: 1.0.0 | **Ratified**: 2026-06-13 | **Last Amended**: 2026-06-13
