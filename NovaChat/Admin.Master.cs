using System;
using NovaChat.Helpers;

namespace NovaChat
{
    public partial class AdminMaster : System.Web.UI.MasterPage
    {
        protected void Page_Init(object sender, EventArgs e)
        {
            // TODO (Lợi): Mở dòng dưới sau khi Thanh hoàn thành chức năng Đăng nhập Admin
            // SessionHelper.RequireAdmin(Response);
        }
    }
}
