{ config, pkgs, ... }:

# 拆分设置/主题/快捷键，便于分别维护
let
  settings = import ./yazi.nix;
  theme = import ./theme.nix;
  keymap = import ./keymap.nix;
in
{
  programs.yazi = {
    enable = true;
    enableZshIntegration = true;
    shellWrapperName = "y"; # 方便通过 y 命令启动 Yazi 并在退出时同步目录
    flavors = { };
    settings = settings;
    theme = theme;
    keymap = keymap;
  };

  # 预览、媒体播放与快捷键用到的外部工具
  home.packages = with pkgs; [
    ueberzugpp
    mpv
    mediainfo
    exiftool
    yt-dlp
  ];
}
