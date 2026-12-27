<%@ Page Title="Trò chuyện" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Chat.aspx.cs" Inherits="NovaChat.ChatPage" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container">
        <div class="card">
            <h1 style="color:var(--primary);">💬 Module Trò chuyện Trực tuyến (Chat.aspx)</h1>
            <div class="todo-box">
                <strong>Phụ trách: Nguyễn Thế Vinh (0024417794 — Nhóm trưởng)</strong>
                <ul style="margin:8px 0 0 20px;">
                    <li>Xây dựng giao diện 3 cột: Danh sách cuộc trò chuyện | Khung tin nhắn | Danh sách thành viên.</li>
                    <li>Tạo modal Tạo nhóm mới bằng <code>asp:CheckBoxList</code> + <code>ChatDAL.CreateGroupConversation</code>.</li>
                    <li>Kết nối AJAX Fetch polling đến <code>Handlers/ChatHandler.ashx</code> (gửi tin, gửi ảnh/file, emoji, thu hồi, tìm kiếm).</li>
                    <li>Xem hướng dẫn chi tiết tại <code>PhanCong/01_NguyenTheVinh_0024417794.md</code>.</li>
                </ul>
            </div>
        </div>
    </div>
</asp:Content>
