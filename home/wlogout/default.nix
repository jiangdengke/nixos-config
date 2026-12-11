# wlogout 全屏毛玻璃电源菜单（配合 home/theme.nix 的 catppuccin.wlogout 与 Niri logout_dialog 模糊）。
{
  programs.wlogout = {
    enable = true;
    layout = [
      {
        label = "lock";
        action = "swaylock -f";
        text = "锁屏";
        keybind = "l";
      }
      {
        label = "hibernate";
        action = "systemctl hibernate";
        text = "休眠";
        keybind = "h";
      }
      {
        label = "logout";
        action = "niri msg action quit --skip-confirmation";
        text = "注销";
        keybind = "e";
      }
      {
        label = "shutdown";
        action = "systemctl poweroff";
        text = "关机";
        keybind = "s";
      }
      {
        label = "suspend";
        action = "systemctl suspend";
        text = "挂起";
        keybind = "u";
      }
      {
        label = "reboot";
        action = "systemctl reboot";
        text = "重启";
        keybind = "r";
      }
    ];
  };

  # 在 catppuccin.wlogout 生成的 Mocha Teal 主题与 SVG 图标之后追加圆角毛玻璃卡片样式
  catppuccin.wlogout.extraStyle = ''
    window {
      background-color: rgba(17, 17, 27, 0.62);
      font-family: "Inter", "Noto Sans CJK SC", "Maple Mono NF CN", sans-serif;
      font-size: 14px;
      font-weight: 600;
    }

    grid {
      margin: 340px 140px;
    }

    button {
      border-radius: 18px;
      margin: 12px;
      border: 1.5px solid rgba(148, 226, 213, 0.28);
      background-color: rgba(30, 30, 46, 0.80);
      color: #cdd6f4;
      background-position: center 42%;
      background-size: 28%;
      transition: background-color 0.2s ease, border-color 0.2s ease, color 0.2s ease;
    }

    button:focus,
    button:active,
    button:hover {
      background-color: rgba(49, 50, 68, 0.92);
      border-color: #94e2d5;
      color: #94e2d5;
      outline-style: none;
    }
  '';
}
