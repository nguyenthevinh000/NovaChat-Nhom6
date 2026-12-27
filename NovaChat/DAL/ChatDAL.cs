using System;
using System.Collections.Generic;
using System.Linq;
using NovaChat.Data;
using NovaChat.Models;

namespace NovaChat.DAL
{
    /// <summary>
    /// PHẦN CỦA NGUYỄN THẾ VINH (0024417794 — Nhóm trưởng)
    /// Tầng truy cập dữ liệu Chat sử dụng Entity Framework 6 (NovaChatDbContext) và LINQ.
    /// </summary>
    public static class ChatDAL
    {
        public static List<User> GetDemoUsers()
        {
            using (var db = new NovaChatDbContext())
            {
                return db.Users
                    .Where(u => u.Status == "Active")
                    .OrderBy(u => u.UserId)
                    .ToList();
            }
        }

        public static User GetUserById(int userId)
        {
            using (var db = new NovaChatDbContext())
            {
                return db.Users.FirstOrDefault(u => u.UserId == userId);
            }
        }

        public static List<User> GetAcceptedFriends(int userId)
        {
            using (var db = new NovaChatDbContext())
            {
                var friendIds = db.Friendships
                    .Where(f => f.Status == "Accepted" && (f.RequesterId == userId || f.AddresseeId == userId))
                    .Select(f => f.RequesterId == userId ? f.AddresseeId : f.RequesterId)
                    .ToList();

                return db.Users
                    .Where(u => friendIds.Contains(u.UserId) && u.Status == "Active")
                    .OrderBy(u => u.FullName)
                    .ToList();
            }
        }

        public static bool IsMember(int conversationId, int userId)
        {
            using (var db = new NovaChatDbContext())
            {
                return db.ConversationMembers.Any(cm => cm.ConversationId == conversationId && cm.UserId == userId);
            }
        }

        public static List<ConversationItem> GetUserConversations(int userId)
        {
            using (var db = new NovaChatDbContext())
            {
                var memberships = db.ConversationMembers
                    .Where(cm => cm.UserId == userId)
                    .ToList();

                var convIds = memberships.Select(m => m.ConversationId).ToList();
                if (convIds.Count == 0) return new List<ConversationItem>();

                var conversations = db.Conversations
                    .Where(c => convIds.Contains(c.ConversationId))
                    .ToList();

                var allMembers = db.ConversationMembers
                    .Where(cm => convIds.Contains(cm.ConversationId))
                    .ToList();

                var memberUserIds = allMembers.Select(m => m.UserId).Distinct().ToList();
                var usersMap = db.Users
                    .Where(u => memberUserIds.Contains(u.UserId))
                    .ToDictionary(u => u.UserId);

                var allMessages = db.Messages
                    .Where(m => convIds.Contains(m.ConversationId))
                    .ToList();

                var result = new List<ConversationItem>();
                foreach (var c in conversations)
                {
                    var myMem = memberships.First(m => m.ConversationId == c.ConversationId);
                    var cMembers = allMembers.Where(m => m.ConversationId == c.ConversationId).ToList();
                    var cMsgs = allMessages.Where(m => m.ConversationId == c.ConversationId).OrderByDescending(m => m.MessageId).ToList();
                    var lastMsg = cMsgs.FirstOrDefault();

                    string title = c.Title;
                    string avatar = string.IsNullOrEmpty(c.AvatarUrl) ? "Assets/images/avatar-default.svg" : c.AvatarUrl;
                    bool isOnline = false;

                    if (!c.IsGroup)
                    {
                        var otherMem = cMembers.FirstOrDefault(m => m.UserId != userId);
                        if (otherMem != null && usersMap.ContainsKey(otherMem.UserId))
                        {
                            var otherUser = usersMap[otherMem.UserId];
                            title = otherUser.FullName;
                            avatar = string.IsNullOrEmpty(otherUser.AvatarUrl) ? "Assets/images/avatar-default.svg" : otherUser.AvatarUrl;
                            isOnline = otherUser.IsOnline;
                        }
                        else
                        {
                            title = "Cuộc trò chuyện";
                        }
                    }

                    string preview = "";
                    if (lastMsg != null)
                    {
                        if (lastMsg.IsRecalled) preview = "Tin nhắn đã được thu hồi";
                        else if (lastMsg.MessageType == "Image") preview = "[Hình ảnh]";
                        else if (lastMsg.MessageType == "File") preview = "[Tệp đính kèm]";
                        else preview = lastMsg.Content ?? "";
                    }

                    int lastReadId = myMem.LastReadMessageId ?? 0;
                    int unread = cMsgs.Count(m => m.SenderId != userId && m.MessageId > lastReadId);

                    result.Add(new ConversationItem
                    {
                        ConversationId = c.ConversationId,
                        Title = title,
                        IsGroup = c.IsGroup,
                        AvatarUrl = avatar,
                        IsOnline = isOnline,
                        MemberCount = cMembers.Count,
                        LastMessage = preview,
                        LastMessageAt = lastMsg != null ? (DateTime?)lastMsg.SentAt : c.UpdatedAt,
                        UnreadCount = unread
                    });
                }

                return result.OrderByDescending(x => x.LastMessageAt).ToList();
            }
        }

