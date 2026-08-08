# CHANGELOG.md

本專案尚未提供正式語意化版本號，以下依開發階段記錄。

## [目前開發階段] - 2026-08-02

### Added

- 新增專案正式文件：
  - `PROJECT-ANALYSIS-SUMMARY.md`
  - `README.md`
  - `DEVELOPMENT-HISTORY.md`
  - `TROUBLESHOOTING.md`
  - `ARCHITECTURE.md`
  - `ADR.md`
  - `RELEASE-CHECKLIST.md`
- Web / PWA 版支援半自動匯入外部 AI 產生的八大模組 JSON。
- 工具版新增 `半自動匯入` 對話框。
- 工具版半自動匯入新增主類別與具體情境選擇。
- Web 版新增 AI 拆解提示詞輔助流程。

### Changed

- Web 版 `app.js` 改讀 `data/Scenario-Intent-Config.json`，降低 Firebase 大小寫檔名問題。
- `index.html` 靜態資源加入 `?v=20260713b` 版本參數。
- `sw.js` 更新至 `prompteditors-pwa-v18`。
- `firebase.json` 加入 cache-control headers，降低原網址被舊快取卡住的機率。
- AI API 自動拆解由主要流程改為非必要方案，主流程改採半自動匯入。

### Fixed

- 修正 Web 正式站初始化失敗。
- 修正手機端仍顯示舊 `127.0.0.1` 錯誤訊息的快取問題。
- 修正半自動匯入套用時未明確依對話框選定情境寫入的問題。
- 修正 Web 版 `產出 JSON` 與 `套用到維護資料` 操作認知落差。

### Removed

- 移除將 OpenAI API Key 作為必要操作條件的設計。

### Security

- 確認不建議將 API Key 放在前端。
- `firebase.json` ignore 已排除 `fb-key.json` 與 `local-ai-server.mjs`。

## [早期階段]

### Added

- Windows PowerShell WinForms 工具版。
- Web / PWA 原型。
- 主類別、具體情境、八大模組資料結構。
- 個人化提示詞庫。
- 設定維護。
- 匯入匯出。
- Service Worker 離線快取。
