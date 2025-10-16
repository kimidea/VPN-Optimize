#!/bin/bash

echo "🌐 为 Chrome 配置代理访问 Apple TV+"
echo "================================"
echo ""

# 方式1: 使用启动参数（临时方案）
echo "方式1️⃣: 用代理模式启动Chrome（推荐快速测试）"
echo "---"
echo "运行以下命令启动Chrome:"
echo ""
echo "killall 'Google Chrome' 2>/dev/null"
echo "/Applications/Google\\ Chrome.app/Contents/MacOS/Google\\ Chrome --proxy-server=\"socks5://127.0.0.1:4781\" > /dev/null 2>&1 &"
echo ""
read -p "是否现在启动Chrome? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    killall "Google Chrome" 2>/dev/null
    sleep 1
    /Applications/Google\ Chrome.app/Contents/MacOS/Google\ Chrome --proxy-server="socks5://127.0.0.1:4781" > /dev/null 2>&1 &
    echo "✅ Chrome已启动（使用代理模式）"
    echo "📺 现在可以访问: https://tv.apple.com/tw"
    exit 0
fi

echo ""
echo "方式2️⃣: 安装 SwitchyOmega 扩展（永久方案）"
echo "---"
echo "1. 访问 Chrome Web Store:"
echo "   https://chrome.google.com/webstore/detail/padekgcemlokbadohgkifijomclgjgif"
echo ""
echo "2. 点击 '添加至Chrome'"
echo ""
echo "3. 安装后配置:"
echo "   - 新建情景模式 → 代理服务器"
echo "   - 代理协议: SOCKS5"
echo "   - 代理服务器: 127.0.0.1"
echo "   - 代理端口: 4781"
echo ""
echo "4. 自动切换规则:"
echo "   - 条件类型: 域名通配符"
echo "   - 条件: *.apple.com"
echo "   - 情景模式: (你刚才创建的代理)"
echo ""

echo ""
echo "方式3️⃣: 使用 PAC 自动代理（推荐）"
echo "---"
echo "已经为你创建了 PAC 文件生成脚本"
echo ""
read -p "是否现在生成 PAC 文件? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    /Users/hongjinzhu/Codex-Playground/create_apple_tv_pac.sh
    echo ""
    echo "下一步:"
    echo "1. 系统设置 → 网络 → 选择网络 → 详细信息"
    echo "2. 代理标签 → 勾选 '自动代理配置'"
    echo "3. URL: file://$HOME/apple_tv.pac"
    echo "4. 重启Chrome"
fi

echo ""
echo "================================"
echo "💡 推荐方案: 方式1 (最简单)"
echo ""
echo "快速命令（复制粘贴）:"
echo "killall 'Google Chrome' && sleep 1 && /Applications/Google\\ Chrome.app/Contents/MacOS/Google\\ Chrome --proxy-server=\"socks5://127.0.0.1:4781\" &"
echo ""
