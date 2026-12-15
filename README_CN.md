# DayDots

原生 macOS 桌面习惯打卡与每日待办小组件，使用 SwiftUI、WidgetKit 和 App Intents 开发。

支持最多五项自定义习惯、六种颜色、按周浏览打卡记录、桌面直接完成待办及手动顺延未完成任务。数据通过 App Group 中的 JSON 文件共享，不使用云服务。

## 安装

1. 使用 macOS 14+ 和兼容的 Xcode 打开 `DayDots.xcodeproj`。
2. 两个 target 选择相同的签名 Team，必要时修改 Bundle ID（扩展 ID 必须以主 App ID 加点开头）。
3. 在两个 target 配置相同的合法 App Group，并在 `Shared/Store.swift`、两个 entitlements 文件和 `project.yml` 中将 `YOUR_TEAM_ID.com.example.DayDots` 替换为实际组标识。免费团队的权限可能不同。
4. 选择 DayDots 和 My Mac，按 Command-R。右键桌面进入 Edit Widgets，添加 Weekly Habits 和 Today's Tasks。
5. 可将编译好的 App 复制到 Applications 独立运行。

系统控制 Widget 刷新；同时写入存在覆盖风险，读取失败可能回退到默认状态。建议备份重要数据。原始版本已在作者电脑测试，公开清理版尚未在 macOS 重新编译。不提供签名安装包。
