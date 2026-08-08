# PromptEditors 提示詞編輯與學習工具

## 1. 專案名稱

PromptEditors

## 2. 專案簡介

PromptEditors 是一套以「主類別、具體情境、八大提示詞模組」為核心的提示詞編輯、模擬、維護與教學工具。

本專案解決的問題：

- 初學者不知道如何把需求拆成可用的 AI 提示詞。
- 維護者需要集中管理不同情境下的提示詞範本。
- 使用者需要可勾選、可組合、可個人化保存的提示詞操作介面。
- 工具需要能在 Windows 桌面與 Web / PWA 環境中使用。

適用對象：

- AI 提示詞初學者
- 教育訓練講師
- 內部工具維護者
- 需要建立提示詞資料庫的顧問或管理者

## 3. 開發背景

原始需求來自 Windows PowerShell 工具版，目標是用結構化方式將提示詞拆成八大模組，降低提示詞撰寫門檻。後續為了讓初學者可透過網頁體驗，另建 Web / PWA 版，並加入設定維護、個人化保存、匯入匯出與半自動匯入流程。

開發過程中曾嘗試 AI API 自動拆解，但因 API Key、quota、後端啟動與前端安全風險，最終採用較穩定的半自動模式：使用者將提示詞交給外部 AI 拆解，再把八大模組 JSON 匯入 PromptEditors。

## 4. 主要功能

| 功能模組 | 功能說明 | 使用方式 | 完成狀態 |
| --- | --- | --- | --- |
| 主類別 / 情境選擇 | 選擇提示詞使用情境 | 從下拉選單選取類別與情境 | 已完成 |
| 八大模組 | 角色、背景、任務、限制、格式、語氣、法律、倫理 | 切換分頁並勾選項目 | 已完成 |
| 綜合預覽 | 組合已勾選的提示詞內容 | 勾選後自動或手動重新組合 | 已完成 |
| 複製提示詞 | 將預覽內容複製到剪貼簿 | 按 `複製` | 已完成 |
| 個人化 | 儲存、載入、刪除個人提示詞 | 使用 `個人化` 視窗 | 已完成 |
| 設定維護 | 新增、更新、刪除模組項目 | 使用 `設定維護` 視窗 | 已完成 |
| 半自動匯入 | 匯入外部 AI 產生的八大模組 JSON | 選類別與情境後套用 | 已完成 |
| 匯入匯出 | 匯出或匯入情境設定與個人化資料 | Web 版使用 `匯入匯出` | 已完成 |
| PWA 離線快取 | 支援安裝與離線使用 | 透過瀏覽器安裝 | 已完成 |
| AI API 自動拆解 | 由後端呼叫 AI API 自動拆解 | 需 API Key 與後端服務 | 已取消或被取代 |

## 5. 系統需求

### Windows 工具版

- 作業系統：Windows，實測環境以 Windows 10/11 類型為主
- 執行平台：Windows PowerShell 5.1
- UI：Windows Forms
- 權限：一般操作不應需要系統管理員；若 BAT 自動提權則需確認實際目的
- 相依資料檔：`ScenarioIntentConfig.json`、`PersonalPromptStore.json`

### Web / PWA 版

- 瀏覽器：Chrome、Edge 或支援 Service Worker 的現代瀏覽器
- 執行方式：HTTP / HTTPS，不建議用 `file://`
- 未來正式部署：GitHub Pages
- 過渡期舊部署：Firebase Hosting，網址為 `https://prompteditors-2f11d.web.app/`
- 本機測試：可使用任一靜態 HTTP server，例如 `http://127.0.0.1:4173/`
- Node.js：僅測試與 Firebase Functions 開發需要；前端靜態頁面不需 Node.js

## 6. 快速開始

### Web / PWA 線上版

過渡期仍可開啟 Firebase 舊網址：

```text
https://prompteditors-2f11d.web.app/
```

未來主部署目標為 GitHub Pages，網址格式通常為：

```text
https://<你的帳號>.github.io/<你的repo>/
```

基本操作：

1. 選擇主類別與具體情境。
2. 切換八大模組並勾選項目。
3. 在綜合預覽區確認內容。
4. 按 `複製` 後貼到 AI 工具使用。

