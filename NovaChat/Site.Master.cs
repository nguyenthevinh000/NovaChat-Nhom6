using System;
using System.Web.UI.WebControls;
using NovaChat.Helpers;

namespace NovaChat
{
    public partial class SiteMaster : System.Web.UI.MasterPage
    {
        protected Panel pnlGuest;
        protected Panel pnlUser;
        protected Literal litUserName;
        protected Button btnLogout;

        protected void Page_Load(object sender, EventArgs e)
        {
            bool loggedIn = SessionHelper.IsLoggedIn;
            pnlGuest.Visible = !loggedIn;
            pnlUser.Visible = loggedIn;
            if (loggedIn) litUserName.Text = Server.HtmlEncode(SessionHelper.CurrentFullName);
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            SessionHelper.SignOut();
            Response.Redirect("~/Login.aspx", true);
        }
    }
}
