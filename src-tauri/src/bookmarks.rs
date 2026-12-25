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
// 最近文件的 security-scoped bookmark 读写。
//
// App Sandbox 只允许访问 NSOpenPanel / NSSavePanel 当次选中的路径；应用重启后
// 仅凭绝对路径无法再次读取用户此前选过的文件。App Store 版本通过 app-scoped
// bookmark 持久化授权，非沙盒版本 bookmark 创建失败时自动退回按路径读取。
use base64::{engine::general_purpose::STANDARD, Engine};

#[cfg(target_os = "macos")]
mod imp {
    use super::*;
    use objc2_foundation::{
        NSData, NSURLBookmarkCreationOptions, NSURLBookmarkResolutionOptions, NSURL,
    };
    use std::path::Path;

    /// 为已授权路径创建 app-scoped security bookmark（base64 存储）。
    /// 非沙盒环境可能返回 None，调用方继续按路径读取即可。
    pub fn create_bookmark(path: &str) -> Option<String> {
        let url = NSURL::from_path(Path::new(path), false, None)?;
        let data = url
            .bookmarkDataWithOptions_includingResourceValuesForKeys_relativeToURL_error(
                NSURLBookmarkCreationOptions::WithSecurityScope,
                None,
                None,
            )
            .ok()?;
        Some(STANDARD.encode(data.to_vec()))
    }

    /// 解析 bookmark，取得沙盒授权后读取文件内容。
    pub fn read_with_bookmark(bookmark: &str) -> Option<Vec<u8>> {
        let data = STANDARD.decode(bookmark).ok()?;
        let ns_data = NSData::with_bytes(&data);
        let url = unsafe {
            NSURL::URLByResolvingBookmarkData_options_relativeToURL_bookmarkDataIsStale_error(
                &ns_data,
                NSURLBookmarkResolutionOptions::WithSecurityScope,
                None,
                std::ptr::null_mut(),
            )
        }
        .ok()?;
        let started = unsafe { url.startAccessingSecurityScopedResource() };
        let path = url.path()?.to_string();
        let result = std::fs::read(path);
        if started {
            unsafe { url.stopAccessingSecurityScopedResource() };
        }
        result.ok()
    }
}

#[cfg(target_os = "macos")]
pub use imp::{create_bookmark, read_with_bookmark};

#[cfg(not(target_os = "macos"))]
pub fn create_bookmark(_path: &str) -> Option<String> {
    None
}

#[cfg(not(target_os = "macos"))]
pub fn read_with_bookmark(_bookmark: &str) -> Option<Vec<u8>> {
    None
}
