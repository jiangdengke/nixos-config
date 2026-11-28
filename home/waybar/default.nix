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
  xdg.configFile."waybar/config.jsonc".source = ./waybar/config.jsonc;
  xdg.configFile."waybar/style.css".source = ./waybar/style.css;
  xdg.configFile."waybar/colors-waybar.css".source = ./waybar/colors-waybar.css;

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
