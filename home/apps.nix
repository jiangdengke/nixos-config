{ pkgs, ... }:

let
  antigravity-cli = pkgs.callPackage ./antigravity-cli.nix { };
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
  ];

  # VS Code 声明式视觉配置（Catppuccin Mocha Teal 扩展与主题由 home/theme.nix 的 catppuccin.vscode 注入）
  programs.vscode = {
    enable = true;
    # 保持扩展目录可写，不锁死用户在 VS Code 内手动安装或更新扩展
    mutableExtensionsDir = true;
    profiles.default = {
      # 合并写入现有 settings.json，兼容仓库 backupFileExtension = null 冲突保护并保留 GUI 可写性
      mutableUserSettings = true;
      userSettings = {
        "editor.fontFamily" = "'Maple Mono NF CN', 'JetBrainsMono Nerd Font', monospace";
        "editor.fontSize" = 14;
        "editor.fontLigatures" = true;
        "editor.lineHeight" = 1.6;
        "editor.cursorBlinking" = "smooth";
        "editor.cursorSmoothCaretAnimation" = "on";
        "editor.smoothScrolling" = true;
        "window.titleBarStyle" = "custom";
        "terminal.integrated.fontFamily" = "'Maple Mono NF CN'";
      };
    };
  };
}
