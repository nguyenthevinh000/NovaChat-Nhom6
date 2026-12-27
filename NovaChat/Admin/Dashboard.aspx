<%@ Page Title="Tổng quan Quản trị" Language="C#" MasterPageFile="~/Admin.Master" AutoEventWireup="true" CodeBehind="Dashboard.aspx.cs" Inherits="NovaChat.Admin.DashboardPage" %>
<asp:Content ID="Content1" ContentPlaceHolderID="AdminContent" runat="server">
    <div class="card">
        <h1 style="color:var(--primary);">📊 Tổng quan Quản trị (Admin/Dashboard.aspx)</h1>
        <div class="todo-box">
            <strong>Phụ trách: Trần Hữu Lợi (0024417924)</strong>
            <ul style="margin:8px 0 0 20px;">
                <li>Hiển thị 5 thẻ thống kê KPI từ <code>AdminDAL.GetDashboardStats()</code>.</li>
                <li>Hiển thị bảng nhật ký hoạt động gần đây (<code>ActivityLogs</code>) bằng <code>asp:GridView</code>.</li>
                <li>Xem hướng dẫn chi tiết tại <code>PhanCong/03_TranHuuLoi_0024417924.md</code>.</li>
            </ul>
        </div>
    </div>
</asp:Content>
