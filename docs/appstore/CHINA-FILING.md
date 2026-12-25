# 中国大陆区上架与 App 备案说明

本文件仅整理流程要点，具体要求以工信部及接入服务商的最新规则为准。
可直接复制到备案表单的 App 信息见 [`CHINA-FILING-INFO.md`](./CHINA-FILING-INFO.md)。

## 1. 是否需要备案

- 若 App 上架**中国大陆区** App Store，App Store Connect 要求填写有效的 **ICP 备案号（App 备案）**，
  备案信息需与 App 名称、主体信息一致。
- 若暂时不计划上架中国大陆区，可在 App Store Connect →「价格与销售范围」中取消勾选中国大陆，
  先上架其他地区；后续完成备案后再开放中国区。

## 2. App 备案准备材料

个人开发者通常需要：

- 中国大陆居民身份证（正反面）
- App 基本信息：名称、Bundle ID（`io.github.zengzichao.chartextractor`）、版本、功能描述、
  平台（macOS）、包名/签名信息（按接入服务商要求提供）
- 接入服务商要求的其他材料（如 App 图标、隐私政策 URL、下载/访问地址等）

可联系云服务商（如腾讯云、阿里云）的「App 备案」入口提交；审核通过后获得 ICP 备案号。
本仓库根目录旁的 `ChartExtractor-备案信息/` 可用于归档备案回执与截图（不要提交任何个人证件原图到公开仓库）。

## 3. 在 App Store Connect 填写

1. 进入 App → 「App 信息」→ 中国大陆可用性区域，填写 ICP 备案号并保存。
2. 进入「App 合规（App Compliance）」完成声明：
   - **AI 生成或合成内容**：选择「否」（本应用为本地算法处理，不提供生成式 AI 聊天/图像/视频/语音服务）；
   - **需要安全评估的功能**（生成内容分发、端到端加密 IM 等）：选择「否」；
   - 如为组织账号，按提示确认反电信诈骗法合规信息（个人账号无需）。
3. 核对版本信息中的简体中文本地化名称与备案 App 名称一致，避免审核不通过。

## 4. 注意事项

- 备案周期与规则可能变化，请以上架前 Apple 与工信部/接入服务商要求为准。
- 本应用完全离线、不收集数据，隐私政策与支持页需保持可公开访问：
  - `https://zengzichao.github.io/ChartExtractor/privacy.html`
  - `https://zengzichao.github.io/ChartExtractor/support.html`
- 备案信息属于监管材料，请勿将个人证件原图、备案回执等敏感文件提交到公开的 GitHub 仓库。
