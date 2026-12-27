using System;
using System.IO;
using System.Linq;
using System.Text.RegularExpressions;
using System.Web;
using System.Web.Script.Serialization;
using System.Web.SessionState;
using Microsoft.AspNet.SignalR;
using NovaChat.DAL;
using NovaChat.Helpers;
using NovaChat.Hubs;

namespace NovaChat.Handlers
{
    /// <summary>
    /// PHẦN CỦA NGUYỄN THẾ VINH (0024417794 — Nhóm trưởng)
    /// Generic Handler xử lý JSON API cho Chat + phát sự kiện SignalR thời gian thực.
    /// </summary>
    public class ChatHandler : IHttpHandler, IRequiresSessionState
    {
        private static readonly string[] ImageExts = { ".jpg", ".jpeg", ".png", ".gif", ".webp" };
        private static readonly string[] AllowedExts = { ".jpg", ".jpeg", ".png", ".gif", ".webp", ".pdf", ".doc", ".docx", ".xls", ".xlsx", ".ppt", ".pptx", ".txt", ".zip", ".rar" };

        public void ProcessRequest(HttpContext context)
        {
            context.Response.ContentType = "application/json; charset=utf-8";
            var serializer = new JavaScriptSerializer();

            if (!SessionHelper.EnsureActiveAccount())
            {
                context.Response.Write(serializer.Serialize(new { ok = false, error = "Phiên đăng nhập đã hết hạn hoặc tài khoản bị khóa." }));
                return;
            }

            int uid = SessionHelper.CurrentUserId;
            string action = (context.Request["action"] ?? string.Empty).ToLowerInvariant();
            var hub = GlobalHost.ConnectionManager.GetHubContext<ChatHub>();

            try
            {
                switch (action)
                {
                    case "conversations":
                        var convs = ChatDAL.GetUserConversations(uid);
                        context.Response.Write(serializer.Serialize(new { ok = true, currentUserId = uid, items = convs }));
                        break;

                    case "members":
                        int mCid = ParseInt(context.Request["cid"]);
                        if (!ChatDAL.IsMember(mCid, uid))
                        {
                            context.Response.Write(serializer.Serialize(new { ok = false, error = "Bạn không có quyền xem cuộc trò chuyện này." }));
                            return;
                        }
                        context.Response.Write(serializer.Serialize(new { ok = true, members = ChatDAL.GetConversationMembers(mCid) }));
                        break;

                    case "messages":
                        int cid = ParseInt(context.Request["cid"]);
                        int afterId = ParseInt(context.Request["afterId"]);
                        string q = context.Request["q"] ?? string.Empty;
                        if (!ChatDAL.IsMember(cid, uid))
                        {
                            context.Response.Write(serializer.Serialize(new { ok = false, error = "Không có quyền truy cập." }));
                            return;
                        }
                        var msgs = ChatDAL.GetMessages(cid, uid, afterId, q);
                        context.Response.Write(serializer.Serialize(new { ok = true, currentUserId = uid, messages = msgs }));
                        break;

                    case "send":
                        int sCid = ParseInt(context.Request["cid"]);
                        if (!ChatDAL.IsMember(sCid, uid))
                        {
                            context.Response.Write(serializer.Serialize(new { ok = false, error = "Bạn không thuộc cuộc trò chuyện này." }));
                            return;
                        }

                        string content = (context.Request["content"] ?? string.Empty).Trim();
                        string msgType = "Text";
                        string attachmentUrl = null;
                        string attachmentName = null;

                        if (context.Request.Files.Count > 0 && context.Request.Files[0].ContentLength > 0)
                        {
                            HttpPostedFile file = context.Request.Files[0];
                            if (file.ContentLength > 10 * 1024 * 1024)
                            {
                                context.Response.Write(serializer.Serialize(new { ok = false, error = "Tệp đính kèm vượt quá 10MB." }));
                                return;
                            }

                            string ext = Path.GetExtension(file.FileName ?? "").ToLowerInvariant();
                            if (!AllowedExts.Contains(ext))
                            {
                                context.Response.Write(serializer.Serialize(new { ok = false, error = "Định dạng tệp không được hỗ trợ." }));
                                return;
                            }

                            string uploadDir = context.Server.MapPath("~/Uploads");
                            if (!Directory.Exists(uploadDir)) Directory.CreateDirectory(uploadDir);

                            string cleanFile = Regex.Replace(Path.GetFileName(file.FileName ?? "file"), @"[^a-zA-Z0-9._-]", "_");
                            string savedName = DateTime.Now.ToString("yyyyMMddHHmmss_") + Guid.NewGuid().ToString("N").Substring(0, 6) + "_" + cleanFile;
                            file.SaveAs(Path.Combine(uploadDir, savedName));

                            attachmentUrl = "Uploads/" + savedName;
                            attachmentName = Path.GetFileName(file.FileName);
                            msgType = ImageExts.Contains(ext) ? "Image" : "File";
                        }

                        if (string.IsNullOrEmpty(content) && string.IsNullOrEmpty(attachmentUrl))
                        {
                            context.Response.Write(serializer.Serialize(new { ok = false, error = "Nội dung tin nhắn không được để trống." }));
                            return;
                        }

                        var savedMsg = ChatDAL.SendMessage(sCid, uid, content, msgType, attachmentUrl, attachmentName);

                        // Phát sự kiện SignalR thời gian thực đến toàn bộ thành viên trong phòng
                        hub.Clients.Group("conv-" + sCid).receiveMessage(savedMsg);

                        context.Response.Write(serializer.Serialize(new { ok = true, message = savedMsg }));
                        break;

                    case "recall":
                        int rMid = ParseInt(context.Request["mid"]);
                        int recalledCid = ChatDAL.RecallMessage(rMid, uid);
                        if (recalledCid > 0)
                        {
                            hub.Clients.Group("conv-" + recalledCid).messageRecalled(recalledCid, rMid);
                        }
                        context.Response.Write(serializer.Serialize(new { ok = recalledCid > 0 }));
                        break;

                    case "react":
                        int eMid = ParseInt(context.Request["mid"]);
                        string emoji = (context.Request["emoji"] ?? "").Trim();
                        if (!string.IsNullOrEmpty(emoji) && emoji.Length <= 8)
                        {
                            int reactedCid = ChatDAL.ToggleReaction(eMid, uid, emoji);
                            if (reactedCid > 0)
                            {
                                hub.Clients.Group("conv-" + reactedCid).reactionUpdated(reactedCid, eMid);
                            }
                        }
                        context.Response.Write(serializer.Serialize(new { ok = true }));
                        break;

                    case "report":
                        int reportedUid = ParseInt(context.Request["reportedUserId"]);
                        string reason = (context.Request["reason"] ?? "").Trim();
                        if (reportedUid <= 0 || string.IsNullOrEmpty(reason))
                        {
                            context.Response.Write(serializer.Serialize(new { ok = false, error = "Thiếu thông tin báo cáo." }));
                            return;
                        }
                        ChatDAL.ReportUser(uid, reportedUid, reason, SecurityHelper.GetClientIp(context.Request));
                        context.Response.Write(serializer.Serialize(new { ok = true }));
                        break;

                    default:
                        context.Response.Write(serializer.Serialize(new { ok = false, error = "Action không hợp lệ." }));
                        break;
                }
            }
            catch (Exception ex)
            {
                context.Response.Write(serializer.Serialize(new { ok = false, error = ex.Message }));
            }
        }

        private static int ParseInt(string val)
        {
            int n;
            return int.TryParse(val, out n) ? n : 0;
        }

        public bool IsReusable { get { return false; } }
    }
}
