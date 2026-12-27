using System;
using System.Web;
using NovaChat.DAL;
using NovaChat.Models;

namespace NovaChat.Helpers
{
    public static class SessionHelper
    {
        public static bool IsLoggedIn { get { return HttpContext.Current != null && HttpContext.Current.Session != null && HttpContext.Current.Session["UserId"] != null; } }
        public static int CurrentUserId { get { return IsLoggedIn ? Convert.ToInt32(HttpContext.Current.Session["UserId"]) : 0; } }
        public static string CurrentUsername { get { return IsLoggedIn ? Convert.ToString(HttpContext.Current.Session["Username"]) : ""; } }
        public static string CurrentFullName { get { return IsLoggedIn ? Convert.ToString(HttpContext.Current.Session["FullName"]) : ""; } }
        public static string CurrentRole { get { return IsLoggedIn ? Convert.ToString(HttpContext.Current.Session["Role"]) : ""; } }
        public static string CurrentAvatar { get { return IsLoggedIn ? Convert.ToString(HttpContext.Current.Session["AvatarUrl"]) : "Assets/images/avatar-default.svg"; } }
        public static bool IsAdmin { get { return string.Equals(CurrentRole, "Admin", StringComparison.OrdinalIgnoreCase); } }

        public static void SignIn(User user)
        {
            var s = HttpContext.Current.Session;
            s["UserId"] = user.UserId;
            s["Username"] = user.Username;
            s["FullName"] = user.FullName;
            s["Role"] = user.Role;
            s["AvatarUrl"] = string.IsNullOrEmpty(user.AvatarUrl) ? "Assets/images/avatar-default.svg" : user.AvatarUrl;
        }

        public static void SignOut()
        {
            if (HttpContext.Current != null && HttpContext.Current.Session != null)
            {
                HttpContext.Current.Session.Clear();
                HttpContext.Current.Session.Abandon();
            }
        }

        public static bool EnsureActiveAccount()
        {
            if (!IsLoggedIn) return false;
            var u = UserDAL.GetById(CurrentUserId);
            if (u == null || string.Equals(u.Status, "Locked", StringComparison.OrdinalIgnoreCase))
            {
                SignOut();
                return false;
            }
            if (HttpContext.Current != null && HttpContext.Current.Session != null)
            {
                HttpContext.Current.Session["Role"] = u.Role;
            }
            return true;
        }

        public static void RequireLogin(HttpResponse response)
        {
            if (!EnsureActiveAccount())
            {
                response.Redirect("~/Login.aspx", true);
            }
        }

        public static void RequireAdmin(HttpResponse response)
        {
            if (!EnsureActiveAccount())
            {
                response.Redirect("~/Login.aspx", true);
                return;
            }
            if (!IsAdmin)
            {
                response.Redirect("~/Default.aspx", true);
            }
        }
    }
}
