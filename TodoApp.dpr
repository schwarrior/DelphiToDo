program TodoApp;

uses
  Vcl.Forms,
  MainForm in 'MainForm.pas' {frmMain},
  DataModule in 'DataModule.pas' {dmTodo: TDataModule};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.Title := 'To-Do List';
  Application.CreateForm(TdmTodo, dmTodo);
  Application.CreateForm(TfrmMain, frmMain);
  Application.Run;
end.