### Web / PWA 本機測試

```bat
cd /d D:\prompteditors-pwa-ai-redesign\prompteditors-pwa-ai
python -m http.server 4173
```

若本機沒有 Python，可改用其他靜態 HTTP server。需注意：本專案前端不能直接用 `file://` 測試 Service Worker 與 fetch 資料檔。

### GitHub Pages 部署

本專案已提供 GitHub Actions workflow：

```text
.github/workflows/deploy-pages.yml
```

部署方式：

1. 將專案推送到 GitHub repository。
2. 在 GitHub repository 啟用 Pages，來源選擇 `GitHub Actions`。
3. 每次 push 到 `main` 時，workflow 會執行測試並部署 `prompteditors-pwa-ai/` 的安全靜態 artifact。

詳細步驟請見：

```text
GITHUB-PAGES-DEPLOYMENT.md
```

### Firebase Hosting 舊部署

```bat
cd /d D:\prompteditors-pwa-ai-redesign\prompteditors-pwa-ai
firebase deploy --only hosting --project prompteditors-2f11d
```

Firebase 目前只作為過渡期回退方案；待 GitHub Pages 驗證穩定後，建議停止 Firebase deploy，再逐步移除 Firebase 設定。

部署後檢查：

```text
https://prompteditors-2f11d.web.app/app.js
https://prompteditors-2f11d.web.app/sw.js
https://prompteditors-2f11d.web.app/data/Scenario-Intent-Config.json
```

### Windows 工具版

```bat
cd /d D:\prompteditors-pwa-ai-redesign
PromptEditors-json-maintenance.bat
```

## 7. 專案目錄結構

```text
prompteditors-pwa-ai-redesign/
├─ README.md
├─ PROJECT-ANALYSIS-SUMMARY.md
├─ DEVELOPMENT-HISTORY.md
├─ CHANGELOG.md
├─ TROUBLESHOOTING.md
├─ ARCHITECTURE.md
├─ ADR.md
├─ RELEASE-CHECKLIST.md
├─ PromptEditors-json-maintenance.bat
├─ PromptEditors-json-maintenance-clean.ps1
├─ PromptEditors-json-maintenance-clean.exe
├─ ScenarioIntentConfig.json
├─ PersonalPromptStore.json
├─ backup/
├─ outputs/
└─ prompteditors-pwa-ai/
   ├─ index.html
   ├─ app.js
   ├─ sw.js
   ├─ styles.css
   ├─ manifest.json
   ├─ semi-auto-core.js
   ├─ semi-auto-ui.js
   ├─ ai-split-ui.js
   ├─ manual-module-import-ui.js
   ├─ manual-ai-workflow-ui.js
   ├─ local-ai-server.mjs
   ├─ firebase.json
   ├─ .firebaserc
   ├─ data/
   │  ├─ prompt-data.json
   │  ├─ Scenario-Intent-Config.json
   │  ├─ scenario-intent-config.json
   │  └─ personal-prompt-store.json
   ├─ docs/
   ├─ functions/
   └─ tests/
```

## 8. 系統架構

```mermaid
flowchart TD
    U[使用者] --> W[Web / PWA 介面]
    U --> P[Windows PowerShell 工具版]
    W --> A[app.js 核心流程]
    W --> S[Service Worker sw.js]
    A --> D1[data/prompt-data.json]
    A --> D2[data/Scenario-Intent-Config.json]
    A --> D3[data/personal-prompt-store.json]
    A --> L[瀏覽器 localStorage]
    P --> J1[ScenarioIntentConfig.json]
    P --> J2[PersonalPromptStore.json]
    W --> F[Firebase Hosting]
    U --> AI[外部 AI 工具]
    AI --> M[八大模組 JSON]
    M --> W
    M --> P
```

## 9. 核心執行流程

1. 瀏覽器載入 `index.html`。
2. `app.js` 綁定 UI 事件。
3. `initData()` 讀取三個 JSON 資料檔。
4. 若 localStorage 有使用者自訂資料，優先使用 localStorage。
5. 使用者選擇主類別與情境。
6. `findIntentEntry()` 依情境 key 對應八大模組資料。
7. 使用者勾選模組項目並組合到預覽區。
8. 使用者可複製、個人化保存、設定維護或半自動匯入。
9. Service Worker 提供快取與離線能力。

