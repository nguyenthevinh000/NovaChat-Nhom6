using System;
using System.Collections.Generic;
using System.Linq;
using NovaChat.Data;
using NovaChat.Models;

namespace NovaChat.DAL
{

    public static class FriendDAL
    {
        public static List<FriendItem> GetFriends(int userId)
        {
            using (var db = new NovaChatDbContext())
            {
                var rows = (from f in db.Friendships
                            where f.Status == "Accepted" && (f.RequesterId == userId || f.AddresseeId == userId)
                            let friendId = f.RequesterId == userId ? f.AddresseeId : f.RequesterId
                            join u in db.Users on friendId equals u.UserId
                            where u.Status == "Active"
                            orderby u.IsOnline descending, u.FullName
                            select new FriendItem
                            {
                                FriendshipId = f.FriendshipId,
                                UserId = u.UserId,
                                Username = u.Username,
                                FullName = u.FullName,
                                Email = u.Email,
                                AvatarUrl = string.IsNullOrEmpty(u.AvatarUrl) ? "Assets/images/avatar-default.svg" : u.AvatarUrl,
                                Bio = u.Bio,
                                IsOnline = u.IsOnline,
                                RelationStatus = "Accepted"
                            }).ToList();

                return rows;
            }
        }

        public static List<FriendItem> GetPendingReceived(int userId)
        {
            using (var db = new NovaChatDbContext())
            {
                return (from f in db.Friendships
                        where f.AddresseeId == userId && f.Status == "Pending"
                        join u in db.Users on f.RequesterId equals u.UserId
                        where u.Status == "Active"
                        orderby f.CreatedAt descending
                        select new FriendItem
                        {
                            FriendshipId = f.FriendshipId,
                            UserId = u.UserId,
                            Username = u.Username,
                            FullName = u.FullName,
                            Email = u.Email,
                            AvatarUrl = string.IsNullOrEmpty(u.AvatarUrl) ? "Assets/images/avatar-default.svg" : u.AvatarUrl,
                            Bio = u.Bio,
                            IsOnline = u.IsOnline,
                            RelationStatus = "PendingReceived"
                        }).ToList();
            }
        }

        public static void GetTabCounts(int userId, out int friendCount, out int pendingCount, out int blockedCount)
        {
            using (var db = new NovaChatDbContext())
            {
                friendCount = (from f in db.Friendships
                               where f.Status == "Accepted" && (f.RequesterId == userId || f.AddresseeId == userId)
                               let fid = f.RequesterId == userId ? f.AddresseeId : f.RequesterId
                               join u in db.Users on fid equals u.UserId
                               where u.Status == "Active"
                               select f.FriendshipId).Count();

                pendingCount = (from f in db.Friendships
                                where f.AddresseeId == userId && f.Status == "Pending"
                                join u in db.Users on f.RequesterId equals u.UserId
                                where u.Status == "Active"
                                select f.FriendshipId).Count();

                blockedCount = db.Friendships.Count(f => f.RequesterId == userId && f.Status == "Blocked");
            }
        }

        public static List<FriendItem> SearchUsers(int currentUserId, string keyword)
        {
            bool hasMore;
            return SearchUsers(currentUserId, keyword, 0, 20, out hasMore);
        }

