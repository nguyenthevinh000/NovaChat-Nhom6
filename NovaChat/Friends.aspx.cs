using System;
using System.Web;
using System.Web.UI.WebControls;
using NovaChat.Controls;
using NovaChat.DAL;
using NovaChat.Helpers;

namespace NovaChat
{

    public partial class FriendsPage : System.Web.UI.Page
    {
        protected ucAlert ucAlert;
        protected MultiView mvFriends;
        protected Button btnTabFriends;
        protected Button btnTabRequests;
        protected Button btnTabSearch;
        protected Button btnTabBlocked;

        protected Repeater rptFriends;
        protected Panel pnlNoFriends;

        protected Repeater rptPending;
        protected Panel pnlNoPending;

        protected TextBox txtSearchKeyword;
        protected Repeater rptSearch;
        protected Panel pnlNoSearch;
        protected Panel pnlLoadMoreSearch;
        protected Button btnLoadMoreSearch;

        protected Repeater rptBlocked;
        protected Panel pnlNoBlocked;

        private const int SearchPageSize = 20;

        private int SearchLimit
        {
            get
            {
                object val = ViewState["SearchLimit"];
                int n = val != null ? Convert.ToInt32(val) : SearchPageSize;
                return n > 0 ? n : SearchPageSize;
            }
            set { ViewState["SearchLimit"] = value > 0 ? value : SearchPageSize; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            SessionHelper.RequireLogin(Response);

            if (!IsPostBack)
            {
                SearchLimit = SearchPageSize;
                BindTabCounts();
                BindActiveTab(0);
                UpdateTabStyles(0);
            }
        }

        private void BindTabCounts()
        {
            int userId = SessionHelper.CurrentUserId;
            int friendCount, pendingCount, blockedCount;
            FriendDAL.GetTabCounts(userId, out friendCount, out pendingCount, out blockedCount);
            btnTabFriends.Text = string.Format("Bạn bè ({0})", friendCount);
            btnTabRequests.Text = string.Format("Lời mời ({0})", pendingCount);
            btnTabBlocked.Text = string.Format("Đã chặn ({0})", blockedCount);
        }

        private void BindActiveTab(int activeIndex)
        {
            int userId = SessionHelper.CurrentUserId;
            switch (activeIndex)
            {
                case 0:
                    var friends = FriendDAL.GetFriends(userId);
                    rptFriends.DataSource = friends;
                    rptFriends.DataBind();
                    pnlNoFriends.Visible = friends.Count == 0;
                    break;
                case 1:
                    var pending = FriendDAL.GetPendingReceived(userId);
                    rptPending.DataSource = pending;
                    rptPending.DataBind();
                    pnlNoPending.Visible = pending.Count == 0;
                    break;
                case 2:
                    bool hasMore;
                    var users = FriendDAL.SearchUsers(userId, txtSearchKeyword.Text, 0, SearchLimit, out hasMore);
                    rptSearch.DataSource = users;
                    rptSearch.DataBind();
                    pnlNoSearch.Visible = users.Count == 0;
                    if (pnlLoadMoreSearch != null) pnlLoadMoreSearch.Visible = hasMore;
                    break;
                case 3:
                    var blocked = FriendDAL.GetBlockedUsers(userId);
                    rptBlocked.DataSource = blocked;
                    rptBlocked.DataBind();
                    pnlNoBlocked.Visible = blocked.Count == 0;
                    break;
            }
        }

        private void UpdateTabStyles(int activeIndex)
        {
            mvFriends.ActiveViewIndex = activeIndex;
            btnTabFriends.CssClass = activeIndex == 0 ? "ftab-btn ftab-active" : "ftab-btn";
            btnTabRequests.CssClass = activeIndex == 1 ? "ftab-btn ftab-active" : "ftab-btn";
            btnTabSearch.CssClass = activeIndex == 2 ? "ftab-btn ftab-active" : "ftab-btn";
            btnTabBlocked.CssClass = activeIndex == 3 ? "ftab-btn ftab-active" : "ftab-btn";
        }

        protected string ResolveAvatar(object avatarObj)
        {
            string raw = Convert.ToString(avatarObj);
            if (string.IsNullOrWhiteSpace(raw)) raw = "Assets/images/avatar-default.svg";
            if (raw.StartsWith("http://", StringComparison.OrdinalIgnoreCase) ||
                raw.StartsWith("https://", StringComparison.OrdinalIgnoreCase))
                return HttpUtility.HtmlAttributeEncode(raw);
            return HttpUtility.HtmlAttributeEncode(ResolveUrl("~/" + raw.TrimStart('~', '/')));
        }

        protected void btnTab_Click(object sender, EventArgs e)
        {
            var btn = sender as Button;
            int idx;
            if (btn != null && int.TryParse(btn.CommandArgument, out idx))
            {
                BindTabCounts();
                BindActiveTab(idx);
                UpdateTabStyles(idx);
            }
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            SearchLimit = SearchPageSize;
            BindTabCounts();
            BindActiveTab(2);
            UpdateTabStyles(2);
        }

        protected void btnClearSearch_Click(object sender, EventArgs e)
        {
            txtSearchKeyword.Text = string.Empty;
            SearchLimit = SearchPageSize;
            BindTabCounts();
            BindActiveTab(2);
            UpdateTabStyles(2);
        }

        protected void btnLoadMoreSearch_Click(object sender, EventArgs e)
        {
            SearchLimit += SearchPageSize;
            BindTabCounts();
            BindActiveTab(2);
            UpdateTabStyles(2);
        }

        protected void rptFriends_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            int userId = SessionHelper.CurrentUserId;
            int argId;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out argId)) return;

