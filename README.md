# Project Devcontainer Template

このフォルダは、他プロジェクトへコピーして使うための開発環境テンプレートです。

## 使い方

1. 対象プロジェクトのルートへ、このフォルダの中身をコピーする。
2. 必要に応じて `.devcontainer/Dockerfile` に使用言語やツールを追加する。
3. Dev Containers でプロジェクトを開く。

このテンプレートは `.devcontainer/compose.yaml` を使って devcontainer を起動します。追加の補助サービスや別コンテナを並列に使う場合は、同じ compose ファイルへ service を追加してください。

Codex CLI は `.devcontainer/Dockerfile` 内で公式インストールスクリプトから導入します。npm ではインストールしていません。

## 引き継ぐホスト設定

- `GH_TOKEN` / `GITHUB_TOKEN` / `CODEX_GH_TOKEN`
  - 左側が優先されます。
- `OPENAI_API_KEY`
  - ホストマシンの環境変数を compose 経由で参照します。
- SSH agent socket
- `~/.ssh/config`
- `~/.ssh/known_hosts`
- `~/.gitconfig`
- `~/.codex`

SSH の秘密鍵本体はコピーしません。ホスト側の SSH agent を使って GitHub などへ認証します。

## 重要ファイル

- `.devcontainer/devcontainer.json`: マウント、環境変数、起動時コマンド
- `.devcontainer/compose.yaml`: devcontainer と追加サービスの Docker Compose 定義
- `.devcontainer/Dockerfile`: 汎用 Ubuntu 24.04 ベース
- `.devcontainer/initialize.sh`: ホスト側でトークンと SSH agent を確認し `.env.devcontainer` を作成
- `.devcontainer/setup-host-config.sh`: コンテナ作成後にホスト設定をコンテナ内へコピー
- `AGENTS.md`: Codex 運用ルール
- `.codex/skills/`: Codex skills
