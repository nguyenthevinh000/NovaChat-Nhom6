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
                            context.Response.Write(serializer.Serialize(new { ok = false, error = "Không có quyền truy cập." }));
                            return;
                        }
                        context.Response.Write(serializer.Serialize(new
                        {
                            ok = true,
                            myRole = ChatDAL.GetMemberRole(mCid, uid),
                            isBlocked = ChatDAL.IsDirectBlocked(mCid, uid),
                            members = ChatDAL.GetConversationMembers(mCid),
                            addableFriends = ChatDAL.GetAddableFriendsForGroup(mCid, uid)
                        }));
                        break;

                    case "media":
                        int medCid = ParseInt(context.Request["cid"]);
                        if (!ChatDAL.IsMember(medCid, uid))
                        {
                            context.Response.Write(serializer.Serialize(new { ok = false, error = "Không có quyền truy cập." }));
                            return;
                        }
                        context.Response.Write(serializer.Serialize(new { ok = true, items = ChatDAL.GetSharedMedia(medCid) }));
                        break;

                    case "messages":
                        int cid = ParseInt(context.Request["cid"]);
                        int afterId = ParseInt(context.Request["afterId"]);
                        int beforeId = ParseInt(context.Request["beforeId"]);
                        int limit = ParseInt(context.Request["limit"]);
                        if (limit <= 0) limit = 50;
                        string q = context.Request["q"] ?? string.Empty;
                        if (!ChatDAL.IsMember(cid, uid))
                        {
                            context.Response.Write(serializer.Serialize(new { ok = false, error = "Không có quyền truy cập." }));
                            return;
                        }
                        bool readAdvanced;
                        bool hasMore;
                        var msgs = ChatDAL.GetMessages(cid, uid, afterId, q, out readAdvanced, out hasMore, beforeId, limit);
                        if (readAdvanced)
                        {
                            hub.Clients.Group("conv-" + cid).conversationRead(cid, SessionHelper.CurrentFullName);
                        }
                        context.Response.Write(serializer.Serialize(new
                        {
                            ok = true,
                            currentUserId = uid,
                            isBlocked = ChatDAL.IsDirectBlocked(cid, uid),
                            hasMore = hasMore,
                            messages = msgs
                        }));
                        break;

                    case "send":
                        int sCid = ParseInt(context.Request["cid"]);
                        if (!ChatDAL.IsMember(sCid, uid))
                        {
                            context.Response.Write(serializer.Serialize(new { ok = false, error = "Bạn không thuộc cuộc trò chuyện này." }));
                            return;
                        }
                        if (ChatDAL.IsDirectBlocked(sCid, uid))
                        {
                            context.Response.Write(serializer.Serialize(new { ok = false, error = "Không thể gửi tin nhắn vì cuộc trò chuyện này đang bị chặn." }));
                            return;
                        }
                        if (!ChatDAL.IsDirectFriendshipAccepted(sCid, uid))
                        {
                            context.Response.Write(serializer.Serialize(new { ok = false, error = "Chỉ bạn bè mới có thể nhắn tin trực tiếp 1-1 với nhau." }));
                            return;
                        }

                        string content = (context.Request["content"] ?? string.Empty).Trim();
                        int replyRaw = ParseInt(context.Request["replyToId"]);
                        int? replyToId = replyRaw > 0 ? (int?)replyRaw : null;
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
                            if (string.IsNullOrEmpty(ext) && (file.ContentType ?? "").StartsWith("image/")) ext = ".png";
                            if (!AllowedExts.Contains(ext))
                            {
                                context.Response.Write(serializer.Serialize(new { ok = false, error = "Định dạng tệp không được hỗ trợ." }));
                                return;
                            }

                            string uploadDir = context.Server.MapPath("~/Uploads");
                            if (!Directory.Exists(uploadDir)) Directory.CreateDirectory(uploadDir);

                            string cleanFile = Regex.Replace(Path.GetFileName(file.FileName ?? "pasted" + ext), @"[^a-zA-Z0-9._-]", "_");
                            string savedName = DateTime.Now.ToString("yyyyMMddHHmmss_") + Guid.NewGuid().ToString("N").Substring(0, 6) + "_" + cleanFile;
                            file.SaveAs(Path.Combine(uploadDir, savedName));

                            attachmentUrl = "Uploads/" + savedName;
                            attachmentName = Path.GetFileName(file.FileName ?? cleanFile);
                            msgType = ImageExts.Contains(ext) ? "Image" : "File";
                        }

                        if (string.IsNullOrEmpty(content) && string.IsNullOrEmpty(attachmentUrl))
                        {
                            context.Response.Write(serializer.Serialize(new { ok = false, error = "Nội dung tin nhắn không được để trống." }));
                            return;
                        }

                        System.Collections.Generic.List<string> badWords;
                        bool hasProfanity = ProfanityFilter.ContainsProfanity(content, out badWords);
                        string finalContent = hasProfanity ? ProfanityFilter.Censor(content) : content;

                        var savedMsg = ChatDAL.SendMessage(sCid, uid, finalContent, msgType, attachmentUrl, attachmentName, replyToId);
                        if (hasProfanity)
                        {
                            string autoReason = "[Hệ thống tự động phát hiện] Tin nhắn chứa ngôn từ tục tĩu/không phù hợp (" + badWords.Count + " từ vi phạm).";
                            ChatDAL.ReportUser(uid, uid, savedMsg.MessageId, autoReason, SecurityHelper.GetClientIp(context.Request));
                        }

                        hub.Clients.Group("conv-" + sCid).receiveMessage(savedMsg);
                        context.Response.Write(serializer.Serialize(new { ok = true, censored = hasProfanity, message = savedMsg }));
                        break;

                    case "recall":
                        int rMid = ParseInt(context.Request["mid"]);
                        int recalledCid = ChatDAL.RecallMessage(rMid, uid);
                        if (recalledCid > 0) hub.Clients.Group("conv-" + recalledCid).messageRecalled(recalledCid, rMid);
                        context.Response.Write(serializer.Serialize(new { ok = recalledCid > 0 }));
                        break;

                    case "pin":
                        int pMid = ParseInt(context.Request["mid"]);
                        int pinnedCid = ChatDAL.TogglePinMessage(pMid, uid);
                        if (pinnedCid > 0) hub.Clients.Group("conv-" + pinnedCid).pinUpdated(pinnedCid);
                        context.Response.Write(serializer.Serialize(new { ok = pinnedCid > 0 }));
                        break;

                    case "react":
                        int eMid = ParseInt(context.Request["mid"]);
                        string emoji = (context.Request["emoji"] ?? "").Trim();
                        if (!string.IsNullOrEmpty(emoji) && emoji.Length <= 8)
                        {
                            int reactedCid = ChatDAL.ToggleReaction(eMid, uid, emoji);
                            if (reactedCid > 0) hub.Clients.Group("conv-" + reactedCid).reactionUpdated(reactedCid, eMid);
                        }
                        context.Response.Write(serializer.Serialize(new { ok = true }));
                        break;

                    case "renamegroup":
                        int rnCid = ParseInt(context.Request["cid"]);
                        string newTitle = (context.Request["title"] ?? "").Trim();
                        bool renamed = ChatDAL.RenameGroup(rnCid, uid, newTitle);
                        if (renamed) hub.Clients.Group("conv-" + rnCid).groupUpdated(rnCid);
                        context.Response.Write(serializer.Serialize(new { ok = renamed }));
                        break;

                    case "addmember":
                        int amCid = ParseInt(context.Request["cid"]);
                        int targetAdd = ParseInt(context.Request["userId"]);
                        bool added = ChatDAL.AddGroupMember(amCid, uid, targetAdd);
                        if (added) hub.Clients.Group("conv-" + amCid).groupUpdated(amCid);
                        context.Response.Write(serializer.Serialize(new { ok = added }));
                        break;

                    case "removemember":
                        int rmCid = ParseInt(context.Request["cid"]);
                        int targetRm = ParseInt(context.Request["userId"]);
                        bool removed = ChatDAL.RemoveGroupMember(rmCid, uid, targetRm);
                        if (removed) hub.Clients.Group("conv-" + rmCid).groupUpdated(rmCid);
                        context.Response.Write(serializer.Serialize(new { ok = removed, error = removed ? null : "Chỉ Trưởng nhóm/Admin mới có quyền xóa thành viên." }));
                        break;

                    case "leavegroup":
                        int lvCid = ParseInt(context.Request["cid"]);
                        bool left = ChatDAL.LeaveGroup(lvCid, uid);
                        if (left) hub.Clients.Group("conv-" + lvCid).groupUpdated(lvCid);
                        context.Response.Write(serializer.Serialize(new { ok = left }));
                        break;

                    case "toggledeputy":
                        int tdCid = ParseInt(context.Request["cid"]);
                        int tdUid = ParseInt(context.Request["userId"]);
                        bool tdOk = ChatDAL.ToggleDeputy(tdCid, uid, tdUid);
                        if (tdOk) hub.Clients.Group("conv-" + tdCid).groupUpdated(tdCid);
                        context.Response.Write(serializer.Serialize(new { ok = tdOk, error = tdOk ? null : "Chỉ Trưởng nhóm mới có quyền bổ nhiệm/gỡ Phó nhóm." }));
                        break;

                    case "transferowner":
                        int toCid = ParseInt(context.Request["cid"]);
                        int toUid = ParseInt(context.Request["userId"]);
                        bool toOk = ChatDAL.TransferOwnership(toCid, uid, toUid);
                        if (toOk) hub.Clients.Group("conv-" + toCid).groupUpdated(toCid);
                        context.Response.Write(serializer.Serialize(new { ok = toOk, error = toOk ? null : "Chỉ Trưởng nhóm mới có quyền chuyển quyền Trưởng nhóm." }));
                        break;

                    case "disbandgroup":
                        int dgCid = ParseInt(context.Request["cid"]);
                        bool dgOk = ChatDAL.DisbandGroup(dgCid, uid);
                        if (dgOk) hub.Clients.Group("conv-" + dgCid).groupUpdated(dgCid);
                        context.Response.Write(serializer.Serialize(new { ok = dgOk, error = dgOk ? null : "Chỉ Trưởng nhóm mới có quyền giải tán nhóm." }));
                        break;

                    case "report":
                        int reportedUid = ParseInt(context.Request["reportedUserId"]);
                        int reportMidRaw = ParseInt(context.Request["messageId"]);
                        int? reportMid = reportMidRaw > 0 ? (int?)reportMidRaw : null;
                        string reason = (context.Request["reason"] ?? "").Trim();
                        if (reportedUid <= 0 || string.IsNullOrEmpty(reason))
                        {
                            context.Response.Write(serializer.Serialize(new { ok = false, error = "Thiếu thông tin báo cáo." }));
                            return;
                        }
                        ChatDAL.ReportUser(uid, reportedUid, reportMid, reason, SecurityHelper.GetClientIp(context.Request));
                        context.Response.Write(serializer.Serialize(new { ok = true }));
                        break;

                    case "heartbeat":
                        // userId lấy từ Session phía server, không tin dữ liệu client gửi lên
                        UserDAL.Heartbeat(uid);
                        context.Response.Write(serializer.Serialize(new { ok = true }));
                        break;

                    case "unreadsummary":
                        context.Response.Write(serializer.Serialize(new
                        {
                            ok = true,
                            unreadMessages = ChatDAL.GetTotalUnreadCount(uid),
                            pendingFriends = FriendDAL.GetPendingReceivedCount(uid)
                        }));
                        break;

                    default:
                        context.Response.Write(serializer.Serialize(new { ok = false, error = "Action không hợp lệ." }));
                        break;
                }
            }
            catch (InvalidOperationException ex)
            {
                context.Response.Write(serializer.Serialize(new { ok = false, error = ex.Message }));
            }
            catch (Exception)
            {
                context.Response.Write(serializer.Serialize(new { ok = false, error = "Đã xảy ra lỗi xử lý yêu cầu. Vui lòng thử lại." }));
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
