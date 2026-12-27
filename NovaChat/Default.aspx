<%@ Page Title="Trang chủ" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="NovaChat.DefaultPage" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container">
        <div class="card" style="text-align:center;padding:36px 28px;">
            <img src="Assets/images/logo.svg" alt="NovaChat" style="width:60px;height:60px;margin-bottom:12px;" />
            <h1 style="font-size:28px;color:var(--primary);margin-bottom:8px;">NovaChat — Khung Dự án Nhóm 6 (CNTT24B-IT)</h1>
            <p style="color:var(--muted-foreground);max-width:680px;margin:0 auto 24px;">
                Giao diện áp dụng Design Tokens chuẩn <strong>ĐH Đồng Tháp (DThU Kit)</strong> &amp; kiến trúc phân lớp chuẩn <strong>CodeLab</strong>.
                Mỗi thành viên triển khai trực tiếp trên các trang &amp; lớp DAL được phân công bên dưới.
            </p>

            <div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(260px,1fr));gap:16px;text-align:left;">
                <div class="card">
                    <span class="badge badge-primary">0024417794 • Nhóm trưởng</span>
                    <h3 style="margin:8px 0 6px;">1. Nguyễn Thế Vinh</h3>
                    <p style="font-size:13.5px;color:var(--muted-foreground);margin-bottom:12px;">
                        Module Chat 1-1 &amp; Nhóm Realtime AJAX, gửi ảnh/tệp, emoji, thu hồi tin nhắn.
                    </p>
                    <a class="btn btn-sm" href="Chat.aspx">Mở trang Chat.aspx →</a>
                </div>

                <div class="card">
                    <span class="badge badge-success">0024417865 • Thành viên</span>
                    <h3 style="margin:8px 0 6px;">2. Nguyễn Thị Ngọc Thanh</h3>
                    <p style="font-size:13.5px;color:var(--muted-foreground);margin-bottom:12px;">
                        Đăng nhập, Đăng ký (Validation Controls), Hồ sơ cá nhân, Kết bạn &amp; UserControls.
                    </p>
                    <div style="display:flex;gap:6px;flex-wrap:wrap;">
                        <a class="btn btn-sm" href="Login.aspx">Login</a>
                        <a class="btn btn-secondary btn-sm" href="Register.aspx">Register</a>
                        <a class="btn btn-secondary btn-sm" href="Friends.aspx">Friends</a>
                        <a class="btn btn-secondary btn-sm" href="Profile.aspx">Profile</a>
                    </div>
                </div>

                <div class="card">
                    <span class="badge badge-warning">0024417924 • Thành viên</span>
                    <h3 style="margin:8px 0 6px;">3. Trần Hữu Lợi</h3>
                    <p style="font-size:13.5px;color:var(--muted-foreground);margin-bottom:12px;">
                        Trang Quản trị Admin: Dashboard KPI, Quản lý người dùng, Phòng nhóm &amp; Báo cáo vi phạm.
                    </p>
                    <a class="btn btn-sm" href="Admin/Dashboard.aspx">Mở trang Admin →</a>
                </div>
            </div>
        </div>
    </div>
</asp:Content>
