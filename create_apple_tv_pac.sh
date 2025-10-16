#!/bin/bash

# Apple TV+ PAC文件快速生成脚本

PAC_FILE="$HOME/apple_tv.pac"

echo "🎬 Apple TV+ PAC 代理配置生成器"
echo "================================"
echo ""

# 创建PAC文件
cat > "$PAC_FILE" << 'EOF'
function FindProxyForURL(url, host) {
    // ============ Apple TV+ 专用代理规则 ============

    // Apple TV+ 核心域名 - 必走代理
    if (host == "tv.apple.com" ||
        dnsDomainIs(host, ".tv.apple.com") ||
        host == "hls.itunes.apple.com" ||
        host == "play-edge.itunes.apple.com" ||
        host == "uts-api.itunes.apple.com" ||
        host == "itunes.apple.com") {
        return "SOCKS5 127.0.0.1:4781; DIRECT";
    }

    // Apple TV+ CDN - 走代理以确保区域检测正确
    if (shExpMatch(host, "*.mzstatic.com") ||
        shExpMatch(host, "*.cdn-apple.com") ||
        shExpMatch(host, "*.akamaized.net") ||
        shExpMatch(host, "*.edgekey.net") ||
        shExpMatch(host, "*.edgesuite.net") ||
        shExpMatch(host, "*apple.com.edgekey.net*") ||
        shExpMatch(host, "*apple.com.edgesuite.net*")) {
        return "SOCKS5 127.0.0.1:4781; DIRECT";
    }

    // iCloud服务 - 直连，不影响正常使用
    if (shExpMatch(host, "*.icloud.com") ||
        shExpMatch(host, "*.icloud-content.com") ||
        shExpMatch(host, "*.me.com")) {
        return "DIRECT";
    }

    // 其他Apple服务 - 直连
    if (shExpMatch(host, "*.apple.com")) {
        return "DIRECT";
    }

    // 所有其他流量 - 直连
    return "DIRECT";
}
EOF

if [ -f "$PAC_FILE" ]; then
    echo "✅ PAC文件已创建成功"
    echo "📁 文件位置: $PAC_FILE"
    echo ""
    echo "📋 文件内容预览:"
    echo "---"
    head -20 "$PAC_FILE"
    echo "..."
    echo "---"
    echo ""
    echo "⚙️  如何配置:"
    echo "1. 打开: 系统设置 → 网络"
    echo "2. 选择当前网络连接(Wi-Fi或以太网)"
    echo "3. 点击 '详细信息...' 或 '高级...'"
    echo "4. 切换到 '代理' 标签页"
    echo "5. ☑️ 勾选 '自动代理配置'"
    echo "6. 输入URL: file://$PAC_FILE"
    echo "7. 点击 '好' 保存"
    echo ""
    echo "🧪 测试PAC文件:"
    echo "   在配置后打开: http://tv.apple.com/tw"
    echo ""
    echo "🔄 如需删除配置:"
    echo "   取消勾选 '自动代理配置'"
    echo "   rm $PAC_FILE"
    echo ""
    echo "💡 提示:"
    echo "   - 确保VPN '我们所向往的' 已启动"
    echo "   - SOCKS端口必须是 4781 (检查config.yaml)"
    echo "   - 配置完成后需重启TV应用或浏览器"
else
    echo "❌ PAC文件创建失败"
    exit 1
fi
