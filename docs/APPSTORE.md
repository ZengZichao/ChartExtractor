# ChartExtractor Mac App Store 上架指南

本文档覆盖 ChartExtractor 上架 Mac App Store 所需的全部改动、构建流程、审核物料与检查清单。

## 0. 已完成的准备（仓库内）

| 项目                     | 位置                                                                                         | 说明                                                                                                                  |
| ------------------------ | -------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------- |
| Bundle ID                | `src-tauri/tauri.conf.json`                                                                  | 已改为 `io.github.zengzichao.chartextractor`（唯一反向域名，App Store Connect 上传后不可改）                          |
| App Sandbox entitlements | `src-tauri/Entitlements.plist`                                                               | `app-sandbox`、`files.user-selected.read-write`、`files.bookmarks.app-scope`、`network.client`、App ID/Team ID 占位符 |
| App Store 构建配置       | `src-tauri/tauri.appstore.conf.json`                                                         | 引用 entitlements 与 `embedded.provisionprofile`                                                                      |
| 出口合规                 | `src-tauri/Info.plist`                                                                       | `ITSAppUsesNonExemptEncryption = false`                                                                               |
| 沙盒写入兼容             | `src-tauri/src/commands.rs`                                                                  | 沙盒下临时文件写入容器临时目录后写回；备份存到容器 `backups/`                                                         |
| 最近文件恢复授权         | `src-tauri/src/bookmarks.rs`、`commands.rs`、`src/App.tsx`、`src/services/projectService.ts` | 使用 security-scoped bookmark，重启后仍可打开最近文件                                                                 |
| 旧数据迁移               | `src-tauri/src/main.rs`                                                                      | 从 `com.chartextractor` 配置目录迁移 `recentFiles.json` 与 `autosave.prj`                                             |
| App Store 构建脚本       | `scripts/appstore-build.sh`                                                                  | `--sandbox-test` 本地沙盒验证；`--pkg` 生成 Universal 签名 `.pkg`                                                     |
| CI 工作流                | `.github/workflows/appstore.yml`                                                             | 手动触发构建 `.pkg`，并可选上传 App Store Connect                                                                     |
| GPL 分发例外             | `LICENSE-APPSTORE-EXCEPTION`                                                                 | 依据 GPLv3 §7 允许 App Store 分发；`CONTRIBUTING.md` 已同步补充贡献授权                                               |
| 隐私政策 / 支持页        | `public/privacy.html`、`public/support.html`                                                 | 随 GitHub Pages 发布，用作 App Store 必填 URL                                                                         |
| 上架文案                 | `docs/appstore/metadata.zh-Hans.md`、`docs/appstore/metadata.en-US.md`                       | 名称、副标题、关键词、描述、审核备注等                                                                                |
| 中国区备案说明           | `docs/appstore/CHINA-FILING.md`                                                              | App 备案与合规声明指引                                                                                                |

> 隐私政策与支持页 URL（GitHub Pages 部署后）：
>
> - 隐私政策：`https://zengzichao.github.io/ChartExtractor/privacy.html`
> - 支持：`https://zengzichao.github.io/ChartExtractor/support.html`
> - 项目主页：`https://github.com/ZengZichao/ChartExtractor`

## 1. 前置条件（需要你本人完成）

1. **加入 Apple Developer Program**（$99/年）。
2. **注册 App ID**：在 Developer → Identifiers 创建 App ID，Bundle ID 填
   `io.github.zengzichao.chartextractor`（与 `tauri.conf.json` 完全一致）。
3. **创建证书**（Keychain 导出 `.p12`）：
   - `Apple Distribution`（或旧称 Mac App Distribution）：用于签名 `.app`；
   - `Mac Installer Distribution`：用于签名 `.pkg`。
4. **创建 Provisioning Profile**：Profiles → 新建 **Mac App Store Connect** 类型 profile，
   绑定上面的 App ID 和 Apple Distribution 证书，下载后保存为
   `src-tauri/ChartExtractor.provisionprofile`（已在 `.gitignore` 中忽略）。
5. **App Store Connect 创建 App**：Bundle ID 选择 `io.github.zengzichao.chartextractor`，
   SKU 建议 `chartextractor-macos`，主语言简体中文（或英文，按需）。
6. **确认隐私政策/支持页已发布**：推送 `main` 触发 `.github/workflows/deploy-pages.yml` 后，
   确认 `https://zengzichao.github.io/ChartExtractor/privacy.html` 与 `support.html` 可访问。

## 2. 本地沙盒验证（提交前必做）

当前版本原本按 Developer ID 非沙盒分发设计；沙盒下文件访问权限不同，提交前必须实测：

```bash
scripts/appstore-build.sh --sandbox-test
open src-tauri/target/release/bundle/macos/ChartExtractor.app
```

