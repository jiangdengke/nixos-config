#!/usr/bin/env bash
# 基于 swaybg 随机切换壁纸（先启新实例再停旧实例，避免切换黑屏）。
set -euo pipefail

dir="${1:-$HOME/Pictures/Wallpapers}"

if [[ ! -d "$dir" ]]; then
  exit 0
fi

current_pid=""
cleanup() {
  if [[ -n "$current_pid" ]]; then
    kill "$current_pid" 2>/dev/null || true
  fi
}
trap cleanup EXIT TERM INT

while true; do
  mapfile -t files < <(find "$dir" -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' -o -iname '*.bmp' \) | sort)

  if [[ ${#files[@]} -eq 0 ]]; then
    exit 0
  fi

  img="${files[$((RANDOM % ${#files[@]}))]}"

  # 先启动新壁纸实例并等待渲染完成，再停止旧实例，避免切换瞬间闪黑屏。
  swaybg -m fill -i "$img" >/dev/null 2>&1 &
  new_pid=$!

  if [[ -n "$current_pid" ]]; then
    sleep 0.5
    kill "$current_pid" 2>/dev/null || true
    wait "$current_pid" 2>/dev/null || true
  fi
  current_pid="$new_pid"

  sleep 300
done
