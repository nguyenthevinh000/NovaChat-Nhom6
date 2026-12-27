<%@ Page Title="Hồ sơ cá nhân" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Profile.aspx.cs" Inherits="NovaChat.ProfilePage" %>
<%@ Register Src="~/Controls/ucAlert.ascx" TagPrefix="nc" TagName="Alert" %>
<%@ Register Src="~/Controls/ucUserBadge.ascx" TagPrefix="nc" TagName="UserBadge" %>

<asp:Content ID="Head1" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .tg-avatar-btn {
            position: relative;
            display: inline-block;
            width: 124px;
            height: 124px;
            border-radius: 50%;
            cursor: pointer;
            overflow: hidden;
            border: 3px solid var(--primary);
            padding: 2px;
            background: var(--card);
        }
        .tg-avatar-btn img {
            width: 100%;
            height: 100%;
            border-radius: 50%;
            object-fit: cover;
            display: block;
        }
        .tg-avatar-overlay {
            position: absolute;
            inset: 0;
            background: rgba(0, 58, 97, 0.58);
            color: #fff;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            font-size: 12.5px;
            font-weight: 600;
            opacity: 0;
            transition: opacity 0.18s ease;
        }
        .tg-avatar-btn:hover .tg-avatar-overlay { opacity: 1; }
        #tgCropCanvas {
            border-radius: 12px;
            cursor: grab;
            touch-action: none;
            display: block;
            margin: 0 auto;
        }
        #tgCropCanvas:active { cursor: grabbing; }
    </style>
