{ pkgs, ... }:

{
  # 安装 Rofi 及其基础配置（单一来源，避免与 custom.rasi 冲突）
  programs.rofi = {
    enable = true;
    package = pkgs.rofi;
    font = "MesloLGL Nerd Font 11";

    extraConfig = {
      modi = "drun,run,window,ssh";
      show-icons = true;         # 显示应用图标
      icon-theme = "Papirus-Dark"; # 与 GTK 深色图标主题保持一致
      display-drun = "󰀻";        # 应用启动器的标签图标
      drun-display-format = "{name}";
      sidebar-mode = true;
    };

    # 主题配置 - 使用本地路径
    theme = "~/.config/rofi/themes/custom.rasi";
  };

  home.file = {
    # 部署主题文件
    ".config/rofi/themes/custom.rasi".source = ./rofi-theme.rasi;

    # 保留 ~/.local/bin 路径兼容
    ".local/bin/toggle-rofi.sh" = {
      source = ./toggle-rofi.sh;
      executable = true;
    };
  };
  
  # 将切换脚本加入 PATH（papirus-icon-theme 已由 home/gtk 安装）
  home.packages = with pkgs; [
    (writeShellScriptBin "toggle-rofi.sh" (builtins.readFile ./toggle-rofi.sh))
  ];
}
