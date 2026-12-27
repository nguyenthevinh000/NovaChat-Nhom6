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
