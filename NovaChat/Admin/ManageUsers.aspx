<%@ Page Title="Quản lý Người dùng" Language="C#" MasterPageFile="~/Admin.Master" AutoEventWireup="true" CodeBehind="ManageUsers.aspx.cs" Inherits="NovaChat.Admin.ManageUsersPage" %>
<%@ Register Src="~/Controls/ucAlert.ascx" TagPrefix="uc" TagName="Alert" %>
<asp:Content ID="Content1" ContentPlaceHolderID="AdminContent" runat="server">
    <div class="admin-header">
        <div>
            <h1><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/></svg><span>Quản lý Người dùng</span></h1>
            <div class="text-muted" style="font-size:13.5px;">Tìm kiếm, lọc vai trò/trạng thái, khóa/mở khóa tài khoản và phân quyền</div>
        </div>
    </div>

    <uc:Alert ID="ucAlert" runat="server" />

    <div class="card">
        <div class="filter-bar">
            <div class="filter-item">
                <label class="form-label" for="<%= txtSearch.ClientID %>">Từ khóa tìm kiếm</label>
                <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control" placeholder="Username, họ tên, email..." />
            </div>
            <div class="filter-item" style="max-width:200px;">
                <label class="form-label" for="<%= ddlRole.ClientID %>">Vai trò</label>
                <asp:DropDownList ID="ddlRole" runat="server" CssClass="form-control">
                    <asp:ListItem Text="-- Tất cả vai trò --" Value="" />
                    <asp:ListItem Text="Người dùng (User)" Value="User" />
                    <asp:ListItem Text="Quản trị viên (Admin)" Value="Admin" />
                </asp:DropDownList>
            </div>
            <div class="filter-item" style="max-width:200px;">
                <label class="form-label" for="<%= ddlStatus.ClientID %>">Trạng thái</label>
                <asp:DropDownList ID="ddlStatus" runat="server" CssClass="form-control">
                    <asp:ListItem Text="-- Tất cả trạng thái --" Value="" />
                    <asp:ListItem Text="Đang hoạt động (Active)" Value="Active" />
                    <asp:ListItem Text="Đã khóa (Locked)" Value="Locked" />
                </asp:DropDownList>
            </div>
            <div class="filter-actions">
                <asp:Button ID="btnFilter" runat="server" Text="Lọc" CssClass="btn" OnClick="btnFilter_Click" />
                <asp:Button ID="btnReset" runat="server" Text="Đặt lại" CssClass="btn btn-secondary" OnClick="btnReset_Click" />
            </div>
        </div>

        <div class="table-responsive">
            <asp:GridView ID="gvUsers" runat="server"
                AutoGenerateColumns="false"
                DataKeyNames="UserId"
                AllowPaging="true"
                PageSize="5"
                CssClass="grid-table table table-hover align-middle mb-0"
                GridLines="None"
                PagerStyle-CssClass="grid-pager"
                PagerSettings-Mode="NumericFirstLast"
                PagerSettings-FirstPageText="&laquo;"
                PagerSettings-LastPageText="&raquo;"
                EmptyDataText="Không tìm thấy người dùng nào phù hợp."
                OnRowCommand="gvUsers_RowCommand"
                OnPageIndexChanging="gvUsers_PageIndexChanging">
                <Columns>
                    <asp:BoundField DataField="UserId" HeaderText="ID" ItemStyle-Width="55px" />
                    <asp:TemplateField HeaderText="Tài khoản">
                        <ItemTemplate>
                            <span class='<%# Convert.ToBoolean(Eval("IsOnline")) ? "status-dot online" : "status-dot offline" %>'
                                  title='<%# Convert.ToBoolean(Eval("IsOnline")) ? "Đang trực tuyến" : "Ngoại tuyến" %>'></span>
                            <strong><%# Server.HtmlEncode(Convert.ToString(Eval("Username"))) %></strong>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:BoundField DataField="FullName" HeaderText="Họ và tên" HtmlEncode="true" />
                    <asp:BoundField DataField="Email" HeaderText="Email" HtmlEncode="true" />
                    <asp:TemplateField HeaderText="Vai trò" ItemStyle-Width="105px">
                        <ItemTemplate>
                            <span class='<%# Convert.ToString(Eval("Role")) == "Admin" ? "badge badge-primary" : "badge badge-warning" %>'>
                                <%# Server.HtmlEncode(Convert.ToString(Eval("Role"))) %>
                            </span>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Trạng thái" ItemStyle-Width="110px">
                        <ItemTemplate>
                            <span class='<%# Convert.ToString(Eval("Status")) == "Active" ? "badge badge-success" : "badge badge-danger" %>'>
                                <%# Convert.ToString(Eval("Status")) == "Active" ? "Active" : "Locked" %>
                            </span>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:BoundField DataField="CreatedAt" HeaderText="Ngày tạo" DataFormatString="{0:dd/MM/yyyy}" ItemStyle-Width="105px" />
                    <asp:TemplateField HeaderText="Thao tác" ItemStyle-Width="210px">
                        <ItemTemplate>
                            <div class="d-flex flex-wrap gap-1">
                                <asp:LinkButton ID="btnToggleLock" runat="server"
                                    CommandName="ToggleLock"
                                    CommandArgument='<%# Eval("UserId") %>'
                                    Visible='<%# !IsCurrentAdmin(Eval("UserId")) %>'
                                    CssClass='<%# Convert.ToString(Eval("Status")) == "Active" ? "btn btn-danger btn-sm" : "btn btn-success btn-sm" %>'
                                    OnClientClick='<%# Convert.ToString(Eval("Status")) == "Active" ? "return confirm(\"Bạn có chắc chắn muốn KHÓA tài khoản này?\");" : "return confirm(\"Bạn có chắc chắn muốn MỞ KHÓA tài khoản này?\");" %>'>
                                    <%# Convert.ToString(Eval("Status")) == "Active" ? "<svg width='13' height='13' viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-width='2' stroke-linecap='round' stroke-linejoin='round' style='vertical-align:-2px;margin-right:3px;'><rect x='3' y='11' width='18' height='11' rx='2' ry='2'/><path d='M7 11V7a5 5 0 0 1 10 0v4'/></svg>Khóa" : "<svg width='13' height='13' viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-width='2' stroke-linecap='round' stroke-linejoin='round' style='vertical-align:-2px;margin-right:3px;'><rect x='3' y='11' width='18' height='11' rx='2' ry='2'/><path d='M7 11V7a5 5 0 0 1 9.9-1'/></svg>Mở khóa" %>
                                </asp:LinkButton>
                                <asp:LinkButton ID="btnToggleRole" runat="server"
                                    CommandName="ToggleRole"
                                    CommandArgument='<%# Eval("UserId") %>'
                                    Visible='<%# !IsCurrentAdmin(Eval("UserId")) %>'
                                    CssClass="btn btn-secondary btn-sm"
                                    OnClientClick="return confirm('Xác nhận thay đổi vai trò (User/Admin) cho tài khoản này?');">
                                    <%# Convert.ToString(Eval("Role")) == "Admin" ? "Hạ User" : "Lên Admin" %>
                                </asp:LinkButton>
                                <asp:Label ID="lblSelf" runat="server"
                                    Visible='<%# IsCurrentAdmin(Eval("UserId")) %>'
                                    CssClass="badge badge-primary"
                                    Text="Tài khoản của bạn" />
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
