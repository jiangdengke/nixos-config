# home/modules/gtk.nix
{ config, pkgs, ... }:

{
  # 主题工具（catppuccin-gtk、catppuccin-papirus-folders、bibata-cursors 由 gtk/catppuccin/pointerCursor 自动安装）
  home.packages = with pkgs; [
    nwg-look
    hicolor-icon-theme
  ];

  # GTK 外观配置（图标主题与 Kvantum 主题由 home/theme.nix 的 catppuccin 模块统一管理）
  gtk = {
    enable = true;

    # 窗口主题 - Catppuccin Mocha Teal（catppuccin-gtk 1.x 目录名为小写连字符格式）
    theme = {
      package = pkgs.catppuccin-gtk.override {
        accents = [ "teal" ];
        variant = "mocha";
      };
      name = "catppuccin-mocha-teal-standard";
    };

    # 光标主题 - Bibata 现代风格
    cursorTheme = {
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Ice";
      size = 24;
    };

    # 字体（拆分为清晰的 UI 无衬线字体，显式指定 size 避免生成重复字号 "11 11"）
    font = {
      package = pkgs.noto-fonts-cjk-sans;
      name = "Noto Sans CJK SC";
      size = 11;
    };

    # GTK3 额外配置
    gtk3.extraConfig = {
      gtk-application-prefer-dark-theme = true;
      gtk-button-images = true;
      gtk-menu-images = true;
      gtk-enable-animations = true;
      gtk-primary-button-warps-slider = false;
    };

    # GTK4 额外配置（通过 extraCss 追加自定义圆角，确保主题 @import 始终排在最前）
    gtk4 = {
      theme = config.gtk.theme;
      extraConfig = {
        gtk-application-prefer-dark-theme = true;
        gtk-hint-font-metrics = true;
      };
      extraCss = ''
        /* 圆角窗口 */
        window {
          border-radius: 12px;
        }

        /* 按钮圆角 */
        button {
          border-radius: 8px;
        }

        /* 输入框圆角 */
        entry {
          border-radius: 8px;
        }

        /* 滚动条美化 */
        scrollbar {
          border-radius: 8px;
        }
      '';
    };
  };

  # 全局深色偏好与 1080p LCD 字体渲染（与系统 fontconfig 保持一致）
  dconf.settings."org/gnome/desktop/interface" = {
    color-scheme = "prefer-dark";
    font-antialiasing = "rgba";
    font-hinting = "slight";
    font-rgba-order = "rgb";
  };

  # Qt 应用的外观（HM 自动安装 qt5ct/qt6ct 与 kvantum 插件，主题由 catppuccin.kvantum 管理）
  qt =
    let
      qtctSettings = {
        Appearance = {
          style = "kvantum";
          icon_theme = "Papirus-Dark";
          standard_dialogs = "xdgdesktopportal";
        };
        Fonts = {
          fixed = ''"Maple Mono NF CN,11"'';
          general = ''"Noto Sans CJK SC,11"'';
        };
      };
    in
    {
      enable = true;
      platformTheme.name = "qtct";
      style.name = "kvantum";
      qt5ctSettings = qtctSettings;
      qt6ctSettings = qtctSettings;
    };

  # 光标主题（自动导出 XCURSOR_THEME 与 XCURSOR_SIZE）
  home.pointerCursor = {
    enable = true;
    name = "Bibata-Modern-Ice";
    package = pkgs.bibata-cursors;
    size = 24;
    gtk.enable = true;
    x11.enable = true;
  };

  xdg.configFile = {
    "gtk-4.0/gtk.css".force = true;
    "gtk-4.0/settings.ini".force = true;
    "gtk-3.0/settings.ini".force = true;
  };
}
