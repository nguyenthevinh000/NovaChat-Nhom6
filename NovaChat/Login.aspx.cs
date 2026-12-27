using System;
using System.Web.UI.WebControls;
using NovaChat.Controls;
using NovaChat.DAL;
using NovaChat.Helpers;

namespace NovaChat
{

    public partial class LoginPage : System.Web.UI.Page
    {
        protected ucAlert ucAlert;
        protected TextBox txtUsername;
        protected TextBox txtPassword;
        protected Button btnLogin;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (SessionHelper.IsLoggedIn)
            {
                Response.Redirect(SessionHelper.IsAdmin ? "~/Admin/Dashboard.aspx" : "~/Default.aspx", true);
                return;
            }

            if (!IsPostBack)
            {
                if (Request.QueryString["registered"] == "1")
                {
                    ucAlert.Show("Đăng ký tài khoản thành công! Vui lòng đăng nhập để bắt đầu sử dụng.", "success");
                }
                else if (Request.QueryString["reset"] == "1")
                {
                    ucAlert.Show("Đặt lại mật khẩu thành công! Vui lòng đăng nhập bằng mật khẩu mới.", "success");
                }
            }
        }

        protected void btnLogin_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            string usernameOrEmail = (txtUsername.Text ?? string.Empty).Trim();
            string password = txtPassword.Text ?? string.Empty;

            try
            {
                var user = UserDAL.Authenticate(usernameOrEmail, password);
                if (user == null)
                {
                    ucAlert.Show("Tên đăng nhập/Email hoặc mật khẩu không chính xác.", "danger");
                    return;
                }

                if (string.Equals(user.Status, "Locked", StringComparison.OrdinalIgnoreCase))
                {
                    ucAlert.Show("Tài khoản của bạn đã bị khóa bởi quản trị viên. Vui lòng liên hệ hỗ trợ.", "danger");
                    return;
                }

                UserDAL.SetOnlineStatus(user.UserId, true);
                user.IsOnline = true;
                SessionHelper.SignIn(user);

                string returnUrl = Request.QueryString["returnUrl"];
                if (!string.IsNullOrEmpty(returnUrl) && returnUrl.StartsWith("/") && !returnUrl.StartsWith("//"))
                {
                    Response.Redirect(returnUrl, true);
                    return;
                }

                Response.Redirect(SessionHelper.IsAdmin ? "~/Admin/Dashboard.aspx" : "~/Chat.aspx", true);
            }
            catch (Exception ex)
            {
                ucAlert.Show("Không thể đăng nhập lúc này. Chi tiết: " + ex.Message, "danger");
            }
        }
    }
}
