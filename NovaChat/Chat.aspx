<%@ Page Title="Trò chuyện" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Chat.aspx.cs" Inherits="NovaChat.ChatPage" %>
<%@ Register Src="~/Controls/ucAlert.ascx" TagPrefix="nc" TagName="Alert" %>

<asp:Content ID="Head1" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .chat-shell { display: grid; grid-template-columns: 300px 1fr 290px; height: 100vh; background: var(--background); }
        .chat-pane-left, .chat-pane-right { background: var(--card); border-right: 1px solid var(--border); display: flex; flex-direction: column; overflow: hidden; }
        .chat-pane-right { border-right: none; border-left: 1px solid var(--border); padding: 14px; overflow-y: auto; }
        .chat-pane-center { display: flex; flex-direction: column; overflow: hidden; position: relative; }
        .chat-pane-center.drag-over::after { content: "📎 Thả ảnh hoặc tệp vào đây để gửi"; position: absolute; inset: 12px; border: 3px dashed var(--primary); border-radius: 16px; background: rgba(0, 86, 140, 0.12); display: flex; align-items: center; justify-content: center; font-size: 18px; font-weight: 700; color: var(--primary); z-index: 50; pointer-events: none; }
        .conv-scroll { flex: 1; overflow-y: auto; padding: 8px; }
        .conv-item { display: flex; align-items: center; gap: 10px; padding: 10px 12px; border-radius: var(--radius); cursor: pointer; margin-bottom: 4px; transition: background 0.15s; }
        .conv-item:hover { background: var(--muted); }
        .conv-item.active { background: var(--accent); border: 1px solid var(--primary); }
        .avatar-circle { width: 40px; height: 40px; border-radius: 50%; object-fit: cover; border: 1px solid var(--border); flex-shrink: 0; }
        .avatar-sm { width: 32px; height: 32px; }
        .dot-wrap { position: relative; display: inline-block; }
        .status-dot { position: absolute; right: 0; bottom: 0; width: 10px; height: 10px; border-radius: 50%; border: 2px solid var(--card); background: #94a3b8; }
        .status-dot.online { background: #16a34a; }
        .pinned-bar { background: var(--accent); border-bottom: 1px solid var(--border); padding: 7px 16px; display: none; align-items: center; justify-content: space-between; gap: 10px; font-size: 12.5px; cursor: pointer; }
        .msg-stream { flex: 1; overflow-y: auto; padding: 16px 20px; display: flex; flex-direction: column; gap: 12px; }
        .msg-row { display: flex; gap: 8px; max-width: 75%; align-items: flex-end; transition: background 0.3s; border-radius: 12px; padding: 2px; }
        .msg-row.highlight { background: rgba(56, 189, 248, 0.25); }
        .msg-row.mine { align-self: flex-end; flex-direction: row-reverse; }
        .msg-row.system { align-self: center; max-width: 90%; }
        .msg-bubble { background: var(--card); border: 1px solid var(--border); padding: 9px 13px; border-radius: 14px 14px 14px 4px; box-shadow: var(--shadow-sm); }
        .msg-row.mine .msg-bubble { background: var(--primary); color: #fff; border-color: transparent; border-radius: 14px 14px 4px 14px; }
        .msg-quote { border-left: 3px solid var(--primary); background: rgba(0, 86, 140, 0.08); padding: 4px 8px; border-radius: 6px; margin-bottom: 6px; font-size: 12px; cursor: pointer; }
        .msg-row.mine .msg-quote { border-left-color: #93c5fd; background: rgba(255, 255, 255, 0.16); color: #e0f2fe; }
        .msg-sender { font-size: 11.5px; font-weight: 700; color: var(--primary); margin-bottom: 2px; }
        .msg-row.mine .msg-sender { display: none; }
        .msg-time { font-size: 11px; opacity: 0.76; margin-top: 4px; display: flex; align-items: center; justify-content: space-between; gap: 8px; }
        .msg-recalled { font-style: italic; opacity: 0.7; }
        .msg-img { max-width: 260px; max-height: 220px; border-radius: 8px; margin-top: 6px; display: block; }
        .msg-file { display: inline-flex; align-items: center; gap: 6px; padding: 6px 10px; border-radius: 8px; background: rgba(0,0,0,0.08); margin-top: 6px; font-size: 13px; color: inherit; }
        .msg-row.mine .msg-file { background: rgba(255,255,255,0.18); color: #fff; }
        .react-bar { display: flex; flex-wrap: wrap; gap: 4px; margin-top: 4px; }
        .react-chip { border: 1px solid var(--border); background: var(--card); color: var(--foreground); border-radius: 999px; padding: 1px 7px; font-size: 12px; cursor: pointer; }
        .react-chip.me { border-color: var(--primary); background: var(--accent); }
        .msg-tools { display: flex; gap: 5px; margin-top: 3px; flex-wrap: wrap; }
        .msg-tool-btn { border: none; background: transparent; color: var(--muted-foreground); font-size: 11.5px; cursor: pointer; padding: 1px 4px; }
        .msg-tool-btn:hover { color: var(--primary); }
        .reply-preview-bar { display: none; padding: 7px 16px; background: var(--muted); border-top: 1px solid var(--border); align-items: center; justify-content: space-between; font-size: 12.5px; }
        .paste-preview-bar { display: none; padding: 8px 16px; background: var(--muted); border-top: 1px solid var(--border); align-items: center; gap: 10px; font-size: 12.5px; }
        .chat-composer { padding: 10px 14px; background: var(--card); border-top: 1px solid var(--border); display: flex; align-items: flex-end; gap: 8px; position: relative; }
        .emoji-picker-pop { display: none; position: absolute; bottom: 62px; left: 52px; width: 290px; background: var(--card); border: 1px solid var(--border); border-radius: 12px; padding: 10px; box-shadow: var(--shadow-lg); z-index: 80; grid-template-columns: repeat(8, 1fr); gap: 4px; }
        .emoji-picker-pop.open { display: grid; }
        .emoji-cell { border: none; background: transparent; font-size: 20px; padding: 4px; border-radius: 6px; cursor: pointer; text-align: center; }
        .emoji-cell:hover { background: var(--accent); }
        .media-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 6px; }
        .media-thumb { width: 100%; aspect-ratio: 1/1; object-fit: cover; border-radius: 8px; border: 1px solid var(--border); }
        @media (max-width: 960px) { .chat-shell { grid-template-columns: 240px 1fr; } .chat-pane-right { display: none; } }
    </style>
</asp:Content>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <asp:Panel ID="pnlChatWorkspace" runat="server" Visible="true">
        <div class="chat-shell" data-userid="<%: CurrentUserId %>" data-fullname="<%: Server.HtmlEncode(CurrentUserFullName) %>">
            <!-- CỘT TRÁI: Danh sách cuộc trò chuyện -->
            <aside class="chat-pane-left">
                <div class="p-3 border-bottom">
                    <div class="d-flex justify-content-between align-items-center mb-2">
                        <h5 class="mb-0 fw-bold" style="color:var(--primary);">Cuộc trò chuyện</h5>
                        <div class="d-flex gap-1">
                            <button type="button" id="btnSoundToggle" class="btn btn-secondary btn-sm" onclick="NovaChatApp.toggleSound()" title="Bật/Tắt âm thanh thông báo">🔔</button>
                            <button type="button" class="btn btn-primary btn-sm" data-bs-toggle="modal" data-bs-target="#createGroupModal">+ Nhóm</button>
                        </div>
                    </div>
                    <input type="text" id="txtFilterConv" class="form-control form-control-sm" placeholder="Tìm cuộc trò chuyện..." />
                </div>
                <div id="convList" class="conv-scroll"></div>
            </aside>

            <!-- CỘT GIỮA: Khung tin nhắn Realtime SignalR -->
            <section id="chatDropZone" class="chat-pane-center">
                <div class="p-3 border-bottom d-flex justify-content-between align-items-center" style="background:var(--card);">
                    <div class="d-flex align-items-center gap-2">
                        <img id="chatHeaderAvatar" class="avatar-circle" src="Assets/images/avatar-default.svg" alt="" />
                        <div>
                            <div id="chatHeaderTitle" class="fw-bold">Chọn cuộc trò chuyện</div>
                            <div id="chatHeaderSub" class="small text-muted">NovaChat SignalR Realtime</div>
                        </div>
                    </div>
                    <div class="d-flex align-items-center gap-2">
                        <input type="text" id="txtSearchMsg" class="form-control form-control-sm" style="width:170px;" placeholder="Tìm tin nhắn..." />
                        <button type="button" class="btn btn-secondary btn-sm" onclick="NovaChatApp.searchMessages()">Tìm</button>
                    </div>
                </div>

                <!-- Thanh tin nhắn đã ghim (Pin) -->
                <div id="pinnedBar" class="pinned-bar">
                    <div id="pinnedText" class="text-truncate flex-grow-1"></div>
                    <button type="button" id="btnUnpinTop" class="btn btn-secondary btn-sm py-0 px-2" title="Bỏ ghim">✕</button>
                </div>

                <div class="px-3 pt-1">
                    <nc:Alert ID="ucAlert" runat="server" />
                </div>

                <div id="chatMessages" class="msg-stream"></div>
                <div id="typingIndicator" class="px-3 pb-1 small text-muted" style="min-height:18px;"></div>

                <!-- Thanh báo chặn -->
                <div id="blockedBanner" class="alert alert-danger m-2 py-2 small text-center" style="display:none;">
                    🚫 Cuộc trò chuyện này đang bị chặn. Hãy vào mục <strong>Bạn bè → Đã chặn</strong> để bỏ chặn nếu muốn nhắn tin lại.
                </div>

                <!-- Thanh đang trả lời trích dẫn (Reply / Quote) -->
                <div id="replyPreviewBar" class="reply-preview-bar">
                    <div class="text-truncate">
                        <strong>↩ Đang trả lời <span id="replyPreviewSender"></span>:</strong>
                        <span id="replyPreviewText" class="text-muted"></span>
                    </div>
                    <button type="button" class="btn btn-secondary btn-sm py-0 px-2" onclick="NovaChatApp.cancelReply()">✕</button>
                </div>

                <!-- Thanh xem trước ảnh/tệp chọn hoặc dán Ctrl+V -->
                <div id="pastePreviewBar" class="paste-preview-bar">
                    <img id="pastePreviewImg" src="" alt="" style="width:44px;height:44px;object-fit:cover;border-radius:6px;display:none;" />
                    <span id="fileSelectedName" class="small text-primary text-truncate flex-grow-1"></span>
                    <button type="button" class="btn btn-secondary btn-sm py-0 px-2" onclick="NovaChatApp.clearAttachment()">✕</button>
                </div>

                <div class="chat-composer" id="chatComposer">
                    <div id="emojiPickerPop" class="emoji-picker-pop"></div>
                    <label class="btn btn-secondary btn-sm mb-0" title="Đính kèm ảnh/tệp (hoặc kéo thả / dán Ctrl+V)" style="cursor:pointer;">
                        📎
                        <input type="file" id="fileAttachment" style="display:none;" />
                    </label>
                    <button type="button" class="btn btn-secondary btn-sm" onclick="NovaChatApp.toggleEmojiPicker()" title="Chọn biểu cảm Emoji">😀</button>
                    <textarea id="txtMessage" rows="1" class="form-control" style="resize:none;max-height:120px;overflow-y:auto;" placeholder="Nhập tin nhắn... (Enter gửi, Shift+Enter xuống dòng, Ctrl+V dán ảnh)"></textarea>
                    <button type="button" class="btn btn-primary" onclick="NovaChatApp.sendMessage()">Gửi ➤</button>
                </div>
            </section>

            <!-- CỘT PHẢI: Quản lý Nhóm + Thành viên + Kho Ảnh/Tệp chung -->
            <aside class="chat-pane-right">
                <div class="d-flex justify-content-between align-items-center mb-2">
                    <div class="btn-group btn-group-sm w-100">
                        <button type="button" id="btnRightMembers" class="btn btn-primary" onclick="NovaChatApp.switchRightTab('members')">👥 Thành viên</button>
                        <button type="button" id="btnRightMedia" class="btn btn-secondary" onclick="NovaChatApp.switchRightTab('media')">🖼️ Ảnh &amp; Tệp</button>
                    </div>
                </div>
                <div class="d-flex justify-content-between align-items-center mb-2">
                    <span class="small text-muted">Trạng thái kết nối:</span>
                    <span id="signalrBadge" class="badge badge-warning">Đang kết nối...</span>
                </div>

                <!-- Tab Thành viên & Quản lý Nhóm -->
                <div id="rightTabMembers">
                    <div id="groupManageBox" class="p-2 rounded border mb-3" style="display:none;background:var(--background);">
                        <div class="small fw-bold mb-2" style="color:var(--primary);">⚙️ Quản lý nhóm</div>
                        <div class="input-group input-group-sm mb-2">
                            <input type="text" id="txtRenameGroup" class="form-control" placeholder="Tên nhóm mới..." />
                            <button type="button" class="btn btn-primary" onclick="NovaChatApp.renameGroup()">Đổi tên</button>
                        </div>
                        <div class="input-group input-group-sm mb-2">
                            <select id="ddlAddMember" class="form-select"></select>
                            <button type="button" class="btn btn-success" onclick="NovaChatApp.addMember()">+ Thêm</button>
                        </div>
                        <div class="d-flex flex-column gap-1">
                            <button type="button" id="btnDisbandGroup" class="btn btn-danger btn-sm w-100" style="display:none;" onclick="NovaChatApp.disbandGroup()">💥 Giải tán nhóm (Trưởng nhóm)</button>
                            <button type="button" class="btn btn-secondary btn-sm w-100" onclick="NovaChatApp.leaveGroup()">🚪 Rời khỏi nhóm</button>
                        </div>
                    </div>

                    <div id="memberListBox" class="mb-3"></div>
                </div>

                <!-- Tab Kho Ảnh & Tệp chung -->
                <div id="rightTabMedia" style="display:none;">
                    <div class="small fw-bold mb-2">🖼️ Ảnh đã chia sẻ</div>
                    <div id="sharedImagesBox" class="media-grid mb-3"></div>
                    <div class="small fw-bold mb-2">📎 Tệp đính kèm</div>
                    <div id="sharedFilesBox" class="d-flex flex-column gap-2"></div>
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

        <!-- Bootstrap 5 Modal: Báo cáo tin nhắn / người dùng vi phạm -->
        <div class="modal fade" id="reportModal" tabindex="-1" aria-hidden="true">
            <div class="modal-dialog modal-dialog-centered">
                <div class="modal-content" style="background:var(--card);color:var(--foreground);">
                    <div class="modal-header">
                        <h5 class="modal-title fw-bold">🚩 Báo cáo vi phạm</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <div class="small mb-2">Đối tượng: <strong id="reportTargetName"></strong></div>
                        <div id="reportMsgPreview" class="p-2 rounded small mb-3" style="display:none;background:var(--muted);"></div>
                        <div class="mb-2">
                            <label class="form-label small fw-semibold">Chọn lý do vi phạm</label>
                            <select id="ddlReportReason" class="form-select form-select-sm">
                                <option value="Ngôn từ tục tĩu / xúc phạm người khác">🤬 Ngôn từ tục tĩu / xúc phạm người khác</option>
                                <option value="Spam tin nhắn / quảng cáo làm phiền">📢 Spam tin nhắn / quảng cáo làm phiền</option>
                                <option value="Nội dung phản cảm / không phù hợp">⚠️ Nội dung phản cảm / không phù hợp</option>
                                <option value="Giả mạo / lừa đảo">🕵️ Giả mạo / lừa đảo</option>
                            </select>
                        </div>
                        <div>
                            <label class="form-label small fw-semibold">Ghi chú thêm (tùy chọn)</label>
                            <textarea id="txtReportNote" rows="2" class="form-control form-control-sm" placeholder="Mô tả thêm chi tiết..."></textarea>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary btn-sm" data-bs-dismiss="modal">Hủy</button>
                        <button type="button" class="btn btn-danger btn-sm" onclick="NovaChatApp.submitReport()">🚩 Gửi báo cáo cho Admin</button>
                    </div>
                </div>
            </div>
        </div>

        <script src="Assets/js/chat.js"></script>
    </asp:Panel>
</asp:Content>
