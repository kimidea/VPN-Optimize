#!/bin/bash

# Apple TV+ VPN配置验证脚本

echo "🔍 Apple TV+ VPN 配置验证"
echo "================================"
echo ""

CONFIG_FILE="/Applications/我们所向往的.app/Contents/Resources/clash-configs/config.yaml"
BACKUP_FILE="${CONFIG_FILE}.backup"

# 检查配置文件是否存在
if [ ! -f "$CONFIG_FILE" ]; then
    echo "❌ 配置文件不存在: $CONFIG_FILE"
    exit 1
fi

echo "✅ 配置文件存在"

# 检查备份是否存在
if [ -f "$BACKUP_FILE" ]; then
    echo "✅ 备份文件存在: $BACKUP_FILE"
else
    echo "⚠️  备份文件不存在"
fi

echo ""
echo "📋 检查关键规则..."
echo "---"

# 检查Apple TV+规则
if grep -q "DOMAIN,tv.apple.com,Proxy" "$CONFIG_FILE"; then
    echo "✅ tv.apple.com 走代理"
else
    echo "❌ tv.apple.com 规则缺失"
fi

if grep -q "DOMAIN-SUFFIX,mzstatic.com,Proxy" "$CONFIG_FILE"; then
    echo "✅ mzstatic.com 走代理"
else
    echo "❌ mzstatic.com 未改为代理"
fi

if grep -q "DOMAIN-SUFFIX,cdn-apple.com,Proxy" "$CONFIG_FILE"; then
    echo "✅ cdn-apple.com 走代理"
else
    echo "❌ cdn-apple.com 未改为代理"
fi

# 检查是否注释了apple.com直连
if grep -q "# - DOMAIN-SUFFIX,apple.com,DIRECT" "$CONFIG_FILE"; then
    echo "✅ apple.com 直连规则已注释"
else
    echo "⚠️  apple.com 直连规则可能未注释"
fi

echo ""
echo "🌐 测试网络连接..."
echo "---"

# 测试是否连接VPN (通过检查代理端口)
if lsof -i :4780 > /dev/null 2>&1 || lsof -i :4781 > /dev/null 2>&1; then
    echo "✅ VPN客户端正在运行"
else
    echo "❌ VPN客户端未运行"
    echo "   请启动 '我们所向往的' 应用"
fi

# 测试DNS解析
echo ""
echo "📡 DNS 解析测试..."
echo "---"
TV_APPLE_IP=$(nslookup tv.apple.com 2>/dev/null | grep -A1 "Name:" | tail -1 | awk '{print $2}')
if [ -n "$TV_APPLE_IP" ]; then
    echo "✅ tv.apple.com 解析成功: $TV_APPLE_IP"
else
    echo "⚠️  tv.apple.com DNS解析失败"
fi

# 测试HTTP连接（仅测试连通性，不判断内容）
echo ""
echo "🔗 HTTP 连接测试..."
echo "---"
if timeout 5 curl -sI https://tv.apple.com > /dev/null 2>&1; then
    echo "✅ tv.apple.com 可访问"
else
    echo "⚠️  tv.apple.com 连接失败或超时"
fi

echo ""
echo "================================"
echo "📝 下一步操作:"
echo "1. 如果VPN未运行，请启动 '我们所向往的' 应用"
echo "2. 确保VPN处于 'Rule'(规则) 模式"
echo "3. 重启VPN客户端使配置生效"
echo "4. 访问测试: https://tv.apple.com/tw"
echo ""
echo "🌍 其他地区测试链接:"
echo "   台湾: https://tv.apple.com/tw"
echo "   香港: https://tv.apple.com/hk"
echo "   美国: https://tv.apple.com/us"
echo "   日本: https://tv.apple.com/jp"
echo ""
echo "📖 详细说明: VPN_APPLE_TV_FIX.md"
