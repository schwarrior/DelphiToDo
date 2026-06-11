object dmTodo: TdmTodo
  Height = 1920
  Width = 2560
  PixelsPerInch = 192
  object fdConnection: TFDConnection
    Params.Strings = (
      'Server=localhost'
      'Database=TodoApp'
      'OSAuthent=Yes'
      'ApplicationName=TodoApp'
      'Encrypt=No'
      'DriverID=MSSQL')
    LoginPrompt = False
    Left = 136
    Top = 144
  end
  object fdqTasks: TFDQuery
    Connection = fdConnection
    SQL.Strings = (
      'SELECT TaskID, Title, IsComplete'
      'FROM Tasks'
      'ORDER BY IsComplete ASC, CreatedAt ASC')
    Left = 424
    Top = 240
  end
  object dsTasks: TDataSource
    DataSet = fdqTasks
    Left = 304
    Top = 472
  end
end
