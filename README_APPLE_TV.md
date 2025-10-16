# 🎬 Apple TV+ VPN 访问配置完成

## ✅ 已完成的工作

### 1. Clash配置文件修改
- **文件位置**: `/Applications/我们所向往的.app/Contents/Resources/clash-configs/config.yaml`
- **备份位置**: `/Applications/我们所向往的.app/Contents/Resources/clash-configs/config.yaml.backup`

### 2. 主要修改内容

#### ✨ 新增规则（优先级最高）
```yaml
# Apple TV+ 专用规则 - 在Rule:最前面
- DOMAIN,tv.apple.com,Proxy
- DOMAIN-SUFFIX,tv.apple.com,Proxy
- DOMAIN,hls.itunes.apple.com,Proxy
- DOMAIN,play-edge.itunes.apple.com,Proxy
- DOMAIN,uts-api.itunes.apple.com,Proxy
- DOMAIN-KEYWORD,apple.com.edgekey.net,Proxy
- DOMAIN-KEYWORD,apple.com.edgesuite.net,Proxy
- DOMAIN-KEYWORD,appletv,Proxy
- DOMAIN-KEYWORD,tv.apple,Proxy
```

#### 🔧 修改的规则
- `mzstatic.com`: DIRECT → **Proxy**
- `cdn-apple.com`: DIRECT → **Proxy**
- `akamaized.net`: DIRECT → **Proxy**
- `apple.com`: 注释掉DIRECT规则

---

## 🚀 快速开始

### 方式一: 网页访问（最简单）

1. **启动VPN**
   - 打开"我们所向往的"应用
   - 连接VPN
   - 确保模式为 **Rule(规则模式)**

2. **访问Apple TV+**
   - 🇹🇼 台湾: https://tv.apple.com/tw
   - 🇭🇰 香港: https://tv.apple.com/hk
   - 🇺🇸 美国: https://tv.apple.com/us
   - 🇯🇵 日本: https://tv.apple.com/jp

3. **重要**: 如果VPN刚启动，需要**完全退出并重启VPN客户端**使新配置生效

### 方式二: macOS TV应用（需要额外配置）

1. **生成PAC文件**
   ```bash
   cd ~/Codex-Playground
   ./create_apple_tv_pac.sh
   ```

2. **配置系统代理**
   - 系统设置 → 网络 → 选择网络 → 详细信息 → 代理
   - ☑️ 勾选 "自动代理配置"
   - URL: `file:///Users/你的用户名/apple_tv.pac`
   - 点击"好"

3. **打开TV应用测试**

---

## 📂 相关文件

工作区中已创建以下文件：

### 📄 文档
1. **VPN_APPLE_TV_FIX.md** - 完整的问题分析和解决方案文档
2. **MACOS_TV_APP_SETUP.md** - macOS TV应用详细配置指南
3. **README_APPLE_TV.md** - 本文件（快速开始）

### 🔧 工具脚本
1. **verify_apple_tv_config.sh** - 配置验证脚本
   ```bash
   ./verify_apple_tv_config.sh
   ```
   检查Clash配置是否正确

2. **create_apple_tv_pac.sh** - PAC文件生成脚本
   ```bash
   ./create_apple_tv_pac.sh
   ```
   为macOS TV应用创建自动代理配置

---

## 🔍 验证配置

运行验证脚本：
```bash
cd ~/Codex-Playground
./verify_apple_tv_config.sh
```

应该看到：
```
✅ tv.apple.com 走代理
✅ mzstatic.com 走代理
✅ cdn-apple.com 走代理
✅ apple.com 直连规则已注释
```

---

## 🌍 支持的地区

配置完成后，可以通过切换VPN服务器访问不同地区的Apple TV+内容：

| 地区 | 链接 | 说明 |
|------|------|------|
| 🇹🇼 台湾 | https://tv.apple.com/tw | 繁体中文内容 |
| 🇭🇰 香港 | https://tv.apple.com/hk | 繁体中文内容 |
| 🇺🇸 美国 | https://tv.apple.com/us | 内容最丰富 |
| 🇯🇵 日本 | https://tv.apple.com/jp | 日语内容 |
| 🇰🇷 韩国 | https://tv.apple.com/kr | 韩语内容 |
| 🇬🇧 英国 | https://tv.apple.com/gb | 英语内容 |
| 🇦🇺 澳洲 | https://tv.apple.com/au | 英语内容 |

