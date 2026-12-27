using System;
using System.IO;
using System.Linq;
using System.Web.UI.WebControls;
using NovaChat.Controls;
using NovaChat.DAL;
using NovaChat.Helpers;
using NovaChat.Models;

namespace NovaChat
{
    // PHẦN CỦA NGUYỄN THỊ NGỌC THANH (0024417865)
    public partial class ProfilePage : System.Web.UI.Page
    {
        private static readonly string[] AllowedExtensions = { ".jpg", ".jpeg", ".png", ".webp" };
        private const int MaxAvatarBytes = 5 * 1024 * 1024; // 5 MB

        protected ucAlert ucAlert;
        protected Image imgAvatar;
        protected Literal litDisplayName;
        protected Literal litUsername;
        protected Literal litRole;
        protected Literal litStatus;
        protected Literal litCreatedAt;
        protected ucUserBadge ucPreviewBadge;

        protected TextBox txtFullName;
        protected TextBox txtEmail;
        protected TextBox txtPhone;
        protected TextBox txtBio;
        protected FileUpload fuAvatar;
        protected Button btnSaveProfile;

        protected TextBox txtCurrentPassword;
        protected TextBox txtNewPassword;
        protected TextBox txtConfirmNewPassword;
        protected Button btnChangePassword;

        protected void Page_Load(object sender, EventArgs e)
        {
            SessionHelper.RequireLogin(Response);

            if (!IsPostBack)
            {
                LoadProfile();
            }
        }

        private void LoadProfile()
        {
            var user = UserDAL.GetById(SessionHelper.CurrentUserId);
            if (user == null)
            {
                SessionHelper.SignOut();
                Response.Redirect("~/Login.aspx", true);
                return;
            }

            txtFullName.Text = user.FullName;
            txtEmail.Text = user.Email;
            txtPhone.Text = user.Phone ?? string.Empty;
            txtBio.Text = user.Bio ?? string.Empty;

            BindSummary(user);
        }

        private void BindSummary(User user)
        {
            string avatar = string.IsNullOrWhiteSpace(user.AvatarUrl)
                ? "Assets/images/avatar-default.svg"
                : user.AvatarUrl;

            imgAvatar.ImageUrl = avatar.StartsWith("http", StringComparison.OrdinalIgnoreCase)
                ? avatar
                : ResolveUrl("~/" + avatar.TrimStart('~', '/'));

            litDisplayName.Text = Server.HtmlEncode(user.FullName);
            litUsername.Text = Server.HtmlEncode(user.Username);
            litRole.Text = Server.HtmlEncode(user.Role);
            litStatus.Text = Server.HtmlEncode(user.Status);
            litCreatedAt.Text = user.CreatedAt.ToString("dd/MM/yyyy HH:mm");

            ucPreviewBadge.FullName = user.FullName;
            ucPreviewBadge.AvatarUrl = avatar;
            ucPreviewBadge.Role = user.Role;
            ucPreviewBadge.IsOnline = user.IsOnline;
            ucPreviewBadge.ShowRole = true;
        }

        protected void cvEmailUnique_ServerValidate(object source, ServerValidateEventArgs args)
        {
            string email = (args.Value ?? string.Empty).Trim();
            if (string.IsNullOrEmpty(email))
            {
                args.IsValid = true;
                return;
            }
            try
            {
                args.IsValid = !UserDAL.ExistsEmail(email, SessionHelper.CurrentUserId);
            }
            catch
            {
                args.IsValid = false;
            }
        }

        protected void btnSaveProfile_Click(object sender, EventArgs e)
        {
            Page.Validate("ProfileGroup");
            if (!Page.IsValid) return;

            try
            {
                int userId = SessionHelper.CurrentUserId;
                string newAvatarUrl = null;

                if (fuAvatar.HasFile)
                {
                    string ext = Path.GetExtension(fuAvatar.FileName ?? string.Empty).ToLowerInvariant();
                    if (!AllowedExtensions.Contains(ext))
                    {
                        ucAlert.Show("Chỉ chấp nhận ảnh định dạng .jpg, .jpeg, .png hoặc .webp.", "danger");
                        return;
                    }

                    if (fuAvatar.PostedFile.ContentLength > MaxAvatarBytes)
                    {
                        ucAlert.Show("Kích thước ảnh đại diện tối đa là 5 MB.", "danger");
                        return;
                    }

                    string folderVirtual = "~/Uploads/Avatars/";
                    string folderPhysical = Server.MapPath(folderVirtual);
                    if (!Directory.Exists(folderPhysical))
                        Directory.CreateDirectory(folderPhysical);

                    string fileName = "avatar_" + userId + "_" + DateTime.Now.ToString("yyyyMMddHHmmss") + ext;
                    string savePath = Path.Combine(folderPhysical, fileName);
                    fuAvatar.SaveAs(savePath);

                    newAvatarUrl = "Uploads/Avatars/" + fileName;
                }

                bool ok = UserDAL.UpdateProfile(
                    userId,
                    txtFullName.Text,
                    txtEmail.Text,
                    txtPhone.Text,
                    txtBio.Text,
                    newAvatarUrl
                );

                if (ok)
                {
                    var updated = UserDAL.GetById(userId);
                    if (updated != null)
                    {
                        SessionHelper.SignIn(updated);
                        BindSummary(updated);
                    }
                    ucAlert.Show("Cập nhật hồ sơ cá nhân thành công!", "success");
                }
                else
                {
                    ucAlert.Show("Không tìm thấy tài khoản để cập nhật.", "danger");
                }
            }
            catch (InvalidOperationException ex)
            {
                ucAlert.Show(ex.Message, "danger");
            }
            catch (Exception ex)
            {
                ucAlert.Show("Lỗi khi cập nhật hồ sơ: " + ex.Message, "danger");
            }
        }

        protected void btnChangePassword_Click(object sender, EventArgs e)
        {
            Page.Validate("PasswordGroup");
            if (!Page.IsValid) return;

            try
            {
                bool changed = UserDAL.ChangePassword(
                    SessionHelper.CurrentUserId,
                    txtCurrentPassword.Text,
                    txtNewPassword.Text
                );

                if (changed)
                {
                    txtCurrentPassword.Text = string.Empty;
                    txtNewPassword.Text = string.Empty;
                    txtConfirmNewPassword.Text = string.Empty;
                    ucAlert.Show("Đổi mật khẩu thành công!", "success");
                }
                else
                {
                    ucAlert.Show("Mật khẩu hiện tại không chính xác.", "danger");
                }
            }
            catch (Exception ex)
            {
                ucAlert.Show("Lỗi khi đổi mật khẩu: " + ex.Message, "danger");
            }
        }
    }
}
