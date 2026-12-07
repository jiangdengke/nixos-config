# ThinkPad T480 占位硬件配置（仅供上机前 flake 求值与静态检查使用）。
# 在 T480 安装介质挂载 /mnt 与 /mnt/boot 后，请执行以下命令用真实硬件配置覆盖本文件：
#   nixos-generate-config --root /mnt --show-hardware-config > hosts/t480/hardware-configuration.nix
{ lib, ... }:

{
  fileSystems."/" = {
    device = "/dev/disk/by-label/NIXOS";
    fsType = "ext4";
  };

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