**注意**: 需要将VPN服务器切换到对应地区

---

## 🐛 常见问题

### ❓ 修改配置后仍无法访问？

**解决步骤：**
1. ✅ 确认VPN已连接
2. ✅ **完全退出并重启VPN客户端**（重要！）
3. ✅ 清除浏览器缓存
4. ✅ 运行验证脚本检查配置

### ❓ 视频加载慢？

**可能原因：**
- 视频流量通过代理服务器，速度取决于代理带宽

**优化建议：**
- 切换到更快的代理线路
- 降低视频播放质量

### ❓ 其他Apple服务受影响？

**不会！**
- ✅ iCloud正常直连
- ✅ App Store正常直连
- ✅ 只有Apple TV+相关域名走代理

### ❓ macOS TV应用无法访问？

需要额外配置系统代理：
```bash
./create_apple_tv_pac.sh
```
然后按提示在系统设置中配置PAC文件。

---

## 🔄 恢复原配置

如果需要还原到修改前的配置：

```bash
cp "/Applications/我们所向往的.app/Contents/Resources/clash-configs/config.yaml.backup" \
   "/Applications/我们所向往的.app/Contents/Resources/clash-configs/config.yaml"
```

然后重启VPN客户端。

---

## 📚 技术原理

### Clash规则匹配机制

Clash按**从上到下**的顺序匹配规则，**第一条匹配的规则生效**。

**之前的问题:**
```yaml
# Apple 通用规则在前面
- DOMAIN-SUFFIX,apple.com,DIRECT        # ← tv.apple.com 在这里匹配，直连
...
- DOMAIN,tv.apple.com,Proxy             # ← 永远不会执行
```

**修改后:**
```yaml
# Apple TV+ 专用规则放最前面
- DOMAIN,tv.apple.com,Proxy             # ← 优先匹配，走代理 ✅
...
# - DOMAIN-SUFFIX,apple.com,DIRECT      # ← 已注释，不会影响
```

### Apple TV+涉及的域名

| 域名 | 用途 |
|------|------|
| tv.apple.com | 网页端主域名 |
| hls.itunes.apple.com | HLS视频流服务器 |
| play-edge.itunes.apple.com | 播放边缘节点 |
| uts-api.itunes.apple.com | 用户追踪API |
| mzstatic.com | 静态资源CDN |
| cdn-apple.com | 内容分发网络 |
| akamaized.net | Akamai CDN |
| edgekey.net / edgesuite.net | Akamai边缘网络 |

---

## 🎯 推荐使用流程

### 🌐 网页观看（推荐）
1. 启动"我们所向往的"VPN
2. 选择目标地区的服务器（如台湾）
3. 直接访问 https://tv.apple.com/tw
4. 登录Apple ID开始观看

### 📱 TV应用观看
1. 启动VPN
2. 配置系统PAC代理（仅首次需要）
3. 打开TV应用
4. 享受原生应用体验

---

## 📞 需要帮助？

### 查看文档
- 详细说明: `VPN_APPLE_TV_FIX.md`
- TV应用配置: `MACOS_TV_APP_SETUP.md`

### 运行诊断
```bash
# 验证Clash配置
./verify_apple_tv_config.sh

# 检查VPN状态
lsof -i :4781

# 测试DNS
nslookup tv.apple.com

# 测试连接
curl -I https://tv.apple.com/tw
```

---

## ✨ 更新日志

**2025-10-16**
- ✅ 创建Apple TV+专用规则
- ✅ 修改CDN域名路由
- ✅ 注释冲突的直连规则
- ✅ 创建配置文件备份
- ✅ 生成验证和配置脚本
- ✅ 编写完整文档

---

**🎉 配置完成！祝您观影愉快！**

如有问题，请查看 `VPN_APPLE_TV_FIX.md` 获取详细的故障排除指南。
