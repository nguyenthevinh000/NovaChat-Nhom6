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
