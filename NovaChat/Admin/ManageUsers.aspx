<%@ Page Title="Quản lý Người dùng" Language="C#" MasterPageFile="~/Admin.Master" AutoEventWireup="true" CodeBehind="ManageUsers.aspx.cs" Inherits="NovaChat.Admin.ManageUsersPage" %>
<asp:Content ID="Content1" ContentPlaceHolderID="AdminContent" runat="server">
    <div class="card">
        <h1 style="color:var(--primary);">👤 Quản lý Người dùng (Admin/ManageUsers.aspx)</h1>
        <div class="todo-box">
            <strong>Phụ trách: Trần Hữu Lợi (0024417924)</strong>
            <ul style="margin:8px 0 0 20px;">
                <li>Bộ lọc tìm kiếm theo từ khóa + <code>DropDownList</code> vai trò (User/Admin) và trạng thái (Active/Locked).</li>
                <li><code>asp:GridView</code> kèm <code>RowCommand</code>: Khóa/Mở khóa tài khoản, Đổi phân quyền, Ghi nhận <code>ActivityLogs</code>.</li>
            </ul>
        </div>
    </div>
</asp:Content>
