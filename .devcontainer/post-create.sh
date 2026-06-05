#!/bin/bash
set -eu

# SSHソケット
if [ -S /host_config/ssh_auth.sock ]; then
  mkdir -p ~/.ssh
  ln -sf /host_config/ssh_auth.sock ~/.ssh/ssh_auth.sock
fi

# devcontainer 環境限定コマンドのシンボリックリンクを /usr/local/bin に追加
for file in /workspace/.devcontainer/commands/*; do
  # ディレクトリではなく、実行可能な「ファイル」である場合のみ処理
  if [ -f "$file" ]; then
    sudo ln -sf "$file" "/usr/local/bin/$(basename "$file")"
  fi
done

# 対話シェルのプロンプト設定
cat <<'EOF' >> ~/.bashrc

PS1='${debian_chroot:+($debian_chroot)}\[\033[01;35m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]$ '
alias ll='ls -la'

echo -e "\n\e[1;37mWelcome to the DevContainer!\e[0m"
echo -e "The other containers are running (Run \"\e[1;36mcontainer_ls\e[0m\" to see them.)\n"

EOF
