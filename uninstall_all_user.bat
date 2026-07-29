@echo off
if "%~1"=="" (
    echo [エラー] スクリプトファイルをこのバッチにドラッグ＆ドロップしてください。
    pause
    exit /b
)
echo 管理者権限に昇格して実行中...
pwsh -NoProfile -ExecutionPolicy Bypass -Command "Start-Process pwsh -ArgumentList '-NoProfile -NoExit -ExecutionPolicy Bypass -File \"\"%~dp0_profile_manager.ps1\"\" -Scope \"\"AllUsers\"\" -Action \"\"Uninstall\"\" -FilePath \"\"%~1\"\"' -Verb RunAs"
pause
