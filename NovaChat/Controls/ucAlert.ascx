<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="ucAlert.ascx.cs" Inherits="NovaChat.Controls.ucAlert" %>
<asp:Panel ID="pnlAlert" runat="server" Visible="false" role="alert">
    <div class="d-flex align-items-center justify-content-between gap-2">
        <div class="d-flex align-items-center gap-2">
            <asp:Literal ID="litIcon" runat="server" />
            <span><asp:Literal ID="litMessage" runat="server" /></span>
        </div>
        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Đóng"></button>
    </div>
</asp:Panel>
