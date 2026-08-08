# GitHub Pages Migration Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Move PromptEditors toward Git-based version control and GitHub Pages deployment while keeping Firebase as a temporary fallback.

**Architecture:** The repository root owns version control, documentation, and GitHub Actions. The static PWA remains under `prompteditors-pwa-ai/`; GitHub Actions builds a safe `dist/` artifact containing only deployable static assets.

**Tech Stack:** Git, GitHub Actions, GitHub Pages, Node.js tests, static HTML/CSS/JavaScript PWA.

## Global Constraints

- Do not delete Firebase files in this migration.
- Do not deploy `fb-key.json`, `.firebase/`, `functions/`, `tests/`, `docs/`, `local-ai-server.mjs`, or logs to GitHub Pages.
- Do not put API keys or Firebase service credentials in Git.
- Keep `prompteditors-pwa-ai/` as the source static website directory.
- Existing Node tests must pass after changes.

---

### Task 1: Repair Git Initialization Boundary

**Files:**
- Modify filesystem state: `D:\prompteditors-pwa-ai-redesign\.git`
- Create if missing: `.gitignore`

**Interfaces:**
- Consumes: Current project root at `D:\prompteditors-pwa-ai-redesign`.
- Produces: A valid local Git repository and root ignore policy.

- [ ] **Step 1: Confirm `.git` is an empty invalid directory**

Run:

```bat
git status --short
```

Expected before repair: `fatal: not a git repository`.

- [ ] **Step 2: Remove only the empty invalid `.git` directory**

Safety rule: remove `.git` only if it is a directory and contains zero entries.

- [ ] **Step 3: Initialize Git**

Run:

```bat
git init
git branch -M main
```

- [ ] **Step 4: Create root `.gitignore`**

Root `.gitignore` must exclude:

```gitignore
# Secrets and credentials
*.env
.env
**/fb-key.json
**/*service-account*.json
**/*secret*.json

# Firebase local cache and debug logs
**/.firebase/
firebase-debug.log*
*.log

# Dependencies and caches
**/node_modules/
**/.npm/
**/.cache/

# Local runtime
**/pids/
*.pid
*.pid.lock

# Generated deployment artifact
dist/

# OS/editor noise
Thumbs.db
Desktop.ini
.DS_Store
```

- [ ] **Step 5: Verify Git status works**

Run:

```bat
git status --short
```

Expected: file list, not fatal error.

### Task 2: Add GitHub Pages Deployment Workflow

**Files:**
- Create: `.github/workflows/deploy-pages.yml`

**Interfaces:**
- Consumes: `prompteditors-pwa-ai/` static source.
- Produces: GitHub Pages artifact from `dist/`.

- [ ] **Step 1: Create workflow directory**

Create:

```text
.github/workflows/
```

- [ ] **Step 2: Add deployment workflow**

Workflow content:

```yaml
name: Deploy PromptEditors PWA to GitHub Pages

on:
  push:
    branches:
      - main
  workflow_dispatch:

permissions:
  contents: read
  pages: write
  id-token: write

concurrency:
  group: pages
  cancel-in-progress: false

jobs:
  test-and-build:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: 20

      - name: Run PWA tests
        working-directory: prompteditors-pwa-ai
        run: |
          node tests/semi-auto-core.test.mjs
          node tests/app-boot-failure.test.mjs

      - name: Prepare Pages artifact
        shell: bash
        run: |
          rm -rf dist
          mkdir -p dist
          cp prompteditors-pwa-ai/index.html dist/
          cp prompteditors-pwa-ai/app.js dist/
          cp prompteditors-pwa-ai/styles.css dist/
          cp prompteditors-pwa-ai/sw.js dist/
          cp prompteditors-pwa-ai/manifest.json dist/
          cp prompteditors-pwa-ai/icon.svg dist/
          cp prompteditors-pwa-ai/semi-auto-core.js dist/
          cp prompteditors-pwa-ai/semi-auto-ui.js dist/
          cp prompteditors-pwa-ai/ai-split-ui.js dist/
          cp prompteditors-pwa-ai/manual-module-import-ui.js dist/
          cp prompteditors-pwa-ai/manual-ai-workflow-ui.js dist/
          mkdir -p dist/data
          cp prompteditors-pwa-ai/data/prompt-data.json dist/data/
          cp prompteditors-pwa-ai/data/Scenario-Intent-Config.json dist/data/
          cp prompteditors-pwa-ai/data/scenario-intent-config.json dist/data/
          cp prompteditors-pwa-ai/data/personal-prompt-store.json dist/data/

      - name: Setup Pages
        uses: actions/configure-pages@v5

      - name: Upload artifact
        uses: actions/upload-pages-artifact@v3
        with:
          path: dist

  deploy:
    environment:
      name: github-pages
      url: ${{ steps.deployment.outputs.page_url }}
    runs-on: ubuntu-latest
    needs: test-and-build
    steps:
      - name: Deploy to GitHub Pages
        id: deployment
        uses: actions/deploy-pages@v4
```