        public static List<FriendItem> SearchUsers(int currentUserId, string keyword, int skip, int take, out bool hasMore)
        {
            hasMore = false;
            if (skip < 0) skip = 0;
            if (take <= 0) take = 20;

            string kw = (keyword ?? string.Empty).Trim().ToLower();
            using (var db = new NovaChatDbContext())
            {
                var usersQuery = db.Users
                    .Where(u => u.UserId != currentUserId && u.Status == "Active");

                if (!string.IsNullOrEmpty(kw))
                {
                    usersQuery = usersQuery.Where(u =>
                        u.Username.ToLower().Contains(kw) ||
                        u.FullName.ToLower().Contains(kw) ||
                        u.Email.ToLower().Contains(kw));
                }

                var users = usersQuery
                    .OrderBy(u => u.FullName)
                    .Skip(skip)
                    .Take(take + 1)
                    .ToList();

                if (users.Count > take)
                {
                    hasMore = true;
                    users = users.Take(take).ToList();
                }

                var userIds = users.Select(u => u.UserId).ToList();
                var relations = userIds.Count > 0
                    ? db.Friendships
                        .Where(f => (f.RequesterId == currentUserId && userIds.Contains(f.AddresseeId)) ||
                                    (f.AddresseeId == currentUserId && userIds.Contains(f.RequesterId)))
                        .ToList()
                    : new List<Friendship>();

                var result = new List<FriendItem>();
                foreach (var u in users)
                {
                    var rel = relations.FirstOrDefault(f =>
                        (f.RequesterId == currentUserId && f.AddresseeId == u.UserId) ||
                        (f.RequesterId == u.UserId && f.AddresseeId == currentUserId));

                    string status = "None";
                    int friendshipId = 0;
                    if (rel != null)
                    {
                        friendshipId = rel.FriendshipId;
                        if (rel.Status == "Accepted") status = "Accepted";
                        else if (rel.Status == "Blocked") status = "Blocked";
                        else if (rel.RequesterId == currentUserId) status = "PendingSent";
                        else status = "PendingReceived";
                    }

                    result.Add(new FriendItem
                    {
                        FriendshipId = friendshipId,
                        UserId = u.UserId,
                        Username = u.Username,
                        FullName = u.FullName,
                        Email = u.Email,
                        AvatarUrl = string.IsNullOrEmpty(u.AvatarUrl) ? "Assets/images/avatar-default.svg" : u.AvatarUrl,
                        Bio = u.Bio,
                        IsOnline = u.IsOnline,
                        RelationStatus = status
                    });
                }

                return result;
            }
        }

        public static bool SendFriendRequest(int requesterId, int addresseeId)
        {
            if (requesterId <= 0 || addresseeId <= 0 || requesterId == addresseeId)
                return false;

            using (var db = new NovaChatDbContext())
            {
                bool targetExists = db.Users.Any(u => u.UserId == addresseeId && u.Status == "Active");
                if (!targetExists) return false;

                var existing = db.Friendships.FirstOrDefault(f =>
                    (f.RequesterId == requesterId && f.AddresseeId == addresseeId) ||
                    (f.RequesterId == addresseeId && f.AddresseeId == requesterId));

                if (existing != null)
                {
                    if (existing.Status == "Pending" && existing.RequesterId == addresseeId)
                    {
                        existing.Status = "Accepted";
                        existing.UpdatedAt = DateTime.Now;
                        db.SaveChanges();
                        return true;
                    }
                    return false;
                }

                var fNew = new Friendship
                {
                    RequesterId = requesterId,
                    AddresseeId = addresseeId,
                    Status = "Pending",
                    CreatedAt = DateTime.Now,
                    UpdatedAt = DateTime.Now
                };
                db.Friendships.Add(fNew);
                db.SaveChanges();
                return true;
            }
        }

        public static bool AcceptRequest(int friendshipId, int currentUserId)
        {
            using (var db = new NovaChatDbContext())
            {
                var rel = db.Friendships.FirstOrDefault(f =>
                    f.FriendshipId == friendshipId &&
                    f.AddresseeId == currentUserId &&
                    f.Status == "Pending");

                if (rel == null) return false;

                rel.Status = "Accepted";
                rel.UpdatedAt = DateTime.Now;
                db.SaveChanges();
                return true;
            }
        }

        public static bool RemoveFriendship(int friendshipId, int currentUserId)
        {
            using (var db = new NovaChatDbContext())
            {
                var rel = db.Friendships.FirstOrDefault(f =>
                    f.FriendshipId == friendshipId &&
                    (f.RequesterId == currentUserId || f.AddresseeId == currentUserId));

                if (rel == null) return false;

                db.Friendships.Remove(rel);
                db.SaveChanges();
                return true;
            }
        }

