{
  # 网络配置；主机名在 hosts/<主机名>/default.nix
  networking = {
    networkmanager.enable = true;

    # 使用国内 NTP 服务器，避免默认海外池走透明代理 UDP 123 持续超时。
    timeServers = [
      "ntp.aliyun.com"
      "ntp.tencent.com"
      "cn.pool.ntp.org"
    ];
  };
}
