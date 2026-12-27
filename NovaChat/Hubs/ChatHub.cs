using System.Threading.Tasks;
using Microsoft.AspNet.SignalR;

namespace NovaChat.Hubs
{
    /// <summary>
    /// PHẦN CỦA NGUYỄN THẾ VINH (0024417794 — Nhóm trưởng)
    /// ASP.NET SignalR Hub cho nhắn tin thời gian thực (WebSocket).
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

        public void NotifyTyping(int conversationId, string fullName)
        {
            Clients.OthersInGroup("conv-" + conversationId).userTyping(conversationId, fullName);
        }
    }
}
