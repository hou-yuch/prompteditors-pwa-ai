# ARCHITECTURE.md

## 1. 架構目標

PromptEditors 的架構目標是以低部署成本提供結構化提示詞編輯能力，並同時支援：

- Windows 本機工具版
- Web / PWA 教學與模擬版
- 使用者個人化保存
- 半自動 AI 輔助匯入
- Firebase Hosting 靜態部署

## 2. 整體架構

```mermaid
flowchart LR
    User[使用者] --> Desktop[Windows 工具版]
    User --> PWA[Web / PWA 版]

    Desktop --> PS[PowerShell WinForms]
    PS --> RootScenario[ScenarioIntentConfig.json]
    PS --> RootPersonal[PersonalPromptStore.json]

    PWA --> HTML[index.html]
    HTML --> App[app.js]
    App --> Core[semi-auto-core.js]
    App --> Local[localStorage]
    App --> Data[data/*.json]
    PWA --> SW[sw.js]
    PWA --> Firebase[Firebase Hosting]

    User --> ExternalAI[外部 AI]
    ExternalAI --> ModuleJson[八大模組 JSON]
    ModuleJson --> PWA
    ModuleJson --> Desktop
```

## 3. 元件責任

| 元件 | 責任 |
| --- | --- |
| `PromptEditors-json-maintenance-clean.ps1` | Windows 工具版主要邏輯與 WinForms UI。 |
| `PromptEditors-json-maintenance.bat` | 啟動 PowerShell 工具，含批次檔包裝。 |
| `index.html` | Web / PWA UI 結構。 |
| `app.js` | 前端主流程、資料載入、UI 事件、localStorage 維護。 |
| `semi-auto-core.js` | 半自動拆解、分類猜測、JSON 產生核心邏輯。 |
| `manual-ai-workflow-ui.js` | 外部 AI 拆解提示詞與匯入流程輔助。 |
| `manual-module-import-ui.js` | 匯入 AI 模組 JSON 的 UI 輔助。 |
| `ai-split-ui.js` | AI 後端拆解流程 UI，現非主要路徑。 |
| `sw.js` | PWA 快取與離線策略。 |
| `firebase.json` | Firebase Hosting 部署與快取 header 設定。 |
| `data/*.json` | Web 版初始資料來源。 |

## 4. 資料流

```mermaid
sequenceDiagram
    participant U as 使用者
    participant W as Web UI
    participant A as app.js
    participant D as data JSON
    participant L as localStorage

    U->>W: 開啟網頁
    W->>A: boot()
    A->>D: fetch prompt-data / scenario config / personal store
    A->>L: 檢查是否有本機覆寫資料
    A->>W: 渲染類別、情境、模組
    U->>W: 勾選模組
    W->>A: buildPrompt()
    A->>W: 更新綜合預覽
    U->>W: 維護或半自動匯入
    W->>L: 儲存更新後資料
```

## 5. 半自動匯入架構

```mermaid
flowchart TD
    A[使用者準備原始提示詞] --> B[複製 AI 拆解提示詞]
    B --> C[外部 AI 產生八大模組 JSON]
    C --> D[匯入 PromptEditors]
    D --> E[使用者選類別與情境]
    E --> F[檢查八大模組文字框]
    F --> G[套用到維護資料]
    G --> H[合併到 localStorage 或 ScenarioIntentConfig.json]
```

## 6. 安全邊界

| 邊界 | 說明 |
| --- | --- |
| 前端與 API Key | API Key 不應進入前端。 |
| Web 與原始 JSON | Web 只能讀部署資料，不能直接寫 Hosting 檔案。 |
| localStorage | 屬使用者瀏覽器端資料，需匯出備份。 |
| Firebase deploy | 需具備專案部署權限。 |
| 工具版檔案寫入 | 寫入本機 JSON，應備份後操作。 |

## 7. 部署架構

```mermaid
flowchart TD
    Dev[本機 prompteditors-pwa-ai] --> CLI[firebase deploy]
    CLI --> Hosting[Firebase Hosting prompteditors-2f11d]
    Hosting --> URL[https://prompteditors-2f11d.web.app]
    URL --> Browser[使用者瀏覽器]
    Browser --> SW[Service Worker v18]
    Browser --> LS[localStorage]
```

## 8. 架構限制

- 靜態 Hosting 不提供伺服器端資料寫入。
- localStorage 不適合多人共享資料。
- Service Worker 會提高離線能力，也會提高快取更新複雜度。
- 工具版 PowerShell 腳本仍未完全模組化。
- AI API 若要正式化，需新增後端代理。

## 9. 擴充原則

- 八大模組名稱需保持一致。
- 新增功能前先確認 Web 與工具版資料格式相容。
- 任何部署異動都要同步更新 Service Worker cache 版本。
- 任何匯入流程都應採合併而非覆蓋，除非使用者明確選擇覆蓋。
- 涉及 API Key 的功能只能放在後端。
