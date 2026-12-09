# 轻量终端风格登录管理器（greetd + tuigreet），登录后自动拉起 niri-session。
# 注意：greetd 固定占用 TTY1，不应与 services.getty.autologinUser 同时启用。
{ lib, pkgs, ... }:

{
  services.greetd = {
    enable = true;
    # 抑制 systemd 启动日志覆盖 TUI 登录界面。
    useTextGreeter = true;
    settings.default_session = {
      user = "greeter";
      command = lib.concatStringsSep " " [
        (lib.getExe pkgs.tuigreet)
        "--time"
        "--remember"
        "--asterisks"
        "--sessions /run/current-system/sw/share/wayland-sessions"
        "--theme 'border=cyan;title=cyan;time=cyan;greet=cyan;prompt=green;action=blue;button=cyan'"
        "--cmd niri-session"
      ];
    };
  };

  # 为 tuigreet --remember 预建缓存目录，记住上次登录用户名。
  systemd.tmpfiles.rules = [
    "d /var/cache/tuigreet 0755 greeter greeter -"
  ];
}
