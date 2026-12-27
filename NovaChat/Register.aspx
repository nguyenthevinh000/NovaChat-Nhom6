<%@ Page Title="Đăng ký" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Register.aspx.cs" Inherits="NovaChat.RegisterPage" %>
<%@ Register Src="~/Controls/ucAlert.ascx" TagPrefix="nc" TagName="Alert" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="d-flex align-items-center justify-content-center px-3 py-4" style="min-height:calc(100vh - 72px);">
        <div class="card border-0 w-100" style="max-width:560px;border-radius:20px;padding:32px 28px;box-shadow:var(--shadow-lg);">
            <div class="text-center mb-3">
                <img src="<%: ResolveUrl("~/Assets/images/logo.svg?v=2") %>" alt="NovaChat" style="width:50px;height:50px;" class="mb-2" />
                <h1 class="h4 fw-bold mb-1" style="color:var(--foreground);">Đăng ký tài khoản</h1>
                <p class="small mb-0" style="color:var(--muted-foreground);">Tạo tài khoản miễn phí để kết bạn và nhắn tin trực tuyến</p>
            </div>

            <nc:Alert ID="ucAlert" runat="server" />

            <asp:ValidationSummary ID="vsRegister" runat="server"
                ValidationGroup="RegisterGroup"
                CssClass="alert alert-danger py-2 px-3 small"
                HeaderText="Vui lòng khắc phục các lỗi sau:"
                DisplayMode="BulletList" />

            <div class="row g-3">
                <div class="col-md-6">
                    <label class="form-label" for="<%= txtUsername.ClientID %>">Tên đăng nhập <span class="text-danger">*</span></label>
                    <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control" placeholder="vd: ngoc_thanh24" MaxLength="30" />
                    <asp:RequiredFieldValidator ID="rfvUsername" runat="server"
                        ControlToValidate="txtUsername" ValidationGroup="RegisterGroup"
                        ErrorMessage="Vui lòng nhập tên đăng nhập."
                        CssClass="val-error" Display="Dynamic" />
                    <asp:RegularExpressionValidator ID="revUsername" runat="server"
                        ControlToValidate="txtUsername" ValidationGroup="RegisterGroup"
                        ValidationExpression="^[a-zA-Z0-9_]{4,30}$"
                        ErrorMessage="Tên đăng nhập gồm 4–30 ký tự (chữ, số, dấu gạch dưới)."
                        CssClass="val-error" Display="Dynamic" />
                    <asp:CustomValidator ID="cvUsernameUnique" runat="server"
                        ControlToValidate="txtUsername" ValidationGroup="RegisterGroup"
                        OnServerValidate="cvUsernameUnique_ServerValidate"
                        ErrorMessage="Tên đăng nhập này đã tồn tại trong hệ thống."
                        CssClass="val-error" Display="Dynamic" />
                </div>

                <div class="col-md-6">
                    <label class="form-label" for="<%= txtFullName.ClientID %>">Họ và tên <span class="text-danger">*</span></label>
                    <asp:TextBox ID="txtFullName" runat="server" CssClass="form-control" placeholder="vd: Nguyễn Thị Ngọc Thanh" MaxLength="100" />
                    <asp:RequiredFieldValidator ID="rfvFullName" runat="server"
                        ControlToValidate="txtFullName" ValidationGroup="RegisterGroup"
                        ErrorMessage="Vui lòng nhập họ và tên."
                        CssClass="val-error" Display="Dynamic" />
                </div>

                <div class="col-md-6">
                    <label class="form-label" for="<%= txtEmail.ClientID %>">Email <span class="text-danger">*</span></label>
                    <asp:TextBox ID="txtEmail" runat="server" TextMode="Email" CssClass="form-control" placeholder="vd: name@dthu.edu.vn" MaxLength="120" />
                    <asp:RequiredFieldValidator ID="rfvEmail" runat="server"
                        ControlToValidate="txtEmail" ValidationGroup="RegisterGroup"
                        ErrorMessage="Vui lòng nhập email."
                        CssClass="val-error" Display="Dynamic" />
                    <asp:RegularExpressionValidator ID="revEmail" runat="server"
                        ControlToValidate="txtEmail" ValidationGroup="RegisterGroup"
                        ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$"
                        ErrorMessage="Định dạng email không hợp lệ."
                        CssClass="val-error" Display="Dynamic" />
                    <asp:CustomValidator ID="cvEmailUnique" runat="server"
                        ControlToValidate="txtEmail" ValidationGroup="RegisterGroup"
                        OnServerValidate="cvEmailUnique_ServerValidate"
                        ErrorMessage="Email này đã được đăng ký cho tài khoản khác."
                        CssClass="val-error" Display="Dynamic" />
                </div>

                <div class="col-md-6">
                    <label class="form-label" for="<%= txtPhone.ClientID %>">Số điện thoại (VN)</label>
                    <asp:TextBox ID="txtPhone" runat="server" CssClass="form-control" placeholder="vd: 0901234567" MaxLength="10" inputmode="numeric" oninput="this.value=this.value.replace(/[^0-9]/g,'').slice(0,10)" />
                    <asp:RegularExpressionValidator ID="revPhone" runat="server"
                        ControlToValidate="txtPhone" ValidationGroup="RegisterGroup"
                        ValidationExpression="^\d{10}$"
                        ErrorMessage="Số điện thoại phải gồm đúng 10 chữ số (vd: 0901234567)."
                        CssClass="val-error" Display="Dynamic" />
                </div>

                <div class="col-md-6">
                    <label class="form-label" for="<%= txtPassword.ClientID %>">Mật khẩu <span class="text-danger">*</span></label>
                    <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" CssClass="form-control" placeholder="Tối thiểu 6 ký tự" MaxLength="50" />
                    <asp:RequiredFieldValidator ID="rfvPassword" runat="server"
                        ControlToValidate="txtPassword" ValidationGroup="RegisterGroup"
                        ErrorMessage="Vui lòng nhập mật khẩu."
                        CssClass="val-error" Display="Dynamic" />
                    <asp:RegularExpressionValidator ID="revPassword" runat="server"
                        ControlToValidate="txtPassword" ValidationGroup="RegisterGroup"
                        ValidationExpression="^.{6,50}$"
                        ErrorMessage="Mật khẩu phải có độ dài từ 6 đến 50 ký tự."
                        CssClass="val-error" Display="Dynamic" />
                </div>

                <div class="col-md-6">
                    <label class="form-label" for="<%= txtConfirmPassword.ClientID %>">Xác nhận mật khẩu <span class="text-danger">*</span></label>
                    <asp:TextBox ID="txtConfirmPassword" runat="server" TextMode="Password" CssClass="form-control" placeholder="Nhập lại mật khẩu" MaxLength="50" />
                    <asp:RequiredFieldValidator ID="rfvConfirmPassword" runat="server"
                        ControlToValidate="txtConfirmPassword" ValidationGroup="RegisterGroup"
                        ErrorMessage="Vui lòng xác nhận mật khẩu."
                        CssClass="val-error" Display="Dynamic" />
                    <asp:CompareValidator ID="cmpConfirmPassword" runat="server"
                        ControlToValidate="txtConfirmPassword"
                        ControlToCompare="txtPassword"
                        Operator="Equal" Type="String"
                        ValidationGroup="RegisterGroup"
                        ErrorMessage="Mật khẩu xác nhận không khớp."
                        CssClass="val-error" Display="Dynamic" />
                </div>
            </div>

            <div class="d-grid mt-4">
                <asp:Button ID="btnRegister" runat="server"
                    Text="Tạo tài khoản"
                    CssClass="btn btn-primary"
                    ValidationGroup="RegisterGroup"
                    OnClick="btnRegister_Click" />
            </div>

            <div class="text-center mt-3 small" style="color:var(--muted-foreground);">
                Đã có tài khoản?
                <a href="<%: ResolveUrl("~/Login.aspx") %>" class="fw-semibold">Đăng nhập tại đây</a>
            </div>
        </div>
    </div>
</asp:Content>
