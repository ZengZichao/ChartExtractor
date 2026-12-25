// Copyright (C) 2026 Zichao Zeng
//
// This file is part of ChartExtractor.
// ChartExtractor is free software: you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published by
// the Free Software Foundation, either version 3 of the License, or
// (at your option) any later version.
//
// ChartExtractor is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
// GNU General Public License for more details.
// (see <https://www.gnu.org/licenses/>)
// 图表数据提取器 - Tauri 入口
// 所有操作系统能力（文件读写 / 写前备份 / GBK 编码 / 最近文件 / 打开文件）
// 统一收口到 Rust 命令层，前端经 invoke 调用，保证离线与最小权限。
mod bookmarks;
mod commands;
use tauri::Manager;

/// 从旧 bundle identifier（com.chartextractor）迁移最近文件与会话恢复数据。
/// 仅用于 Developer ID 直装用户升级；App Sandbox 容器内找不到旧目录时静默跳过。
#[cfg(target_os = "macos")]
fn migrate_legacy_config(app: &tauri::AppHandle) {
    let Ok(new_dir) = app.path().app_config_dir() else {
        return;
    };
    if new_dir.join("recentFiles.json").exists() || new_dir.join("autosave.prj").exists() {
        return;
    }
    let Ok(home) = app.path().home_dir() else {
        return;
    };
    let legacy = home.join("Library/Application Support/com.chartextractor");
    if legacy == new_dir || !legacy.is_dir() {
        return;
    }
    if std::fs::create_dir_all(&new_dir).is_err() {
        return;
    }
    for name in ["recentFiles.json", "autosave.prj"] {
        let src = legacy.join(name);
        if src.is_file() {
            let _ = std::fs::copy(&src, new_dir.join(name));
        }
    }
}
fn main() {
    tauri::Builder::default()
        .setup(|app| {
            #[cfg(target_os = "macos")]
            migrate_legacy_config(app.handle());
            Ok(())
        })
        .plugin(tauri_plugin_dialog::init())
        .plugin(tauri_plugin_opener::init())
        .invoke_handler(tauri::generate_handler![
            commands::open_file,
            commands::save_file,
            commands::read_file,
            commands::write_file,
            commands::write_with_backup,
            commands::read_text_file,
            commands::write_text_file,
            commands::write_text_encoded,
            commands::file_stat,
            commands::open_path,
            commands::get_user_data_path,
            commands::get_recent_files,
            commands::add_recent_file,
            commands::save_autosave,
            commands::load_autosave,
            commands::clear_autosave,
            commands::open_directory,
            commands::list_directory,
        ])
        .run(tauri::generate_context!())
        .expect("error while running tauri application");
}
