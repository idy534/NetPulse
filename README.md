# NetPulse ⚡

极简 iOS 实时网速监控工具。深黑底 + 荧光绿/青色 HUD 风格。

## ✨ 功能

- 🔥 **实时网速监控** — 每秒刷新上传/下载速度
- 📱 **桌面小组件** — 支持小/中/大尺寸，锁屏小组件
- 🏝️ **灵动岛** — Dynamic Island 实时显示网速 + 音量条可视化
- 🎨 **极客风格** — 终端 HUD 设计，深黑底 + 荧光色

## 📋 系统要求

- iOS 17.0+
- iPhone（灵动岛需要 iPhone 14 Pro 及以上）

## 🚀 安装

### 方式一：GitHub Actions 编译（推荐）

1. Fork 本仓库到你的 GitHub
2. Actions 会自动编译，完成后在 **Artifacts** 下载 IPA
3. 使用 [AltStore](https://altstore.io/) 或 [Sideloadly](https://sideloadly.io/) 安装到 iPhone

### 方式二：Xcode 编译（需要 Mac）

```bash
# 克隆仓库
git clone https://github.com/your-username/NetPulse.git
cd NetPulse

# 安装 xcodegen（如果没有）
brew install xcodegen

# 生成 Xcode 项目
xcodegen generate

# 打开项目
open NetPulse.xcodeproj
```

在 Xcode 中：
1. 选择你的 iPhone 作为目标设备
2. 在 Signing & Capabilities 选择你的开发者 Team
3. 修改 Bundle Identifier 为你自己的（如 `com.yourname.netpulse`）
4. 点击 ▶️ 运行

### 方式三：签名 IPA（需要 Apple Developer $99/年）

在 GitHub repo Settings → Secrets 中添加：
- `APPLE_CERTIFICATE_BASE64` — 导出的 .p12 证书（base64）
- `APPLE_CERTIFICATE_PASSWORD` — 证书密码
- `DEVELOPMENT_TEAM` — 你的 Team ID
- `PROVISIONING_PROFILE_BASE64` — Provisioning Profile（base64）

CI 会自动编译签名 IPA。

## 🔧 使用

1. 打开 **NetPulse** app
2. 自动开始监控，显示实时网速
3. 添加小组件：长按主屏幕 → 左上角 `+` → 搜索 "NetPulse"
4. 添加灵动岛：app 运行时自动显示
5. 添加锁屏小组件：长按锁屏 → 自定义 → 添加小组件 → NetPulse

## 🏗 项目结构

```
NetPulse/
├── NetPulse/                    # 主 App
│   ├── Sources/
│   │   ├── NetPulseApp.swift    # App 入口
│   │   ├── MonitorView.swift    # 主界面
│   │   ├── MonitorViewModel.swift # 业务逻辑
│   │   ├── NetworkMonitor.swift # 网络监控核心
│   │   ├── SpeedCalculator.swift # 速度计算
│   │   ├── SharedSpeedData.swift # App Group 共享数据
│   │   └── ActivityManager.swift # Live Activity 管理
│   └── Resources/
├── NetPulseWidget/              # 桌面小组件
│   └── Sources/
│       └── NetPulseWidget.swift
├── NetPulseActivityWidget/      # 灵动岛组件
│   └── Sources/
│       └── NetPulseActivityWidget.swift
├── project.yml                  # xcodegen 配置
└── .github/workflows/build.yml  # CI/CD
```

## 📝 技术细节

- **网速采集**：使用 `getifaddrs()` 读取系统网络接口字节统计，每秒轮询差值计算
- **数据共享**：App Group `UserDefaults` 在主 App 和 Widget 间同步
- **灵动岛**：`ActivityKit` Live Activity，每秒更新状态
- **小组件**：`WidgetKit` Timeline，5秒刷新周期
- **UI**：纯 SwiftUI，`.monospaced` 字体 + 霓虹色系

## 📄 License

MIT
