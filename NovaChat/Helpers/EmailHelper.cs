using System;
using System.Configuration;
using System.Net;
using System.Net.Mail;
using System.Text;

namespace NovaChat.Helpers
{
    public static class EmailHelper
    {
        public static bool IsConfigured()
        {
            string user = ConfigurationManager.AppSettings["SmtpUser"];
            string pass = ConfigurationManager.AppSettings["SmtpPass"];
            return !string.IsNullOrWhiteSpace(user) &&
                   !string.IsNullOrWhiteSpace(pass) &&
                   !user.Contains("your_email@gmail.com") &&
                   !pass.Contains("your_16_char_app_password");
        }

        public static void SendOtpEmail(string toEmail, string fullName, string otpCode)
        {
            string host = ConfigurationManager.AppSettings["SmtpHost"];
            if (string.IsNullOrWhiteSpace(host)) host = "smtp.gmail.com";

            int port = 587;
            int.TryParse(ConfigurationManager.AppSettings["SmtpPort"], out port);
            if (port <= 0) port = 587;

            string smtpUser = (ConfigurationManager.AppSettings["SmtpUser"] ?? string.Empty).Trim();
            string smtpPass = (ConfigurationManager.AppSettings["SmtpPass"] ?? string.Empty).Trim().Replace(" ", "");
            string fromName = ConfigurationManager.AppSettings["SmtpFromName"];
            if (string.IsNullOrWhiteSpace(fromName)) fromName = "NovaChat Nhóm 6";

            if (!IsConfigured())
            {
                throw new InvalidOperationException("Chưa cấu hình tài khoản Gmail gửi OTP trong secrets.config hoặc Web.config (SmtpUser / SmtpPass).");
            }

            string displayName = string.IsNullOrWhiteSpace(fullName) ? "bạn" : WebUtility.HtmlEncode(fullName.Trim());
            string safeOtp = WebUtility.HtmlEncode(otpCode);

            string htmlBody =
                "<div style='font-family:Arial,sans-serif;max-width:520px;margin:0 auto;padding:24px;border:1px solid #e2e8f0;border-radius:10px;'>" +
                "<h2 style='color:#00568c;margin-top:0;'>NovaChat — Mã xác nhận đặt lại mật khẩu</h2>" +
                "<p>Xin chào <strong>" + displayName + "</strong>,</p>" +
                "<p>Bạn vừa yêu cầu đặt lại mật khẩu cho tài khoản NovaChat. Mã xác nhận OTP của bạn là:</p>" +
                "<div style='background:#f1f5f9;border-radius:8px;padding:16px;text-align:center;margin:20px 0;'>" +
                "<span style='font-size:28px;font-weight:bold;letter-spacing:6px;color:#00568c;'>" + safeOtp + "</span>" +
                "</div>" +
                "<p style='font-size:13px;color:#475569;'>Mã OTP có hiệu lực trong <strong>5 phút</strong>. Vui lòng không chia sẻ mã này với bất kỳ ai.</p>" +
                "<p style='font-size:13px;color:#64748b;margin-bottom:0;'>Nếu bạn không thực hiện yêu cầu này, hãy bỏ qua email này.</p>" +
                "</div>";

            using (var message = new MailMessage())
            {
                message.From = new MailAddress(smtpUser, fromName, Encoding.UTF8);
                message.To.Add(new MailAddress(toEmail.Trim()));
                message.Subject = "[NovaChat] Mã OTP đặt lại mật khẩu";
                message.SubjectEncoding = Encoding.UTF8;
                message.Body = htmlBody;
                message.BodyEncoding = Encoding.UTF8;
                message.IsBodyHtml = true;

                ServicePointManager.SecurityProtocol |= SecurityProtocolType.Tls12;
                using (var client = new SmtpClient(host, port))
                {
                    client.EnableSsl = true;
                    client.UseDefaultCredentials = false;
                    client.Credentials = new NetworkCredential(smtpUser, smtpPass);
                    client.DeliveryMethod = SmtpDeliveryMethod.Network;
                    client.Timeout = 15000;
                    client.Send(message);
                }
            }
        }

        public static string MaskEmail(string email)
        {
            if (string.IsNullOrWhiteSpace(email) || !email.Contains("@"))
                return email ?? string.Empty;

            var parts = email.Trim().Split('@');
            string local = parts[0];
            string domain = parts[1];
            if (local.Length <= 2)
                return local[0] + "***@" + domain;

            return local.Substring(0, 2) + "***@" + domain;
        }
    }
}
