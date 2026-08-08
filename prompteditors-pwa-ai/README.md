# PromptEditors PWA 離線手機版

此資料夾是由 Windows PowerShell 版 PromptEditors 重作的 PWA 原型。

## 啟動方式

PWA 需透過 HTTP/HTTPS 執行，不建議直接用 file:// 開啟。

目前測試伺服器：

```text
http://127.0.0.1:4173/
```

若要自行啟動，可在此資料夾開任一靜態 HTTP server。

## 資料來源

- `data/prompt-data.json`：由 `PromptEditors-json-maintenance-clean.ps1` 的 `$Script:PromptData` 抽出。
- `data/scenario-intent-config.json`：由 `ScenarioIntentConfig.json` 複製整理。
- `data/personal-prompt-store.json`：由 `PersonalPromptStore.json` 複製整理。

## 手機版儲存行為

瀏覽器不能直接覆寫原始 JSON 檔，因此手機版會將設定維護與個人化資料存到 localStorage。

需要永久保存或同步到 Windows 版時，請使用畫面中的「匯入匯出」功能。

## 已實作功能

- 主類別 / 具體情境選擇
- 八大提示詞模組切換
- 勾選後組合到綜合預覽區
- 綜合預覽區手動修訂
- 複製提示詞
- 個人化提示詞儲存 / 載入 / 刪除
- 情境 JSON 覆寫資料維護
- 情境設定與個人化資料匯入 / 匯出
- Service Worker 離線快取
- PWA manifest

## 後續建議

- 加入搜尋情境與個人化提示詞
- 加入標籤與常用收藏
- 增加資料重設功能
- 若要正式上線，建議部署到 HTTPS 靜態網站或內部 Web Server
