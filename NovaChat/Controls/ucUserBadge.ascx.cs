using System;
using System.Web;
using System.Web.UI.WebControls;

namespace NovaChat.Controls
{
    // PHẦN CỦA NGUYỄN THỊ NGỌC THANH (0024417865)
    public partial class ucUserBadge : System.Web.UI.UserControl
    {
        protected Literal litName;
        public string FullName { get; set; }
        public string AvatarUrl { get; set; }
        public bool IsOnline { get; set; }

        protected void Page_PreRender(object sender, EventArgs e)
        {
            litName.Text = HttpUtility.HtmlEncode(FullName ?? "Người dùng");
        }
    }
}
