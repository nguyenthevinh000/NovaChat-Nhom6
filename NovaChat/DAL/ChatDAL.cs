using System.Collections.Generic;
using NovaChat.Models;

namespace NovaChat.DAL
{
    /// <summary>
    /// PHẦN CỦA NGUYỄN THẾ VINH (0024417794)
    /// TODO: Triển khai các hàm truy vấn Conversations, ConversationMembers, Messages, MessageReactions.
    /// </summary>
    public static class ChatDAL
    {
        public static List<ConversationItem> GetUserConversations(int userId) { return new List<ConversationItem>(); }
        public static List<MessageItem> GetMessages(int conversationId, int currentUserId, int afterMessageId = 0, string keyword = "") { return new List<MessageItem>(); }
        // TODO: IsMember, GetOrCreateDirectConversation, CreateGroupConversation, SendMessage, RecallMessage, ToggleReaction
    }
}
