{ config, pkgs, ... }:
{
  services.dae = {
    enable = true;
    # 必须是带引号的运行时路径，不能改成 Nix 路径字面量或 readFile。
    # NixOS 通过 systemd LoadCredential 读取，不把文件内容写入 Nix store。
    configFile = "/etc/dae/config.dae";
  };

  # 可选本机订阅过滤同步（仅在本机存在私有 /etc/dae/sub-url 时激活，不影响未配置该文件的主机）。
  # 自动剔除明文 socks/vless、xhttp 与 dae 2.1.3 存在 TLS 1.3 卡死缺陷（#1183）的 xtls-rprx-vision 节点。
  systemd.services.dae-sub-sync = {
    description = "Sync and filter local DAE subscription into /etc/dae/config.dae";
    after = [
      "network-online.target"
      "dae.service"
    ];
    wants = [ "network-online.target" ];
    unitConfig.ConditionPathExists = "/etc/dae/sub-url";
    path = [
      config.services.dae.package
      pkgs.curl
      pkgs.python3
      pkgs.systemd
    ];
    serviceConfig = {
      Type = "oneshot";
      User = "root";
      ExecStart = "${pkgs.python3}/bin/python3 ${./sub-sync.py}";
    };
  };

  systemd.timers.dae-sub-sync = {
    description = "Periodically refresh filtered local DAE subscription";
    wantedBy = [ "timers.target" ];
    unitConfig.ConditionPathExists = "/etc/dae/sub-url";
    timerConfig = {
      OnBootSec = "2min";
      OnUnitActiveSec = "6h";
      Persistent = true;
    };
  };
}
