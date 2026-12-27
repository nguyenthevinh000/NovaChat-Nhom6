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