</asp:Content>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container py-4">
        <div class="mb-3">
            <h1 class="h4 fw-bold mb-1" style="color:var(--primary);">👤 Hồ sơ cá nhân</h1>
            <p class="small mb-0" style="color:var(--muted-foreground);">Quản lý thông tin tài khoản, ảnh đại diện và bảo mật mật khẩu</p>
        </div>

        <nc:Alert ID="ucAlert" runat="server" />

        <div class="row g-4">
            <!-- Cột trái: Thông tin tổng quan -->
            <div class="col-lg-4">
                <div class="card text-center h-100">
                    <div class="mb-3">
                        <div class="tg-avatar-btn" onclick="TgAvatarCropper.triggerPick()" title="Nhấn để đổi ảnh đại diện kiểu Telegram">
                            <asp:Image ID="imgAvatar" runat="server" AlternateText="Ảnh đại diện" />
                            <div class="tg-avatar-overlay">
                                <span style="font-size:22px;line-height:1;">📷</span>
                                <span>Đổi ảnh</span>
                            </div>
                        </div>
                        <input type="file" id="tgAvatarPicker" accept=".jpg,.jpeg,.png,.webp" style="display:none;" />
                        <asp:HiddenField ID="hfCroppedAvatar" runat="server" />
                        <asp:Button ID="btnSaveCroppedAvatar" runat="server" Style="display:none;" CausesValidation="false" OnClick="btnSaveCroppedAvatar_Click" />
                        <div class="small mt-1" style="color:var(--muted-foreground);">Nhấn vào ảnh để cắt &amp; phóng to như Telegram</div>
                    </div>
                    <h2 class="h5 fw-bold mb-1"><asp:Literal ID="litDisplayName" runat="server" /></h2>
                    <div class="small mb-2" style="color:var(--muted-foreground);">@<asp:Literal ID="litUsername" runat="server" /></div>
                    <div class="d-flex justify-content-center mb-3">
                        <nc:UserBadge ID="ucPreviewBadge" runat="server" />
                    </div>
                    <div class="small text-start p-3 rounded" style="background:var(--muted);">
                        <div class="mb-1"><strong>Vai trò:</strong> <asp:Literal ID="litRole" runat="server" /></div>
                        <div class="mb-1"><strong>Trạng thái:</strong> <span class="badge badge-success"><asp:Literal ID="litStatus" runat="server" /></span></div>
                        <div><strong>Tham gia:</strong> <asp:Literal ID="litCreatedAt" runat="server" /></div>
                    </div>
                </div>
            </div>

            <!-- Cột phải: Form cập nhật & Đổi mật khẩu -->
            <div class="col-lg-8 d-flex flex-column gap-4">
                <!-- Form 1: Cập nhật hồ sơ (ProfileGroup) -->
                <div class="card">
                    <h3 class="h5 fw-bold mb-3" style="color:var(--primary);">Cập nhật thông tin cá nhân</h3>

                    <asp:ValidationSummary ID="vsProfile" runat="server"
                        ValidationGroup="ProfileGroup"
                        CssClass="alert alert-danger py-2 px-3 small"
                        HeaderText="Vui lòng kiểm tra thông tin hồ sơ:"
                        DisplayMode="BulletList" />

                    <div class="row g-3">
                        <div class="col-md-6">
                            <label class="form-label" for="<%= txtFullName.ClientID %>">Họ và tên <span class="text-danger">*</span></label>
                            <asp:TextBox ID="txtFullName" runat="server" CssClass="form-control" MaxLength="100" />
                            <asp:RequiredFieldValidator ID="rfvFullName" runat="server"
                                ControlToValidate="txtFullName" ValidationGroup="ProfileGroup"
                                ErrorMessage="Vui lòng nhập họ và tên."
                                CssClass="val-error" Display="Dynamic" />
                        </div>

                        <div class="col-md-6">
                            <label class="form-label" for="<%= txtEmail.ClientID %>">Email <span class="text-danger">*</span></label>
                            <asp:TextBox ID="txtEmail" runat="server" TextMode="Email" CssClass="form-control" MaxLength="120" />
                            <asp:RequiredFieldValidator ID="rfvEmail" runat="server"
                                ControlToValidate="txtEmail" ValidationGroup="ProfileGroup"
                                ErrorMessage="Vui lòng nhập email."
                                CssClass="val-error" Display="Dynamic" />
                            <asp:RegularExpressionValidator ID="revEmail" runat="server"
                                ControlToValidate="txtEmail" ValidationGroup="ProfileGroup"
                                ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$"
                                ErrorMessage="Email không đúng định dạng."
                                CssClass="val-error" Display="Dynamic" />
                            <asp:CustomValidator ID="cvEmailUnique" runat="server"
                                ControlToValidate="txtEmail" ValidationGroup="ProfileGroup"
                                OnServerValidate="cvEmailUnique_ServerValidate"
                                ErrorMessage="Email này đã được sử dụng bởi tài khoản khác."
                                CssClass="val-error" Display="Dynamic" />
                        </div>

                        <div class="col-md-6">
                            <label class="form-label" for="<%= txtPhone.ClientID %>">Số điện thoại</label>
                            <asp:TextBox ID="txtPhone" runat="server" CssClass="form-control" MaxLength="15" placeholder="vd: 0901234567" />
                            <asp:RegularExpressionValidator ID="revPhone" runat="server"
                                ControlToValidate="txtPhone" ValidationGroup="ProfileGroup"
                                ValidationExpression="^(0|\+84)[0-9]{9,10}$"
                                ErrorMessage="Số điện thoại Việt Nam không hợp lệ."
                                CssClass="val-error" Display="Dynamic" />
                        </div>

                        <div class="col-md-6">
                            <label class="form-label" for="<%= fuAvatar.ClientID %>">Ảnh đại diện (.jpg, .png, .webp)</label>
                            <asp:FileUpload ID="fuAvatar" runat="server" CssClass="form-control" accept=".jpg,.jpeg,.png,.webp" />
                            <div class="small mt-1" style="color:var(--muted-foreground);">Tối đa 5 MB. Để trống nếu không muốn đổi ảnh.</div>
                        </div>

                        <div class="col-12">
                            <label class="form-label" for="<%= txtBio.ClientID %>">Giới thiệu bản thân</label>
                            <asp:TextBox ID="txtBio" runat="server" TextMode="MultiLine" Rows="3" CssClass="form-control" MaxLength="300" placeholder="Viết vài dòng về bạn..." />
                        </div>
                    </div>

                    <div class="mt-3">
                        <asp:Button ID="btnSaveProfile" runat="server"
                            Text="Lưu thay đổi"
                            CssClass="btn btn-primary"
                            ValidationGroup="ProfileGroup"
                            OnClick="btnSaveProfile_Click" />
                    </div>
                </div>

                <!-- Form 2: Đổi mật khẩu (PasswordGroup) -->
                <div class="card">
                    <h3 class="h5 fw-bold mb-3" style="color:var(--primary);">🔒 Đổi mật khẩu</h3>

                    <asp:ValidationSummary ID="vsPassword" runat="server"
                        ValidationGroup="PasswordGroup"
                        CssClass="alert alert-danger py-2 px-3 small"
                        HeaderText="Vui lòng kiểm tra thông tin mật khẩu:"
                        DisplayMode="BulletList" />

                    <div class="row g-3">
                        <div class="col-md-4">
                            <label class="form-label" for="<%= txtCurrentPassword.ClientID %>">Mật khẩu hiện tại <span class="text-danger">*</span></label>
                            <asp:TextBox ID="txtCurrentPassword" runat="server" TextMode="Password" CssClass="form-control" />
                            <asp:RequiredFieldValidator ID="rfvCurrentPwd" runat="server"
                                ControlToValidate="txtCurrentPassword" ValidationGroup="PasswordGroup"
                                ErrorMessage="Vui lòng nhập mật khẩu hiện tại."
                                CssClass="val-error" Display="Dynamic" />
                        </div>

                        <div class="col-md-4">
                            <label class="form-label" for="<%= txtNewPassword.ClientID %>">Mật khẩu mới <span class="text-danger">*</span></label>
                            <asp:TextBox ID="txtNewPassword" runat="server" TextMode="Password" CssClass="form-control" />
                            <asp:RequiredFieldValidator ID="rfvNewPwd" runat="server"
                                ControlToValidate="txtNewPassword" ValidationGroup="PasswordGroup"
                                ErrorMessage="Vui lòng nhập mật khẩu mới."
                                CssClass="val-error" Display="Dynamic" />
                            <asp:RegularExpressionValidator ID="revNewPwd" runat="server"
                                ControlToValidate="txtNewPassword" ValidationGroup="PasswordGroup"
                                ValidationExpression="^.{6,50}$"
                                ErrorMessage="Mật khẩu mới phải từ 6–50 ký tự."
                                CssClass="val-error" Display="Dynamic" />
                        </div>

                        <div class="col-md-4">
                            <label class="form-label" for="<%= txtConfirmNewPassword.ClientID %>">Xác nhận mật khẩu <span class="text-danger">*</span></label>
                            <asp:TextBox ID="txtConfirmNewPassword" runat="server" TextMode="Password" CssClass="form-control" />
                            <asp:RequiredFieldValidator ID="rfvConfirmNewPwd" runat="server"
                                ControlToValidate="txtConfirmNewPassword" ValidationGroup="PasswordGroup"
                                ErrorMessage="Vui lòng xác nhận mật khẩu mới."
                                CssClass="val-error" Display="Dynamic" />
                            <asp:CompareValidator ID="cmpNewPwd" runat="server"
                                ControlToValidate="txtConfirmNewPassword"
                                ControlToCompare="txtNewPassword"
                                Operator="Equal" Type="String"
                                ValidationGroup="PasswordGroup"
                                ErrorMessage="Mật khẩu xác nhận không khớp."
                                CssClass="val-error" Display="Dynamic" />
                        </div>
                    </div>

                    <div class="mt-3">
                        <asp:Button ID="btnChangePassword" runat="server"
                            Text="Cập nhật mật khẩu"
                            CssClass="btn btn-secondary"
                            ValidationGroup="PasswordGroup"
                            OnClick="btnChangePassword_Click" />
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Modal cắt ảnh đại diện tròn kiểu Telegram Web K -->
    <div class="modal fade" id="tgAvatarModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered" style="max-width:410px;">
            <div class="modal-content" style="background:var(--card);color:var(--foreground);border-radius:16px;">
                <div class="modal-header border-0 pb-1">
                    <h5 class="modal-title fw-bold">📷 Chỉnh sửa ảnh đại diện</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body text-center pt-2">
                    <canvas id="tgCropCanvas" width="320" height="320"></canvas>
                    <div class="d-flex align-items-center gap-2 mt-3 px-2">
                        <span class="small">➖</span>
                        <input type="range" id="tgZoomRange" class="form-range flex-grow-1" min="1" max="3" step="0.02" value="1" />
                        <span class="small">➕</span>
                        <button type="button" id="btnTgRotate" class="btn btn-secondary btn-sm" title="Xoay 90°">↻</button>
                    </div>
                    <div class="small mt-1" style="color:var(--muted-foreground);">Kéo ảnh để căn giữa • Cuộn chuột hoặc kéo thanh trượt để phóng to</div>
                </div>
                <div class="modal-footer border-0 pt-0">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Hủy</button>
                    <button type="button" id="btnTgConfirmAvatar" class="btn btn-primary"
                        data-hf-id="<%= hfCroppedAvatar.ClientID %>"
                        data-postbtn-id="<%= btnSaveCroppedAvatar.ClientID %>">✓ Lưu ảnh đại diện</button>
                </div>
            </div>
        </div>
    </div>

    <script src="<%: ResolveUrl("~/Assets/js/avatar-cropper.js") %>"></script>
</asp:Content>
