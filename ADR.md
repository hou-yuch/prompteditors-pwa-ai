# ADR.md

## ADR-001：採用八大模組作為提示詞資料模型

- 狀態：已採用
- 背景：提示詞內容若只有自由文字，不利於教學、重用與維護。
- 決策：固定使用角色、背景、任務、限制、格式、語氣、法律、倫理。
- 影響：Web、工具版、JSON、半自動匯入都必須使用相同模組名稱。
- 風險：部分提示詞不容易分類，需要人工判斷。

## ADR-002：Web 版採用靜態 PWA 與 localStorage

- 狀態：已採用
- 背景：需要低成本部署並支援手機使用。
- 決策：使用 HTML / CSS / JavaScript / Service Worker，使用 localStorage 保存使用者端維護資料。
- 影響：不需後端即可運作，但不能直接改寫 Hosting 上的 JSON。
- 風險：使用者清除瀏覽器資料會遺失個人化與維護內容。

## ADR-003：Firebase Hosting 維持原專案網址

- 狀態：已採用
- 背景：舊版網址已分享給外部使用者。
- 決策：繼續部署到 `prompteditors-2f11d`。
- 影響：原網址不變，但需處理舊 Service Worker 快取。
- 風險：已安裝 PWA 的手機可能需手動更新或移除舊版。

## ADR-004：半自動匯入取代必要 AI API

- 狀態：已採用
- 背景：AI API 自動拆解遇到 API Key、quota、後端啟動與安全問題。
- 決策：使用者到外部 AI 產生八大模組 JSON，再匯入 PromptEditors。
- 影響：降低系統依賴與金鑰風險。
- 風險：流程多一步人工操作，需清楚操作說明。

## ADR-005：Service Worker 首頁優先網路

- 狀態：已採用
- 背景：手機端曾因舊快取持續載入舊版 `app.js`。
- 決策：navigation request 優先 fetch 網路，失敗才回快取。
- 影響：原網址較容易取得新版首頁。
- 風險：離線首次載入需依快取狀態。

## ADR-006：保留大小寫兩種 scenario config 檔名

- 狀態：已採用
- 背景：Windows 對檔名大小寫不敏感，Firebase Hosting 敏感。
- 決策：`app.js` 讀 `data/Scenario-Intent-Config.json`，並保留 `data/scenario-intent-config.json` 相容副本。
- 影響：降低部署差異造成初始化失敗的風險。
- 風險：兩份檔案需保持同步。
