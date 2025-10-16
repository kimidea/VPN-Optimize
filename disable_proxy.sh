#!/bin/bash

echo "🔧 关闭 macOS 系统代理"
echo "================================"
echo ""

# 获取当前活动的网络服务
NETWORK_SERVICE=$(networksetup -listallnetworkservices | grep -v "*" | head -1)

echo "检测到网络服务: $NETWORK_SERVICE"
echo ""

# 关闭SOCKS代理
echo "正在关闭SOCKS代理..."
networksetup -setsocksfirewallproxystate "$NETWORK_SERVICE" off

echo "✅ 系统代理已关闭"
echo ""
