using System.Web;
using System.Web.Script.Serialization;
using System.Web.SessionState;

namespace NovaChat.Handlers
{
    /// <summary>
    /// PHẦN CỦA NGUYỄN THẾ VINH (0024417794)
    /// Generic Handler trả về JSON cho các action: conversations, messages, send, recall, react, report.
    /// </summary>
    public class ChatHandler : IHttpHandler, IRequiresSessionState
    {
        public void ProcessRequest(HttpContext context)
        {
            context.Response.ContentType = "application/json; charset=utf-8";
            var serializer = new JavaScriptSerializer();
            // TODO (Vinh): Kiểm tra SessionHelper.IsLoggedIn và xử lý các action bằng ChatDAL
            context.Response.Write(serializer.Serialize(new { ok = true, message = "ChatHandler starter ready" }));
        }

        public bool IsReusable { get { return false; } }
    }
}
