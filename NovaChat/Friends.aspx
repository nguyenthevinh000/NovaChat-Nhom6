<%@ Page Title="Bạn bè" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Friends.aspx.cs" Inherits="NovaChat.FriendsPage" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container">
        <div class="card">
            <h1 style="color:var(--primary);">👥 Quản lý Bạn bè (Friends.aspx)</h1>
            <div class="todo-box">
                <strong>Phụ trách: Nguyễn Thị Ngọc Thanh (0024417865)</strong>
                <ul style="margin:8px 0 0 20px;">
                    <li>Dùng <code>asp:MultiView</code> + 3 <code>asp:Repeater</code> cho: Danh sách bạn bè, Lời mời kết bạn, Tìm người dùng mới.</li>
                    <li>Xử lý <code>ItemCommand</code>: Gửi lời mời, Chấp nhận, Từ chối, Hủy kết bạn, Nhắn tin ngay.</li>
                </ul>
            </div>
        </div>
    </div>
</asp:Content>
