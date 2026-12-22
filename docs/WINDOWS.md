# Windows ネイティブの開発環境

PowerShell 7 と mise を使う Windows x64 向けの手順です。WSL2 内では [Linux の手順](../README.md) を使います。

## 配布するファイル

| 管理元 | 配置先 |
| --- | --- |
| [カテゴリ別のツール定義](../home/.chezmoidata/tools.yaml) と [生成テンプレート](../windows/dot_config/mise/config.toml.tmpl) | `~/.config/mise/config.toml` |
| [PowerShell 7 プロファイル](../windows/Documents/PowerShell/Microsoft.PowerShell_profile.ps1) | `~/Documents/PowerShell/Microsoft.PowerShell_profile.ps1` |

リポジトリ全体をクローンし、Windows では常に `--source` で `windows/` を指定します。既定の `home/` には Unix 向けの導入スクリプトと削除定義があります。Windows 用の配布元からは実行されません。

## 初回の確認

Git、PowerShell 7、chezmoi、mise が必要です。プロファイルは WinGet の mise を使います。新しい PC で不足しているものだけを導入し、PowerShell 7 を開き直します。

```powershell
winget install --id twpayne.chezmoi -e
winget install --id jdx.mise -e
# 1Password CLI を使う場合
winget install --id AgileBits.1Password.CLI -e
```

以降はリポジトリのルートから実行します。初回は配布対象と差分を確認します。

```powershell
$source = (Resolve-Path ./windows).Path
$PROFILE
Test-Path "$env:LOCALAPPDATA\Microsoft\WinGet\Links\mise.exe"
chezmoi --source $source managed --include=files
chezmoi --source $source diff
```

上の表の2ファイルだけが対象です。Documents を OneDrive などへ移動している場合や、VS Code のホスト専用プロファイルを使う場合は、実際のパスと照合してください。既存の設定に独自の関数や環境変数がある場合、ファイル全体の置き換えで失われないように先に差分を整理します。認証情報はリポジトリに含めません。

## 適用と復元

差分を確認したら、同じセッションで実行します。プロジェクト固有の設定を避けるため、mise の操作はホームで行います。

```powershell
chezmoi --source $source apply
if ($LASTEXITCODE -ne 0) { throw 'chezmoi apply failed' }
Set-Location $HOME
mise ls --missing
```

不足分があれば `mise install` を実行します。初回は GitHub と npm への接続が必要です。Cloudflare CLI 用の Node.js 24 と、Mac 側と同じ Graphify は次のように導入します。

```powershell
mise install node@24.22.1
mise.exe exec -- uv tool install --python 3.12 'graphifyy==0.9.114'
```

PowerShell 7 を開き直し、ホームで次のコマンドを確認します。プロジェクト内ではそのプロジェクトの指定が優先されます。

```powershell
mise ls --missing
Get-Command node, pnpm, cf, op, biome, ast-grep, agent-browser -All
node --version
pnpm --version
cf --version
op --version
biome --version
ast-grep --version
agent-browser --version
graphify --help
```

### 同名コマンドとバージョンの選択

- pnpm は mise で版を指定します。古い pnpm の起動ファイルが残る場合は `mise which pnpm` と `Get-Command pnpm -All` で確認します。
- Cloudflare CLI の指定は `npm:cf` です。mise の短縮名 `cf` は Cloud Foundry を指します。PowerShell の `cf` と `cloudflare` は専用の Node.js 24 を使い、通常の `node` は 26 系を維持します。ほかのシェルで同じ条件を使う場合は `mise.exe exec node@24.22.1 -- cf.cmd --version` で確認します。
- 1Password CLI は WinGet のリンクがある場合に PowerShell の `op` で優先します。既存のアカウントや認証設定には触れません。
- フォーマッターは `npm:@biomejs/biome` です。`npm:biome` は別のツールです。プロジェクト固有の版を使うときは `pnpm exec biome` などを使います。
- zoxide の実行ファイルがある場合に PowerShell の初期化を行います。導入後にシェルを開き直してください。

## ツールの追加・更新

[tools.yaml](../home/.chezmoidata/tools.yaml) の各カテゴリにある `mise` を編集します。バージョンは文字列で指定します。生成後の TOML を直接編集すると次回の適用時に差分が生じます。

| カテゴリ | Windows で管理するツール |
| --- | --- |
| `ai` | Claude Code、Codex、Copilot、MastraCode |
| `browser` | agent-browser |
| `cloud` | cloudflared、Cloudflare CLI |
| `data` | jq |
| `development` | Node.js、pnpm、Bun、Deno、Python、uv、Java |
| `editor-and-files` | ripgrep、Biome、ast-grep、fd、fzf、bat |
| `git` | gh、ghq、prek |
| `shell-and-terminal` | zoxide |

同じツール名を複数のカテゴリに登録すると生成を中止します。Claude Code の URL 内の `{{ version }}` は mise が展開します。Windows の定義は Devbox・Vite Plus と独立しているため、片方のバージョン変更は他方に反映されません。

更新時はリポジトリのルートで `chezmoi --source ./windows diff` を確認してから適用します。ツールの定義を外しても、インストール済みのバージョンをこの手順で削除することはありません。
