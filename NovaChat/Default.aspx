<%@ Page Title="Trang chủ" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="NovaChat.DefaultPage" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <style>
        .nc-home {
            min-height: calc(100vh - 72px);
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            padding: 36px 20px;
            position: relative;
            overflow: hidden;
            background:
                radial-gradient(circle at 15% 20%, rgba(123, 241, 227, 0.34) 0%, transparent 44%),
                radial-gradient(circle at 85% 80%, rgba(244, 137, 250, 0.30) 0%, transparent 46%),
                radial-gradient(circle at 50% 50%, rgba(123, 241, 227, 0.08) 0%, rgba(244, 137, 250, 0.08) 55%, transparent 80%);
        }
        .nc-home-card {
            width: 100%;
            max-width: 720px;
            background: var(--card, #ffffff);
            border: none;
            border-radius: 28px;
            padding: 60px 48px 40px;
            text-align: center;
            position: relative;
            overflow: hidden;
            z-index: 1;
            box-shadow:
                0 24px 60px rgba(244, 137, 250, 0.14),
                0 12px 32px rgba(123, 241, 227, 0.18);
        }
        .nc-home-logo {
            width: 82px;
            height: 82px;
            display: block;
            margin: 0 auto 22px;
            filter: drop-shadow(0 12px 24px rgba(123, 241, 227, 0.45)) drop-shadow(0 6px 14px rgba(244, 137, 250, 0.30));
        }
        .nc-home-title {
            font-size: clamp(2.4rem, 5.2vw, 3.2rem);
            font-weight: 800;
            line-height: 1.1;
            letter-spacing: -0.03em;
            margin: 0 0 12px;
            background: linear-gradient(90deg, #0d9488 0%, #7c3aed 52%, #d946ef 100%);
            -webkit-background-clip: text;
            background-clip: text;
            color: transparent;
        }
        .nc-home-subtitle {
            font-size: 1.25rem;
            font-weight: 600;
            color: var(--foreground, #1e293b);
            margin: 0 0 22px;
            line-height: 1.4;
        }
        .nc-home-line {
            width: 72px;
            height: 4px;
            border-radius: 999px;
            background: linear-gradient(90deg, #7bf1e3 0%, #f489fa 100%);
            margin: 0 auto 20px;
        }
        .nc-home-tagline {
            font-size: 1rem;
            color: var(--muted-foreground, #64748b);
            margin: 0 0 36px;
            line-height: 1.6;
        }
        .nc-home-footer {
            padding-top: 22px;
            border-top: 1px solid rgba(123, 241, 227, 0.45);
            display: flex;
            justify-content: center;
        }
        .nc-home-pill {
            display: inline-flex;
            align-items: center;
            gap: 9px;
            padding: 7px 18px;
            border-radius: 999px;
            font-size: 12.5px;
            font-weight: 600;
            letter-spacing: 0.02em;
            color: var(--foreground, #334155);
            background: linear-gradient(90deg, rgba(123, 241, 227, 0.22) 0%, rgba(244, 137, 250, 0.22) 100%);
            border: 1px solid rgba(244, 137, 250, 0.35);
        }
        .nc-home-pill-dot {
            width: 8px;
            height: 8px;
            border-radius: 50%;
            background: linear-gradient(135deg, #7bf1e3, #f489fa);
            box-shadow: 0 0 0 3px rgba(123, 241, 227, 0.32);
        }
        @media (max-width: 576px) {
            .nc-home-card {
                padding: 44px 24px 30px;
                border-radius: 22px;
            }
            .nc-home-logo {
                width: 68px;
                height: 68px;
            }
        }
    </style>

    <div class="nc-home">
        <div class="nc-home-card">
            <img src="Assets/images/logo.svg?v=2" alt="NovaChat" class="nc-home-logo" />
            <h1 class="nc-home-title">NovaChat</h1>
            <p class="nc-home-subtitle">Hệ thống Nhắn tin Trực tuyến</p>
            <div class="nc-home-line"></div>
            <p class="nc-home-tagline">Kết nối nhanh chóng · Trò chuyện mọi lúc, mọi nơi</p>
            <div class="nc-home-footer">
                <div class="nc-home-pill">
                    <span class="nc-home-pill-dot"></span>
                    <span>Đại học Đồng Tháp · CNTT24B-IT · Nhóm 6</span>
                </div>
            </div>
        </div>
    </div>
</asp:Content>
