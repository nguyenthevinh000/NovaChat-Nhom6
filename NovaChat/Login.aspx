<%@ Page Title="Đăng nhập" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="NovaChat.LoginPage" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container" style="max-width:520px;">
        <div class="card">
            <h1 style="color:var(--primary);">🔑 Đăng nhập (Login.aspx)</h1>
            <div class="todo-box">
                <strong>Phụ trách: Nguyễn Thị Ngọc Thanh (0024417865)</strong>
                <ul style="margin:8px 0 0 20px;">
                    <li>Tạo form Username/Email + Password kèm <code>RequiredFieldValidator</code> và <code>ValidationSummary</code>.</li>
                    <li>Gọi <code>UserDAL.Authenticate</code> + kiểm tra trạng thái <code>Locked</code> + <code>SessionHelper.SignIn</code>.</li>
                    <li>Xem hướng dẫn chi tiết tại <code>PhanCong/02_NguyenThiNgocThanh_0024417865.md</code>.</li>
                </ul>
            </div>
        </div>
    </div>
</asp:Content>
