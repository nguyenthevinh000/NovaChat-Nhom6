<%@ Page Title="Bạn bè" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Friends.aspx.cs" Inherits="NovaChat.FriendsPage" %>
<%@ Register Src="~/Controls/ucAlert.ascx" TagPrefix="nc" TagName="Alert" %>

<asp:Content ID="HeadFriends" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .friends-wrap {
            width: 100%;
            max-width: none;
            min-height: 100vh;
            margin: 0;
            padding: 0;
            display: flex;
            flex-direction: column;
        }
        .friends-header { padding: 18px 24px; background: var(--card); border-bottom: 1px solid var(--border); }
        .friends-wrap > div[id$="upFriends"] { display: flex; flex-direction: column; flex: 1; }
        .friends-card {
            display: flex;
            align-items: stretch;
            flex: 1;
            width: 100%;
            background: var(--card);
            border: none;
            border-radius: 0;
            box-shadow: none;
            overflow: hidden;
        }
        .friends-tabs {
            display: flex;
            flex-direction: column;
            gap: 4px;
            width: 280px;
            flex-shrink: 0;
            padding: 12px 8px;
            background: var(--card);
            border-right: 1px solid var(--border);
        }
        .ftab-item {
            position: relative;
            display: flex;
            align-items: center;
            border-radius: 10px;
            color: var(--foreground);
            transition: background 0.15s, color 0.15s;
        }
        .ftab-item:hover { background: var(--muted); }
        .ftab-item:has(.ftab-active) {
            background: var(--accent);
            color: var(--accent-foreground);
        }
        .ftab-icon {
            position: absolute;
            left: 14px;
            top: 50%;
            transform: translateY(-50%);
            pointer-events: none;
            opacity: 0.85;
            flex-shrink: 0;
        }
        .ftab-item:has(.ftab-active) .ftab-icon { opacity: 1; }
        .friends-tabs .ftab-btn {
            width: 100%;
            padding: 12px 16px 12px 46px;
            border-radius: 10px;
            border: none;
            background: transparent;
            color: inherit;
            font-size: 14.5px;
            font-weight: 500;
            text-align: left;
            cursor: pointer;
            box-shadow: none;
            white-space: nowrap;
        }
        .friends-tabs .ftab-btn.ftab-active { font-weight: 600; }
        .friends-body { flex: 1; min-width: 0; padding: 24px 28px; background: var(--background); }
        @media (max-width: 700px) {
            .friends-card { flex-direction: column; }
            .friends-tabs { width: 100%; border-right: none; border-bottom: 1px solid var(--border); }
        }
        .friends-empty { text-align: center; padding: 44px 16px; }
        .friends-empty-icon {
            width: 52px;
            height: 52px;
            border-radius: 14px;
            margin: 0 auto 14px;
            display: flex;
            align-items: center;
            justify-content: center;
            background: var(--muted);
            color: var(--muted-foreground);
        }
        .friends-search-box { position: relative; flex: 1; }
        .friends-search-box .form-control { padding-right: 34px; }
        .friends-search-clear {
            position: absolute;
            right: 8px;
            top: 50%;
            transform: translateY(-50%);
            width: 22px;
            height: 22px;
            border-radius: 50%;
            border: none;
            background: transparent;
            color: var(--muted-foreground);
            display: inline-flex;
            align-items: center;
            justify-content: center;
            padding: 0;
            text-decoration: none !important;
            transition: background 0.15s, color 0.15s;
        }
        .friends-search-clear:hover { background: var(--muted); color: var(--foreground); }
        .ftab-divider { height: 1px; background: var(--border); margin: 6px 8px; }
        .ftab-item.ftab-sort-active {
            background: var(--accent);
            color: var(--accent-foreground);
        }
        .ftab-item.ftab-sort-active .ftab-icon { opacity: 1; }
        .ftab-item.ftab-sort-active .ftab-btn { font-weight: 600; }
    </style>
