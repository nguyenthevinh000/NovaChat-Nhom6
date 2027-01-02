<%@ Page Title="Tổng quan Quản trị" Language="C#" MasterPageFile="~/Admin.Master" AutoEventWireup="true" CodeBehind="Dashboard.aspx.cs" Inherits="NovaChat.Admin.DashboardPage" %>
<asp:Content ID="Content1" ContentPlaceHolderID="AdminContent" runat="server">
    <div class="admin-header">
        <div>
            <h1><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="18" y1="20" x2="18" y2="10"/><line x1="12" y1="20" x2="12" y2="4"/><line x1="6" y1="20" x2="6" y2="14"/></svg><span>Tổng quan hệ thống NovaChat</span></h1>
            <div class="text-muted" style="font-size:13.5px;">Theo dõi chỉ số KPI và nhật ký hoạt động gần đây</div>
        </div>
        <asp:Button ID="btnRefresh" runat="server" Text="Làm mới dữ liệu" CssClass="btn btn-secondary btn-sm" OnClick="btnRefresh_Click" />
    </div>

    <div class="kpi-grid">
        <div class="kpi-card">
            <div class="kpi-label"><svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/></svg><span>Tổng người dùng</span></div>
            <div class="kpi-value"><asp:Literal ID="litTotalUsers" runat="server" Text="0" /></div>
        </div>
        <div class="kpi-card kpi-success">
            <div class="kpi-label"><span class="status-dot online" style="margin-right:0;"></span><span>Đang trực tuyến</span></div>
            <div class="kpi-value"><asp:Literal ID="litOnlineUsers" runat="server" Text="0" /></div>
        </div>
        <div class="kpi-card kpi-info">
            <div class="kpi-label"><svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"/></svg><span>Tổng tin nhắn</span></div>
            <div class="kpi-value"><asp:Literal ID="litTotalMessages" runat="server" Text="0" /></div>
        </div>
        <div class="kpi-card kpi-warning">
            <div class="kpi-label"><svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/></svg><span>Tổng phòng nhóm</span></div>
            <div class="kpi-value"><asp:Literal ID="litTotalGroups" runat="server" Text="0" /></div>
        </div>
        <div class="kpi-card kpi-danger">
            <div class="kpi-label"><svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M4 15s1-1 4-1 5 2 8 2 4-1 4-1V3s-1 1-4 1-5-2-8-2-4 1-4 1z"/><line x1="4" y1="22" x2="4" y2="15"/></svg><span>Báo cáo chờ xử lý</span></div>
            <div class="kpi-value"><asp:Literal ID="litPendingReports" runat="server" Text="0" /></div>
        </div>
    </div>

    <div class="card">
        <div class="d-flex flex-wrap justify-content-between align-items-center mb-3 gap-2">
            <h2 style="font-size:17px;font-weight:700;margin:0;color:var(--foreground);display:inline-flex;align-items:center;gap:7px;"><svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg><span>Nhật ký hoạt động gần đây</span></h2>
            <div class="d-flex gap-2">
                <a class="btn btn-secondary btn-sm" href="<%: ResolveUrl("~/Admin/ManageUsers.aspx") %>">Quản lý User</a>
                <a class="btn btn-secondary btn-sm" href="<%: ResolveUrl("~/Admin/ManageGroups.aspx") %>">Quản lý Nhóm</a>
                <a class="btn btn-sm" href="<%: ResolveUrl("~/Admin/ManageReports.aspx") %>">Xử lý Báo cáo</a>
            </div>
        </div>

        <div class="table-responsive">
            <asp:GridView ID="gvLogs" runat="server"
                AutoGenerateColumns="false"
                AllowPaging="true"
                PageSize="8"
                PagerStyle-CssClass="grid-pager"
                PagerSettings-Mode="NumericFirstLast"
                PagerSettings-FirstPageText="&laquo;"
                PagerSettings-LastPageText="&raquo;"
                CssClass="grid-table table table-hover align-middle mb-0"
                GridLines="None"
                EmptyDataText="Chưa có nhật ký hoạt động nào."
                OnPageIndexChanging="gvLogs_PageIndexChanging">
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
        <div class="d-flex flex-wrap justify-content-between align-items-center mt-3 pt-2 border-top small text-muted gap-2">
            <asp:Literal ID="litLogPagingInfo" runat="server" />
            <div class="d-flex align-items-center gap-2">
                <span>Hiển thị:</span>
                <asp:DropDownList ID="ddlLogPageSize" runat="server" CssClass="form-select form-select-sm" style="width:auto;" AutoPostBack="true" OnSelectedIndexChanged="ddlLogPageSize_SelectedIndexChanged">
                    <asp:ListItem Text="5 / trang" Value="5" />
                    <asp:ListItem Text="8 / trang" Value="8" Selected="True" />
                    <asp:ListItem Text="15 / trang" Value="15" />
                    <asp:ListItem Text="30 / trang" Value="30" />
                </asp:DropDownList>
            </div>
        </div>
    </div>
</asp:Content>
