using System;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Web.UI.WebControls;
using NovaChat.Controls;
using NovaChat.DAL;
using NovaChat.Helpers;
using NovaChat.Models;

namespace NovaChat
{

    public partial class ProfilePage : System.Web.UI.Page
    {
        private static readonly string[] AllowedExtensions = { ".jpg", ".jpeg", ".png", ".webp" };
        private const int MaxAvatarBytes = 5 * 1024 * 1024;

        protected ucAlert ucAlert;
        protected Image imgAvatar;
        protected Literal litDisplayName;
        protected Literal litUsername;
        protected Literal litRole;
        protected Literal litStatus;
        protected Literal litCreatedAt;
        protected ucUserBadge ucPreviewBadge;
        protected HiddenField hfCroppedAvatar;
        protected Button btnSaveCroppedAvatar;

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

        protected void btnSaveCroppedAvatar_Click(object sender, EventArgs e)
        {
            string dataUrl = (hfCroppedAvatar.Value ?? string.Empty).Trim();
            hfCroppedAvatar.Value = string.Empty;

            if (string.IsNullOrEmpty(dataUrl)) return;

            string ext;
            int commaIdx = dataUrl.IndexOf(',');
            if (commaIdx < 0) return;

            string header = dataUrl.Substring(0, commaIdx).ToLowerInvariant();
            if (header.StartsWith("data:image/jpeg;base64") || header.StartsWith("data:image/jpg;base64")) ext = ".jpg";
            else if (header.StartsWith("data:image/png;base64")) ext = ".png";
            else if (header.StartsWith("data:image/webp;base64")) ext = ".webp";
            else
            {
                ucAlert.Show("Định dạng ảnh không hợp lệ.", "danger");
                return;
            }

            try
            {
                byte[] bytes = Convert.FromBase64String(dataUrl.Substring(commaIdx + 1));
                if (bytes.Length == 0 || bytes.Length > MaxAvatarBytes)
                {
                    ucAlert.Show("Ảnh đại diện phải nhỏ hơn 5 MB.", "danger");
                    return;
                }

                int userId = SessionHelper.CurrentUserId;
                var current = UserDAL.GetById(userId);
                if (current == null) return;

                string folderPhysical = Server.MapPath("~/Uploads/Avatars/");
                if (!Directory.Exists(folderPhysical)) Directory.CreateDirectory(folderPhysical);

                string fileName = "avatar_" + userId + "_" + DateTime.Now.ToString("yyyyMMddHHmmss") + ext;
                File.WriteAllBytes(Path.Combine(folderPhysical, fileName), bytes);

                string oldAvatarUrl = current.AvatarUrl;
                string newAvatarUrl = "Uploads/Avatars/" + fileName;
                if (UserDAL.UpdateProfile(userId, current.FullName, current.Email, current.Phone, current.Bio, newAvatarUrl))
                {
                    DeleteOldAvatarFile(oldAvatarUrl, newAvatarUrl);
                }

                var updated = UserDAL.GetById(userId);
                if (updated != null)
                {
                    SessionHelper.SignIn(updated);
                    BindSummary(updated);
                }
                ucAlert.Show("Đã cập nhật ảnh đại diện mới thành công!", "success");
            }
            catch (Exception ex)
            {
                ucAlert.Show("Không thể lưu ảnh đại diện: " + ex.Message, "danger");
            }
        }

        protected void btnSaveProfile_Click(object sender, EventArgs e)
        {
            Page.Validate("ProfileGroup");
            if (!Page.IsValid) return;

            try
            {
                int userId = SessionHelper.CurrentUserId;
                var current = UserDAL.GetById(userId);
                string oldAvatarUrl = current != null ? current.AvatarUrl : null;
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
                    if (!string.IsNullOrEmpty(newAvatarUrl))
                    {
                        DeleteOldAvatarFile(oldAvatarUrl, newAvatarUrl);
                    }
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

        private void DeleteOldAvatarFile(string oldAvatarUrl, string newAvatarUrl)
        {
            if (string.IsNullOrWhiteSpace(oldAvatarUrl)) return;
            string normalizedOld = oldAvatarUrl.Trim().TrimStart('~', '/');
            string normalizedNew = (newAvatarUrl ?? string.Empty).Trim().TrimStart('~', '/');
            if (string.Equals(normalizedOld, normalizedNew, StringComparison.OrdinalIgnoreCase)) return;

            // Chỉ xóa ảnh do người dùng tự tải lên trong Uploads/Avatars/, không bao giờ xóa avatar mặc định
            if (!normalizedOld.StartsWith("Uploads/Avatars/", StringComparison.OrdinalIgnoreCase)) return;

            try
            {
                string physical = Server.MapPath("~/" + normalizedOld);
                if (!string.IsNullOrEmpty(physical) && File.Exists(physical))
                {
                    File.Delete(physical);
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Trace.TraceWarning("ProfilePage.DeleteOldAvatarFile failed: " + ex.Message);
            }
        }
    }
}
