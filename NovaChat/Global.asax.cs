using System;

namespace NovaChat
{
    public class Global : System.Web.HttpApplication
    {
        protected void Application_Start(object sender, EventArgs e) { }

        protected void Session_End(object sender, EventArgs e)
        {
            // TODO (Thanh): Cập nhật IsOnline = 0 khi phiên làm việc kết thúc
        }
    }
}
