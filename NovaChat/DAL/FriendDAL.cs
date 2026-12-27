using System.Collections.Generic;
using NovaChat.Models;

namespace NovaChat.DAL
{
    /// <summary>
    /// PHẦN CỦA NGUYỄN THỊ NGỌC THANH (0024417865)
    /// TODO: Triển khai các hàm truy vấn bảng Friendships bằng DbHelper.
    /// </summary>
    public static class FriendDAL
    {
        public static List<FriendItem> GetFriends(int userId) { return new List<FriendItem>(); }
        public static List<FriendItem> GetPendingReceived(int userId) { return new List<FriendItem>(); }
        public static List<FriendItem> SearchUsers(int currentUserId, string keyword) { return new List<FriendItem>(); }
        // TODO: SendFriendRequest, AcceptRequest, RemoveFriendship
    }
}
