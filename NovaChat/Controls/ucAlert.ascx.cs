using System.Web;
using System.Web.UI.WebControls;

namespace NovaChat.Controls
{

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
                    icon = "<svg width='16' height='16' viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-width='2' stroke-linecap='round' stroke-linejoin='round' style='vertical-align:-3px;margin-right:6px;flex-shrink:0;'><path d='M22 11.08V12a10 10 0 1 1-5.93-9.14'/><polyline points='22 4 12 14.01 9 11.01'/></svg>";
                    break;
                case "danger":
                case "error":
                    normalized = "danger";
                    icon = "<svg width='16' height='16' viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-width='2' stroke-linecap='round' stroke-linejoin='round' style='vertical-align:-3px;margin-right:6px;flex-shrink:0;'><circle cx='12' cy='12' r='10'/><line x1='12' y1='8' x2='12' y2='12'/><line x1='12' y1='16' x2='12.01' y2='16'/></svg>";
                    break;
                case "warning":
                    icon = "<svg width='16' height='16' viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-width='2' stroke-linecap='round' stroke-linejoin='round' style='vertical-align:-3px;margin-right:6px;flex-shrink:0;'><path d='M10.29 3.86L1.82 18a2 2 0 0 0 1.71 3h16.94a2 2 0 0 0 1.71-3L13.71 3.86a2 2 0 0 0-3.42 0z'/><line x1='12' y1='9' x2='12' y2='13'/><line x1='12' y1='17' x2='12.01' y2='17'/></svg>";
                    break;
                default:
                    normalized = "info";
                    icon = "<svg width='16' height='16' viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-width='2' stroke-linecap='round' stroke-linejoin='round' style='vertical-align:-3px;margin-right:6px;flex-shrink:0;'><circle cx='12' cy='12' r='10'/><line x1='12' y1='16' x2='12' y2='12'/><line x1='12' y1='8' x2='12.01' y2='8'/></svg>";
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