- [ ] **Step 3: Verify excluded files are not copied**

Confirm workflow does not copy:

```text
fb-key.json
firebase.json
.firebaserc
.firebase/
functions/
tests/
docs/
local-ai-server.mjs
```

### Task 3: Add GitHub Pages Deployment Documentation

**Files:**
- Create: `GITHUB-PAGES-DEPLOYMENT.md`
- Modify: `README.md`
- Modify: `RELEASE-CHECKLIST.md`

**Interfaces:**
- Consumes: Existing Firebase deployment documentation.
- Produces: Clear GitHub Pages migration instructions and Firebase fallback notes.

- [ ] **Step 1: Create `GITHUB-PAGES-DEPLOYMENT.md`**

Include:

- Migration purpose.
- Local Git initialization status.
- GitHub repository setup steps.
- GitHub Pages source: GitHub Actions.
- First push commands.
- Verification URLs.
- Firebase fallback and future removal notes.

- [ ] **Step 2: Update `README.md`**

Add a deployment section stating:

- Future deployment target is GitHub Pages.
- Firebase Hosting is retained only as legacy fallback during transition.
- GitHub Pages workflow deploys `prompteditors-pwa-ai/` safe static artifact.

- [ ] **Step 3: Update `RELEASE-CHECKLIST.md`**

Add GitHub Pages release checks:

- GitHub Actions workflow success.
- Pages URL loads.
- Data JSON loads under Pages URL.
- Service Worker registration works under repository path.

### Task 4: Validate and Commit Locally

**Files:**
- All files changed in Tasks 1-3.

**Interfaces:**
- Consumes: Completed workflow and docs.
- Produces: Passing tests and local Git commit if Git author identity is configured.

- [ ] **Step 1: Run Node tests**

Run:

```bat
cd /d D:\prompteditors-pwa-ai-redesign\prompteditors-pwa-ai
node tests/semi-auto-core.test.mjs
node tests/app-boot-failure.test.mjs
```

Expected: both commands exit successfully with no error output.

- [ ] **Step 2: Check Git status**

Run:

```bat
cd /d D:\prompteditors-pwa-ai-redesign
git status --short
```

- [ ] **Step 3: Commit if local Git identity is configured**

Run:

```bat
git add .gitignore .github/workflows/deploy-pages.yml GITHUB-PAGES-DEPLOYMENT.md README.md RELEASE-CHECKLIST.md docs/superpowers/specs/2026-08-08-github-pages-migration-design.md docs/superpowers/plans/2026-08-08-github-pages-migration.md
git commit -m "chore: prepare GitHub Pages deployment"
```

If commit fails due to missing user identity, report required commands instead of guessing identity.

### Task 5: User Handoff for GitHub Remote

**Files:**
- No file changes required.

**Interfaces:**
- Consumes: Local Git repository.
- Produces: User steps for remote repository and Pages enablement.

- [ ] **Step 1: Provide GitHub remote setup commands**

Template:

```bat
git remote add origin https://github.com/<你的帳號>/<你的repo>.git
git push -u origin main
```

- [ ] **Step 2: Provide GitHub Pages setting**

Instruction:

```text
GitHub repo -> Settings -> Pages -> Build and deployment -> Source: GitHub Actions
```

- [ ] **Step 3: Provide post-deploy verification checklist**

Verify:

```text
https://<你的帳號>.github.io/<你的repo>/
https://<你的帳號>.github.io/<你的repo>/app.js
https://<你的帳號>.github.io/<你的repo>/data/Scenario-Intent-Config.json
```
