using System.Web;
using System.Web.UI.WebControls;

namespace NovaChat.Controls
{
    // PHẦN CỦA NGUYỄN THỊ NGỌC THANH (0024417865) — UserControl thông báo dùng chung
    public partial class ucAlert : System.Web.UI.UserControl
    {
        protected Panel pnlAlert;
        protected Literal litMessage;

        public void Show(string message, string type = "info")
        {
            pnlAlert.Visible = !string.IsNullOrEmpty(message);
            pnlAlert.CssClass = "alert alert-" + type;
            litMessage.Text = HttpUtility.HtmlEncode(message);
        }
    }
}
