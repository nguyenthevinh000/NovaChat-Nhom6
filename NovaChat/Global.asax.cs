using System;
using System.Diagnostics;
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
            catch (Exception ex)
            {
                // Tránh lỗi chưa xử lý làm ảnh hưởng tiến trình dọn dẹp Session của ASP.NET
                Trace.TraceWarning("Global.Session_End SetOnlineStatus failed: " + ex.Message);
            }
        }
    }
}
