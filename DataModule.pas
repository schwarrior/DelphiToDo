unit DataModule;

interface

uses
  System.SysUtils, System.Classes, FireDAC.Stan.Intf, FireDAC.Stan.Option,
  FireDAC.Stan.Error, FireDAC.UI.Intf, FireDAC.Phys.Intf, FireDAC.Stan.Def,
  FireDAC.Stan.Pool, FireDAC.Stan.Async, FireDAC.Phys, FireDAC.VCLUI.Wait,
  Data.DB, FireDAC.Comp.Client, FireDAC.Phys.MSSQL, FireDAC.Phys.MSSQLDef,
  FireDAC.Stan.Param, FireDAC.DatS, FireDAC.DApt.Intf, FireDAC.DApt,
  FireDAC.Comp.DataSet;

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
  // Close the query if open, then reopen to refresh the data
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

  // Insert and retrieve new ident value in one statement
  qInsert := TFDQuery.Create(nil);
  try
    qInsert.Connection := fdConnection;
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
    qUpdate.ParamByName('TaskID').AsInteger := ATaskID;
    qUpdate.ExecSQL;
  finally
    qUpdate.Free;
  end;
end;


end.
