# RELEASE-CHECKLIST.md

## 1. 發布前檢查

- [ ] 已確認本次修改範圍。
- [ ] 已確認沒有不必要的敏感檔案。
- [ ] 已確認 `fb-key.json` 不會被部署。
- [ ] 已確認 `firebase.json` ignore 規則正確。
- [ ] 已確認 `app.js` 讀取正確資料檔。
- [ ] 已確認 `data/Scenario-Intent-Config.json` 存在。
- [ ] 已確認 `app.js` 讀取 `data/Scenario-Intent-Config.json`，且該檔案存在。
- [ ] 已更新 `sw.js` cache 版本。
- [ ] 已確認 `index.html` 靜態資源版本參數需要時已更新。
- [ ] 已確認 `firebase.json` headers 保留 no-cache 設定。
- [ ] 已確認 `.github/workflows/deploy-pages.yml` 只部署安全靜態檔。
- [ ] 已確認 GitHub Pages artifact 不包含 `fb-key.json`、`firebase.json`、`.firebaserc`、`functions/`、`tests/`、`docs/`、`local-ai-server.mjs`。
- [ ] 若本機 `.git` 是空目錄且 `git status` 失敗，已執行 `Init-GitHubPages-Repo.bat` 修復。

## 2. 測試

執行：

```bat
cd /d D:\prompteditors-pwa-ai-redesign\prompteditors-pwa-ai
node tests/semi-auto-core.test.mjs
node tests/app-boot-failure.test.mjs
```

檢查：

- [ ] `semi-auto-core.test.mjs` 通過。
- [ ] `app-boot-failure.test.mjs` 通過。
- [ ] Web 本機測試可載入。
- [ ] 筆電正式站可載入。
- [ ] 手機正式站可載入。
- [ ] 半自動匯入可套用到所選情境。
- [ ] 設定維護可新增、更新、刪除。
- [ ] 個人化可儲存、載入、刪除。

## 3. GitHub Pages 部署

推送到 GitHub 後，由 GitHub Actions 自動部署。首次設定請確認：

```text
GitHub repo -> Settings -> Pages -> Build and deployment -> Source: GitHub Actions
```

本機首次推送範例：

```bat
cd /d D:\prompteditors-pwa-ai-redesign
Init-GitHubPages-Repo.bat
git remote add origin https://github.com/<你的帳號>/<你的repo>.git
git push -u origin main
```

部署成功需在 GitHub Actions 看到 workflow 通過，並取得 Pages URL。

## 4. GitHub Pages 部署後驗證

開啟：

```text
https://<你的帳號>.github.io/<你的repo>/
https://<你的帳號>.github.io/<你的repo>/app.js
https://<你的帳號>.github.io/<你的repo>/sw.js
https://<你的帳號>.github.io/<你的repo>/data/Scenario-Intent-Config.json
```

檢查：

- [ ] 首頁正常顯示。
- [ ] 主類別與具體情境可載入。
- [ ] 八大模組可切換。
- [ ] 半自動匯入視窗可開啟。
- [ ] JSON 資料檔可直接讀取。
- [ ] 手機瀏覽器可開啟 Pages URL。

## 5. Firebase 舊部署驗證

開啟：

```text
https://prompteditors-2f11d.web.app/
https://prompteditors-2f11d.web.app/app.js
https://prompteditors-2f11d.web.app/sw.js
https://prompteditors-2f11d.web.app/data/Scenario-Intent-Config.json
```

檢查：

- [ ] 首頁正常顯示。
- [ ] `app.js` 不含舊的 `127.0.0.1` 初始化失敗訊息。
- [ ] `sw.js` cache 版本為預期版本。
- [ ] JSON 資料檔可直接讀取。
- [ ] 手機若讀舊版，可用 `?v=20260713b` 更新。

## 6. 回復程序

目前已知備份：

```text
backup/ScenarioIntentConfig_20260624_141730.backup.json
backup/ScenarioIntentConfig_20260710_172323.backup.json
```

回復方式待補：

- [ ] Firebase Hosting 上一版回復方式。
- [ ] 工具版 exe 回復方式。
- [ ] Web 資料檔回復方式。

## 7. 文件

- [x] `README.md` 已更新。
- [x] `DEVELOPMENT-HISTORY.md` 已建立。
- [x] `CHANGELOG.md` 已建立。
- [x] `TROUBLESHOOTING.md` 已建立。
- [x] `ARCHITECTURE.md` 已建立。
- [x] `ADR.md` 已建立。
- [x] `RELEASE-CHECKLIST.md` 已建立。
- [x] `GITHUB-PAGES-DEPLOYMENT.md` 已建立。

## 8. 發布判斷

發布前必須至少完成：

- [ ] Node 測試通過。
- [ ] GitHub Actions 部署成功。
- [ ] GitHub Pages 筆電瀏覽器正常。
- [ ] GitHub Pages 手機瀏覽器正常或已確認更新方式。
- [ ] 沒有敏感資料被部署。
