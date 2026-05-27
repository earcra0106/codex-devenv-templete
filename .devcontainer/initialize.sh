#!/usr/bin/env sh
set -eu

env_file=".devcontainer/.env.devcontainer"
umask 077
: > "$env_file"

mkdir -p "$HOME/.codex" "$HOME/.ssh"
if [ ! -e "$HOME/.gitconfig" ]; then
  : > "$HOME/.gitconfig"
fi

write_env() {
  key="$1"
  value="$2"
  if [ -n "$value" ]; then
    printf '%s=%s\n' "$key" "$value" >> "$env_file"
  fi
}

token="${CODEX_GH_TOKEN:-${GH_TOKEN:-${GITHUB_TOKEN:-}}}"

if [ -z "$token" ] && command -v gh >/dev/null 2>&1; then
  token="$(gh auth token 2>/dev/null || true)"
fi

write_env "GH_TOKEN" "$token"
write_env "GITHUB_TOKEN" "$token"
write_env "CODEX_GH_TOKEN" "$token"

if [ -z "${SSH_AUTH_SOCK:-}" ]; then
  echo "SSH_AUTH_SOCK がホストマシンに設定されていません。" >&2
  exit 1
fi

if [ ! -S "$SSH_AUTH_SOCK" ]; then
  echo "SSH_AUTH_SOCK が socket ではありません: $SSH_AUTH_SOCK" >&2
  exit 1
fi

if command -v ssh-add >/dev/null 2>&1 && ! ssh-add -l >/dev/null 2>&1; then
  echo "SSH agent に登録済みの鍵が確認できませんでした。" >&2
fi
