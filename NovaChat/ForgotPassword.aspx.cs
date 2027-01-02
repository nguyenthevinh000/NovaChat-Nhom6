using System;
using System.Collections.Generic;
using System.Linq;
using System.Security.Cryptography;
using System.Web.UI.WebControls;
using NovaChat.Controls;
using NovaChat.DAL;
using NovaChat.Helpers;

namespace NovaChat
{

    public partial class ForgotPasswordPage : System.Web.UI.Page
    {
        private const string SessionResetUserId = "Reset_UserId";
        private const string SessionResetUsername = "Reset_Username";
        private const string SessionResetFullName = "Reset_FullName";
        private const string SessionResetEmail = "Reset_Email";
        private const string SessionResetOtp = "Reset_Otp";
        private const string SessionResetExpiry = "Reset_OtpExpiry";
        private const string SessionResetAttempts = "Reset_OtpAttempts";
        private const string SessionResetSendTimes = "Reset_OtpSendTimes";
        private const int MaxOtpAttempts = 5;
        private const int MaxOtpSendsPerWindow = 3;
        private const int OtpRateLimitWindowMinutes = 15;

        protected ucAlert ucAlert;
        protected Panel pnlStep1;
        protected Panel pnlStep2;
        protected TextBox txtUsername;
        protected TextBox txtEmail;
        protected TextBox txtPhone;
        protected Button btnVerify;
        protected Label lblVerifiedUser;
        protected TextBox txtOtp;
        protected TextBox txtNewPassword;
        protected TextBox txtConfirmPassword;
        protected Button btnResetPassword;
        protected Button btnResendOtp;
        protected Button btnBackToStep1;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (SessionHelper.IsLoggedIn)
            {
                Response.Redirect(SessionHelper.IsAdmin ? "~/Admin/Dashboard.aspx" : "~/Chat.aspx", true);
                return;
            }

            if (!IsPostBack)
            {
                ClearResetSession();
                ShowStep1();
            }
        }

        protected void btnVerify_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            string username = (txtUsername.Text ?? string.Empty).Trim();
            string email = (txtEmail.Text ?? string.Empty).Trim();
            string phone = (txtPhone.Text ?? string.Empty).Trim();

