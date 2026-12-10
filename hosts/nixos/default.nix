# 本机的硬件、账户、用户环境与可选服务。
{ pkgs, ... }:

let
  username = "jdk";
in
{
  imports = [
    ./hardware-configuration.nix
    ../../modules
    # Intel 核显的机器可改为 intel-gpu.nix。
    ../../modules/nvidia-gpu.nix
    # DAE 读取 /etc/dae/config.dae；不需要代理时移除此导入。
    ../../modules/dae
  ];

  networking.hostName = "nixos";

  # 与 hardware-configuration.nix 的 subvol 列表合并，确保重启后启用 Btrfs 透明压缩。
  fileSystems = {
    "/".options = [
      "compress=zstd"
      "noatime"
    ];
    "/home".options = [
      "compress=zstd"
      "noatime"
    ];
    "/nix".options = [
      "compress=zstd"
      "noatime"
    ];
  };

  services = {
    btrfs.autoScrub = {
      enable = true;
      interval = "monthly";
      fileSystems = [ "/" ];
    };

    # 只自动登录 TTY1；桌面由用户手动执行 niri-session 启动。
    getty.autologinUser = username;

    libinput.touchpad.sendEventsMode = "disabled";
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

  # 台式机同时配置了磁盘 Swap 分区，避免沿用纯 ZRAM 的高 swappiness（180）过度换出到磁盘。
  boot.kernel.sysctl."vm.swappiness" = 60;

  # 按需通过 systemd socket 激活 Docker，匹配用户环境中的 docker-compose。
  virtualisation.docker = {
    enable = true;
    enableOnBoot = false;
  };

  system.stateVersion = "25.05";
}
