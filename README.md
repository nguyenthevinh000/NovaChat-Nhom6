# NovaChat — Khung Dự án Bài tập lớn LT Web ASPX (Nhóm 6 — CNTT24B-IT)

- **Trường:** Đại học Đồng Tháp — Khoa Sư phạm Toán - Tin
- **GVHD:** ThS. Trần Kim Hương
- **Đề tài:** Xây dựng hệ thống nhắn tin trực tuyến **NovaChat**
- **Công nghệ sử dụng:**
  - **ASP.NET Web Forms (C# — .NET Framework 4.7.2)**, **Master Page** (`Site.Master`, `Admin.Master`), **Validation Controls**, **UserControls** (`.ascx`).
  - **SQL Server** (`NovaChatDB`) + **Entity Framework 6 (`Data/NovaChatDbContext.cs`) và LINQ**.
  - **SignalR 2.4.3 (`Startup.cs`, `Hubs/ChatHub.cs`)** cho nhắn tin thời gian thực (WebSocket).
  - **Bootstrap 5.3, HTML5, CSS3** kết hợp **DThU Kit** (`#00568c` / `#003a61`, hỗ trợ Light/Dark mode) và kiến trúc phân lớp chuẩn **CodeLab**.

## 1. Phân chia công việc đều cho 3 thành viên (33.3% / người)

| STT | Thành viên | MSSV | Nhánh Git đề xuất | Tài liệu hướng dẫn & Checklist |
|---|---|---|---|---|
| 1 | **Nguyễn Thế Vinh** (Nhóm trưởng) | `0024417794` | `feature/vinh-chat` | [01_NguyenTheVinh_0024417794.md](PhanCong/01_NguyenTheVinh_0024417794.md) |
| 2 | **Nguyễn Thị Ngọc Thanh** | `0024417865` | `feature/thanh-auth-friends` | [02_NguyenThiNgocThanh_0024417865.md](PhanCong/02_NguyenThiNgocThanh_0024417865.md) |
| 3 | **Trần Hữu Lợi** | `0024417924` | `feature/loi-admin` | [03_TranHuuLoi_0024417924.md](PhanCong/03_TranHuuLoi_0024417924.md) |

## 2. Cách cài đặt & chạy khung dự án

1. Chạy lần lượt 4 file SQL trong thư mục `Database\` trên `(localdb)\MSSQLLocalDB`:
   1. `Database/00_CreateDB.sql`
   2. `Database/01_Thanh_Users_Friendships.sql`
   3. `Database/02_Vinh_Chat_Messages.sql`
   4. `Database/03_Loi_Reports_Logs.sql`
2. Mở `NovaChat\NovaChat.sln` bằng Visual Studio 2019/2022/2026 và nhấn **F5**.
3. Mỗi thành viên chỉ chỉnh sửa đúng các file được phân công trong hướng dẫn riêng để **không bị xung đột (conflict)** khi ghép code!
