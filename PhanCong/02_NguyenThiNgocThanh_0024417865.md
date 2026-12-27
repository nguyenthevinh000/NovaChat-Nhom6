# Phân công công việc — Nguyễn Thị Ngọc Thanh (0024417865)

- **Nhánh Git:** `feature/thanh-auth-friends`
- **Tỷ lệ đóng góp:** 33.3% (Code Tài khoản, Validation, UserControls, Hồ sơ & Bạn bè + Báo cáo Chương 1 & PDM User)

## 1. Các file bạn sở hữu (chỉ sửa các file này)
- **CSDL:** `Database/01_Thanh_Users_Friendships.sql` (`Users`, `Friendships`)
- **DAL (EF6 + LINQ):** `NovaChat/DAL/UserDAL.cs`, `NovaChat/DAL/FriendDAL.cs` (dùng `using (var db = new NovaChatDbContext())` với LINQ `.Where()`, `.FirstOrDefault()`, `.Any()`, `.SaveChanges()`)
- **UserControls:** `NovaChat/Controls/ucUserBadge.ascx(.cs)`, `NovaChat/Controls/ucAlert.ascx(.cs)`
- **Trang ASPX (Bootstrap 5 + Validation Controls):**
  - `NovaChat/Login.aspx` & `.cs`
  - `NovaChat/Register.aspx` & `.cs`
  - `NovaChat/Profile.aspx` & `.cs`
  - `NovaChat/Friends.aspx` & `.cs`

## 2. Checklist lập trình từng bước
- [ ] **Bước 1 (DAL):** Hoàn thiện `UserDAL.cs` (`Authenticate`, `GetById`, `ExistsUsername`, `ExistsEmail`, `Register`, `UpdateProfile`, `ChangePassword`, `SetOnlineStatus`) và `FriendDAL.cs` (`GetFriends`, `GetPendingReceived`, `SearchUsers`, `SendFriendRequest`, `AcceptRequest`, `RemoveFriendship`).
- [ ] **Bước 2 (Validation Controls — Chương 4):**
  - `Login.aspx`: `RequiredFieldValidator`, `ValidationSummary`, kiểm tra tài khoản bị `Locked`, gọi `SessionHelper.SignIn(user)`.
  - `Register.aspx`: áp dụng đủ 5 loại Validator: `RequiredFieldValidator`, `RegularExpressionValidator` (username, email, SĐT VN, độ dài mật khẩu), `CompareValidator` (xác nhận mật khẩu), `CustomValidator` (kiểm tra trùng Username/Email trong SQL), `ValidationSummary`.
- [ ] **Bước 3 (UserControls — Chương 4):**
  - Hoàn thiện `ucUserBadge.ascx` hiển thị avatar, chấm xanh Online/Offline, Họ tên và Role; nhúng vào `Site.Master`.
- [ ] **Bước 4 (Hồ sơ & Bạn bè — Chương 3 WebControls):**
  - `Profile.aspx`: Upload ảnh đại diện bằng `asp:FileUpload` (chỉ cho phép `.jpg/.png/.webp`), đổi mật khẩu tách `ValidationGroup`.
  - `Friends.aspx`: Dùng `asp:MultiView` + 3 `asp:Repeater` (Bạn bè, Lời mời kết bạn, Tìm người dùng mới) + xử lý `ItemCommand` và trạng thái rỗng (Empty state).

## 3. Phần Báo cáo Word & Slide phụ trách
- **Báo cáo:** Chương 1 (Cơ sở lý thuyết ASP.NET WebForms, Validation, UserControl, SQL Server) + PDM 2 bảng `Users`, `Friendships` + ảnh chụp giao diện Login/Register/Profile/Friends.
- **Demo cá nhân (5 phút):** Demo bắt lỗi Validation trên `Register.aspx`, đăng ký tài khoản mới, cập nhật ảnh đại diện & đổi mật khẩu, tìm kiếm người dùng & gửi/chấp nhận lời mời kết bạn.
