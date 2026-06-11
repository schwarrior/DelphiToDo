unit MainForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Datasnap.Provider, Data.DB,
  Datasnap.DBClient, Vcl.StdCtrls, Data.DBXMSSQL, Data.SqlExpr, Vcl.ExtCtrls,
  Vcl.CheckLst, Vcl.ComCtrls;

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

var
  frmMain: TfrmMain;

implementation

uses
  DataModule;

{$R *.dfm}

// ---------------------------------------------------------------------------
// Form initialization
// ---------------------------------------------------------------------------

procedure TfrmMain.FormCreate(Sender: TObject);
begin

  // Reparent sbStatus and pnlBottom into a wrapper panel
  // so they never compete for the form's alBottom edge

  var pnlOuter := TPanel.Create(Self);
  pnlOuter.Parent     := Self;
  pnlOuter.Align      := alBottom;
  pnlOuter.BevelOuter := bvNone;
  pnlOuter.Height     := pnlBottom.Height + sbStatus.Height;

  // Status bar at the bottom of the wrapper
  sbStatus.Parent := pnlOuter;
  sbStatus.Align  := alBottom;

  // Input panel fills the rest of the wrapper above it
  pnlBottom.Parent := pnlOuter;
  pnlBottom.Align  := alClient;

  // Create the data module ourselves if it wasn't auto-created yet
  if not Assigned(dmTodo) then
    dmTodo := TdmTodo.Create(Application);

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
  // NewTitle := edtNewTask.Text.Trim;
  NewTitle := Trim(edtNewTask.Text);

  //if NewTitle.IsEmpty then
  if NewTitle = '' then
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

end.