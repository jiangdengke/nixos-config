# ThinkPad T480 主机配置（Intel UHD 620 核显 + 笔记本电源与固件管理）。
# 硬件基础调优（Kaby Lake 核显、throttled、小红点、SSD trim、TLP）由 flake.nix 引入的
# nixos-hardware.nixosModules.lenovo-thinkpad-t480 自动提供。
{ pkgs, ... }:

let
  username = "jdk";
in
{
  imports = [
    ./hardware-configuration.nix
    ../../modules
    ../../modules/intel-gpu.nix
    # 如需在 T480 上启用 DAE，先安装 /etc/dae/config.dae，再取消下面一行注释。
    # ../../modules/dae
  ];

  networking.hostName = "t480";

  # 若个别 T480 屏幕面板在 Kaby Lake 默认的 PSR2 下出现闪屏，可取消下面注释（并将函数参数改为 { lib, pkgs, ... }:）：
  # boot.kernelParams = lib.mkAfter [ "i915.enable_psr=0" ];

  # 若按 README 使用 Btrfs 三子卷（root / home / nix）分区，可取消以下注释启用压缩与定期校验：
  # fileSystems."/".options = [ "compress=zstd" "noatime" ];
  # fileSystems."/home".options = [ "compress=zstd" "noatime" ];
  # fileSystems."/nix".options = [ "compress=zstd" "noatime" ];
  # services.btrfs.autoScrub = {
  #   enable = true;
  #   interval = "monthly";
  #   fileSystems = [ "/" ];
  # };

  services = {
    # 覆盖 modules/power.nix 的默认设置：电池模式合盖休眠，插电合盖保持运行。
    logind.settings.Login = {
      HandleLidSwitch = "suspend";
      HandleLidSwitchExternalPower = "ignore";
      HandleSuspendKey = "suspend";
    };

    # T480 双电池（内置 BAT0 + 外置热插拔 BAT1）充电阈值保护与电源策略。
    tlp = {
      enable = true;
      settings = {
        START_CHARGE_THRESH_BAT0 = 75;
        STOP_CHARGE_THRESH_BAT0 = 80;
        START_CHARGE_THRESH_BAT1 = 75;
        STOP_CHARGE_THRESH_BAT1 = 80;
        CPU_SCALING_GOVERNOR_ON_AC = "performance";
        CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
        CPU_ENERGY_PERF_POLICY_ON_AC = "balance_performance";
        CPU_ENERGY_PERF_POLICY_ON_BAT = "power";
      };
    };

    # 用于检查和升级 T480 BIOS 与 Thunderbolt 控制器固件（fwupdmgr）。
    fwupd.enable = true;
  };

  users.users.${username} = {
    isNormalUser = true;
    shell = pkgs.zsh;
    extraGroups = [
      "wheel"
      "networkmanager"
      "docker"
    ];
    # 密码由安装时的 passwd 设置，不写入仓库。
  };
  home-manager.users.${username} = ../../home;

  # 按需通过 systemd socket 激活 Docker，减少笔记本常驻后台耗电。
  virtualisation.docker = {
    enable = true;
    enableOnBoot = false;
  };

  # 便携笔记本默认保留登录验证与触控板，不开启 TTY1 免密自动登录。

  system.stateVersion = "26.11";
}
