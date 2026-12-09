{ config, pkgs, ... }:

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
    vscode
  ];

  # Kettu 桌面端（通过 ~/Applications/Kettu-x86_64.AppImage 运行）
  xdg.desktopEntries.kettu = {
    name = "Kettu";
    genericName = "AI Agent Workspace";
    comment = "A beautifully crafted desktop workbench for terminal coding agents.";
    exec = "${config.home.homeDirectory}/Applications/Kettu-x86_64.AppImage --no-sandbox --ozone-platform=wayland --enable-wayland-ime %U";
    icon = "${config.home.homeDirectory}/.local/share/icons/kettu.png";
    terminal = false;
    categories = [
      "Development"
      "Utility"
    ];
    settings = {
      StartupWMClass = "kettu";
    };
  };
}
