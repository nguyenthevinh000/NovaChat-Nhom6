using System;
using System.Web.UI.WebControls;
using NovaChat.DAL;
using NovaChat.Models;

namespace NovaChat.Admin
{
    // PHẦN CỦA TRẦN HỮU LỢI (0024417924)
    public partial class DashboardPage : System.Web.UI.Page
    {
        protected Literal litTotalUsers;
        protected Literal litOnlineUsers;
        protected Literal litTotalMessages;
        protected Literal litTotalGroups;
        protected Literal litPendingReports;
        protected Button btnRefresh;
        protected GridView gvLogs;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                BindDashboard();
            }
        }

        protected void btnRefresh_Click(object sender, EventArgs e)
        {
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

            gvLogs.DataSource = AdminDAL.GetRecentLogs(20);
            gvLogs.DataBind();
        }
    }
}
