# Building a To-Do Application with Delphi 13 and SQL Server

## A Step-by-Step Tutorial for Windows Development

---

## Table of Contents

1. [Introduction](#introduction)
2. [Prerequisites](#prerequisites)
3. [Setting Up the SQL Server Database](#setting-up-the-sql-server-database)
4. [Creating the Delphi Project](#creating-the-delphi-project)
5. [Designing the User Interface](#designing-the-user-interface)
6. [Configuring the Database Connection](#configuring-the-database-connection)
7. [Implementing the Data Module](#implementing-the-data-module)
8. [Writing the Application Logic](#writing-the-application-logic)
9. [Running and Testing the Application](#running-and-testing-the-application)
10. [Next Steps and Enhancements](#next-steps-and-enhancements)

---

## 1. Introduction

In this tutorial, you will build a fully functional **To-Do application** using **Embarcadero Delphi 13** (also known as Delphi 13 Athens). The application will:

- Connect to a **SQL Server** database to persist tasks
- Display a checklist of tasks loaded from the database
- Allow the user to **mark tasks as complete** using a checkbox list
- Allow the user to **add new tasks** through the UI
- Automatically **save changes** back to the database

By the end of this tutorial, you will understand how to:

- Create a Windows VCL application in Delphi 13
- Use FireDAC components to connect to SQL Server
- Work with `TFDQuery` and `TDataSource` to bind data to controls
- Use `TCheckListBox` for interactive task management
- Write clean Object Pascal code following modern Delphi conventions

---

## 2. Prerequisites

Before you begin, ensure you have the following installed and configured:

### Software Requirements

| Tool | Version | Notes |
|------|---------|-------|
| Embarcadero Delphi | 13 (Athens) | Community or Professional edition |
| SQL Server | 2019 or later | Express edition is free and sufficient |
| SQL Server Management Studio (SSMS) | 19+ | For managing the database |

### Knowledge Requirements

- Basic familiarity with the Delphi IDE
- Understanding of Object Pascal fundamentals (variables, procedures, classes)
- Basic SQL knowledge (SELECT, INSERT, UPDATE)

### Checking Your Delphi Installation

Open Delphi 13 and go to **Help ? About**. You should see version **29.0** (Delphi 13 Athens). Confirm that the **FireDAC** component set is available by checking the Tool Palette for `TFDConnection`.

---

## 3. Setting Up the SQL Server Database

### Step 3.1 � Create the Database

Open **SQL Server Management Studio**, connect to your SQL Server instance, and run the following script to create the database:

```sql
-- Create the TodoApp database
CREATE DATABASE TodoApp;
GO

USE TodoApp;
GO
```

### Step 3.2 � Create the Tasks Table

Run this script to create the `Tasks` table:

```sql
CREATE TABLE Tasks (
    TaskID    INT           IDENTITY(1,1) PRIMARY KEY,
    Title     NVARCHAR(255) NOT NULL,
    IsComplete BIT          NOT NULL DEFAULT 0,
    CreatedAt DATETIME2     NOT NULL DEFAULT SYSDATETIME()
);
GO
```

**Column breakdown:**

- `TaskID` � Auto-incrementing primary key
- `Title` � The text description of the task
- `IsComplete` � Boolean flag (`0` = pending, `1` = complete)
- `CreatedAt` � Timestamp when the task was created (set automatically)

### Step 3.3 � Seed Some Sample Data

Insert a few tasks so the application has data to display on first run:

```sql
INSERT INTO Tasks (Title, IsComplete) VALUES
    ('Buy groceries', 0),
    ('Review project proposal', 0),
    ('Call the dentist', 0),
    ('Read Delphi documentation', 1),
    ('Submit expense report', 0);
GO
```

### Step 3.4 � Verify the Table

Run this query to confirm everything was created correctly:

```sql
SELECT * FROM Tasks ORDER BY CreatedAt;
```

You should see your five sample tasks returned.

### Step 3.5 � Configure SQL Server for TCP/IP Access

Delphi's FireDAC connects to SQL Server over TCP/IP. To enable this:

1. Open **SQL Server Configuration Manager**
2. Expand **SQL Server Network Configuration** ? **Protocols for MSSQLSERVER**
3. Right-click **TCP/IP** and choose **Enable**
4. Restart the **SQL Server (MSSQLSERVER)** service

If you are using a named instance (e.g., `.\SQLEXPRESS`), also ensure the **SQL Server Browser** service is running.

---

## 4. Creating the Delphi Project

### Step 4.1 � Start a New VCL Application

1. Launch **Delphi 13 Athens**
2. Go to **File ? New ? VCL Forms Application - Delphi**
3. Delphi creates a new project with a blank main form (`Form1`)

### Step 4.2 � Save the Project

Always save before designing. Go to **File ? Save All** and use the following structure:

```
C:\Projects\TodoApp\
  +-- TodoApp.dproj       (project file)
  +-- MainForm.pas        (main form unit - rename from Unit1)
  +-- MainForm.dfm        (main form layout)
  +-- DataModule.pas      (we'll add this later)
```

When prompted to save the unit, name it `MainForm`. When prompted to save the project, name it `TodoApp`.

### Step 4.3 � Set the Application Title

1. Go to **Project ? Options ? Application**
2. Set **Title** to `To-Do List`
3. Optionally set an application icon

---

## 5. Designing the User Interface

The UI will be simple and functional: a title label at the top, a checklist in the middle showing tasks, and an area at the bottom to add new tasks.

### Step 5.1 � Set the Main Form Properties

Click on the form (`Form1`) and set these properties in the **Object Inspector**:

| Property | Value |
|----------|-------|
| `Name` | `frmMain` |
| `Caption` | `To-Do List` |
| `Width` | `480` |
| `Height` | `560` |
| `Position` | `poScreenCenter` |

### Step 5.2 � Add a Title Label

Drop a `TLabel` onto the form from the **Standard** tab in the Tool Palette:

| Property | Value |
|----------|-------|
| `Name` | `lblTitle` |
| `Caption` | `My To-Do List` |
| `Align` | `alTop` |
| `Alignment` | `taCenter` |
| `Font.Size` | `16` |
| `Font.Style` | `[fsBold]` |
| `Height` | `48` |

### Step 5.3 � Add a Panel for the Bottom Controls

Drop a `TPanel` onto the form (from the **Standard** tab):

| Property | Value |
|----------|-------|
| `Name` | `pnlBottom` |
| `Align` | `alBottom` |
| `Height` | `60` |
| `Caption` | *(clear this � leave blank)* |
| `BevelOuter` | `bvNone` |

### Step 5.4 � Add the New Task Input Field

Inside `pnlBottom`, drop a `TEdit`:

| Property | Value |
|----------|-------|
| `Name` | `edtNewTask` |
| `Align` | `alClient` |
| `TextHint` | `Enter a new task...` |

### Step 5.5 � Add the "Add Task" Button

Inside `pnlBottom`, drop a `TButton` to the right of the edit box:

| Property | Value |
|----------|-------|
| `Name` | `btnAddTask` |
| `Caption` | `Add Task` |
| `Align` | `alRight` |
| `Width` | `90` |

> **Tip:** Set `btnAddTask`'s `Align` to `alRight` first, then set `edtNewTask`'s `Align` to `alClient` so the edit field fills the remaining space.

### Step 5.6 � Add the Checklist

Drop a `TCheckListBox` onto the main form (from the **Standard** tab):

| Property | Value |
|----------|-------|
| `Name` | `clbTasks` |
| `Align` | `alClient` |
| `ItemHeight` | `26` |
| `Font.Size` | `10` |

### Step 5.7 � Add a Status Bar

Drop a `TStatusBar` onto the form (from the **Win32** tab):

| Property | Value |
|----------|-------|
| `Name` | `sbStatus` |
| `SimplePanel` | `True` |
| `SimpleText` | `Ready` |

### Final Layout Preview

```
+--------------------------------------+
�           My To-Do List              �  ? TLabel (alTop)
+--------------------------------------�
�  [ ] Buy groceries                   �
�  [ ] Review project proposal         �  ? TCheckListBox (alClient)
�  [x] Read Delphi documentation       �
�  [ ] Submit expense report           �
�  ...                                 �
+--------------------------------------�
�  [Enter a new task...    ] [Add Task] �  ? TPanel (alBottom)
+--------------------------------------�
� Ready                                �  ? TStatusBar
+--------------------------------------+
```

---

## 6. Configuring the Database Connection

We will use a **Data Module** to cleanly separate database logic from the UI. Data modules are a best practice in Delphi � they keep your database components organized and reusable.

### Step 6.1 � Add a Data Module

1. Go to **File ? New ? Other ? Delphi Files ? Data Module**
2. In the **Object Inspector**, set `Name` to `dmTodo`
3. Save the unit as `DataModule.pas`

### Step 6.2 � Add FireDAC Connection Components

In the Data Module designer, add these components from the **FireDAC** section of the Tool Palette:

**TFDConnection** � the main database connection:

| Property | Value |
|----------|-------|
| `Name` | `fdConnection` |
| `LoginPrompt` | `False` |

Double-click `fdConnection` to open the **FireDAC Connection Editor**. Configure it as follows:

| Setting | Value |
|---------|-------|
| **Driver ID** | `MSSQL` |
| **Server** | `localhost` (or your server name, e.g. `.\SQLEXPRESS`) |
| **Database** | `TodoApp` |
| **OSAuthent** | `Yes` (uses Windows Authentication) |
| **Application** | `TodoApp` |

> **Note:** If you prefer SQL Server Authentication, set `OSAuthent` to `No` and fill in the `User_Name` and `Password` fields.

Click **Test** to verify the connection, then click **OK**.

**TFDQuery** � used to read and write tasks:

| Property | Value |
|----------|-------|
| `Name` | `fdqTasks` |
| `Connection` | `fdConnection` |

**TDataSource** � bridges the query to UI controls:

| Property | Value |
|----------|-------|
| `Name` | `dsTaskss` |
| `DataSet` | `fdqTasks` |

### Step 6.3 � Configure the Query SQL

Click on `fdqTasks`, then find the `SQL` property in the Object Inspector and click the `...` button. Enter this SQL:

```sql
SELECT TaskID, Title, IsComplete
FROM Tasks
ORDER BY IsComplete ASC, CreatedAt ASC
```

This query returns tasks sorted so that incomplete tasks appear first, and among equal completion status, older tasks appear before newer ones.

---

## 7. Implementing the Data Module

Now let's write the Pascal code for the data module. Open `DataModule.pas` in the code editor.

### Step 7.1 � Reference the Data Module from the Main Form

Open `MainForm.pas`. In the `uses` clause of the **implementation** section, add the data module unit:

```pascal
implementation

uses
  DataModule;

{$R *.dfm}
```

Also, ensure the data module is auto-created. Go to **Project ? Options ? Forms** and confirm `dmTodo` appears in the **Auto-create forms** list (it should be there by default).

### Step 7.2 � Write the Data Module Code

Open `DataModule.pas` and replace the generated code with the following complete implementation:

```pascal
unit DataModule;

interface

uses
  System.SysUtils, System.Classes,
  FireDAC.Stan.Intf, FireDAC.Stan.Option, FireDAC.Stan.Error,
  FireDAC.UI.Intf, FireDAC.Phys.Intf, FireDAC.Stan.Def,
  FireDAC.Stan.Pool, FireDAC.Stan.Async, FireDAC.Phys,
  FireDAC.Phys.MSSQL, FireDAC.Phys.MSSQLDef,
  FireDAC.VCLUI.Wait, FireDAC.Stan.Param, FireDAC.DatS,
  FireDAC.DApt.Intf, FireDAC.DApt, Data.DB,
  FireDAC.Comp.DataSet, FireDAC.Comp.Client;

type
  TdmTodo = class(TDataModule)
    fdConnection: TFDConnection;
    fdqTasks: TFDQuery;
    dsTasks: TDataSource;
  private
    { Private declarations }
  public
    /// <summary>
    ///   Load all tasks from the database into fdqTasks.
    /// </summary>
    procedure LoadTasks;

    /// <summary>
    ///   Add a new task with the given title. Returns the new TaskID.
    /// </summary>
    function AddTask(const ATitle: string): Integer;

    /// <summary>
    ///   Update the IsComplete flag for a task identified by TaskID.
    /// </summary>
    procedure SetTaskComplete(ATaskID: Integer; AComplete: Boolean);
  end;

var
  dmTodo: TdmTodo;

implementation

{%CLASSGROUP 'Vcl.Controls.TControl'}

{$R *.dfm}

procedure TdmTodo.LoadTasks;
begin
  // Close the query if open, then reopen to refresh data
  if fdqTasks.Active then
    fdqTasks.Close;

  fdqTasks.SQL.Text :=
    'SELECT TaskID, Title, IsComplete ' +
    'FROM Tasks ' +
    'ORDER BY IsComplete ASC, CreatedAt ASC';

  fdqTasks.Open;
end;

function TdmTodo.AddTask(const ATitle: string): Integer;
var
  qInsert: TFDQuery;
begin
  Result := -1;

  if ATitle.Trim.IsEmpty then
    raise Exception.Create('Task title cannot be empty.');

  qInsert := TFDQuery.Create(nil);
  try
    qInsert.Connection := fdConnection;

    // Insert and retrieve the new identity value in one statement
    qInsert.SQL.Text :=
      'INSERT INTO Tasks (Title, IsComplete) ' +
      'VALUES (:Title, 0); ' +
      'SELECT SCOPE_IDENTITY() AS NewID;';

    qInsert.ParamByName('Title').AsString := ATitle.Trim;
    qInsert.Open;

    if not qInsert.IsEmpty then
      Result := qInsert.FieldByName('NewID').AsInteger;
  finally
    qInsert.Free;
  end;
end;

procedure TdmTodo.SetTaskComplete(ATaskID: Integer; AComplete: Boolean);
var
  qUpdate: TFDQuery;
begin
  qUpdate := TFDQuery.Create(nil);
  try
    qUpdate.Connection := fdConnection;
    qUpdate.SQL.Text :=
      'UPDATE Tasks SET IsComplete = :IsComplete WHERE TaskID = :TaskID';

    qUpdate.ParamByName('IsComplete').AsBoolean := AComplete;
    qUpdate.ParamByName('TaskID').AsInteger     := ATaskID;
    qUpdate.ExecSQL;
  finally
    qUpdate.Free;
  end;
end;

end.
```

**Key design decisions explained:**

- `LoadTasks` closes and reopens `fdqTasks` so the UI always reflects the current database state.
- `AddTask` creates a **temporary** `TFDQuery` for the insert. This is a clean pattern � we don't pollute the shared query with one-off operations.
- `SCOPE_IDENTITY()` returns the ID of the row just inserted in the same connection scope, which is safe in multi-user environments (unlike `@@IDENTITY`).
- `SetTaskComplete` uses parameterized queries (`:IsComplete`, `:TaskID`) to prevent SQL injection and handle data type conversion correctly.

---

## 8. Writing the Application Logic

Now let's implement the main form. Open `MainForm.pas`.

### Step 8.1 � Declare Private Fields

In the `private` section of `TfrmMain`, declare a field to store the task IDs corresponding to checklist items:

```pascal
type
  TfrmMain = class(TForm)
    lblTitle: TLabel;
    clbTasks: TCheckListBox;
    pnlBottom: TPanel;
    edtNewTask: TEdit;
    btnAddTask: TButton;
    sbStatus: TStatusBar;
    procedure FormCreate(Sender: TObject);
    procedure btnAddTaskClick(Sender: TObject);
    procedure clbTasksClickCheck(Sender: TObject);
    procedure edtNewTaskKeyPress(Sender: TObject; var Key: Char);
  private
    FTaskIDs: TArray<Integer>; // Parallel array: FTaskIDs[i] = TaskID for clbTasks.Items[i]
    procedure LoadTasksIntoChecklist;
    procedure UpdateStatusBar;
  public
    { Public declarations }
  end;
```

### Step 8.2 � Complete the Main Form Implementation

Replace the implementation section of `MainForm.pas` with the following:

```pascal
implementation

uses
  DataModule;

{$R *.dfm}

// ---------------------------------------------------------------------------
// Form initialization
// ---------------------------------------------------------------------------

procedure TfrmMain.FormCreate(Sender: TObject);
begin
  // Ensure the data module connection is open
  if not dmTodo.fdConnection.Connected then
    dmTodo.fdConnection.Connected := True;

  // Load tasks from the database into the checklist
  LoadTasksIntoChecklist;
end;

// ---------------------------------------------------------------------------
// Private helpers
// ---------------------------------------------------------------------------

procedure TfrmMain.LoadTasksIntoChecklist;
var
  i: Integer;
begin
  clbTasks.Items.BeginUpdate;
  try
    clbTasks.Clear;
    SetLength(FTaskIDs, 0);

    dmTodo.LoadTasks;

    // Walk through every row in the query result
    dmTodo.fdqTasks.First;
    while not dmTodo.fdqTasks.Eof do
    begin
      i := clbTasks.Items.Add(dmTodo.fdqTasks.FieldByName('Title').AsString);

      // Check the box if the task is already complete
      clbTasks.Checked[i] := dmTodo.fdqTasks.FieldByName('IsComplete').AsBoolean;

      // Grey out completed items so they are visually distinct
      if clbTasks.Checked[i] then
        clbTasks.Items.Objects[i] := TObject(1)  // marker for "done"
      else
        clbTasks.Items.Objects[i] := nil;

      // Grow the parallel ID array by one and store the TaskID
      SetLength(FTaskIDs, Length(FTaskIDs) + 1);
      FTaskIDs[High(FTaskIDs)] := dmTodo.fdqTasks.FieldByName('TaskID').AsInteger;

      dmTodo.fdqTasks.Next;
    end;
  finally
    clbTasks.Items.EndUpdate;
  end;

  UpdateStatusBar;
end;

procedure TfrmMain.UpdateStatusBar;
var
  TotalCount, DoneCount: Integer;
  i: Integer;
begin
  TotalCount := clbTasks.Items.Count;
  DoneCount  := 0;

  for i := 0 to TotalCount - 1 do
    if clbTasks.Checked[i] then
      Inc(DoneCount);

  sbStatus.SimpleText := Format('%d of %d tasks complete', [DoneCount, TotalCount]);
end;

// ---------------------------------------------------------------------------
// Event handlers
// ---------------------------------------------------------------------------

procedure TfrmMain.clbTasksClickCheck(Sender: TObject);
var
  ItemIndex: Integer;
  TaskID:    Integer;
  IsNowComplete: Boolean;
begin
  ItemIndex := clbTasks.ItemIndex;

  // Guard: nothing selected
  if ItemIndex < 0 then Exit;
  if ItemIndex >= Length(FTaskIDs) then Exit;

  TaskID        := FTaskIDs[ItemIndex];
  IsNowComplete := clbTasks.Checked[ItemIndex];

  try
    // Persist the change to the database
    dmTodo.SetTaskComplete(TaskID, IsNowComplete);

    // Update the status bar to reflect the new completion count
    UpdateStatusBar;
  except
    on E: Exception do
    begin
      // Roll back the visual state if the database update failed
      clbTasks.Checked[ItemIndex] := not IsNowComplete;
      ShowMessage('Failed to update task: ' + E.Message);
    end;
  end;
end;

procedure TfrmMain.btnAddTaskClick(Sender: TObject);
var
  NewTitle: string;
  NewTaskID: Integer;
  NewIndex: Integer;
begin
  NewTitle := edtNewTask.Text.Trim;

  if NewTitle.IsEmpty then
  begin
    ShowMessage('Please enter a task title.');
    edtNewTask.SetFocus;
    Exit;
  end;

  try
    // Write to the database and get back the new ID
    NewTaskID := dmTodo.AddTask(NewTitle);

    // Add the new item to the checklist (unchecked)
    NewIndex := clbTasks.Items.Add(NewTitle);
    clbTasks.Checked[NewIndex] := False;

    // Register the new TaskID in the parallel array
    SetLength(FTaskIDs, Length(FTaskIDs) + 1);
    FTaskIDs[High(FTaskIDs)] := NewTaskID;

    // Scroll the list to the new item and clear the input field
    clbTasks.ItemIndex := NewIndex;
    edtNewTask.Clear;
    edtNewTask.SetFocus;

    UpdateStatusBar;
  except
    on E: Exception do
      ShowMessage('Failed to add task: ' + E.Message);
  end;
end;

procedure TfrmMain.edtNewTaskKeyPress(Sender: TObject; var Key: Char);
begin
  // Allow pressing Enter in the text field to trigger "Add Task"
  if Key = #13 then
  begin
    Key := #0;  // Suppress the system beep
    btnAddTaskClick(Sender);
  end;
end;
```

### Step 8.3 � Wire Up the Event Handlers

Back in the **Form Designer**, connect these events:

- Select `frmMain` ? **Object Inspector ? Events** ? double-click `OnCreate` ? it maps to `FormCreate`
- Select `clbTasks` ? **Events** ? double-click `OnClickCheck` ? maps to `clbTasksClickCheck`
- Select `btnAddTask` ? **Events** ? double-click `OnClick` ? maps to `btnAddTaskClick`
- Select `edtNewTask` ? **Events** ? double-click `OnKeyPress` ? maps to `edtNewTaskKeyPress`

> **Tip:** If you typed the procedure names in the code first (Step 8.1), Delphi will offer them as autocomplete options when you double-click an event.

### Step 8.4 � Understanding the Parallel Array Pattern

A `TCheckListBox` stores strings, but we need to know which database `TaskID` corresponds to each visual row. The `FTaskIDs: TArray<Integer>` field solves this cleanly:

```
clbTasks.Items[0]  = "Buy groceries"        ??  FTaskIDs[0] = 1
clbTasks.Items[1]  = "Review proposal"      ??  FTaskIDs[1] = 2
clbTasks.Items[2]  = "Read documentation"   ??  FTaskIDs[2] = 4
```

When a user checks item at index `i`, we look up `FTaskIDs[i]` to get the correct `TaskID` to pass to `SetTaskComplete`. This pattern is lightweight and avoids needing a full dataset-bound control.

---

## 9. Running and Testing the Application

### Step 9.1 � Build and Run

Press **F9** (or **Run ? Run**) to compile and launch the application.

If you see compiler errors, common fixes:

- `Undeclared identifier 'dmTodo'` ? Check that `DataModule` is in the `uses` clause of `MainForm.pas` (implementation section)
- `Could not find MSSQL driver` ? Ensure `FireDAC.Phys.MSSQL` is in the `uses` clause of `DataModule.pas`
- Connection error at runtime ? Verify SQL Server TCP/IP is enabled and the server name is correct

### Step 9.2 � Test Each Feature

**Loading tasks:**
When the form opens, your five seed tasks should appear. The completed task ("Read Delphi documentation") should have its checkbox ticked.

**Marking a task complete:**
Click the checkbox next to "Buy groceries". The status bar should update to show 2 of 5 tasks complete. Close and reopen the app � the checkbox should remain ticked, confirming the change was persisted.

**Adding a new task:**
Type "Learn FireDAC" in the input field and click **Add Task** (or press **Enter**). The task should appear at the bottom of the list, unchecked. Reopen the app to confirm it was saved.

**Validation:**
Click **Add Task** with an empty input field. A message box should appear asking you to enter a title.

### Step 9.3 � Verify in the Database

In SSMS, run this query to confirm your changes were saved:

```sql
SELECT TaskID, Title, IsComplete, CreatedAt
FROM Tasks
ORDER BY CreatedAt;
```

---

## 10. Next Steps and Enhancements

Congratulations � you have a working Delphi 13 To-Do application backed by SQL Server! Here are some ideas to extend it further:

### Feature Enhancements

**Delete tasks** � Add a `TButton` labeled "Delete Selected" that calls:
```pascal
procedure TfrmMain.btnDeleteClick(Sender: TObject);
var
  Idx: Integer;
begin
  Idx := clbTasks.ItemIndex;
  if Idx < 0 then Exit;
  if MessageDlg('Delete this task?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    dmTodo.DeleteTask(FTaskIDs[Idx]);
    clbTasks.Items.Delete(Idx);
    // Shift the ID array down
    System.Delete(FTaskIDs, Idx, 1);
    UpdateStatusBar;
  end;
end;
```

Add the corresponding `DeleteTask` method to `TdmTodo`:
```pascal
procedure TdmTodo.DeleteTask(ATaskID: Integer);
var q: TFDQuery;
begin
  q := TFDQuery.Create(nil);
  try
    q.Connection := fdConnection;
    q.SQL.Text := 'DELETE FROM Tasks WHERE TaskID = :ID';
    q.ParamByName('ID').AsInteger := ATaskID;
    q.ExecSQL;
  finally q.Free; end;
end;
```

**Edit a task title** � Double-clicking a list item could open a small input dialog (`InputBox`) allowing the user to rename the task.

**Due dates** � Add a `DueDate DATETIME2 NULL` column to the database and a `TDateTimePicker` on the form to let users set deadlines.

**Filtering** � Add a `TComboBox` with options "All", "Pending", "Complete" that changes the `WHERE` clause in `LoadTasks`.

### UI Improvements

**Custom drawing for completed items** � Handle the `clbTasks.OnDrawItem` event to render completed items with a strikethrough font:
```pascal
procedure TfrmMain.clbTasksDrawItem(Control: TWinControl; Index: Integer;
  Rect: TRect; State: TOwnerDrawState);
begin
  with (Control as TCheckListBox).Canvas do
  begin
    FillRect(Rect);
    if (Control as TCheckListBox).Checked[Index] then
    begin
      Font.Style := Font.Style + [fsStrikeOut];
      Font.Color := clGray;
    end;
    TextOut(Rect.Left + 2, Rect.Top + 4,
            (Control as TCheckListBox).Items[Index]);
  end;
end;
```
Set `clbTasks.Style` to `lbOwnerDrawFixed` and wire up the `OnDrawItem` event to use this handler.

**Application icon** � In **Project ? Options ? Application**, assign a custom icon to give the app a professional look.

### Architecture Improvements

**Repository pattern** � Move all SQL into a dedicated `TTaskRepository` class, making it easier to swap the database backend or add unit tests.

**Connection string in config** � Read the SQL Server connection details from an INI file or the Windows registry, so the application can be deployed without recompiling:
```pascal
var
  IniFile: TIniFile;
  ServerName: string;
begin
  IniFile := TIniFile.Create(ChangeFileExt(Application.ExeName, '.ini'));
  try
    ServerName := IniFile.ReadString('Database', 'Server', 'localhost');
    dmTodo.fdConnection.Params.Values['Server'] := ServerName;
  finally
    IniFile.Free;
  end;
end;
```

**Error logging** � Wrap database calls in a try-except block that writes errors to a log file using `TStreamWriter`, making production issues easier to diagnose.

---

## Summary

In this tutorial you learned how to:

- Set up a SQL Server database with a properly structured `Tasks` table
- Create a Windows VCL application in Delphi 13 with a clean UI layout
- Use a **Data Module** to separate database concerns from the UI
- Connect to SQL Server using **FireDAC** with parameterized queries
- Load database records into a `TCheckListBox` using a parallel ID array
- Persist user interactions (checking tasks, adding tasks) back to the database
- Handle errors gracefully and roll back visual state on failure

The full source for this project follows the principle of **thin forms, fat data modules** � keeping UI code minimal and pushing data access logic into a reusable, testable layer.

---

*Tutorial written for Delphi 13 Athens (version 29.0) and SQL Server 2019+.*
