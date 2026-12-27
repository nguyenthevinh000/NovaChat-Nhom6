using System;
using System.Web.UI.WebControls;
using NovaChat.Controls;
using NovaChat.DAL;
using NovaChat.Helpers;

namespace NovaChat
{
    public partial class SiteMaster : System.Web.UI.MasterPage
    {
        protected Panel pnlNav;
        protected HyperLink lnkAdmin;
        protected Panel pnlGuest;
        protected Panel pnlUser;
        protected ucUserBadge ucCurrentUser;
        protected Button btnLogout;

        protected void Page_Load(object sender, EventArgs e)
        {
            BindCurrentUserBadge();
        }

        protected void Page_PreRender(object sender, EventArgs e)
        {
            // Cập nhật lại badge nếu trang con (ví dụ Profile.aspx) vừa cập nhật tên hoặc avatar
            BindCurrentUserBadge();
        }

        private void BindCurrentUserBadge()
        {
            bool loggedIn = SessionHelper.IsLoggedIn;
            if (pnlNav != null) pnlNav.Visible = loggedIn;
            if (lnkAdmin != null) lnkAdmin.Visible = loggedIn && SessionHelper.IsAdmin;
            pnlGuest.Visible = !loggedIn;
            pnlUser.Visible = loggedIn;

            if (loggedIn && ucCurrentUser != null)
            {
                ucCurrentUser.FullName = SessionHelper.CurrentFullName;
                ucCurrentUser.AvatarUrl = SessionHelper.CurrentAvatar;
                ucCurrentUser.Role = SessionHelper.CurrentRole;
                ucCurrentUser.IsOnline = true;
                ucCurrentUser.ShowRole = true;
            }
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            if (SessionHelper.IsLoggedIn)
            {
                try
                {
                    UserDAL.SetOnlineStatus(SessionHelper.CurrentUserId, false);
                }
                catch
                {
                    // Không chặn đăng xuất nếu DB tạm thời lỗi
                }
            }
            SessionHelper.SignOut();
            Response.Redirect("~/Login.aspx", true);
        }
    }
}