        public static List<User> GetConversationMembers(int conversationId)
        {
            using (var db = new NovaChatDbContext())
            {
                var query = from cm in db.ConversationMembers
                            join u in db.Users on cm.UserId equals u.UserId
                            where cm.ConversationId == conversationId
                            orderby cm.MemberRole == "Owner" ? 1 : (cm.MemberRole == "Admin" ? 2 : 3), u.FullName
                            select new
                            {
                                u.UserId,
                                u.Username,
                                u.FullName,
                                u.AvatarUrl,
                                u.IsOnline,
                                cm.MemberRole
                            };

                return query.ToList().Select(x => new User
                {
                    UserId = x.UserId,
                    Username = x.Username,
                    FullName = x.FullName,
                    AvatarUrl = string.IsNullOrEmpty(x.AvatarUrl) ? "Assets/images/avatar-default.svg" : x.AvatarUrl,
                    IsOnline = x.IsOnline,
                    Role = x.MemberRole
                }).ToList();
            }
        }

        public static int GetOrCreateDirectConversation(int userA, int userB)
        {
            using (var db = new NovaChatDbContext())
            {
                var existingId = (from c in db.Conversations
                                  join m1 in db.ConversationMembers on c.ConversationId equals m1.ConversationId
                                  join m2 in db.ConversationMembers on c.ConversationId equals m2.ConversationId
                                  where !c.IsGroup && m1.UserId == userA && m2.UserId == userB
                                  select c.ConversationId).FirstOrDefault();

                if (existingId > 0) return existingId;

                var conv = new Conversation
                {
                    Title = null,
                    IsGroup = false,
                    CreatedBy = userA,
                    CreatedAt = DateTime.Now,
                    UpdatedAt = DateTime.Now
                };
                db.Conversations.Add(conv);
                db.SaveChanges();

                db.ConversationMembers.Add(new ConversationMember { ConversationId = conv.ConversationId, UserId = userA, MemberRole = "Member", JoinedAt = DateTime.Now });
                db.ConversationMembers.Add(new ConversationMember { ConversationId = conv.ConversationId, UserId = userB, MemberRole = "Member", JoinedAt = DateTime.Now });
                db.SaveChanges();

                return conv.ConversationId;
            }
        }

