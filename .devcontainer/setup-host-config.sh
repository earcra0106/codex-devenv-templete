#!/usr/bin/env sh
set -eu

home_dir="${HOME:-/home/dev}"
ssh_dir="$home_dir/.ssh"
codex_dir="$home_dir/.codex"

mkdir -p "$ssh_dir" "$codex_dir"
chmod 700 "$ssh_dir"

copy_file() {
  src="$1"
  dest="$2"
  mode="$3"
  if [ -f "$src" ]; then
    cp "$src" "$dest"
    chmod "$mode" "$dest"
  fi
}

copy_file /host_config/.ssh/config "$ssh_dir/config" 600
copy_file /host_config/.ssh/known_hosts "$ssh_dir/known_hosts" 644
copy_file /host_config/.ssh/allowed_signers "$ssh_dir/allowed_signers" 644
copy_file /host_config/.gitconfig "$home_dir/.gitconfig" 644

if [ -d /host_config/.codex ]; then
  cp -R /host_config/.codex/. "$codex_dir/"
fi

ssh_auth_sock_path="$ssh_dir/ssh_auth.sock"
rm -f "$ssh_auth_sock_path"

if [ ! -S /host_config/ssh_auth.sock ]; then
  echo "SSH agent socket is not mounted at /host_config/ssh_auth.sock." >&2
  exit 1
fi

ln -s /host_config/ssh_auth.sock "$ssh_auth_sock_path"

codex_agents_file="$codex_dir/AGENTS.md"
touch "$codex_agents_file"
sed -i '/^<!-- devcontainer-env:start -->$/,/^<!-- devcontainer-env:end -->$/d' "$codex_agents_file"
cat <<'EOF' >> "$codex_agents_file"

<!-- devcontainer-env:start -->
## Devcontainer Environment

- この Codex セッションはプロジェクトの devcontainer 内で実行されています。
- GitHub 認証は `GH_TOKEN` / `GITHUB_TOKEN` / `CODEX_GH_TOKEN` とホストの SSH agent を使用してください。
- ホスト設定は `/host_config` からコンテナ作成時にコピーされています。
<!-- devcontainer-env:end -->
EOF
