-- ============================================================================
-- BƯỚC 3 (PHẦN CỦA TRẦN HỮU LỢI - 0024417924)
-- Phụ trách bảng: UserReports, ActivityLogs
-- ============================================================================
USE NovaChatDB;
GO

CREATE TABLE dbo.UserReports (
    ReportId        INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_UserReports PRIMARY KEY,
    ReporterId      INT           NOT NULL CONSTRAINT FK_Reports_Reporter FOREIGN KEY REFERENCES dbo.Users(UserId),
    ReportedUserId  INT           NULL     CONSTRAINT FK_Reports_ReportedUser FOREIGN KEY REFERENCES dbo.Users(UserId),
    MessageId       INT           NULL     CONSTRAINT FK_Reports_Message FOREIGN KEY REFERENCES dbo.Messages(MessageId) ON DELETE SET NULL,
    Reason          NVARCHAR(300) NOT NULL,
    Status          NVARCHAR(20)  NOT NULL CONSTRAINT DF_Reports_Status DEFAULT N'Pending'
                                           CONSTRAINT CK_Reports_Status CHECK (Status IN (N'Pending', N'Reviewed', N'Dismissed')),
    AdminNote       NVARCHAR(300) NULL,
    CreatedAt       DATETIME      NOT NULL CONSTRAINT DF_Reports_CreatedAt DEFAULT GETDATE(),
    ResolvedAt      DATETIME      NULL
);
GO

CREATE TABLE dbo.ActivityLogs (
    LogId      INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_ActivityLogs PRIMARY KEY,
    UserId     INT           NULL CONSTRAINT FK_ActivityLogs_User FOREIGN KEY REFERENCES dbo.Users(UserId),
    Action     NVARCHAR(100) NOT NULL,
    Details    NVARCHAR(400) NULL,
    IpAddress  NVARCHAR(50)  NULL,
    CreatedAt  DATETIME      NOT NULL CONSTRAINT DF_ActivityLogs_CreatedAt DEFAULT GETDATE()
);
GO

CREATE INDEX IX_UserReports_Status_CreatedAt ON dbo.UserReports(Status, CreatedAt DESC);
CREATE INDEX IX_ActivityLogs_CreatedAt ON dbo.ActivityLogs(CreatedAt DESC);
GO

-- Dữ liệu mẫu
INSERT INTO dbo.UserReports (ReporterId, ReportedUserId, Reason, Status)
VALUES (3, 4, N'Báo cáo thử nghiệm cho trang Quản trị Admin.', N'Pending');
GO

INSERT INTO dbo.ActivityLogs (UserId, Action, Details, IpAddress)
VALUES (1, N'INIT_DB', N'Khởi tạo dữ liệu mẫu NovaChatDB Nhóm 6', N'127.0.0.1');
GO
