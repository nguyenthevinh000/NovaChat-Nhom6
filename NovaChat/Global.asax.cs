using System;
using NovaChat.DAL;

namespace NovaChat
{
    public class Global : System.Web.HttpApplication
    {
        protected void Application_Start(object sender, EventArgs e) { }

        protected void Session_End(object sender, EventArgs e)
        {
            try
            {
                if (Session["UserId"] != null)
                {
                    int uid = Convert.ToInt32(Session["UserId"]);
                    UserDAL.SetOnlineStatus(uid, false);
                }
            }
            catch
            {
                // Ignore cleanup errors on session expiration
            }
        }
    }
}