        public static int CreateGroupConversation(string title, int creatorId, List<int> memberIds)
        {
            using (var db = new NovaChatDbContext())
            {
                var conv = new Conversation
                {
                    Title = title.Trim(),
                    IsGroup = true,
                    AvatarUrl = "Assets/images/avatar-default.svg",
                    CreatedBy = creatorId,
                    CreatedAt = DateTime.Now,
                    UpdatedAt = DateTime.Now
                };
                db.Conversations.Add(conv);
                db.SaveChanges();

                var uniqueIds = new HashSet<int>(memberIds ?? new List<int>()) { creatorId };
                foreach (int uid in uniqueIds)
                {
                    db.ConversationMembers.Add(new ConversationMember
                    {
                        ConversationId = conv.ConversationId,
                        UserId = uid,
                        MemberRole = uid == creatorId ? "Owner" : "Member",
                        JoinedAt = DateTime.Now
                    });
                }

                db.Messages.Add(new Message
                {
                    ConversationId = conv.ConversationId,
                    SenderId = creatorId,
                    Content = "Đã tạo phòng chat nhóm \"" + title.Trim() + "\".",
                    MessageType = "System",
                    IsRecalled = false,
                    SentAt = DateTime.Now
                });

                db.ActivityLogs.Add(new ActivityLog
                {
                    UserId = creatorId,
                    Action = "CREATE_GROUP",
                    Details = "Tạo phòng chat nhóm: " + title.Trim(),
                    IpAddress = "127.0.0.1",
                    CreatedAt = DateTime.Now
                });

                db.SaveChanges();
                return conv.ConversationId;
            }
        }

        public static List<MessageItem> GetMessages(int conversationId, int currentUserId, int afterMessageId = 0, string keyword = "")
        {
            using (var db = new NovaChatDbContext())
            {
                string kw = (keyword ?? string.Empty).Trim();

                var query = from m in db.Messages
                            join u in db.Users on m.SenderId equals u.UserId
                            where m.ConversationId == conversationId && m.MessageId > afterMessageId
                            orderby m.MessageId ascending
                            select new { m, u.FullName, u.AvatarUrl };

                var rows = query.ToList();
                if (!string.IsNullOrEmpty(kw))
                {
                    rows = rows.Where(x => !x.m.IsRecalled && (x.m.Content ?? "").IndexOf(kw, StringComparison.OrdinalIgnoreCase) >= 0).ToList();
                }

                var msgIds = rows.Select(x => x.m.MessageId).ToList();
                var reactions = msgIds.Count > 0
                    ? db.MessageReactions.Where(r => msgIds.Contains(r.MessageId)).ToList()
                    : new List<MessageReaction>();

                var list = rows.Select(x => new MessageItem
                {
                    MessageId = x.m.MessageId,
                    ConversationId = x.m.ConversationId,
                    SenderId = x.m.SenderId,
                    SenderName = x.FullName,
                    SenderAvatar = string.IsNullOrEmpty(x.AvatarUrl) ? "Assets/images/avatar-default.svg" : x.AvatarUrl,
                    Content = x.m.Content ?? "",
                    MessageType = x.m.MessageType,
                    AttachmentUrl = x.m.AttachmentUrl ?? "",
                    AttachmentName = x.m.AttachmentName ?? "",
                    IsRecalled = x.m.IsRecalled,
                    SentAt = x.m.SentAt,
                    SentAtFormatted = x.m.SentAt.ToString("HH:mm dd/MM"),
                    IsMine = x.m.SenderId == currentUserId,
                    Reactions = reactions
                        .Where(r => r.MessageId == x.m.MessageId)
                        .GroupBy(r => r.Emoji)
                        .Select(g => new ReactionSummary
                        {
                            Emoji = g.Key,
                            Count = g.Count(),
                            ReactedByMe = g.Any(r => r.UserId == currentUserId)
                        }).ToList()
                }).ToList();

                if (msgIds.Count > 0)
                {
                    int maxId = msgIds.Max();
                    var member = db.ConversationMembers.FirstOrDefault(cm => cm.ConversationId == conversationId && cm.UserId == currentUserId);
                    if (member != null && (!member.LastReadMessageId.HasValue || member.LastReadMessageId.Value < maxId))
                    {
                        member.LastReadMessageId = maxId;
                        db.SaveChanges();
                    }
                }

                return list;
            }
        }

