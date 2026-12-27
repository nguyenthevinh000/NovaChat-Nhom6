<%@ Page Title="Tổng quan Quản trị" Language="C#" MasterPageFile="~/Admin.Master" AutoEventWireup="true" CodeBehind="Dashboard.aspx.cs" Inherits="NovaChat.Admin.DashboardPage" %>
<asp:Content ID="Content1" ContentPlaceHolderID="AdminContent" runat="server">
    <div class="admin-header">
        <div>
            <h1>📊 Tổng quan hệ thống NovaChat</h1>
            <div class="text-muted" style="font-size:13.5px;">Theo dõi chỉ số KPI và nhật ký hoạt động gần đây</div>
        </div>
        <asp:Button ID="btnRefresh" runat="server" Text="🔄 Làm mới dữ liệu" CssClass="btn btn-secondary btn-sm" OnClick="btnRefresh_Click" />
    </div>

    <div class="kpi-grid">
        <div class="kpi-card">
            <div class="kpi-label">👤 Tổng người dùng</div>
            <div class="kpi-value"><asp:Literal ID="litTotalUsers" runat="server" Text="0" /></div>
        </div>
        <div class="kpi-card kpi-success">
            <div class="kpi-label">🟢 Đang trực tuyến</div>
            <div class="kpi-value"><asp:Literal ID="litOnlineUsers" runat="server" Text="0" /></div>
        </div>
        <div class="kpi-card kpi-info">
            <div class="kpi-label">💬 Tổng tin nhắn</div>
            <div class="kpi-value"><asp:Literal ID="litTotalMessages" runat="server" Text="0" /></div>
        </div>
        <div class="kpi-card kpi-warning">
            <div class="kpi-label">👥 Tổng phòng nhóm</div>
            <div class="kpi-value"><asp:Literal ID="litTotalGroups" runat="server" Text="0" /></div>
        </div>
        <div class="kpi-card kpi-danger">
            <div class="kpi-label">🚩 Báo cáo chờ xử lý</div>
            <div class="kpi-value"><asp:Literal ID="litPendingReports" runat="server" Text="0" /></div>
        </div>
    </div>

    <div class="card">
        <div class="d-flex flex-wrap justify-content-between align-items-center mb-3 gap-2">
            <h2 style="font-size:17px;font-weight:700;margin:0;color:var(--foreground);">🕒 Nhật ký hoạt động gần đây</h2>
            <div class="d-flex gap-2">
                <a class="btn btn-secondary btn-sm" href="<%: ResolveUrl("~/Admin/ManageUsers.aspx") %>">Quản lý User</a>
                <a class="btn btn-secondary btn-sm" href="<%: ResolveUrl("~/Admin/ManageGroups.aspx") %>">Quản lý Nhóm</a>
                <a class="btn btn-sm" href="<%: ResolveUrl("~/Admin/ManageReports.aspx") %>">Xử lý Báo cáo</a>
            </div>
        </div>

        <div class="table-responsive">
            <asp:GridView ID="gvLogs" runat="server"
                AutoGenerateColumns="false"
                CssClass="grid-table table table-hover align-middle mb-0"
                GridLines="None"
                EmptyDataText="Chưa có nhật ký hoạt động nào.">
                <Columns>
                    <asp:BoundField DataField="LogId" HeaderText="#" ItemStyle-Width="60px" />
                    <asp:TemplateField HeaderText="Người thực hiện">
                        <ItemTemplate>
                            <strong><%# Server.HtmlEncode(Convert.ToString(Eval("FullName"))) %></strong>
                            <div class="text-muted" style="font-size:12px;">@<%# Server.HtmlEncode(Convert.ToString(Eval("Username"))) %></div>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Hành động">
                        <ItemTemplate>
                            <span class="badge badge-primary"><%# Server.HtmlEncode(Convert.ToString(Eval("Action"))) %></span>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:BoundField DataField="Details" HeaderText="Chi tiết" HtmlEncode="true" />
                    <asp:BoundField DataField="IpAddress" HeaderText="Địa chỉ IP" ItemStyle-Width="130px" HtmlEncode="true" />
                    <asp:BoundField DataField="CreatedAt" HeaderText="Thời gian" DataFormatString="{0:dd/MM/yyyy HH:mm:ss}" ItemStyle-Width="165px" />
                </Columns>
            </asp:GridView>
        </div>
    </div>
</asp:Content>
