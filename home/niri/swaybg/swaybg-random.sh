#!/usr/bin/env bash
# 基于 swaybg 随机切换壁纸（先启新实例再停旧实例，避免切换黑屏）。
set -euo pipefail

dir="${1:-$HOME/Pictures/Wallpapers}"

if [[ ! -d "$dir" ]]; then
  exit 0
fi

current_pid=""
current_img=""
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

  if [[ ${#files[@]} -eq 1 ]]; then
    img="${files[0]}"
  else
    img="${files[$((RANDOM % ${#files[@]}))]}"
    while [[ "$img" == "$current_img" ]]; do
      img="${files[$((RANDOM % ${#files[@]}))]}"
    done
  fi

  # 仅在壁纸变更或现有 swaybg 进程异常退出时切换，避免单张壁纸每 5 分钟无意义重启。
  if [[ "$img" != "$current_img" || -z "$current_pid" ]] || ! kill -0 "$current_pid" 2>/dev/null; then
    # 先启动新壁纸实例并等待渲染完成，再停止旧实例，避免切换瞬间闪黑屏。
    swaybg -m fill -i "$img" >/dev/null 2>&1 &
    new_pid=$!

    if [[ -n "$current_pid" ]]; then
      sleep 0.5
      kill "$current_pid" 2>/dev/null || true
      wait "$current_pid" 2>/dev/null || true
    fi
    current_pid="$new_pid"
    current_img="$img"
  fi

  sleep 300
done
