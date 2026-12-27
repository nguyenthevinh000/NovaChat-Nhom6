<%@ Page Title="Trò chuyện" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Chat.aspx.cs" Inherits="NovaChat.ChatPage" %>
<%@ Register Src="~/Controls/ucAlert.ascx" TagPrefix="nc" TagName="Alert" %>

<asp:Content ID="Head1" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .chat-shell { display: grid; grid-template-columns: 310px 1fr 270px; height: calc(100vh - 60px); background: var(--background); }
        .chat-pane-left, .chat-pane-right { background: var(--card); border-right: 1px solid var(--border); display: flex; flex-direction: column; overflow: hidden; }
        .chat-pane-right { border-right: none; border-left: 1px solid var(--border); padding: 16px; overflow-y: auto; }
        .chat-pane-center { display: flex; flex-direction: column; overflow: hidden; }
        .conv-scroll { flex: 1; overflow-y: auto; padding: 8px; }
        .conv-item { display: flex; align-items: center; gap: 10px; padding: 10px 12px; border-radius: var(--radius); cursor: pointer; margin-bottom: 4px; transition: background 0.15s; }
        .conv-item:hover { background: var(--muted); }
        .conv-item.active { background: var(--accent); border: 1px solid var(--primary); }
        .avatar-circle { width: 40px; height: 40px; border-radius: 50%; object-fit: cover; border: 1px solid var(--border); flex-shrink: 0; }
        .avatar-sm { width: 32px; height: 32px; }
        .dot-wrap { position: relative; display: inline-block; }
        .status-dot { position: absolute; right: 0; bottom: 0; width: 10px; height: 10px; border-radius: 50%; border: 2px solid var(--card); background: #94a3b8; }
        .status-dot.online { background: #16a34a; }
        .msg-stream { flex: 1; overflow-y: auto; padding: 18px 20px; display: flex; flex-direction: column; gap: 12px; }
        .msg-row { display: flex; gap: 8px; max-width: 74%; align-items: flex-end; }
        .msg-row.mine { align-self: flex-end; flex-direction: row-reverse; }
        .msg-row.system { align-self: center; max-width: 90%; }
        .msg-bubble { background: var(--card); border: 1px solid var(--border); padding: 10px 14px; border-radius: 14px 14px 14px 4px; box-shadow: var(--shadow-sm); }
        .msg-row.mine .msg-bubble { background: var(--primary); color: #fff; border-color: transparent; border-radius: 14px 14px 4px 14px; }
        .msg-sender { font-size: 11.5px; font-weight: 700; color: var(--primary); margin-bottom: 2px; }
        .msg-row.mine .msg-sender { display: none; }
        .msg-time { font-size: 11px; opacity: 0.72; margin-top: 4px; }
        .msg-recalled { font-style: italic; opacity: 0.7; }
        .msg-img { max-width: 260px; max-height: 220px; border-radius: 8px; margin-top: 6px; display: block; }
        .msg-file { display: inline-flex; align-items: center; gap: 6px; padding: 6px 10px; border-radius: 8px; background: rgba(0,0,0,0.08); margin-top: 6px; font-size: 13px; color: inherit; }
        .msg-row.mine .msg-file { background: rgba(255,255,255,0.18); color: #fff; }
        .react-bar { display: flex; flex-wrap: wrap; gap: 4px; margin-top: 4px; }
        .react-chip { border: 1px solid var(--border); background: var(--card); color: var(--foreground); border-radius: 999px; padding: 1px 7px; font-size: 12px; cursor: pointer; }
        .react-chip.me { border-color: var(--primary); background: var(--accent); }
        .msg-tools { display: flex; gap: 6px; margin-top: 3px; }
        .msg-tool-btn { border: none; background: transparent; color: var(--muted-foreground); font-size: 12px; cursor: pointer; padding: 1px 4px; }
        .msg-tool-btn:hover { color: var(--primary); }
        .chat-composer { padding: 12px 16px; background: var(--card); border-top: 1px solid var(--border); display: flex; align-items: center; gap: 8px; }
        @media (max-width: 960px) { .chat-shell { grid-template-columns: 250px 1fr; } .chat-pane-right { display: none; } }
    </style>
</asp:Content>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <!-- Thanh chọn nhanh tài khoản demo khi nhánh Login chưa ghép -->
    <asp:Panel ID="pnlDemoLogin" runat="server" Visible="false" CssClass="container py-4">
        <div class="card shadow-sm mx-auto" style="max-width:520px;">
            <h4 class="fw-bold mb-2" style="color:var(--primary);">🔐 Chọn tài khoản test nhanh (Module Chat — Vinh)</h4>
            <p class="text-muted small mb-3">
                Bạn chưa đăng nhập phiên hiện tại. Chọn nhanh 1 tài khoản mẫu bên dưới để kiểm thử SignalR realtime giữa 2 trình duyệt:
            </p>
            <div class="d-flex gap-2">
                <asp:DropDownList ID="ddlDemoUsers" runat="server" CssClass="form-select" />
                <asp:Button ID="btnDemoSignIn" runat="server" Text="Vào phòng Chat →" CssClass="btn btn-primary text-nowrap" OnClick="btnDemoSignIn_Click" />
            </div>
        </div>
    </asp:Panel>

    <asp:Panel ID="pnlChatWorkspace" runat="server" Visible="false">
        <div class="chat-shell" data-userid="<%: CurrentUserId %>" data-fullname="<%: Server.HtmlEncode(CurrentUserFullName) %>">
            <!-- CỘT TRÁI: Danh sách cuộc trò chuyện -->
            <aside class="chat-pane-left">
                <div class="p-3 border-bottom">
                    <div class="d-flex justify-content-between align-items-center mb-2">
                        <h5 class="mb-0 fw-bold" style="color:var(--primary);">Cuộc trò chuyện</h5>
                        <button type="button" class="btn btn-primary btn-sm" data-bs-toggle="modal" data-bs-target="#createGroupModal">+ Tạo nhóm</button>
                    </div>
                    <input type="text" id="txtFilterConv" class="form-control form-control-sm" placeholder="Tìm cuộc trò chuyện..." />
                </div>
                <div id="convList" class="conv-scroll"></div>
            </aside>

            <!-- CỘT GIỮA: Khung tin nhắn Realtime SignalR -->
            <section class="chat-pane-center">
                <div class="p-3 border-bottom d-flex justify-content-between align-items-center" style="background:var(--card);">
                    <div class="d-flex align-items-center gap-2">
                        <img id="chatHeaderAvatar" class="avatar-circle" src="Assets/images/avatar-default.svg" alt="" />
                        <div>
                            <div id="chatHeaderTitle" class="fw-bold">Chọn cuộc trò chuyện</div>
                            <div id="chatHeaderSub" class="small text-muted">NovaChat SignalR Realtime</div>
                        </div>
                    </div>
                    <div class="d-flex align-items-center gap-2">
                        <input type="text" id="txtSearchMsg" class="form-control form-control-sm" style="width:185px;" placeholder="Tìm tin nhắn..." />
                        <button type="button" class="btn btn-secondary btn-sm" onclick="NovaChatApp.searchMessages()">Tìm</button>
                    </div>
                </div>

                <div class="px-3 pt-2">
                    <nc:Alert ID="ucAlert" runat="server" />
                </div>

                <div id="chatMessages" class="msg-stream"></div>
                <div id="typingIndicator" class="px-3 pb-1 small text-muted" style="min-height:20px;"></div>

                <div class="chat-composer">
                    <label class="btn btn-secondary btn-sm mb-0" title="Đính kèm ảnh hoặc tệp (tối đa 10MB)" style="cursor:pointer;">
                        📎
                        <input type="file" id="fileAttachment" style="display:none;" />
                    </label>
                    <span id="fileSelectedName" class="small text-primary text-truncate" style="max-width:130px;"></span>
                    <textarea id="txtMessage" rows="1" class="form-control" style="resize:none;max-height:120px;overflow-y:auto;" placeholder="Nhập tin nhắn... (Enter để gửi, Shift+Enter xuống dòng)"></textarea>
                    <button type="button" class="btn btn-primary" onclick="NovaChatApp.sendMessage()">Gửi ➤</button>
                </div>
            </section>

            <!-- CỘT PHẢI: Thông tin phòng & Thành viên -->
            <aside class="chat-pane-right">
                <div class="d-flex justify-content-between align-items-center mb-3">
                    <h6 class="fw-bold mb-0">Thành viên</h6>
                    <span id="signalrBadge" class="badge badge-warning">Đang kết nối...</span>
                </div>
                <div id="memberListBox" class="mb-3"></div>
                <div class="p-3 rounded small" style="background:var(--accent);color:var(--accent-foreground);">
                    <strong>Công nghệ áp dụng:</strong><br />
                    • EF6 + LINQ (<code>ChatDAL</code>)<br />
                    • SignalR WebSocket (<code>ChatHub</code>)<br />
                    • Bootstrap 5 + DThU Kit<br />
                    • Nhấn <strong>⚑</strong> cạnh thành viên để gửi báo cáo vi phạm cho Admin.
                </div>
            </aside>
        </div>

        <!-- Bootstrap 5 Modal: Tạo phòng chat nhóm mới -->
        <div class="modal fade" id="createGroupModal" tabindex="-1" aria-hidden="true">
            <div class="modal-dialog">
                <div class="modal-content" style="background:var(--card);color:var(--foreground);">
                    <div class="modal-header">
                        <h5 class="modal-title fw-bold">Tạo phòng chat nhóm mới</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <div class="mb-3">
                            <label class="form-label fw-semibold">Tên phòng nhóm</label>
                            <asp:TextBox ID="txtGroupTitle" runat="server" CssClass="form-control" placeholder="VD: Nhóm học ASP.NET WebForms..." />
                        </div>
                        <div>
                            <label class="form-label fw-semibold">Chọn bạn bè tham gia</label>
                            <div class="p-2 rounded border" style="max-height:190px;overflow-y:auto;">
                                <asp:CheckBoxList ID="cblGroupMembers" runat="server" RepeatLayout="Flow" />
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Hủy</button>
                        <asp:Button ID="btnCreateGroup" runat="server" Text="Tạo nhóm" CssClass="btn btn-primary" CausesValidation="false" OnClick="btnCreateGroup_Click" />
                    </div>
                </div>
            </div>
        </div>

        <script src="Assets/js/chat.js"></script>
    </asp:Panel>
</asp:Content>
