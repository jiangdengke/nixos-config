#!/usr/bin/env bash
set -euo pipefail

THEME_PATH="$HOME/.config/rofi/themes/custom.rasi"

# 如果 Rofi 已经在运行，则关闭它
if pgrep -x rofi >/dev/null 2>&1; then
  pkill -x rofi || true
  exit 0
fi

# 启动 Rofi
if [ -f "$THEME_PATH" ]; then
  exec rofi -show drun -theme "$THEME_PATH"
else
  exec rofi -show drun
fi

