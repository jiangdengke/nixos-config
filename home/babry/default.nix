# Babry Wayland 截图/标注/贴图/后台托盘与 GPUI 图形工作台；
# 不通过 xdg.configFile 接管 ~/.config/babry/config.toml，保留工作台内保存设置的可写性。
{ pkgs, ... }:

let
  babry = pkgs.callPackage ./package.nix { };
in
{
  home.packages = [ babry ];

  systemd.user.services.babry = {
    Unit = {
      Description = "Babry Wayland screenshot daemon";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
      ConditionEnvironment = "WAYLAND_DISPLAY";
    };
    Service = {
      ExecStart = "${babry}/bin/babry --daemon";
      Restart = "on-failure";
      RestartSec = "5s";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
