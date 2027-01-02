using System;
using System.Web.UI.WebControls;
using NovaChat.Controls;
using NovaChat.DAL;
using NovaChat.Helpers;

namespace NovaChat.Admin
{

    public partial class ManageGroupsPage : System.Web.UI.Page
    {
        protected ucAlert ucAlert;
        protected TextBox txtSearch;
        protected Button btnSearch;
        protected Button btnReset;
        protected GridView gvGroups;
        protected Literal litPagingInfo;
        protected DropDownList ddlPageSize;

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

        protected void ddlPageSize_SelectedIndexChanged(object sender, EventArgs e)
        {
            int size;
            if (int.TryParse(ddlPageSize.SelectedValue, out size) && size > 0)
            {
                gvGroups.PageSize = size;
            }
            gvGroups.PageIndex = 0;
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
            var groups = AdminDAL.GetAllGroups(txtSearch.Text);
            int totalPages = Math.Max(1, (int)Math.Ceiling(groups.Count / (double)gvGroups.PageSize));
            if (gvGroups.PageIndex >= totalPages) gvGroups.PageIndex = totalPages - 1;

            gvGroups.DataSource = groups;
            gvGroups.DataBind();

            if (litPagingInfo != null)
            {
                litPagingInfo.Text = string.Format("Trang {0} / {1} · Tổng {2} phòng nhóm", gvGroups.PageIndex + 1, totalPages, groups.Count);
            }
        }
    }
}