```mermaid
flowchart TD
    A[開啟頁面] --> B[綁定事件]
    B --> C[讀取 JSON 資料]
    C --> D{localStorage 有資料?}
    D -->|有| E[使用本機資料]
    D -->|無| F[使用部署資料]
    E --> G[渲染類別與情境]
    F --> G
    G --> H[載入八大模組]
    H --> I[勾選與組合提示詞]
    I --> J[複製 / 維護 / 個人化 / 半自動匯入]
```

## 10. 主要模組與函式

| 模組／函式 | 所在檔案 | 主要責任 | 輸入 | 輸出 | 相依項目 |
| --- | --- | --- | --- | --- | --- |
| `initData()` | `app.js` | 載入 promptData、scenarioConfig、personalStore | JSON 檔與 localStorage | 前端 state | `fetchJson()`、`safeLocal()` |
| `findIntentEntry()` | `app.js` | 依情境文字尋找 scenario key | scenario | key/value | `state.scenarioConfig` |
| `getScenarioData()` | `app.js` | 取得八大模組資料並加入共通法律倫理 | scenario | module data | `findIntentEntry()` |
| `openMaintenanceDialog()` | `app.js` | 開啟 Web 設定維護 | 目前情境 | dialog | DOM |
| `applyMaint()` | `app.js` | 套用維護資料到 localStorage | 維護資料 | 更新 state | localStorage |
| `openSemiAutoDialog()` | `app.js` | 開啟半自動 JSON 產生器 | 預覽區內容 | dialog | `SemiAutoCore` |
| `applySemiJson()` | `app.js` | 將半自動模組合併到所選情境 | 八大模組草稿 | 更新 localStorage | `unique()` |
| `splitPromptToDraft()` | `semi-auto-core.js` | 關鍵字拆分提示詞 | 原始提示詞 | 八大模組 draft | 模組清單 |
| `guessCategoryScenario()` | `semi-auto-core.js` | 初步猜測類別與情境 | promptData、原始提示詞 | category/scenario/score | `scoreScenario()` |
| `buildScenarioJson()` | `semi-auto-core.js` | 產出合法 JSON | key、draft | JSON string | `JSON.stringify()` |
| `Show-SemiAutoImportDialog` | `PromptEditors-json-maintenance-clean.ps1` | 工具版半自動匯入視窗 | 外部 AI JSON | 更新情境設定 | WinForms、JSON |

## 11. 設定說明

| 設定 | 位置 | 預設值 / 目前值 | 說明 |
| --- | --- | --- | --- |
| Firebase project | `.firebaserc` | `prompteditors-2f11d` | Hosting 部署目標 |
| Hosting public | `firebase.json` | `.` | PWA 目錄根層即為 Hosting public |
| Service Worker cache | `sw.js` | `prompteditors-pwa-v18` | 更新靜態資源快取 |
| promptData localStorage key | `app.js` | `prompteditors.promptData.v1` | 使用者瀏覽器端分類資料 |
| scenario localStorage key | `app.js` | `prompteditors.scenarioConfig.v1` | 使用者維護後的情境資料 |
| personal localStorage key | `app.js` | `prompteditors.personalStore.v1` | 個人化提示詞庫 |
| OpenAI API Key | 已取消或被取代 | 不建議前端保存 | 不應寫入前端或文件 |

敏感資料不得提交或部署，例如 `fb-key.json`、API Key、個人憑證。

## 12. 操作指南

### 組合提示詞

1. 選擇主類別。
2. 選擇具體情境。
3. 切換八大模組分頁。
4. 勾選需要的模組項目。
5. 在綜合預覽區檢查內容。
6. 按 `複製`。

### 半自動匯入

1. 按 `半自動` 或工具版 `半自動匯入`。
2. 選擇要寫入的主類別與具體情境。
3. 複製 AI 拆解提示詞到外部 AI。
4. 將 AI 產生的八大模組 JSON 匯入或貼入。
5. 檢查八大模組內容。
6. 按 `套用到維護資料` 或 `套用到 ScenarioIntentConfig.json`。
7. 回主畫面重新選擇該情境確認新增項次。

