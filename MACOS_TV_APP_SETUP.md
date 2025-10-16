# macOS TV 应用配置指南

## 让 macOS 原生 TV 应用也能访问 Apple TV+

### 方法1: 系统级SOCKS代理（推荐）

这个方法会让整个系统的网络流量通过代理，包括TV应用。

#### 步骤：

1. **打开系统设置**
   ```
   系统设置 → 网络
   ```

2. **选择当前使用的网络连接**
   - Wi-Fi 或 以太网

3. **点击"详细信息..."或"高级..."**

4. **进入"代理"标签页**

5. **配置SOCKS代理**
   - ☑️ 勾选 **SOCKS代理**
   - SOCKS代理服务器: `127.0.0.1`
   - 端口: `4781`

6. **（可选）设置例外**
   在"绕过代理设置的主机与域名"中添加：
   ```
   *.local
   169.254/16
   localhost
   127.0.0.1
   ```

7. **点击"好"保存设置**

8. **重启 TV 应用**

---

### 方法2: PAC自动代理配置（更灵活）

这个方法可以精确控制哪些流量走代理。

#### 步骤：

1. **创建PAC文件**

   创建文件: `/Users/你的用户名/apple_tv.pac`

   ```javascript
   function FindProxyForURL(url, host) {
       // Apple TV+ 相关域名走SOCKS代理
       if (shExpMatch(host, "*.apple.com") ||
           shExpMatch(host, "tv.apple.com") ||
           shExpMatch(host, "*.itunes.apple.com") ||
           shExpMatch(host, "*.mzstatic.com") ||
           shExpMatch(host, "*.cdn-apple.com") ||
           shExpMatch(host, "*.akamaized.net") ||
           shExpMatch(host, "*.edgekey.net") ||
           shExpMatch(host, "*.edgesuite.net")) {
           return "SOCKS5 127.0.0.1:4781";
       }

       // 其他流量直连
       return "DIRECT";
   }
   ```

2. **配置系统使用PAC文件**
   - 系统设置 → 网络 → 选择网络 → 详细信息 → 代理
   - ☑️ 勾选 **自动代理配置**
   - URL: `file:///Users/你的用户名/apple_tv.pac`
   - 点击"好"保存

3. **重启 TV 应用**

---

### 方法3: 使用proxychains-ng（开发者方法）

通过命令行强制TV应用使用代理。

#### 安装：

```bash
brew install proxychains-ng
```

#### 配置：

编辑 `/opt/homebrew/etc/proxychains.conf`:

```ini
[ProxyList]
socks5 127.0.0.1 4781
```

#### 运行TV应用：

```bash
proxychains4 /System/Applications/TV.app/Contents/MacOS/TV
```

---

## 验证配置

### 1. 检查代理设置

打开终端，运行：

```bash
scutil --proxy
```

应该看到SOCKS代理配置。

### 2. 测试网络连通性

```bash
# 测试通过代理访问
curl -x socks5://127.0.0.1:4781 https://tv.apple.com/tw
```

### 3. 打开TV应用测试

- 打开 macOS 的 **TV** 应用
- 尝试浏览 Apple TV+ 内容
- 检查是否能播放视频

---

## 故障排除

### 问题1: TV应用仍然无法访问

**可能原因:**
- VPN客户端未运行
- 代理配置错误
- DNS缓存问题

**解决方案:**

```bash
# 1. 确认VPN运行
lsof -i :4781

# 2. 清除DNS缓存
sudo dscacheutil -flushcache
sudo killall -HUP mDNSResponder

# 3. 重启TV应用
killall TV
open -a TV
```

### 问题2: 视频加载慢或卡顿

**原因:**
- 视频流量通过代理，速度取决于代理服务器带宽

**解决方案:**
- 选择更快的代理线路
- 降低视频质量
- 考虑使用方法2的PAC配置，只让关键域名走代理

### 问题3: 其他网络功能受影响

**如果使用方法1（系统级SOCKS代理）:**

所有网络流量都会通过代理，可能导致：
- 国内网站访问变慢
- 某些应用无法连接

**解决方案:**
- 切换到方法2（PAC自动代理），更精确控制
- 或在不使用Apple TV+时临时关闭代理

---

## Clash客户端配置补充

如果"我们所向往的"客户端支持，可以设置系统代理：

### 启用系统代理

