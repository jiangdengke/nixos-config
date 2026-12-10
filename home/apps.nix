{ pkgs, ... }:

let
  hermes-desktop = pkgs.callPackage ./hermes-desktop.nix { };
  kettu = pkgs.callPackage ./kettu.nix { };
in
{
  # 图形应用
  home.packages = with pkgs; [
    # 浏览器与媒体
    firefox # 流行的网页浏览器
    # google-chrome # 暂停安装，待下载和打包验证通过后再启用
    vlc
    qbittorrent

    # 文件管理
    kdePackages.dolphin # KDE 的文件管理器 Dolphin
    kdePackages.dolphin-plugins # Dolphin 文件管理器插件（如集成网络共享等）
    nautilus # GNOME Files 文件管理器

    # 通讯应用
    feishu
    # qq # 暂停安装，待下载和打包验证通过后再启用
    wechat # 官方 Linux 版；UOS 旧包下载地址已失效
    wemeet

    # 开发工具
    antigravity-cli # Antigravity CLI（agy）
    # antigravity-ide-fhs # 如需 Antigravity 图形 IDE 时取消注释
    hermes-desktop # Nous Research 官方 Hermes Desktop（含内置 Hermes Agent CLI）
    kettu # 原生 Nix 打包的 Kettu 桌面端（替代 AppImage / bwrap）
    vscode
  ];
}
