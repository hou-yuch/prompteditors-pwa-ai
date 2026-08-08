@echo off
setlocal EnableExtensions

cd /d "%~dp0"

echo ==========================================
echo PromptEditors GitHub Pages Git Init
echo ==========================================
echo.

git --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Git is not installed or not in PATH.
    echo Please install Git for Windows first.
    pause
    exit /b 1
)

if exist ".git\" (
    if exist ".git\HEAD" (
        echo Existing Git repository detected.
    ) else (
        echo Found .git directory without HEAD.
        echo Trying to remove it. This only succeeds if it is empty.
        rmdir ".git" 2>nul
        if exist ".git\" (
            echo ERROR: .git still exists and is not a valid repository.
            echo Please inspect D:\prompteditors-pwa-ai-redesign\.git manually.
            echo If it is empty, delete it and run this file again.
            pause
            exit /b 1
        )
    )
)

git status >nul 2>&1
if errorlevel 1 (
    echo Initializing Git repository...
    git init
    if errorlevel 1 (
        echo ERROR: git init failed.
        pause
        exit /b 1
    )
    git branch -M main
    if errorlevel 1 (
        echo ERROR: git branch -M main failed.
        pause
        exit /b 1
    )
) else (
    echo Git repository is ready.
)

echo.
echo Current Git status:
git status --short

echo.
echo Next commands after creating a GitHub repository:
echo git add .
echo git commit -m "chore: prepare GitHub Pages deployment"
echo git remote add origin https://github.com/YOUR_ACCOUNT/YOUR_REPO.git
echo git push -u origin main
echo.

pause
