using System.Data.Entity;
using NovaChat.Models;

namespace NovaChat.Data
{

    public class NovaChatDbContext : DbContext
    {
        static NovaChatDbContext()
        {

            Database.SetInitializer<NovaChatDbContext>(null);
        }

        public NovaChatDbContext() : base("name=NovaChatConnection")
        {
        }

        public DbSet<User> Users { get; set; }
        public DbSet<Friendship> Friendships { get; set; }

        public DbSet<Conversation> Conversations { get; set; }
        public DbSet<ConversationMember> ConversationMembers { get; set; }
        public DbSet<Message> Messages { get; set; }
        public DbSet<MessageReaction> MessageReactions { get; set; }

        public DbSet<UserReport> UserReports { get; set; }
        public DbSet<ActivityLog> ActivityLogs { get; set; }
    }
}
