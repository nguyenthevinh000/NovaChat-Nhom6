using System.Data.Entity;
using NovaChat.Models;

namespace NovaChat.Data
{
    /// <summary>
    /// Entity Framework 6 DbContext kết nối trực tiếp đến SQL Server (NovaChatDB).
    /// Cả 3 thành viên dùng chung DbContext này để viết truy vấn LINQ (Chapter 7).
    /// </summary>
    public class NovaChatDbContext : DbContext
    {
        static NovaChatDbContext()
        {
            // Không tự động tạo/xóa DB vì đã khởi tạo bằng script SQL
            Database.SetInitializer<NovaChatDbContext>(null);
        }

        public NovaChatDbContext() : base("name=NovaChatConnection")
        {
        }

        // Phần của Thanh (0024417865)
        public DbSet<User> Users { get; set; }
        public DbSet<Friendship> Friendships { get; set; }

        // Phần của Vinh (0024417794)
        public DbSet<Conversation> Conversations { get; set; }
        public DbSet<ConversationMember> ConversationMembers { get; set; }
        public DbSet<Message> Messages { get; set; }
        public DbSet<MessageReaction> MessageReactions { get; set; }

        // Phần của Lợi (0024417924)
        public DbSet<UserReport> UserReports { get; set; }
        public DbSet<ActivityLog> ActivityLogs { get; set; }
    }
}
