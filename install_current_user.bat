@echo off
if "%~1"=="" (
    echo [エラー] スクリプトファイルをこのバッチにドラッグ＆ドロップしてください。
    pause
    exit /b
)
pwsh -NoProfile -ExecutionPolicy Bypass -File "%~dp0_profile_manager.ps1" -Scope "CurrentUser" -Action "Install" -FilePath "%~1"
pause
