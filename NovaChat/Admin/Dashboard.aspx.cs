using System;
using System.Web.UI.WebControls;
using NovaChat.DAL;
using NovaChat.Models;

namespace NovaChat.Admin
{

    public partial class DashboardPage : System.Web.UI.Page
    {
        protected Literal litTotalUsers;
        protected Literal litOnlineUsers;
        protected Literal litTotalMessages;
        protected Literal litTotalGroups;
        protected Literal litPendingReports;
        protected Button btnRefresh;
        protected GridView gvLogs;
        protected Literal litLogPagingInfo;
        protected DropDownList ddlLogPageSize;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                BindDashboard();
            }
        }

        protected void btnRefresh_Click(object sender, EventArgs e)
        {
            gvLogs.PageIndex = 0;
            BindDashboard();
        }

        protected void gvLogs_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvLogs.PageIndex = e.NewPageIndex;
            BindDashboard();
        }

        protected void ddlLogPageSize_SelectedIndexChanged(object sender, EventArgs e)
        {
            int size;
            if (int.TryParse(ddlLogPageSize.SelectedValue, out size) && size > 0)
            {
                gvLogs.PageSize = size;
            }
            gvLogs.PageIndex = 0;
            BindDashboard();
        }

        private void BindDashboard()
        {
            DashboardStats stats = AdminDAL.GetDashboardStats();
            litTotalUsers.Text = stats.TotalUsers.ToString("N0");
            litOnlineUsers.Text = stats.OnlineUsers.ToString("N0");
            litTotalMessages.Text = stats.TotalMessages.ToString("N0");
            litTotalGroups.Text = stats.TotalGroups.ToString("N0");
            litPendingReports.Text = stats.PendingReports.ToString("N0");

            var logs = AdminDAL.GetRecentLogs(100);
            int totalPages = Math.Max(1, (int)Math.Ceiling(logs.Count / (double)gvLogs.PageSize));
            if (gvLogs.PageIndex >= totalPages) gvLogs.PageIndex = totalPages - 1;

            gvLogs.DataSource = logs;
            gvLogs.DataBind();

            if (litLogPagingInfo != null)
            {
                litLogPagingInfo.Text = string.Format("Trang {0} / {1} · Tổng {2} nhật ký gần đây", gvLogs.PageIndex + 1, totalPages, logs.Count);
            }
        }
    }
}
