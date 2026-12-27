<%@ Page Title="Quản lý Phòng nhóm" Language="C#" MasterPageFile="~/Admin.Master" AutoEventWireup="true" CodeBehind="ManageGroups.aspx.cs" Inherits="NovaChat.Admin.ManageGroupsPage" %>
<asp:Content ID="Content1" ContentPlaceHolderID="AdminContent" runat="server">
    <div class="card">
        <h1 style="color:var(--primary);">💬 Quản lý Phòng nhóm (Admin/ManageGroups.aspx)</h1>
        <div class="todo-box">
            <strong>Phụ trách: Trần Hữu Lợi (0024417924)</strong>
            <ul style="margin:8px 0 0 20px;">
                <li>Hiển thị danh sách phòng chat nhóm kèm số thành viên, số tin nhắn, người tạo qua <code>AdminDAL.GetAllGroups</code>.</li>
                <li>Chức năng tìm kiếm và Giải tán nhóm (có hộp thoại xác nhận).</li>
            </ul>
        </div>
    </div>
</asp:Content>