该脚本会：以当前架构构建带 App Sandbox entitlements 的 `.app` 并 ad-hoc 签名，输出实际生效的 entitlements。
（仅用于本地验证沙盒行为，不能用于分发；App Store 上传包请使用第 3 节的 `--pkg`。）

逐项测试清单：

- [ ] 启动不白屏（`com.apple.security.network.client` 生效）
- [ ] 文件 → 打开 / 拖拽 / Cmd+V 粘贴截图 均可导入图片与 PDF
- [ ] 标定、曲线追踪、散点检测、手动取点正常
- [ ] 文件 → 保存工程（`.prj`）可写盘；覆盖已有工程可写盘；`~/Library/Containers/io.github.zengzichao.chartextractor/Data/Library/Application Support/io.github.zengzichao.chartextractor/backups/` 出现备份
- [ ] 导出 xlsx / CSV（UTF-8 与 GBK）/ JSON 均可写盘（覆盖已有文件也需测试）
- [ ] 批量处理：选择目录、读取、导出 CSV 到目录
- [ ] **退出并重启应用**，从「最近文件」打开图片与 `.prj` 工程均成功（验证 security-scoped bookmark）
- [ ] 关闭窗口后重启，自动保存恢复提示正常
- [ ] 明暗主题、中英切换、快捷键正常

若某一步失败，查看 Console.app 中 sandboxd 的拒绝日志定位缺失 entitlement。

## 3. 构建并上传 App Store 包

### 方式 A：GitHub Actions（推荐）

在仓库 Settings → Secrets and variables → Actions 添加：

| Secret                                    | 内容                                               |
| ----------------------------------------- | -------------------------------------------------- |
| `APPLE_TEAM_ID`                           | 10 位 Team ID                                      |
| `APPLE_SIGNING_IDENTITY`                  | `Apple Distribution: Zichao Zeng (TEAMID)`         |
| `APPLE_INSTALLER_SIGNING_IDENTITY`        | `Mac Installer Distribution: Zichao Zeng (TEAMID)` |
| `APPLE_DISTRIBUTION_CERTIFICATE`          | Apple Distribution `.p12` 的 base64                |
| `APPLE_DISTRIBUTION_CERTIFICATE_PASSWORD` | 该 `.p12` 密码                                     |
| `APPLE_INSTALLER_CERTIFICATE`             | Mac Installer Distribution `.p12` 的 base64        |
| `APPLE_INSTALLER_CERTIFICATE_PASSWORD`    | 该 `.p12` 密码                                     |
| `APPLE_PROVISIONING_PROFILE`              | `.provisionprofile` 的 base64                      |

可选上传到 App Store Connect（写入 TestFlight）：

| Secret                     | 内容                         |
| -------------------------- | ---------------------------- |
| `APPLE_API_KEY_ID`         | App Store Connect API Key ID |
| `APPLE_API_ISSUER`         | Issuer ID                    |
| `APPSTORE_API_PRIVATE_KEY` | `AuthKey_<ID>.p8` 的 base64  |

在 Actions 页面手动运行 **App Store Package** 工作流。生成 `ChartExtractor-<version>-appstore.pkg` 并作为 artifact 上传；配置了 API Key 时会自动 `xcrun altool --upload-app`。

### 方式 B：本地构建

首次构建 Universal 包前先安装两个 Rust target：

```bash
rustup target add aarch64-apple-darwin x86_64-apple-darwin
```

然后：

```bash
export APPLE_TEAM_ID=XXXXXXXXXX
export APPLE_SIGNING_IDENTITY="Apple Distribution: Zichao Zeng (XXXXXXXXXX)"
export APPLE_INSTALLER_SIGNING_IDENTITY="Mac Installer Distribution: Zichao Zeng (XXXXXXXXXX)"
export APPLE_PROVISIONING_PROFILE="$PWD/src-tauri/ChartExtractor.provisionprofile"
scripts/appstore-build.sh --pkg
```

产物：`release/ChartExtractor-<version>-appstore.pkg`。可用 Xcode 的 **Transporter** 或：

```bash
xcrun altool --upload-app --type macos --file release/ChartExtractor-0.1.0-appstore.pkg \
  --apiKey <KEY_ID> --apiIssuer <ISSUER_ID>
```

> 注意：每次上传需递增版本号/build（`src-tauri/tauri.conf.json` 的 `version`），
> 例如 `0.1.0` → 后续 `0.1.1` 或 `0.2.0`。App Store Connect 构建处理完成后可在 TestFlight 安装并再次按第 2 节清单回归。

## 4. App Store Connect 填写清单

逐字文案见：

- 简体中文：`docs/appstore/metadata.zh-Hans.md`
- English：`docs/appstore/metadata.en-US.md`

需要在 App Store Connect 设置的要点：

