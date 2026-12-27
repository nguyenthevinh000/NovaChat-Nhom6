using System.Collections.Generic;
using NovaChat.Models;

namespace NovaChat.DAL
{
    /// <summary>
    /// PHẦN CỦA TRẦN HỮU LỢI (0024417924)
    /// TODO: Triển khai các hàm thống kê Dashboard, quản lý nhóm, UserReports và ActivityLogs.
    /// </summary>
    public static class AdminDAL
    {
        public static DashboardStats GetDashboardStats() { return new DashboardStats(); }
        public static List<GroupInfo> GetAllGroups(string keyword = "") { return new List<GroupInfo>(); }
        public static List<ReportItem> GetReports(string status = "") { return new List<ReportItem>(); }
        public static List<ActivityLogItem> GetRecentLogs(int top = 20) { return new List<ActivityLogItem>(); }
        // TODO: DeleteGroup, CreateReport, ResolveReport, LogActivity
    }
}
