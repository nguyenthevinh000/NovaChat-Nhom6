using System;
using System.Collections.Generic;
using System.Web.UI.WebControls;
using NovaChat.Controls;
using NovaChat.DAL;
using NovaChat.Helpers;

namespace NovaChat
{
    /// <summary>
    /// PHẦN CỦA NGUYỄN THẾ VINH (0024417794 — Nhóm trưởng)
    /// Trang Chat realtime 1-1 & nhóm (SignalR + EF6 + LINQ + Bootstrap 5).
    /// </summary>
    public partial class ChatPage : System.Web.UI.Page
    {
        protected Panel pnlDemoLogin;
        protected DropDownList ddlDemoUsers;
        protected Button btnDemoSignIn;
        protected Panel pnlChatWorkspace;
        protected ucAlert ucAlert;
        protected TextBox txtGroupTitle;
        protected CheckBoxList cblGroupMembers;
        protected Button btnCreateGroup;

        protected int CurrentUserId { get { return SessionHelper.CurrentUserId; } }
        protected string CurrentUserFullName { get { return SessionHelper.CurrentFullName; } }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!SessionHelper.IsLoggedIn)
            {
                pnlDemoLogin.Visible = true;
                pnlChatWorkspace.Visible = false;
                if (!IsPostBack)
                {
                    var users = ChatDAL.GetDemoUsers();
                    ddlDemoUsers.Items.Clear();
                    foreach (var u in users)
                    {
                        ddlDemoUsers.Items.Add(new ListItem(u.FullName + " (@" + u.Username + " - " + u.Role + ")", u.UserId.ToString()));
                    }
                }
                return;
            }

            pnlDemoLogin.Visible = false;
            pnlChatWorkspace.Visible = true;

            if (!IsPostBack)
            {
                BindFriendsForGroup();
            }
        }

        protected void btnDemoSignIn_Click(object sender, EventArgs e)
        {
            int uid;
            if (int.TryParse(ddlDemoUsers.SelectedValue, out uid))
            {
                var user = ChatDAL.GetUserById(uid);
                if (user != null)
                {
                    SessionHelper.SignIn(user);
                    Response.Redirect("~/Chat.aspx", true);
                }
            }
        }

        private void BindFriendsForGroup()
        {
            var friends = ChatDAL.GetAcceptedFriends(SessionHelper.CurrentUserId);
            cblGroupMembers.Items.Clear();
            foreach (var f in friends)
            {
                cblGroupMembers.Items.Add(new ListItem(" " + f.FullName + " (@" + f.Username + ")", f.UserId.ToString()));
            }
        }

        protected void btnCreateGroup_Click(object sender, EventArgs e)
        {
            string title = (txtGroupTitle.Text ?? string.Empty).Trim();
            if (string.IsNullOrEmpty(title))
            {
                ucAlert.Show("Vui lòng nhập tên phòng nhóm trước khi tạo.", "danger");
                return;
            }

            var selectedIds = new List<int>();
            foreach (ListItem item in cblGroupMembers.Items)
            {
                if (item.Selected) selectedIds.Add(int.Parse(item.Value));
            }

            int newCid = ChatDAL.CreateGroupConversation(title, SessionHelper.CurrentUserId, selectedIds);
            Response.Redirect("~/Chat.aspx?cid=" + newCid, true);
        }
    }
}
