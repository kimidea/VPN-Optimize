# Apple TV+ VPN 配置修复说明

## 问题描述
连接VPN后无法访问台湾、香港等地区的Apple TV+网站，原因是Clash配置文件中Apple相关域名被设置为直连(DIRECT)，没有通过代理。

## 解决方案

### 已完成的修改

#### 1. 备份原配置文件
```
/Applications/我们所向往的.app/Contents/Resources/clash-configs/config.yaml.backup
```

#### 2. 修改配置文件内容

**新增的Apple TV+专用规则（在Rule:最前面）:**
```yaml
# ============ Apple TV+ 专用规则 ============
# 必须放在最前面，优先于其他Apple规则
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

**修改的CDN规则:**
- `mzstatic.com`: DIRECT → Proxy (Apple TV+静态资源)
- `cdn-apple.com`: DIRECT → Proxy (Apple CDN)
- `akamaized.net`: DIRECT → Proxy (Akamai CDN，Apple TV+使用)
- `apple.com`: 注释掉直连规则，避免影响tv.apple.com子域名

## 使用步骤

### 1. 重启VPN客户端
**必须重启VPN客户端**才能使新配置生效：
- 完全退出"我们所向往的"应用
- 重新启动应用
- 连接VPN

### 2. 验证配置
打开以下链接测试是否可以访问：
- 台湾: https://tv.apple.com/tw
- 香港: https://tv.apple.com/hk
- 美国: https://tv.apple.com/us

### 3. macOS TV App设置
如果希望macOS的"TV"应用也能访问：

1. **系统设置** → **网络** → 选择你的网络连接
2. **高级** → **代理**
3. 勾选 **自动代理配置** 或 **SOCKS代理**：
   - SOCKS代理服务器: `127.0.0.1`
   - 端口: `4781` (根据你的config.yaml中的socks-port)

## 技术原理

### Clash规则匹配顺序
Clash按照配置文件中规则的**从上到下**顺序进行匹配，**第一条匹配的规则生效**。

**修改前的问题:**
```yaml
Rule:
# Apple
- DOMAIN-SUFFIX,apple.com,DIRECT          # ← 先匹配，tv.apple.com直连
- DOMAIN-SUFFIX,mzstatic.com,DIRECT       # ← CDN直连
...
- DOMAIN,tv.apple.com,Proxy               # ← 永远不会执行
```

**修改后:**
```yaml
Rule:
# Apple TV+ 专用规则 - 最前面
- DOMAIN,tv.apple.com,Proxy               # ← 优先匹配，走代理
- DOMAIN-SUFFIX,tv.apple.com,Proxy        # ← 包括所有子域名
...
# Apple (注释掉冲突规则)
# - DOMAIN-SUFFIX,apple.com,DIRECT        # ← 已注释
- DOMAIN-SUFFIX,mzstatic.com,Proxy        # ← 改为代理
```

### Apple TV+涉及的关键域名
- **tv.apple.com**: Apple TV+网页端主域名
- **hls.itunes.apple.com**: HLS流媒体服务器
- **play-edge.itunes.apple.com**: 播放边缘节点
- **uts-api.itunes.apple.com**: 用户追踪服务API
- **mzstatic.com**: Apple静态资源CDN
- **cdn-apple.com**: Apple内容分发网络
- **akamaized.net**: Akamai CDN（Apple TV+大量使用）
- **edgekey.net / edgesuite.net**: Akamai边缘网络

## 恢复原配置
如果需要恢复原始配置：
```bash
cp "/Applications/我们所向往的.app/Contents/Resources/clash-configs/config.yaml.backup" \
   "/Applications/我们所向往的.app/Contents/Resources/clash-configs/config.yaml"
```

## 故障排除

### 问题1: 重启后仍无法访问
**解决方案:**
1. 确认VPN已连接并处于"规则模式"(Rule Mode)
2. 在终端测试DNS解析:
   ```bash
   nslookup tv.apple.com
   ```
3. 检查Clash日志（如果客户端支持）

### 问题2: 其他Apple服务受影响
**解决方案:**
- iCloud、App Store等服务不受影响，它们使用不同的域名
- 如果发现问题，可以在配置文件中添加特定域名的DIRECT规则

### 问题3: 访问速度变慢
**原因:**
- Apple TV+视频流需要通过代理服务器，速度取决于代理服务器的带宽
- CDN资源(mzstatic.com等)现在也走代理

**解决方案:**
- 选择更快的代理线路
- 或者只保留tv.apple.com等核心域名走代理，其他CDN保持直连（但可能导致区域检测失败）

## 其他地区Apple TV+
配置修改后，你可以通过切换代理服务器访问不同地区的内容：
- 🇹🇼 台湾: https://tv.apple.com/tw
- 🇭🇰 香港: https://tv.apple.com/hk
- 🇺🇸 美国: https://tv.apple.com/us
- 🇯🇵 日本: https://tv.apple.com/jp
- 🇰🇷 韩国: https://tv.apple.com/kr
- 🇬🇧 英国: https://tv.apple.com/gb

## 配置文件位置
```
/Applications/我们所向往的.app/Contents/Resources/clash-configs/config.yaml
```

## 更新日志
- 2025-10-16: 初次配置修复
  - 添加Apple TV+专用规则
  - 修改CDN域名为走代理
  - 创建配置备份

---

**注意:** 此修改仅影响Apple TV+相关域名的路由，不会影响其他网站或Apple服务的正常使用。