1. 打开"我们所向往的"应用
2. 查找"设置系统代理"或"Set as System Proxy"选项
3. 启用该选项
4. 确保模式设置为"规则模式"(Rule Mode)

这样TV应用会自动使用Clash的代理。

---

## 推荐配置

### 日常使用（推荐方法2 - PAC）

**优点:**
- ✅ 只有Apple TV+相关流量走代理
- ✅ 其他流量正常直连
- ✅ 不影响其他应用
- ✅ 性能最优

**缺点:**
- ⚠️ 需要手动创建PAC文件
- ⚠️ 配置稍复杂

### 临时使用（方法1 - 系统SOCKS代理）

**适合场景:**
- 临时观看Apple TV+
- 不想配置复杂规则
- 愿意所有流量走代理

**使用流程:**
1. 连接VPN
2. 开启系统SOCKS代理
3. 使用TV应用
4. 使用完毕后关闭代理

---

## 配置模板

### PAC文件模板 (保存为 ~/apple_tv.pac)

```javascript
function FindProxyForURL(url, host) {
    // Apple TV+ 核心域名
    var apple_tv_domains = [
        "tv.apple.com",
        "hls.itunes.apple.com",
        "play-edge.itunes.apple.com",
        "uts-api.itunes.apple.com"
    ];

    // 检查完整域名匹配
    for (var i = 0; i < apple_tv_domains.length; i++) {
        if (host == apple_tv_domains[i]) {
            return "SOCKS5 127.0.0.1:4781; DIRECT";
        }
    }

    // CDN域名模糊匹配
    if (shExpMatch(host, "*.mzstatic.com") ||
        shExpMatch(host, "*.cdn-apple.com") ||
        shExpMatch(host, "*.akamaized.net") ||
        dnsDomainIs(host, ".edgekey.net") ||
        dnsDomainIs(host, ".edgesuite.net")) {
        // Apple TV+相关CDN
        return "SOCKS5 127.0.0.1:4781; DIRECT";
    }

    // iCloud和其他Apple服务直连
    if (shExpMatch(host, "*.icloud.com") ||
        shExpMatch(host, "*.icloud-content.com")) {
        return "DIRECT";
    }

    // 默认直连
    return "DIRECT";
}
```

### 快速设置脚本

保存为 `setup_apple_tv_proxy.sh`:

```bash
#!/bin/bash

PAC_FILE="$HOME/apple_tv.pac"
USER_NAME=$(whoami)

# 创建PAC文件
cat > "$PAC_FILE" << 'EOF'
function FindProxyForURL(url, host) {
    if (shExpMatch(host, "*.apple.com") ||
        shExpMatch(host, "tv.apple.com") ||
        shExpMatch(host, "*.itunes.apple.com") ||
        shExpMatch(host, "*.mzstatic.com") ||
        shExpMatch(host, "*.cdn-apple.com") ||
        shExpMatch(host, "*.akamaized.net")) {
        return "SOCKS5 127.0.0.1:4781";
    }
    return "DIRECT";
}
EOF

echo "✅ PAC文件已创建: $PAC_FILE"
echo ""
echo "📝 下一步："
echo "1. 打开: 系统设置 → 网络"
echo "2. 选择你的网络连接 → 详细信息 → 代理"
echo "3. 勾选 '自动代理配置'"
echo "4. 输入URL: file://$PAC_FILE"
echo "5. 点击'好'保存"
echo ""
echo "🎬 然后打开TV应用测试"
```

运行：
```bash
chmod +x setup_apple_tv_proxy.sh
./setup_apple_tv_proxy.sh
```

---

## 注意事项

1. **VPN必须保持运行** - TV应用依赖VPN的SOCKS代理
2. **重启后需要重新连接VPN** - 代理配置会保留，但VPN需要手动启动
3. **不同网络环境** - 如果切换Wi-Fi，可能需要重新配置代理
4. **性能考虑** - 视频流量走代理会消耗更多带宽和CPU

---

## 相关文件

- Clash配置: `/Applications/我们所向往的.app/Contents/Resources/clash-configs/config.yaml`
- PAC文件: `~/apple_tv.pac`
- 系统代理配置: `系统设置 → 网络 → 代理`

---

**最后提醒:** 如果只是偶尔使用Apple TV+，推荐使用网页版 (https://tv.apple.com) 配合浏览器代理插件，无需配置系统级代理。
