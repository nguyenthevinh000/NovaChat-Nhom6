<%@ Page Title="Báo cáo Vi phạm" Language="C#" MasterPageFile="~/Admin.Master" AutoEventWireup="true" CodeBehind="ManageReports.aspx.cs" Inherits="NovaChat.Admin.ManageReportsPage" %>
<%@ Register Src="~/Controls/ucAlert.ascx" TagPrefix="uc" TagName="Alert" %>
<asp:Content ID="Content1" ContentPlaceHolderID="AdminContent" runat="server">
    <div class="admin-header">
        <div>
            <h1><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M4 15s1-1 4-1 5 2 8 2 4-1 4-1V3s-1 1-4 1-5-2-8-2-4 1-4 1z"/><line x1="4" y1="22" x2="4" y2="15"/></svg><span>Quản lý Báo cáo Vi phạm</span></h1>
            <div class="text-muted" style="font-size:13.5px;">Lọc theo trạng thái và xử lý báo cáo: Duyệt, Bỏ qua hoặc Khóa ngay tài khoản vi phạm</div>
        </div>
    </div>

    <uc:Alert ID="ucAlert" runat="server" />

    <div class="card">
        <div class="filter-bar">
            <div class="filter-item" style="max-width:240px;">
                <label class="form-label" for="<%= ddlStatus.ClientID %>">Trạng thái báo cáo</label>
                <asp:DropDownList ID="ddlStatus" runat="server" CssClass="form-control" AutoPostBack="true" OnSelectedIndexChanged="ddlStatus_SelectedIndexChanged">
                    <asp:ListItem Text="-- Tất cả trạng thái --" Value="" />
                    <asp:ListItem Text="Chờ xử lý (Pending)" Value="Pending" />
                    <asp:ListItem Text="Đã duyệt (Reviewed)" Value="Reviewed" />
                    <asp:ListItem Text="Đã bỏ qua (Dismissed)" Value="Dismissed" />
                </asp:DropDownList>
            </div>
            <div class="filter-item">
                <label class="form-label" for="<%= txtAdminNote.ClientID %>">Ghi chú xử lý của Admin (tùy chọn)</label>
                <asp:TextBox ID="txtAdminNote" runat="server" CssClass="form-control" MaxLength="300" placeholder="Nhập ghi chú áp dụng khi bấm Duyệt / Bỏ qua / Khóa TK..." />
            </div>
            <div class="filter-actions">
                <asp:Button ID="btnFilter" runat="server" Text="Lọc" CssClass="btn" OnClick="btnFilter_Click" />
                <asp:Button ID="btnReset" runat="server" Text="Đặt lại" CssClass="btn btn-secondary" OnClick="btnReset_Click" />
            </div>
        </div>

        <div class="table-responsive">
            <asp:GridView ID="gvReports" runat="server"
                AutoGenerateColumns="false"
                DataKeyNames="ReportId"
                AllowPaging="true"
                PageSize="5"
                CssClass="grid-table table table-hover align-middle mb-0"
                GridLines="None"
                PagerStyle-CssClass="grid-pager"
                PagerSettings-Mode="NumericFirstLast"
                PagerSettings-FirstPageText="&laquo;"
                PagerSettings-LastPageText="&raquo;"
                EmptyDataText="Không có báo cáo vi phạm nào phù hợp."
                OnRowCommand="gvReports_RowCommand"
                OnPageIndexChanging="gvReports_PageIndexChanging">
                <Columns>
                    <asp:BoundField DataField="ReportId" HeaderText="#" ItemStyle-Width="55px" />
                    <asp:BoundField DataField="ReporterName" HeaderText="Người báo cáo" HtmlEncode="true" />
                    <asp:BoundField DataField="ReportedUserName" HeaderText="Tài khoản bị báo cáo" HtmlEncode="true" />
                    <asp:BoundField DataField="Reason" HeaderText="Lý do vi phạm" HtmlEncode="true" />
                    <asp:TemplateField HeaderText="Trạng thái" ItemStyle-Width="115px">
                        <ItemTemplate>
                            <span class='<%# GetStatusBadgeClass(Convert.ToString(Eval("Status"))) %>'>
                                <%# Server.HtmlEncode(Convert.ToString(Eval("Status"))) %>
                            </span>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:BoundField DataField="AdminNote" HeaderText="Ghi chú Admin" HtmlEncode="true" />
                    <asp:BoundField DataField="CreatedAt" HeaderText="Thời gian" DataFormatString="{0:dd/MM/yyyy HH:mm}" ItemStyle-Width="140px" />
                    <asp:TemplateField HeaderText="Xử lý" ItemStyle-Width="255px">
                        <ItemTemplate>
                            <div class="d-flex flex-wrap gap-1">
                                <asp:LinkButton ID="btnApprove" runat="server"
                                    CommandName="Approve"
                                    CommandArgument='<%# Eval("ReportId") %>'
                                    CssClass="btn btn-success btn-sm">
                                    <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" style="vertical-align:-2px;margin-right:3px;"><polyline points="20 6 9 17 4 12"/></svg>Duyệt
                                </asp:LinkButton>
                                <asp:LinkButton ID="btnDismiss" runat="server"
                                    CommandName="Dismiss"
                                    CommandArgument='<%# Eval("ReportId") %>'
                                    CssClass="btn btn-secondary btn-sm">
                                    <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" style="vertical-align:-2px;margin-right:3px;"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg>Bỏ qua
                                </asp:LinkButton>
                                <asp:LinkButton ID="btnLockUser" runat="server"
                                    CommandName="LockUser"
                                    CommandArgument='<%# Eval("ReportId") %>'
                                    Visible='<%# Eval("ReportedUserId") != null %>'
                                    CssClass="btn btn-danger btn-sm"
                                    OnClientClick="return confirm('Xác nhận KHÓA NGAY tài khoản bị báo cáo và đánh dấu báo cáo là Reviewed?');">
                                    <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" style="vertical-align:-2px;margin-right:3px;"><rect x="3" y="11" width="18" height="11" rx="2" ry="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/></svg>Khóa TK
                                </asp:LinkButton>
                            </div>
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>
        <div class="d-flex flex-wrap justify-content-between align-items-center mt-3 pt-2 border-top small text-muted gap-2">
            <asp:Literal ID="litPagingInfo" runat="server" />
            <div class="d-flex align-items-center gap-2">
                <span>Hiển thị:</span>
                <asp:DropDownList ID="ddlPageSize" runat="server" CssClass="form-select form-select-sm" style="width:auto;" AutoPostBack="true" OnSelectedIndexChanged="ddlPageSize_SelectedIndexChanged">
                    <asp:ListItem Text="5 / trang" Value="5" Selected="True" />
                    <asp:ListItem Text="10 / trang" Value="10" />
                    <asp:ListItem Text="20 / trang" Value="20" />
                </asp:DropDownList>
            </div>
        </div>
    </div>
</asp:Content>
