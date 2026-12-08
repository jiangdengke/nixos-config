{ lib, ... }:

{
  services = {
    logind.settings.Login = {
      HandleLidSwitch = lib.mkDefault "ignore"; # 默认不休眠；笔记本主机可在 hosts/<主机名> 覆盖
      HandleSuspendKey = lib.mkDefault "ignore";
      HandleHibernateKey = lib.mkDefault "ignore";
      IdleAction = lib.mkDefault "ignore";
    };

    # 限制 systemd 日志占用，避免长期运行挤占系统分区。
    journald.settings.Journal = {
      SystemMaxUse = "4G";
      RuntimeMaxUse = "256M";
    };

    # 监控 NVMe/SSD 的 SMART 健康状态（自动写入 journal）。
    smartd.enable = true;
  };

  # 保留 NixOS 电源管理，但不让 powertop 自动调整
  powerManagement = {
    enable = true;
    powertop.enable = false;
  };

  # ZRAM 内存压缩交换与配套内核参数（优先于磁盘 swap，禁用机械盘式预读）。
  zramSwap = {
    enable = true;
    algorithm = lib.mkDefault "zstd";
    priority = lib.mkDefault 100;
    memoryPercent = lib.mkDefault 50;
  };

  boot.kernel.sysctl = {
    "vm.swappiness" = lib.mkDefault 180;
    "vm.watermark_boost_factor" = lib.mkDefault 0;
    "vm.watermark_scale_factor" = lib.mkDefault 125;
    "vm.page-cluster" = lib.mkDefault 0;
  };
}
