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
    AttachmentName  NVARCHAR(200) NULL,
    IsRecalled      BIT           NOT NULL CONSTRAINT DF_Messages_IsRecalled DEFAULT 0,
    SentAt          DATETIME      NOT NULL CONSTRAINT DF_Messages_SentAt DEFAULT GETDATE()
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
INSERT INTO dbo.Conversations (Title, IsGroup, CreatedBy)
VALUES (NULL, 0, 2), (N'Nhóm 6 - BTL Web ASPX (NovaChat)', 1, 2);
GO

INSERT INTO dbo.ConversationMembers (ConversationId, UserId, MemberRole)
VALUES (1, 2, N'Member'), (1, 3, N'Member'),
       (2, 2, N'Owner'),  (2, 3, N'Admin'), (2, 4, N'Member');
GO

INSERT INTO dbo.Messages (ConversationId, SenderId, Content, MessageType)
VALUES (1, 2, N'Chào Thanh, bắt đầu ghép phần Chat và User nhé!', N'Text'),
       (2, 2, N'Chào cả nhóm 6, phòng chat mẫu đã sẵn sàng!', N'Text');
GO
