#!/bin/bash

echo "🔧 自动配置 macOS 系统代理"
echo "================================"
echo ""

# 获取当前活动的网络服务
NETWORK_SERVICE=$(networksetup -listallnetworkservices | grep -v "*" | head -1)

echo "检测到网络服务: $NETWORK_SERVICE"
echo ""

# 配置SOCKS代理
echo "正在配置SOCKS代理..."
networksetup -setsocksfirewallproxy "$NETWORK_SERVICE" 127.0.0.1 4781
networksetup -setsocksfirewallproxystate "$NETWORK_SERVICE" on

echo "✅ 系统代理已配置"
echo ""

# 验证配置
echo "验证配置..."
networksetup -getsocksfirewallproxy "$NETWORK_SERVICE"

echo ""
echo "================================"
echo "✅ 配置完成！"
echo ""
echo "📝 下一步："
echo "1. 重启Chrome浏览器（如果已打开）"
echo "2. 访问: https://tv.apple.com/tw"
echo ""
echo "⚠️  如果要关闭代理："
echo "   运行: ~/Codex-Playground/disable_proxy.sh"
echo ""
