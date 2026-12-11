# SwayOSD 音量 / 亮度悬浮胶囊提示（Catppuccin Mocha Teal 毛玻璃风格）。
{ pkgs, ... }:

let
  # 使用已有用户态 brightnessctl 调光并通过 swayosd-client --custom-progress 弹窗，
  # 无需额外注册 root 权限的 swayosd-libinput-backend 系统服务，且在无背光设备的台式机上静默安全退出。
  swayosd-brightness = pkgs.writeShellApplication {
    name = "swayosd-brightness";
    runtimeInputs = with pkgs; [
      brightnessctl
      gawk
      swayosd
    ];
    text = ''
      step="''${1:-+10%}"
      brightnessctl --class=backlight set "$step" >/dev/null || exit 0
      cur="$(brightnessctl --class=backlight get)"
      max="$(brightnessctl --class=backlight max)"
      if [ -z "$cur" ] || [ -z "$max" ] || [ "$max" -le 0 ]; then
        exit 0
      fi
      pct=$(( (cur * 100 + max / 2) / max ))
      prog="$(awk -v c="$cur" -v m="$max" 'BEGIN { printf "%.2f", c / m }')"
      swayosd-client \
        --custom-icon display-brightness-symbolic \
        --custom-progress "$prog" \
        --custom-progress-text "''${pct}%" || true
    '';
  };
in
{
  services.swayosd = {
    enable = true;
    topMargin = 0.85;
    stylePath = ./style.css;
  };

  # 开启右侧百分比显示并与 Niri 快捷键音量上限 100% 保持一致
  xdg.configFile."swayosd/config.toml".text = ''
    [server]
    show_percentage = true
    max_volume = 100
    duration = 1200
  '';

  home.packages = [ swayosd-brightness ];
}
