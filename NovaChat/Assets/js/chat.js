(function () {
    let activeConvId = 0;
    let currentUserId = 0;
    let currentFullName = "";
    let conversationsCache = [];
    let messagesCache = [];
    let currentSearch = "";
    let chatHub = null;
    let signalrConnected = false;
    let typingTimeout = null;
    let lastTypingSent = 0;
    let replyToId = 0;
    let pendingFiles = [];
    let myGroupRole = "";
    let soundEnabled = localStorage.getItem("novachat-sound") !== "off";
    let hasMoreMessages = false;
    let loadingOlder = false;
    let fetchDebounceTimer = null;
    const MESSAGE_PAGE_SIZE = 50;

    const EMOJI_LIST = [
        "😀","😂","🤣","😊","😍","🥰","😎","🤩",
        "😅","😭","😡","😱","🤔","😴","🥳","🙏",
        "👍","👎","👏","🙌","🤝","❤️","🧡","💛",
        "💚","💙","💜","🔥","✨","🎉","💯","✅",
        "⭐","💡","📌","📎","📷","🎵","☕","🎓"
    ];

    const ICON_CROWN = '<svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" style="vertical-align:-1px;margin-right:3px;"><path d="M2 4l3 12h14l3-12-6 7-4-7-4 7-6-7z"/><line x1="5" y1="20" x2="19" y2="20"/></svg>';
    const ICON_STAR = '<svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" style="vertical-align:-1px;margin-right:2px;"><polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"/></svg>';
    const ICON_KEY = '<svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" style="vertical-align:-2px;"><path d="M21 2l-2 2m-7.61 7.61a5.5 5.5 0 1 1-7.778 7.778 5.5 5.5 0 0 1 7.777-7.777zm0 0L15.5 7.5m0 0l3 3L22 7l-3-3m-3.5 3.5L19 4"/></svg>';
    const ICON_X = '<svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" style="vertical-align:-2px;"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg>';
    const ICON_FLAG = '<svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" style="vertical-align:-2px;margin-right:2px;"><path d="M4 15s1-1 4-1 5 2 8 2 4-1 4-1V3s-1 1-4 1-5-2-8-2-4 1-4 1z"/><line x1="4" y1="22" x2="4" y2="15"/></svg>';
    const ICON_PAPERCLIP = '<svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" style="vertical-align:-2px;margin-right:4px;"><path d="M21.44 11.05l-9.19 9.19a6 6 0 0 1-8.49-8.49l9.19-9.19a4 4 0 0 1 5.66 5.66l-9.2 9.19a2 2 0 0 1-2.83-2.83l8.49-8.48"/></svg>';
    const ICON_PIN = '<svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" style="vertical-align:-2px;margin-right:2px;"><line x1="12" y1="17" x2="12" y2="22"/><path d="M5 17h14v-1.76a2 2 0 0 0-1.11-1.79l-1.78-.9A2 2 0 0 1 15 10.76V6h1a2 2 0 0 0 0-4H8a2 2 0 0 0 0 4h1v4.76a2 2 0 0 1-1.11 1.79l-1.78.9A2 2 0 0 0 5 15.24Z"/></svg>';
    const ICON_TRASH = '<svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" style="vertical-align:-2px;margin-right:2px;"><polyline points="3 6 5 6 21 6"/><path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"/></svg>';
    const ICON_REPLY = '<svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" style="vertical-align:-2px;margin-right:2px;"><polyline points="9 17 4 12 9 7"/><path d="M20 18v-2a4 4 0 0 0-4-4H4"/></svg>';
    const ICON_CHECK = '<svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" style="vertical-align:-2px;margin-right:2px;"><polyline points="20 6 9 17 4 12"/></svg>';
    const ICON_CHECK_DOUBLE = '<svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" style="vertical-align:-2px;margin-right:2px;"><path d="M18 6L7 17l-5-5"/><path d="M22 10l-7.5 7.5L13 16"/></svg>';

    function $(id) { return document.getElementById(id); }

    function escapeHtml(str) {
        if (!str) return "";
        return String(str)
            .replace(/&/g, "&amp;")
            .replace(/</g, "&lt;")
            .replace(/>/g, "&gt;")
            .replace(/"/g, "&quot;")
            .replace(/'/g, "&#39;");
    }

    // Âm thanh thông báo tin mới (Web Audio API - không cần file mp3, chạy offline 100%)
    function playNotificationSound() {
        if (!soundEnabled) return;
        try {
            const AudioCtx = window.AudioContext || window.webkitAudioContext;
            if (!AudioCtx) return;
            const ctx = new AudioCtx();
            const osc = ctx.createOscillator();
            const gain = ctx.createGain();
            osc.type = "sine";
            osc.frequency.setValueAtTime(880, ctx.currentTime);
            osc.frequency.exponentialRampToValueAtTime(1320, ctx.currentTime + 0.08);
            gain.gain.setValueAtTime(0.12, ctx.currentTime);
            gain.gain.exponentialRampToValueAtTime(0.001, ctx.currentTime + 0.22);
            osc.connect(gain);
            gain.connect(ctx.destination);
            osc.start();
            osc.stop(ctx.currentTime + 0.22);
        } catch (e) { }
    }

    async function apiGet(params) {
        const qs = new URLSearchParams(params).toString();
        const res = await fetch("Handlers/ChatHandler.ashx?" + qs, { credentials: "same-origin" });
        return await res.json();
    }

    async function apiPost(formData) {
        const res = await fetch("Handlers/ChatHandler.ashx", { method: "POST", body: formData, credentials: "same-origin" });
        return await res.json();
    }

    function updateRailBadges() {
        apiGet({ action: "unreadsummary" }).then(d => {
            if (!d || !d.ok) return;
            const chatBadge = document.querySelector("span[id$='lblChatBadge']");
            if (chatBadge) {
                chatBadge.style.display = d.unreadMessages > 0 ? "inline-block" : "none";
                chatBadge.textContent = d.unreadMessages > 99 ? "99+" : String(d.unreadMessages);
            }
            const friendBadge = document.querySelector("span[id$='lblFriendBadge']");
            if (friendBadge) {
                friendBadge.style.display = d.pendingFriends > 0 ? "inline-block" : "none";
                friendBadge.textContent = d.pendingFriends > 99 ? "99+" : String(d.pendingFriends);
            }
        }).catch(() => { });
    }

    function scheduleFetchMessages(deltaOnly) {
        clearTimeout(fetchDebounceTimer);
        fetchDebounceTimer = setTimeout(function () {
            if (deltaOnly) fetchNewMessages();
            else fetchMessages();
        }, 120);
    }

    function initSignalR() {
        const badge = $("signalrBadge");
        if (!window.jQuery || !jQuery.connection || !jQuery.connection.chatHub) {
            if (badge) { badge.textContent = "AJAX Mode"; badge.className = "badge badge-primary"; }
            return;
        }

        chatHub = jQuery.connection.chatHub;

        chatHub.client.receiveMessage = function (msg) {
            const isFromOther = msg && msg.SenderId !== currentUserId;
            if (isFromOther) playNotificationSound();

            if (msg && msg.ConversationId === activeConvId && !currentSearch) {
                msg.IsMine = !isFromOther;
                appendOrReplaceMessage(msg);
                scrollBottom();
                if (isFromOther) scheduleFetchMessages(true); // cập nhật trạng thái Đã xem qua delta afterId
                if (msg.MessageType === "Image" || msg.MessageType === "File") loadSharedMedia(activeConvId);
            }
            loadConversations();
            updateRailBadges();
        };

        chatHub.client.messageRecalled = function (cid) {
            if (cid === activeConvId) { scheduleFetchMessages(false); loadSharedMedia(cid); }
            loadConversations();
        };

        chatHub.client.pinUpdated = function (cid) {
            if (cid === activeConvId) scheduleFetchMessages(false);
        };

        chatHub.client.conversationRead = function (cid) {
            if (cid === activeConvId) scheduleFetchMessages(false);
        };

        chatHub.client.reactionUpdated = function (cid) {
            if (cid === activeConvId) scheduleFetchMessages(false);
        };

        chatHub.client.groupUpdated = function (cid) {
            loadConversations();
            if (cid === activeConvId) {
                scheduleFetchMessages(false);
                loadMembers(cid);
            }
        };

        chatHub.client.userTyping = function (cid, fullName) {
            if (cid !== activeConvId) return;
            const el = $("typingIndicator");
            if (!el) return;
            el.textContent = fullName + " đang nhập tin nhắn...";
            clearTimeout(typingTimeout);
            typingTimeout = setTimeout(function () { el.textContent = ""; }, 2200);
        };

        jQuery.connection.hub.start().done(function () {
            signalrConnected = true;
            if (badge) { badge.innerHTML = "<span class='conn-dot'></span>Trực tuyến"; badge.className = "badge badge-success"; }
            if (activeConvId > 0) chatHub.server.joinConversation(activeConvId);
        }).fail(function () {
            if (badge) { badge.textContent = "AJAX Polling"; badge.className = "badge badge-warning"; }
        });
    }

    async function loadConversations() {
        const data = await apiGet({ action: "conversations" });
        if (!data.ok) return;
        conversationsCache = data.items || [];
        renderConversations();

        if (activeConvId === 0) {
            const urlCid = parseInt(new URLSearchParams(window.location.search).get("cid") || "0", 10);
            if (urlCid > 0 && conversationsCache.some(c => c.ConversationId === urlCid)) {
                selectConversation(urlCid, true);
            } else if (conversationsCache.length > 0) {
                selectConversation(conversationsCache[0].ConversationId, false);
            }
        } else {
            const activeConv = conversationsCache.find(c => c.ConversationId === activeConvId);
            if (activeConv) {
                $("chatHeaderTitle").textContent = activeConv.Title;
                $("chatHeaderSub").textContent = activeConv.IsGroup
                    ? (activeConv.MemberCount + " thành viên")
                    : (activeConv.IsOnline ? "Đang hoạt động" : "Ngoại tuyến");
            }
        }
    }

    function renderConversations() {
        const el = $("convList");
        if (!el) return;
        const kw = ($("txtFilterConv") ? $("txtFilterConv").value : "").trim().toLowerCase();
        const items = conversationsCache.filter(c => !kw || (c.Title || "").toLowerCase().includes(kw));

        if (items.length === 0) {
            el.innerHTML = '<div class="p-3 text-center text-muted small">Chưa có cuộc trò chuyện nào.</div>';
            return;
        }

        el.innerHTML = items.map(c => {
            const active = c.ConversationId === activeConvId ? "active" : "";
            const dot = !c.IsGroup ? `<span class="status-dot ${c.IsOnline ? "online" : ""}"></span>` : "";
            const unread = c.UnreadCount > 0 ? `<span class="badge bg-danger rounded-pill">${c.UnreadCount}</span>` : "";
            return `
                <div class="conv-item ${active}" onclick="NovaChatApp.selectConversation(${c.ConversationId}, true)">
                    <div class="dot-wrap">
                        <img class="avatar-circle" src="${escapeHtml(c.AvatarUrl)}" alt="" />
                        ${dot}
                    </div>
                    <div class="flex-grow-1 overflow-hidden">
                        <div class="fw-semibold text-truncate small">${escapeHtml(c.Title)}</div>
                        <div class="text-muted text-truncate" style="font-size:12px;">${escapeHtml(c.LastMessage || "Bắt đầu trò chuyện...")}</div>
                    </div>
                    ${unread}
                </div>`;
        }).join("");
    }

    function closeMobileChat() {
        const shell = $("chatShell");
        if (shell) {
            shell.classList.remove("mobile-chat-open");
            shell.classList.add("right-collapsed");
        }
    }

    async function selectConversation(cid, openOnMobile) {
        if (signalrConnected && chatHub && activeConvId > 0 && activeConvId !== cid) {
            chatHub.server.leaveConversation(activeConvId);
        }
        activeConvId = cid;
        currentSearch = "";
        cancelReply();
        clearAttachment();
        if ($("txtSearchMsg")) $("txtSearchMsg").value = "";
        if ($("typingIndicator")) $("typingIndicator").textContent = "";

        if (openOnMobile) {
            const shell = $("chatShell");
            if (shell) shell.classList.add("mobile-chat-open");
        }

        if (signalrConnected && chatHub) chatHub.server.joinConversation(cid);

        renderConversations();
        const conv = conversationsCache.find(c => c.ConversationId === cid);
        if (conv) {
            $("chatHeaderTitle").textContent = conv.Title;
            $("chatHeaderSub").textContent = conv.IsGroup
                ? (conv.MemberCount + " thành viên")
                : (conv.IsOnline ? "Đang hoạt động" : "Ngoại tuyến");
            $("chatHeaderAvatar").src = conv.AvatarUrl;
            const grpBox = $("groupManageBox");
            if (grpBox) grpBox.style.display = conv.IsGroup ? "block" : "none";
            if ($("txtRenameGroup")) $("txtRenameGroup").value = conv.IsGroup ? conv.Title : "";
        }

        await fetchMessages();
        await loadMembers(cid);
        await loadSharedMedia(cid);
        await loadConversations();
        updateRailBadges();
    }

    async function loadMembers(cid) {
        const data = await apiGet({ action: "members", cid: cid });
        const box = $("memberListBox");
        if (!box || !data.ok) return;

        myGroupRole = data.myRole || "";
        const isOwner = (myGroupRole === "Owner");
        const canKick = (myGroupRole === "Owner" || myGroupRole === "Admin");
        const conv = conversationsCache.find(c => c.ConversationId === cid);
        const isGroup = conv && conv.IsGroup;

        // Cập nhật lại nút Thu hồi trên danh sách tin nhắn nếu vai trò Trưởng/Phó nhóm thay đổi
        if (messagesCache.length > 0) {
            renderMessageStream(false);
        }

        const disbandBtn = $("btnDisbandGroup");
        if (disbandBtn) disbandBtn.style.display = (isGroup && isOwner) ? "block" : "none";

        function roleBadge(role) {
            if (!isGroup) return "";
            if (role === "Owner") return `<span class="badge badge-warning">${ICON_CROWN}Trưởng nhóm</span>`;
            if (role === "Admin") return `<span class="badge badge-primary">${ICON_STAR}Phó nhóm</span>`;
            return '<span class="text-muted">Thành viên</span>';
        }

        box.innerHTML = (data.members || []).map(m => {
            const safeNameAttr = escapeHtml(m.FullName);
            const canKickThis = isGroup && m.UserId !== currentUserId && m.Role !== "Owner" && (isOwner || (canKick && m.Role !== "Admin"));
            return `
            <div class="d-flex align-items-center justify-content-between py-2 border-bottom">
                <div class="d-flex align-items-center gap-2 overflow-hidden">
                    <div class="dot-wrap">
                        <img class="avatar-circle avatar-sm" src="${escapeHtml(m.AvatarUrl)}" alt="" />
                        <span class="status-dot ${m.IsOnline ? "online" : ""}"></span>
                    </div>
                    <div class="overflow-hidden">
                        <div class="fw-semibold small text-truncate">${safeNameAttr}</div>
                        <div style="font-size:11px;">@${escapeHtml(m.Username)} ${roleBadge(m.Role)}</div>
                    </div>
                </div>
                <div class="d-flex gap-1">
                    ${(isGroup && isOwner && m.UserId !== currentUserId)
                        ? `<button type="button" class="msg-tool-btn" title="${m.Role === "Admin" ? "Gỡ Phó nhóm" : "Bổ nhiệm Phó nhóm"}" data-action="toggle-deputy" data-uid="${m.UserId}" data-name="${safeNameAttr}" data-is-admin="${m.Role === "Admin" ? "1" : "0"}">${ICON_STAR}</button>
                           <button type="button" class="msg-tool-btn" title="Chuyển quyền Trưởng nhóm" data-action="transfer-owner" data-uid="${m.UserId}" data-name="${safeNameAttr}">${ICON_KEY}</button>` : ""}
                    ${canKickThis
                        ? `<button type="button" class="msg-tool-btn text-danger" title="Mời rời nhóm" data-action="remove-member" data-uid="${m.UserId}" data-name="${safeNameAttr}">${ICON_X}</button>` : ""}
                    ${m.UserId !== currentUserId
                        ? `<button type="button" class="msg-tool-btn" title="Báo cáo vi phạm" data-action="report-user" data-uid="${m.UserId}" data-name="${safeNameAttr}">${ICON_FLAG}</button>` : ""}
                </div>
            </div>`;
        }).join("");

        const ddl = $("ddlAddMember");
        if (ddl) {
            const addable = data.addableFriends || [];
            ddl.innerHTML = addable.length === 0
                ? '<option value="">-- Không còn bạn để thêm --</option>'
                : '<option value="">-- Chọn bạn thêm vào nhóm --</option>' + addable.map(u =>
                    `<option value="${u.UserId}">${escapeHtml(u.FullName)} (@${escapeHtml(u.Username)})</option>`
                ).join("");
        }
    }

    async function loadSharedMedia(cid) {
        const data = await apiGet({ action: "media", cid: cid });
        if (!data.ok) return;
        const items = data.items || [];
        const imgs = items.filter(x => x.MessageType === "Image");
        const files = items.filter(x => x.MessageType === "File");

        const imgBox = $("sharedImagesBox");
        if (imgBox) {
            imgBox.innerHTML = imgs.length === 0
                ? '<div class="small text-muted" style="grid-column:span 3;">Chưa có ảnh nào.</div>'
                : imgs.map(i => `<a href="${escapeHtml(i.AttachmentUrl)}" target="_blank"><img class="media-thumb" src="${escapeHtml(i.AttachmentUrl)}" title="${escapeHtml(i.SenderName)} • ${escapeHtml(i.SentAtFormatted)}" /></a>`).join("");
        }

        const fileBox = $("sharedFilesBox");
        if (fileBox) {
            fileBox.innerHTML = files.length === 0
                ? '<div class="small text-muted">Chưa có tệp nào.</div>'
                : files.map(f => `<a class="p-2 rounded border small text-decoration-none text-truncate" href="${escapeHtml(f.AttachmentUrl)}" target="_blank" download>${ICON_PAPERCLIP}${escapeHtml(f.AttachmentName)}<div class="text-muted" style="font-size:10.5px;">${escapeHtml(f.SenderName)} • ${escapeHtml(f.SentAtFormatted)}</div></a>`).join("");
        }
    }

    function renderMessageStream(shouldScrollBottom) {
        const box = $("chatMessages");
        if (!box) return;
        if (messagesCache.length === 0) {
            box.innerHTML = '<div class="text-center text-muted mt-5 small">Chưa có tin nhắn nào. Hãy gửi lời chào đầu tiên!</div>';
            return;
        }
        const loadMoreHtml = hasMoreMessages
            ? `<div class="text-center my-2"><button type="button" class="btn btn-secondary btn-sm" data-action="load-older">Xem tin nhắn cũ hơn</button></div>`
            : "";
        box.innerHTML = loadMoreHtml + messagesCache.map(renderMessageHtml).join("");
        if (shouldScrollBottom) scrollBottom();
    }

    async function fetchMessages() {
        if (!activeConvId) return;
        const data = await apiGet({ action: "messages", cid: activeConvId, afterId: 0, limit: MESSAGE_PAGE_SIZE, q: currentSearch });
        if (!data.ok) return;

        const blocked = !!data.isBlocked;
        if ($("blockedBanner")) $("blockedBanner").style.display = blocked ? "block" : "none";
        if ($("chatComposer")) $("chatComposer").style.display = blocked ? "none" : "flex";

        messagesCache = data.messages || [];
        hasMoreMessages = !!data.hasMore;
        renderPinnedBanner();
        renderMessageStream(true);
    }

    async function fetchNewMessages() {
        if (!activeConvId || currentSearch) return;
        const lastId = messagesCache.length > 0 ? messagesCache[messagesCache.length - 1].MessageId : 0;
        if (lastId <= 0) {
            await fetchMessages();
            return;
        }
        const data = await apiGet({ action: "messages", cid: activeConvId, afterId: lastId, limit: MESSAGE_PAGE_SIZE });
        if (!data.ok) return;
        const incoming = data.messages || [];
        if (incoming.length > 0) {
            incoming.forEach(appendOrReplaceMessage);
            renderPinnedBanner();
            scrollBottom();
        }
    }

    async function loadOlderMessages() {
        if (!activeConvId || loadingOlder || !hasMoreMessages || messagesCache.length === 0) return;
        loadingOlder = true;
        const box = $("chatMessages");
        const prevHeight = box ? box.scrollHeight : 0;
        const oldestId = messagesCache[0].MessageId;
        try {
            const data = await apiGet({
                action: "messages",
                cid: activeConvId,
                afterId: 0,
                beforeId: oldestId,
                limit: MESSAGE_PAGE_SIZE,
                q: currentSearch
            });
            if (!data.ok) return;
            const older = data.messages || [];
            hasMoreMessages = !!data.hasMore;
            if (older.length > 0) {
                const existingIds = new Set(messagesCache.map(m => m.MessageId));
                const freshOlder = older.filter(m => !existingIds.has(m.MessageId));
                messagesCache = freshOlder.concat(messagesCache);
            }
            renderPinnedBanner();
            renderMessageStream(false);
            if (box) box.scrollTop = box.scrollHeight - prevHeight;
        } finally {
            loadingOlder = false;
        }
    }

    function renderPinnedBanner() {
        const bar = $("pinnedBar");
        if (!bar) return;
        const pinned = messagesCache.filter(m => m.IsPinned && !m.IsRecalled);
        if (pinned.length === 0) {
            bar.style.display = "none";
            return;
        }
        const latest = pinned[pinned.length - 1];
        bar.style.display = "flex";
        const preview = latest.Content || (latest.MessageType === "Image" ? "[Hình ảnh]" : "[Tệp đính kèm]");
        $("pinnedText").innerHTML = `${ICON_PIN}<strong>Tin đã ghim (${pinned.length}):</strong> ${escapeHtml(latest.SenderName)}: ${escapeHtml(preview)}`;
        $("pinnedText").onclick = function () { scrollToMessage(latest.MessageId); };
        $("btnUnpinTop").onclick = function (e) { e.stopPropagation(); pinMessage(latest.MessageId); };
    }

    function scrollToMessage(mid) {
        const el = document.getElementById("msg-" + mid);
        if (!el) return;
        el.scrollIntoView({ behavior: "smooth", block: "center" });
        el.classList.add("highlight");
        setTimeout(() => el.classList.remove("highlight"), 1600);
    }

    function appendOrReplaceMessage(m) {
        const box = $("chatMessages");
        if (!box) return;
        if (box.querySelector(".text-center")) box.innerHTML = "";
        const idx = messagesCache.findIndex(x => x.MessageId === m.MessageId);
        if (idx >= 0) messagesCache[idx] = m; else messagesCache.push(m);
        const existing = document.getElementById("msg-" + m.MessageId);
        const html = renderMessageHtml(m);
        if (existing) existing.outerHTML = html;
        else box.insertAdjacentHTML("beforeend", html);
    }

    function renderMessageHtml(m) {
        if (m.MessageType === "System") {
            return `<div id="msg-${m.MessageId}" class="msg-row system"><span class="badge badge-primary">${escapeHtml(m.Content)}</span></div>`;
        }
        const mine = m.IsMine ? "mine" : "";
        let quoteHtml = "";
        if (m.ReplyToMessageId && !m.IsRecalled) {
            quoteHtml = `<div class="msg-quote" data-action="scroll-msg" data-mid="${m.ReplyToMessageId}"><strong>${ICON_REPLY}${escapeHtml(m.ReplySenderName)}</strong><div class="text-truncate">${escapeHtml(m.ReplyContent)}</div></div>`;
        }

        let body = "";
        if (m.IsRecalled) {
            body = `<div class="msg-recalled">${escapeHtml(m.Content || "Tin nhắn đã được thu hồi")}</div>`;
        } else {
            if (m.Content) body += `<div style="white-space:pre-wrap;word-break:break-word;">${escapeHtml(m.Content)}</div>`;
            if (m.MessageType === "Image" && m.AttachmentUrl) {
                body += `<a href="${escapeHtml(m.AttachmentUrl)}" target="_blank"><img class="msg-img" src="${escapeHtml(m.AttachmentUrl)}" alt="img" /></a>`;
            } else if (m.MessageType === "File" && m.AttachmentUrl) {
                body += `<a class="msg-file" href="${escapeHtml(m.AttachmentUrl)}" target="_blank" download>${ICON_PAPERCLIP}${escapeHtml(m.AttachmentName || "Tệp đính kèm")}</a>`;
            }
        }

        const pinTag = m.IsPinned ? `<span title="Đã ghim">${ICON_PIN}</span>` : "";
        const seenHtml = (m.IsMine && !m.IsRecalled)
            ? ((m.SeenByNames && m.SeenByNames.length > 0)
                ? `<span title="Đã xem bởi: ${escapeHtml(m.SeenByNames.join(', '))}">${ICON_CHECK_DOUBLE}Đã xem</span>`
                : `<span>${ICON_CHECK}Đã gửi</span>`)
            : "";

        const reactions = (m.Reactions && m.Reactions.length > 0)
            ? `<div class="react-bar">` + m.Reactions.map(r =>
                `<button type="button" class="react-chip ${r.ReactedByMe ? "me" : ""}" data-action="react" data-mid="${m.MessageId}" data-emoji="${escapeHtml(r.Emoji)}">${escapeHtml(r.Emoji)} ${r.Count}</button>`
            ).join("") + `</div>` : "";

        const activeConv = conversationsCache.find(c => c.ConversationId === activeConvId);
        const isModInGroup = activeConv && activeConv.IsGroup && (myGroupRole === "Owner" || myGroupRole === "Admin");
        const safeSnippetAttr = escapeHtml((m.Content || "[" + m.MessageType + "]").slice(0, 80));
        const safeSenderAttr = escapeHtml(m.SenderName);

        const recallBtn = (!m.IsRecalled && (m.IsMine || isModInGroup))
            ? `<button type="button" class="msg-tool-btn" data-action="recall" data-mid="${m.MessageId}">${m.IsMine ? "Thu hồi" : ICON_TRASH + "Xóa/Thu hồi"}</button>` : "";
        const reportBtn = (!m.IsMine && !m.IsRecalled)
            ? `<button type="button" class="msg-tool-btn text-danger" data-action="report" data-uid="${m.SenderId}" data-sender="${safeSenderAttr}" data-mid="${m.MessageId}" data-snippet="${safeSnippetAttr}">${ICON_FLAG}Báo cáo</button>` : "";

        return `
            <div id="msg-${m.MessageId}" class="msg-row ${mine}">
                ${!m.IsMine ? `<img class="avatar-circle avatar-sm" src="${escapeHtml(m.SenderAvatar)}" alt="" />` : ""}
                <div>
                    <div class="msg-bubble">
                        <div class="msg-sender">${safeSenderAttr}</div>
                        ${quoteHtml}
                        ${body}
                        <div class="msg-time"><span>${pinTag} ${escapeHtml(m.SentAtFormatted)}</span>${seenHtml}</div>
                    </div>
                    ${reactions}
                    ${!m.IsRecalled ? `
                    <div class="msg-tools">
                        <button type="button" class="msg-tool-btn" data-action="react" data-mid="${m.MessageId}" data-emoji="👍">👍</button>
                        <button type="button" class="msg-tool-btn" data-action="react" data-mid="${m.MessageId}" data-emoji="❤️">❤️</button>
                        <button type="button" class="msg-tool-btn" data-action="react" data-mid="${m.MessageId}" data-emoji="😂">😂</button>
                        <button type="button" class="msg-tool-btn" data-action="reply" data-mid="${m.MessageId}" data-sender="${safeSenderAttr}" data-snippet="${safeSnippetAttr}">${ICON_REPLY}Trả lời</button>
                        <button type="button" class="msg-tool-btn" data-action="pin" data-mid="${m.MessageId}">${m.IsPinned ? "Bỏ ghim" : ICON_PIN + "Ghim"}</button>
                        ${recallBtn}
                        ${reportBtn}
                    </div>` : ""}
                </div>
            </div>`;
    }

    function scrollBottom() {
        const box = $("chatMessages");
        if (box) box.scrollTop = box.scrollHeight;
    }

    function startReply(mid, sender, snippet) {
        replyToId = mid;
        $("replyPreviewSender").textContent = sender;
        $("replyPreviewText").textContent = snippet;
        $("replyPreviewBar").style.display = "flex";
        $("txtMessage").focus();
    }

    function cancelReply() {
        replyToId = 0;
        if ($("replyPreviewBar")) $("replyPreviewBar").style.display = "none";
    }

    function renderAttachmentPreview() {
        const bar = $("pastePreviewBar");
        const list = $("pastePreviewList");
        if (!bar || !list) return;
        if (pendingFiles.length === 0) {
            bar.style.display = "none";
            list.innerHTML = "";
            return;
        }
        bar.style.display = "flex";
        list.innerHTML = "";
        pendingFiles.forEach(function (file, idx) {
            const item = document.createElement("div");
            item.className = "paste-thumb-item";

            if (file.type && file.type.startsWith("image/")) {
                const img = document.createElement("img");
                img.src = URL.createObjectURL(file);
                img.alt = file.name || "image";
                item.appendChild(img);
            } else {
                const span = document.createElement("span");
                span.className = "paste-thumb-file";
                span.textContent = file.name || "file";
                item.appendChild(span);
            }

            const btn = document.createElement("button");
            btn.type = "button";
            btn.className = "paste-thumb-remove";
            btn.title = "Bỏ tệp này";
            btn.textContent = "×";
            btn.addEventListener("click", function () {
                removeAttachmentAt(idx);
            });
            item.appendChild(btn);

            list.appendChild(item);
        });
    }

    function addAttachmentFiles(fileList) {
        if (!fileList || fileList.length === 0) return;
        for (let i = 0; i < fileList.length; i++) {
            const f = fileList[i];
            if (f) pendingFiles.push(f);
        }
        renderAttachmentPreview();
    }

    function removeAttachmentAt(index) {
        if (index < 0 || index >= pendingFiles.length) return;
        pendingFiles.splice(index, 1);
        if (pendingFiles.length === 0 && $("fileAttachment")) {
            $("fileAttachment").value = "";
        }
        renderAttachmentPreview();
    }

    function clearAttachment() {
        pendingFiles = [];
        if ($("fileAttachment")) $("fileAttachment").value = "";
        if ($("pastePreviewBar")) $("pastePreviewBar").style.display = "none";
        if ($("pastePreviewList")) $("pastePreviewList").innerHTML = "";
    }

    function compressImageIfNeeded(file) {
        return new Promise(function (resolve) {
            if (!file || !file.type || !file.type.startsWith("image/") || file.type === "image/gif") {
                resolve(file);
                return;
            }
            const MAX_DIM = 1920;
            const SIZE_THRESHOLD = 1024 * 1024; // nén ảnh > 1MB hoặc kích thước > 1920px
            const img = new Image();
            const url = URL.createObjectURL(file);
            img.onload = function () {
                URL.revokeObjectURL(url);
                let w = img.naturalWidth || img.width;
                let h = img.naturalHeight || img.height;
                const needsResize = w > MAX_DIM || h > MAX_DIM;
                if (!needsResize && file.size <= SIZE_THRESHOLD) {
                    resolve(file);
                    return;
                }
                if (needsResize) {
                    const ratio = Math.min(MAX_DIM / w, MAX_DIM / h);
                    w = Math.round(w * ratio);
                    h = Math.round(h * ratio);
                }
                const canvas = document.createElement("canvas");
                canvas.width = w;
                canvas.height = h;
                const ctx = canvas.getContext("2d");
                ctx.drawImage(img, 0, 0, w, h);
                canvas.toBlob(function (blob) {
                    if (!blob || blob.size >= file.size) {
                        resolve(file);
                        return;
                    }
                    const baseName = (file.name || "image").replace(/\.[^.]+$/, "");
                    const compressed = new File([blob], baseName + ".jpg", { type: "image/jpeg" });
                    resolve(compressed);
                }, "image/jpeg", 0.82);
            };
            img.onerror = function () {
                URL.revokeObjectURL(url);
                resolve(file);
            };
            img.src = url;
        });
    }

    async function sendMessage() {
        if (!activeConvId) return;
        const input = $("txtMessage");
        const text = (input.value || "").trim();
        const filesToSend = pendingFiles.slice();
        if (!text && filesToSend.length === 0) return;

        const currentReplyId = replyToId;
        input.value = "";
        input.style.height = "auto";
        cancelReply();
        clearAttachment();

        let sentAnyMedia = false;
        let lastError = "";

        if (filesToSend.length === 0) {
            const fd = new FormData();
            fd.append("action", "send");
            fd.append("cid", activeConvId);
            fd.append("content", text);
            if (currentReplyId > 0) fd.append("replyToId", currentReplyId);
            const data = await apiPost(fd);
            if (data.ok && data.message) {
                data.message.IsMine = true;
                appendOrReplaceMessage(data.message);
                scrollBottom();
                loadConversations();
            } else if (data.error) {
                lastError = data.error;
            }
        } else {
            for (let i = 0; i < filesToSend.length; i++) {
                const f = await compressImageIfNeeded(filesToSend[i]);
                const fd = new FormData();
                fd.append("action", "send");
                fd.append("cid", activeConvId);
                fd.append("content", i === 0 ? text : "");
                if (i === 0 && currentReplyId > 0) fd.append("replyToId", currentReplyId);
                fd.append("file", f, f.name || ("pasted-image-" + (i + 1) + ".jpg"));

                const data = await apiPost(fd);
                if (data.ok && data.message) {
                    data.message.IsMine = true;
                    appendOrReplaceMessage(data.message);
                    if (data.message.MessageType === "Image" || data.message.MessageType === "File") {
                        sentAnyMedia = true;
                    }
                } else if (data.error) {
                    lastError = data.error;
                }
            }
            scrollBottom();
            loadConversations();
            if (sentAnyMedia) loadSharedMedia(activeConvId);
        }

        if (lastError) alert(lastError);
    }

    async function recall(mid) {
        if (!confirm("Thu hồi tin nhắn này?")) return;
        const fd = new FormData();
        fd.append("action", "recall");
        fd.append("mid", mid);
        const data = await apiPost(fd);
        if (data.ok) { await fetchMessages(); await loadConversations(); await loadSharedMedia(activeConvId); }
    }

    async function pinMessage(mid) {
        const fd = new FormData();
        fd.append("action", "pin");
        fd.append("mid", mid);
        const data = await apiPost(fd);
        if (data.ok) await fetchMessages();
    }

    async function react(mid, emoji) {
        const fd = new FormData();
        fd.append("action", "react");
        fd.append("mid", mid);
        fd.append("emoji", emoji);
        const data = await apiPost(fd);
        if (data.ok) await fetchMessages();
    }

    async function renameGroup() {
        const title = ($("txtRenameGroup").value || "").trim();
        if (!title) return;
        const fd = new FormData();
        fd.append("action", "renamegroup");
        fd.append("cid", activeConvId);
        fd.append("title", title);
        const data = await apiPost(fd);
        if (data.ok) { await loadConversations(); await fetchMessages(); }
    }

    async function addMember() {
        const uid = $("ddlAddMember").value;
        if (!uid) return;
        const fd = new FormData();
        fd.append("action", "addmember");
        fd.append("cid", activeConvId);
        fd.append("userId", uid);
        const data = await apiPost(fd);
        if (data.ok) { await loadMembers(activeConvId); await loadConversations(); await fetchMessages(); }
    }

    async function removeMember(uid, name) {
        if (!confirm(`Mời "${name}" rời khỏi nhóm?`)) return;
        const fd = new FormData();
        fd.append("action", "removemember");
        fd.append("cid", activeConvId);
        fd.append("userId", uid);
        const data = await apiPost(fd);
        if (data.ok) { await loadMembers(activeConvId); await loadConversations(); await fetchMessages(); }
        else if (data.error) alert(data.error);
    }

    async function leaveGroup() {
        if (!confirm("Bạn có chắc muốn rời khỏi phòng nhóm này?")) return;
        const fd = new FormData();
        fd.append("action", "leavegroup");
        fd.append("cid", activeConvId);
        const data = await apiPost(fd);
        if (data.ok) {
            activeConvId = 0;
            $("chatMessages").innerHTML = "";
            await loadConversations();
        }
    }

    async function toggleDeputy(uid, name, isCurrentlyAdmin) {
        const msg = isCurrentlyAdmin
            ? `Gỡ quyền Phó nhóm của "${name}"?`
            : `Bổ nhiệm "${name}" làm Phó nhóm?`;
        if (!confirm(msg)) return;
        const fd = new FormData();
        fd.append("action", "toggledeputy");
        fd.append("cid", activeConvId);
        fd.append("userId", uid);
        const data = await apiPost(fd);
        if (data.ok) { await loadMembers(activeConvId); await fetchMessages(); }
        else if (data.error) alert(data.error);
    }

    async function transferOwner(uid, name) {
        if (!confirm(`Chuyển quyền Trưởng nhóm cho "${name}"? Bạn sẽ trở thành Thành viên thường.`)) return;
        const fd = new FormData();
        fd.append("action", "transferowner");
        fd.append("cid", activeConvId);
        fd.append("userId", uid);
        const data = await apiPost(fd);
        if (data.ok) { await loadMembers(activeConvId); await fetchMessages(); }
        else if (data.error) alert(data.error);
    }

    async function disbandGroup() {
        if (!confirm("Giải tán nhóm sẽ XÓA VĨNH VIỄN nhóm và toàn bộ tin nhắn. Bạn chắc chắn chứ?")) return;
        const fd = new FormData();
        fd.append("action", "disbandgroup");
        fd.append("cid", activeConvId);
        const data = await apiPost(fd);
        if (data.ok) {
            activeConvId = 0;
            $("chatMessages").innerHTML = "";
            await loadConversations();
        } else if (data.error) alert(data.error);
    }

    let reportTargetUid = 0;
    let reportTargetMid = 0;
    let reportModalInstance = null;

    function openReportModal(uid, fullName, mid, snippet) {
        reportTargetUid = uid;
        reportTargetMid = mid || 0;
        $("reportTargetName").textContent = fullName;
        const prev = $("reportMsgPreview");
        if (snippet) {
            prev.style.display = "block";
            prev.textContent = "Nội dung tin nhắn: \"" + snippet + "\"";
        } else {
            prev.style.display = "none";
        }
        $("txtReportNote").value = "";
        const modalEl = $("reportModal");
        if (modalEl && window.bootstrap) {
            reportModalInstance = bootstrap.Modal.getOrCreateInstance(modalEl);
            reportModalInstance.show();
        }
    }

    async function submitReport() {
        const baseReason = $("ddlReportReason").value;
        const extra = ($("txtReportNote").value || "").trim();
        const fullReason = extra ? (baseReason + " — " + extra) : baseReason;

        const fd = new FormData();
        fd.append("action", "report");
        fd.append("reportedUserId", reportTargetUid);
        if (reportTargetMid > 0) fd.append("messageId", reportTargetMid);
        fd.append("reason", fullReason);
        const data = await apiPost(fd);
        if (reportModalInstance) reportModalInstance.hide();
        if (data.ok) alert("Đã gửi báo cáo vi phạm đến Quản trị viên!");
        else alert(data.error || "Không thể gửi báo cáo.");
    }

    function reportUser(uid, fullName) {
        openReportModal(uid, fullName, 0, "");
    }

    function switchRightTab(tab) {
        $("rightTabMembers").style.display = tab === "members" ? "block" : "none";
        $("rightTabMedia").style.display = tab === "media" ? "block" : "none";
        $("btnRightMembers").className = tab === "members" ? "btn btn-primary" : "btn btn-secondary";
        $("btnRightMedia").className = tab === "media" ? "btn btn-primary" : "btn btn-secondary";
    }

    function toggleEmojiPicker() {
        $("emojiPickerPop").classList.toggle("open");
    }

    const BELL_ON_SVG = '<svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9"/><path d="M13.73 21a2 2 0 0 1-3.46 0"/></svg>';
    const BELL_OFF_SVG = '<svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M13.73 21a2 2 0 0 1-3.46 0"/><path d="M18.63 13A17.89 17.89 0 0 1 18 8"/><path d="M6.26 6.26A5.86 5.86 0 0 0 6 8c0 7-3 9-3 9h14"/><path d="M18 8a6 6 0 0 0-9.33-5"/><line x1="1" y1="1" x2="23" y2="23"/></svg>';

    function updateSoundIcon() {
        const btn = $("btnSoundToggle");
        if (!btn) return;
        btn.innerHTML = soundEnabled ? BELL_ON_SVG : BELL_OFF_SVG;
        btn.title = soundEnabled ? "Tắt âm thanh thông báo" : "Bật âm thanh thông báo";
    }

    function toggleSound() {
        soundEnabled = !soundEnabled;
        localStorage.setItem("novachat-sound", soundEnabled ? "on" : "off");
        updateSoundIcon();
        if (soundEnabled) playNotificationSound();
    }

    function searchMessages() {
        currentSearch = ($("txtSearchMsg").value || "").trim();
        fetchMessages();
    }

    document.addEventListener("DOMContentLoaded", function () {
        const shell = document.querySelector(".chat-shell");
        if (!shell) return;
        currentUserId = parseInt(shell.getAttribute("data-userid") || "0", 10);
        currentFullName = shell.getAttribute("data-fullname") || "";

        updateSoundIcon();

        const pop = $("emojiPickerPop");
        if (pop) {
            pop.innerHTML = EMOJI_LIST.map(e => `<button type="button" class="emoji-cell">${e}</button>`).join("");
            pop.addEventListener("click", function (ev) {
                if (ev.target.classList.contains("emoji-cell")) {
                    const txt = $("txtMessage");
                    txt.value += ev.target.textContent;
                    txt.focus();
                    pop.classList.remove("open");
                }
            });
        }

        const msgBox = $("chatMessages");
        if (msgBox) {
            msgBox.addEventListener("click", function (ev) {
                const target = ev.target.closest("[data-action]");
                if (!target) return;
                const action = target.dataset.action;
                const mid = parseInt(target.dataset.mid || "0", 10);
                if (action === "react" && mid > 0) {
                    react(mid, target.dataset.emoji || "");
                } else if (action === "reply" && mid > 0) {
                    startReply(mid, target.dataset.sender || "", target.dataset.snippet || "");
                } else if (action === "pin" && mid > 0) {
                    pinMessage(mid);
                } else if (action === "recall" && mid > 0) {
                    recall(mid);
                } else if (action === "report") {
                    const uid = parseInt(target.dataset.uid || "0", 10);
                    openReportModal(uid, target.dataset.sender || "", mid, target.dataset.snippet || "");
                } else if (action === "scroll-msg" && mid > 0) {
                    scrollToMessage(mid);
                } else if (action === "load-older") {
                    loadOlderMessages();
                }
            });
        }

        const memberBox = $("memberListBox");
        if (memberBox) {
            memberBox.addEventListener("click", function (ev) {
                const target = ev.target.closest("[data-action]");
                if (!target) return;
                const action = target.dataset.action;
                const uid = parseInt(target.dataset.uid || "0", 10);
                const name = target.dataset.name || "";
                if (action === "toggle-deputy" && uid > 0) {
                    toggleDeputy(uid, name, target.dataset.isAdmin === "1");
                } else if (action === "transfer-owner" && uid > 0) {
                    transferOwner(uid, name);
                } else if (action === "remove-member" && uid > 0) {
                    removeMember(uid, name);
                } else if (action === "report-user" && uid > 0) {
                    reportUser(uid, name);
                }
            });
        }

        initSignalR();
        loadConversations();

        const txtMsg = $("txtMessage");
        if (txtMsg) {
            txtMsg.addEventListener("input", function () {
                this.style.height = "auto";
                this.style.height = Math.min(this.scrollHeight, 120) + "px";
            });
            txtMsg.addEventListener("keydown", function (e) {
                if (e.key === "Enter" && !e.shiftKey) {
                    e.preventDefault();
                    sendMessage();
                } else if (signalrConnected && chatHub && activeConvId > 0) {
                    const now = Date.now();
                    if (now - lastTypingSent > 1800) {
                        lastTypingSent = now;
                        chatHub.server.notifyTyping(activeConvId, currentFullName);
                    }
                }
            });

            txtMsg.addEventListener("paste", function (e) {
                const items = (e.clipboardData || window.clipboardData).items || [];
                const pasted = [];
                for (let i = 0; i < items.length; i++) {
                    if (items[i].type && items[i].type.startsWith("image/")) {
                        const file = items[i].getAsFile();
                        if (file) pasted.push(file);
                    }
                }
                if (pasted.length > 0) {
                    e.preventDefault();
                    addAttachmentFiles(pasted);
                }
            });
        }

        const dropZone = $("chatDropZone");
        if (dropZone) {
            dropZone.addEventListener("dragover", function (e) { e.preventDefault(); dropZone.classList.add("drag-over"); });
            dropZone.addEventListener("dragleave", function () { dropZone.classList.remove("drag-over"); });
            dropZone.addEventListener("drop", function (e) {
                e.preventDefault();
                dropZone.classList.remove("drag-over");
                if (e.dataTransfer && e.dataTransfer.files && e.dataTransfer.files.length > 0) {
                    addAttachmentFiles(e.dataTransfer.files);
                }
            });
        }

        const filter = $("txtFilterConv");
        if (filter) filter.addEventListener("input", renderConversations);

        const fileEl = $("fileAttachment");
        if (fileEl) {
            fileEl.addEventListener("change", function () {
                if (this.files && this.files.length > 0) {
                    addAttachmentFiles(this.files);
                    this.value = "";
                }
            });
        }
    });

    window.NovaChatApp = {
        selectConversation, closeMobileChat, sendMessage, recall, pinMessage, react,
        startReply, cancelReply, clearAttachment, scrollToMessage, loadOlderMessages,
        renameGroup, addMember, removeMember, leaveGroup, toggleDeputy, transferOwner, disbandGroup,
        reportUser, openReportModal, submitReport, switchRightTab, toggleEmojiPicker, toggleSound, searchMessages
    };
})();
