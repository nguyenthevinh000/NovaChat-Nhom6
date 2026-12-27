<%@ Page Title="Báo cáo Vi phạm" Language="C#" MasterPageFile="~/Admin.Master" AutoEventWireup="true" CodeBehind="ManageReports.aspx.cs" Inherits="NovaChat.Admin.ManageReportsPage" %>
<asp:Content ID="Content1" ContentPlaceHolderID="AdminContent" runat="server">
    <div class="card">
        <h1 style="color:var(--primary);">🚩 Quản lý Báo cáo Vi phạm (Admin/ManageReports.aspx)</h1>
        <div class="todo-box">
            <strong>Phụ trách: Trần Hữu Lợi (0024417924)</strong>
            <ul style="margin:8px 0 0 20px;">
                <li>Lọc báo cáo theo trạng thái (<code>Pending</code> / <code>Reviewed</code> / <code>Dismissed</code>).</li>
                <li><code>GridView</code> xử lý: Duyệt báo cáo, Bỏ qua, hoặc Khóa ngay tài khoản bị báo cáo.</li>
            </ul>
        </div>
    </div>
</asp:Content>
