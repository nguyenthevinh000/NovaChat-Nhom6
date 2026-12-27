using System;
using System.Web.UI.WebControls;
using NovaChat.Helpers;

namespace NovaChat
{
    public partial class AdminMaster : System.Web.UI.MasterPage
    {
        protected Literal litAdminName;
        protected HyperLink lnkDashboard;
        protected HyperLink lnkUsers;
        protected HyperLink lnkGroups;
        protected HyperLink lnkReports;
        protected LinkButton btnLogout;

        protected void Page_Init(object sender, EventArgs e)
        {
            // TEMP TEST ONLY (xóa trước khi commit): tự đăng nhập admin khi Login.aspx chưa hoàn thiện
            if (!SessionHelper.IsLoggedIn && Request.IsLocal)
            {
                var admin = NovaChat.DAL.AdminDAL.GetUserById(1);
                if (admin != null) SessionHelper.SignIn(admin);
            }

            // Bắt buộc đăng nhập với quyền Admin khi truy cập /Admin/*
            SessionHelper.RequireAdmin(Response);
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (litAdminName != null)
            {
                string displayName = !string.IsNullOrEmpty(SessionHelper.CurrentFullName)
                    ? SessionHelper.CurrentFullName
                    : SessionHelper.CurrentUsername;
                litAdminName.Text = Server.HtmlEncode(displayName);
            }

            HighlightActiveMenu();
        }

        private void HighlightActiveMenu()
        {
            string path = (Request.AppRelativeCurrentExecutionFilePath ?? "").ToLowerInvariant();
            if (path.EndsWith("/dashboard.aspx"))
                lnkDashboard.CssClass += " active";
            else if (path.EndsWith("/manageusers.aspx"))
                lnkUsers.CssClass += " active";
            else if (path.EndsWith("/managegroups.aspx"))
                lnkGroups.CssClass += " active";
            else if (path.EndsWith("/managereports.aspx"))
                lnkReports.CssClass += " active";
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            SessionHelper.SignOut();
            Response.Redirect("~/Login.aspx", true);
        }
    }
}
