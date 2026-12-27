<%@ Page Title="Hồ sơ cá nhân" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Profile.aspx.cs" Inherits="NovaChat.ProfilePage" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container">
        <div class="card">
            <h1 style="color:var(--primary);">👤 Hồ sơ cá nhân (Profile.aspx)</h1>
            <div class="todo-box">
                <strong>Phụ trách: Nguyễn Thị Ngọc Thanh (0024417865)</strong>
                <ul style="margin:8px 0 0 20px;">
                    <li>Form cập nhật Họ tên, Email, SĐT, Bio và upload ảnh đại diện bằng <code>asp:FileUpload</code>.</li>
                    <li>Form đổi mật khẩu với <code>ValidationGroup</code> riêng và <code>CompareValidator</code>.</li>
                </ul>
            </div>
        </div>
    </div>
</asp:Content>
