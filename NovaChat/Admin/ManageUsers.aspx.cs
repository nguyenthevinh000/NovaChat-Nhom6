using System;
using System.Web.UI.WebControls;
using NovaChat.Controls;
using NovaChat.DAL;
using NovaChat.Helpers;
using NovaChat.Models;

namespace NovaChat.Admin
{

    public partial class ManageUsersPage : System.Web.UI.Page
    {
        protected ucAlert ucAlert;
        protected TextBox txtSearch;
        protected DropDownList ddlRole;
        protected DropDownList ddlStatus;
        protected Button btnFilter;
        protected Button btnReset;
        protected GridView gvUsers;
        protected Literal litPagingInfo;
        protected DropDownList ddlPageSize;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                BindUsers();
            }
        }

        protected bool IsCurrentAdmin(object userIdObj)
        {
            if (userIdObj == null) return false;
            return Convert.ToInt32(userIdObj) == SessionHelper.CurrentUserId;
        }

        protected void btnFilter_Click(object sender, EventArgs e)
        {
            gvUsers.PageIndex = 0;
            BindUsers();
        }

        protected void btnReset_Click(object sender, EventArgs e)
        {
            txtSearch.Text = "";
            ddlRole.SelectedIndex = 0;
            ddlStatus.SelectedIndex = 0;
            gvUsers.PageIndex = 0;
            BindUsers();
        }

        protected void gvUsers_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvUsers.PageIndex = e.NewPageIndex;
            BindUsers();
        }

        protected void ddlPageSize_SelectedIndexChanged(object sender, EventArgs e)
        {
            int size;
            if (int.TryParse(ddlPageSize.SelectedValue, out size) && size > 0)
            {
                gvUsers.PageSize = size;
            }
            gvUsers.PageIndex = 0;
            BindUsers();
        }

        protected void gvUsers_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "ToggleLock" && e.CommandName != "ToggleRole")
                return;

            int targetUserId;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out targetUserId))
                return;

            if (targetUserId == SessionHelper.CurrentUserId)
            {
                ucAlert.Show("Bạn không thể tự khóa hoặc tự thay đổi quyền tài khoản đang đăng nhập!", "danger");
                return;
            }

            User target = AdminDAL.GetUserById(targetUserId);
            if (target == null)
            {
                ucAlert.Show("Không tìm thấy người dùng.", "danger");
                BindUsers();
                return;
            }

            string ip = Request.UserHostAddress;

            if (e.CommandName == "ToggleLock")
            {
                string newStatus = target.Status == "Active" ? "Locked" : "Active";
                if (AdminDAL.SetUserStatus(targetUserId, newStatus))
                {
                    string action = newStatus == "Locked" ? "LOCK_USER" : "UNLOCK_USER";
                    string detail = (newStatus == "Locked" ? "Khóa tài khoản: " : "Mở khóa tài khoản: ") + target.Username;
                    AdminDAL.LogActivity(SessionHelper.CurrentUserId, action, detail, ip);
                    ucAlert.Show(detail + " thành công.", "success");
                }
            }
            else if (e.CommandName == "ToggleRole")
            {
                string newRole = target.Role == "Admin" ? "User" : "Admin";
                if (AdminDAL.SetUserRole(targetUserId, newRole))
                {
                    string detail = string.Format("Đổi quyền tài khoản {0} từ {1} sang {2}", target.Username, target.Role, newRole);
                    AdminDAL.LogActivity(SessionHelper.CurrentUserId, "CHANGE_ROLE", detail, ip);
                    ucAlert.Show(detail + " thành công.", "success");
                }
            }

            BindUsers();
        }

        private void BindUsers()
        {
            var users = AdminDAL.GetAllUsers(txtSearch.Text, ddlRole.SelectedValue, ddlStatus.SelectedValue);
            int totalPages = Math.Max(1, (int)Math.Ceiling(users.Count / (double)gvUsers.PageSize));
            if (gvUsers.PageIndex >= totalPages) gvUsers.PageIndex = totalPages - 1;

            gvUsers.DataSource = users;
            gvUsers.DataBind();

            if (litPagingInfo != null)
            {
                litPagingInfo.Text = string.Format("Trang {0} / {1} · Tổng {2} người dùng", gvUsers.PageIndex + 1, totalPages, users.Count);
            }
        }
    }
}
