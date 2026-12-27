using System;
using System.Collections.Generic;
using System.Linq;
using NovaChat.Data;
using NovaChat.Helpers;
using NovaChat.Models;

namespace NovaChat.DAL
{

    public static class UserDAL
    {
        public static User Authenticate(string usernameOrEmail, string password)
        {
            if (string.IsNullOrWhiteSpace(usernameOrEmail) || string.IsNullOrEmpty(password))
                return null;

            string key = usernameOrEmail.Trim().ToLower();
            using (var db = new NovaChatDbContext())
            {
                var user = db.Users
                    .FirstOrDefault(u => u.Username.ToLower() == key || u.Email.ToLower() == key);

                if (user == null)
                    return null;

                return SecurityHelper.VerifyPassword(password, user.PasswordHash) ? user : null;
            }
        }

        public static User GetById(int userId)
        {
            if (userId <= 0) return null;
            using (var db = new NovaChatDbContext())
            {
                return db.Users.FirstOrDefault(u => u.UserId == userId);
            }
        }

        public static bool ExistsUsername(string username)
        {
            if (string.IsNullOrWhiteSpace(username)) return false;
            string key = username.Trim().ToLower();
            using (var db = new NovaChatDbContext())
            {
                return db.Users.Any(u => u.Username.ToLower() == key);
            }
        }

        public static bool ExistsEmail(string email, int excludeUserId = 0)
        {
            if (string.IsNullOrWhiteSpace(email)) return false;
            string key = email.Trim().ToLower();
            using (var db = new NovaChatDbContext())
            {
                return db.Users.Any(u => u.Email.ToLower() == key && u.UserId != excludeUserId);
            }
        }

        public static User Register(string username, string password, string fullName, string email, string phone)
        {
            string cleanUsername = (username ?? string.Empty).Trim();
            string cleanFullName = (fullName ?? string.Empty).Trim();
            string cleanEmail = (email ?? string.Empty).Trim();
            string cleanPhone = string.IsNullOrWhiteSpace(phone) ? null : phone.Trim();

            using (var db = new NovaChatDbContext())
            {
                if (db.Users.Any(u => u.Username.ToLower() == cleanUsername.ToLower()))
                    throw new InvalidOperationException("Tên đăng nhập đã tồn tại.");
                if (db.Users.Any(u => u.Email.ToLower() == cleanEmail.ToLower()))
                    throw new InvalidOperationException("Email đã được sử dụng.");

                var user = new User
                {
                    Username = cleanUsername,
                    PasswordHash = SecurityHelper.HashPassword(password),
                    FullName = cleanFullName,
                    Email = cleanEmail,
                    Phone = cleanPhone,
                    AvatarUrl = "Assets/images/avatar-default.svg",
                    Bio = null,
                    Role = "User",
                    Status = "Active",
                    IsOnline = false,
                    LastSeen = DateTime.Now,
                    CreatedAt = DateTime.Now
                };

                db.Users.Add(user);
                db.SaveChanges();
                return user;
            }
        }

        public static bool UpdateProfile(int userId, string fullName, string email, string phone, string bio, string avatarUrl)
        {
            using (var db = new NovaChatDbContext())
            {
                var user = db.Users.FirstOrDefault(u => u.UserId == userId);
                if (user == null) return false;

                string cleanEmail = (email ?? string.Empty).Trim();
                if (db.Users.Any(u => u.Email.ToLower() == cleanEmail.ToLower() && u.UserId != userId))
                    throw new InvalidOperationException("Email này đã thuộc về tài khoản khác.");

                user.FullName = (fullName ?? string.Empty).Trim();
                user.Email = cleanEmail;
                user.Phone = string.IsNullOrWhiteSpace(phone) ? null : phone.Trim();
                user.Bio = string.IsNullOrWhiteSpace(bio) ? null : bio.Trim();
                if (!string.IsNullOrWhiteSpace(avatarUrl))
                    user.AvatarUrl = avatarUrl.Trim();

                db.SaveChanges();
                return true;
            }
        }

        public static bool ChangePassword(int userId, string currentPassword, string newPassword)
        {
            if (string.IsNullOrEmpty(currentPassword) || string.IsNullOrEmpty(newPassword))
                return false;

            using (var db = new NovaChatDbContext())
            {
                var user = db.Users.FirstOrDefault(u => u.UserId == userId);
                if (user == null) return false;

                if (!SecurityHelper.VerifyPassword(currentPassword, user.PasswordHash))
                    return false;

                user.PasswordHash = SecurityHelper.HashPassword(newPassword);
                db.SaveChanges();
                return true;
            }
        }

        public static User FindForPasswordReset(string username, string email, string phone)
        {
            if (string.IsNullOrWhiteSpace(username) || string.IsNullOrWhiteSpace(email))
                return null;

            string cleanUsername = username.Trim().ToLower();
            string cleanEmail = email.Trim().ToLower();
            string cleanPhone = (phone ?? string.Empty).Trim();

            using (var db = new NovaChatDbContext())
            {
                var user = db.Users.FirstOrDefault(u =>
                    u.Username.ToLower() == cleanUsername &&
                    u.Email.ToLower() == cleanEmail);

                if (user == null)
                    return null;

                if (!string.IsNullOrWhiteSpace(user.Phone))
                {
                    if (!string.Equals(user.Phone.Trim(), cleanPhone, StringComparison.Ordinal))
                        return null;
                }

                return user;
            }
        }

        public static bool ResetPassword(int userId, string newPassword)
        {
            if (userId <= 0 || string.IsNullOrEmpty(newPassword))
                return false;

            using (var db = new NovaChatDbContext())
            {
                var user = db.Users.FirstOrDefault(u => u.UserId == userId);
                if (user == null) return false;

                user.PasswordHash = SecurityHelper.HashPassword(newPassword);
                db.SaveChanges();
                return true;
            }
        }

        public static void SetOnlineStatus(int userId, bool isOnline)
        {
            if (userId <= 0) return;
            using (var db = new NovaChatDbContext())
            {
                var user = db.Users.FirstOrDefault(u => u.UserId == userId);
                if (user == null) return;

                user.IsOnline = isOnline;
                user.LastSeen = DateTime.Now;
                db.SaveChanges();
            }
        }

        public static List<User> GetAllUsers(string keyword = "", string role = "", string status = "")
        {
            using (var db = new NovaChatDbContext())
            {
                var query = db.Users.AsQueryable();

                if (!string.IsNullOrWhiteSpace(keyword))
                {
                    string kw = keyword.Trim().ToLower();
                    query = query.Where(u =>
                        u.Username.ToLower().Contains(kw) ||
                        u.FullName.ToLower().Contains(kw) ||
                        u.Email.ToLower().Contains(kw));
                }

                if (!string.IsNullOrWhiteSpace(role))
                {
                    string r = role.Trim();
                    query = query.Where(u => u.Role == r);
                }

                if (!string.IsNullOrWhiteSpace(status))
                {
                    string st = status.Trim();
                    query = query.Where(u => u.Status == st);
                }

                return query
                    .OrderByDescending(u => u.CreatedAt)
                    .ToList();
            }
        }
    }
}
