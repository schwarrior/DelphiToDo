-- Create the TodoApp database
CREATE DATABASE TodoApp;
GO

USE TodoApp;
GO

CREATE TABLE Tasks (
    TaskID    INT           IDENTITY(1,1) PRIMARY KEY,
    Title     NVARCHAR(255) NOT NULL,
    IsComplete BIT          NOT NULL DEFAULT 0,
    CreatedAt DATETIME2     NOT NULL DEFAULT SYSDATETIME()
);
GO


INSERT INTO Tasks (Title, IsComplete) VALUES
    ('Buy groceries', 0),
    ('Review project proposal', 0),
    ('Call the dentist', 0),
    ('Read Delphi documentation', 1),
    ('Submit expense report', 0);
GO


SELECT * FROM Tasks ORDER BY CreatedAt;


SELECT TaskID, Title, IsComplete
FROM Tasks
ORDER BY IsComplete ASC, CreatedAt ASC