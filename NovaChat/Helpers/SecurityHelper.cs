using System;
using System.Security.Cryptography;
using System.Text;
using System.Web;

namespace NovaChat.Helpers
{
    public static class SecurityHelper
    {
        public static string HashPassword(string plainText)
        {
            if (string.IsNullOrEmpty(plainText)) return string.Empty;
            using (var sha = SHA256.Create())
            {
                byte[] bytes = sha.ComputeHash(Encoding.UTF8.GetBytes(plainText));
                var sb = new StringBuilder(bytes.Length * 2);
                foreach (byte b in bytes) sb.Append(b.ToString("x2"));
                return sb.ToString();
            }
        }

        public static bool VerifyPassword(string plainText, string storedHash)
        {
            return string.Equals(HashPassword(plainText), storedHash, StringComparison.OrdinalIgnoreCase);
        }

        public static string GetClientIp(HttpRequest request)
        {
            if (request == null) return "127.0.0.1";
            return string.IsNullOrEmpty(request.UserHostAddress) ? "127.0.0.1" : request.UserHostAddress;
        }
    }
}
