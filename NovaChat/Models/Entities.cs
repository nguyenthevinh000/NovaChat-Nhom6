using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace NovaChat.Models
{
    // === PHẦN CSDL & ENTITY CỦA THÀNH (0024417865) ===
    [Table("Users")]
    public class User
    {
        [Key]
        public int UserId { get; set; }
        [Required, StringLength(50)]
        public string Username { get; set; }
        [Required, StringLength(256)]
        public string PasswordHash { get; set; }
        [Required, StringLength(100)]
        public string FullName { get; set; }
        [Required, StringLength(120)]
        public string Email { get; set; }
        [StringLength(20)]
        public string Phone { get; set; }
        [StringLength(255)]
        public string AvatarUrl { get; set; }
        [StringLength(300)]
        public string Bio { get; set; }
        [Required, StringLength(20)]
        public string Role { get; set; }      // "User" | "Admin"
        [Required, StringLength(20)]
        public string Status { get; set; }    // "Active" | "Locked"
        public bool IsOnline { get; set; }
        public DateTime LastSeen { get; set; }
        public DateTime CreatedAt { get; set; }
    }

    [Table("Friendships")]
    public class Friendship
    {
        [Key]
        public int FriendshipId { get; set; }
        public int RequesterId { get; set; }
        public int AddresseeId { get; set; }
        [Required, StringLength(20)]
        public string Status { get; set; }
        public DateTime CreatedAt { get; set; }
        public DateTime UpdatedAt { get; set; }
    }

    // === PHẦN CSDL & ENTITY CỦA VINH (0024417794) ===
    [Table("Conversations")]
    public class Conversation
    {
        [Key]
        public int ConversationId { get; set; }
        [StringLength(120)]
        public string Title { get; set; }
        public bool IsGroup { get; set; }
        [StringLength(255)]
        public string AvatarUrl { get; set; }
        public int CreatedBy { get; set; }
        public DateTime CreatedAt { get; set; }
        public DateTime UpdatedAt { get; set; }
    }

    [Table("ConversationMembers")]
    public class ConversationMember
    {
        [Key, Column(Order = 0)]
        public int ConversationId { get; set; }
        [Key, Column(Order = 1)]
        public int UserId { get; set; }
        [Required, StringLength(20)]
        public string MemberRole { get; set; }
        public DateTime JoinedAt { get; set; }
        public int? LastReadMessageId { get; set; }
    }

    [Table("Messages")]
    public class Message
    {
        [Key]
        public int MessageId { get; set; }
        public int ConversationId { get; set; }
        public int SenderId { get; set; }
        public string Content { get; set; }
        [Required, StringLength(20)]
        public string MessageType { get; set; }
        [StringLength(300)]
        public string AttachmentUrl { get; set; }
        [StringLength(200)]
        public string AttachmentName { get; set; }
        public bool IsRecalled { get; set; }
        public bool IsPinned { get; set; }
        public int? ReplyToMessageId { get; set; }
        public DateTime SentAt { get; set; }
    }

    [Table("MessageReactions")]
    public class MessageReaction
    {
        [Key]
        public int ReactionId { get; set; }
        public int MessageId { get; set; }
        public int UserId { get; set; }
        [Required, StringLength(16)]
        public string Emoji { get; set; }
        public DateTime CreatedAt { get; set; }
    }

    // === PHẦN CSDL & ENTITY CỦA LỢI (0024417924) ===
    [Table("UserReports")]
    public class UserReport
    {
        [Key]
        public int ReportId { get; set; }
        public int ReporterId { get; set; }
        public int? ReportedUserId { get; set; }
        public int? MessageId { get; set; }
        [Required, StringLength(300)]
        public string Reason { get; set; }
        [Required, StringLength(20)]
        public string Status { get; set; }
        [StringLength(300)]
        public string AdminNote { get; set; }
        public DateTime CreatedAt { get; set; }
        public DateTime? ResolvedAt { get; set; }
    }

    [Table("ActivityLogs")]
    public class ActivityLog
    {
        [Key]
        public int LogId { get; set; }
        public int? UserId { get; set; }
        [Required, StringLength(100)]
        public string Action { get; set; }
        [StringLength(400)]
        public string Details { get; set; }
        [StringLength(50)]
        public string IpAddress { get; set; }
        public DateTime CreatedAt { get; set; }
    }

    // === DTOs / VIEW MODELS DÙNG CHO LINQ & GIAO DIỆN ===
    public class FriendItem
    {
        public int FriendshipId { get; set; }
        public int UserId { get; set; }
        public string Username { get; set; }
        public string FullName { get; set; }
        public string Email { get; set; }
        public string AvatarUrl { get; set; }
        public string Bio { get; set; }
        public bool IsOnline { get; set; }
        public string RelationStatus { get; set; }
    }

    public class ConversationItem
    {
        public int ConversationId { get; set; }
        public string Title { get; set; }
        public bool IsGroup { get; set; }
        public string AvatarUrl { get; set; }
        public bool IsOnline { get; set; }
        public int MemberCount { get; set; }
        public string LastMessage { get; set; }
        public DateTime? LastMessageAt { get; set; }
        public int UnreadCount { get; set; }
    }

    public class MessageItem
    {
        public int MessageId { get; set; }
        public int ConversationId { get; set; }
        public int SenderId { get; set; }
        public string SenderName { get; set; }
        public string SenderAvatar { get; set; }
        public string Content { get; set; }
        public string MessageType { get; set; }
        public string AttachmentUrl { get; set; }
        public string AttachmentName { get; set; }
        public bool IsRecalled { get; set; }
        public bool IsPinned { get; set; }
        public int? ReplyToMessageId { get; set; }
        public string ReplySenderName { get; set; }
        public string ReplyContent { get; set; }
        public List<string> SeenByNames { get; set; } = new List<string>();
        public DateTime SentAt { get; set; }
        public string SentAtFormatted { get; set; }
        public bool IsMine { get; set; }
        public List<ReactionSummary> Reactions { get; set; } = new List<ReactionSummary>();
    }

    public class ReactionSummary
    {
        public string Emoji { get; set; }
        public int Count { get; set; }
        public bool ReactedByMe { get; set; }
    }

    public class GroupInfo
    {
        public int ConversationId { get; set; }
        public string Title { get; set; }
        public string CreatorName { get; set; }
        public int MemberCount { get; set; }
        public int MessageCount { get; set; }
        public DateTime CreatedAt { get; set; }
    }

    public class ReportItem
    {
        public int ReportId { get; set; }
        public string ReporterName { get; set; }
        public int? ReportedUserId { get; set; }
        public string ReportedUserName { get; set; }
        public string Reason { get; set; }
        public string Status { get; set; }
        public string AdminNote { get; set; }
        public DateTime CreatedAt { get; set; }
    }

    public class ActivityLogItem
    {
        public int LogId { get; set; }
        public string Username { get; set; }
        public string FullName { get; set; }
        public string Action { get; set; }
        public string Details { get; set; }
        public string IpAddress { get; set; }
        public DateTime CreatedAt { get; set; }
    }

    public class DashboardStats
    {
        public int TotalUsers { get; set; }
        public int OnlineUsers { get; set; }
        public int TotalMessages { get; set; }
        public int TotalGroups { get; set; }
        public int PendingReports { get; set; }
    }
}
