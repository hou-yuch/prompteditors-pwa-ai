# GitHub Pages 部署轉向說明

## 1. 目的

本專案後續部署方向改以 Git / GitHub Pages 為主。Firebase Hosting 先保留為舊部署與回退參考，待 GitHub Pages 驗證穩定後再移除。

## 2. 目前部署架構

| 項目 | 狀態 | 說明 |
| --- | --- | --- |
| Firebase Hosting | 過渡期保留 | 目前設定仍在 `prompteditors-pwa-ai/firebase.json`。 |
| GitHub Pages | 新目標 | 由 `.github/workflows/deploy-pages.yml` 自動部署。 |
| 部署來源 | 已設定 | GitHub Actions 複製 `prompteditors-pwa-ai/` 必要靜態檔到 `dist/`。 |
| 敏感檔案 | 已排除 | `fb-key.json`、`.firebase/`、`.env` 不應進入 Git 或 Pages artifact。 |

## 3. GitHub Pages 部署內容

會部署：

```text
index.html
app.js
styles.css
sw.js
manifest.json
icon.svg
semi-auto-core.js
semi-auto-ui.js
ai-split-ui.js
manual-module-import-ui.js
manual-ai-workflow-ui.js
data/prompt-data.json
data/Scenario-Intent-Config.json
data/scenario-intent-config.json
data/personal-prompt-store.json
```

不會部署：

```text
fb-key.json
firebase.json
.firebaserc
.firebase/
functions/
tests/
docs/
local-ai-server.mjs
*.log
```

## 4. 首次 Git 初始化

目前專案根目錄有一個空的 `.git` 目錄，但不是有效 Git repository。若 `git status` 顯示：

```text
fatal: not a git repository
```

請先在本機 `cmd` 或 PowerShell 執行：

```bat
cd /d D:\prompteditors-pwa-ai-redesign
rmdir .git
git init
git branch -M main
```

> 注意：只在確認 `.git` 是空目錄時才執行 `rmdir .git`。若 `.git` 內已有內容，不要刪除。

也可以直接執行本專案提供的安全初始化批次檔：

```bat
cd /d D:\prompteditors-pwa-ai-redesign
Init-GitHubPages-Repo.bat
```

此批次檔只會在 `.git` 是空目錄時移除它；若 `.git` 不是空目錄，會保留並提示人工檢查。

## 5. 建立 GitHub Repository

1. 到 GitHub 建立新 repository。
2. 建議名稱可用：

```text
prompteditors
```

或：

```text
prompteditors-pwa
```

3. 不要在 GitHub 建立時自動新增 README、`.gitignore` 或 License，避免和本機檔案衝突。

## 6. 首次提交與推送

請將 `<你的帳號>` 與 `<你的repo>` 替換成實際值：

```bat
cd /d D:\prompteditors-pwa-ai-redesign
git add .
git commit -m "chore: prepare GitHub Pages deployment"
git remote add origin https://github.com/<你的帳號>/<你的repo>.git
git push -u origin main
```

若 `git commit` 提示未設定身分，先設定：

```bat
git config --global user.name "你的名稱"
git config --global user.email "你的Email"
```

## 7. 啟用 GitHub Pages

在 GitHub repository：

```text
Settings -> Pages -> Build and deployment -> Source -> GitHub Actions
```

之後每次 push 到 `main`，GitHub Actions 會自動測試並部署 Pages。

## 8. 部署後驗證

假設 repo 名稱為 `prompteditors`，Pages URL 通常是：

```text
https://<你的帳號>.github.io/prompteditors/
```

請檢查：

```text
https://<你的帳號>.github.io/<你的repo>/
https://<你的帳號>.github.io/<你的repo>/app.js
https://<你的帳號>.github.io/<你的repo>/sw.js
https://<你的帳號>.github.io/<你的repo>/data/Scenario-Intent-Config.json
```

操作驗證：

1. 主類別可載入。
2. 具體情境可切換。
3. 八大模組可顯示。
4. 半自動匯入視窗可開啟。
5. 手機可開啟 Pages URL。

## 9. Firebase 退場建議

短期：

- 保留 Firebase Hosting。
- GitHub Pages 驗證穩定。
- 文件標示 Firebase 為舊部署。

中期：

- 若所有使用者改用 GitHub Pages 或自訂網域，停止 Firebase deploy。
- 移除 Firebase service account 與相關敏感檔。

長期：

- 移除或封存：
  - `firebase.json`
  - `.firebaserc`
  - `.firebase/`
  - Firebase Functions 相關流程

## 10. 注意事項

- GitHub Pages 專案頁通常在子路徑下，例如 `/prompteditors/`。
- 本專案目前使用相對路徑，適合 GitHub Pages 專案頁。
- Service Worker scope 會限制在 repo 子路徑下，這是正常行為。
- 若要維持舊 Firebase 網址，需要另外處理自訂網域或轉址，GitHub Pages 不會自動接管 Firebase 網址。
