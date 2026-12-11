# 图形会话组件；系统服务和驱动由 modules/ 与 hosts/ 管理。
{
  config,
  lib,
  pkgs,
  ...
}:

let
  # swayidle 的 systemd 服务仅注入 bash 到 PATH，这里使用绝对路径避免 pgrep/swaylock 找不到命令，
  # 并在已锁屏时跳过重复拉起；-f 让 swaylock 锁屏就绪后后台化，以配合 swayidle -w 阻塞休眠。
  lockCmd = "${pkgs.procps}/bin/pgrep -x swaylock >/dev/null || ${lib.getExe config.programs.swaylock.package} -f";
in
{
  # 全局 Wayland / Ozone / Qt / Firefox 环境变量，引导图形应用优先走原生 Wayland 渲染。
  home.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    ELECTRON_OZONE_PLATFORM_HINT = "auto";
    QT_QPA_PLATFORM = "wayland;xcb";
    MOZ_ENABLE_WAYLAND = "1";
  };

  # 与 Niri 中的锁屏快捷键及 swayidle 对应；基础配色由 home/theme.nix 的 catppuccin.swaylock 提供，
  # 此处升级为 swaylock-effects 启用模糊截屏背景与居中时钟（catppuccin 写入的 color=1e1e2e
  # 仅作为截屏不可用时的兜底底色，不会遮盖 screenshots）。
  programs.swaylock = {
    enable = true;
    package = pkgs.swaylock-effects;
    settings = {
      screenshots = true;
      effect-blur = "7x5";
      effect-vignette = "0.5:0.5";
      clock = true;
      timestr = "%H:%M";
      datestr = "%Y-%m-%d %a";
      indicator = true;
      indicator-radius = 105;
      indicator-thickness = 7;
      fade-in = 0.2;
      grace = 2;
      ignore-empty-password = true;
      font = "Maple Mono NF CN";

      # 覆盖 catppuccin.swaylock 的纯色内环与默认环色，适配模糊背景并呼应 Catppuccin Mocha Teal。
      inside-color = lib.mkForce "1e1e2ecc";
      inside-clear-color = lib.mkForce "1e1e2ecc";
      inside-caps-lock-color = lib.mkForce "1e1e2ecc";
      inside-ver-color = lib.mkForce "1e1e2ecc";
      inside-wrong-color = lib.mkForce "1e1e2ecc";
      ring-color = lib.mkForce "94e2d5";
    };
  };

  # 自动空闲管理（仅在 WAYLAND_DISPLAY 存在时随图形会话启动，不主动触发系统休眠，兼容笔记本与台式机）。
  services.swayidle = {
    enable = true;
    systemdTargets = [ "graphical-session.target" ];
    events = {
      before-sleep = lockCmd;
      lock = lockCmd;
    };
    timeouts = [
      {
        timeout = 300;
        command = lockCmd;
      }
      {
        timeout = 600;
        command = "${pkgs.niri}/bin/niri msg action power-off-monitors";
        resumeCommand = "${pkgs.niri}/bin/niri msg action power-on-monitors";
      }
    ];
  };

  # 护眼色温自动调节（上海经纬度，日间 6500K / 夜间 4400K 柔和过渡；
  # Home Manager 自动为 systemd 服务附加 ConditionEnvironment=WAYLAND_DISPLAY 并绑定 graphical-session.target）。
  services.wlsunset = {
    enable = true;
    latitude = "31.2";
    longitude = "121.5";
    temperature = {
      day = 6500;
      night = 4400;
    };
  };

  # 与 Niri 中的媒体键和辅助功能快捷键对应。
  home.packages = with pkgs; [
    playerctl
    orca
  ];

  imports = [
    ./apps.nix
    ./babry
    ./gtk
    ./niri
    ./polkit.nix
    ./waybar
    ./fcitx5
    ./swaync
    ./swayosd
    ./wlogout
    ./xwayland-satellite
    ./kitty
    ./rofi
  ];
}
