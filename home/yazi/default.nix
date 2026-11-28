{ pkgs, ... }:

# 配色由 home/theme.nix 的 catppuccin.yazi 统一管理
let
  settings = import ./yazi.nix;
  keymap = import ./keymap.nix;
in
{
  programs.yazi = {
    enable = true;
    enableZshIntegration = true;
    shellWrapperName = "y"; # 方便通过 y 命令启动 Yazi 并在退出时同步目录
    flavors = { };
    settings = settings;
    keymap = keymap;
  };

  # 交由 Home Manager 模块管理以便启用 catppuccin.mpv 配色
  programs.mpv.enable = true;

  # 预览与快捷键用到的外部工具
  home.packages = with pkgs; [
    ueberzugpp
    mediainfo
    exiftool
    yt-dlp
  ];
}
