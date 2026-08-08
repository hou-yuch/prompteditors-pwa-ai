# PromptEditors PWA AI Redesign 開發討論紀錄

## 專案目的

在保留原始穩定版 `prompteditors-pwa` 的前提下，另開發 `prompteditors-pwa-ai-redesign`，用於探索 AI 輔助解析提示詞、自動產生 JSON、個人化提示詞沉澱與後續商品化架構。

## 版本分工

| 專案 | 用途 | 建議 Port |
|---|---|---:|
| `prompteditors-pwa` | 穩定版 / 展示版 / 可回退版本 | 4173 |
| `prompteditors-pwa-ai-redesign` | AI 解析、自動生成 JSON、新 UI/資料流程測試 | 4174 |

手機測試時：

- 穩定版：`http://192.168.0.102:4173/`
- AI 開發版：`http://192.168.0.102:4174/`

## 現有資料來源

本開發版由穩定版複製而來，保留既有 PWA 架構與資料檔：

- `data/prompt-data.json`：主類別與情境清單，來源為 PowerShell 版 `$Script:PromptData`。
- `data/scenario-intent-config.json`：情境提示詞模板，對應八大模組。
- `data/personal-prompt-store.json`：個人化提示詞庫。

## 既有 PWA 功能

- 主類別 / 具體情境選擇
- 八大提示詞模組：角色、背景、任務、限制、格式、語氣、法律、倫理
- 勾選提示詞並組合到綜合預覽區
- 綜合預覽區可手動修訂
- 複製提示詞
- 個人化提示詞儲存 / 載入 / 刪除
- 設定維護
- JSON 匯入 / 匯出
- Service Worker 離線快取

## AI Redesign 需求構想

### 核心需求

使用者輸入一段完整提示詞後，系統可輔助轉換為結構化 JSON。

流程建議：

1. 使用者貼上一段提示詞。
2. 選擇輸出目的：轉成情境模板，或存成個人化提示詞。
3. 系統分析並產出建議 Category、Scenario、八大模組與 JSON 預覽。
4. 使用者檢查與修正。
5. 確認後套用到瀏覽器 localStorage。
6. 可匯出 JSON 供 Windows 版或正式資料庫使用。

### 初版建議

先做「半自動版」，不直接串 AI：

- 使用者貼提示詞。
- 系統用關鍵字初步猜 Category / Scenario。
- 使用者手動調整分類。
- 使用者確認八大模組內容。
- 產出合法 JSON。

再升級為「AI 自動解析版」。

### AI 平台架構建議

若要串 AI API，不建議把 API Key 放在 PWA 前端。

建議架構：

```text
PWA 前端 -> 後端 API 代理 -> AI 平台 -> 回傳 JSON
```

原因：API Key 不暴露、可控管用量、可加入授權與稽核，較適合商品化。

## JSON 輸出格式建議

### 情境模板

```json
{
  "商業提案|簡報架構": {
    "角色": [],
    "背景": [],
    "任務": [],
    "限制": [],
    "格式": [],
    "語氣": [],
    "法律": [],
    "倫理": []
  }
}
```

### 個人化提示詞

```json
{
  "Version": 1,
  "Items": [
    {
      "Id": "guid",
      "Title": "AI 工作效率簡報實戰版",
      "Category": "5. 【簡報大綱與架構】",
      "Scenario": "商業提案簡報架構設計",
      "CreatedAt": "2026-07-08 10:00:00",
      "UpdatedAt": "2026-07-08 10:00:00",
      "PromptText": "完整提示詞內容"
    }
  ]
}
```

## 風險與限制

- PWA 無法直接改寫硬碟原始 JSON，只能寫入 localStorage 或透過匯出 JSON 下載。
- 若要直接寫入檔案，需加後端 Server 或桌面封裝。
- AI 自動分類可能錯誤，正式寫入前必須提供人工確認。
- API Key 不可放在前端。
- Service Worker 快取需注意版本號，避免穩定版與開發版快取混淆。

## 下一階段工作建議

1. 在 AI 開發版加入「AI 解析提示詞」畫面。
2. 建立輸入區、分類選擇、八模組結果預覽區。
3. 先做離線規則式分類與 JSON 產生。
4. 確認流程後，再新增後端 AI API 代理。
5. 加入匯出結果，供 Windows 版回灌。
