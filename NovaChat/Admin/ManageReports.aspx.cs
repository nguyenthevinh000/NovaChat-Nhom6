using System;
using System.Web.UI.WebControls;
using NovaChat.Controls;
using NovaChat.DAL;
using NovaChat.Helpers;
using NovaChat.Models;

namespace NovaChat.Admin
{

    public partial class ManageReportsPage : System.Web.UI.Page
    {
        protected ucAlert ucAlert;
        protected DropDownList ddlStatus;
        protected TextBox txtAdminNote;
        protected Button btnFilter;
        protected Button btnReset;
        protected GridView gvReports;
        protected Literal litPagingInfo;
        protected DropDownList ddlPageSize;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                BindReports();
            }
        }

        protected string GetStatusBadgeClass(string status)
        {
            if (status == "Reviewed") return "badge badge-success";
            if (status == "Dismissed") return "badge badge-primary";
            return "badge badge-warning";
        }

        protected void ddlStatus_SelectedIndexChanged(object sender, EventArgs e)
        {
            gvReports.PageIndex = 0;
            BindReports();
        }

        protected void btnFilter_Click(object sender, EventArgs e)
        {
            gvReports.PageIndex = 0;
            BindReports();
        }

        protected void btnReset_Click(object sender, EventArgs e)
        {
            ddlStatus.SelectedIndex = 0;
            txtAdminNote.Text = "";
            gvReports.PageIndex = 0;
            BindReports();
        }

        protected void gvReports_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvReports.PageIndex = e.NewPageIndex;
            BindReports();
        }

        protected void ddlPageSize_SelectedIndexChanged(object sender, EventArgs e)
        {
            int size;
            if (int.TryParse(ddlPageSize.SelectedValue, out size) && size > 0)
            {
                gvReports.PageSize = size;
            }
            gvReports.PageIndex = 0;
            BindReports();
        }

        protected void gvReports_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "Approve" && e.CommandName != "Dismiss" && e.CommandName != "LockUser")
                return;

            int reportId;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out reportId))
                return;

            ReportItem report = AdminDAL.GetReportById(reportId);
            if (report == null)
            {
                ucAlert.Show("Không tìm thấy báo cáo cần xử lý.", "danger");
                BindReports();
                return;
            }

            string customNote = (txtAdminNote.Text ?? "").Trim();
            string ip = Request.UserHostAddress;

            if (e.CommandName == "Approve")
            {
                string note = string.IsNullOrEmpty(customNote) ? "Admin đã kiểm tra và duyệt báo cáo." : customNote;
                if (AdminDAL.ResolveReport(reportId, "Reviewed", note))
                {
                    AdminDAL.LogActivity(SessionHelper.CurrentUserId, "APPROVE_REPORT",
                        string.Format("Duyệt báo cáo #{0} ({1})", reportId, note), ip);
                    ucAlert.Show("Đã duyệt báo cáo #" + reportId + ".", "success");
                }
            }
            else if (e.CommandName == "Dismiss")
            {
                string note = string.IsNullOrEmpty(customNote) ? "Không đủ căn cứ vi phạm, bỏ qua báo cáo." : customNote;
                if (AdminDAL.ResolveReport(reportId, "Dismissed", note))
                {
                    AdminDAL.LogActivity(SessionHelper.CurrentUserId, "DISMISS_REPORT",
                        string.Format("Bỏ qua báo cáo #{0} ({1})", reportId, note), ip);
                    ucAlert.Show("Đã bỏ qua báo cáo #" + reportId + ".", "info");
                }
            }
            else if (e.CommandName == "LockUser")
            {
                if (!report.ReportedUserId.HasValue)
                {
                    ucAlert.Show("Báo cáo này không gắn với tài khoản cụ thể để khóa.", "danger");
                    return;
                }

                int targetUserId = report.ReportedUserId.Value;
                if (targetUserId == SessionHelper.CurrentUserId)
                {
                    ucAlert.Show("Bạn không thể tự khóa tài khoản đang đăng nhập!", "danger");
                    return;
                }

                string note = string.IsNullOrEmpty(customNote) ? "Đã khóa tài khoản vi phạm theo báo cáo." : customNote;
                bool locked = AdminDAL.SetUserStatus(targetUserId, "Locked");
                bool resolved = AdminDAL.ResolveReport(reportId, "Reviewed", note);

                if (locked && resolved)
                {
                    AdminDAL.LogActivity(SessionHelper.CurrentUserId, "LOCK_REPORTED_USER",
                        string.Format("Khóa tài khoản ID #{0} từ báo cáo #{1}", targetUserId, reportId), ip);
                    ucAlert.Show(string.Format("Đã khóa tài khoản bị báo cáo và duyệt báo cáo #{0}.", reportId), "success");
                }
                else
                {
                    ucAlert.Show("Không thể khóa tài khoản bị báo cáo.", "danger");
                }
            }

            txtAdminNote.Text = "";
            BindReports();
        }

        private void BindReports()
        {
            var reports = AdminDAL.GetReports(ddlStatus.SelectedValue);
            int totalPages = Math.Max(1, (int)Math.Ceiling(reports.Count / (double)gvReports.PageSize));
            if (gvReports.PageIndex >= totalPages) gvReports.PageIndex = totalPages - 1;

            gvReports.DataSource = reports;
            gvReports.DataBind();

            if (litPagingInfo != null)
            {
                litPagingInfo.Text = string.Format("Trang {0} / {1} · Tổng {2} báo cáo", gvReports.PageIndex + 1, totalPages, reports.Count);
            }
        }
    }
}
