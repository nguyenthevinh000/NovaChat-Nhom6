(function () {
    let activeConvId = 0;
    let currentUserId = 0;
    let currentFullName = "";
    let conversationsCache = [];
    let currentSearch = "";
    let chatHub = null;
    let signalrConnected = false;
    let typingTimeout = null;
    let lastTypingSent = 0;

    function $(id) { return document.getElementById(id); }

    function escapeHtml(str) {
        if (!str) return "";
        return String(str)
            .replace(/&/g, "&amp;")
            .replace(/</g, "&lt;")
            .replace(/>/g, "&gt;")
            .replace(/"/g, "&quot;");
    }

    async function apiGet(params) {
        const qs = new URLSearchParams(params).toString();
        const res = await fetch("Handlers/ChatHandler.ashx?" + qs, { credentials: "same-origin" });
        return await res.json();
    }

    async function apiPost(formData) {
        const res = await fetch("Handlers/ChatHandler.ashx", {
            method: "POST",
            body: formData,
            credentials: "same-origin"
        });
        return await res.json();
    }

    function initSignalR() {
        const badge = $("signalrBadge");
        if (!window.jQuery || !jQuery.connection || !jQuery.connection.chatHub) {
            if (badge) { badge.textContent = "AJAX Mode"; badge.className = "badge badge-primary"; }
            return;
        }

        chatHub = jQuery.connection.chatHub;

        chatHub.client.receiveMessage = function (msg) {
            if (msg && msg.ConversationId === activeConvId && !currentSearch) {
                msg.IsMine = (msg.SenderId === currentUserId);
                appendOrReplaceMessage(msg);
                scrollBottom();
            }
            loadConversations();
        };

        chatHub.client.messageRecalled = function (cid) {
            if (cid === activeConvId) fetchMessages();
            loadConversations();
        };

        chatHub.client.reactionUpdated = function (cid) {
            if (cid === activeConvId) fetchMessages();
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
            if (badge) { badge.textContent = "🟢 SignalR Live"; badge.className = "badge badge-success"; }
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
                selectConversation(urlCid);
            } else if (conversationsCache.length > 0) {
                selectConversation(conversationsCache[0].ConversationId);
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
            const unread = c.UnreadCount > 0 ? `<span class="badge bg-primary rounded-pill">${c.UnreadCount}</span>` : "";
            return `
                <div class="conv-item ${active}" onclick="NovaChatApp.selectConversation(${c.ConversationId})">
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

    async function selectConversation(cid) {
        if (signalrConnected && chatHub && activeConvId > 0 && activeConvId !== cid) {
            chatHub.server.leaveConversation(activeConvId);
        }
        activeConvId = cid;
        currentSearch = "";
        if ($("txtSearchMsg")) $("txtSearchMsg").value = "";
        if ($("typingIndicator")) $("typingIndicator").textContent = "";

        if (signalrConnected && chatHub) {
            chatHub.server.joinConversation(cid);
        }

        renderConversations();
        const conv = conversationsCache.find(c => c.ConversationId === cid);
        if (conv) {
            $("chatHeaderTitle").textContent = conv.Title;
            $("chatHeaderSub").textContent = conv.IsGroup
                ? (conv.MemberCount + " thành viên")
                : (conv.IsOnline ? "Đang hoạt động" : "Ngoại tuyến");
            $("chatHeaderAvatar").src = conv.AvatarUrl;
        }

        await fetchMessages();
        await loadMembers(cid);
        await loadConversations();
    }

    async function loadMembers(cid) {
        const data = await apiGet({ action: "members", cid: cid });
        const box = $("memberListBox");
        if (!box || !data.ok) return;
        box.innerHTML = (data.members || []).map(m => `
            <div class="d-flex align-items-center justify-content-between py-2 border-bottom">
                <div class="d-flex align-items-center gap-2 overflow-hidden">
                    <div class="dot-wrap">
                        <img class="avatar-circle avatar-sm" src="${escapeHtml(m.AvatarUrl)}" alt="" />
                        <span class="status-dot ${m.IsOnline ? "online" : ""}"></span>
                    </div>
                    <div class="overflow-hidden">
                        <div class="fw-semibold small text-truncate">${escapeHtml(m.FullName)}</div>
                        <div class="text-muted" style="font-size:11px;">@${escapeHtml(m.Username)} • ${escapeHtml(m.Role)}</div>
                    </div>
                </div>
                ${m.UserId !== currentUserId ? `<button type="button" class="msg-tool-btn" title="Báo cáo vi phạm" onclick="NovaChatApp.reportUser(${m.UserId}, '${escapeHtml(m.FullName)}')">⚑</button>` : ""}
            </div>`).join("");
    }

    async function fetchMessages() {
        if (!activeConvId) return;
        const data = await apiGet({ action: "messages", cid: activeConvId, afterId: 0, q: currentSearch });
        if (!data.ok) return;
        const box = $("chatMessages");
        const msgs = data.messages || [];

        if (msgs.length === 0) {
            box.innerHTML = '<div class="text-center text-muted mt-5 small">Chưa có tin nhắn nào. Hãy gửi lời chào đầu tiên!</div>';
            return;
        }

        box.innerHTML = msgs.map(renderMessageHtml).join("");
        scrollBottom();
    }

    function appendOrReplaceMessage(m) {
        const box = $("chatMessages");
        if (!box) return;
        if (box.querySelector(".text-center")) box.innerHTML = "";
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
        let body = "";
        if (m.IsRecalled) {
            body = `<div class="msg-recalled">Tin nhắn đã được thu hồi</div>`;
        } else {
            if (m.Content) body += `<div style="white-space:pre-wrap;word-break:break-word;">${escapeHtml(m.Content)}</div>`;
            if (m.MessageType === "Image" && m.AttachmentUrl) {
                body += `<a href="${escapeHtml(m.AttachmentUrl)}" target="_blank"><img class="msg-img" src="${escapeHtml(m.AttachmentUrl)}" alt="img" /></a>`;
            } else if (m.MessageType === "File" && m.AttachmentUrl) {
                body += `<a class="msg-file" href="${escapeHtml(m.AttachmentUrl)}" target="_blank" download>📎 ${escapeHtml(m.AttachmentName || "Tệp đính kèm")}</a>`;
            }
        }

        const reactions = (m.Reactions && m.Reactions.length > 0)
            ? `<div class="react-bar">` + m.Reactions.map(r =>
                `<button type="button" class="react-chip ${r.ReactedByMe ? "me" : ""}" onclick="NovaChatApp.react(${m.MessageId}, '${r.Emoji}')">${r.Emoji} ${r.Count}</button>`
            ).join("") + `</div>` : "";

        const recallBtn = (m.IsMine && !m.IsRecalled)
            ? `<button type="button" class="msg-tool-btn" onclick="NovaChatApp.recall(${m.MessageId})">Thu hồi</button>` : "";

        return `
            <div id="msg-${m.MessageId}" class="msg-row ${mine}">
                ${!m.IsMine ? `<img class="avatar-circle avatar-sm" src="${escapeHtml(m.SenderAvatar)}" alt="" />` : ""}
                <div>
                    <div class="msg-bubble">
                        <div class="msg-sender">${escapeHtml(m.SenderName)}</div>
                        ${body}
                        <div class="msg-time">${escapeHtml(m.SentAtFormatted)}</div>
                    </div>
                    ${reactions}
                    ${!m.IsRecalled ? `
                    <div class="msg-tools">
                        <button type="button" class="msg-tool-btn" onclick="NovaChatApp.react(${m.MessageId}, '👍')">👍</button>
                        <button type="button" class="msg-tool-btn" onclick="NovaChatApp.react(${m.MessageId}, '❤️')">❤️</button>
                        <button type="button" class="msg-tool-btn" onclick="NovaChatApp.react(${m.MessageId}, '😂')">😂</button>
                        ${recallBtn}
                    </div>` : ""}
                </div>
            </div>`;
    }

    function scrollBottom() {
        const box = $("chatMessages");
        if (box) box.scrollTop = box.scrollHeight;
    }

    async function sendMessage() {
        if (!activeConvId) return;
        const input = $("txtMessage");
        const fileEl = $("fileAttachment");
        const text = (input.value || "").trim();
        const file = fileEl && fileEl.files.length > 0 ? fileEl.files[0] : null;
        if (!text && !file) return;

        const fd = new FormData();
        fd.append("action", "send");
        fd.append("cid", activeConvId);
        fd.append("content", text);
        if (file) fd.append("file", file);

        input.value = "";
        input.style.height = "auto";
        if (fileEl) fileEl.value = "";
        if ($("fileSelectedName")) $("fileSelectedName").textContent = "";

        const data = await apiPost(fd);
        if (data.ok && data.message) {
            data.message.IsMine = true;
            appendOrReplaceMessage(data.message);
            scrollBottom();
            loadConversations();
        } else if (data.error) {
            alert(data.error);
        }
    }

    async function recall(mid) {
        if (!confirm("Thu hồi tin nhắn này?")) return;
        const fd = new FormData();
        fd.append("action", "recall");
        fd.append("mid", mid);
        const data = await apiPost(fd);
        if (data.ok) { await fetchMessages(); await loadConversations(); }
    }

    async function react(mid, emoji) {
        const fd = new FormData();
        fd.append("action", "react");
        fd.append("mid", mid);
        fd.append("emoji", emoji);
        const data = await apiPost(fd);
        if (data.ok) await fetchMessages();
    }

    async function reportUser(uid, fullName) {
        const reason = prompt(`Nhập lý do báo cáo "${fullName}" tới Quản trị viên:`);
        if (!reason || !reason.trim()) return;
        const fd = new FormData();
        fd.append("action", "report");
        fd.append("reportedUserId", uid);
        fd.append("reason", reason.trim());
        const data = await apiPost(fd);
        if (data.ok) alert("Đã gửi báo cáo vi phạm đến Quản trị viên!");
        else alert(data.error || "Không thể gửi báo cáo.");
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
        }

        const filter = $("txtFilterConv");
        if (filter) filter.addEventListener("input", renderConversations);

        const fileEl = $("fileAttachment");
        if (fileEl) {
            fileEl.addEventListener("change", function () {
                const lbl = $("fileSelectedName");
                if (lbl) lbl.textContent = this.files.length > 0 ? "📎 " + this.files[0].name : "";
            });
        }
    });

    window.NovaChatApp = {
        selectConversation,
        sendMessage,
        recall,
        react,
        reportUser,
        searchMessages
    };
})();
