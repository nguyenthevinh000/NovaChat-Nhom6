-- ============================================================================
-- BƯỚC 0 (CHUNG): KHỞI TẠO DATABASE NOVACHATDB
-- Chạy file này đầu tiên, sau đó chạy lần lượt:
--   01_Thanh_Users_Friendships.sql -> 02_Vinh_Chat_Messages.sql -> 03_Loi_Reports_Logs.sql
-- ============================================================================
USE master;
GO

IF DB_ID(N'NovaChatDB') IS NOT NULL
BEGIN
    ALTER DATABASE NovaChatDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE NovaChatDB;
END
GO

CREATE DATABASE NovaChatDB;
GO
PRINT N'Đã tạo database NovaChatDB thành công!';
GO


-- ============================================================================
-- BƯỚC 1 (PHẦN CỦA NGUYỄN THỊ NGỌC THANH - 0024417865)
-- Phụ trách bảng: Users, Friendships
-- ============================================================================
USE NovaChatDB;
GO

CREATE TABLE dbo.Users (
    UserId        INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Users PRIMARY KEY,
    Username      NVARCHAR(50)  NOT NULL CONSTRAINT UQ_Users_Username UNIQUE,
    PasswordHash  NVARCHAR(256) NOT NULL,
    FullName      NVARCHAR(100) NOT NULL,
    Email         NVARCHAR(120) NOT NULL CONSTRAINT UQ_Users_Email UNIQUE,
    Phone         NVARCHAR(20)  NULL,
    AvatarUrl     NVARCHAR(255) NOT NULL CONSTRAINT DF_Users_AvatarUrl DEFAULT N'Assets/images/avatar-default.svg',
    Bio           NVARCHAR(300) NULL,
    Role          NVARCHAR(20)  NOT NULL CONSTRAINT DF_Users_Role DEFAULT N'User'
                                         CONSTRAINT CK_Users_Role CHECK (Role IN (N'User', N'Admin')),
    Status        NVARCHAR(20)  NOT NULL CONSTRAINT DF_Users_Status DEFAULT N'Active'
                                         CONSTRAINT CK_Users_Status CHECK (Status IN (N'Active', N'Locked')),
    IsOnline      BIT           NOT NULL CONSTRAINT DF_Users_IsOnline DEFAULT 0,
    LastSeen      DATETIME      NOT NULL CONSTRAINT DF_Users_LastSeen DEFAULT GETDATE(),
    CreatedAt     DATETIME      NOT NULL CONSTRAINT DF_Users_CreatedAt DEFAULT GETDATE()
);
GO

CREATE TABLE dbo.Friendships (
    FriendshipId  INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Friendships PRIMARY KEY,
    RequesterId   INT          NOT NULL CONSTRAINT FK_Friendships_Requester FOREIGN KEY REFERENCES dbo.Users(UserId),
    AddresseeId   INT          NOT NULL CONSTRAINT FK_Friendships_Addressee FOREIGN KEY REFERENCES dbo.Users(UserId),
    Status        NVARCHAR(20) NOT NULL CONSTRAINT DF_Friendships_Status DEFAULT N'Pending'
                                        CONSTRAINT CK_Friendships_Status CHECK (Status IN (N'Pending', N'Accepted', N'Blocked')),
    CreatedAt     DATETIME     NOT NULL CONSTRAINT DF_Friendships_CreatedAt DEFAULT GETDATE(),
    UpdatedAt     DATETIME     NOT NULL CONSTRAINT DF_Friendships_UpdatedAt DEFAULT GETDATE(),
    CONSTRAINT CK_Friendships_DiffUsers CHECK (RequesterId <> AddresseeId),
    CONSTRAINT UQ_Friendships_Pair UNIQUE (RequesterId, AddresseeId)
);
GO

