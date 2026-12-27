using Microsoft.Owin;
using Owin;

[assembly: OwinStartup(typeof(NovaChat.Startup))]

namespace NovaChat
{
    /// <summary>
    /// Cấu hình OWIN khởi chạy ASP.NET SignalR cho nhắn tin thời gian thực (/signalr/hubs).
    /// </summary>
    public class Startup
    {
        public void Configuration(IAppBuilder app)
        {
            app.MapSignalR();
        }
    }
}
