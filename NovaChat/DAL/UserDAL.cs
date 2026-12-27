using System.Collections.Generic;
using NovaChat.Models;

namespace NovaChat.DAL
{
    /// <summary>
    /// PHẦN CỦA NGUYỄN THỊ NGỌC THANH (0024417865)
    /// TODO: Triển khai các hàm truy vấn bảng Users bằng DbHelper.
    /// </summary>
    public static class UserDAL
    {
        // TODO: Authenticate(string usernameOrEmail, string password)
        // TODO: GetById(int userId)
        // TODO: ExistsUsername(string username), ExistsEmail(string email, int excludeUserId = 0)
        // TODO: Register(string username, string password, string fullName, string email, string phone)
        // TODO: UpdateProfile(int userId, string fullName, string email, string phone, string bio, string avatarUrl)
        // TODO: ChangePassword(int userId, string currentPassword, string newPassword)
        // TODO: SetOnlineStatus(int userId, bool isOnline)
        public static List<User> GetAllUsers(string keyword = "", string role = "", string status = "")
        {
            return new List<User>();
        }
    }
}
