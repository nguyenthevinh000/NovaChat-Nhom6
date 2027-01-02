using System;
using System.Diagnostics;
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

        protected void Page_PreRender(object sender, EventArgs e)
        {
            // Chỉ bind shell 1 lần ở PreRender (sau mọi event handler) để tránh query DB badge 2 lần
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
            catch (Exception ex)
            {
                // Không làm sập trang nếu DB tạm gián đoạn khi lấy số badge
                System.Diagnostics.Trace.TraceWarning("SiteMaster.BindShell badge query failed: " + ex.Message);
            }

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
                catch (Exception ex)
                {
                    // Vẫn cho đăng xuất bình thường ngay cả khi cập nhật trạng thái offline lỗi
                    System.Diagnostics.Trace.TraceWarning("SiteMaster.btnLogout_Click SetOnlineStatus failed: " + ex.Message);
                }
            }
            SessionHelper.SignOut();
            Response.Redirect("~/Login.aspx", true);
        }
    }
}
