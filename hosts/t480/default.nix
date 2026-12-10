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
    ../../modules/greetd.nix
    # Mihomo（Clash Meta）TUN 透明代理（运行时通过 LoadCredential 读取 /etc/mihomo/config.yaml，不入库）。
    ../../modules/mihomo
  ];

  networking = {
    hostName = "t480";
    # 放行 Tailscale 虚拟网卡入站流量（与 modules/mihomo 的 trustedInterfaces 自动合并）。
    firewall.trustedInterfaces = [ "tailscale0" ];
  };

  # 若个别 T480 屏幕面板在 Kaby Lake 默认的 PSR2 下出现闪屏，可取消下面注释（并将函数参数改为 { lib, pkgs, ... }:）：
  # boot.kernelParams = lib.mkAfter [ "i915.enable_psr=0" ];

  # 挂载 Btrfs 三子卷时由 hardware-configuration.nix 自动保留 compress=zstd,noatime。

  services = {
    # 覆盖 modules/power.nix 的默认设置：电池模式合盖休眠，插电合盖保持运行。
    logind.settings.Login = {
      HandleLidSwitch = "suspend";
      HandleLidSwitchExternalPower = "ignore";
      HandleSuspendKey = "suspend";
    };

    # 允许通过 SSH 远程管理 T480（防火墙自动放行 22 端口）：
    # 仅允许 jdk 公钥登录，禁用 root 登录与密码认证。
    openssh = {
      enable = true;
      settings = {
        PermitRootLogin = "no";
        AllowUsers = [ username ];
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
      };
    };

    # Tailscale 异地组网，方便出差时直接通过加密内网 SSH 回连家里这台 T480。
    tailscale = {
      enable = true;
      openFirewall = true;
      # 授权 jdk 作为本机 Tailscale operator，免 sudo 执行 tailscale up / status / set。
      extraSetFlags = [ "--operator=${username}" ];
    };

    btrfs.autoScrub = {
      enable = true;
      interval = "monthly";
      fileSystems = [ "/" ];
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

    # throttled 依赖 UPower D-Bus 服务监听电源/电池状态切换。
    upower.enable = true;
  };

  users.users.${username} = {
    isNormalUser = true;
    shell = pkgs.zsh;
    extraGroups = [
      "wheel"
      "networkmanager"
      "docker"
    ];
    # 授权出差使用的 MacBook Air SSH 公钥免密登录（密码由安装时的 passwd 设置，不写入仓库）。
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIL15fKejGN/M+J0pm9EopVgSLDAK9m9X0kwOswmJSHF5 MacBook Air"
    ];
  };
  home-manager.users.${username} = ../../home;

  # 仅对 nixos-rebuild 放行免密 sudo，方便远程无人值守维护时通过 Kettu 终端完成系统切换。
  security.sudo.extraRules = [
    {
      users = [ username ];
      commands = [
        {
          command = "/run/current-system/sw/bin/nixos-rebuild";
          options = [ "NOPASSWD" ];
        }
      ];
    }
  ];

  # T480 仅 8 GiB 内存且无磁盘 Swap，提高 ZRAM 比例以扩大内存压缩缓冲、降低 OOM 风险。
  zramSwap.memoryPercent = 100;

  # 按需通过 systemd socket 激活 Docker，减少笔记本常驻后台耗电。
  virtualisation.docker = {
    enable = true;
    enableOnBoot = false;
  };

  # 便携笔记本默认使用 greetd + tuigreet 登录并保留触控板，不开启 TTY1 免密自动登录。

  system.stateVersion = "26.11";
}
