object frmMain: TfrmMain
  Left = 0
  Top = 0
  Caption = 'To-Do List'
  ClientHeight = 480
  ClientWidth = 560
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  TextHeight = 15
  object lblTitle: TLabel
    Left = 0
    Top = 0
    Width = 560
    Height = 30
    Align = alTop
    Alignment = taCenter
    Caption = 'My To-Do List'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -21
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    ParentFont = False
    ExplicitWidth = 136
  end
  object pnlBottom: TPanel
    Left = 0
    Top = 420
    Width = 560
    Height = 60
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 0
    ExplicitTop = 388
    ExplicitWidth = 550
    object edtNewTask: TEdit
      Left = 0
      Top = 0
      Width = 470
      Height = 60
      Align = alClient
      TabOrder = 0
      TextHint = 'Enter a new task ...'
      OnKeyPress = edtNewTaskKeyPress
      ExplicitWidth = 460
      ExplicitHeight = 23
    end
    object btnAddTask: TButton
      Left = 470
      Top = 0
      Width = 90
      Height = 60
      Align = alRight
      Caption = 'Add Task'
      TabOrder = 1
      OnClick = btnAddTaskClick
      ExplicitLeft = 460
    end
  end
  object clbTasks: TCheckListBox
    Left = 0
    Top = 30
    Width = 560
    Height = 371
    Align = alClient
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -13
    Font.Name = 'Segoe UI'
    Font.Style = []
    ItemHeight = 17
    ParentFont = False
    TabOrder = 1
    OnClickCheck = clbTasksClickCheck
    ExplicitWidth = 550
    ExplicitHeight = 339
  end
  object sbStatus: TStatusBar
    Left = 0
    Top = 401
    Width = 560
    Height = 19
    Panels = <>
    SimplePanel = True
    SimpleText = 'Ready'
    ExplicitTop = 369
    ExplicitWidth = 550
  end
end
