using System;
using System.Collections.Generic;
using System.Linq;
using NovaChat.Data;
using NovaChat.Models;

namespace NovaChat.DAL
{

    public static class AdminDAL
    {
        public static DashboardStats GetDashboardStats()
        {
            using (var db = new NovaChatDbContext())
            {
                return new DashboardStats
                {
                    TotalUsers = db.Users.Count(),
                    OnlineUsers = db.Users.Count(u => u.IsOnline),
                    TotalMessages = db.Messages.Count(),
                    TotalGroups = db.Conversations.Count(c => c.IsGroup),
                    PendingReports = db.UserReports.Count(r => r.Status == "Pending")
                };
            }
        }

        public static List<User> GetAllUsers(string keyword = "", string role = "", string status = "")
        {
            using (var db = new NovaChatDbContext())
            {
                IQueryable<User> query = db.Users;

                if (!string.IsNullOrWhiteSpace(keyword))
                {
                    string kw = keyword.Trim();
                    query = query.Where(u =>
                        u.Username.Contains(kw) ||
                        u.FullName.Contains(kw) ||
                        u.Email.Contains(kw) ||
                        (u.Phone != null && u.Phone.Contains(kw)));
                }

                if (!string.IsNullOrWhiteSpace(role))
                {
                    string r = role.Trim();
                    query = query.Where(u => u.Role == r);
                }

                if (!string.IsNullOrWhiteSpace(status))
                {
                    string s = status.Trim();
                    query = query.Where(u => u.Status == s);
                }

                return query.OrderBy(u => u.UserId).ToList();
            }
        }

        public static User GetUserById(int userId)
        {
            using (var db = new NovaChatDbContext())
            {
                return db.Users.FirstOrDefault(u => u.UserId == userId);
            }
        }

        public static bool SetUserStatus(int userId, string status)
        {
            if (status != "Active" && status != "Locked")
                return false;

            using (var db = new NovaChatDbContext())
            {
                var user = db.Users.FirstOrDefault(u => u.UserId == userId);
                if (user == null) return false;

                user.Status = status;
                if (status == "Locked")
                {
                    user.IsOnline = false;
                }

                db.SaveChanges();
                return true;
            }
        }

        public static bool SetUserRole(int userId, string role)
        {
            if (role != "User" && role != "Admin")
                return false;

            using (var db = new NovaChatDbContext())
            {
                var user = db.Users.FirstOrDefault(u => u.UserId == userId);
                if (user == null) return false;

                user.Role = role;
                db.SaveChanges();
                return true;
            }
        }

        public static List<GroupInfo> GetAllGroups(string keyword = "")
        {
            using (var db = new NovaChatDbContext())
            {
                var query = from c in db.Conversations
                            where c.IsGroup
                            join u in db.Users on c.CreatedBy equals u.UserId into creatorJoin
                            from creator in creatorJoin.DefaultIfEmpty()
                            select new
                            {
                                c.ConversationId,
                                Title = string.IsNullOrEmpty(c.Title) ? "(Nhóm chưa đặt tên)" : c.Title,
                                CreatorName = creator != null ? creator.FullName : "Không xác định",
                                c.CreatedAt
                            };

                if (!string.IsNullOrWhiteSpace(keyword))
                {
                    string kw = keyword.Trim();
                    query = query.Where(g => g.Title.Contains(kw) || g.CreatorName.Contains(kw));
                }

                var groups = query.OrderByDescending(g => g.CreatedAt).ToList();
                var groupIds = groups.Select(g => g.ConversationId).ToList();
                if (groupIds.Count == 0) return new List<GroupInfo>();

                var memberCounts = db.ConversationMembers
                    .Where(m => groupIds.Contains(m.ConversationId))
                    .GroupBy(m => m.ConversationId)
                    .Select(g => new { ConversationId = g.Key, Count = g.Count() })
                    .ToDictionary(x => x.ConversationId, x => x.Count);

                var messageCounts = db.Messages
                    .Where(m => groupIds.Contains(m.ConversationId))
                    .GroupBy(m => m.ConversationId)
                    .Select(g => new { ConversationId = g.Key, Count = g.Count() })
                    .ToDictionary(x => x.ConversationId, x => x.Count);

                return groups.Select(g => new GroupInfo
                {
                    ConversationId = g.ConversationId,
                    Title = g.Title,
                    CreatorName = g.CreatorName,
                    MemberCount = memberCounts.ContainsKey(g.ConversationId) ? memberCounts[g.ConversationId] : 0,
                    MessageCount = messageCounts.ContainsKey(g.ConversationId) ? messageCounts[g.ConversationId] : 0,
                    CreatedAt = g.CreatedAt
                }).ToList();
            }
        }

        public static bool DeleteGroup(int conversationId)
        {
            using (var db = new NovaChatDbContext())
            {
                var group = db.Conversations.FirstOrDefault(c => c.ConversationId == conversationId && c.IsGroup);
                if (group == null) return false;

                db.Conversations.Remove(group);
                db.SaveChanges();
                return true;
            }
        }

