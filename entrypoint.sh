#!/usr/bin/env bash
set -euo pipefail

# 若第一個參數為空、以 '-' 開頭、或為 'serve'，自動補上 orca-ide 主指令
if [ "$#" -eq 0 ] || [ "${1#-}" != "$1" ] || [ "$1" = "serve" ]; then
  set -- orca-ide "$@"
fi

if [ "$(id -u)" = "0" ]; then
  PUID="${PUID:-1000}"
  PGID="${PGID:-1000}"

  CURRENT_UID=$(id -u ubuntu)
  CURRENT_GID=$(id -g ubuntu)

  if [ "$CURRENT_GID" != "$PGID" ]; then
    groupmod -o -g "$PGID" ubuntu
  fi

  if [ "$CURRENT_UID" != "$PUID" ]; then
    usermod -o -u "$PUID" ubuntu
  fi

  mkdir -p /home/ubuntu/.orca /home/ubuntu/.config /workspace

  # 只調整家目錄頂層與設定目錄，避免觸碰 :ro 唯讀掛載或遞迴掃描大型 /workspace
  chown "$PUID:$PGID" /home/ubuntu /workspace 2>/dev/null || true
  chown -R "$PUID:$PGID" /home/ubuntu/.orca /home/ubuntu/.config 2>/dev/null || true

  export HOME=/home/ubuntu
  exec gosu ubuntu "$@"
fi

exec "$@"
