#!/bin/bash

echo "╔════════════════════════════════════════════╗"
echo "║  🔍 Apple TV+ 正确URL测试                   ║"
echo "╚════════════════════════════════════════════╝"
echo ""

# 测试函数
test_url() {
    local url="$1"
    local desc="$2"
    echo "测试: $desc"
    echo "URL: $url"

    result=$(curl -m 10 -s -x socks5://127.0.0.1:4781 -o /dev/null -w "HTTP:%{http_code}|Redirect:%{redirect_url}" "$url" 2>&1)

    http_code=$(echo "$result" | grep -o "HTTP:[0-9]*" | cut -d: -f2)
    redirect=$(echo "$result" | grep -o "Redirect:.*" | cut -d: -f2-)

    if [ -n "$http_code" ]; then
        if [ "$http_code" = "200" ]; then
            echo "✅ 成功 (HTTP $http_code)"
        elif [ "$http_code" = "301" ] || [ "$http_code" = "302" ]; then
            echo "↗️  重定向 (HTTP $http_code)"
            [ -n "$redirect" ] && echo "   → $redirect"
        elif [ "$http_code" = "404" ]; then
            echo "❌ 页面不存在 (HTTP $http_code)"
        else
            echo "⚠️  HTTP $http_code"
        fi
    else
        echo "❌ 连接失败"
    fi
    echo ""
}

# 测试各种URL
test_url "https://tv.apple.com" "主站"
test_url "https://tv.apple.com/tw" "台湾地区 (/tw)"
test_url "https://tv.apple.com/channel/tvs.sbd.4000" "频道页面"
test_url "https://www.apple.com/tw/apple-tv-plus/" "Apple官网的TV+页面"

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "💡 说明："
echo ""
echo "Apple TV+ 的正确访问方式："
echo "1. 直接访问 https://tv.apple.com"
echo "   （会自动根据你的IP地理位置重定向）"
echo ""
echo "2. 或访问具体内容页面"
echo "   例如: https://tv.apple.com/show/xxx"
echo ""
echo "⚠️  /tw /hk /us 等路径可能已弃用或需要特定格式"
echo ""
echo "🎬 建议："
echo "   直接在Chrome中访问 https://tv.apple.com"
echo "   它会自动识别你的台湾IP并显示相应内容"
echo ""
