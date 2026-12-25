# App Store Connect Metadata Template (English en-US)

> Limits: Name ≤30; Subtitle ≤30; Keywords ≤100; Promotional Text ≤170; Description ≤4000.
> Copy the fields below into App Store Connect.

## Name

```
ChartExtractor
```

## Subtitle

```
Offline chart digitization
```

## Keywords (comma-separated, ≤100 characters)

```
chart,digitizer,data extraction,graph,plot,curve,scatter,calibration,PDF,CSV,Excel,offline
```

## Promotional Text (≤170 characters)

```
Offline chart digitization: extract curve and scatter data from figures or PDFs with axis calibration, batch processing, and xlsx/CSV/JSON export. All on your Mac.
```

## Description

```
ChartExtractor is a fully offline desktop tool for extracting numerical data from charts in scientific papers (bitmap images and PDF). It is designed for researchers, students, and analysts who need fast, reproducible chart digitization.

Key features
• Multi-format import: common image formats and multi-page PDFs; drag and drop or paste screenshots with Cmd+V.
• Axis calibration: click four known reference points, with linear and logarithmic (including negative log) scales and optional axis labels/units.
• Curve and scatter extraction: color-mask curve tracing and blob-based scatter detection, with multi-curve separation, X/Y step, smoothing, interpolation, and blob size filtering.
• Manual points and editing: add points with a click, delete or edit with right-click, edit values directly in the data table, and undo/redo.
• Grid assistance: automatic chart grid detection to help verify point positions.
• Batch processing: pick a folder, import images one by one, apply the current calibration, and export CSV.
• Projects: save/open .prj projects, autosave and crash recovery, recent files, tabs.
• Export: xlsx / CSV / JSON with optional headers, metadata comment lines, and GBK encoding.
• Bilingual UI and light/dark themes: switch between Chinese and English, follow the system or toggle manually.

Privacy and offline operation
• All image parsing, extraction, and export happen locally; the app makes no network requests.
• No accounts, ads, analytics, or third-party tracking; no personal data is collected.
• Your charts and extracted data stay on your Mac.

System requirements
macOS 10.15 or later, supporting both Apple Silicon and Intel.
```

## What's New

```
First Mac App Store release.
• Fully offline chart data extraction: image / PDF import, axis calibration, curve and scatter tracing, manual points, batch processing
• Project save and autosave recovery, xlsx / CSV / JSON export
• Bilingual (Chinese / English) UI and light / dark themes
```

## Category

- Primary: Productivity
- Secondary: Education (optional)

## Age Rating

- 4+ (no objectionable content)

## Copyright

```
© 2026 Zichao Zeng
```

## URLs

- Privacy Policy URL: `https://zengzichao.github.io/ChartExtractor/privacy.html`
- Support URL: `https://zengzichao.github.io/ChartExtractor/support.html`
- Marketing URL (optional): `https://github.com/ZengZichao/ChartExtractor`

## App Privacy

- Data collection: **Data Not Collected**
- Tracking: No
- Third-party SDKs / analytics / ads: None

## Export Compliance

- `ITSAppUsesNonExemptEncryption` is set to `false` in `src-tauri/Info.plist`.
- App Store Connect: the app does not use non-exempt encryption.

## App Review Notes

```
ChartExtractor is a fully offline chart data extraction tool. There is no login, no in-app purchase, and no network functionality.

Quick verification flow:
1. Choose File → Open Sample Project. A sample chart and a pre-calibrated sample dataset load immediately (no external files required).
2. You can also choose File → Import to select an image/PDF, drag an image onto the window, or press Cmd+V to paste a screenshot.
3. Explore calibration, curve tracing, scatter detection, the data table, and export (xlsx / CSV / JSON).

Privacy note: the app collects no data and makes no network requests. The network.client entitlement in the App Sandbox is only required for Tauri/WKWebView to render the local UI; app code does not access the network.
Support page: https://zengzichao.github.io/ChartExtractor/support.html
```

## Screenshots (macOS)

- Sizes: 1280×800 or 1440×900 (16:10), 1440×900 recommended; 1–10 screenshots.
- Suggested scenes (see `docs/appstore/screenshots/`):
  1. Sample project main view (calibrated, data extracted)
  2. Axis calibration interaction
  3. Curve / scatter auto-detection with mask preview
  4. Data table and export dialog

## Other

- SKU: `chartextractor-macos`
- Bundle ID: `io.github.zengzichao.chartextractor`
- Version: `0.1.0` (increment for each upload)
