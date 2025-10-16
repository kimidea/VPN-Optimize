#!/bin/bash

# Apple TV+ Chrome 快速启动脚本
# 使用VPN代理模式启动Chrome访问Apple TV+

echo "🎬 启动 Chrome (Apple TV+ 专用模式)"
echo ""

# 检查VPN是否运行
if ! lsof -i :4781 2>/dev/null | grep -q clashr; then
    echo "❌ VPN未运行！"
    echo "请先启动 '我们所向往的' VPN客户端"
    exit 1
fi

echo "✅ VPN 已运行"

# 关闭现有Chrome
echo "🔄 关闭现有 Chrome 进程..."
killall "Google Chrome" 2>/dev/null
sleep 2

# 选择地区
echo ""
echo "请选择要访问的地区:"
echo "1) 🇹🇼 台湾 (tw)"
echo "2) 🇭🇰 香港 (hk)"
echo "3) 🇺🇸 美国 (us)"
echo "4) 🇯🇵 日本 (jp)"
echo "5) 🇰🇷 韩国 (kr)"
echo ""
read -p "请输入选项 (1-5，默认1): " choice

case $choice in
    2) region="hk"; region_name="香港" ;;
    3) region="us"; region_name="美国" ;;
    4) region="jp"; region_name="日本" ;;
    5) region="kr"; region_name="韩国" ;;
    *) region="tw"; region_name="台湾" ;;
esac

URL="https://tv.apple.com/$region"

echo ""
echo "🚀 启动 Chrome 访问 $region_name Apple TV+"
echo "📺 URL: $URL"
echo ""

# 使用SOCKS5代理启动Chrome
/Applications/Google\ Chrome.app/Contents/MacOS/Google\ Chrome \
    --proxy-server="socks5://127.0.0.1:4781" \
    "$URL" > /dev/null 2>&1 &

sleep 2

if pgrep -x "Google Chrome" > /dev/null; then
    echo "✅ Chrome 已启动（代理模式）"
    echo ""
    echo "💡 提示:"
    echo "   - Chrome 当前通过 SOCKS5 代理访问所有网站"
    echo "   - 关闭 Chrome 后，下次访问 Apple TV+ 需再次运行此脚本"
    echo "   - 或安装 SwitchyOmega 扩展实现自动切换"
    echo ""
    echo "🌍 其他地区链接:"
    echo "   台湾: https://tv.apple.com/tw"
    echo "   香港: https://tv.apple.com/hk"
    echo "   美国: https://tv.apple.com/us"
    echo "   日本: https://tv.apple.com/jp"
else
    echo "❌ Chrome 启动失败"
    echo "请检查 Chrome 是否已安装在 /Applications/"
fi
