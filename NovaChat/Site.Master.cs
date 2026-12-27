using System;
using System.Web.UI.HtmlControls;
using System.Web.UI.WebControls;
using NovaChat.DAL;
using NovaChat.Helpers;

namespace NovaChat
{
    public partial class SiteMaster : System.Web.UI.MasterPage
    {
        protected Panel pnlGuestTopbar;
        protected HtmlGenericControl appShell;
        protected Panel pnlSideRail;
        protected Image imgRailAvatar;
        protected HyperLink lnkChat;
        protected HyperLink lnkFriends;
        protected HyperLink lnkProfile;
        protected HyperLink lnkAdmin;
        protected Label lblChatBadge;
        protected Label lblFriendBadge;
        protected LinkButton btnLogout;

        protected void Page_Load(object sender, EventArgs e)
        {
            BindShell();
        }

        protected void Page_PreRender(object sender, EventArgs e)
        {
            BindShell();
        }

        private void BindShell()
        {
            bool loggedIn = SessionHelper.IsLoggedIn;
            pnlGuestTopbar.Visible = !loggedIn;
            pnlSideRail.Visible = loggedIn;
            appShell.Attributes["class"] = loggedIn ? "app-shell" : "app-shell-guest";

            if (!loggedIn) return;

            string avatar = string.IsNullOrWhiteSpace(SessionHelper.CurrentAvatar)
                ? "Assets/images/avatar-default.svg"
                : SessionHelper.CurrentAvatar;

            imgRailAvatar.ImageUrl = avatar.StartsWith("http", StringComparison.OrdinalIgnoreCase)
                ? avatar
                : ResolveUrl("~/" + avatar.TrimStart('~', '/'));
            imgRailAvatar.ToolTip = SessionHelper.CurrentFullName + " (" + SessionHelper.CurrentRole + ")";

            lnkAdmin.Visible = SessionHelper.IsAdmin;

            try
            {
                int unreadMsgs = ChatDAL.GetTotalUnreadCount(SessionHelper.CurrentUserId);
                if (lblChatBadge != null)
                {
                    lblChatBadge.Visible = unreadMsgs > 0;
                    lblChatBadge.Text = unreadMsgs > 99 ? "99+" : unreadMsgs.ToString();
                }

                int pendingFriends = FriendDAL.GetPendingReceivedCount(SessionHelper.CurrentUserId);
                if (lblFriendBadge != null)
                {
                    lblFriendBadge.Visible = pendingFriends > 0;
                    lblFriendBadge.Text = pendingFriends > 99 ? "99+" : pendingFriends.ToString();
                }
            }
            catch { }

            string path = (Request.AppRelativeCurrentExecutionFilePath ?? string.Empty).ToLowerInvariant();
            SetActive(lnkChat, path.EndsWith("/chat.aspx"));
            SetActive(lnkFriends, path.EndsWith("/friends.aspx"));
            SetActive(lnkProfile, path.EndsWith("/profile.aspx"));
            SetActive(lnkAdmin, path.StartsWith("~/admin/"));
        }

        private static void SetActive(HyperLink link, bool isActive)
        {
            if (link == null) return;
            link.CssClass = isActive ? "rail-btn active" : "rail-btn";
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
                    // Không chặn đăng xuất nếu DB tạm lỗi
                }
            }
            SessionHelper.SignOut();
            Response.Redirect("~/Login.aspx", true);
        }
    }
}
