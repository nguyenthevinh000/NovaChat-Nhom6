<%@ Page Title="Báo cáo Vi phạm" Language="C#" MasterPageFile="~/Admin.Master" AutoEventWireup="true" CodeBehind="ManageReports.aspx.cs" Inherits="NovaChat.Admin.ManageReportsPage" %>
<%@ Register Src="~/Controls/ucAlert.ascx" TagPrefix="uc" TagName="Alert" %>
<asp:Content ID="Content1" ContentPlaceHolderID="AdminContent" runat="server">
    <div class="admin-header">
        <div>
            <h1>🚩 Quản lý Báo cáo Vi phạm</h1>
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
                <asp:Button ID="btnFilter" runat="server" Text="🔍 Lọc" CssClass="btn" OnClick="btnFilter_Click" />
                <asp:Button ID="btnReset" runat="server" Text="Đặt lại" CssClass="btn btn-secondary" OnClick="btnReset_Click" />
            </div>
        </div>

        <div class="table-responsive">
            <asp:GridView ID="gvReports" runat="server"
                AutoGenerateColumns="false"
                DataKeyNames="ReportId"
                AllowPaging="true"
                PageSize="10"
                CssClass="grid-table table table-hover align-middle mb-0"
                GridLines="None"
                PagerStyle-CssClass="grid-pager"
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
                                    ✔️ Duyệt
                                </asp:LinkButton>
                                <asp:LinkButton ID="btnDismiss" runat="server"
                                    CommandName="Dismiss"
                                    CommandArgument='<%# Eval("ReportId") %>'
                                    CssClass="btn btn-secondary btn-sm">
                                    ✖️ Bỏ qua
                                </asp:LinkButton>
                                <asp:LinkButton ID="btnLockUser" runat="server"
                                    CommandName="LockUser"
                                    CommandArgument='<%# Eval("ReportId") %>'
                                    Visible='<%# Eval("ReportedUserId") != null %>'
                                    CssClass="btn btn-danger btn-sm"
                                    OnClientClick="return confirm('Xác nhận KHÓA NGAY tài khoản bị báo cáo và đánh dấu báo cáo là Reviewed?');">
                                    🔒 Khóa TK
                                </asp:LinkButton>
                            </div>
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>
    </div>
</asp:Content>
