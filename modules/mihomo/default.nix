{ pkgs, ... }:
let
  setupGeoData = pkgs.writeShellScript "mihomo-setup-geodata" ''
    ${pkgs.coreutils}/bin/ln -sfn ${pkgs.dbip-country-lite.mmdb} /var/lib/private/mihomo/Country.mmdb
    ${pkgs.coreutils}/bin/ln -sfn ${pkgs.v2ray-geoip}/share/v2ray/geoip.dat /var/lib/private/mihomo/geoip.dat
    ${pkgs.coreutils}/bin/ln -sfn ${pkgs.v2ray-domain-list-community}/share/v2ray/geosite.dat /var/lib/private/mihomo/geosite.dat
  '';
in
{
  services = {
    mihomo = {
      enable = true;
      tunMode = true;
      # 必须是带引号的运行时路径，不能改成 Nix 路径字面量或 readFile。
      # NixOS 通过 systemd LoadCredential 读取，不把文件内容写入 Nix store。
      configFile = "/etc/mihomo/config.yaml";
      webui = pkgs.metacubexd;
    };

    # 配合 mihomo.nix 内置的 polkit 规则，让 TUN 自动接管并恢复系统 DNS。
    resolved.enable = true;
  };

  # TUN 透明代理（auto-route / system stack）需放行 TUN 虚拟网卡并放宽反向路径过滤，
  # 避免 nixos-fw 拦截 TUN 入站连接或内核 rpfilter 误丢回包。
  networking.firewall = {
    checkReversePath = "loose";
    trustedInterfaces = [
      "Meta"
      "mihomo"
      "utun"
    ];
  };

  # 预先链接本地 GeoIP / GeoSite 数据库，避免首次启动未联网代理前拉取失败。
  systemd.services.mihomo.serviceConfig.ExecStartPre = "${setupGeoData}";
}
