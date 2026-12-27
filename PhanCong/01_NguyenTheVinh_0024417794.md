# Phân công công việc — Nguyễn Thế Vinh (0024417794 — Nhóm trưởng)

- **Nhánh Git:** `feature/vinh-chat`
- **Tỷ lệ đóng góp:** 33.4% (Code Chat Realtime + Tích hợp chung + Báo cáo Phần 1 & Giải thuật)

## 1. Các file bạn sở hữu (chỉ sửa các file này)
- **CSDL:** `Database/02_Vinh_Chat_Messages.sql` (`Conversations`, `ConversationMembers`, `Messages`, `MessageReactions`)
- **DAL & SignalR:** `NovaChat/DAL/ChatDAL.cs` (dùng **Entity Framework 6 `NovaChatDbContext` + LINQ**), `NovaChat/Hubs/ChatHub.cs`, `NovaChat/Startup.cs`
- **Giao diện & Xử lý:**
  - `NovaChat/Chat.aspx` & `NovaChat/Chat.aspx.cs` (dùng **Bootstrap 5** grid/modal)
  - `NovaChat/Handlers/ChatHandler.ashx` & `NovaChat/Handlers/ChatHandler.ashx.cs` (upload ảnh/file & gọi `GlobalHost.ConnectionManager.GetHubContext<ChatHub>()` để đẩy tin nhắn realtime!)
  - Tạo thêm `NovaChat/Assets/js/chat.js` (kết nối `$.connection.chatHub` nhận `receiveMessage` và `userTyping` tức thì)

## 2. Checklist lập trình từng bước
- [ ] **Bước 1 (DAL):** Hoàn thiện `ChatDAL.cs` dùng `DbHelper`:
  - `GetUserConversations(int userId)`: lấy danh sách hội thoại 1-1 & nhóm, kèm tin nhắn cuối và số tin chưa đọc (`LastReadMessageId`).
  - `IsMember(int cid, int uid)`: kiểm tra quyền truy cập cuộc trò chuyện (chống lỗi bảo mật IDOR theo chuẩn CodeLab).
  - `GetOrCreateDirectConversation(int userA, int userB)` & `CreateGroupConversation(string title, int creatorId, List<int> memberIds)`.
  - `GetMessages(int cid, int currentUserId, int afterMessageId, string keyword)`: truy vấn tin nhắn mới + dùng **LINQ** gom nhóm biểu cảm (`MessageReactions`).
  - `SendMessage`, `RecallMessage`, `ToggleReaction`.
- [ ] **Bước 2 (Generic Handler):** Hoàn thiện `Handlers/ChatHandler.ashx.cs`:
  - Xử lý các action: `conversations`, `members`, `messages`, `send` (hỗ trợ upload ảnh/file tối đa 10MB, kiểm tra đuôi file hợp lệ), `recall`, `react`, `report`.
  - Trả JSON chuẩn `{ ok, items/messages, error }` bằng `JavaScriptSerializer`.
- [ ] **Bước 3 (UI & JS):** Hoàn thiện `Chat.aspx` (3 cột: Danh sách hội thoại | Khung chat | Thành viên + Modal Tạo nhóm) và `Assets/js/chat.js` (AJAX `fetch` polling mỗi 2.5 giây, tự cuộn xuống cuối, escape HTML chống XSS).
- [ ] **Bước 4 (Tích hợp):** Ghép code từ Thanh và Lợi, gộp 4 file SQL thành `script.sql` cuối cùng.

## 3. Phần Báo cáo Word & Slide phụ trách
- **Báo cáo:** Lời nói đầu, Phần 1 (Mở đầu), Mục 4 Chương 2 (Giải thuật AJAX Incremental Polling & cấu trúc 4 bảng Chat).
- **Demo cá nhân (5 phút):** Mở 2 cửa sổ trình duyệt (`vinhnt` và `thanhnt`), chat realtime 1-1 & nhóm, tạo nhóm mới, gửi ảnh/tệp, thả emoji, tìm kiếm & thu hồi tin nhắn.
