using System;
using NovaChat.Helpers;

namespace NovaChat
{
    public partial class DefaultPage : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (SessionHelper.IsLoggedIn)
            {
                Response.Redirect(SessionHelper.IsAdmin ? "~/Admin/Dashboard.aspx" : "~/Chat.aspx", true);
            }
        }
    }
}