            try
            {
                var user = UserDAL.FindForPasswordReset(username, email, phone);
                if (user == null)
                {
                    ucAlert.Show("Thông tin tài khoản không chính xác (tên đăng nhập, email hoặc số điện thoại không khớp).", "danger");
                    return;
                }

                if (string.Equals(user.Status, "Locked", StringComparison.OrdinalIgnoreCase))
                {
                    ucAlert.Show("Tài khoản này đang bị khóa. Vui lòng liên hệ quản trị viên để được hỗ trợ.", "danger");
                    return;
                }

                int waitMinutes;
                if (!CanSendOtpNow(out waitMinutes))
                {
                    ucAlert.Show("Bạn đã gửi yêu cầu OTP quá nhiều lần (tối đa " + MaxOtpSendsPerWindow + " lần trong " + OtpRateLimitWindowMinutes + " phút). Vui lòng thử lại sau khoảng " + waitMinutes + " phút.", "warning");
                    return;
                }

                string otp = GenerateOtpCode();
                EmailHelper.SendOtpEmail(user.Email, user.FullName, otp);
                RecordOtpSend();

                Session[SessionResetUserId] = user.UserId;
                Session[SessionResetUsername] = user.Username;
                Session[SessionResetFullName] = user.FullName;
                Session[SessionResetEmail] = user.Email;
                Session[SessionResetOtp] = otp;
                Session[SessionResetExpiry] = DateTime.Now.AddMinutes(5);
                Session[SessionResetAttempts] = 0;

                lblVerifiedUser.Text = user.Username + " (" + EmailHelper.MaskEmail(user.Email) + ")";
                pnlStep1.Visible = false;
                pnlStep2.Visible = true;
                ucAlert.Show("Đã gửi mã OTP về email " + EmailHelper.MaskEmail(user.Email) + ". Vui lòng kiểm tra hộp thư.", "success");
            }
            catch (Exception ex)
            {
                ucAlert.Show("Không thể gửi email OTP lúc này. Chi tiết: " + ex.Message, "danger");
            }
        }

        protected void btnResendOtp_Click(object sender, EventArgs e)
        {
            if (Session[SessionResetUserId] == null || Session[SessionResetEmail] == null)
            {
                ClearResetSession();
                ShowStep1();
                ucAlert.Show("Phiên đặt lại mật khẩu đã hết hạn. Vui lòng xác minh lại.", "warning");
                return;
            }

            int waitMinutes;
            if (!CanSendOtpNow(out waitMinutes))
            {
                ucAlert.Show("Bạn đã yêu cầu gửi lại OTP quá nhiều lần (tối đa " + MaxOtpSendsPerWindow + " lần trong " + OtpRateLimitWindowMinutes + " phút). Vui lòng thử lại sau khoảng " + waitMinutes + " phút.", "warning");
                return;
            }

            try
            {
                string email = Convert.ToString(Session[SessionResetEmail]);
                string fullName = Convert.ToString(Session[SessionResetFullName]);
                string newOtp = GenerateOtpCode();

                EmailHelper.SendOtpEmail(email, fullName, newOtp);
                RecordOtpSend();

                Session[SessionResetOtp] = newOtp;
                Session[SessionResetExpiry] = DateTime.Now.AddMinutes(5);
                Session[SessionResetAttempts] = 0;
                txtOtp.Text = string.Empty;

                ucAlert.Show("Đã gửi lại mã OTP mới về email " + EmailHelper.MaskEmail(email) + ".", "success");
            }
            catch (Exception ex)
            {
                ucAlert.Show("Không thể gửi lại email OTP. Chi tiết: " + ex.Message, "danger");
            }
        }

        protected void btnResetPassword_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            if (Session[SessionResetUserId] == null || Session[SessionResetOtp] == null || Session[SessionResetExpiry] == null)
            {
                ClearResetSession();
                ShowStep1();
                ucAlert.Show("Phiên đặt lại mật khẩu đã hết hạn. Vui lòng xác minh lại.", "warning");
                return;
            }

            DateTime expiry = (DateTime)Session[SessionResetExpiry];
            if (DateTime.Now > expiry)
            {
                ClearResetSession();
                ShowStep1();
                ucAlert.Show("Mã OTP đã hết hạn (quá 5 phút). Vui lòng lấy mã mới.", "warning");
                return;
            }

            int attempts = Session[SessionResetAttempts] != null ? Convert.ToInt32(Session[SessionResetAttempts]) : 0;
            string expectedOtp = Convert.ToString(Session[SessionResetOtp]);
            string inputOtp = (txtOtp.Text ?? string.Empty).Trim();

            if (!string.Equals(expectedOtp, inputOtp, StringComparison.Ordinal))
            {
                attempts++;
                Session[SessionResetAttempts] = attempts;

                if (attempts >= MaxOtpAttempts)
                {
                    ClearResetSession();
                    ShowStep1();
                    ucAlert.Show("Bạn đã nhập sai mã OTP quá 5 lần. Vui lòng xác minh lại.", "danger");
                    return;
                }

                ucAlert.Show("Mã OTP không chính xác. Còn lại " + (MaxOtpAttempts - attempts) + " lần thử.", "danger");
                return;
            }

            try
            {
                int userId = Convert.ToInt32(Session[SessionResetUserId]);
                string newPassword = txtNewPassword.Text ?? string.Empty;

                bool ok = UserDAL.ResetPassword(userId, newPassword);
                if (!ok)
                {
                    ucAlert.Show("Không tìm thấy tài khoản để đặt lại mật khẩu.", "danger");
                    return;
                }

                ClearResetSession();
                Response.Redirect("~/Login.aspx?reset=1", true);
            }
            catch (Exception ex)
            {
                ucAlert.Show("Không thể đặt lại mật khẩu lúc này. Chi tiết: " + ex.Message, "danger");
            }
        }

        protected void btnBackToStep1_Click(object sender, EventArgs e)
        {
            ClearResetSession();
            ShowStep1();
        }

        private void ShowStep1()
        {
            pnlStep1.Visible = true;
            pnlStep2.Visible = false;
            txtOtp.Text = string.Empty;
        }

        private void ClearResetSession()
        {
            Session.Remove(SessionResetUserId);
            Session.Remove(SessionResetUsername);
            Session.Remove(SessionResetFullName);
            Session.Remove(SessionResetEmail);
            Session.Remove(SessionResetOtp);
            Session.Remove(SessionResetExpiry);
            Session.Remove(SessionResetAttempts);
        }

        private bool CanSendOtpNow(out int waitMinutes)
        {
            waitMinutes = 0;
            var now = DateTime.Now;
            var cutoff = now.AddMinutes(-OtpRateLimitWindowMinutes);
            var history = Session[SessionResetSendTimes] as List<DateTime>;
            if (history == null) return true;

            history = history.Where(t => t > cutoff).OrderBy(t => t).ToList();
            Session[SessionResetSendTimes] = history;

            if (history.Count >= MaxOtpSendsPerWindow)
            {
                var remaining = history[0].AddMinutes(OtpRateLimitWindowMinutes) - now;
                waitMinutes = Math.Max(1, (int)Math.Ceiling(remaining.TotalMinutes));
                return false;
            }
            return true;
        }

        private void RecordOtpSend()
        {
            var now = DateTime.Now;
            var cutoff = now.AddMinutes(-OtpRateLimitWindowMinutes);
            var history = (Session[SessionResetSendTimes] as List<DateTime>) ?? new List<DateTime>();
            history = history.Where(t => t > cutoff).ToList();
            history.Add(now);
            Session[SessionResetSendTimes] = history;
        }

        private static string GenerateOtpCode()
        {
            using (var rng = RandomNumberGenerator.Create())
            {
                byte[] bytes = new byte[4];
                rng.GetBytes(bytes);
                uint value = BitConverter.ToUInt32(bytes, 0) % 900000u + 100000u;
                return value.ToString();
            }
        }
    }
}