        public static List<ReportItem> GetReports(string status = "")
        {
            using (var db = new NovaChatDbContext())
            {
                IQueryable<UserReport> reports = db.UserReports;

                if (!string.IsNullOrWhiteSpace(status))
                {
                    string st = status.Trim();
                    reports = reports.Where(r => r.Status == st);
                }

                var query = from r in reports
                            join reporter in db.Users on r.ReporterId equals reporter.UserId into repJoin
                            from reporter in repJoin.DefaultIfEmpty()
                            join reported in db.Users on r.ReportedUserId equals reported.UserId into targetJoin
                            from reported in targetJoin.DefaultIfEmpty()
                            orderby r.CreatedAt descending, r.ReportId descending
                            select new ReportItem
                            {
                                ReportId = r.ReportId,
                                ReporterName = reporter != null ? reporter.FullName + " (@" + reporter.Username + ")" : "Không xác định",
                                ReportedUserId = r.ReportedUserId,
                                ReportedUserName = reported != null ? reported.FullName + " (@" + reported.Username + ")" : "(Không chỉ định)",
                                Reason = r.Reason,
                                Status = r.Status,
                                AdminNote = r.AdminNote,
                                CreatedAt = r.CreatedAt
                            };

                return query.ToList();
            }
        }

        public static ReportItem GetReportById(int reportId)
        {
            using (var db = new NovaChatDbContext())
            {
                var query = from r in db.UserReports
                            where r.ReportId == reportId
                            join reporter in db.Users on r.ReporterId equals reporter.UserId into repJoin
                            from reporter in repJoin.DefaultIfEmpty()
                            join reported in db.Users on r.ReportedUserId equals reported.UserId into targetJoin
                            from reported in targetJoin.DefaultIfEmpty()
                            select new ReportItem
                            {
                                ReportId = r.ReportId,
                                ReporterName = reporter != null ? reporter.FullName : "Không xác định",
                                ReportedUserId = r.ReportedUserId,
                                ReportedUserName = reported != null ? reported.FullName : "(Không chỉ định)",
                                Reason = r.Reason,
                                Status = r.Status,
                                AdminNote = r.AdminNote,
                                CreatedAt = r.CreatedAt
                            };

                return query.FirstOrDefault();
            }
        }

        public static int CreateReport(int reporterId, int? reportedUserId, int? messageId, string reason)
        {
            if (string.IsNullOrWhiteSpace(reason))
                throw new ArgumentException("Lý do báo cáo không được để trống.", nameof(reason));

            using (var db = new NovaChatDbContext())
            {
                string trimmedReason = reason.Trim();
                if (trimmedReason.Length > 300)
                    trimmedReason = trimmedReason.Substring(0, 300);

                var report = new UserReport
                {
                    ReporterId = reporterId,
                    ReportedUserId = reportedUserId,
                    MessageId = messageId,
                    Reason = trimmedReason,
                    Status = "Pending",
                    CreatedAt = DateTime.Now
                };

                db.UserReports.Add(report);
                db.SaveChanges();
                return report.ReportId;
            }
        }

        public static bool ResolveReport(int reportId, string status, string adminNote)
        {
            if (status != "Reviewed" && status != "Dismissed" && status != "Pending")
                return false;

            using (var db = new NovaChatDbContext())
            {
                var report = db.UserReports.FirstOrDefault(r => r.ReportId == reportId);
                if (report == null) return false;

                report.Status = status;
                if (!string.IsNullOrWhiteSpace(adminNote))
                {
                    string note = adminNote.Trim();
                    report.AdminNote = note.Length > 300 ? note.Substring(0, 300) : note;
                }
                else
                {
                    report.AdminNote = null;
                }

                report.ResolvedAt = status == "Pending" ? (DateTime?)null : DateTime.Now;
                db.SaveChanges();
                return true;
            }
        }

        public static void LogActivity(int? userId, string action, string details, string ip)
        {
            if (string.IsNullOrWhiteSpace(action)) return;

            using (var db = new NovaChatDbContext())
            {
                string safeAction = action.Trim();
                if (safeAction.Length > 100) safeAction = safeAction.Substring(0, 100);

                string safeDetails = string.IsNullOrWhiteSpace(details) ? null : details.Trim();
                if (safeDetails != null && safeDetails.Length > 400) safeDetails = safeDetails.Substring(0, 400);

                string safeIp = string.IsNullOrWhiteSpace(ip) ? null : ip.Trim();
                if (safeIp != null && safeIp.Length > 50) safeIp = safeIp.Substring(0, 50);

                db.ActivityLogs.Add(new ActivityLog
                {
                    UserId = userId,
                    Action = safeAction,
                    Details = safeDetails,
                    IpAddress = safeIp,
                    CreatedAt = DateTime.Now
                });
                db.SaveChanges();
            }
        }

        public static List<ActivityLogItem> GetRecentLogs(int top = 20)
        {
            if (top <= 0) top = 20;

            using (var db = new NovaChatDbContext())
            {
                var query = from l in db.ActivityLogs
                            join u in db.Users on l.UserId equals u.UserId into userJoin
                            from u in userJoin.DefaultIfEmpty()
                            orderby l.CreatedAt descending, l.LogId descending
                            select new ActivityLogItem
                            {
                                LogId = l.LogId,
                                Username = u != null ? u.Username : "system",
                                FullName = u != null ? u.FullName : "Hệ thống",
                                Action = l.Action,
                                Details = l.Details,
                                IpAddress = l.IpAddress,
                                CreatedAt = l.CreatedAt
                            };

                return query.Take(top).ToList();
            }
        }
    }
}
