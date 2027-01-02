<%@ Page Title="Quản lý Phòng nhóm" Language="C#" MasterPageFile="~/Admin.Master" AutoEventWireup="true" CodeBehind="ManageGroups.aspx.cs" Inherits="NovaChat.Admin.ManageGroupsPage" %>
<%@ Register Src="~/Controls/ucAlert.ascx" TagPrefix="uc" TagName="Alert" %>
<asp:Content ID="Content1" ContentPlaceHolderID="AdminContent" runat="server">
    <div class="admin-header">
        <div>
            <h1><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"/></svg><span>Quản lý Phòng nhóm</span></h1>
            <div class="text-muted" style="font-size:13.5px;">Xem danh sách phòng chat nhóm, số thành viên, số tin nhắn và giải tán nhóm vi phạm</div>
        </div>
    </div>

    <uc:Alert ID="ucAlert" runat="server" />

    <div class="card">
        <div class="filter-bar">
            <div class="filter-item">
                <label class="form-label" for="<%= txtSearch.ClientID %>">Tìm kiếm phòng nhóm</label>
                <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control" placeholder="Nhập tên nhóm hoặc người tạo..." />
            </div>
            <div class="filter-actions">
                <asp:Button ID="btnSearch" runat="server" Text="Tìm kiếm" CssClass="btn" OnClick="btnSearch_Click" />
                <asp:Button ID="btnReset" runat="server" Text="Đặt lại" CssClass="btn btn-secondary" OnClick="btnReset_Click" />
            </div>
        </div>

        <div class="table-responsive">
            <asp:GridView ID="gvGroups" runat="server"
                AutoGenerateColumns="false"
                DataKeyNames="ConversationId"
                AllowPaging="true"
                PageSize="5"
                CssClass="grid-table table table-hover align-middle mb-0"
                GridLines="None"
                PagerStyle-CssClass="grid-pager"
                PagerSettings-Mode="NumericFirstLast"
                PagerSettings-FirstPageText="&laquo;"
                PagerSettings-LastPageText="&raquo;"
                EmptyDataText="Hiện chưa có phòng chat nhóm nào."
                OnRowCommand="gvGroups_RowCommand"
                OnPageIndexChanging="gvGroups_PageIndexChanging">
                <Columns>
                    <asp:BoundField DataField="ConversationId" HeaderText="ID" ItemStyle-Width="60px" />
                    <asp:BoundField DataField="Title" HeaderText="Tên phòng nhóm" HtmlEncode="true" />
                    <asp:BoundField DataField="CreatorName" HeaderText="Người tạo" HtmlEncode="true" />
                    <asp:TemplateField HeaderText="Thành viên" ItemStyle-Width="115px">
                        <ItemTemplate>
                            <span class="badge badge-primary"><%# Eval("MemberCount") %> thành viên</span>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Tin nhắn" ItemStyle-Width="115px">
                        <ItemTemplate>
                            <span class="badge badge-success"><%# Eval("MessageCount") %> tin nhắn</span>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:BoundField DataField="CreatedAt" HeaderText="Ngày tạo" DataFormatString="{0:dd/MM/yyyy HH:mm}" ItemStyle-Width="150px" />
                    <asp:TemplateField HeaderText="Thao tác" ItemStyle-Width="150px">
                        <ItemTemplate>
                            <asp:LinkButton ID="btnDeleteGroup" runat="server"
                                CommandName="DeleteGroup"
                                CommandArgument='<%# Eval("ConversationId") %>'
                                CssClass="btn btn-danger btn-sm"
                                OnClientClick="return confirm('Bạn có chắc chắn muốn giải tán nhóm này? Toàn bộ thành viên và tin nhắn trong nhóm sẽ bị xóa vĩnh viễn!');">
                                <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" style="vertical-align:-2px;margin-right:4px;"><polyline points="3 6 5 6 21 6"/><path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"/></svg>Giải tán nhóm
                            </asp:LinkButton>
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
