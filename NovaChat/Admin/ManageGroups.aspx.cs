using System;
using System.Web.UI.WebControls;
using NovaChat.Controls;
using NovaChat.DAL;
using NovaChat.Helpers;

namespace NovaChat.Admin
{
    // PHẦN CỦA TRẦN HỮU LỢI (0024417924)
    public partial class ManageGroupsPage : System.Web.UI.Page
    {
        protected ucAlert ucAlert;
        protected TextBox txtSearch;
        protected Button btnSearch;
        protected Button btnReset;
        protected GridView gvGroups;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                BindGroups();
            }
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            gvGroups.PageIndex = 0;
            BindGroups();
        }

        protected void btnReset_Click(object sender, EventArgs e)
        {
            txtSearch.Text = "";
            gvGroups.PageIndex = 0;
            BindGroups();
        }

        protected void gvGroups_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvGroups.PageIndex = e.NewPageIndex;
            BindGroups();
        }

        protected void gvGroups_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "DeleteGroup")
                return;

            int conversationId;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out conversationId))
                return;

            if (AdminDAL.DeleteGroup(conversationId))
            {
                string detail = string.Format("Giải tán phòng nhóm ID #{0} (xóa kèm thành viên và tin nhắn)", conversationId);
                AdminDAL.LogActivity(SessionHelper.CurrentUserId, "DELETE_GROUP", detail, Request.UserHostAddress);
                ucAlert.Show(detail + " thành công.", "success");
            }
            else
            {
                ucAlert.Show("Không tìm thấy phòng nhóm hoặc phòng nhóm đã bị xóa.", "danger");
            }

            BindGroups();
        }

        private void BindGroups()
        {
            gvGroups.DataSource = AdminDAL.GetAllGroups(txtSearch.Text);
            gvGroups.DataBind();
        }
    }
}
