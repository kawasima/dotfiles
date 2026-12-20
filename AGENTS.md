# AGENTS.md

## プロジェクト概要

kawasimaのdotfilesリポジトリ。macOSとLinuxの複数端末で設定を共有するための設定ファイル置き場。

## 重要なルール

### 機密情報の禁止

このリポジトリはGitHubのPublicリポジトリである。パスワード、APIトークン、秘密鍵、プロキシ設定などの機密情報は絶対にコミットしないこと。

環境固有・機密性のある設定は別ファイルにinclude/sourceで分離し、`.gitignore`に登録する。既存の分離パターンに倣うこと。

- git: `config/git/config.local`（credential helper、プロキシなど）
- Emacs: `config/emacs/local.el`（プロキシなど。init.elの先頭で読み込まれる）
- Alacritty: `config/alacritty/local.toml`
- fish: `config/fish/conf.d/local.fish`（PATHやツールの初期化など。fishが`conf.d/`を自動で読み込む）
- sway: `config/sway/hosts/<hostname>`（機種固有の出力・入力デバイス設定。`install.sh`が`config/sway/host`としてリンクする）

### インストールスクリプトとの整合性

設定ファイルは `install/install.sh` 経由で各端末に反映される。`config/` 直下のディレクトリが `~/.config/`（`$XDG_CONFIG_HOME`）にまるごとシンボリックリンクされる。`claude/skills/` 配下の各スキルは `~/.claude/skills/` にリンクされる。

- 新しいツールの設定は `config/<ツール名>/` に置けば自動でリンクされる。XDGに対応していないツールの場合のみ `install.sh` に個別のリンク処理を追加する
- Linux専用の設定（sway, waybarなど）は `install.sh` の `linux_only` に追加し、macOSではリンクしない
- `install.sh -n` で実際には変更せずに動作を確認できる

### クロスプラットフォーム対応

macOSとLinuxの両方で動作する必要がある。

- OS固有の機能はOS判定で分岐するか、存在しない場合にエラーにならない構成にする
- パスは `/opt/homebrew`（macOS ARM）と `/usr/local`（macOS Intel / Linux）の両方を考慮する。絶対パスより PATH からの検索を優先する
- ツールのバージョンは端末ごとに異なる。新しいバージョン専用の機能は存在チェック（`boundp`, `command -q` など）で囲み、古いバージョンでもエラーにならないようにする
- WSL環境も想定に含まれる

### Emacs設定の追加

- `config/emacs/init/` 配下に `init-<名前>.el` として言語・機能別モジュールを作成し、`config/emacs/init.el` から読み込む
- パッケージ管理は `use-package` を使用する
- 外部コマンドに依存するパッケージは `executable-find` で存在を確認してから設定する（`:if` ではインストール自体は止まらないため、`when` で囲む）
- LSPはeglotを使う。言語サーバは `init-prog.el` の `my/eglot-servers` に登録する
