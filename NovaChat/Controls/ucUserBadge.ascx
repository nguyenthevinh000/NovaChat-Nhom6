<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="ucUserBadge.ascx.cs" Inherits="NovaChat.Controls.ucUserBadge" %>
<span class="d-inline-flex align-items-center gap-2 px-2 py-1 rounded-pill border" style="background: var(--accent); border-color: var(--border) !important;">
    <span class="position-relative d-inline-block" style="width:28px;height:28px;flex-shrink:0;">
        <img src="<%= ResolvedAvatarUrl %>" alt="<%= EncodedFullName %>"
             style="width:28px;height:28px;border-radius:50%;object-fit:cover;display:block;border:1px solid var(--border-strong);" />
        <span title="<%= IsOnline ? "Đang trực tuyến" : "Ngoại tuyến" %>"
              style="position:absolute;right:-1px;bottom:-1px;width:10px;height:10px;border-radius:50%;border:2px solid var(--card);background:<%= IsOnline ? "#16a34a" : "#94a3b8" %>;"></span>
    </span>
    <span class="d-inline-flex flex-column lh-1" style="gap:2px;">
        <span class="fw-semibold" style="font-size:13px;color:var(--accent-foreground);"><asp:Literal ID="litName" runat="server" /></span>
        <asp:Literal ID="litRole" runat="server" />
    </span>
</span>
