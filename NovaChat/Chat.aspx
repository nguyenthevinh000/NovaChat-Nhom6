<%@ Page Title="Trò chuyện" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Chat.aspx.cs" Inherits="NovaChat.ChatPage" %>
<%@ Register Src="~/Controls/ucAlert.ascx" TagPrefix="nc" TagName="Alert" %>

<asp:Content ID="Head1" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .chat-shell { display: grid; grid-template-columns: 300px 1fr 290px; height: 100vh; background: var(--background); }
        .chat-shell.right-collapsed { grid-template-columns: 300px 1fr; }
        .chat-shell.right-collapsed .chat-pane-right { display: none; }
        .chat-pane-left, .chat-pane-right { background: var(--card); border-right: 1px solid var(--border); display: flex; flex-direction: column; overflow: hidden; }
        .chat-pane-right { border-right: none; border-left: 1px solid var(--border); padding: 14px; overflow-y: auto; }
        .chat-pane-center { display: flex; flex-direction: column; overflow: hidden; position: relative; }
        .chat-pane-center.drag-over::after { content: "Thả ảnh hoặc tệp vào đây để gửi"; position: absolute; inset: 12px; border: 3px dashed var(--primary); border-radius: 16px; background: rgba(0, 86, 140, 0.12); display: flex; align-items: center; justify-content: center; font-size: 18px; font-weight: 700; color: var(--primary); z-index: 50; pointer-events: none; }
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
        .paste-preview-bar { display: none; padding: 8px 14px; background: var(--muted); border-top: 1px solid var(--border); align-items: center; gap: 10px; font-size: 12.5px; }
        .paste-preview-list { display: flex; align-items: center; gap: 8px; overflow-x: auto; flex: 1; min-width: 0; padding: 2px 0; }
        .paste-thumb-item { position: relative; flex-shrink: 0; display: flex; align-items: center; gap: 6px; padding: 4px; border-radius: 8px; background: var(--card); border: 1px solid var(--border); }
        .paste-thumb-item img { width: 48px; height: 48px; object-fit: cover; border-radius: 6px; display: block; }
        .paste-thumb-file { max-width: 140px; font-size: 12px; padding: 0 6px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; color: var(--foreground); }
        .paste-thumb-remove { position: absolute; top: -6px; right: -6px; width: 18px; height: 18px; border-radius: 50%; border: none; background: var(--destructive); color: #fff; font-size: 11px; line-height: 1; display: inline-flex; align-items: center; justify-content: center; cursor: pointer; padding: 0; box-shadow: 0 1px 4px rgba(0,0,0,0.25); }
        .paste-thumb-remove:hover { filter: brightness(1.1); }
        .chat-composer { padding: 10px 14px; background: var(--card); border-top: 1px solid var(--border); display: flex; align-items: center; gap: 8px; position: relative; }
        .composer-icon-btn {
            width: 38px;
            height: 38px;
            flex-shrink: 0;
            border-radius: 50%;
            border: none;
            background: transparent;
            color: var(--muted-foreground);
            display: inline-flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            padding: 0;
            transition: background 0.15s, color 0.15s;
        }
        .composer-icon-btn:hover { background: var(--muted); color: var(--foreground); }
        .composer-input {
            flex: 1;
            min-width: 0;
            resize: none;
            min-height: 38px;
            max-height: 120px;
            overflow-y: auto;
            border-radius: 20px;
            padding: 8px 16px;
            line-height: 1.4;
        }
        .composer-send-btn {
            flex-shrink: 0;
            height: 38px;
            padding: 0 16px;
            border-radius: 20px;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            font-size: 14px;
            font-weight: 600;
        }
        .emoji-picker-pop { display: none; position: absolute; bottom: 62px; left: 52px; width: 344px; max-width: calc(100vw - 24px); box-sizing: border-box; background: var(--card); border: 1px solid var(--border); border-radius: 12px; padding: 10px; box-shadow: var(--shadow-lg); z-index: 80; grid-template-columns: repeat(8, minmax(0, 1fr)); gap: 4px; }
        .emoji-picker-pop.open { display: grid; }
        .emoji-cell { width: 100%; min-width: 0; border: none; background: transparent; font-size: 20px; line-height: 1.2; padding: 5px 0; border-radius: 6px; cursor: pointer; display: flex; align-items: center; justify-content: center; }
        .emoji-cell:hover { background: var(--accent); }
        .media-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 6px; }
        .media-thumb { width: 100%; aspect-ratio: 1/1; object-fit: cover; border-radius: 8px; border: 1px solid var(--border); }
        .right-tabs { display: flex; gap: 4px; background: var(--muted); padding: 3px; border-radius: 10px; width: 100%; }
        .right-tabs .btn { flex: 1; display: inline-flex; align-items: center; justify-content: center; gap: 6px; padding: 6px 8px; font-size: 12.5px; font-weight: 600; border-radius: 8px; border: none; box-shadow: none; background: transparent; color: var(--muted-foreground); }
        .right-tabs .btn-primary { background: var(--card); color: var(--foreground); box-shadow: 0 1px 4px rgba(15, 23, 42, 0.10); }
        .right-tabs .btn-secondary:hover { background: rgba(255, 255, 255, 0.45); color: var(--foreground); }
        .right-status-row { display: flex; justify-content: space-between; align-items: center; padding: 8px 0 10px; border-bottom: 1px solid var(--border); margin-bottom: 12px; }
        .conn-dot { display: inline-block; width: 7px; height: 7px; border-radius: 50%; background: #10b981; margin-right: 5px; vertical-align: middle; }
        .mobile-back-btn,
        .mobile-search-toggle { display: none; }
        .chat-header-info { min-width: 0; flex: 1; }
        .chat-header-search { display: flex; align-items: center; gap: 6px; }
        @media (max-width: 960px) {
            .chat-shell, .chat-shell.right-collapsed { grid-template-columns: 240px 1fr; }
            .chat-pane-right { position: fixed; top: 0; right: 0; bottom: 0; width: 290px; max-width: 85vw; z-index: 150; box-shadow: -8px 0 28px rgba(15, 23, 42, 0.18); }
            .chat-shell.right-collapsed .chat-pane-right { display: none; }
        }
        @media (max-width: 720px) {
            .chat-shell, .chat-shell.right-collapsed {
                position: fixed;
                top: 0;
                left: 0;
                right: 0;
                bottom: 60px;
                height: auto;
                grid-template-columns: 1fr;
                z-index: 10;
            }
            .chat-pane-left { border-right: none; }
            .chat-pane-center { display: none; }
            .chat-shell.mobile-chat-open .chat-pane-left { display: none; }
            .chat-shell.mobile-chat-open .chat-pane-center { display: flex; }
            .mobile-back-btn,
            .mobile-search-toggle {
                display: inline-flex;
                align-items: center;
                justify-content: center;
                width: 34px;
                height: 34px;
                padding: 0;
                flex-shrink: 0;
            }
            .chat-header-bar { padding: 10px 12px !important; gap: 8px; flex-wrap: wrap; }
            .chat-header-search {
                display: none;
                width: 100%;
                order: 10;
                padding-top: 8px;
                border-top: 1px solid var(--border);
            }
            .chat-header-bar.search-open .chat-header-search { display: flex; }
            .chat-header-search #txtSearchMsg { width: 100% !important; flex: 1; }
            .msg-stream { padding: 12px; gap: 10px; }
            .msg-row { max-width: 88%; }
            .msg-img { max-width: 210px; max-height: 200px; }
            .chat-composer { padding: 8px 10px; gap: 6px; }
            .composer-icon-btn { width: 34px; height: 34px; }
            .composer-send-btn { width: 38px; height: 38px; padding: 0; border-radius: 50%; justify-content: center; }
            .composer-send-btn span { display: none; }
            .emoji-picker-pop { left: 8px; right: 8px; width: auto; bottom: 56px; }
            .chat-pane-right { bottom: 60px; }
        }
    </style>
</asp:Content>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <asp:Panel ID="pnlChatWorkspace" runat="server" Visible="true">
        <div id="chatShell" class="chat-shell right-collapsed" data-userid="<%: CurrentUserId %>" data-fullname="<%: Server.HtmlEncode(CurrentUserFullName) %>">

            <aside class="chat-pane-left">
                <div class="p-3 border-bottom">
                    <div class="d-flex justify-content-between align-items-center gap-2 mb-2">
                        <h5 class="mb-0 fw-bold" style="font-size:16.5px;white-space:nowrap;color:var(--foreground);">Tin nhắn</h5>
                        <div class="d-flex align-items-center gap-1 flex-shrink-0">
                            <button type="button" id="btnSoundToggle" class="btn btn-secondary btn-sm" onclick="NovaChatApp.toggleSound()" title="Bật/Tắt âm thanh thông báo" style="width:32px;height:32px;padding:0;border-radius:8px;flex-shrink:0;"></button>
                            <button type="button" class="btn btn-primary btn-sm" data-bs-toggle="modal" data-bs-target="#createGroupModal" title="Tạo nhóm mới" style="height:32px;padding:0 10px;border-radius:8px;white-space:nowrap;display:inline-flex;align-items:center;gap:4px;font-size:12.5px;">
                                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round"><line x1="12" y1="5" x2="12" y2="19"/><line x1="5" y1="12" x2="19" y2="12"/></svg>
                                <span>Nhóm</span>
                            </button>
                        </div>
                    </div>
                    <div class="position-relative">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" style="position:absolute;left:10px;top:50%;transform:translateY(-50%);color:var(--muted-foreground);pointer-events:none;"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
                        <input type="text" id="txtFilterConv" class="form-control form-control-sm" style="padding-left:32px;border-radius:9px;" placeholder="Tìm cuộc trò chuyện..." />
                    </div>
                </div>
                <div id="convList" class="conv-scroll"></div>
            </aside>

            <section id="chatDropZone" class="chat-pane-center">
                <div id="chatHeaderBar" class="p-3 border-bottom d-flex justify-content-between align-items-center chat-header-bar" style="background:var(--card);">
                    <div class="d-flex align-items-center gap-2 chat-header-info">
                        <button type="button" id="btnMobileBack" class="btn btn-secondary btn-sm mobile-back-btn" onclick="NovaChatApp.closeMobileChat()" title="Quay lại danh sách" aria-label="Quay lại danh sách">
                            <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><line x1="19" y1="12" x2="5" y2="12"/><polyline points="12 19 5 12 12 5"/></svg>
                        </button>
                        <img id="chatHeaderAvatar" class="avatar-circle" src="Assets/images/avatar-default.svg" alt="" />
                        <div class="min-w-0">
                            <div id="chatHeaderTitle" class="fw-bold text-truncate">Chọn cuộc trò chuyện</div>
                            <div id="chatHeaderSub" class="small text-muted text-truncate">NovaChat SignalR Realtime</div>
                        </div>
                    </div>
                    <div class="chat-header-search">
                        <input type="text" id="txtSearchMsg" class="form-control form-control-sm" style="width:170px;" placeholder="Tìm tin nhắn..." />
                        <button type="button" class="btn btn-secondary btn-sm flex-shrink-0" onclick="NovaChatApp.searchMessages()">Tìm</button>
                    </div>
                    <div class="d-flex align-items-center gap-2 flex-shrink-0">
                        <button type="button" id="btnMobileSearch" class="btn btn-secondary btn-sm mobile-search-toggle" onclick="toggleMobileSearch()" title="Tìm tin nhắn" aria-label="Tìm tin nhắn">
                            <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
                        </button>
                        <button type="button" id="btnToggleRightPane" class="btn btn-secondary btn-sm" onclick="toggleRightPane()" title="Mở/Đóng thanh thông tin" aria-label="Mở/Đóng thanh thông tin" style="width:34px;height:34px;padding:0;">
                            <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><line x1="4" y1="6" x2="20" y2="6"/><line x1="4" y1="12" x2="20" y2="12"/><line x1="4" y1="18" x2="20" y2="18"/></svg>
                        </button>
                    </div>
                </div>

                <div id="pinnedBar" class="pinned-bar">
                    <div id="pinnedText" class="text-truncate flex-grow-1"></div>
                    <button type="button" id="btnUnpinTop" class="btn btn-secondary btn-sm py-0 px-2" title="Bỏ ghim">✕</button>
                </div>

                <div class="px-3 pt-1">
                    <nc:Alert ID="ucAlert" runat="server" />
                </div>

                <div id="chatMessages" class="msg-stream"></div>
                <div id="typingIndicator" class="px-3 pb-1 small text-muted" style="min-height:18px;"></div>

                <div id="blockedBanner" class="alert alert-danger m-2 py-2 small text-center" style="display:none;">
                    <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" style="vertical-align:-2px;margin-right:5px;"><circle cx="12" cy="12" r="10"/><line x1="4.93" y1="4.93" x2="19.07" y2="19.07"/></svg>Cuộc trò chuyện này đang bị chặn. Hãy vào mục <strong>Bạn bè → Đã chặn</strong> để bỏ chặn nếu muốn nhắn tin lại.
                </div>

                <div id="replyPreviewBar" class="reply-preview-bar">
                    <div class="text-truncate">
                        <strong>↩ Đang trả lời <span id="replyPreviewSender"></span>:</strong>
                        <span id="replyPreviewText" class="text-muted"></span>
                    </div>
                    <button type="button" class="btn btn-secondary btn-sm py-0 px-2" onclick="NovaChatApp.cancelReply()">✕</button>
                </div>

                <div id="pastePreviewBar" class="paste-preview-bar">
                    <div id="pastePreviewList" class="paste-preview-list"></div>
                    <button type="button" class="btn btn-secondary btn-sm py-1 px-2 flex-shrink-0" onclick="NovaChatApp.clearAttachment()" title="Xóa tất cả">Xóa tất cả</button>
                </div>

                <div class="chat-composer" id="chatComposer">
                    <div id="emojiPickerPop" class="emoji-picker-pop"></div>
                    <label class="composer-icon-btn mb-0" title="Đính kèm ảnh hoặc tệp">
                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round"><path d="M21.44 11.05l-9.19 9.19a6 6 0 0 1-8.49-8.49l9.19-9.19a4 4 0 0 1 5.66 5.66l-9.2 9.19a2 2 0 0 1-2.83-2.83l8.49-8.48"/></svg>
                        <input type="file" id="fileAttachment" multiple="multiple" style="display:none;" />
                    </label>
                    <button type="button" class="composer-icon-btn" onclick="NovaChatApp.toggleEmojiPicker()" title="Biểu cảm">
                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="10"/><path d="M8 14s1.5 2 4 2 4-2 4-2"/><line x1="9" y1="9" x2="9.01" y2="9"/><line x1="15" y1="9" x2="15.01" y2="9"/></svg>
                    </button>
                    <textarea id="txtMessage" rows="1" class="form-control composer-input" placeholder="Nhập tin nhắn..."></textarea>
                    <button type="button" class="btn btn-primary composer-send-btn" onclick="NovaChatApp.sendMessage()">
                        <span>Gửi</span>
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="22" y1="2" x2="11" y2="13"/><polygon points="22 2 15 22 11 13 2 9 22 2"/></svg>
                    </button>
                </div>
            </section>

            <aside class="chat-pane-right">
                <div class="d-flex justify-content-between align-items-center mb-3">
                    <span class="fw-bold" style="font-size:14.5px;color:var(--foreground);">Thông tin hội thoại</span>
                    <button type="button" class="btn btn-secondary btn-sm" onclick="toggleRightPane()" title="Ẩn thanh thông tin" style="width:28px;height:28px;padding:0;border-radius:8px;">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg>
                    </button>
                </div>
                <div class="right-tabs mb-1">
                    <button type="button" id="btnRightMembers" class="btn btn-primary" onclick="NovaChatApp.switchRightTab('members')">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M22 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/></svg>
                        <span>Thành viên</span>
                    </button>
                    <button type="button" id="btnRightMedia" class="btn btn-secondary" onclick="NovaChatApp.switchRightTab('media')">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="3" width="18" height="18" rx="2" ry="2"/><circle cx="8.5" cy="8.5" r="1.5"/><polyline points="21 15 16 10 5 21"/></svg>
                        <span>Ảnh &amp; Tệp</span>
                    </button>
                </div>
                <div class="right-status-row">
                    <span class="small text-muted">Trạng thái kết nối</span>
                    <span id="signalrBadge" class="badge badge-warning">Đang kết nối...</span>
                </div>

                <div id="rightTabMembers">
                    <div id="groupManageBox" class="p-2 rounded border mb-3" style="display:none;background:var(--background);">
                        <div class="small fw-bold mb-2 d-flex align-items-center gap-1" style="color:var(--primary);">
                            <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 1 1-2.83 2.83l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 1 1-4 0v-.09a1.65 1.65 0 0 0-1-1.51 1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 1 1-2.83-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 1 1 0-4h.09a1.65 1.65 0 0 0 1.51-1 1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 1 1 2.83-2.83l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 1 1 4 0v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 1 1 2.83 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9c.26.604.852.997 1.51 1H21a2 2 0 1 1 0 4h-.09c-.658.003-1.25.396-1.51 1z"/></svg>
                            <span>Quản lý nhóm</span>
                        </div>
                        <div class="input-group input-group-sm mb-2">
                            <input type="text" id="txtRenameGroup" class="form-control" placeholder="Tên nhóm mới..." />
                            <button type="button" class="btn btn-primary" onclick="NovaChatApp.renameGroup()">Đổi tên</button>
                        </div>
                        <div class="input-group input-group-sm mb-2">
                            <select id="ddlAddMember" class="form-select"></select>
                            <button type="button" class="btn btn-success" onclick="NovaChatApp.addMember()">+ Thêm</button>
                        </div>
                        <div class="d-flex flex-column gap-1">
                            <button type="button" id="btnDisbandGroup" class="btn btn-danger btn-sm w-100" style="display:none;" onclick="NovaChatApp.disbandGroup()">Giải tán nhóm</button>
                            <button type="button" class="btn btn-secondary btn-sm w-100" onclick="NovaChatApp.leaveGroup()">Rời khỏi nhóm</button>
                        </div>
                    </div>

                    <div id="memberListBox" class="mb-3"></div>
                </div>

                <div id="rightTabMedia" style="display:none;">
                    <div class="small fw-bold mb-2 d-flex align-items-center gap-1">
                        <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="3" width="18" height="18" rx="2" ry="2"/><circle cx="8.5" cy="8.5" r="1.5"/><polyline points="21 15 16 10 5 21"/></svg>
                        <span>Ảnh đã chia sẻ</span>
                    </div>
                    <div id="sharedImagesBox" class="media-grid mb-3"></div>
                    <div class="small fw-bold mb-2 d-flex align-items-center gap-1">
                        <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M21.44 11.05l-9.19 9.19a6 6 0 0 1-8.49-8.49l9.19-9.19a4 4 0 0 1 5.66 5.66l-9.2 9.19a2 2 0 0 1-2.83-2.83l8.49-8.48"/></svg>
                        <span>Tệp đính kèm</span>
                    </div>
                    <div id="sharedFilesBox" class="d-flex flex-column gap-2"></div>
                </div>
            </aside>
        </div>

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

        <div class="modal fade" id="reportModal" tabindex="-1" aria-hidden="true">
            <div class="modal-dialog modal-dialog-centered">
                <div class="modal-content" style="background:var(--card);color:var(--foreground);">
                    <div class="modal-header">
                        <h5 class="modal-title fw-bold d-inline-flex align-items-center gap-2"><svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M4 15s1-1 4-1 5 2 8 2 4-1 4-1V3s-1 1-4 1-5-2-8-2-4 1-4 1z"/><line x1="4" y1="22" x2="4" y2="15"/></svg><span>Báo cáo vi phạm</span></h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <div class="small mb-2">Đối tượng: <strong id="reportTargetName"></strong></div>
                        <div id="reportMsgPreview" class="p-2 rounded small mb-3" style="display:none;background:var(--muted);"></div>
                        <div class="mb-2">
                            <label class="form-label small fw-semibold">Chọn lý do vi phạm</label>
                            <select id="ddlReportReason" class="form-select form-select-sm">
                                <option value="Ngôn từ tục tĩu / xúc phạm người khác">Ngôn từ tục tĩu / xúc phạm người khác</option>
                                <option value="Spam tin nhắn / quảng cáo làm phiền">Spam tin nhắn / quảng cáo làm phiền</option>
                                <option value="Nội dung phản cảm / không phù hợp">Nội dung phản cảm / không phù hợp</option>
                                <option value="Giả mạo / lừa đảo">Giả mạo / lừa đảo</option>
                            </select>
                        </div>
                        <div>
                            <label class="form-label small fw-semibold">Ghi chú thêm (tùy chọn)</label>
                            <textarea id="txtReportNote" rows="2" class="form-control form-control-sm" placeholder="Mô tả thêm chi tiết..."></textarea>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary btn-sm" data-bs-dismiss="modal">Hủy</button>
                        <button type="button" class="btn btn-danger btn-sm d-inline-flex align-items-center gap-1" onclick="NovaChatApp.submitReport()"><svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M4 15s1-1 4-1 5 2 8 2 4-1 4-1V3s-1 1-4 1-5-2-8-2-4 1-4 1z"/><line x1="4" y1="22" x2="4" y2="15"/></svg><span>Gửi báo cáo cho Admin</span></button>
                    </div>
                </div>
            </div>
        </div>

        <script src="Assets/js/chat.js?v=7"></script>
        <script>
            function toggleRightPane() {
                var shell = document.getElementById("chatShell");
                if (!shell) return;
                shell.classList.toggle("right-collapsed");
            }
            function toggleMobileSearch() {
                var header = document.getElementById("chatHeaderBar");
                if (!header) return;
                header.classList.toggle("search-open");
                if (header.classList.contains("search-open")) {
                    var input = document.getElementById("txtSearchMsg");
                    if (input) input.focus();
                }
            }
        </script>
    </asp:Panel>
</asp:Content>
