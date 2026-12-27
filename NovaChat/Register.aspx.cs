using System;
using System.Web.UI.WebControls;
using NovaChat.Controls;
using NovaChat.DAL;
using NovaChat.Helpers;

namespace NovaChat
{
    // PHẦN CỦA NGUYỄN THỊ NGỌC THANH (0024417865)
    public partial class RegisterPage : System.Web.UI.Page
    {
        protected ucAlert ucAlert;
        protected TextBox txtUsername;
        protected TextBox txtFullName;
        protected TextBox txtEmail;
        protected TextBox txtPhone;
        protected TextBox txtPassword;
        protected TextBox txtConfirmPassword;
        protected Button btnRegister;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (SessionHelper.IsLoggedIn)
            {
                Response.Redirect("~/Default.aspx", true);
            }
        }

        protected void cvUsernameUnique_ServerValidate(object source, ServerValidateEventArgs args)
        {
            string username = (args.Value ?? string.Empty).Trim();
            if (string.IsNullOrEmpty(username))
            {
                args.IsValid = true;
                return;
            }
            try
            {
                args.IsValid = !UserDAL.ExistsUsername(username);
            }
            catch
            {
                args.IsValid = false;
            }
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
                args.IsValid = !UserDAL.ExistsEmail(email);
            }
            catch
            {
                args.IsValid = false;
            }
        }

        protected void btnRegister_Click(object sender, EventArgs e)
        {
            Page.Validate("RegisterGroup");
            if (!Page.IsValid) return;

            try
            {
                UserDAL.Register(
                    txtUsername.Text,
                    txtPassword.Text,
                    txtFullName.Text,
                    txtEmail.Text,
                    txtPhone.Text
                );

                Response.Redirect("~/Login.aspx?registered=1", true);
            }
            catch (InvalidOperationException ex)
            {
                ucAlert.Show(ex.Message, "danger");
            }
            catch (Exception ex)
            {
                ucAlert.Show("Đã xảy ra lỗi khi đăng ký tài khoản: " + ex.Message, "danger");
            }
        }
    }
}
