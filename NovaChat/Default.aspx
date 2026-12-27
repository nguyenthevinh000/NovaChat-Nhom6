<%@ Page Title="Trang chủ" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="NovaChat.DefaultPage" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container py-5">
        <div class="card shadow-sm text-center p-5">
            <img src="Assets/images/logo.svg" alt="NovaChat" style="width:68px;height:68px;" class="mx-auto mb-3" />
            <h1 class="h2 fw-bold mb-2" style="color:var(--primary);">NovaChat — Hệ thống Nhắn tin Trực tuyến</h1>
            <p class="mx-auto mb-4" style="max-width:680px;color:var(--muted-foreground);">
                Nền tảng trò chuyện thời gian thực 1-1 và phòng chat nhóm xây dựng bằng
                <strong>ASP.NET WebForms (C#)</strong>, <strong>Entity Framework 6 &amp; LINQ</strong>,
                <strong>SignalR</strong> và <strong>SQL Server</strong> — Sản phẩm Bài tập lớn Nhóm 6 (CNTT24B-IT, Trường Đại học Đồng Tháp).
            </p>
            <div class="d-flex justify-content-center gap-2 flex-wrap mb-4">
                <a class="btn btn-primary px-4 py-2" href="Login.aspx">Đăng nhập ngay →</a>
                <a class="btn btn-secondary px-4 py-2" href="Register.aspx">Tạo tài khoản mới</a>
            </div>

            <div class="row g-3 text-start mt-2">
                <div class="col-md-4">
                    <div class="card h-100">
                        <h5 class="fw-bold mb-2" style="color:var(--primary);">💬 Nhắn tin SignalR Realtime</h5>
                        <p class="small mb-0" style="color:var(--muted-foreground);">
                            Trò chuyện 1-1 và nhóm tức thì qua WebSocket, gửi ảnh/tệp đính kèm, thả cảm xúc emoji, tìm kiếm &amp; thu hồi tin nhắn.
                        </p>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="card h-100">
                        <h5 class="fw-bold mb-2" style="color:var(--primary);">👥 Bạn bè &amp; Hồ sơ cá nhân</h5>
                        <p class="small mb-0" style="color:var(--muted-foreground);">
                            Tìm kiếm người dùng, gửi/chấp nhận lời mời kết bạn, cập nhật ảnh đại diện, đổi mật khẩu với ASP.NET Validation Controls.
                        </p>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="card h-100">
                        <h5 class="fw-bold mb-2" style="color:var(--primary);">🛡️ Quản trị hệ thống Admin</h5>
                        <p class="small mb-0" style="color:var(--muted-foreground);">
                            Thống kê KPI, xem nhật ký hoạt động, quản lý tài khoản (khóa/mở khóa/đổi quyền), quản lý phòng nhóm &amp; xử lý báo cáo vi phạm.
                        </p>
                    </div>
                </div>
            </div>
        </div>
    </div>
</asp:Content>