        public static MessageItem SendMessage(int conversationId, int senderId, string content, string messageType = "Text", string attachmentUrl = null, string attachmentName = null)
        {
            using (var db = new NovaChatDbContext())
            {
                var now = DateTime.Now;
                var msg = new Message
                {
                    ConversationId = conversationId,
                    SenderId = senderId,
                    Content = string.IsNullOrEmpty(content) ? null : content,
                    MessageType = messageType,
                    AttachmentUrl = attachmentUrl,
                    AttachmentName = attachmentName,
                    IsRecalled = false,
                    SentAt = now
                };
                db.Messages.Add(msg);

                var conv = db.Conversations.FirstOrDefault(c => c.ConversationId == conversationId);
                if (conv != null) conv.UpdatedAt = now;

                db.SaveChanges();

                var sender = db.Users.FirstOrDefault(u => u.UserId == senderId);
                return new MessageItem
                {
                    MessageId = msg.MessageId,
                    ConversationId = msg.ConversationId,
                    SenderId = msg.SenderId,
                    SenderName = sender != null ? sender.FullName : "Người dùng",
                    SenderAvatar = sender != null && !string.IsNullOrEmpty(sender.AvatarUrl) ? sender.AvatarUrl : "Assets/images/avatar-default.svg",
                    Content = msg.Content ?? "",
                    MessageType = msg.MessageType,
                    AttachmentUrl = msg.AttachmentUrl ?? "",
                    AttachmentName = msg.AttachmentName ?? "",
                    IsRecalled = false,
                    SentAt = now,
                    SentAtFormatted = now.ToString("HH:mm dd/MM"),
                    IsMine = true,
                    Reactions = new List<ReactionSummary>()
                };
            }
        }

        public static int RecallMessage(int messageId, int senderId)
        {
            using (var db = new NovaChatDbContext())
            {
                var msg = db.Messages.FirstOrDefault(m => m.MessageId == messageId && m.SenderId == senderId);
                if (msg == null) return 0;

                msg.IsRecalled = true;
                msg.Content = "Tin nhắn đã được thu hồi";
                msg.AttachmentUrl = null;
                msg.AttachmentName = null;
                db.SaveChanges();
                return msg.ConversationId;
            }
        }

        public static int ToggleReaction(int messageId, int userId, string emoji)
        {
            using (var db = new NovaChatDbContext())
            {
                var msg = db.Messages.FirstOrDefault(m => m.MessageId == messageId);
                if (msg == null) return 0;

                var existing = db.MessageReactions.FirstOrDefault(r => r.MessageId == messageId && r.UserId == userId && r.Emoji == emoji);
                if (existing != null)
                {
                    db.MessageReactions.Remove(existing);
                }
                else
                {
                    db.MessageReactions.Add(new MessageReaction
                    {
                        MessageId = messageId,
                        UserId = userId,
                        Emoji = emoji,
                        CreatedAt = DateTime.Now
                    });
                }
                db.SaveChanges();
                return msg.ConversationId;
            }
        }

        public static void ReportUser(int reporterId, int reportedUserId, string reason, string ipAddress)
        {
            using (var db = new NovaChatDbContext())
            {
                db.UserReports.Add(new UserReport
                {
                    ReporterId = reporterId,
                    ReportedUserId = reportedUserId,
                    Reason = reason.Trim(),
                    Status = "Pending",
                    CreatedAt = DateTime.Now
                });
                db.ActivityLogs.Add(new ActivityLog
                {
                    UserId = reporterId,
                    Action = "REPORT_USER",
                    Details = "Báo cáo người dùng #" + reportedUserId + ": " + reason.Trim(),
                    IpAddress = ipAddress ?? "127.0.0.1",
                    CreatedAt = DateTime.Now
                });
                db.SaveChanges();
            }
        }
    }
}