        public static int GetPendingReceivedCount(int userId)
        {
            if (userId <= 0) return 0;
            using (var db = new NovaChatDbContext())
            {
                return db.Friendships.Count(f => f.AddresseeId == userId && f.Status == "Pending");
            }
        }

        public static List<FriendItem> GetBlockedUsers(int userId)
        {
            using (var db = new NovaChatDbContext())
            {
                return (from f in db.Friendships
                        where f.RequesterId == userId && f.Status == "Blocked"
                        join u in db.Users on f.AddresseeId equals u.UserId
                        orderby f.UpdatedAt descending
                        select new FriendItem
                        {
                            FriendshipId = f.FriendshipId,
                            UserId = u.UserId,
                            Username = u.Username,
                            FullName = u.FullName,
                            Email = u.Email,
                            AvatarUrl = string.IsNullOrEmpty(u.AvatarUrl) ? "Assets/images/avatar-default.svg" : u.AvatarUrl,
                            Bio = u.Bio,
                            IsOnline = u.IsOnline,
                            RelationStatus = "Blocked"
                        }).ToList();
            }
        }

        public static bool BlockUser(int blockerId, int targetUserId)
        {
            if (blockerId <= 0 || targetUserId <= 0 || blockerId == targetUserId) return false;
            using (var db = new NovaChatDbContext())
            {
                var rel = db.Friendships.FirstOrDefault(f =>
                    (f.RequesterId == blockerId && f.AddresseeId == targetUserId) ||
                    (f.RequesterId == targetUserId && f.AddresseeId == blockerId));

                if (rel != null)
                {
                    rel.RequesterId = blockerId;
                    rel.AddresseeId = targetUserId;
                    rel.Status = "Blocked";
                    rel.UpdatedAt = DateTime.Now;
                }
                else
                {
                    db.Friendships.Add(new Friendship
                    {
                        RequesterId = blockerId,
                        AddresseeId = targetUserId,
                        Status = "Blocked",
                        CreatedAt = DateTime.Now,
                        UpdatedAt = DateTime.Now
                    });
                }
                db.SaveChanges();
                return true;
            }
        }

        public static bool UnblockUser(int friendshipId, int blockerId)
        {
            using (var db = new NovaChatDbContext())
            {
                var rel = db.Friendships.FirstOrDefault(f =>
                    f.FriendshipId == friendshipId && f.RequesterId == blockerId && f.Status == "Blocked");
                if (rel == null) return false;

                db.Friendships.Remove(rel);
                db.SaveChanges();
                return true;
            }
        }

        public static int GetOrCreatePrivateConversation(int userId1, int userId2)
        {
            using (var db = new NovaChatDbContext())
            {
                var existingId = (from c in db.Conversations
                                  where !c.IsGroup
                                  join m1 in db.ConversationMembers on c.ConversationId equals m1.ConversationId
                                  join m2 in db.ConversationMembers on c.ConversationId equals m2.ConversationId
                                  where m1.UserId == userId1 && m2.UserId == userId2
                                  select c.ConversationId).FirstOrDefault();

                if (existingId > 0) return existingId;

                var conv = new Conversation
                {
                    Title = null,
                    IsGroup = false,
                    AvatarUrl = null,
                    CreatedBy = userId1,
                    CreatedAt = DateTime.Now,
                    UpdatedAt = DateTime.Now
                };
                db.Conversations.Add(conv);
                db.SaveChanges();

                db.ConversationMembers.Add(new ConversationMember
                {
                    ConversationId = conv.ConversationId,
                    UserId = userId1,
                    MemberRole = "Member",
                    JoinedAt = DateTime.Now
                });
                db.ConversationMembers.Add(new ConversationMember
                {
                    ConversationId = conv.ConversationId,
                    UserId = userId2,
                    MemberRole = "Member",
                    JoinedAt = DateTime.Now
                });
                db.SaveChanges();

                return conv.ConversationId;
            }
        }
    }
}
