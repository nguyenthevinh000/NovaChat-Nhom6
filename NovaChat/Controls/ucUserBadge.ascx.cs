using System;
using System.Web;
using System.Web.UI.WebControls;

namespace NovaChat.Controls
{
    // PHẦN CỦA NGUYỄN THỊ NGỌC THANH (0024417865) — UserControl huy hiệu người dùng
    public partial class ucUserBadge : System.Web.UI.UserControl
    {
        protected Literal litName;
        protected Literal litRole;

        public string FullName { get; set; }
        public string AvatarUrl { get; set; }
        public string Role { get; set; }
        public bool IsOnline { get; set; }
        public bool ShowRole { get; set; } = true;

        protected string EncodedFullName
        {
            get { return HttpUtility.HtmlAttributeEncode(string.IsNullOrWhiteSpace(FullName) ? "Người dùng" : FullName); }
        }

        protected string ResolvedAvatarUrl
        {
            get
            {
                string raw = string.IsNullOrWhiteSpace(AvatarUrl) ? "Assets/images/avatar-default.svg" : AvatarUrl.Trim();
                if (raw.StartsWith("http://", StringComparison.OrdinalIgnoreCase) ||
                    raw.StartsWith("https://", StringComparison.OrdinalIgnoreCase))
                    return HttpUtility.HtmlAttributeEncode(raw);

                if (raw.StartsWith("~/"))
                    return HttpUtility.HtmlAttributeEncode(ResolveUrl(raw));

                if (raw.StartsWith("/"))
                    return HttpUtility.HtmlAttributeEncode(raw);

                return HttpUtility.HtmlAttributeEncode(ResolveUrl("~/" + raw));
            }
        }

        protected void Page_PreRender(object sender, EventArgs e)
        {
            litName.Text = HttpUtility.HtmlEncode(string.IsNullOrWhiteSpace(FullName) ? "Người dùng" : FullName);

            if (ShowRole && !string.IsNullOrWhiteSpace(Role))
            {
                bool isAdmin = string.Equals(Role, "Admin", StringComparison.OrdinalIgnoreCase);
                string badgeColor = isAdmin ? "var(--destructive)" : "var(--muted-foreground)";
                string roleLabel = isAdmin ? "Admin" : HttpUtility.HtmlEncode(Role);
                litRole.Text = string.Format("<span style=\"font-size:10.5px;font-weight:600;color:{0};\">{1}</span>", badgeColor, roleLabel);
            }
            else
            {
                litRole.Text = string.Empty;
            }
        }
    }
}
