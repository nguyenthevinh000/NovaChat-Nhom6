<%@ Page Title="Quên mật khẩu" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="ForgotPassword.aspx.cs" Inherits="NovaChat.ForgotPasswordPage" %>
<%@ Register Src="~/Controls/ucAlert.ascx" TagPrefix="nc" TagName="Alert" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="d-flex align-items-center justify-content-center px-3 py-4" style="min-height:calc(100vh - 72px);">
        <div class="card border-0 w-100" style="max-width:460px;border-radius:20px;padding:32px 28px;box-shadow:var(--shadow-lg);">
            <div class="text-center mb-3">
                <img src="<%: ResolveUrl("~/Assets/images/logo.svg?v=2") %>" alt="NovaChat" style="width:52px;height:52px;" class="mb-2" />
                <h1 class="h4 fw-bold mb-1" style="color:var(--foreground);">Quên mật khẩu</h1>
                <p class="small mb-0" style="color:var(--muted-foreground);">Xác minh thông tin tài khoản để đặt lại mật khẩu mới</p>
            </div>

            <nc:Alert ID="ucAlert" runat="server" />

            <asp:Panel ID="pnlStep1" runat="server">
                <asp:ValidationSummary ID="vsStep1" runat="server"
                    ValidationGroup="Step1Group"
                    CssClass="alert alert-danger py-2 px-3 small"
                    HeaderText="Vui lòng kiểm tra lại thông tin:"
                    DisplayMode="BulletList" />

                <div class="form-group">
                    <label class="form-label" for="<%= txtUsername.ClientID %>">Tên đăng nhập <span class="text-danger">*</span></label>
                    <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control" placeholder="vd: thanhnt" autocomplete="username" />
                    <asp:RequiredFieldValidator ID="rfvUsername" runat="server"
                        ControlToValidate="txtUsername"
                        ValidationGroup="Step1Group"
                        ErrorMessage="Vui lòng nhập tên đăng nhập."
                        CssClass="val-error" Display="Dynamic" />
                </div>

                <div class="form-group">
                    <label class="form-label" for="<%= txtEmail.ClientID %>">Email đã đăng ký <span class="text-danger">*</span></label>
                    <asp:TextBox ID="txtEmail" runat="server" TextMode="Email" CssClass="form-control" placeholder="vd: thanhnt@dthu.edu.vn" autocomplete="email" />
                    <asp:RequiredFieldValidator ID="rfvEmail" runat="server"
                        ControlToValidate="txtEmail"
                        ValidationGroup="Step1Group"
                        ErrorMessage="Vui lòng nhập email."
                        CssClass="val-error" Display="Dynamic" />
                    <asp:RegularExpressionValidator ID="revEmail" runat="server"
                        ControlToValidate="txtEmail"
                        ValidationGroup="Step1Group"
                        ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$"
                        ErrorMessage="Email không đúng định dạng."
                        CssClass="val-error" Display="Dynamic" />
                </div>

                <div class="form-group">
                    <label class="form-label" for="<%= txtPhone.ClientID %>">Số điện thoại <span class="text-danger">*</span></label>
                    <asp:TextBox ID="txtPhone" runat="server" CssClass="form-control" placeholder="vd: 0901000003" MaxLength="10" inputmode="numeric" autocomplete="tel" oninput="this.value=this.value.replace(/[^0-9]/g,'').slice(0,10)" />
                    <asp:RequiredFieldValidator ID="rfvPhone" runat="server"
                        ControlToValidate="txtPhone"
                        ValidationGroup="Step1Group"
                        ErrorMessage="Vui lòng nhập số điện thoại đã đăng ký."
                        CssClass="val-error" Display="Dynamic" />
                    <asp:RegularExpressionValidator ID="revPhone" runat="server"
                        ControlToValidate="txtPhone"
                        ValidationGroup="Step1Group"
                        ValidationExpression="^\d{10}$"
                        ErrorMessage="Số điện thoại phải gồm đúng 10 chữ số."
                        CssClass="val-error" Display="Dynamic" />
                </div>

                <div class="d-grid mt-3">
                    <asp:Button ID="btnVerify" runat="server"
                        Text="Xác minh &amp; lấy mã OTP"
                        CssClass="btn btn-primary"
                        ValidationGroup="Step1Group"
                        OnClick="btnVerify_Click" />
                </div>
            </asp:Panel>

            <asp:Panel ID="pnlStep2" runat="server" Visible="false">
                <div class="alert alert-info py-2 px-3 small mb-3">
                    <div class="fw-semibold">Mã OTP đã được gửi đến email của bạn!</div>
                    <div class="mt-1">Tài khoản: <asp:Label ID="lblVerifiedUser" runat="server" CssClass="fw-semibold" /></div>
                    <div>Vui lòng kiểm tra hộp thư (hoặc thư mục <strong>Spam/Rác</strong>). Mã có hiệu lực trong <strong>5 phút</strong>.</div>
                </div>

                <asp:ValidationSummary ID="vsStep2" runat="server"
                    ValidationGroup="Step2Group"
                    CssClass="alert alert-danger py-2 px-3 small"
                    HeaderText="Vui lòng kiểm tra lại thông tin:"
                    DisplayMode="BulletList" />

                <div class="form-group">
                    <label class="form-label" for="<%= txtOtp.ClientID %>">Mã xác nhận OTP (6 số) <span class="text-danger">*</span></label>
                    <asp:TextBox ID="txtOtp" runat="server" CssClass="form-control" MaxLength="6" placeholder="Nhập mã 6 chữ số" autocomplete="one-time-code" />
                    <asp:RequiredFieldValidator ID="rfvOtp" runat="server"
                        ControlToValidate="txtOtp"
                        ValidationGroup="Step2Group"
                        ErrorMessage="Vui lòng nhập mã xác nhận OTP."
                        CssClass="val-error" Display="Dynamic" />
                </div>

                <div class="form-group">
                    <label class="form-label" for="<%= txtNewPassword.ClientID %>">Mật khẩu mới <span class="text-danger">*</span></label>
                    <asp:TextBox ID="txtNewPassword" runat="server" TextMode="Password" CssClass="form-control" placeholder="Tối thiểu 6 ký tự" autocomplete="new-password" />
                    <asp:RequiredFieldValidator ID="rfvNewPassword" runat="server"
                        ControlToValidate="txtNewPassword"
                        ValidationGroup="Step2Group"
                        ErrorMessage="Vui lòng nhập mật khẩu mới."
                        CssClass="val-error" Display="Dynamic" />
                    <asp:RegularExpressionValidator ID="revNewPassword" runat="server"
                        ControlToValidate="txtNewPassword"
                        ValidationGroup="Step2Group"
                        ValidationExpression="^.{6,100}$"
                        ErrorMessage="Mật khẩu mới phải từ 6 ký tự trở lên."
                        CssClass="val-error" Display="Dynamic" />
                </div>

                <div class="form-group">
                    <label class="form-label" for="<%= txtConfirmPassword.ClientID %>">Xác nhận mật khẩu mới <span class="text-danger">*</span></label>
                    <asp:TextBox ID="txtConfirmPassword" runat="server" TextMode="Password" CssClass="form-control" placeholder="Nhập lại mật khẩu mới" autocomplete="new-password" />
                    <asp:RequiredFieldValidator ID="rfvConfirmPassword" runat="server"
                        ControlToValidate="txtConfirmPassword"
                        ValidationGroup="Step2Group"
                        ErrorMessage="Vui lòng xác nhận mật khẩu mới."
                        CssClass="val-error" Display="Dynamic" />
                    <asp:CompareValidator ID="cvConfirmPassword" runat="server"
                        ControlToValidate="txtConfirmPassword"
                        ControlToCompare="txtNewPassword"
                        ValidationGroup="Step2Group"
                        ErrorMessage="Mật khẩu xác nhận không khớp."
                        CssClass="val-error" Display="Dynamic" />
                </div>

                <div class="d-grid gap-2 mt-3">
                    <asp:Button ID="btnResetPassword" runat="server"
                        Text="Đặt lại mật khẩu"
                        CssClass="btn btn-primary"
                        ValidationGroup="Step2Group"
                        OnClick="btnResetPassword_Click" />
                    <asp:Button ID="btnResendOtp" runat="server"
                        Text="Gửi lại mã OTP"
                        CssClass="btn btn-outline-primary"
                        CausesValidation="false"
                        OnClick="btnResendOtp_Click" />
                    <asp:Button ID="btnBackToStep1" runat="server"
                        Text="Quay lại bước xác minh"
                        CssClass="btn btn-outline-secondary"
                        CausesValidation="false"
                        OnClick="btnBackToStep1_Click" />
                </div>
            </asp:Panel>

            <div class="text-center mt-3 small" style="color:var(--muted-foreground);">
                Đã nhớ mật khẩu?
                <a href="<%: ResolveUrl("~/Login.aspx") %>" class="fw-semibold">Quay lại đăng nhập</a>
            </div>
        </div>
    </div>
</asp:Content>
