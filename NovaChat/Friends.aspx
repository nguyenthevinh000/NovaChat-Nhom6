<%@ Page Title="Bạn bè" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Friends.aspx.cs" Inherits="NovaChat.FriendsPage" %>
<%@ Register Src="~/Controls/ucAlert.ascx" TagPrefix="nc" TagName="Alert" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container py-4">
        <div class="d-flex flex-wrap align-items-center justify-content-between gap-2 mb-3">
            <div>
                <h1 class="h4 fw-bold mb-1" style="color:var(--primary);">👥 Quản lý Bạn bè</h1>
                <p class="small mb-0" style="color:var(--muted-foreground);">Kết nối, chấp nhận lời mời và bắt đầu trò chuyện cùng bạn bè</p>
            </div>
        </div>

        <nc:Alert ID="ucAlert" runat="server" />

        <!-- Tabs điều hướng MultiView -->
        <div class="d-flex flex-wrap gap-2 mb-3">
            <asp:Button ID="btnTabFriends" runat="server" Text="Bạn bè" CssClass="btn btn-primary btn-sm" CausesValidation="false" OnClick="btnTab_Click" CommandArgument="0" />
            <asp:Button ID="btnTabRequests" runat="server" Text="Lời mời kết bạn" CssClass="btn btn-secondary btn-sm" CausesValidation="false" OnClick="btnTab_Click" CommandArgument="1" />
            <asp:Button ID="btnTabSearch" runat="server" Text="🔍 Tìm người dùng" CssClass="btn btn-secondary btn-sm" CausesValidation="false" OnClick="btnTab_Click" CommandArgument="2" />
            <asp:Button ID="btnTabBlocked" runat="server" Text="🚫 Đã chặn" CssClass="btn btn-secondary btn-sm" CausesValidation="false" OnClick="btnTab_Click" CommandArgument="3" />
        </div>

        <asp:MultiView ID="mvFriends" runat="server" ActiveViewIndex="0">
            <!-- View 0: Danh sách bạn bè -->
            <asp:View ID="viewFriends" runat="server">
                <div class="card">
                    <h2 class="h6 fw-bold mb-3">Danh sách bạn bè của bạn</h2>
                    <asp:Repeater ID="rptFriends" runat="server" OnItemCommand="rptFriends_ItemCommand">
                        <HeaderTemplate><div class="row g-3"></HeaderTemplate>
                        <ItemTemplate>
                            <div class="col-md-6 col-lg-4">
                                <div class="p-3 rounded border h-100 d-flex flex-column justify-content-between gap-3" style="border-color:var(--border) !important;background:var(--background);">
                                    <div class="d-flex align-items-center gap-3">
                                        <div class="position-relative" style="width:48px;height:48px;flex-shrink:0;">
                                            <img src='<%# ResolveAvatar(Eval("AvatarUrl")) %>' alt="avatar"
                                                 style="width:48px;height:48px;border-radius:50%;object-fit:cover;border:1px solid var(--border-strong);" />
                                            <span style='position:absolute;right:0;bottom:0;width:12px;height:12px;border-radius:50%;border:2px solid var(--card);background:<%# Convert.ToBoolean(Eval("IsOnline")) ? "#16a34a" : "#94a3b8" %>;'></span>
                                        </div>
                                        <div class="min-w-0">
                                            <div class="fw-bold text-truncate"><%# Server.HtmlEncode(Convert.ToString(Eval("FullName"))) %></div>
                                            <div class="small text-truncate" style="color:var(--muted-foreground);">@<%# Server.HtmlEncode(Convert.ToString(Eval("Username"))) %></div>
                                            <div class="small" style="color:<%# Convert.ToBoolean(Eval("IsOnline")) ? "#16a34a" : "var(--muted-foreground)" %>;">
                                                <%# Convert.ToBoolean(Eval("IsOnline")) ? "Đang trực tuyến" : "Ngoại tuyến" %>
                                            </div>
                                        </div>
                                    </div>
                                    <div class="d-flex gap-2">
                                        <asp:LinkButton ID="btnChat" runat="server" CommandName="Chat" CommandArgument='<%# Eval("UserId") %>'
                                            CssClass="btn btn-primary btn-sm flex-grow-1" CausesValidation="false">💬 Nhắn tin</asp:LinkButton>
                                        <asp:LinkButton ID="btnUnfriend" runat="server" CommandName="Remove" CommandArgument='<%# Eval("FriendshipId") %>'
                                            CssClass="btn btn-secondary btn-sm" CausesValidation="false"
                                            OnClientClick="return confirm('Bạn có chắc muốn hủy kết bạn?');">Hủy</asp:LinkButton>
                                        <asp:LinkButton ID="btnBlock" runat="server" CommandName="Block" CommandArgument='<%# Eval("UserId") %>'
                                            CssClass="btn btn-danger btn-sm" CausesValidation="false" ToolTip="Chặn người dùng này"
                                            OnClientClick="return confirm('Chặn người dùng này? Họ sẽ không thể nhắn tin 1-1 cho bạn.');">🚫</asp:LinkButton>
                                    </div>
                                </div>
                            </div>
                        </ItemTemplate>
                        <FooterTemplate></div></FooterTemplate>
                    </asp:Repeater>

                    <asp:Panel ID="pnlNoFriends" runat="server" Visible="false" CssClass="text-center py-5">
                        <div class="fs-2 mb-2">👋</div>
                        <div class="fw-semibold mb-1">Chưa có bạn bè nào</div>
                        <p class="small mb-3" style="color:var(--muted-foreground);">Hãy chuyển sang tab "Tìm người dùng" để gửi lời mời kết bạn nhé!</p>
                        <asp:Button ID="btnGoSearch" runat="server" Text="Tìm người dùng ngay" CssClass="btn btn-primary btn-sm" CausesValidation="false" OnClick="btnTab_Click" CommandArgument="2" />
                    </asp:Panel>
                </div>
            </asp:View>

            <!-- View 1: Lời mời kết bạn nhận được -->
            <asp:View ID="viewRequests" runat="server">
                <div class="card">
                    <h2 class="h6 fw-bold mb-3">Lời mời kết bạn đang chờ phản hồi</h2>
                    <asp:Repeater ID="rptPending" runat="server" OnItemCommand="rptPending_ItemCommand">
                        <HeaderTemplate><div class="d-flex flex-column gap-2"></HeaderTemplate>
                        <ItemTemplate>
                            <div class="p-3 rounded border d-flex flex-wrap align-items-center justify-content-between gap-3" style="border-color:var(--border) !important;background:var(--background);">
                                <div class="d-flex align-items-center gap-3">
                                    <img src='<%# ResolveAvatar(Eval("AvatarUrl")) %>' alt="avatar"
                                         style="width:44px;height:44px;border-radius:50%;object-fit:cover;border:1px solid var(--border-strong);" />
                                    <div>
                                        <div class="fw-bold"><%# Server.HtmlEncode(Convert.ToString(Eval("FullName"))) %></div>
                                        <div class="small" style="color:var(--muted-foreground);">@<%# Server.HtmlEncode(Convert.ToString(Eval("Username"))) %> • <%# Server.HtmlEncode(Convert.ToString(Eval("Email"))) %></div>
                                    </div>
                                </div>
                                <div class="d-flex gap-2">
                                    <asp:LinkButton ID="btnAccept" runat="server" CommandName="Accept" CommandArgument='<%# Eval("FriendshipId") %>'
                                        CssClass="btn btn-success btn-sm" CausesValidation="false">✓ Chấp nhận</asp:LinkButton>
                                    <asp:LinkButton ID="btnReject" runat="server" CommandName="Reject" CommandArgument='<%# Eval("FriendshipId") %>'
                                        CssClass="btn btn-secondary btn-sm" CausesValidation="false">✕ Từ chối</asp:LinkButton>
                                </div>
                            </div>
                        </ItemTemplate>
                        <FooterTemplate></div></FooterTemplate>
                    </asp:Repeater>

                    <asp:Panel ID="pnlNoPending" runat="server" Visible="false" CssClass="text-center py-5">
                        <div class="fs-2 mb-2">📭</div>
                        <div class="fw-semibold mb-1">Không có lời mời kết bạn nào</div>
                        <p class="small mb-0" style="color:var(--muted-foreground);">Khi có ai đó gửi lời mời kết bạn, danh sách sẽ xuất hiện tại đây.</p>
                    </asp:Panel>
                </div>
            </asp:View>

            <!-- View 2: Tìm người dùng mới -->
            <asp:View ID="viewSearch" runat="server">
                <div class="card">
                    <h2 class="h6 fw-bold mb-3">Tìm kiếm người dùng mới</h2>
                    <div class="input-group mb-3" style="max-width:520px;">
                        <asp:TextBox ID="txtSearchKeyword" runat="server" CssClass="form-control" placeholder="Nhập tên, username hoặc email..." />
                        <asp:Button ID="btnSearch" runat="server" Text="Tìm kiếm" CssClass="btn btn-primary" CausesValidation="false" OnClick="btnSearch_Click" />
                    </div>

                    <asp:Repeater ID="rptSearch" runat="server" OnItemCommand="rptSearch_ItemCommand">
                        <HeaderTemplate><div class="d-flex flex-column gap-2"></HeaderTemplate>
                        <ItemTemplate>
                            <div class="p-3 rounded border d-flex flex-wrap align-items-center justify-content-between gap-3" style="border-color:var(--border) !important;background:var(--background);">
                                <div class="d-flex align-items-center gap-3">
                                    <img src='<%# ResolveAvatar(Eval("AvatarUrl")) %>' alt="avatar"
                                         style="width:44px;height:44px;border-radius:50%;object-fit:cover;border:1px solid var(--border-strong);" />
                                    <div>
                                        <div class="fw-bold"><%# Server.HtmlEncode(Convert.ToString(Eval("FullName"))) %></div>
                                        <div class="small" style="color:var(--muted-foreground);">@<%# Server.HtmlEncode(Convert.ToString(Eval("Username"))) %> • <%# Server.HtmlEncode(Convert.ToString(Eval("Email"))) %></div>
                                    </div>
                                </div>
                                <div class="d-flex align-items-center gap-2">
                                    <asp:LinkButton ID="btnAddFriend" runat="server"
                                        Visible='<%# Convert.ToString(Eval("RelationStatus")) == "None" %>'
                                        CommandName="SendRequest" CommandArgument='<%# Eval("UserId") %>'
                                        CssClass="btn btn-primary btn-sm" CausesValidation="false">+ Kết bạn</asp:LinkButton>

                                    <asp:LinkButton ID="btnAcceptFromSearch" runat="server"
                                        Visible='<%# Convert.ToString(Eval("RelationStatus")) == "PendingReceived" %>'
                                        CommandName="Accept" CommandArgument='<%# Eval("FriendshipId") %>'
                                        CssClass="btn btn-success btn-sm" CausesValidation="false">✓ Chấp nhận</asp:LinkButton>

                                    <asp:Panel ID="pnlPendingSent" runat="server" Visible='<%# Convert.ToString(Eval("RelationStatus")) == "PendingSent" %>' CssClass="d-flex align-items-center gap-2">
                                        <span class="badge badge-warning">Đã gửi lời mời</span>
                                        <asp:LinkButton ID="btnCancelReq" runat="server"
                                            CommandName="CancelRequest" CommandArgument='<%# Eval("FriendshipId") %>'
                                            CssClass="btn btn-secondary btn-sm" CausesValidation="false">Hủy</asp:LinkButton>
                                    </asp:Panel>

                                    <asp:Panel ID="pnlAlreadyFriends" runat="server" Visible='<%# Convert.ToString(Eval("RelationStatus")) == "Accepted" %>' CssClass="d-flex align-items-center gap-2">
                                        <span class="badge badge-success">Bạn bè</span>
                                        <asp:LinkButton ID="btnChatFromSearch" runat="server"
                                            CommandName="Chat" CommandArgument='<%# Eval("UserId") %>'
                                            CssClass="btn btn-primary btn-sm" CausesValidation="false">💬 Nhắn tin</asp:LinkButton>
                                    </asp:Panel>

                                    <asp:Label ID="lblBlocked" runat="server" Text="Đã chặn" CssClass="badge badge-danger"
                                        Visible='<%# Convert.ToString(Eval("RelationStatus")) == "Blocked" %>' />
                                </div>
                            </div>
                        </ItemTemplate>
                        <FooterTemplate></div></FooterTemplate>
                    </asp:Repeater>

                    <asp:Panel ID="pnlNoSearch" runat="server" Visible="false" CssClass="text-center py-5">
                        <div class="fs-2 mb-2">🔎</div>
                        <div class="fw-semibold mb-1">Không tìm thấy người dùng phù hợp</div>
                        <p class="small mb-0" style="color:var(--muted-foreground);">Thử tìm với từ khóa khác hoặc để trống để xem tất cả thành viên.</p>
                    </asp:Panel>
                </div>
            </asp:View>

            <!-- View 3: Danh sách đã chặn -->
            <asp:View ID="viewBlocked" runat="server">
                <div class="card">
                    <h2 class="h6 fw-bold mb-3">Danh sách người dùng đã chặn</h2>
                    <asp:Repeater ID="rptBlocked" runat="server" OnItemCommand="rptBlocked_ItemCommand">
                        <HeaderTemplate><div class="d-flex flex-column gap-2"></HeaderTemplate>
                        <ItemTemplate>
                            <div class="p-3 rounded border d-flex flex-wrap align-items-center justify-content-between gap-3" style="border-color:var(--border) !important;background:var(--background);">
                                <div class="d-flex align-items-center gap-3">
                                    <img src='<%# ResolveAvatar(Eval("AvatarUrl")) %>' alt="avatar"
                                         style="width:44px;height:44px;border-radius:50%;object-fit:cover;opacity:0.7;" />
                                    <div>
                                        <div class="fw-bold"><%# Server.HtmlEncode(Convert.ToString(Eval("FullName"))) %></div>
                                        <div class="small" style="color:var(--muted-foreground);">@<%# Server.HtmlEncode(Convert.ToString(Eval("Username"))) %></div>
                                    </div>
                                </div>
                                <asp:LinkButton ID="btnUnblock" runat="server" CommandName="Unblock" CommandArgument='<%# Eval("FriendshipId") %>'
                                    CssClass="btn btn-secondary btn-sm" CausesValidation="false">🔓 Bỏ chặn</asp:LinkButton>
                            </div>
                        </ItemTemplate>
                        <FooterTemplate></div></FooterTemplate>
                    </asp:Repeater>

                    <asp:Panel ID="pnlNoBlocked" runat="server" Visible="false" CssClass="text-center py-5">
                        <div class="fs-2 mb-2">🛡️</div>
                        <div class="fw-semibold mb-1">Bạn chưa chặn ai</div>
                        <p class="small mb-0" style="color:var(--muted-foreground);">Người dùng bị chặn sẽ không thể nhắn tin riêng 1-1 cho bạn.</p>
                    </asp:Panel>
                </div>
            </asp:View>
        </asp:MultiView>
    </div>
</asp:Content>