-- Dữ liệu mẫu (MK SHA-256: admin123 / 123456)
INSERT INTO dbo.Users (Username, PasswordHash, FullName, Email, Phone, AvatarUrl, Bio, Role, Status, IsOnline, LastSeen)
VALUES
(N'admin',   N'240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9', N'Quản trị viên NovaChat', N'admin@novachat.edu.vn',  N'0901000001', N'Assets/images/avatar-admin.svg',   N'Quản trị hệ thống nhắn tin NovaChat.', N'Admin', N'Active', 1, GETDATE()),
(N'vinhnt',  N'8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', N'Nguyễn Thế Vinh',        N'vinhnt@dthu.edu.vn',     N'0901000002', N'Assets/images/avatar-vinh.svg',    N'Nhóm trưởng Nhóm 6 - CNTT24B-IT.',     N'User',  N'Active', 1, GETDATE()),
(N'thanhnt', N'8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', N'Nguyễn Thị Ngọc Thanh',  N'thanhnt@dthu.edu.vn',    N'0901000003', N'Assets/images/avatar-thanh.svg',   N'Thành viên Nhóm 6 - CNTT24B-IT.',      N'User',  N'Active', 1, GETDATE()),
(N'loith',   N'8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', N'Trần Hữu Lợi',           N'loith@dthu.edu.vn',      N'0901000004', N'Assets/images/avatar-loi.svg',     N'Thành viên Nhóm 6 - CNTT24B-IT.',      N'User',  N'Active', 1, GETDATE()),
(N'minhanh', N'8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', N'Lê Minh Anh',            N'minhanh@dthu.edu.vn',    N'0901000005', N'Assets/images/avatar-default.svg', N'Sinh viên Khoa Sư phạm Toán - Tin.',   N'User',  N'Active', 0, DATEADD(MINUTE, -20, GETDATE())),
(N'hoangnam',N'8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', N'Phạm Hoàng Nam',         N'hoangnam@dthu.edu.vn',   N'0901000006', N'Assets/images/avatar-default.svg', N'Đam mê lập trình Web ASP.NET.',        N'User',  N'Active', 0, DATEADD(HOUR, -1, GETDATE()));
GO

INSERT INTO dbo.Friendships (RequesterId, AddresseeId, Status)
VALUES
(2, 3, N'Accepted'), -- Vinh <-> Thanh
(2, 4, N'Accepted'), -- Vinh <-> Lợi
(3, 4, N'Accepted'), -- Thanh <-> Lợi
(2, 5, N'Accepted'), -- Vinh <-> Minh Anh
(6, 2, N'Pending'),  -- Hoàng Nam -> Vinh (đang chờ duyệt)
(5, 3, N'Pending');  -- Minh Anh -> Thanh (đang chờ duyệt)
GO


-- ============================================================================
-- BƯỚC 2 (PHẦN CỦA NGUYỄN THẾ VINH - 0024417794)
-- Phụ trách bảng: Conversations, ConversationMembers, Messages, MessageReactions
-- ============================================================================
USE NovaChatDB;
GO

CREATE TABLE dbo.Conversations (
    ConversationId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Conversations PRIMARY KEY,
    Title          NVARCHAR(120) NULL,
    IsGroup        BIT           NOT NULL CONSTRAINT DF_Conversations_IsGroup DEFAULT 0,
    AvatarUrl      NVARCHAR(255) NULL,
    CreatedBy      INT           NOT NULL CONSTRAINT FK_Conversations_Creator FOREIGN KEY REFERENCES dbo.Users(UserId),
    CreatedAt      DATETIME      NOT NULL CONSTRAINT DF_Conversations_CreatedAt DEFAULT GETDATE(),
    UpdatedAt      DATETIME      NOT NULL CONSTRAINT DF_Conversations_UpdatedAt DEFAULT GETDATE()
);
GO

