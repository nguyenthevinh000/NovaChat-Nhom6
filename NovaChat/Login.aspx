<%@ Page Title="Đăng nhập" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="NovaChat.LoginPage" %>
<%@ Register Src="~/Controls/ucAlert.ascx" TagPrefix="nc" TagName="Alert" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container py-4" style="max-width:500px;">
        <div class="card shadow-sm">
            <div class="text-center mb-3">
                <img src="<%: ResolveUrl("~/Assets/images/logo.svg") %>" alt="NovaChat" style="width:48px;height:48px;" class="mb-2" />
                <h1 class="h4 fw-bold mb-1" style="color:var(--primary);">Đăng nhập NovaChat</h1>
                <p class="small mb-0" style="color:var(--muted-foreground);">Chào mừng bạn quay lại hệ thống nhắn tin trực tuyến</p>
            </div>

            <nc:Alert ID="ucAlert" runat="server" />

            <asp:ValidationSummary ID="vsLogin" runat="server"
                ValidationGroup="LoginGroup"
                CssClass="alert alert-danger py-2 px-3 small"
                HeaderText="Vui lòng kiểm tra lại thông tin:"
                DisplayMode="BulletList" />

            <div class="form-group">
                <label class="form-label" for="<%= txtUsername.ClientID %>">Tên đăng nhập hoặc Email <span class="text-danger">*</span></label>
                <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control" placeholder="vd: thanhnt hoặc thanhnt@dthu.edu.vn" autocomplete="username" />
                <asp:RequiredFieldValidator ID="rfvUsername" runat="server"
                    ControlToValidate="txtUsername"
                    ValidationGroup="LoginGroup"
                    ErrorMessage="Vui lòng nhập tên đăng nhập hoặc email."
                    CssClass="val-error" Display="Dynamic" />
            </div>

            <div class="form-group">
                <label class="form-label" for="<%= txtPassword.ClientID %>">Mật khẩu <span class="text-danger">*</span></label>
                <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" CssClass="form-control" placeholder="Nhập mật khẩu" autocomplete="current-password" />
                <asp:RequiredFieldValidator ID="rfvPassword" runat="server"
                    ControlToValidate="txtPassword"
                    ValidationGroup="LoginGroup"
                    ErrorMessage="Vui lòng nhập mật khẩu."
                    CssClass="val-error" Display="Dynamic" />
            </div>

            <div class="d-grid mt-3">
                <asp:Button ID="btnLogin" runat="server"
                    Text="Đăng nhập"
                    CssClass="btn btn-primary"
                    ValidationGroup="LoginGroup"
                    OnClick="btnLogin_Click" />
            </div>

            <div class="text-center mt-3 small" style="color:var(--muted-foreground);">
                Chưa có tài khoản?
                <a href="<%: ResolveUrl("~/Register.aspx") %>" class="fw-semibold">Đăng ký ngay</a>
            </div>

            <hr class="my-3" style="border-color:var(--border);" />
            <div class="small p-2 rounded" style="background:var(--muted);color:var(--muted-foreground);">
                <div class="fw-semibold mb-1">Tài khoản mẫu (Demo):</div>
                <div>• User: <code>thanhnt</code> / <code>123456</code> (hoặc <code>vinhnt</code>, <code>loith</code>)</div>
                <div>• Admin: <code>admin</code> / <code>admin123</code></div>
            </div>
        </div>
    </div>
</asp:Content>
