{ pkgs, ... }:

# 配色由 home/theme.nix 的 catppuccin.yazi 统一管理；
# Kitty 原生支持图形协议，无需安装 ueberzugpp。
let
  settings = import ./yazi.nix;
  keymap = import ./keymap.nix;
in
{
  programs.yazi = {
    enable = true;
    enableZshIntegration = true;
    shellWrapperName = "y"; # 方便通过 y 命令启动 Yazi 并在退出时同步目录
    inherit settings keymap;

    # 声明式安装官方插件（裸包形式同时兼容 Home Manager 25.11 与 26.x）。
    plugins = with pkgs.yaziPlugins; {
      inherit
        git
        jump-to-char
        toggle-pane
        zoom
        ;
    };
    initLua = ''
      require("git"):setup({ order = 1500 })
    '';
  };

  # 交由 Home Manager 模块管理以便启用 catppuccin.mpv 配色
  programs.mpv.enable = true;

  # 预览与快捷键用到的外部工具
  home.packages = with pkgs; [
    mediainfo
    exiftool
    yt-dlp
  ];
}