- **App 信息**：
  - 名称：`图表数据提取器`（zh-Hans）/ `ChartExtractor`（en-US）
  - 副标题：见文案模板（≤30 字符）
  - 主分类：Productivity；次分类：Education（可选）
  - 内容版权：不包含第三方内容（`否`）
  - 年龄分级：4+
  - 隐私政策 URL：`https://zengzichao.github.io/ChartExtractor/privacy.html`
  - 支持 URL：`https://zengzichao.github.io/ChartExtractor/support.html`
  - 版权：`© 2026 Zichao Zeng`
- **App 隐私**：选择「数据未收集」（Data Not Collected），不跟踪用户。
- **出口合规**：已在 `Info.plist` 声明 `ITSAppUsesNonExemptEncryption=false`。
- **版本信息**：填写描述、关键词（≤100 字符）、推广文本（≤170）、更新说明。
- **截图**：macOS 需至少 1 张、最多 10 张，尺寸 1280×800 或 1440×900（16:10）等；建议使用 1440×900。
  仓库已提供 4 张 1440×900 截图：`docs/appstore/screenshots/01-main.png`、`02-auto-detect.png`、
  `03-export.png`、`04-dark.png`（由同一套前端渲染器生成，详见该目录 README）。也可用沙盒测试包
  或正式包按 1440×900 窗口尺寸重新截取。
- **审核备注（App Review Notes）**：使用文案模板中的 Review Notes——说明应用完全离线、如何通过「文件 → 打开示例工程」走通流程、无需登录。

## 5. 中国区上架

若勾选中国大陆区，需要：

1. 完成 **App 备案**并取得 ICP 备案号，在 App Store Connect「App 信息」中填写；
   具体流程见 `docs/appstore/CHINA-FILING.md`。
2. 完成中国区合规声明（App Compliance）：
   - AI 生成/合成内容服务：选「否」（本应用不含生成式 AI 功能）；
   - 需要安全评估的功能（端到端加密 IM、生成内容分发等）：选「否」。
3. 若尚未取得备案号，在「价格与销售范围」中取消勾选中国大陆，先上架其他地区，后续再补充。

## 6. 审核注意事项

- **为什么有 network.client entitlement？** Tauri/WKWebView 在 App Sandbox 内加载本地界面需要它（否则白屏）；应用代码没有任何网络请求，CI 的 `npm run lint:offline` 会拦截新增的 `fetch`/`XHR`/`WebSocket` 等模式。可在审核备注中简要说明。
- **离线声明与 App Privacy 一致**：无账号、无分析、无广告、无内购，隐私标签填「数据未收集」。
- **沙盒下的写入与最近文件**：已改为容器临时文件写回 + security-scoped bookmark；请务必完成第 2 节实测后再提交。
- **GPL 许可**：已通过 `LICENSE-APPSTORE-EXCEPTION` 依 GPLv3 §7 给出 App Store 分发例外；GitHub 直装版本仍为 GPL-3.0。
- **`opener` 插件目前前端零使用**：若后续仍不使用，可在提交前移除 `tauri-plugin-opener` 与 `open_path` 命令，进一步收紧权限面（非必须）。

## 7. 常见问题排查

| 现象                                     | 原因 / 处理                                                                                                                                                       |
| ---------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 上传校验报 "App sandbox not enabled"     | 签名未带上 entitlements；确认 `scripts/appstore-build.sh --pkg` 生成的配置指向 `Entitlements.plist`，并用 `codesign -d --entitlements :- ChartExtractor.app` 检查 |
| 上传校验报文件仅 root 可读               | 检查 `.app` 内文件权限（644/755），重新构建；参考 tauri#13118                                                                                                     |
| 沙盒版启动白屏                           | 检查 `com.apple.security.network.client` 是否在生效 entitlements 中                                                                                               |
| 保存/导出失败（Operation not permitted） | 确认使用最新代码（`write_atomic_impl` 沙盒分支）；不要在同目录创建临时/备份文件                                                                                   |
| 重启后最近文件打不开                     | 确认 `com.apple.security.files.bookmarks.app-scope` 已生效，且 `recentFiles.json` 中带 `bookmark` 字段                                                            |
| `productbuild` 签名失败                  | 确认已安装 `Mac Installer Distribution` 证书，且 `APPLE_INSTALLER_SIGNING_IDENTITY` 与钥匙串名称完全一致                                                          |
| 旧直装版升级后最近文件/自动保存丢失      | 新 Bundle ID 已内置从 `~/Library/Application Support/com.chartextractor` 的一次性迁移；若旧目录不存在则无影响                                                     |

## 8. 发布前最终检查

- [ ] `npm test`、`npm run typecheck`、`npm run lint:rs`、`npm run test:rs`、`npm run format:check` 全部通过
- [ ] `scripts/appstore-build.sh --sandbox-test` 实测通过第 2 节全部清单
- [ ] GitHub Pages 已部署且隐私政策/支持页可访问
- [ ] App Store Connect 元数据、截图、App Privacy、年龄分级填写完整
- [ ] 已用 TestFlight 安装沙盒版并完整回归一次
- [ ] 决定中国区策略（备案号 / 暂不上架中国区）
