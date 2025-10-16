#!/bin/bash

echo "╔════════════════════════════════════════════╗"
echo "║   🔍 VPN连接状态快速检测                    ║"
echo "╚════════════════════════════════════════════╝"
echo ""

# 测试代理IP
echo "正在检测VPN连接..."
echo ""

PROXY_IP=$(curl -m 5 -s -x socks5://127.0.0.1:4781 https://api.ip.sb/ip 2>&1)
CURL_EXIT=$?

if [ $CURL_EXIT -eq 0 ] && [ -n "$PROXY_IP" ] && ! echo "$PROXY_IP" | grep -qi "error\|failed\|timeout"; then
    echo "✅ VPN已正确连接！"
    echo "📍 当前IP地址: $PROXY_IP"
    echo ""

    # 获取IP地理位置
    echo "正在查询IP地理位置..."
    LOCATION=$(curl -m 5 -s -x socks5://127.0.0.1:4781 "https://ipapi.co/$PROXY_IP/country_name/" 2>&1)
    if [ $? -eq 0 ]; then
        echo "🌍 地理位置: $LOCATION"
    fi
    echo ""

    # 测试Apple TV+
    echo "正在测试 Apple TV+ 访问..."
    HTTP_CODE=$(curl -m 10 -s -o /dev/null -w "%{http_code}" -x socks5://127.0.0.1:4781 https://tv.apple.com/tw)

    if [ "$HTTP_CODE" = "200" ] || [ "$HTTP_CODE" = "301" ] || [ "$HTTP_CODE" = "302" ]; then
        echo "✅ Apple TV+ 台湾可以访问！(HTTP $HTTP_CODE)"
        echo ""
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        echo "🎉 VPN工作正常！"
        echo ""
        echo "📌 下一步："
        echo "   1. 配置系统代理（系统设置 → 网络 → 代理）"
        echo "      SOCKS代理: 127.0.0.1:4781"
        echo ""
        echo "   2. 或者在Chrome中安装代理插件"
        echo ""
        echo "   3. 然后访问: https://tv.apple.com/tw"
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    else
        echo "⚠️  Apple TV+ 返回: HTTP $HTTP_CODE"
        echo ""
        echo "这可能是正常的重定向，请在浏览器中尝试访问。"
    fi

else
    echo "❌ VPN连接失败！"
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "🔧 解决方法："
    echo ""
    echo "1️⃣  在VPN客户端中："
    echo "   • 点击'断开连接'按钮"
    echo "   • 等待3秒"
    echo "   • 重新点击连接"
    echo ""
    echo "2️⃣  或者点击刷新按钮（圆圈图标）更新服务器"
    echo ""
    echo "3️⃣  尝试切换到其他台湾节点："
    echo "   • 台湾01-直连-×1"
    echo "   • 台湾02-HiNet-×1"
    echo "   • 台湾03-HiNet-×1"
    echo ""
    echo "4️⃣  完成后重新运行此脚本验证："
    echo "   ~/test_vpn.sh"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    echo "💡 调试信息："
    echo "   错误: $PROXY_IP"
    echo "   退出码: $CURL_EXIT"
fi

echo ""
