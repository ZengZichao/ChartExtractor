# App Store Connect 文案模板（简体中文 zh-Hans）

> 字符数限制：名称 ≤30；副标题 ≤30；关键词 ≤100；推广文本 ≤170；描述 ≤4000。
> 以下各字段可直接复制到 App Store Connect。

## 名称（Name）

```
图表数据提取器
```

备选（英文主名）：`ChartExtractor`

## 副标题（Subtitle）

```
离线图表数据提取与数字化
```

## 关键词（Keywords，逗号分隔，≤100 字符）

```
图表,数据提取,数字化,曲线,散点,坐标标定,科研,论文,PDF,CSV,Excel,离线
```

## 推广文本（Promotional Text，≤170 字符）

```
完全离线的图表数据提取工具：从论文图片或 PDF 中高效、可复现地提取曲线与散点数据，支持线性/对数坐标标定、批量处理与 xlsx/CSV/JSON 导出。所有处理在本机完成，数据不出本机。
```

## 描述（Description）

```
ChartExtractor（图表数据提取器）是一款纯本地离线运行的图表数据提取工具，面向科研工作者、学生与数据分析人员，帮助你从论文图表（位图图片或 PDF）中高效、可复现地提取数值数据。

主要功能
• 多格式导入：支持常见图片格式与多页 PDF；支持拖拽打开与 Cmd+V 粘贴截图。
• 坐标标定：点击 4 个已知坐标点即可完成标定，支持线性 / 对数（含负对数）坐标，可记录轴名称与单位。
• 曲线与散点追踪：基于颜色分割自动追踪曲线、检测散点，支持多曲线分离提取、X/Y 步长、平滑插值、直径过滤等参数。
• 手动取点与校正：左键加点、右键删点或编辑，数据表格中可直接修改数值，支持撤销 / 重做。
• 网格辅助：自动检测图表网格线，辅助判断数据点位置。
• 批量处理：选择文件夹后自动逐张导入图片，按当前标定参数提取并导出 CSV。
• 工程管理：工程保存 / 打开（.prj）、自动保存与崩溃恢复、最近文件、多标签页。
• 数据导出：支持 xlsx / CSV / JSON；可选表头、元信息注释行与 GBK 编码。
• 中英双语界面与明暗主题：一键切换，跟随系统或手动切换。

隐私与离线
• 全部图像解析、数据提取与导出均在本机完成，无任何网络请求。
• 无账号、无广告、无使用统计、无第三方追踪，不收集任何个人数据。
• 你的图表与提取结果始终留在本机。

系统要求
macOS 10.15 或更高版本，同时支持 Apple Silicon 与 Intel 芯片。
```

## 更新说明（What's New）

```
首个 Mac App Store 版本。
• 纯本地离线的图表数据提取：图片 / PDF 导入、坐标标定、曲线与散点追踪、手动取点、批量处理
• 工程保存与自动恢复、xlsx / CSV / JSON 导出
• 中英双语界面、明暗主题
```

## 分类（Category）

- 主要类别：Productivity（效率）
- 次要类别：Education（教育，可选）

## 年龄分级（Age Rating）

- 4+（无暴力、成人、赌博、恐怖等内容）

## 版权（Copyright）

```
© 2026 Zichao Zeng
```

## 支持与政策 URL

- 隐私政策 URL：`https://zengzichao.github.io/ChartExtractor/privacy.html`
- 支持 URL：`https://zengzichao.github.io/ChartExtractor/support.html`
- 营销 URL（可选）：`https://github.com/ZengZichao/ChartExtractor`

## App 隐私（App Privacy）

- 数据收集：选择 **Data Not Collected（数据未收集）**
- 追踪：否
- 第三方 SDK / 分析 / 广告：无

## 出口合规（Export Compliance）

- `ITSAppUsesNonExemptEncryption` 已在 `src-tauri/Info.plist` 中设为 `false`
- App Store Connect 如询问：应用未使用非豁免加密。

## 审核备注（App Review Notes）

```
ChartExtractor 是一款完全离线的图表数据提取工具，无需登录、无内购、无网络功能。

快速验证流程：
1. 启动后选择菜单「文件 → 打开示例工程」，会自动生成一张示例图表并载入已标定的示例数据（无需准备外部文件）。
2. 也可通过「文件 → 导入」选择图片/PDF，或直接拖拽图片到窗口、按 Cmd+V 粘贴截图。
3. 在左侧/右侧面板可查看标定、曲线追踪、散点检测、数据表格与导出功能（xlsx / CSV / JSON）。

隐私说明：应用不收集任何数据、不发起任何网络请求。App Sandbox 中的 network.client 权限仅用于 Tauri/WKWebView 加载本地界面，应用代码不进行网络访问。
支持页面：https://zengzichao.github.io/ChartExtractor/support.html
```

## 截图要求（macOS）

- 尺寸：1280×800 或 1440×900（16:10），推荐 1440×900；1–10 张。
- 建议场景（可用 `docs/appstore/screenshots/` 中的图片）：
  1. 示例工程主界面（标定完成、数据已提取）
  2. 坐标标定交互
  3. 曲线 / 散点自动检测与掩码预览
  4. 数据表格与导出对话框

## 其他

- SKU：`chartextractor-macos`
- Bundle ID：`io.github.zengzichao.chartextractor`
- 版本号：`0.1.0`（后续每次上传需递增）
