using System;
using System.Collections.Generic;
using System.Linq;
using NovaChat.Data;
using NovaChat.Models;

namespace NovaChat.DAL
{

    public static class ChatDAL
    {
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

        public static List<User> GetAddableFriendsForGroup(int conversationId, int userId)
        {
            using (var db = new NovaChatDbContext())
            {
                var existingMemberIds = db.ConversationMembers
                    .Where(cm => cm.ConversationId == conversationId)
                    .Select(cm => cm.UserId)
                    .ToList();

                var friendIds = db.Friendships
                    .Where(f => f.Status == "Accepted" && (f.RequesterId == userId || f.AddresseeId == userId))
                    .Select(f => f.RequesterId == userId ? f.AddresseeId : f.RequesterId)
                    .ToList();

                var candidateIds = friendIds.Where(id => !existingMemberIds.Contains(id)).ToList();
                return db.Users
                    .Where(u => candidateIds.Contains(u.UserId) && u.Status == "Active")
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

        public static string GetMemberRole(int conversationId, int userId)
        {
            using (var db = new NovaChatDbContext())
            {
                var m = db.ConversationMembers.FirstOrDefault(cm => cm.ConversationId == conversationId && cm.UserId == userId);
                return m != null ? m.MemberRole : "";
            }
        }

        public static bool IsDirectBlocked(int conversationId, int userId)
        {
            using (var db = new NovaChatDbContext())
            {
                var conv = db.Conversations.FirstOrDefault(c => c.ConversationId == conversationId);
                if (conv == null || conv.IsGroup) return false;

                var other = db.ConversationMembers.FirstOrDefault(cm => cm.ConversationId == conversationId && cm.UserId != userId);
                if (other == null) return false;

                return db.Friendships.Any(f =>
                    f.Status == "Blocked" &&
                    ((f.RequesterId == userId && f.AddresseeId == other.UserId) ||
                     (f.RequesterId == other.UserId && f.AddresseeId == userId)));
            }
        }

        public static bool IsDirectFriendshipAccepted(int conversationId, int userId)
        {
            using (var db = new NovaChatDbContext())
            {
                var conv = db.Conversations.FirstOrDefault(c => c.ConversationId == conversationId);
                if (conv == null) return false;
                if (conv.IsGroup) return true;

                var other = db.ConversationMembers.FirstOrDefault(cm => cm.ConversationId == conversationId && cm.UserId != userId);
                if (other == null) return false;

                return db.Friendships.Any(f =>
                    f.Status == "Accepted" &&
                    ((f.RequesterId == userId && f.AddresseeId == other.UserId) ||
                     (f.RequesterId == other.UserId && f.AddresseeId == userId)));
            }
        }

        public static int GetTotalUnreadCount(int userId)
        {
            if (userId <= 0) return 0;
            using (var db = new NovaChatDbContext())
            {
                return (from cm in db.ConversationMembers
                        join msg in db.Messages on cm.ConversationId equals msg.ConversationId
                        where cm.UserId == userId
                              && msg.SenderId != userId
                              && msg.MessageId > (cm.LastReadMessageId ?? 0)
                        select msg.MessageId).Count();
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

                var conversations = db.Conversations.Where(c => convIds.Contains(c.ConversationId)).ToList();
                var allMembers = db.ConversationMembers.Where(cm => convIds.Contains(cm.ConversationId)).ToList();
                var memberUserIds = allMembers.Select(m => m.UserId).Distinct().ToList();
                var usersMap = db.Users.Where(u => memberUserIds.Contains(u.UserId)).ToDictionary(u => u.UserId);

                // Gom 1 query GROUP BY cho tin nhắn cuối mỗi cuộc trò chuyện
                var lastMsgIds = db.Messages
                    .Where(m => convIds.Contains(m.ConversationId))
                    .GroupBy(m => m.ConversationId)
                    .Select(g => g.Max(m => m.MessageId))
                    .ToList();

                var lastMsgMap = lastMsgIds.Count > 0
                    ? db.Messages.Where(m => lastMsgIds.Contains(m.MessageId)).ToDictionary(m => m.ConversationId)
                    : new Dictionary<int, Message>();

                // Gom 1 query GROUP BY cho số tin chưa đọc mỗi cuộc trò chuyện
                var unreadMap = (from cm in db.ConversationMembers
                                 join m in db.Messages on cm.ConversationId equals m.ConversationId
                                 where cm.UserId == userId
                                       && m.SenderId != userId
                                       && m.MessageId > (cm.LastReadMessageId ?? 0)
                                 group m by cm.ConversationId into g
                                 select new { ConversationId = g.Key, Count = g.Count() })
                                 .ToDictionary(x => x.ConversationId, x => x.Count);

                var result = new List<ConversationItem>();
                foreach (var c in conversations)
                {
                    var cMembers = allMembers.Where(m => m.ConversationId == c.ConversationId).ToList();
                    Message lastMsg;
                    lastMsgMap.TryGetValue(c.ConversationId, out lastMsg);

                    string title = c.Title;
                    string avatar = string.IsNullOrEmpty(c.AvatarUrl) ? "Assets/images/avatar-group.svg" : c.AvatarUrl;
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

                    int unread;
                    unreadMap.TryGetValue(c.ConversationId, out unread);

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
                            select new { u.UserId, u.Username, u.FullName, u.AvatarUrl, u.IsOnline, cm.MemberRole };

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

        public static int CreateGroupConversation(string title, int creatorId, List<int> memberIds)
        {
            using (var db = new NovaChatDbContext())
            {
                var conv = new Conversation
                {
                    Title = title.Trim(),
                    IsGroup = true,
                    AvatarUrl = "Assets/images/avatar-group.svg",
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
                    SentAt = DateTime.Now
                });
                db.SaveChanges();
                return conv.ConversationId;
            }
        }

        public static bool RenameGroup(int conversationId, int userId, string newTitle)
        {
            if (string.IsNullOrWhiteSpace(newTitle)) return false;
            using (var db = new NovaChatDbContext())
            {
                var conv = db.Conversations.FirstOrDefault(c => c.ConversationId == conversationId && c.IsGroup);
                if (conv == null) return false;
                if (!db.ConversationMembers.Any(cm => cm.ConversationId == conversationId && cm.UserId == userId)) return false;

                conv.Title = newTitle.Trim();
                conv.UpdatedAt = DateTime.Now;
                db.Messages.Add(new Message
                {
                    ConversationId = conversationId,
                    SenderId = userId,
                    Content = "Đã đổi tên nhóm thành \"" + conv.Title + "\".",
                    MessageType = "System",
                    SentAt = DateTime.Now
                });
                db.SaveChanges();
                return true;
            }
        }

        public static bool AddGroupMember(int conversationId, int actorId, int targetUserId)
        {
            using (var db = new NovaChatDbContext())
            {
                var conv = db.Conversations.FirstOrDefault(c => c.ConversationId == conversationId && c.IsGroup);
                if (conv == null) return false;
                if (!db.ConversationMembers.Any(cm => cm.ConversationId == conversationId && cm.UserId == actorId)) return false;
                if (db.ConversationMembers.Any(cm => cm.ConversationId == conversationId && cm.UserId == targetUserId)) return false;

                var target = db.Users.FirstOrDefault(u => u.UserId == targetUserId && u.Status == "Active");
                if (target == null) return false;

                db.ConversationMembers.Add(new ConversationMember
                {
                    ConversationId = conversationId,
                    UserId = targetUserId,
                    MemberRole = "Member",
                    JoinedAt = DateTime.Now
                });
                db.Messages.Add(new Message
                {
                    ConversationId = conversationId,
                    SenderId = actorId,
                    Content = "Đã thêm " + target.FullName + " vào nhóm.",
                    MessageType = "System",
                    SentAt = DateTime.Now
                });
                conv.UpdatedAt = DateTime.Now;
                db.SaveChanges();
                return true;
            }
        }

        public static bool RemoveGroupMember(int conversationId, int actorId, int targetUserId)
        {
            using (var db = new NovaChatDbContext())
            {
                var actor = db.ConversationMembers.FirstOrDefault(cm => cm.ConversationId == conversationId && cm.UserId == actorId);
                if (actor == null || (actor.MemberRole != "Owner" && actor.MemberRole != "Admin")) return false;
                if (actorId == targetUserId) return false;

                var targetMem = db.ConversationMembers.FirstOrDefault(cm => cm.ConversationId == conversationId && cm.UserId == targetUserId);
                if (targetMem == null || targetMem.MemberRole == "Owner") return false;
                if (actor.MemberRole == "Admin" && targetMem.MemberRole == "Admin") return false;

                var targetUser = db.Users.FirstOrDefault(u => u.UserId == targetUserId);
                db.ConversationMembers.Remove(targetMem);
                db.Messages.Add(new Message
                {
                    ConversationId = conversationId,
                    SenderId = actorId,
                    Content = "Đã mời " + (targetUser != null ? targetUser.FullName : "thành viên") + " rời khỏi nhóm.",
                    MessageType = "System",
                    SentAt = DateTime.Now
                });
                db.SaveChanges();
                return true;
            }
        }

        public static bool ToggleDeputy(int conversationId, int ownerId, int targetUserId)
        {
            using (var db = new NovaChatDbContext())
            {
                var owner = db.ConversationMembers.FirstOrDefault(cm => cm.ConversationId == conversationId && cm.UserId == ownerId);
                if (owner == null || owner.MemberRole != "Owner" || ownerId == targetUserId) return false;

                var targetMem = db.ConversationMembers.FirstOrDefault(cm => cm.ConversationId == conversationId && cm.UserId == targetUserId);
                if (targetMem == null) return false;

                var targetUser = db.Users.FirstOrDefault(u => u.UserId == targetUserId);
                string name = targetUser != null ? targetUser.FullName : "thành viên";

                bool promote = targetMem.MemberRole != "Admin";
                targetMem.MemberRole = promote ? "Admin" : "Member";

                db.Messages.Add(new Message
                {
                    ConversationId = conversationId,
                    SenderId = ownerId,
                    Content = promote
                        ? "Đã bổ nhiệm " + name + " làm Phó nhóm ⭐."
                        : "Đã gỡ quyền Phó nhóm của " + name + ".",
                    MessageType = "System",
                    SentAt = DateTime.Now
                });
                db.SaveChanges();
                return true;
            }
        }

        public static bool TransferOwnership(int conversationId, int ownerId, int targetUserId)
        {
            using (var db = new NovaChatDbContext())
            {
                var owner = db.ConversationMembers.FirstOrDefault(cm => cm.ConversationId == conversationId && cm.UserId == ownerId);
                if (owner == null || owner.MemberRole != "Owner" || ownerId == targetUserId) return false;

                var targetMem = db.ConversationMembers.FirstOrDefault(cm => cm.ConversationId == conversationId && cm.UserId == targetUserId);
                if (targetMem == null) return false;

                var targetUser = db.Users.FirstOrDefault(u => u.UserId == targetUserId);
                string name = targetUser != null ? targetUser.FullName : "thành viên";

                owner.MemberRole = "Member";
                targetMem.MemberRole = "Owner";

                db.Messages.Add(new Message
                {
                    ConversationId = conversationId,
                    SenderId = ownerId,
                    Content = "Đã chuyển quyền Trưởng nhóm 👑 cho " + name + ".",
                    MessageType = "System",
                    SentAt = DateTime.Now
                });
                db.SaveChanges();
                return true;
            }
        }

        public static bool DisbandGroup(int conversationId, int ownerId)
        {
            using (var db = new NovaChatDbContext())
            {
                var owner = db.ConversationMembers.FirstOrDefault(cm => cm.ConversationId == conversationId && cm.UserId == ownerId);
                if (owner == null || owner.MemberRole != "Owner") return false;

                var conv = db.Conversations.FirstOrDefault(c => c.ConversationId == conversationId && c.IsGroup);
                if (conv == null) return false;

                db.Conversations.Remove(conv);
                db.SaveChanges();
                return true;
            }
        }

        public static bool LeaveGroup(int conversationId, int userId)
        {
            using (var db = new NovaChatDbContext())
            {
                var conv = db.Conversations.FirstOrDefault(c => c.ConversationId == conversationId && c.IsGroup);
                if (conv == null) return false;
                var mem = db.ConversationMembers.FirstOrDefault(cm => cm.ConversationId == conversationId && cm.UserId == userId);
                if (mem == null) return false;

                var user = db.Users.FirstOrDefault(u => u.UserId == userId);
                db.ConversationMembers.Remove(mem);

                var remaining = db.ConversationMembers.Where(cm => cm.ConversationId == conversationId && cm.UserId != userId).ToList();
                if (remaining.Count == 0)
                {
                    db.Conversations.Remove(conv);
                }
                else
                {
                    if (mem.MemberRole == "Owner")
                    {
                        remaining.First().MemberRole = "Owner";
                    }
                    db.Messages.Add(new Message
                    {
                        ConversationId = conversationId,
                        SenderId = userId,
                        Content = (user != null ? user.FullName : "Một thành viên") + " đã rời khỏi nhóm.",
                        MessageType = "System",
                        SentAt = DateTime.Now
                    });
                }
                db.SaveChanges();
                return true;
            }
        }

        public static List<MessageItem> GetMessages(int conversationId, int currentUserId, int afterMessageId, string keyword, out bool readAdvanced, out bool hasMore, int beforeMessageId = 0, int pageSize = 50)
        {
            readAdvanced = false;
            hasMore = false;
            if (pageSize <= 0) pageSize = 50;
            if (pageSize > 100) pageSize = 100;

            using (var db = new NovaChatDbContext())
            {
                string kw = (keyword ?? string.Empty).Trim();

                var baseQuery = from m in db.Messages
                                join u in db.Users on m.SenderId equals u.UserId
                                where m.ConversationId == conversationId
                                select new { m, u.FullName, u.AvatarUrl };

                if (!string.IsNullOrEmpty(kw))
                {
                    // Dịch sang SQL LIKE thay vì lọc phía C# sau khi load toàn bộ
                    baseQuery = baseQuery.Where(x => !x.m.IsRecalled && x.m.Content != null && x.m.Content.Contains(kw));
                }

                var rows = new List<Tuple<Message, string, string>>();
                if (afterMessageId > 0)
                {
                    var fetched = baseQuery
                        .Where(x => x.m.MessageId > afterMessageId)
                        .OrderBy(x => x.m.MessageId)
                        .Take(pageSize)
                        .ToList();
                    rows = fetched.Select(x => Tuple.Create(x.m, x.FullName, x.AvatarUrl)).ToList();
                }
                else
                {
                    if (beforeMessageId > 0)
                    {
                        baseQuery = baseQuery.Where(x => x.m.MessageId < beforeMessageId);
                    }

                    var fetched = baseQuery
                        .OrderByDescending(x => x.m.MessageId)
                        .Take(pageSize + 1)
                        .ToList();

                    if (fetched.Count > pageSize)
                    {
                        hasMore = true;
                        fetched = fetched.Take(pageSize).ToList();
                    }

                    fetched.Reverse();
                    rows = fetched.Select(x => Tuple.Create(x.m, x.FullName, x.AvatarUrl)).ToList();
                }

                var msgIds = rows.Select(x => x.Item1.MessageId).ToList();
                var parentLookup = rows.ToDictionary(x => x.Item1.MessageId);

                // Tải bổ sung tin nhắn gốc được trả lời nếu nằm ở trang cũ hơn
                var missingReplyIds = rows
                    .Where(x => x.Item1.ReplyToMessageId.HasValue && !parentLookup.ContainsKey(x.Item1.ReplyToMessageId.Value))
                    .Select(x => x.Item1.ReplyToMessageId.Value)
                    .Distinct()
                    .ToList();

                if (missingReplyIds.Count > 0)
                {
                    var extraParents = (from m in db.Messages
                                        join u in db.Users on m.SenderId equals u.UserId
                                        where missingReplyIds.Contains(m.MessageId)
                                        select new { m, u.FullName, u.AvatarUrl }).ToList();
                    foreach (var ep in extraParents)
                    {
                        parentLookup[ep.m.MessageId] = Tuple.Create(ep.m, ep.FullName, ep.AvatarUrl);
                    }
                }

                var reactions = msgIds.Count > 0
                    ? db.MessageReactions.Where(r => msgIds.Contains(r.MessageId)).ToList()
                    : new List<MessageReaction>();

                var otherReaders = (from cm in db.ConversationMembers
                                    join u in db.Users on cm.UserId equals u.UserId
                                    where cm.ConversationId == conversationId && cm.UserId != currentUserId && cm.LastReadMessageId.HasValue
                                    select new { u.FullName, LastRead = cm.LastReadMessageId.Value }).ToList();

                var list = rows.Select(x =>
                {
                    var m = x.Item1;
                    string replySender = "";
                    string replyContent = "";
                    Tuple<Message, string, string> parent;
                    if (m.ReplyToMessageId.HasValue && parentLookup.TryGetValue(m.ReplyToMessageId.Value, out parent))
                    {
                        replySender = parent.Item2;
                        replyContent = parent.Item1.IsRecalled
                            ? "Tin nhắn đã được thu hồi"
                            : (parent.Item1.MessageType == "Image" ? "[Hình ảnh]"
                                : (parent.Item1.MessageType == "File" ? "[Tệp] " + parent.Item1.AttachmentName : (parent.Item1.Content ?? "")));
                    }

                    return new MessageItem
                    {
                        MessageId = m.MessageId,
                        ConversationId = m.ConversationId,
                        SenderId = m.SenderId,
                        SenderName = x.Item2,
                        SenderAvatar = string.IsNullOrEmpty(x.Item3) ? "Assets/images/avatar-default.svg" : x.Item3,
                        Content = m.Content ?? "",
                        MessageType = m.MessageType,
                        AttachmentUrl = m.AttachmentUrl ?? "",
                        AttachmentName = m.AttachmentName ?? "",
                        IsRecalled = m.IsRecalled,
                        IsPinned = m.IsPinned,
                        ReplyToMessageId = m.ReplyToMessageId,
                        ReplySenderName = replySender,
                        ReplyContent = replyContent,
                        SentAt = m.SentAt,
                        SentAtFormatted = m.SentAt.ToString("HH:mm dd/MM"),
                        IsMine = m.SenderId == currentUserId,
                        SeenByNames = m.SenderId == currentUserId
                            ? otherReaders.Where(r => r.LastRead >= m.MessageId).Select(r => r.FullName).ToList()
                            : new List<string>(),
                        Reactions = reactions
                            .Where(r => r.MessageId == m.MessageId)
                            .GroupBy(r => r.Emoji)
                            .Select(g => new ReactionSummary
                            {
                                Emoji = g.Key,
                                Count = g.Count(),
                                ReactedByMe = g.Any(r => r.UserId == currentUserId)
                            }).ToList()
                    };
                }).ToList();

                if (msgIds.Count > 0 && beforeMessageId == 0 && string.IsNullOrEmpty(kw))
                {
                    int maxId = msgIds.Max();
                    var member = db.ConversationMembers.FirstOrDefault(cm => cm.ConversationId == conversationId && cm.UserId == currentUserId);
                    if (member != null && (!member.LastReadMessageId.HasValue || member.LastReadMessageId.Value < maxId))
                    {
                        member.LastReadMessageId = maxId;
                        db.SaveChanges();
                        readAdvanced = true;
                    }
                }

                return list;
            }
        }

        public static MessageItem SendMessage(int conversationId, int senderId, string content, string messageType = "Text", string attachmentUrl = null, string attachmentName = null, int? replyToMessageId = null)
        {
            using (var db = new NovaChatDbContext())
            {
                var conv = db.Conversations.FirstOrDefault(c => c.ConversationId == conversationId);
                if (conv == null)
                    throw new InvalidOperationException("Cuộc trò chuyện không tồn tại.");

                if (!conv.IsGroup)
                {
                    var other = db.ConversationMembers.FirstOrDefault(cm => cm.ConversationId == conversationId && cm.UserId != senderId);
                    bool isAcceptedFriend = other != null && db.Friendships.Any(f =>
                        f.Status == "Accepted" &&
                        ((f.RequesterId == senderId && f.AddresseeId == other.UserId) ||
                         (f.RequesterId == other.UserId && f.AddresseeId == senderId)));

                    if (!isAcceptedFriend)
                        throw new InvalidOperationException("Chỉ bạn bè mới có thể nhắn tin trực tiếp 1-1 với nhau.");
                }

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
                    IsPinned = false,
                    ReplyToMessageId = replyToMessageId,
                    SentAt = now
                };
                db.Messages.Add(msg);

                conv.UpdatedAt = now;

                db.SaveChanges();

                var sender = db.Users.FirstOrDefault(u => u.UserId == senderId);
                string replySender = "";
                string replyContent = "";
                if (replyToMessageId.HasValue)
                {
                    var parent = db.Messages.FirstOrDefault(m => m.MessageId == replyToMessageId.Value && m.ConversationId == conversationId);
                    if (parent != null)
                    {
                        var pUser = db.Users.FirstOrDefault(u => u.UserId == parent.SenderId);
                        replySender = pUser != null ? pUser.FullName : "";
                        replyContent = parent.IsRecalled ? "Tin nhắn đã thu hồi" : (parent.Content ?? "[" + parent.MessageType + "]");
                    }
                }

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
                    IsPinned = false,
                    ReplyToMessageId = msg.ReplyToMessageId,
                    ReplySenderName = replySender,
                    ReplyContent = replyContent,
                    SentAt = now,
                    SentAtFormatted = now.ToString("HH:mm dd/MM"),
                    IsMine = true
                };
            }
        }

        public static int RecallMessage(int messageId, int actorId)
        {
            using (var db = new NovaChatDbContext())
            {
                var msg = db.Messages.FirstOrDefault(m => m.MessageId == messageId && !m.IsRecalled);
                if (msg == null) return 0;

                bool isSender = (msg.SenderId == actorId);
                bool isGroupModerator = false;
                string modTitle = "";

                if (!isSender)
                {
                    var conv = db.Conversations.FirstOrDefault(c => c.ConversationId == msg.ConversationId && c.IsGroup);
                    if (conv != null)
                    {
                        var mem = db.ConversationMembers.FirstOrDefault(cm => cm.ConversationId == msg.ConversationId && cm.UserId == actorId);
                        if (mem != null && (mem.MemberRole == "Owner" || mem.MemberRole == "Admin"))
                        {
                            isGroupModerator = true;
                            modTitle = mem.MemberRole == "Owner" ? "Trưởng nhóm" : "Phó nhóm";
                        }
                    }
                }

                if (!isSender && !isGroupModerator) return 0;

                msg.IsRecalled = true;
                msg.IsPinned = false;
                msg.Content = isSender
                    ? "Tin nhắn đã được thu hồi"
                    : "Tin nhắn đã bị " + modTitle + " thu hồi";
                msg.AttachmentUrl = null;
                msg.AttachmentName = null;
                db.SaveChanges();
                return msg.ConversationId;
            }
        }

        public static int TogglePinMessage(int messageId, int userId)
        {
            using (var db = new NovaChatDbContext())
            {
                var msg = db.Messages.FirstOrDefault(m => m.MessageId == messageId && !m.IsRecalled);
                if (msg == null) return 0;
                if (!db.ConversationMembers.Any(cm => cm.ConversationId == msg.ConversationId && cm.UserId == userId)) return 0;

                msg.IsPinned = !msg.IsPinned;
                db.SaveChanges();
                return msg.ConversationId;
            }
        }

        public static List<MessageItem> GetSharedMedia(int conversationId)
        {
            using (var db = new NovaChatDbContext())
            {
                return (from m in db.Messages
                        join u in db.Users on m.SenderId equals u.UserId
                        where m.ConversationId == conversationId && !m.IsRecalled && (m.MessageType == "Image" || m.MessageType == "File")
                        orderby m.MessageId descending
                        select new
                        {
                            m.MessageId,
                            m.MessageType,
                            m.AttachmentUrl,
                            m.AttachmentName,
                            m.SentAt,
                            u.FullName
                        }).Take(60).ToList().Select(x => new MessageItem
                        {
                            MessageId = x.MessageId,
                            MessageType = x.MessageType,
                            AttachmentUrl = x.AttachmentUrl ?? "",
                            AttachmentName = x.AttachmentName ?? "",
                            SenderName = x.FullName,
                            SentAtFormatted = x.SentAt.ToString("dd/MM HH:mm")
                        }).ToList();
            }
        }

        public static int ToggleReaction(int messageId, int userId, string emoji)
        {
            using (var db = new NovaChatDbContext())
            {
                var msg = db.Messages.FirstOrDefault(m => m.MessageId == messageId);
                if (msg == null) return 0;

                var existing = db.MessageReactions.FirstOrDefault(r => r.MessageId == messageId && r.UserId == userId && r.Emoji == emoji);
                if (existing != null) db.MessageReactions.Remove(existing);
                else db.MessageReactions.Add(new MessageReaction { MessageId = messageId, UserId = userId, Emoji = emoji, CreatedAt = DateTime.Now });

                db.SaveChanges();
                return msg.ConversationId;
            }
        }

        public static void ReportUser(int reporterId, int reportedUserId, int? messageId, string reason, string ipAddress)
        {
            AdminDAL.CreateReport(reporterId, reportedUserId, messageId, reason);
            AdminDAL.LogActivity(reporterId, "REPORT_USER", "Báo cáo người dùng #" + reportedUserId + (messageId.HasValue ? " (Tin #" + messageId.Value + ")" : "") + ": " + reason.Trim(), ipAddress);
        }
    }
}
