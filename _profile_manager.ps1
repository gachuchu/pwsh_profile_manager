param (
    [string]$Scope,   # "CurrentUser" または "AllUsers"
    [string]$Action,  # "Install" または "Uninstall"
    [string]$FilePath
)

# PowerShell 7 (pwsh) であることを担保
if ($PSVersionTable.PSVersion.Major -lt 7) {
    Write-Error "このスクリプトは PowerShell 7 専用です。pwsh を使用して実行してください。"
    exit
}

# ファイルの存在チェックと絶対パスの取得
if (!(Test-Path $FilePath)) {
    Write-Error "指定されたファイルが見つかりません: $FilePath"
    exit
}
$targetFile = Get-Item $FilePath
$targetFullPath = $targetFile.FullName
$extension = $targetFile.Extension.ToLower()

# 拡張子に応じて登録コマンドを切り替え
if ($extension -eq ".psm1") {
    $importCmd = "Import-Module `"$targetFullPath`" -DisableNameChecking -ErrorAction SilentlyContinue"
} elseif ($extension -eq ".ps1") {
    $importCmd = ". `"$targetFullPath`""
} else {
    Write-Error "サポートされていない拡張子です ($extension)。 .ps1 または .psm1 を指定してください。"
    exit
}

# PowerShell 7 のプロファイルパスを設定（AllHosts に統一）
if ($Scope -eq "AllUsers") {
    # 全ユーザー共通、すべてのホスト (AllUsersAllHosts)
    $profilePath = "$env:ProgramFiles\PowerShell\7\profile.ps1"
    $scopeName = "全ユーザー共通プロファイル(AllHosts)"
} else {
    # 現在のユーザー専用、すべてのホスト (CurrentUserAllHosts)
    $myDocuments = [System.Environment]::GetFolderPath('MyDocuments')
    $profilePath = "$myDocuments\PowerShell\profile.ps1"
    $scopeName = "現在ユーザー専用プロファイル(AllHosts)"
}
$profileDir = Split-Path $profilePath

# 処理の開始表示
if ($Action -eq "Install") {
    Write-Host "$($profilePath)に$($scopeName)をインストールします"
}

if ($Action -eq "Install") {
    # プロファイルフォルダがなければ作成
    if (!(Test-Path $profileDir)) {
        New-Item -ItemType Directory -Path $profileDir -Force | Out-Null
    }
    # プロファイルファイルがなければ作成
    if (!(Test-Path $profilePath)) {
        New-Item -ItemType File -Path $profilePath -Force | Out-Null
    }

    # すでに登録されているかチェック（読み込み時も明示的にUTF8を指定）
    $content = Get-Content $profilePath -Raw -Encoding utf8
    if ($content -and $content.Contains($importCmd)) {
        Write-Host "「$($targetFullPath)」はすでに $($scopeName) に登録されています。" -ForegroundColor Yellow
    } else {
        # 末尾に追記（-Encoding utf8 を指定、ファイルが空でない場合は改行を挟む）
        if ($content -and !$content.EndsWith("`n")) {
            Add-Content -Path $profilePath -Value "`n$importCmd" -Encoding utf8
        } else {
            Add-Content -Path $profilePath -Value $importCmd -Encoding utf8
        }
        Write-Host "$($scopeName) へのインストールが完了しました！" -ForegroundColor Green
    }
}
elseif ($Action -eq "Uninstall") {
    if (Test-Path $profilePath) {
        # 該当する行を除外して上書き（読み書きともに明示的にUTF8を指定）
        $lines = Get-Content $profilePath -Encoding utf8
        
        # 大文字小文字は区別(厳密に比較)し、改行コード(\r)や前後の空白だけを綺麗に落として完全一致判定
        $newLines = $lines | Where-Object { 
            $cleanLine = $_.Trim().Replace("`r", "")
            $cleanLine -ne $importCmd
        }
        
        # 修正ポイント: @($newLines).Count で空配列を確実に検知
        # 修正ポイント: Clear-Content の -Encoding を削除
        if (@($newLines).Count -eq 0) {
            Clear-Content $profilePath
        } else {
            $newLines | Set-Content $profilePath -Encoding utf8
        }
        
        Write-Host "$($scopeName) から登録を解除しました。" -ForegroundColor Green
    } else {
        Write-Host "対象のプロファイルファイルが存在しません。" -ForegroundColor Red
    }
}

# 全ユーザー用の場合は別ウィンドウが開くため、結果を確認できるようにキー入力を待つ
if ($Scope -eq "AllUsers") {
    Write-Host "`n[Enterキー]を押すとこの画面を閉じます..."
    Read-Host
}