CREATE TABLE dbo.ConversationMembers (
    ConversationId    INT          NOT NULL CONSTRAINT FK_ConvMembers_Conversation FOREIGN KEY REFERENCES dbo.Conversations(ConversationId) ON DELETE CASCADE,
    UserId            INT          NOT NULL CONSTRAINT FK_ConvMembers_User FOREIGN KEY REFERENCES dbo.Users(UserId),
    MemberRole        NVARCHAR(20) NOT NULL CONSTRAINT DF_ConvMembers_Role DEFAULT N'Member'
                                            CONSTRAINT CK_ConvMembers_Role CHECK (MemberRole IN (N'Owner', N'Admin', N'Member')),
    JoinedAt          DATETIME     NOT NULL CONSTRAINT DF_ConvMembers_JoinedAt DEFAULT GETDATE(),
    LastReadMessageId INT          NULL,
    CONSTRAINT PK_ConversationMembers PRIMARY KEY (ConversationId, UserId)
);
GO

CREATE TABLE dbo.Messages (
    MessageId       INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Messages PRIMARY KEY,
    ConversationId  INT           NOT NULL CONSTRAINT FK_Messages_Conversation FOREIGN KEY REFERENCES dbo.Conversations(ConversationId) ON DELETE CASCADE,
    SenderId        INT           NOT NULL CONSTRAINT FK_Messages_Sender FOREIGN KEY REFERENCES dbo.Users(UserId),
    Content         NVARCHAR(MAX) NULL,
    MessageType     NVARCHAR(20)  NOT NULL CONSTRAINT DF_Messages_Type DEFAULT N'Text'
                                           CONSTRAINT CK_Messages_Type CHECK (MessageType IN (N'Text', N'Image', N'File', N'System')),
    AttachmentUrl   NVARCHAR(300) NULL,
    AttachmentName   NVARCHAR(200) NULL,
    IsRecalled       BIT           NOT NULL CONSTRAINT DF_Messages_IsRecalled DEFAULT 0,
    IsPinned         BIT           NOT NULL CONSTRAINT DF_Messages_IsPinned DEFAULT 0,
    ReplyToMessageId INT           NULL     CONSTRAINT FK_Messages_ReplyTo FOREIGN KEY REFERENCES dbo.Messages(MessageId),
    SentAt           DATETIME      NOT NULL CONSTRAINT DF_Messages_SentAt DEFAULT GETDATE()
);
GO

CREATE INDEX IX_Messages_Conversation_SentAt ON dbo.Messages(ConversationId, SentAt DESC);
GO

CREATE TABLE dbo.MessageReactions (
    ReactionId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_MessageReactions PRIMARY KEY,
    MessageId  INT          NOT NULL CONSTRAINT FK_Reactions_Message FOREIGN KEY REFERENCES dbo.Messages(MessageId) ON DELETE CASCADE,
    UserId     INT          NOT NULL CONSTRAINT FK_Reactions_User FOREIGN KEY REFERENCES dbo.Users(UserId),
    Emoji      NVARCHAR(16) NOT NULL,
    CreatedAt  DATETIME     NOT NULL CONSTRAINT DF_Reactions_CreatedAt DEFAULT GETDATE(),
    CONSTRAINT UQ_MessageReactions UNIQUE (MessageId, UserId, Emoji)
);
GO

-- Dữ liệu mẫu
INSERT INTO dbo.Conversations (Title, IsGroup, AvatarUrl, CreatedBy, CreatedAt, UpdatedAt)
VALUES
(NULL, 0, NULL, 2, DATEADD(DAY, -3, GETDATE()), DATEADD(MINUTE, -5, GETDATE())),
(NULL, 0, NULL, 2, DATEADD(DAY, -2, GETDATE()), DATEADD(MINUTE, -15, GETDATE())),
(N'Nhóm 6 - BTL Web ASPX (NovaChat)', 1, N'Assets/images/avatar-group.svg', 2, DATEADD(DAY, -5, GETDATE()), DATEADD(MINUTE, -2, GETDATE())),
(N'Lớp CNTT24B-IT - ĐH Đồng Tháp',    1, N'Assets/images/avatar-group.svg', 3, DATEADD(DAY, -7, GETDATE()), DATEADD(HOUR, -1, GETDATE()));
GO

