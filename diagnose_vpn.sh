#!/bin/bash

echo "🔍 Apple TV+ VPN 诊断工具"
echo "================================"
echo ""

# 1. 检查VPN运行状态
echo "1️⃣  VPN 运行状态"
echo "---"
if lsof -i :4780 2>/dev/null | grep -q clashr; then
    echo "✅ VPN客户端正在运行 (clashr-darwin)"
    VPN_RUNNING=1
else
    echo "❌ VPN客户端未运行"
    VPN_RUNNING=0
fi
echo ""

# 2. 检查代理配置
echo "2️⃣  系统代理设置"
echo "---"
scutil --proxy | grep -E "(HTTPEnable|HTTPSEnable|SOCKSEnable|HTTPProxy|HTTPSProxy|SOCKSProxy|HTTPPort|HTTPSPort|SOCKSPort)" | while read line; do
    echo "   $line"
done
echo ""

# 3. 测试直连访问（不走代理）
echo "3️⃣  直连测试（不走代理）"
echo "---"
DIRECT_RESULT=$(curl -s -m 5 -o /dev/null -w "%{http_code}" --noproxy "*" https://tv.apple.com/tw 2>/dev/null)
if [ "$DIRECT_RESULT" = "200" ]; then
    echo "⚠️  直连可以访问 (HTTP $DIRECT_RESULT)"
    echo "   问题: 浏览器可能没有使用代理"
elif [ "$DIRECT_RESULT" = "404" ]; then
    echo "🔒 直连返回 404 (区域限制)"
    echo "   正常: 需要通过代理访问"
else
    echo "❌ 直连失败 (HTTP $DIRECT_RESULT)"
fi
echo ""

# 4. 测试代理访问
echo "4️⃣  通过代理测试"
echo "---"
if [ "$VPN_RUNNING" = "1" ]; then
    # 测试 HTTP 代理
    HTTP_PROXY_RESULT=$(curl -s -m 5 -o /dev/null -w "%{http_code}" -x http://127.0.0.1:4780 https://tv.apple.com/tw 2>/dev/null)
    echo "   HTTP代理 (127.0.0.1:4780): HTTP $HTTP_PROXY_RESULT"

    # 测试 SOCKS5 代理
    SOCKS_PROXY_RESULT=$(curl -s -m 5 -o /dev/null -w "%{http_code}" -x socks5://127.0.0.1:4781 https://tv.apple.com/tw 2>/dev/null)
    echo "   SOCKS5代理 (127.0.0.1:4781): HTTP $SOCKS_PROXY_RESULT"

    if [ "$HTTP_PROXY_RESULT" = "200" ] || [ "$SOCKS_PROXY_RESULT" = "200" ]; then
        echo ""
        echo "✅ 代理可以访问 Apple TV+"
        echo "   问题: 浏览器没有正确配置使用代理"
    else
        echo ""
        echo "❌ 代理也无法访问"
        echo "   可能原因: VPN模式不正确或代理服务器问题"
    fi
else
    echo "⏭️  跳过 (VPN未运行)"
fi
echo ""

# 5. 检查 Clash API
echo "5️⃣  检查 Clash 配置"
echo "---"
if [ "$VPN_RUNNING" = "1" ]; then
    CLASH_MODE=$(curl -s http://127.0.0.1:4788/configs 2>/dev/null | grep -o '"mode":"[^"]*"' | cut -d'"' -f4)
    if [ -n "$CLASH_MODE" ]; then
        echo "   当前模式: $CLASH_MODE"
        if [ "$CLASH_MODE" = "Rule" ]; then
            echo "   ✅ 已启用规则模式"
        elif [ "$CLASH_MODE" = "Global" ]; then
            echo "   ⚠️  全局模式 - 所有流量走代理"
        elif [ "$CLASH_MODE" = "Direct" ]; then
            echo "   ❌ 直连模式 - 所有流量不走代理（这是问题所在！）"
        fi
    else
        echo "   ⚠️  无法获取Clash配置（API可能需要密码）"
    fi
else
    echo "⏭️  跳过 (VPN未运行)"
fi
echo ""

# 6. DNS解析测试
echo "6️⃣  DNS 解析测试"
echo "---"
TV_APPLE_IP=$(nslookup tv.apple.com 2>/dev/null | grep -A1 "Name:" | tail -1 | awk '{print $2}')
if [ -n "$TV_APPLE_IP" ]; then
    echo "   tv.apple.com → $TV_APPLE_IP"
else
    echo "   ❌ DNS解析失败"
fi
echo ""

# 7. 浏览器代理设置检查
echo "7️⃣  浏览器代理建议"
echo "---"
echo "Chrome 需要使用以下方式之一:"
echo ""
echo "方式1: SwitchyOmega 扩展"
echo "   1. 安装 SwitchyOmega 扩展"
echo "   2. 新建情景模式 → 代理服务器"
echo "   3. 协议: HTTP  服务器: 127.0.0.1  端口: 4780"
echo "   4. 或使用 SOCKS5  服务器: 127.0.0.1  端口: 4781"
echo ""
echo "方式2: Chrome 启动参数"
echo "   用命令启动Chrome:"
echo "   /Applications/Google\\ Chrome.app/Contents/MacOS/Google\\ Chrome \\"
echo "     --proxy-server=\"http://127.0.0.1:4780\""
echo ""
echo "方式3: 系统代理（影响所有应用）"
echo "   系统设置 → 网络 → 代理 → 网页代理(HTTP)"
echo "   服务器: 127.0.0.1  端口: 4780"
echo ""

# 总结
echo "================================"
echo "📊 诊断总结"
echo "================================"
echo ""

if [ "$VPN_RUNNING" = "0" ]; then
    echo "❌ 主要问题: VPN客户端未运行"
    echo "解决方案: 启动 '我们所向往的' 应用"
elif [ "$CLASH_MODE" = "Direct" ]; then
    echo "❌ 主要问题: VPN处于直连模式"
    echo "解决方案: 在VPN客户端中切换到 '规则模式' (Rule Mode)"
elif [ "$HTTP_PROXY_RESULT" = "200" ] || [ "$SOCKS_PROXY_RESULT" = "200" ]; then
    echo "⚠️  主要问题: Chrome浏览器未使用代理"
    echo "解决方案: "
    echo "  1. 安装 SwitchyOmega 扩展配置代理"
    echo "  2. 或使用系统代理设置"
    echo ""
    echo "快速测试: 在终端运行"
    echo "  curl -x http://127.0.0.1:4780 https://tv.apple.com/tw"
else
    echo "❌ 复杂问题: 代理无法访问Apple TV+"
    echo "可能原因:"
    echo "  1. VPN服务器不支持访问Apple TV+"
    echo "  2. 需要切换到其他VPN服务器节点"
    echo "  3. Clash规则未正确加载"
fi
echo ""

# VPN客户端位置提示
echo "💡 VPN客户端位置:"
echo "   /Applications/我们所向往的.app"
echo ""
echo "🔧 如何切换到规则模式:"
echo "   1. 点击菜单栏的VPN图标"
echo "   2. 查找 '模式' 或 'Mode' 选项"
echo "   3. 选择 '规则' 或 'Rule'"
echo "   (目前显示: $CLASH_MODE)"
echo ""
