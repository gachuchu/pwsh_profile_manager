# pwsh_profile_manager

PowerShell 7 のスクリプト(`.ps1`)やモジュール(`.psm1`)を、**バッチファイルへのドラッグ&ドロップだけ**で PowerShell 7 のプロファイルに登録・解除できるツールです。

登録したスクリプト/モジュールは、`pwsh` 起動時に自動的に読み込まれるようになります。

## 特徴

- 🖱️ **ドラッグ&ドロップだけ** — コマンド入力やプロファイルの手動編集は不要
- 👤 **スコープを選べる** — 現在ユーザー専用 / 全ユーザー共通(UAC 昇格も自動)
- 🔁 **冪等** — 同じファイルを二重に登録しない。解除も該当行だけを安全に削除
- 📦 **`.ps1` と `.psm1` の両対応** — 拡張子に応じてドットソース / `Import-Module` を自動選択

## 動作要件

- Windows
- [PowerShell 7](https://learn.microsoft.com/powershell/scripting/install/installing-powershell-on-windows) 以降(`pwsh` が PATH に通っていること)
  - Windows PowerShell 5.1 では動作しません
- 全ユーザー共通プロファイルへの登録/解除には管理者権限が必要です(UAC ダイアログが表示されます)

## 使い方

登録・解除したい `.ps1` / `.psm1` ファイルを、目的に応じたバッチファイルに**ドラッグ&ドロップ**してください。

| バッチファイル | 動作 | 対象プロファイル | 管理者権限 |
|---|---|---|---|
| `install_current_user.bat` | 登録 | 現在ユーザー (AllHosts) | 不要 |
| `install_all_user.bat` | 登録 | 全ユーザー共通 (AllHosts) | 必要 |
| `uninstall_current_user.bat` | 解除 | 現在ユーザー (AllHosts) | 不要 |
| `uninstall_all_user.bat` | 解除 | 全ユーザー共通 (AllHosts) | 必要 |

登録後、新しく開いた `pwsh` ウィンドウから読み込みが有効になります。

### 対象となるプロファイル

| スコープ | パス |
|---|---|
| 現在ユーザー (CurrentUserAllHosts) | `<マイドキュメント>\PowerShell\profile.ps1` |
| 全ユーザー共通 (AllUsersAllHosts) | `C:\Program Files\PowerShell\7\profile.ps1` |

## 仕組み

バッチファイルは `pwsh -NoProfile` で本体スクリプト `_profile_manager.ps1` を呼び出し、プロファイル末尾に次のような 1 行を追記(解除時は削除)します。

```powershell
# .psm1 の場合
Import-Module "C:\path\to\your\module.psm1" -DisableNameChecking -ErrorAction SilentlyContinue

# .ps1 の場合
. "C:\path\to\your\script.ps1"
```

- プロファイルの読み書きは UTF-8 で行います
- 既に同じ行が登録されている場合は追記をスキップします
- 解除時は該当行のみを削除し、他の記述には触れません

## 注意事項

- 対象ファイルは**絶対パスで登録**されます。登録後にファイルを移動・リネームした場合は、旧パスのまま一度解除してから再登録してください。
- 操作対象は AllHosts プロファイル(`profile.ps1`)のみです。ホスト別プロファイル(`Microsoft.PowerShell_profile.ps1` など)は変更しません。
- 全ユーザー共通プロファイルのパスは既定のインストール先(`C:\Program Files\PowerShell\7`)を前提としています。Microsoft Store 版や scoop などでインストールしている場合は対象がずれる可能性があります。
- バッチファイルは日本語メッセージ表示のため Shift-JIS(CP932)で保存されています。編集する際はエンコーディングを維持してください。

## ファイル構成

```
├── _profile_manager.ps1        # 本体スクリプト(登録・解除の実処理)
├── install_current_user.bat    # 現在ユーザーへ登録
├── install_all_user.bat        # 全ユーザーへ登録(要管理者)
├── uninstall_current_user.bat  # 現在ユーザーから解除
└── uninstall_all_user.bat      # 全ユーザーから解除(要管理者)
```
