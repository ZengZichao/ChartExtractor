#!/usr/bin/env bash
#
# Copyright (C) 2026 Zichao Zeng
# This file is part of ChartExtractor, released under the GNU GPL v3.0
# (or later). See the LICENSE file at the project root for details.
#
# appstore-build.sh — ChartExtractor macOS App Store 构建脚本
#
# 用法：
#   scripts/appstore-build.sh --sandbox-test
#     以当前架构构建带 App Sandbox entitlements 的本地测试包（ad-hoc 签名），
#     用于在提交 App Store 前验证保存/导出/最近文件/拖拽等沙盒行为。
#
#   scripts/appstore-build.sh --pkg
#     构建 Universal（arm64 + x86_64）App Store 包并生成签名 .pkg。
#     需要环境变量：
#       APPLE_TEAM_ID                        Apple Developer Team ID
#       APPLE_SIGNING_IDENTITY               "Apple Distribution: Name (TEAMID)"
#       APPLE_INSTALLER_SIGNING_IDENTITY     "Mac Installer Distribution: Name (TEAMID)"
#       APPLE_PROVISIONING_PROFILE           .provisionprofile 路径
#                                            （默认 src-tauri/ChartExtractor.provisionprofile）
#
#   生成产物：release/ChartExtractor-<version>-appstore.pkg
#   上传到 App Store Connect 由 GitHub Actions 或手动 xcrun altool / Transporter 完成。
#
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MODE="${1:---pkg}"
VERSION="$(grep -m1 '^version' "$ROOT/src-tauri/Cargo.toml" | sed -E 's/.*"([0-9.]+)".*/\1/')"
WORK_DIR="$ROOT/src-tauri/target/appstore"
mkdir -p "$WORK_DIR"

# 生成 Tauri 合并配置（绝对路径，避免相对路径解析歧义）。
write_appstore_config() {
  local config_path="$1"
  local entitlements_path="$2"
  local profile_path="${3:-}"
  local signing_identity="${4:-}"
  CONFIG_PATH="$config_path" \
    ENTITLEMENTS_PATH="$entitlements_path" \
    PROFILE_PATH="$profile_path" \
    SIGNING_IDENTITY="$signing_identity" \
    node -e '
      const fs = require("fs");
      const macOS = { entitlements: process.env.ENTITLEMENTS_PATH };
      if (process.env.SIGNING_IDENTITY) macOS.signingIdentity = process.env.SIGNING_IDENTITY;
      if (process.env.PROFILE_PATH) {
        macOS.files = { "embedded.provisionprofile": process.env.PROFILE_PATH };
      }
      fs.writeFileSync(
        process.env.CONFIG_PATH,
        JSON.stringify({ bundle: { macOS } }, null, 2) + "\n",
      );
    '
}

manual_sandbox_entitlements() {
  local entitlements_path="$1"
  cat >"$entitlements_path" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>com.apple.security.app-sandbox</key>
	<true/>
	<key>com.apple.security.files.user-selected.read-write</key>
	<true/>
	<key>com.apple.security.files.bookmarks.app-scope</key>
	<true/>
	<key>com.apple.security.network.client</key>
	<true/>
</dict>
</plist>
PLIST
}

if [ "$MODE" = "--sandbox-test" ]; then
  echo "==> 构建本地 App Sandbox 测试包（ad-hoc 签名，当前架构）"
  ENTITLEMENTS="$WORK_DIR/Entitlements.sandbox.plist"
  CONFIG="$WORK_DIR/tauri.appstore.sandbox.conf.json"
  manual_sandbox_entitlements "$ENTITLEMENTS"
  write_appstore_config "$CONFIG" "$ENTITLEMENTS"
  (cd "$ROOT" && npx tauri build --bundles app --config "$CONFIG")
  APP="$ROOT/src-tauri/target/release/bundle/macos/ChartExtractor.app"
  [ -d "$APP" ] || {
    echo "未找到构建产物：$APP"
    exit 1
  }
  # Tauri 默认只做 ad-hoc 签名，这里重新签名以确保 entitlements 写入可执行文件。
  codesign --force --deep --sign - --entitlements "$ENTITLEMENTS" "$APP"
  codesign --verify --deep --strict "$APP"
  echo "==> 沙盒 entitlements："
  codesign -d --entitlements :- "$APP" 2>/dev/null || true
  echo
  echo "✅ 沙盒测试包：$APP"
  echo "   运行：open \"$APP\""
  echo "   请验证：导入（打开面板/拖拽）、导出 xlsx/CSV/JSON、保存工程、重启后打开最近文件、批量处理。"
  exit 0
