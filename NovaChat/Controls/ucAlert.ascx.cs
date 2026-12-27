using System.Web;
using System.Web.UI.WebControls;

namespace NovaChat.Controls
{
    // PHẦN CỦA NGUYỄN THỊ NGỌC THANH (0024417865) — UserControl thông báo dùng chung
    public partial class ucAlert : System.Web.UI.UserControl
    {
        protected Panel pnlAlert;
        protected Literal litIcon;
        protected Literal litMessage;

        public void Show(string message, string type = "info")
        {
            if (string.IsNullOrEmpty(message))
            {
                pnlAlert.Visible = false;
                return;
            }

            string normalized = (type ?? "info").Trim().ToLowerInvariant();
            string icon;
            switch (normalized)
            {
                case "success":
                    icon = "✅";
                    break;
                case "danger":
                case "error":
                    normalized = "danger";
                    icon = "⚠️";
                    break;
                case "warning":
                    icon = "⚡";
                    break;
                default:
                    normalized = "info";
                    icon = "ℹ️";
                    break;
            }

            pnlAlert.Visible = true;
            pnlAlert.CssClass = "alert alert-" + normalized + " alert-dismissible fade show";
            litIcon.Text = icon;
            litMessage.Text = HttpUtility.HtmlEncode(message);
        }

        public void Hide()
        {
            pnlAlert.Visible = false;
        }
    }
}
