{ pkgs, ... }:
{
  # 启用 programs.waybar 以便 catppuccin.waybar 生成 catppuccin.css；
  # 不配置 settings/style，保留下方自定义的 config.jsonc 与 style.css。
  programs.waybar.enable = true;

  home.packages = [
    pkgs.brightnessctl
    pkgs.pavucontrol # PipeWire/Wayland 原生，小而全
    pkgs.blueman
  ];
  xdg.configFile = {
    "waybar/config.jsonc".source = ./waybar/config.jsonc;
    "waybar/style.css".source = ./waybar/style.css;
    "waybar/colors-waybar.css".source = ./waybar/colors-waybar.css;
    # Waybar 右侧状态胶囊已原生接管网络与蓝牙（点击可打开 nm-connection-editor / blueman-manager），
    # 屏蔽对应 GTK 托盘小程序自启，避免重复图标和视觉割裂。
    "autostart/nm-applet.desktop".text = ''
      [Desktop Entry]
      Hidden=true
    '';
    "autostart/blueman.desktop".text = ''
      [Desktop Entry]
      Hidden=true
    '';
  };

  systemd.user.services.waybar = {
    Unit = {
      Description = "Waybar status bar";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${pkgs.waybar}/bin/waybar";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

}
