# PromptEditors GitHub Pages 部署轉向設計

## 1. 目標

將 PromptEditors 專案由目前以 Firebase Hosting 為主的部署方式，轉向以 Git 與 GitHub Pages 為主的版本控管與靜態網站部署流程。短期保留 Firebase 相關檔案作為回退參考，待 GitHub Pages 驗證穩定後再移除。

## 2. 現況

- 專案根目錄：`D:\prompteditors-pwa-ai-redesign`
- PWA 靜態網站目錄：`prompteditors-pwa-ai/`
- 目前正式部署設定：`prompteditors-pwa-ai/firebase.json`、`.firebaserc`
- 目前 `.git` 是空目錄，`git status` 回報不是有效 Git repository。
- 專案內存在敏感或不應部署檔案：
  - `prompteditors-pwa-ai/fb-key.json`
  - `.firebase/`
  - Firebase debug / cache 檔
  - 本機 server：`local-ai-server.mjs`
- PWA 為靜態前端，可直接由 GitHub Pages 部署。

## 3. 採用方案

採用 GitHub Pages 作為新部署目標：

1. 初始化根目錄 Git repository。
2. 建立根目錄 `.gitignore`，排除敏感檔、快取檔、暫存檔與本機部署憑證。
3. 建立 `.github/workflows/deploy-pages.yml`。
4. GitHub Actions 只上傳 `prompteditors-pwa-ai/` 作為 Pages artifact。
5. 在 Pages artifact 前排除 Firebase、本機 server、測試、functions、docs 與敏感檔案。
6. 補充 `GITHUB-PAGES-DEPLOYMENT.md`，說明部署、驗證與 Firebase 退場流程。

## 4. 暫不移除的項目

以下先保留，避免一次切換後失去回復能力：

- `prompteditors-pwa-ai/firebase.json`
- `prompteditors-pwa-ai/.firebaserc`
- `prompteditors-pwa-ai/functions/`
- `prompteditors-pwa-ai/local-ai-server.mjs`

這些項目會在文件中標示為舊部署 / 開發輔助項目，不進入 GitHub Pages artifact。

## 5. GitHub Pages artifact 內容

GitHub Pages 應部署下列靜態網站必要檔：

- `index.html`
- `app.js`
- `styles.css`
- `sw.js`
- `manifest.json`
- `icon.svg`
- `semi-auto-core.js`
- `semi-auto-ui.js`
- `ai-split-ui.js`
- `manual-module-import-ui.js`
- `manual-ai-workflow-ui.js`
- `data/prompt-data.json`
- `data/Scenario-Intent-Config.json`
- `data/scenario-intent-config.json`
- `data/personal-prompt-store.json`

不部署：

- `fb-key.json`
- `firebase.json`
- `.firebaserc`
- `.firebase/`
- `functions/`
- `tests/`
- `docs/`
- `local-ai-server.mjs`
- `*.log`

## 6. Service Worker 與路徑策略

目前 PWA 檔案使用相對路徑，例如：

- `app.js`
- `sw.js`
- `data/Scenario-Intent-Config.json`

此設計適合 GitHub Pages 專案頁，例如：

```text
https://<github-user>.github.io/<repo-name>/
```

但需注意：

- Service Worker scope 會落在 repo path 下。
- 若未來從 Firebase 根網域搬到 GitHub Pages 子路徑，必須測試安裝、離線與 JSON fetch 是否正常。
- 若 repo 使用自訂網域，路徑風險較低。

## 7. GitHub Actions 設計

Workflow 觸發條件：

- push 到 `main`
- 手動 `workflow_dispatch`

流程：

1. Checkout repository。
2. 建立 `dist/`。
3. 複製 `prompteditors-pwa-ai/` 中的靜態必要檔到 `dist/`。
4. 執行 Node 測試：
   - `node tests/semi-auto-core.test.mjs`
   - `node tests/app-boot-failure.test.mjs`
5. 上傳 `dist/` 為 Pages artifact。
6. 部署到 GitHub Pages。

## 8. 權限與安全

Workflow 權限：

```yaml
permissions:
  contents: read
  pages: write
  id-token: write
```

安全要求：

- 不將 Firebase service account、API Key 或本機憑證提交到 Git。
- `.gitignore` 明確排除 `fb-key.json`、`.env`、`.firebase/`。
- GitHub Pages artifact 不包含 `functions/`、`local-ai-server.mjs` 或測試檔。

## 9. 驗證方式

本機驗證：

```bat
cd /d D:\prompteditors-pwa-ai-redesign\prompteditors-pwa-ai
node tests/semi-auto-core.test.mjs
node tests/app-boot-failure.test.mjs
```

GitHub Pages 驗證：

1. 開啟 Pages 網址。
2. 確認主類別與具體情境可載入。
3. 確認八大模組可切換。
4. 確認半自動匯入視窗可開啟。
5. 確認 `data/Scenario-Intent-Config.json` 可讀。
6. 確認手機瀏覽器可開啟。

## 10. 需要使用者介入的事項

以下無法由本機檔案修改完全代替：

- 建立或指定 GitHub repository。
- 確認 GitHub 登入與 push 權限。
- 首次 push 到 GitHub。
- 在 GitHub repository 啟用 Pages，來源選擇 GitHub Actions。
- 提供最終 GitHub Pages URL。
- 若要保留原 Firebase 網址，需另外設定自訂網域或轉址，這不屬於 GitHub Pages 預設能力。

## 11. 實作範圍

下一步實作將包含：

- 修復目前空 `.git` 造成的非有效 repository 狀態。
- 初始化 Git。
- 建立根目錄 `.gitignore`。
- 建立 GitHub Pages workflow。
- 建立 GitHub Pages 部署說明。
- 更新 README / RELEASE-CHECKLIST 中 Firebase 轉向 GitHub Pages 的說明。
- 執行既有 Node 測試。
- 列出需要使用者完成的 GitHub 遠端與 Pages 設定。

## 12. 不在本次範圍

- 不刪除 Firebase 設定檔。
- 不改寫 PWA 主要功能。
- 不重新啟用 OpenAI API 自動拆解。
- 不建立新的後端。
- 不自動上傳到 GitHub，除非使用者環境已具備有效授權且明確同意。
