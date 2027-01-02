<%@ Page Title="Hồ sơ cá nhân" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Profile.aspx.cs" Inherits="NovaChat.ProfilePage" %>
<%@ Register Src="~/Controls/ucAlert.ascx" TagPrefix="nc" TagName="Alert" %>
<%@ Register Src="~/Controls/ucUserBadge.ascx" TagPrefix="nc" TagName="UserBadge" %>

<asp:Content ID="Head1" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .profile-wrap {
            width: 100%;
            max-width: none;
            min-height: 100vh;
            margin: 0;
            padding: 14px 22px;
            display: flex;
            flex-direction: column;
        }
        .profile-wrap .card { padding: 18px 22px; }
        .profile-grid { flex: 1; align-items: stretch; }
        .profile-left-card {
            display: flex;
            flex-direction: column;
            justify-content: flex-start;
            height: 100%;
        }
        .profile-right-card {
            display: flex;
            flex-direction: column;
            flex: 0 0 auto;
        }
        .profile-info-card {
            flex: 1;
        }
        .profile-info-fields {
            display: flex;
            flex-direction: column;
            flex: 1;
            gap: 12px;
        }
        .profile-avatar-field {
            display: flex;
            flex-direction: column;
            flex: 1;
        }
        .profile-card-actions {
            margin-top: 12px;
            padding-top: 0;
        }
        .tg-avatar-btn {
            position: relative;
            display: inline-block;
            width: 112px;
            height: 112px;
            border-radius: 50%;
            cursor: pointer;
            overflow: hidden;
            border: 2px solid var(--border-strong);
            background: var(--card);
            padding: 0;
        }
        .profile-meta-list {
            margin-top: 18px;
            border-top: 1px solid var(--border);
            text-align: left;
        }
        .profile-meta-row {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 8px;
            padding: 10px 2px;
            font-size: 13.5px;
            border-bottom: 1px solid var(--border);
        }
        .profile-meta-row:last-child { border-bottom: none; padding-bottom: 0; }
        .profile-meta-label { color: var(--muted-foreground); }
        .profile-meta-value { color: var(--foreground); font-weight: 500; text-align: right; }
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
            background: rgba(15, 23, 42, 0.56);
            color: #fff;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            gap: 4px;
            font-size: 12px;
            font-weight: 600;
            opacity: 0;
            transition: opacity 0.18s ease;
            border-radius: 50%;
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
        .nc-file-picker {
            display: flex;
            align-items: stretch;
            width: 100%;
            min-height: 40px;
            border: 1px solid var(--border-strong);
            border-radius: 10px;
            overflow: hidden;
            background: var(--card);
            color: var(--foreground);
            cursor: pointer;
            transition: border-color 0.15s, box-shadow 0.15s;
        }
        .nc-file-picker:hover { border-color: var(--primary); }
        .nc-file-btn {
            display: inline-flex;
            align-items: center;
            padding: 0 14px;
            background: var(--muted);
            color: var(--foreground);
            border-right: 1px solid var(--border-strong);
            font-size: 13.5px;
            font-weight: 500;
            white-space: nowrap;
            transition: background 0.15s;
        }
        .nc-file-picker:hover .nc-file-btn { background: var(--accent); color: var(--accent-foreground); }
        .nc-file-name {
            display: inline-flex;
            align-items: center;
            padding: 0 12px;
            font-size: 13.5px;
            color: var(--muted-foreground);
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
            flex: 1;
            min-width: 0;
        }
        .nc-file-name.has-file { color: var(--foreground); }
        .nc-avatar-upload {
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            text-align: center;
            gap: 8px;
            flex: 1;
            min-height: 110px;
            padding: 14px 16px;
            border: 1.5px dashed var(--border-strong);
            border-radius: 12px;
            background: var(--background);
            transition: border-color 0.15s;
        }
        .nc-avatar-upload:hover { border-color: var(--primary); }
        .nc-avatar-preview-box {
            width: 68px;
            height: 68px;
            border-radius: 50%;
            overflow: hidden;
            flex-shrink: 0;
            border: 1.5px solid var(--border-strong);
            background: var(--muted);
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--muted-foreground);
        }
        .nc-avatar-preview-box img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            display: block;
        }
        .nc-avatar-meta {
            flex: 0 0 auto;
            max-width: 100%;
            min-width: 0;
        }
        .nc-avatar-actions {
            display: flex;
            align-items: center;
            gap: 8px;
            flex-shrink: 0;
        }
        .nc-pick-btn {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 7px 14px;
            border-radius: 8px;
            border: 1px solid var(--border-strong);
            background: var(--card);
            color: var(--foreground);
            font-size: 13px;
            font-weight: 500;
            cursor: pointer;
            margin: 0;
            white-space: nowrap;
            transition: background 0.15s, border-color 0.15s;
        }
        .nc-pick-btn:hover { background: var(--muted); border-color: var(--primary); }
        .nc-clear-btn {
            padding: 7px 12px;
            border-radius: 8px;
            border: 1px solid var(--border-strong);
            background: transparent;
            color: var(--muted-foreground);
            font-size: 13px;
            cursor: pointer;
            white-space: nowrap;
            transition: background 0.15s, color 0.15s;
        }
        .nc-clear-btn:hover { background: var(--muted); color: var(--destructive); }
        [data-theme="dark"] .nc-avatar-upload { background: #0f172a; border-color: #334155; }
        [data-theme="dark"] .nc-pick-btn { background: #1e293b; border-color: #334155; color: #f1f5f9; }
        [data-theme="dark"] .nc-pick-btn:hover { background: #334155; }
        [data-theme="dark"] .nc-file-picker { background: #0f172a; border-color: #334155; }
        [data-theme="dark"] .nc-file-btn { background: #1e293b; border-right-color: #334155; color: #e2e8f0; }
        [data-theme="dark"] .nc-file-name { color: #94a3b8; }
        [data-theme="dark"] .nc-file-name.has-file { color: #f8fafc; }
    </style>
</asp:Content>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="profile-wrap">
        <div class="d-flex align-items-center gap-3 mb-2">
            <div style="width:42px;height:42px;border-radius:12px;background:var(--brand-btn-gradient);display:flex;align-items:center;justify-content:center;color:#fff;flex-shrink:0;">
                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="8" r="4"/><path d="M20 21a8 8 0 0 0-16 0"/></svg>
            </div>
            <div>
                <h1 class="h4 fw-bold mb-0" style="color:var(--foreground);">Hồ sơ cá nhân</h1>
                <p class="small mb-0" style="color:var(--muted-foreground);">Quản lý thông tin tài khoản, ảnh đại diện và mật khẩu</p>
            </div>
        </div>

        <nc:Alert ID="ucAlert" runat="server" />

        <div class="row g-3 profile-grid">

            <div class="col-lg-3">
                <div class="card text-center profile-left-card">
                    <div class="mb-3">
                        <div class="tg-avatar-btn" onclick="TgAvatarCropper.triggerPick()" title="Nhấn để đổi ảnh đại diện">
                            <asp:Image ID="imgAvatar" runat="server" AlternateText="Ảnh đại diện" />
                            <div class="tg-avatar-overlay">
                                <span>Đổi ảnh</span>
                            </div>
                        </div>
                        <input type="file" id="tgAvatarPicker" accept=".jpg,.jpeg,.png,.webp" style="display:none;" />
                        <asp:HiddenField ID="hfCroppedAvatar" runat="server" />
                        <asp:Button ID="btnSaveCroppedAvatar" runat="server" Style="display:none;" CausesValidation="false" OnClick="btnSaveCroppedAvatar_Click" />
                        <div class="small mt-2" style="color:var(--muted-foreground);">Nhấn vào ảnh để thay đổi</div>
                    </div>
                    <h2 class="h5 fw-bold mb-1"><asp:Literal ID="litDisplayName" runat="server" /></h2>
                    <div class="small" style="color:var(--muted-foreground);">@<asp:Literal ID="litUsername" runat="server" /></div>
                    <div class="d-none">
                        <nc:UserBadge ID="ucPreviewBadge" runat="server" />
                    </div>
                    <div class="profile-meta-list">
                        <div class="profile-meta-row">
                            <span class="profile-meta-label">Vai trò</span>
                            <span id="lblRoleVi" class="profile-meta-value"><asp:Literal ID="litRole" runat="server" /></span>
                        </div>
                        <div class="profile-meta-row">
                            <span class="profile-meta-label">Trạng thái</span>
                            <span id="lblStatusVi" class="profile-meta-value" style="color:var(--success);"><asp:Literal ID="litStatus" runat="server" /></span>
                        </div>
                        <div class="profile-meta-row">
                            <span class="profile-meta-label">Tham gia</span>
                            <span class="profile-meta-value"><asp:Literal ID="litCreatedAt" runat="server" /></span>
                        </div>
                    </div>
                </div>
            </div>

            <div class="col-lg-9 d-flex flex-column gap-3">

                <div class="card profile-right-card profile-info-card">
                    <h3 class="h5 fw-bold mb-3" style="color:var(--foreground);">Cập nhật thông tin cá nhân</h3>

                    <asp:ValidationSummary ID="vsProfile" runat="server"
                        ValidationGroup="ProfileGroup"
                        CssClass="alert alert-danger py-2 px-3 small"
                        HeaderText="Vui lòng kiểm tra thông tin hồ sơ:"
                        DisplayMode="BulletList" />

                    <div class="profile-info-fields">
                        <div class="row g-3">
                            <div class="col-md-4">
                                <label class="form-label" for="<%= txtFullName.ClientID %>">Họ và tên <span class="text-danger">*</span></label>
                                <asp:TextBox ID="txtFullName" runat="server" CssClass="form-control" MaxLength="100" />
                                <asp:RequiredFieldValidator ID="rfvFullName" runat="server"
                                    ControlToValidate="txtFullName" ValidationGroup="ProfileGroup"
                                    ErrorMessage="Vui lòng nhập họ và tên."
                                    CssClass="val-error" Display="Dynamic" />
                            </div>

                            <div class="col-md-4">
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

                            <div class="col-md-4">
                                <label class="form-label" for="<%= txtPhone.ClientID %>">Số điện thoại</label>
                                <asp:TextBox ID="txtPhone" runat="server" CssClass="form-control" MaxLength="10" inputmode="numeric" placeholder="vd: 0901234567" oninput="this.value=this.value.replace(/[^0-9]/g,'').slice(0,10)" />
                                <asp:RegularExpressionValidator ID="revPhone" runat="server"
                                    ControlToValidate="txtPhone" ValidationGroup="ProfileGroup"
                                    ValidationExpression="^\d{10}$"
                                    ErrorMessage="Số điện thoại phải gồm đúng 10 chữ số."
                                    CssClass="val-error" Display="Dynamic" />
                            </div>
                        </div>

                        <div class="profile-avatar-field">
                            <label class="form-label" for="<%= fuAvatar.ClientID %>">Ảnh đại diện</label>
                            <asp:FileUpload ID="fuAvatar" runat="server" CssClass="d-none" accept=".jpg,.jpeg,.png,.webp" />
                            <div class="nc-avatar-upload">
                                <div class="nc-avatar-preview-box">
                                    <img id="imgAvatarPreview" src="" alt="Ảnh đại diện" />
                                </div>
                                <div class="nc-avatar-meta">
                                    <div id="lblAvatarFileName" class="small fw-medium text-truncate" style="color:var(--foreground);">Ảnh đại diện hiện tại</div>
                                    <div class="small" style="color:var(--muted-foreground);">Hỗ trợ JPG, PNG, WEBP · Tối đa 5 MB</div>
                                </div>
                                <div class="nc-avatar-actions">
                                    <label class="nc-pick-btn" for="<%= fuAvatar.ClientID %>">Đổi ảnh</label>
                                </div>
                            </div>
                        </div>

                        <div class="d-none">
                            <label class="form-label" for="<%= txtBio.ClientID %>">Giới thiệu bản thân</label>
                            <asp:TextBox ID="txtBio" runat="server" TextMode="MultiLine" Rows="2" CssClass="form-control" MaxLength="300" placeholder="Viết vài dòng về bạn..." />
                        </div>
                    </div>

                    <div class="profile-card-actions">
                        <asp:Button ID="btnSaveProfile" runat="server"
                            Text="Lưu thay đổi"
                            CssClass="btn btn-primary"
                            ValidationGroup="ProfileGroup"
                            OnClick="btnSaveProfile_Click" />
                    </div>
                </div>

                <div class="card profile-right-card">
                    <h3 class="h5 fw-bold mb-3" style="color:var(--foreground);">Đổi mật khẩu</h3>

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

                    <div class="profile-card-actions">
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

    <div class="modal fade" id="tgAvatarModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered" style="max-width:410px;">
            <div class="modal-content" style="background:var(--card);color:var(--foreground);border-radius:16px;">
                <div class="modal-header border-0 pb-1">
                    <h5 class="modal-title fw-bold d-inline-flex align-items-center gap-2"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M23 19a2 2 0 0 1-2 2H3a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h4l2-3h6l2 3h4a2 2 0 0 1 2 2z"/><circle cx="12" cy="13" r="4"/></svg><span>Chỉnh sửa ảnh đại diện</span></h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body text-center pt-2">
                    <canvas id="tgCropCanvas" width="320" height="320"></canvas>
                    <div class="d-flex align-items-center gap-2 mt-3 px-2">
                        <span class="d-inline-flex align-items-center" style="color:var(--muted-foreground);"><svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><line x1="5" y1="12" x2="19" y2="12"/></svg></span>
                        <input type="range" id="tgZoomRange" class="form-range flex-grow-1" min="1" max="3" step="0.02" value="1" />
                        <span class="d-inline-flex align-items-center" style="color:var(--muted-foreground);"><svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><line x1="12" y1="5" x2="12" y2="19"/><line x1="5" y1="12" x2="19" y2="12"/></svg></span>
                        <button type="button" id="btnTgRotate" class="btn btn-secondary btn-sm d-inline-flex align-items-center justify-content-center" title="Xoay 90°" style="width:30px;height:30px;padding:0;"><svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polyline points="23 4 23 10 17 10"/><path d="M20.49 15a9 9 0 1 1-2.12-9.36L23 10"/></svg></button>
                    </div>
                    <div class="small mt-1" style="color:var(--muted-foreground);">Kéo ảnh để căn giữa • Cuộn chuột hoặc kéo thanh trượt để phóng to</div>
                </div>
                <div class="modal-footer border-0 pt-0">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Hủy</button>
                    <button type="button" id="btnTgConfirmAvatar" class="btn btn-primary d-inline-flex align-items-center gap-1"
                        data-hf-id="<%= hfCroppedAvatar.ClientID %>"
                        data-postbtn-id="<%= btnSaveCroppedAvatar.ClientID %>"><svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><polyline points="20 6 9 17 4 12"/></svg><span>Lưu ảnh đại diện</span></button>
                </div>
            </div>
        </div>
    </div>

    <script src="<%: ResolveUrl("~/Assets/js/avatar-cropper.js") %>"></script>
    <script>
        (function () {
            var roleMap = {
                'User': 'Người dùng',
                'Admin': 'Quản trị viên'
            };
            var statusMap = {
                'Active': 'Đang hoạt động',
                'Inactive': 'Ngưng hoạt động',
                'Locked': 'Đã khóa',
                'Banned': 'Đã khóa'
            };
            var roleEl = document.getElementById('lblRoleVi');
            if (roleEl) {
                var r = roleEl.textContent.trim();
                if (roleMap[r]) roleEl.textContent = roleMap[r];
            }
            var statusEl = document.getElementById('lblStatusVi');
            if (statusEl) {
                var s = statusEl.textContent.trim();
                if (statusMap[s]) {
                    statusEl.textContent = statusMap[s];
                    if (s !== 'Active') statusEl.style.color = 'var(--destructive)';
                }
            }

            var currentAvatar = document.getElementById('<%= imgAvatar.ClientID %>');
            var previewAvatar = document.getElementById('imgAvatarPreview');
            if (currentAvatar && previewAvatar && currentAvatar.src) {
                previewAvatar.src = currentAvatar.src;
            }
        })();
    </script>
</asp:Content>
