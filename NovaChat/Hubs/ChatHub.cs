using System;
using System.Threading.Tasks;
using Microsoft.AspNet.SignalR;

namespace NovaChat.Hubs
{
    /// <summary>
    /// PHẦN CỦA NGUYỄN THẾ VINH (0024417794)
    /// SignalR Hub phục vụ nhắn tin thời gian thực (WebSocket / Long Polling).
    /// </summary>
    public class ChatHub : Hub
    {
        public Task JoinConversation(int conversationId)
        {
            return Groups.Add(Context.ConnectionId, "conv-" + conversationId);
        }

        public Task LeaveConversation(int conversationId)
        {
            return Groups.Remove(Context.ConnectionId, "conv-" + conversationId);
        }

        public void BroadcastMessage(int conversationId, int messageId, int senderId, string senderName, string content, string messageType, string attachmentUrl)
        {
            Clients.Group("conv-" + conversationId).receiveMessage(new
            {
                MessageId = messageId,
                ConversationId = conversationId,
                SenderId = senderId,
                SenderName = senderName,
                Content = content,
                MessageType = messageType,
                AttachmentUrl = attachmentUrl,
                SentAtFormatted = DateTime.Now.ToString("HH:mm dd/MM")
            });
        }

        public void NotifyTyping(int conversationId, string fullName)
        {
            Clients.OthersInGroup("conv-" + conversationId).userTyping(fullName);
        }
    }
}