fi

if [ "$MODE" != "--pkg" ]; then
  echo "用法：$0 --sandbox-test | --pkg" >&2
  exit 2
fi

: "${APPLE_TEAM_ID:?缺少 APPLE_TEAM_ID（Apple Developer Team ID）}"
: "${APPLE_SIGNING_IDENTITY:?缺少 APPLE_SIGNING_IDENTITY（Apple Distribution 证书名）}"
: "${APPLE_INSTALLER_SIGNING_IDENTITY:?缺少 APPLE_INSTALLER_SIGNING_IDENTITY（Mac Installer Distribution 证书名）}"
PROFILE="${APPLE_PROVISIONING_PROFILE:-$ROOT/src-tauri/ChartExtractor.provisionprofile}"
if [ ! -f "$PROFILE" ]; then
  echo "找不到 provisioning profile：$PROFILE" >&2
  echo "请从 Apple Developer 后台下载 Mac App Store 类型的 profile，或用 APPLE_PROVISIONING_PROFILE 指定路径。" >&2
  exit 1
fi
PROFILE="$(cd "$(dirname "$PROFILE")" && pwd)/$(basename "$PROFILE")"

ENTITLEMENTS="$WORK_DIR/Entitlements.plist"
sed "s/__TEAM_ID__/$APPLE_TEAM_ID/g" "$ROOT/src-tauri/Entitlements.plist" >"$ENTITLEMENTS"
if grep -q "__TEAM_ID__" "$ENTITLEMENTS"; then
  echo "Entitlements.plist 中仍有未替换的占位符" >&2
  exit 1
fi

CONFIG="$WORK_DIR/tauri.appstore.conf.json"
write_appstore_config "$CONFIG" "$ENTITLEMENTS" "$PROFILE" "$APPLE_SIGNING_IDENTITY"

echo "==> 1/4 构建 Universal App Store .app（Apple Distribution 签名 + entitlements + provisioning profile）"
(cd "$ROOT" && APPLE_SIGNING_IDENTITY="$APPLE_SIGNING_IDENTITY" \
  npx tauri build --bundles app --target universal-apple-darwin --config "$CONFIG")

APP="$ROOT/src-tauri/target/universal-apple-darwin/release/bundle/macos/ChartExtractor.app"
[ -d "$APP" ] || {
  echo "未找到构建产物：$APP"
  exit 1
}

echo "==> 2/4 校验签名、entitlements 与内嵌 provisioning profile"
codesign --verify --deep --strict --verbose=2 "$APP"
codesign -d --entitlements :- "$APP" >"$WORK_DIR/applied-entitlements.plist" 2>/dev/null || true
grep -q "com.apple.security.app-sandbox" "$WORK_DIR/applied-entitlements.plist" || {
  echo "entitlements 未包含 com.apple.security.app-sandbox，检查签名配置" >&2
  exit 1
}
grep -q "com.apple.security.files.user-selected.read-write" "$WORK_DIR/applied-entitlements.plist" || {
  echo "entitlements 缺少 files.user-selected.read-write" >&2
  exit 1
}
if [ ! -f "$APP/Contents/embedded.provisionprofile" ]; then
  echo "App 包内缺少 embedded.provisionprofile" >&2
  exit 1
fi
security cms -D -i "$APP/Contents/embedded.provisionprofile" >/dev/null

echo "==> 3/4 生成并签名 .pkg（Mac Installer Distribution）"
mkdir -p "$ROOT/release"
PKG="$ROOT/release/ChartExtractor-${VERSION}-appstore.pkg"
rm -f "$PKG"
xcrun productbuild \
  --sign "$APPLE_INSTALLER_SIGNING_IDENTITY" \
  --component "$APP" /Applications \
  "$PKG"

echo "==> 4/4 校验 .pkg"
pkgutil --check-signature "$PKG" || true
echo
echo "✅ App Store 安装包：$PKG"
echo "   上传方式（任选其一）："
echo "   - Xcode → Open Developer Tool → Transporter，拖入该 .pkg"
echo "   - xcrun altool --upload-app --type macos --file \"$PKG\" --apiKey <KEY_ID> --apiIssuer <ISSUER_ID>"
