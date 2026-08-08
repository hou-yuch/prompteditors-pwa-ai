# TROUBLESHOOTING.md

## 1. Web 版顯示初始化失敗

### 症狀

開啟正式站後顯示初始化失敗。

### 可能原因

- JSON 資料檔未部署。
- `app.js` 讀取的檔名與 Hosting 實際檔名大小寫不一致。
- 手機或瀏覽器仍使用舊 Service Worker。

### 診斷步驟

開啟以下網址：

```text
https://prompteditors-2f11d.web.app/app.js
https://prompteditors-2f11d.web.app/sw.js
https://prompteditors-2f11d.web.app/data/Scenario-Intent-Config.json
```

檢查：

- `app.js` 是否讀取 `data/Scenario-Intent-Config.json`
- `sw.js` 是否包含 `prompteditors-pwa-v18`
- JSON 是否可直接顯示

### 修正方式

重新部署：

```bat
cd /d D:\prompteditors-pwa-ai-redesign\prompteditors-pwa-ai
firebase deploy --only hosting --project prompteditors-2f11d
```

### 驗證方法

開啟：

```text
https://prompteditors-2f11d.web.app/
```

若手機仍失敗，開：

```text
https://prompteditors-2f11d.web.app/?v=20260713b
```

## 2. 手機仍要求開啟 `127.0.0.1:4173`

### 症狀

筆電正常，但手機仍顯示舊錯誤訊息。

### 原因

手機仍執行舊版 `app.js`，通常是 PWA 或 Service Worker 快取未更新。

### 修正方式

1. 先用版本網址開啟：

```text
https://prompteditors-2f11d.web.app/?v=20260713b
```

2. 若是已安裝 PWA，先從手機桌面移除舊版 PromptEditors。
3. 再用瀏覽器重新開原網址。

### 避免方式

- 每次發布更新 `sw.js` cache 版本。
- `firebase.json` 對 `/`、`index.html`、`sw.js` 設定 no-cache。

## 3. 半自動匯入後主畫面看不到新增項次

### 症狀

已匯入 AI 模組 JSON，但回主畫面沒有看到新增內容。

### 可能原因

- 只按了 `產出 JSON`，尚未按 `套用到維護資料`。
- 寫入的情境不是目前主畫面選取的情境。
- Web 版資料寫入 localStorage，但使用了不同瀏覽器或清除了網站資料。

### 修正方式

1. 在半自動匯入視窗確認主類別與具體情境。
2. 匯入 AI 模組 JSON。
3. 檢查八大模組文字框。
4. 按 `套用到維護資料`。
5. 回主畫面重新選同一情境。

## 4. AI 自動拆解失敗

### 症狀

出現：

```text
Failed to fetch
AI 後端未啟動
You exceeded your current quota
```

### 原因

- 本機 AI server 未啟動。
- Firebase emulator 未啟動。
- API quota 超額。
- API Key 未設定或無效。

### 修正方式

目前建議不用 API Key 流程，改用半自動模式：

1. 按 `AI 拆解提示詞`。
2. 到外部 AI 貼上提示詞。
3. 將 AI 產生的八大模組 JSON 匯入。

## 5. Web 版維護後資料會不會改原始 JSON

### 答案

不會。

Web 版維護資料存在使用者瀏覽器 localStorage。若要永久保存，需匯出 JSON，再由工具版或原始資料檔維護流程回寫。

## 6. Firebase deploy 後仍看不到新版

### 可能原因

- 部署目錄不是 `prompteditors-pwa-ai/`。
- 未指定正確 project。
- 手機端仍被舊 Service Worker 控制。

### 正確部署指令

```bat
cd /d D:\prompteditors-pwa-ai-redesign\prompteditors-pwa-ai
firebase deploy --only hosting --project prompteditors-2f11d
```

### 成功訊息

需看到類似：

```text
Deploy complete!
Hosting URL: https://prompteditors-2f11d.web.app
```
