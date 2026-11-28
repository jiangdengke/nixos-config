{ lib, pkgs, ... }:
let
  swaybgRandom = pkgs.writeShellApplication {
    name = "swaybg-random";
    runtimeInputs = with pkgs; [
      swaybg
      coreutils
      findutils
    ];
    text = lib.removePrefix "#!/usr/bin/env bash\n" (builtins.readFile ./swaybg-random.sh);
  };
in
{
  home.packages = [ swaybgRandom ];

  # 交由 systemd user service 管理，保证单实例且随图形会话自动启停。
  systemd.user.services.swaybg-random = {
    Unit = {
      Description = "Random wallpaper switcher using swaybg";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
      ConditionPathExists = "%h/Pictures/Wallpapers";
    };
    Service = {
      ExecStart = "${swaybgRandom}/bin/swaybg-random %h/Pictures/Wallpapers";
      Restart = "on-failure";
      RestartSec = 3;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