INSERT INTO dbo.ConversationMembers (ConversationId, UserId, MemberRole)
VALUES
(1, 2, N'Member'), (1, 3, N'Member'),
(2, 2, N'Member'), (2, 4, N'Member'),
(3, 2, N'Owner'),  (3, 3, N'Admin'),  (3, 4, N'Member'),
(4, 3, N'Owner'),  (4, 2, N'Member'), (4, 4, N'Member'), (4, 5, N'Member'), (4, 6, N'Member');
GO

INSERT INTO dbo.Messages (ConversationId, SenderId, Content, MessageType, SentAt)
VALUES
(1, 2, N'Chào Thanh, phần Đăng nhập, Đăng ký và Bạn bè hoàn thiện rồi đúng không?', N'Text', DATEADD(MINUTE, -40, GETDATE())),
(1, 3, N'Xong hết rồi Vinh ơi, đầy đủ 5 Validation Controls và UserControls luôn!', N'Text', DATEADD(MINUTE, -35, GETDATE())),
(1, 2, N'Tuyệt vời, mình đã ghép với SignalR realtime rồi nhé.', N'Text', DATEADD(MINUTE, -5, GETDATE())),
(2, 4, N'Vinh ơi, phần Admin Dashboard, Users, Groups và Reports mình push xong rồi!', N'Text', DATEADD(MINUTE, -20, GETDATE())),
(2, 2, N'Ok Lợi, chạy mượt cả phân quyền lẫn GridView rồi nha.', N'Text', DATEADD(MINUTE, -15, GETDATE())),
(3, 2, N'Chào cả nhóm 6! Đây là phòng chat SignalR chính thức của NovaChat.', N'Text', DATEADD(HOUR, -3, GETDATE())),
(3, 3, N'Giao diện màu xanh ĐH Đồng Tháp chuẩn DThU Kit nhìn chuyên nghiệp quá!', N'Text', DATEADD(HOUR, -2, GETDATE())),
(3, 4, N'CSDL EF6 + LINQ chạy ổn định, sẵn sàng demo trước cô Trần Kim Hương!', N'Text', DATEADD(MINUTE, -2, GETDATE())),
(4, 5, N'Mọi người ơi tuần cuối báo cáo BTL môn LT Web ASPX đúng không ạ?', N'Text', DATEADD(HOUR, -2, GETDATE())),
(4, 3, N'Đúng rồi Minh Anh ơi, mỗi nhóm trình bày 15 phút gồm demo nhóm và demo cá nhân.', N'Text', DATEADD(HOUR, -1, GETDATE()));
GO

INSERT INTO dbo.MessageReactions (MessageId, UserId, Emoji)
VALUES (6, 3, N'👍'), (6, 4, N'❤️'), (8, 2, N'👍');
GO

-- Ghim 1 tin nhắn mẫu và tạo 1 tin trả lời trích dẫn mẫu
UPDATE dbo.Messages SET IsPinned = 1 WHERE MessageId = 6;
UPDATE dbo.Messages SET ReplyToMessageId = 6 WHERE MessageId = 7;
GO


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
INSERT INTO dbo.UserReports (ReporterId, ReportedUserId, Reason, Status, AdminNote)
VALUES
(3, 6, N'Gửi nhiều lời mời kết bạn spam liên tục.', N'Pending', NULL),
(5, 6, N'Ngôn từ chưa phù hợp trong nhóm lớp.', N'Reviewed', N'Đã gửi cảnh cáo đến tài khoản hoangnam.');
GO

INSERT INTO dbo.ActivityLogs (UserId, Action, Details, IpAddress)
VALUES
(1, N'INIT_DB', N'Khởi tạo cơ sở dữ liệu NovaChatDB Nhóm 6', N'127.0.0.1'),
(2, N'CREATE_GROUP', N'Tạo phòng chat Nhóm 6 - BTL Web ASPX (NovaChat)', N'127.0.0.1'),
(3, N'UPDATE_PROFILE', N'Cập nhật thông tin hồ sơ cá nhân', N'127.0.0.1'),
(4, N'APPROVE_REPORT', N'Duyệt báo cáo vi phạm #2', N'127.0.0.1');
GO
