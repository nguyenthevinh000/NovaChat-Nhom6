<%@ Page Title="Đăng ký" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Register.aspx.cs" Inherits="NovaChat.RegisterPage" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container" style="max-width:560px;">
        <div class="card">
            <h1 style="color:var(--primary);">📝 Đăng ký tài khoản (Register.aspx)</h1>
            <div class="todo-box">
                <strong>Phụ trách: Nguyễn Thị Ngọc Thanh (0024417865)</strong>
                <ul style="margin:8px 0 0 20px;">
                    <li>Áp dụng đủ 5 Validation Controls: <code>RequiredFieldValidator</code>, <code>RegularExpressionValidator</code>, <code>CompareValidator</code>, <code>CustomValidator</code> (kiểm tra trùng Username/Email), <code>ValidationSummary</code>.</li>
                    <li>Băm mật khẩu bằng <code>SecurityHelper.HashPassword</code> và lưu qua <code>UserDAL.Register</code>.</li>
                </ul>
            </div>
        </div>
    </div>
</asp:Content>