### Web 維護資料

Web 版設定維護只會寫入瀏覽器 localStorage，不會直接改寫 Firebase Hosting 上的 JSON。若要永久保存，需匯出 JSON 後回到工具版或原始資料檔維護。

## 13. 權限與資訊安全

- 一般 Web 使用不需要系統管理員權限。
- Firebase deploy 需要具備該專案的 Firebase 權限。
- API Key 不可放在前端 JavaScript、localStorage 或公開檔案。
- `fb-key.json` 應排除部署與公開提交。
- 使用者匯入 JSON 時需檢查格式，避免不合法資料破壞 localStorage。
- 錯誤訊息不應暴露 API Key、檔案系統完整敏感路徑或憑證內容。

## 14. 日誌與錯誤處理

| 問題現象 | 可能原因 | 檢查方式 | 解決方式 |
| --- | --- | --- | --- |
| 初始化失敗 | JSON 檔路徑錯誤、快取舊版、部署缺檔 | 開啟 `app.js`、資料 JSON URL | 重新部署、清除 Service Worker、確認檔名大小寫 |
| 手機仍顯示 `127.0.0.1` | 舊版 `app.js` 被 Service Worker 快取 | 用版本網址開啟 | 移除 PWA 或開 `?v=20260713b` |
| AI 拆解失敗 | API quota、後端未啟動、CORS | 查看錯誤訊息 | 改用半自動外部 AI 流程 |
| 維護後重新開不見 | localStorage 與原始 JSON 混淆 | 檢查是否同一瀏覽器 | 匯出備份或回寫原始 JSON |

## 15. 測試方式

已執行測試：

```bat
cd /d D:\prompteditors-pwa-ai-redesign\prompteditors-pwa-ai
node tests/semi-auto-core.test.mjs
node tests/app-boot-failure.test.mjs
```

實際結果：兩項測試均無錯誤輸出，執行成功。

尚未見完整證據的測試：

- Windows WinForms GUI 自動化測試
- 多瀏覽器完整測試
- Firebase deploy 後自動化 smoke test
- 手機 PWA 安裝 / 移除 / 更新流程矩陣

## 16. 建置與發布

Web / PWA 版不需前端建置流程，屬靜態檔案部署。

部署：

```bat
cd /d D:\prompteditors-pwa-ai-redesign\prompteditors-pwa-ai
firebase deploy --only hosting --project prompteditors-2f11d
```

工具版封裝：

- `PromptEditors-json-maintenance-clean.exe` 已存在。
- 封裝命令與工具版本：待確認。

## 17. 部署與維運

部署前：

- 確認 `firebase.json` ignore 未排除必要檔案。
- 確認 `sw.js` cache 版本已更新。
- 確認 `app.js` 讀取正確資料檔。
- 確認 `fb-key.json` 不會被部署。

部署後：

- 開啟正式網址。
- 檢查 `app.js`、`sw.js`、`data/Scenario-Intent-Config.json` 可讀。
- 手機若仍讀舊版，先用版本網址更新 Service Worker。

## 18. 已知限制

- Web 版無法直接改寫 Firebase 上的原始 JSON。
- localStorage 屬單一瀏覽器資料，清除瀏覽資料可能消失。
- Service Worker 快取需嚴格控管版本。
- AI API 自動拆解已取消或被半自動流程取代。
- PowerShell 工具版仍以大型腳本為主，模組化不足。

## 19. 後續發展

短期：

- 補齊部署後 smoke test。
- 補強 localStorage 匯出與重設提示。
- 整理工具版封裝流程。

中期：

- 拆分 PowerShell UI 與資料處理邏輯。
- 建立資料合併與衝突檢查工具。
- 加入使用者操作文件與截圖。

長期：

- 規劃後端 API 與帳號同步。
- 建立多人維護與版本審核流程。
- 商品化前補齊授權、隱私與資安設計。

## 20. 授權、維護者與文件資訊

| 項目 | 內容 |
| --- | --- |
| 授權 | 待補充 |
| 維護者 | 待補充 |
| 文件日期 | 2026-08-02 |
| 文件來源 | 依目前專案檔案、本次對話紀錄與已執行測試整理 |