            try
            {
                if (e.CommandName == "Chat")
                {
                    int convId = FriendDAL.GetOrCreatePrivateConversation(userId, argId);
                    Response.Redirect("~/Chat.aspx?cid=" + convId, true);
                    return;
                }

                if (e.CommandName == "Remove")
                {
                    bool removed = FriendDAL.RemoveFriendship(argId, userId);
                    ucAlert.Show(removed ? "Đã hủy kết bạn." : "Không thể hủy kết bạn.", removed ? "success" : "danger");
                }
                else if (e.CommandName == "Block")
                {
                    bool blocked = FriendDAL.BlockUser(userId, argId);
                    ucAlert.Show(blocked ? "Đã chặn người dùng này." : "Không thể chặn người dùng.", blocked ? "info" : "danger");
                }
            }
            catch (Exception ex)
            {
                ucAlert.Show("Đã xảy ra lỗi: " + ex.Message, "danger");
            }

            BindTabCounts();
            BindActiveTab(0);
            UpdateTabStyles(0);
        }

        protected void rptBlocked_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            int userId = SessionHelper.CurrentUserId;
            int fid;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out fid)) return;

            if (e.CommandName == "Unblock")
            {
                bool ok = FriendDAL.UnblockUser(fid, userId);
                ucAlert.Show(ok ? "Đã bỏ chặn người dùng." : "Không thể bỏ chặn.", ok ? "success" : "danger");
            }
            BindTabCounts();
            BindActiveTab(3);
            UpdateTabStyles(3);
        }

        protected void rptPending_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            int userId = SessionHelper.CurrentUserId;
            int friendshipId;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out friendshipId)) return;

            try
            {
                if (e.CommandName == "Accept")
                {
                    bool ok = FriendDAL.AcceptRequest(friendshipId, userId);
                    ucAlert.Show(ok ? "Đã chấp nhận lời mời kết bạn!" : "Không thể chấp nhận lời mời.", ok ? "success" : "danger");
                }
                else if (e.CommandName == "Reject")
                {
                    bool ok = FriendDAL.RemoveFriendship(friendshipId, userId);
                    ucAlert.Show(ok ? "Đã từ chối lời mời kết bạn." : "Không thể từ chối lời mời.", ok ? "info" : "danger");
                }
            }
            catch (Exception ex)
            {
                ucAlert.Show("Đã xảy ra lỗi: " + ex.Message, "danger");
            }

            BindTabCounts();
            BindActiveTab(1);
            UpdateTabStyles(1);
        }

        protected void rptSearch_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            int userId = SessionHelper.CurrentUserId;
            int argId;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out argId)) return;

            try
            {
                if (e.CommandName == "SendRequest")
                {
                    bool ok = FriendDAL.SendFriendRequest(userId, argId);
                    ucAlert.Show(ok ? "Đã gửi lời mời kết bạn!" : "Lời mời đã tồn tại hoặc không hợp lệ.", ok ? "success" : "warning");
                }
                else if (e.CommandName == "Accept")
                {
                    bool ok = FriendDAL.AcceptRequest(argId, userId);
                    ucAlert.Show(ok ? "Đã chấp nhận lời mời kết bạn!" : "Không thể chấp nhận lời mời.", ok ? "success" : "danger");
                }
                else if (e.CommandName == "CancelRequest")
                {
                    bool ok = FriendDAL.RemoveFriendship(argId, userId);
                    ucAlert.Show(ok ? "Đã hủy lời mời kết bạn." : "Không thể hủy lời mời.", ok ? "info" : "danger");
                }
                else if (e.CommandName == "Chat")
                {
                    int convId = FriendDAL.GetOrCreatePrivateConversation(userId, argId);
                    Response.Redirect("~/Chat.aspx?cid=" + convId, true);
                    return;
                }
            }
            catch (Exception ex)
            {
                ucAlert.Show("Đã xảy ra lỗi: " + ex.Message, "danger");
            }

            BindTabCounts();
            BindActiveTab(2);
            UpdateTabStyles(2);
        }
    }
}
