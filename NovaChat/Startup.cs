using Microsoft.Owin;
using Owin;

[assembly: OwinStartup(typeof(NovaChat.Startup))]

namespace NovaChat
{

    public class Startup
    {
        public void Configuration(IAppBuilder app)
        {
            app.MapSignalR();
        }
    }
}