</asp:Content>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="friends-wrap">
        <div class="d-flex align-items-center gap-3 friends-header">
            <div style="width:42px;height:42px;border-radius:12px;background:var(--brand-btn-gradient);display:flex;align-items:center;justify-content:center;color:#fff;flex-shrink:0;">
                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M22 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/></svg>
            </div>
            <div>
                <h1 class="h4 fw-bold mb-0" style="color:var(--foreground);">Quản lý bạn bè</h1>
                <p class="small mb-0" style="color:var(--muted-foreground);">Kết nối, xử lý lời mời và bắt đầu trò chuyện</p>
            </div>
        </div>

        <asp:UpdatePanel ID="upFriends" runat="server">
            <ContentTemplate>
        <nc:Alert ID="ucAlert" runat="server" />

        <div class="friends-card">
            <div class="friends-tabs">
                <div class="ftab-item">
                    <svg class="ftab-icon" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M22 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/></svg>
                    <asp:Button ID="btnTabFriends" runat="server" Text="Bạn bè" CssClass="ftab-btn ftab-active" CausesValidation="false" OnClick="btnTab_Click" CommandArgument="0" />
                </div>
                <div class="ftab-item">
                    <svg class="ftab-icon" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M16 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="8.5" cy="7" r="4"/><line x1="20" y1="8" x2="20" y2="14"/><line x1="23" y1="11" x2="17" y2="11"/></svg>
                    <asp:Button ID="btnTabRequests" runat="server" Text="Lời mời" CssClass="ftab-btn" CausesValidation="false" OnClick="btnTab_Click" CommandArgument="1" />
                </div>
                <div class="ftab-item">
                    <svg class="ftab-icon" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
                    <asp:Button ID="btnTabSearch" runat="server" Text="Tìm người dùng" CssClass="ftab-btn" CausesValidation="false" OnClick="btnTab_Click" CommandArgument="2" />
                </div>
                <div class="ftab-item">
                    <svg class="ftab-icon" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="10"/><line x1="4.93" y1="4.93" x2="19.07" y2="19.07"/></svg>
                    <asp:Button ID="btnTabBlocked" runat="server" Text="Đã chặn" CssClass="ftab-btn" CausesValidation="false" OnClick="btnTab_Click" CommandArgument="3" />
                </div>
                <div class="ftab-divider"></div>
                <div class="ftab-item" id="ftabSortItem">
                    <svg class="ftab-icon" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M11 5h10"/><path d="M11 9h7"/><path d="M11 13h4"/><path d="M3 17l3 3 3-3"/><path d="M6 18V4"/></svg>
                    <button type="button" id="btnSortAZ" class="ftab-btn" onclick="toggleSortAZ()">Lọc từ A - Z</button>
                </div>
            </div>

            <div class="friends-body">
                <asp:MultiView ID="mvFriends" runat="server" ActiveViewIndex="0">

                    <asp:View ID="viewFriends" runat="server">
                        <asp:Repeater ID="rptFriends" runat="server" OnItemCommand="rptFriends_ItemCommand">
                            <HeaderTemplate><div class="row g-3 sortable-list"></HeaderTemplate>
                            <ItemTemplate>
                                <div class="col-md-6 sortable-item" data-name='<%# Server.HtmlEncode(Convert.ToString(Eval("FullName"))) %>'>
                                    <div class="p-3 rounded border h-100 d-flex flex-column justify-content-between gap-3" style="border-color:var(--border) !important;background:var(--background);">
                                        <div class="d-flex align-items-center gap-3">
                                            <div class="position-relative" style="width:46px;height:46px;flex-shrink:0;">
                                                <img src='<%# ResolveAvatar(Eval("AvatarUrl")) %>' alt="avatar"
                                                     style="width:46px;height:46px;border-radius:50%;object-fit:cover;border:1px solid var(--border-strong);" />
                                                <span style='position:absolute;right:0;bottom:0;width:11px;height:11px;border-radius:50%;border:2px solid var(--card);background:<%# Convert.ToBoolean(Eval("IsOnline")) ? "#10b981" : "#94a3b8" %>;'></span>
                                            </div>
                                            <div class="min-w-0">
                                                <div class="fw-bold text-truncate"><%# Server.HtmlEncode(Convert.ToString(Eval("FullName"))) %></div>
                                                <div class="small text-truncate" style="color:var(--muted-foreground);">@<%# Server.HtmlEncode(Convert.ToString(Eval("Username"))) %></div>
                                                <div class="small" style="color:<%# Convert.ToBoolean(Eval("IsOnline")) ? "#10b981" : "var(--muted-foreground)" %>;">
                                                    <%# Convert.ToBoolean(Eval("IsOnline")) ? "Đang trực tuyến" : "Ngoại tuyến" %>
                                                </div>
                                            </div>
                                        </div>
                                        <div class="d-flex gap-2">
                                            <asp:LinkButton ID="btnChat" runat="server" CommandName="Chat" CommandArgument='<%# Eval("UserId") %>'
                                                CssClass="btn btn-primary btn-sm flex-grow-1" CausesValidation="false">Nhắn tin</asp:LinkButton>
                                            <asp:LinkButton ID="btnUnfriend" runat="server" CommandName="Remove" CommandArgument='<%# Eval("FriendshipId") %>'
                                                CssClass="btn btn-secondary btn-sm" CausesValidation="false"
                                                OnClientClick="return confirm('Bạn có chắc muốn hủy kết bạn?');">Hủy</asp:LinkButton>
                                            <asp:LinkButton ID="btnBlock" runat="server" CommandName="Block" CommandArgument='<%# Eval("UserId") %>'
                                                CssClass="btn btn-danger btn-sm" CausesValidation="false" ToolTip="Chặn người dùng này"
                                                OnClientClick="return confirm('Chặn người dùng này? Họ sẽ không thể nhắn tin 1-1 cho bạn.');">Chặn</asp:LinkButton>
                                        </div>
                                    </div>
                                </div>
                            </ItemTemplate>
                            <FooterTemplate></div></FooterTemplate>
                        </asp:Repeater>

                        <asp:Panel ID="pnlNoFriends" runat="server" Visible="false" CssClass="friends-empty">
                            <div class="friends-empty-icon">
                                <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><line x1="19" y1="8" x2="19" y2="14"/><line x1="22" y1="11" x2="16" y2="11"/></svg>
                            </div>
                            <div class="fw-semibold mb-1">Chưa có bạn bè nào</div>
                            <p class="small mb-3" style="color:var(--muted-foreground);">Chuyển sang mục Tìm người dùng để gửi lời mời kết bạn.</p>
                            <asp:Button ID="btnGoSearch" runat="server" Text="Tìm người dùng" CssClass="btn btn-primary btn-sm" CausesValidation="false" OnClick="btnTab_Click" CommandArgument="2" />
                        </asp:Panel>
                    </asp:View>

                    <asp:View ID="viewRequests" runat="server">
                        <asp:Repeater ID="rptPending" runat="server" OnItemCommand="rptPending_ItemCommand">
                            <HeaderTemplate><div class="d-flex flex-column gap-2 sortable-list"></HeaderTemplate>
                            <ItemTemplate>
                                <div class="p-3 rounded border d-flex flex-wrap align-items-center justify-content-between gap-3 sortable-item" data-name='<%# Server.HtmlEncode(Convert.ToString(Eval("FullName"))) %>' style="border-color:var(--border) !important;background:var(--background);">
                                    <div class="d-flex align-items-center gap-3">
                                        <img src='<%# ResolveAvatar(Eval("AvatarUrl")) %>' alt="avatar"
                                             style="width:44px;height:44px;border-radius:50%;object-fit:cover;border:1px solid var(--border-strong);" />
                                        <div>
                                            <div class="fw-bold"><%# Server.HtmlEncode(Convert.ToString(Eval("FullName"))) %></div>
                                            <div class="small" style="color:var(--muted-foreground);">@<%# Server.HtmlEncode(Convert.ToString(Eval("Username"))) %> · <%# Server.HtmlEncode(Convert.ToString(Eval("Email"))) %></div>
                                        </div>
                                    </div>
                                    <div class="d-flex gap-2">
                                        <asp:LinkButton ID="btnAccept" runat="server" CommandName="Accept" CommandArgument='<%# Eval("FriendshipId") %>'
                                            CssClass="btn btn-success btn-sm" CausesValidation="false">Chấp nhận</asp:LinkButton>
                                        <asp:LinkButton ID="btnReject" runat="server" CommandName="Reject" CommandArgument='<%# Eval("FriendshipId") %>'
                                            CssClass="btn btn-secondary btn-sm" CausesValidation="false">Từ chối</asp:LinkButton>
                                    </div>
                                </div>
                            </ItemTemplate>
                            <FooterTemplate></div></FooterTemplate>
                        </asp:Repeater>

                        <asp:Panel ID="pnlNoPending" runat="server" Visible="false" CssClass="friends-empty">
                            <div class="friends-empty-icon">
                                <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M4 4h16c1.1 0 2 .9 2 2v12c0 1.1-.9 2-2 2H4c-1.1 0-2-.9-2-2V6c0-1.1.9-2 2-2z"/><polyline points="22,6 12,13 2,6"/></svg>
                            </div>
                            <div class="fw-semibold mb-1">Không có lời mời kết bạn nào</div>
                            <p class="small mb-0" style="color:var(--muted-foreground);">Lời mời kết bạn mới sẽ hiển thị tại đây.</p>
                        </asp:Panel>
                    </asp:View>

                    <asp:View ID="viewSearch" runat="server">
                        <div class="d-flex align-items-center gap-2 mb-3" style="max-width:480px;">
                            <div class="friends-search-box">
                                <asp:TextBox ID="txtSearchKeyword" runat="server" CssClass="form-control" placeholder="Nhập tên, username hoặc email..." />
                                <asp:LinkButton ID="btnClearSearch" runat="server" CssClass="friends-search-clear" CausesValidation="false" OnClick="btnClearSearch_Click" ToolTip="Xóa và tải lại danh sách" aria-label="Xóa tìm kiếm">
                                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg>
                                </asp:LinkButton>
                            </div>
                            <asp:Button ID="btnSearch" runat="server" Text="Tìm kiếm" CssClass="btn btn-primary" CausesValidation="false" OnClick="btnSearch_Click" />
                        </div>

                        <asp:Repeater ID="rptSearch" runat="server" OnItemCommand="rptSearch_ItemCommand">
                            <HeaderTemplate><div class="d-flex flex-column gap-2 sortable-list"></HeaderTemplate>
                            <ItemTemplate>
                                <div class="p-3 rounded border d-flex flex-wrap align-items-center justify-content-between gap-3 sortable-item" data-name='<%# Server.HtmlEncode(Convert.ToString(Eval("FullName"))) %>' style="border-color:var(--border) !important;background:var(--background);">
                                    <div class="d-flex align-items-center gap-3">
                                        <img src='<%# ResolveAvatar(Eval("AvatarUrl")) %>' alt="avatar"
                                             style="width:44px;height:44px;border-radius:50%;object-fit:cover;border:1px solid var(--border-strong);" />
                                        <div>
                                            <div class="fw-bold"><%# Server.HtmlEncode(Convert.ToString(Eval("FullName"))) %></div>
                                            <div class="small" style="color:var(--muted-foreground);">@<%# Server.HtmlEncode(Convert.ToString(Eval("Username"))) %> · <%# Server.HtmlEncode(Convert.ToString(Eval("Email"))) %></div>
                                        </div>
                                    </div>
                                    <div class="d-flex align-items-center gap-2">
                                        <asp:LinkButton ID="btnAddFriend" runat="server"
                                            Visible='<%# Convert.ToString(Eval("RelationStatus")) == "None" %>'
                                            CommandName="SendRequest" CommandArgument='<%# Eval("UserId") %>'
                                            CssClass="btn btn-primary btn-sm" CausesValidation="false">Kết bạn</asp:LinkButton>

                                        <asp:LinkButton ID="btnAcceptFromSearch" runat="server"
                                            Visible='<%# Convert.ToString(Eval("RelationStatus")) == "PendingReceived" %>'
                                            CommandName="Accept" CommandArgument='<%# Eval("FriendshipId") %>'
                                            CssClass="btn btn-success btn-sm" CausesValidation="false">Chấp nhận</asp:LinkButton>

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
                                                CssClass="btn btn-primary btn-sm" CausesValidation="false">Nhắn tin</asp:LinkButton>
                                        </asp:Panel>

                                        <asp:Label ID="lblBlocked" runat="server" Text="Đã chặn" CssClass="badge badge-danger"
                                            Visible='<%# Convert.ToString(Eval("RelationStatus")) == "Blocked" %>' />
                                    </div>
                                </div>
                            </ItemTemplate>
                            <FooterTemplate></div></FooterTemplate>
                        </asp:Repeater>

                        <asp:Panel ID="pnlLoadMoreSearch" runat="server" Visible="false" CssClass="text-center mt-3">
                            <asp:Button ID="btnLoadMoreSearch" runat="server" Text="Tải thêm người dùng" CssClass="btn btn-secondary btn-sm" CausesValidation="false" OnClick="btnLoadMoreSearch_Click" />
                        </asp:Panel>

                        <asp:Panel ID="pnlNoSearch" runat="server" Visible="false" CssClass="friends-empty">
                            <div class="friends-empty-icon">
                                <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
                            </div>
                            <div class="fw-semibold mb-1">Không tìm thấy người dùng phù hợp</div>
                            <p class="small mb-0" style="color:var(--muted-foreground);">Thử tìm với từ khóa khác hoặc để trống để xem tất cả thành viên.</p>
                        </asp:Panel>
                    </asp:View>

                    <asp:View ID="viewBlocked" runat="server">
                        <asp:Repeater ID="rptBlocked" runat="server" OnItemCommand="rptBlocked_ItemCommand">
                            <HeaderTemplate><div class="d-flex flex-column gap-2 sortable-list"></HeaderTemplate>
                            <ItemTemplate>
                                <div class="p-3 rounded border d-flex flex-wrap align-items-center justify-content-between gap-3 sortable-item" data-name='<%# Server.HtmlEncode(Convert.ToString(Eval("FullName"))) %>' style="border-color:var(--border) !important;background:var(--background);">
                                    <div class="d-flex align-items-center gap-3">
                                        <img src='<%# ResolveAvatar(Eval("AvatarUrl")) %>' alt="avatar"
                                             style="width:44px;height:44px;border-radius:50%;object-fit:cover;opacity:0.7;" />
                                        <div>
                                            <div class="fw-bold"><%# Server.HtmlEncode(Convert.ToString(Eval("FullName"))) %></div>
                                            <div class="small" style="color:var(--muted-foreground);">@<%# Server.HtmlEncode(Convert.ToString(Eval("Username"))) %></div>
                                        </div>
                                    </div>
                                    <asp:LinkButton ID="btnUnblock" runat="server" CommandName="Unblock" CommandArgument='<%# Eval("FriendshipId") %>'
                                        CssClass="btn btn-secondary btn-sm" CausesValidation="false">Bỏ chặn</asp:LinkButton>
                                </div>
                            </ItemTemplate>
                            <FooterTemplate></div></FooterTemplate>
                        </asp:Repeater>

                        <asp:Panel ID="pnlNoBlocked" runat="server" Visible="false" CssClass="friends-empty">
                            <div class="friends-empty-icon">
                                <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/></svg>
                            </div>
                            <div class="fw-semibold mb-1">Chưa chặn người dùng nào</div>
                            <p class="small mb-0" style="color:var(--muted-foreground);">Người dùng bị chặn sẽ không thể nhắn tin riêng 1-1 cho bạn.</p>
                        </asp:Panel>
                    </asp:View>
                </asp:MultiView>
            </div>
        </div>
            </ContentTemplate>
        </asp:UpdatePanel>
    </div>

    <script>
        var SORT_KEY = 'novachat-friends-sort';

        function applySort(mode) {
            var lists = document.querySelectorAll('.sortable-list');
            lists.forEach(function (container) {
                var items = Array.prototype.slice.call(container.querySelectorAll('.sortable-item'));
                if (items.length === 0) return;
                items.forEach(function (el, idx) {
                    if (!el.hasAttribute('data-orig-idx')) {
                        el.setAttribute('data-orig-idx', idx);
                    }
                });
                items.sort(function (a, b) {
                    if (mode === 'az' || mode === 'za') {
                        var nameA = (a.getAttribute('data-name') || '').trim();
                        var nameB = (b.getAttribute('data-name') || '').trim();
                        var cmp = nameA.localeCompare(nameB, 'vi', { sensitivity: 'base' });
                        return mode === 'az' ? cmp : -cmp;
                    }
                    return Number(a.getAttribute('data-orig-idx')) - Number(b.getAttribute('data-orig-idx'));
                });
                items.forEach(function (el) {
                    container.appendChild(el);
                });
            });

            var btn = document.getElementById('btnSortAZ');
            var wrap = document.getElementById('ftabSortItem');
            if (!btn || !wrap) return;
            if (mode === 'az') {
                btn.textContent = 'Lọc từ A - Z';
                wrap.classList.add('ftab-sort-active');
            } else if (mode === 'za') {
                btn.textContent = 'Lọc từ Z - A';
                wrap.classList.add('ftab-sort-active');
            } else {
                btn.textContent = 'Lọc từ A - Z';
                wrap.classList.remove('ftab-sort-active');
            }
        }

        function toggleSortAZ() {
            var current = sessionStorage.getItem(SORT_KEY) || '';
            var next = current === 'az' ? 'za' : (current === 'za' ? '' : 'az');
            sessionStorage.setItem(SORT_KEY, next);
            applySort(next);
        }

        function restoreSort() {
            var saved = sessionStorage.getItem(SORT_KEY) || '';
            if (saved) applySort(saved);
        }

        restoreSort();

        if (window.Sys && Sys.WebForms && Sys.WebForms.PageRequestManager) {
            Sys.WebForms.PageRequestManager.getInstance().add_endRequest(function () {
                restoreSort();
            });
        }
    </script>
</asp:Content>
